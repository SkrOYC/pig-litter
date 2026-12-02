//go:build !linux && !darwin

package piglitter

import (
	"context"
	"errors"
)

func processBirth(int) (string, error) {
	return "", errors.New("process identity is unavailable on this platform")
}

func processScope(int) (string, error) {
	return "", errors.New("native process scope is unavailable on this platform")
}

func processMatchesExecutable(int, string, string) (bool, error) {
	return false, errors.New("native process identity is unavailable on this platform")
}

func processDigest(context.Context, int, string) (string, error) {
	return "", errors.New("native process identity is unavailable on this platform")
}

func processPath(int, string) (string, error) {
	return "", errors.New("native process identity is unavailable on this platform")
}
