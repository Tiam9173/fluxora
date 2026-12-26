package sudoku

import "testing"

func TestResolveLegacyPaddingRange(t *testing.T) {
	ptr := func(value int) *int { return &value }

	tests := []struct {
		name       string
		min        *int
		max        *int
		wantMin    int
		wantMax    int
		wantLegacy bool
		wantError  bool
	}{
		{name: "unset", wantMin: 0, wantMax: 0},
		{name: "both values", min: ptr(2), max: ptr(7), wantMin: 2, wantMax: 7, wantLegacy: true},
		{name: "old maximum default", min: ptr(20), wantMin: 20, wantMax: 30, wantLegacy: true},
		{name: "old minimum default", max: ptr(5), wantMin: 5, wantMax: 5, wantLegacy: true},
		{name: "minimum out of range", min: ptr(101), wantError: true},
		{name: "maximum out of range", max: ptr(-1), wantError: true},
		{name: "inverted range", min: ptr(20), max: ptr(10), wantError: true},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			gotMin, gotMax, gotLegacy, err := ResolveLegacyPaddingRange(test.min, test.max)
			if (err != nil) != test.wantError {
				t.Fatalf("ResolveLegacyPaddingRange() error = %v, wantError %t", err, test.wantError)
			}
			if err != nil {
				return
			}
			if gotMin != test.wantMin || gotMax != test.wantMax || gotLegacy != test.wantLegacy {
				t.Fatalf("ResolveLegacyPaddingRange() = (%d, %d, %t), want (%d, %d, %t)",
					gotMin, gotMax, gotLegacy, test.wantMin, test.wantMax, test.wantLegacy)
			}
		})
	}
}

func TestProtocolConfigLegacyPaddingRange(t *testing.T) {
	config := ProtocolConfig{
		Key:                 "synthetic-key",
		AEADMethod:          "chacha20-poly1305",
		LegacyPaddingMinMax: true,
		LegacyPaddingMin:    2,
		LegacyPaddingMax:    7,
	}
	if got := config.paddingMin(); got != 2 {
		t.Fatalf("paddingMin() = %d, want 2", got)
	}
	if got := config.paddingMax(); got != 7 {
		t.Fatalf("paddingMax() = %d, want 7", got)
	}
}
