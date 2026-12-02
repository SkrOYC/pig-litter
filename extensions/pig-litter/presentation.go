package piglitter

import (
	"strings"
	"unicode"

	"github.com/MichaelKinsy/PiG/tui/widthx"
)

const paintByteLimit = 64 * 1024

func paintText(raw string, multiline bool) string {
	var out strings.Builder
	state := byte(0)
	for _, r := range strings.ToValidUTF8(raw, "\uFFFD") {
		switch state {
		case 's', 't':
			if r == '\a' || r == '\u009c' || state == 't' && r == '\\' {
				state = 0
			} else if r == '\x1b' {
				state = 't'
			} else {
				state = 's'
			}
			continue
		case 'c':
			if r >= 0x40 && r <= 0x7e {
				state = 0
			}
			continue
		case 'e':
			switch r {
			case '[':
				state = 'c'
			case ']', 'P', 'X', '^', '_':
				state = 's'
			default:
				if r < 0x20 || r > 0x2f {
					state = 0
				}
			}
			continue
		}
		switch r {
		case '\x1b':
			state = 'e'
		case '\u009b':
			state = 'c'
		case '\u0090', '\u0098', '\u009d', '\u009e', '\u009f':
			state = 's'
		case '\n':
			if multiline {
				out.WriteByte('\n')
			} else {
				out.WriteByte(' ')
			}
		case '\r':
		case '\t':
			out.WriteString("   ")
		default:
			if unicode.IsControl(r) || r == '\u061c' || r == '\u200e' || r == '\u200f' || r >= '\u202a' && r <= '\u202e' || r >= '\u2066' && r <= '\u2069' {
				continue
			}
			if r == '\u2028' || r == '\u2029' {
				r = ' '
			}
			out.WriteRune(r)
		}
	}
	clean := out.String()
	if len(clean) <= paintByteLimit {
		return clean
	}
	end := 0
	for rest := clean; rest != ""; {
		cluster, remaining := widthx.FirstGrapheme(rest)
		if end+len(cluster) > paintByteLimit {
			break
		}
		end += len(cluster)
		rest = remaining
	}
	return clean[:end] + " [display text clipped]"
}

func bounded(text string, maximum int) (string, bool) {
	if len(text) <= maximum {
		return text, false
	}
	end := maximum
	for end > 0 && text[end]&0xc0 == 0x80 {
		end--
	}
	return text[:end], true
}
