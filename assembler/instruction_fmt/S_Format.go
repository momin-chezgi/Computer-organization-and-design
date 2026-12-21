package instruction_fmt

import (
	"assembler/theInterface"
	"fmt"
	"strings"
)

// S type format
// name: [imm[11:5], 	rs2,		 rs1,	 funct3,	 imm[4:0], 	opcode]
// range: [31:25, 		24:20, 		19:15, 	14:12, 			11:7,	 6:0]
type S_Type struct {
	Imm1   string
	Rs2    string
	Rs1    string
	Funct3 string
	Imm2   string
	// We don't make a new field for OpCode
	// because there is just one OpCode for S-Format instructions
}

const (
	s_opCode = "0100011"
)

func (st S_Type) Concatenate() (string, error) {
	if len(st.Imm1) != 7 ||
		len(st.Funct3) != 3 ||
		len(st.Rs2) != 5 ||
		len(st.Rs1) != 5 ||
		len(st.Imm2) != 5 {
		return "", theInterface.ErrInvalidLn
	}
	return (st.Imm1 + st.Rs2 + st.Rs1 + st.Funct3 + st.Imm2 + s_opCode), nil
}

func (st *S_Type) UpdateWithStr(in string) error {
	if st == nil {
		return fmt.Errorf("cannot update a nil S-format instruction")
	}

	// Remove leading/trailing spaces and split the mnemonic from the operands.
	parts := strings.SplitN(strings.TrimSpace(in), " ", 2)
	if len(parts) != 2 {
		return theInterface.ErrMalformedInput
	}
	mnemonic := strings.TrimSpace(parts[0])
	if mnemonic != "sw" {
		return theInterface.ErrOptionNotSupported
	}

	// The operand part should look like: "x25 , 0x00a ( x21 )"
	// We split by comma to separate rs2 from the offset(base) part.
	operands := strings.Split(parts[1], ",")
	if len(operands) != 2 {
		return theInterface.ErrMalformedInput
	}

	rs2Str := strings.TrimSpace(operands[0])
	rs2Bin, ok := theInterface.Reg2Bin[rs2Str]
	if !ok {
		return theInterface.ErrRegNotSupported
	}

	// Parse the offset(base) part: e.g., "0x00a ( x21 )"
	offsetBase := strings.TrimSpace(operands[1])
	// Split on '(' to separate offset and base register.
	partsOffsetBase := strings.Split(offsetBase, "(")
	if len(partsOffsetBase) != 2 {
		return theInterface.ErrMalformedInput
	}
	immStr := strings.TrimSpace(partsOffsetBase[0])
	baseStr := strings.TrimSpace(strings.TrimSuffix(partsOffsetBase[1], ")"))
	rs1Bin, ok := theInterface.Reg2Bin[baseStr]
	if !ok {
		return theInterface.ErrRegNotSupported
	}

	// Accept binary immediate (existing behavior) or hexadecimal immediate.
	if theInterface.ValidateBin(immStr) {
		// The immediate must be 12 bits (S-format uses imm[11:0]).
		if len(immStr) != 12 {
			return theInterface.ErrInvalidLn
		}
	} else {
		converted, err := theInterface.HexImmediateToBinary(immStr, 12)
		if err != nil {
			return theInterface.ErrMalformedInput
		}
		immStr = converted
	}

	// Split the 12-bit immediate into imm[11:5] (7 bits) and imm[4:0] (5 bits).
	imm1 := immStr[:7] // bits 11..5
	imm2 := immStr[7:] // bits 4..0

	// Fill the struct.
	st.Imm1 = imm1
	st.Rs2 = rs2Bin
	st.Rs1 = rs1Bin
	st.Imm2 = imm2
	// funct3 for sw is "010" (store word)
	st.Funct3 = "010"

	return nil
}
