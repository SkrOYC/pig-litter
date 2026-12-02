package piglitter

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestConfigLayersOverrideOnlySpecifiedSettings(t *testing.T) {
	dir := t.TempDir()
	user := filepath.Join(dir, "user.yaml")
	project := filepath.Join(dir, "project.yaml")
	if err := os.WriteFile(user, []byte("concurrency: 3\ndepth: 1\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(project, []byte("depth: 0\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	config, err := loadConfigLayer(defaultConfig(), user)
	if err != nil || config != (Config{Concurrency: 3, Depth: 1}) {
		t.Fatalf("user settings = %#v, %v", config, err)
	}
	config, err = loadConfigLayer(config, project)
	if err != nil || config != (Config{Concurrency: 3, Depth: 0}) {
		t.Fatalf("project settings = %#v, %v", config, err)
	}
}

func TestConfigRejectsAmbiguousOrUnboundedDocuments(t *testing.T) {
	for _, source := range []string{
		"", " ", "---", "null", "[]", "{}\n---\n{}", "concurrency: 2\nconcurrency: 3",
		"depth: NaN", "depth: .inf", "depth: 1.5", "depth: '2'", "depth: true", "depth: -1", "depth: 9",
		"concurrency: 9007199254740993", "concurrency: 999999999999999999999999999999", "concurrency: 0", "concurrency: 17",
		"concurrency: &count 2\ndepth: *count", "1: 2", strings.Repeat("x", 32769),
	} {
		t.Run(source[:min(len(source), 64)], func(t *testing.T) {
			if _, err := ParseConfig([]byte(source)); err == nil {
				t.Fatalf("accepted %q", source)
			}
		})
	}
}

func TestConfigRejectsRemovedSettingsAsUnknown(t *testing.T) {
	for _, setting := range []string{"max_records", "max_history_bytes", "max_result_bytes", "max_mailbox", "max_turns", "agents"} {
		t.Run(setting, func(t *testing.T) {
			_, err := ParseConfig([]byte(setting + ": 2048\n"))
			if err == nil || err.Error() != "litter.yaml has unknown setting "+setting {
				t.Fatalf("removed setting was not rejected as unknown: %v", err)
			}
		})
	}
}

func TestConfigFileRejectsSymlinkDirectoryAndSize(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "litter.yaml")
	config, err := loadConfigLayer(defaultConfig(), path)
	if err != nil || config.Concurrency != 4 {
		t.Fatalf("missing config %#v %v", config, err)
	}
	if err := os.WriteFile(path, []byte("concurrency: 1\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	config, err = loadConfigLayer(defaultConfig(), path)
	if err != nil || config.Concurrency != 1 {
		t.Fatalf("regular config %#v %v", config, err)
	}
	if err := os.WriteFile(path, []byte(strings.Repeat("x", 32769)), 0o600); err != nil {
		t.Fatal(err)
	}
	if _, err := loadConfigLayer(defaultConfig(), path); err == nil {
		t.Fatal("accepted oversized config")
	}
	if err := os.Remove(path); err != nil {
		t.Fatal(err)
	}
	if err := os.Mkdir(path, 0o700); err != nil {
		t.Fatal(err)
	}
	if _, err := loadConfigLayer(defaultConfig(), path); err == nil {
		t.Fatal("accepted directory")
	}
	if err := os.Remove(path); err != nil {
		t.Fatal(err)
	}
	target := filepath.Join(dir, "target.yaml")
	if err := os.WriteFile(target, []byte("concurrency: 1\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if err := os.Symlink(target, path); err != nil {
		t.Skip(err)
	}
	if _, err := loadConfigLayer(defaultConfig(), path); err == nil {
		t.Fatal("accepted regular-file symlink")
	}
}
