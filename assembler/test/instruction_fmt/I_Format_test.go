package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"errors"
	"testing"
)

func TestITypeUpdateWithStr(t *testing.T) {
	var testcases = []struct {
		name string
		in   string
		want string
	}{
		{
			name: "add immediate",
			in:   "addi x9 , x6 , 011000000000",
			want: "01100000000000110000010010010011",
		},
		{
			name: "jump and link register",
			in:   "jalr x1 , 00011001( x25 )",
			//0001100111001000000011100111
			want: "0001100111001000000011100111",
		},
		{
			name: "load word",
			in:   "lw x0 , 001100110010( x25 )",
			want: "00110011001011001010000000000011",
		},
	}
	for _, tt := range testcases {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.I_Type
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

func TestITypeUpdateWithStrRejectsInvalidInputWithoutUpdating(t *testing.T) {
	tests := []struct {
		name string
		in   string
	}{
		{name: "missing comma for add immediate", in: "addi x9 , x6  1100"},
		{name: "extra operand for add immediate", in: "addi x0 x9 , x6 , 11000, x4"},
		{name: "invalid register for add immediate", in: "addi x32 , x9, l5"},

		{name: "missing comma for jump-and-link register", in: "jalr x1 , 11001 ( x25 )"},
		{name: "extra operand for jump-and-link register", in: "jalr x0 , 11001 ( x25 ), x2"},
		{name: "invalid register for jump-and-link register", in: "jalr x33, 11001 ( x25 )"},

		{name: "missing comma for load word", in: "lw x0  111110 ( x25 )"},
		{name: "extra operand for load word", in: "lw x0 ,, 111110 ( x25 )"},
		{name: "invalid register for load word", in: "lw x32 , 111110 ( x25 )"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var instruction instruction_fmt.I_Type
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

func TestITypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.I_Type
	err := instruction.UpdateWithStr("sub x1, x2, x3")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want: ErrOptionNotSupported", err)
	}
}
