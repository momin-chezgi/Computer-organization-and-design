package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"errors"
	"testing"
)

func TestITypeUpdateWithStr(t *testing.T) {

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
}

func TestITypeUpdateWithStrRejectsUnsupportedInstruction(t *testing.T) {
	var instruction instruction_fmt.I_Type
	err := instruction.UpdateWithStr("sub x1, x2, x3")
	if !errors.Is(err, theInterface.ErrOptionNotSupported) {
		t.Fatalf("UpdateWithStr() error = %v, want: ErrOptionNotSupported", err)
	}
}
