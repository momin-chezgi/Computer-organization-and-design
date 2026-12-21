package instruction_fmt_test

import (
	"errors"
	"testing"

	"assembler/instruction_fmt"
	"assembler/theInterface"
)

func TestRTypeUpdateWithStr(t *testing.T) {
	var instruction instruction_fmt.R_Type
	if err := instruction.UpdateWithStr("  add   x28 ,  x20, x25  "); err != nil {
		t.Fatalf("UpdateWithStr() error = %v", err)
	}

	want := instruction_fmt.R_Type{
		Funct7: "0000000",
		Rs2:    "11001",
		Rs1:    "10100",
		Funct3: "000",
		Rd:     "11100",
	}
	if instruction != want {
		t.Errorf("UpdateWithStr() = %#v, want %#v", instruction, want)
	}

	got, err := instruction.Concatenate()
	if err != nil {
		t.Fatalf("Concatenate() error = %v", err)
	}
	if want := "01100111110000010100110010000000"; got != want {
		t.Errorf("Concatenate() = %q, want %q", got, want)
	}
}

func TestRTypeUpdateWithStrRejectsInvalidInputWithoutUpdating(t *testing.T) {
	tests := []struct {
		name string
		in   string
	}{
		{name: "missing comma", in: "add x1 x2, x3"},
		{name: "extra operand", in: "add x1, x2, x3, x4"},
		{name: "invalid register", in: "add x32, x2, x3"},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			instruction := instruction_fmt.R_Type{Funct7: "before"}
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

func TestRTypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.R_Type
	err := instruction.UpdateWithStr("sub x1, x2, x3")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want ErrOptionNotSupported", err)
	}
}
