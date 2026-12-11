package xhttp

import (
	"testing"
	"time"
)

func TestChromeVersionAtClampsBeforeSupportedBaseline(t *testing.T) {
	version := chromeVersionAt(time.Date(2000, 1, 1, 0, 0, 0, 0, time.UTC), 0.99)
	if version < 144 {
		t.Fatalf("Chrome fingerprint version = %d, want at least 144 for a wrong system clock", version)
	}
}
