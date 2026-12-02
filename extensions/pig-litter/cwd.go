package piglitter

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
)

func childDirectory(base, requested string) (string, error) {
	path := requested
	if path == "" {
		path = base
	} else if !filepath.IsAbs(path) {
		path = filepath.Join(base, path)
	}
	path, err := filepath.Abs(path)
	if err != nil {
		return "", err
	}
	path, err = filepath.EvalSymlinks(path)
	if err != nil {
		return "", fmt.Errorf("child cwd is unavailable: %w", err)
	}
	info, err := os.Stat(path)
	if err != nil || !info.IsDir() {
		return "", errors.New("child cwd must be an existing directory")
	}
	return path, nil
}
