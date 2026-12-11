package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"errors"
	"testing"
)

func TestUTypeUpdateWithStr(t *testing.T) {
	tests := []struct {
		name string
		in   string
		want string
	}{
		{
			name: "load upper immediate",
			in:   "lui x5 , 00000000000000000001", // imm = 1 (20 bits)
			want: "00000000000000000001001010110111",
		},
		{
			name: "lui with larger immediate",
			in:   "lui x1 , 11111111111111111111",
			want: "11111111111111111111000010110111",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.U_Type
			if err := instruction.UpdateWithStr(tt.in); err != nil {
				t.Fatalf("UpdateWithStr() error = %v", err)
			}
			got, err := instruction.Concatenate()
			if err != nil {
				t.Fatalf("Concatenate() error = %v", err)
			}
			if got != tt.want {
				t.Errorf("Concatenate() = %q, want %q", got, tt.want)
			}
		})
	}
}

func TestUTypeUpdateWithStrRejectsInvalidInput(t *testing.T) {
	tests := []struct {
		name string
		in   string
	}{
		{name: "missing comma", in: "lui x5 00000000000000000001"},
		{name: "extra operand", in: "lui x5 , 00000000000000000001, x1"},
		{name: "invalid rd register", in: "lui x32 , 00000000000000000001"},
		{name: "immediate not binary", in: "lui x5 , 0x003d1"},
		{name: "immediate wrong length", in: "lui x5 , 101"},
		{name: "unsupported mnemonic", in: "auipc x5 , 00000000000000000001"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.U_Type
			before := instruction
			if err := instruction.UpdateWithStr(tt.in); err == nil {
				t.Fatal("UpdateWithStr() error = nil, want an error")
			}
			if instruction != before {
				t.Errorf("UpdateWithStr() changed instruction to %#v on error", instruction)
			}
		})
	}
}

func TestUTypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.U_Type
	err := instruction.UpdateWithStr("auipc x5 , 00000000000000000001")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want ErrOptionNotSupported", err)
	}
}
