package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"errors"
	"testing"
)

func TestJTypeUpdateWithStr(t *testing.T) {
	var instruction instruction_fmt.J_Type
	input := "\t\n jal x0 , l5 \t\n"
	if err := instruction.UpdateWithStr(input); err != nil {
		t.Fatalf("UpdateWithStr() error = %v", err)
	}

	want := instruction_fmt.J_Type{
		Imm: "00000000000000001000",
		Rd:  "00000",
	}
	// 0 | 000 0001 000 | 0 | 0000 0000 | 0000 0 | 110 1111
	// 20| 10:1     	|11|	19:12	|	rd   | opCode
	if instruction != want {
		t.Errorf("UpdateWithStr() = got: %#v, want: %#v", instruction, want)
	}

	got, err := instruction.Concatenate()
	if err != nil {
		t.Fatalf("Concatenate() error = %v", err)
	}
	if want := "00000001000000000000000001101111"; got != want {
		t.Errorf("Concatenate() = %q, want %q", got, want)
	}
}

func TestJTypeUpdateWithStrRejectsInvalidInputWithoutUpdating(t *testing.T) {
	tests := []struct {
		name string
		in   string
	}{
		{name: "missing comma", in: "jal x0  l5"},
		{name: "extra operand", in: "jal x0 , l5, x3, x4"},
		{name: "invalid register", in: "jal x32 , l5"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			instruction := instruction_fmt.J_Type{}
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

func TestJTypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.J_Type
	err := instruction.UpdateWithStr("sub x1, x2")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want: ErrOptionNotSupported", err)
	}
}
