package piglitter

import (
	"errors"
	"strings"
	"unicode"

	"github.com/MichaelKinsy/PiG/tui/widthx"
)

func safeLabel(value string) (string, error) {
	if len(value) > 128 {
		return "", errors.New("child name must be at most 128 bytes")
	}
	label := strings.Map(func(r rune) rune {
		if unicode.IsControl(r) {
			return ' '
		}
		return r
	}, widthx.StripTerminalSequences(value))
	label = strings.Join(strings.Fields(label), " ")
	if label == "" {
		return "", errors.New("child name must contain visible text")
	}
	return label, nil
}
