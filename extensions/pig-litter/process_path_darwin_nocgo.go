//go:build darwin && !cgo

package piglitter

import "errors"

func processPath(int, string) (string, error) {
	return "", errors.New("process executable inspection on macOS requires cgo")
}
