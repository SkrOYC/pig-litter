package piglitter

import (
	"strings"
	"testing"
	"unicode/utf8"
)

func TestPaintTextTerminalControls(t *testing.T) {
	for _, test := range []struct{ input, want string }{
		{"plain\x1b[31mred\x1b[0m", "plainred"},
		{"one\x1b[2Jtwo", "onetwo"},
		{"one\x1b]0;hostile\aok", "oneok"},
		{"one\x1b]8;;https://evil\x1b\\link\x1b]8;;\x1b\\", "onelink"},
		{"one\x1bPpayload\x1b\\ok", "oneok"},
		{"one\x1b_ignored\x1b\\ok", "oneok"},
		{"one\x1b^ignored\x1b\\ok", "oneok"},
		{"one\x1bXignored\x1b\\ok", "oneok"},
		{"one\x1b(Btwo", "onetwo"},
		{"one\x1b7two", "onetwo"},
		{"one\x1b", "one"},
		{"one\x1b[123;", "one"},
		{"one\x1b]8;;incomplete", "one"},
		{"one\x1bPunfinished", "one"},
		{"one\u009b2Jtwo\u009dtitle\u009cend", "onetwoend"},
		{"one\u0090payload\u009cend", "oneend"},
		{"a\x00\a\b\v\f\x7f\u0085b", "ab"},
		{"a\u061c\u200e\u200f\u202a\u202b\u202c\u202d\u202e\u2066\u2067\u2068\u2069b", "ab"},
		{"a\xffb", "a\uFFFDb"},
		{"a\t中", "a   中"},
	} {
		if got := paintText(test.input, true); got != test.want {
			t.Errorf("paint %q = %q; want %q", test.input, got, test.want)
		}
	}
	if got := paintText("one\r\ntwo\nthree", true); got != "one\ntwo\nthree" {
		t.Fatalf("report lines = %q", got)
	}
	if got := paintText("one\r\ntwo\nthree", false); got != "one two three" {
		t.Fatalf("metadata lines = %q", got)
	}
}

func TestPaintTextLimit(t *testing.T) {
	large := strings.Repeat("👩🏽‍💻", 6000)
	clean := paintText(large, true)
	if !strings.HasSuffix(clean, " [display text clipped]") || !utf8.ValidString(clean) || len(clean) > paintByteLimit+len(" [display text clipped]") {
		t.Fatal("unbounded or invalid paint text")
	}
	for _, cluster := range strings.Split(strings.TrimSuffix(clean, " [display text clipped]"), "👩🏽‍💻") {
		if cluster != "" {
			t.Fatalf("clipped grapheme = %q", cluster)
		}
	}
}
