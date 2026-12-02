package piglitter

import (
	"bytes"
	"fmt"
	"io"
	"os"

	"go.yaml.in/yaml/v3"
)

const configBytes = 32768

type Config struct {
	Concurrency int
	Depth       int
}

func defaultConfig() Config {
	return Config{Concurrency: 4, Depth: 2}
}

func mapping(node *yaml.Node, label string) (map[string]*yaml.Node, error) {
	if node.Kind != yaml.MappingNode {
		return nil, fmt.Errorf("%s must be a mapping", label)
	}
	out := make(map[string]*yaml.Node)
	for i := 0; i < len(node.Content); i += 2 {
		key := node.Content[i]
		if key.Kind != yaml.ScalarNode || key.Tag != "!!str" {
			return nil, fmt.Errorf("%s keys must be strings", label)
		}
		if _, exists := out[key.Value]; exists {
			return nil, fmt.Errorf("%s repeats setting %s", label, key.Value)
		}
		out[key.Value] = node.Content[i+1]
	}
	return out, nil
}

func validateYAML(node *yaml.Node) error {
	if node.Kind == yaml.AliasNode || node.Anchor != "" {
		return fmt.Errorf("litter.yaml does not permit anchors or aliases")
	}
	if node.Kind == yaml.MappingNode {
		if _, err := mapping(node, "litter.yaml"); err != nil {
			return err
		}
	}
	for _, child := range node.Content {
		if err := validateYAML(child); err != nil {
			return err
		}
	}
	return nil
}

func ParseConfig(source []byte) (Config, error) {
	return parseConfig(defaultConfig(), source)
}

func parseConfig(base Config, source []byte) (Config, error) {
	config := base
	if len(source) > configBytes {
		return Config{}, fmt.Errorf("litter.yaml exceeds 32768 bytes")
	}
	decoder := yaml.NewDecoder(bytes.NewReader(source))
	var document yaml.Node
	if err := decoder.Decode(&document); err != nil {
		return Config{}, fmt.Errorf("litter.yaml must contain one mapping: %w", err)
	}
	var extra yaml.Node
	if err := decoder.Decode(&extra); err != io.EOF {
		return Config{}, fmt.Errorf("litter.yaml must contain one document")
	}
	if len(document.Content) != 1 {
		return Config{}, fmt.Errorf("litter.yaml must contain one mapping")
	}
	if err := validateYAML(&document); err != nil {
		return Config{}, err
	}
	raw, err := mapping(document.Content[0], "litter.yaml")
	if err != nil {
		return Config{}, err
	}
	limits := map[string]struct {
		value    *int
		min, max int
	}{
		"concurrency": {&config.Concurrency, 1, 16},
		"depth":       {&config.Depth, 0, 8},
	}
	for name, node := range raw {
		limit, exists := limits[name]
		if !exists {
			return Config{}, fmt.Errorf("litter.yaml has unknown setting %s", name)
		}
		var number int64
		if node.Kind != yaml.ScalarNode || node.Tag != "!!int" || node.Decode(&number) != nil || number < int64(limit.min) || number > int64(limit.max) {
			return Config{}, fmt.Errorf("litter.yaml %s must be an integer from %d to %d", name, limit.min, limit.max)
		}
		*limit.value = int(number)
	}
	return config, nil
}

func loadConfigLayer(config Config, path string) (Config, error) {
	loadError := func(err error) (Config, error) {
		return Config{}, fmt.Errorf("%s: %w", path, err)
	}
	info, err := os.Lstat(path)
	if os.IsNotExist(err) {
		return config, nil
	}
	if err != nil {
		return loadError(err)
	}
	if !info.Mode().IsRegular() {
		return loadError(fmt.Errorf("litter.yaml must be a regular file without symlinks"))
	}
	if info.Size() > configBytes {
		return loadError(fmt.Errorf("litter.yaml exceeds 32768 bytes"))
	}
	file, err := openConfig(path)
	if err != nil {
		return loadError(err)
	}
	defer file.Close()
	opened, err := file.Stat()
	if err != nil {
		return loadError(err)
	}
	if !opened.Mode().IsRegular() || !os.SameFile(info, opened) {
		return loadError(fmt.Errorf("litter.yaml must remain the same regular file"))
	}
	data, err := io.ReadAll(io.LimitReader(file, configBytes+1))
	if err != nil {
		return loadError(err)
	}
	config, err = parseConfig(config, data)
	if err != nil {
		return loadError(err)
	}
	return config, nil
}
