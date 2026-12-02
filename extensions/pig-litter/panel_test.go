package piglitter

import "testing"

func TestPreviousGraphemeStepsOverCombiningAndEmojiSequences(t *testing.T) {
	const text = "aé👩‍💻"
	for _, test := range []struct{ end, want int }{
		{0, 0},
		{len("a"), 0},
		{len("aé"), len("a")},
		{len(text), len("aé")},
	} {
		if got := previousGrapheme(text, test.end); got != test.want {
			t.Errorf("previous grapheme at %d = %d, want %d", test.end, got, test.want)
		}
	}
}
