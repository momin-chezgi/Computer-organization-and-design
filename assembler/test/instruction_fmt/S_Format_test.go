package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"errors"
	"testing"
)

func TestSTypeUpdateWithStr(t *testing.T) {
	tests := []struct {
		name string
		in   string
		want string
	}{
		{
			name: "store word",
			in:   "sw x25 , 000000000101 ( x21 )",
			want: "00000001100110101010001010100011",
		},
		{
			name: "store word with larger immediate",
			in:   "sw x1 , 111111111111 ( x2 )",
			want: "11111110000100010010111110100011",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.S_Type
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

func TestSTypeUpdateWithStrRejectsInvalidInput(t *testing.T) {
	tests := []struct {
		name string
		in   string
	}{
		{name: "missing comma", in: "sw x1 000000000101 ( x2 )"},
		{name: "extra operand", in: "sw x1 , 000000000101 ( x2 ), x3"},
		{name: "invalid rs2 register", in: "sw x32 , 000000000101 ( x2 )"},
		{name: "invalid rs1 register", in: "sw x1 , 000000000101 ( x32 )"},
		{name: "immediate not binary", in: "sw x1 , 0x00a ( x2 )"},
		{name: "immediate wrong length", in: "sw x1 , 101 ( x2 )"},
		{name: "unsupported mnemonic", in: "sd x1 , 000000000101 ( x2 )"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.S_Type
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

func TestSTypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.S_Type
	err := instruction.UpdateWithStr("sd x1 , 000000000101 ( x2 )")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want ErrOptionNotSupported", err)
	}
}
