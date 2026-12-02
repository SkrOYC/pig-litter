package piglitter

import "github.com/MichaelKinsy/PiG/tui/widthx"

func previousGrapheme(text string, end int) int {
	previous, offset := 0, 0
	for rest := text[:end]; rest != ""; {
		previous = offset
		cluster, remaining := widthx.FirstGrapheme(rest)
		offset += len(cluster)
		rest = remaining
	}
	return previous
}
