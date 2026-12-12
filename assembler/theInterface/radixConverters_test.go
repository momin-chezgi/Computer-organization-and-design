package theInterface

import "testing"

func TestHexImmediateToBinary(t *testing.T) {
	tests := []struct {
		name     string
		hex      string
		bitWidth int
		want     string
		wantErr  bool
	}{
		{name: "12-bit positive", hex: "0x600", bitWidth: 12, want: "011000000000"},
		{name: "12-bit small", hex: "0x019", bitWidth: 12, want: "000000011001"},
		{name: "12-bit lw offset", hex: "0x332", bitWidth: 12, want: "001100110010"},
		{name: "12-bit sw offset", hex: "0x00a", bitWidth: 12, want: "000000001010"},
		{name: "20-bit lui", hex: "0x003d1", bitWidth: 20, want: "00000000001111010001"},
		{name: "zero", hex: "0x0", bitWidth: 12, want: "000000000000"},
		{name: "negative fits", hex: "-0x1", bitWidth: 12, want: "111111111111"},
		{name: "max positive 12-bit", hex: "0x7ff", bitWidth: 12, want: "011111111111"},
		{name: "min negative 12-bit", hex: "-0x800", bitWidth: 12, want: "100000000000"},
		{name: "overflow positive", hex: "0x800", bitWidth: 12, wantErr: true},
		{name: "overflow negative", hex: "-0x801", bitWidth: 12, wantErr: true},
		{name: "invalid hex", hex: "0xZZ", bitWidth: 12, wantErr: true},
		{name: "invalid bit width", hex: "0x1", bitWidth: 0, wantErr: true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := HexImmediateToBinary(tt.hex, tt.bitWidth)
			if tt.wantErr {
				if err == nil {
					t.Fatalf("HexImmediateToBinary(%q, %d) error = nil, want error", tt.hex, tt.bitWidth)
				}
				return
			}
			if err != nil {
				t.Fatalf("HexImmediateToBinary(%q, %d) error = %v", tt.hex, tt.bitWidth, err)
			}
			if got != tt.want {
				t.Fatalf("HexImmediateToBinary(%q, %d) = %q, want %q", tt.hex, tt.bitWidth, got, tt.want)
			}
		})
	}
}
