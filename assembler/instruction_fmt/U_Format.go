package instruction_fmt

import (
	"assembler/theInterface"
	"fmt"
	"strings"
)

// U type format
// names:  [imm[31:12],		 rd,	 opcode]
// ranges: [31:12,			11:7,		6:0]
type U_Type struct {
	Imm    string
	Rd     string
	OpCode string
}

func (ut U_Type) Concatenate() (string, error) {
	if len(ut.Imm) != 20 ||
		len(ut.Rd) != 5 ||
		len(ut.OpCode) != 7 {
		return "", theInterface.ErrInvalidLn
	}
	return (ut.Imm + ut.Rd + ut.OpCode), nil
}

func (ut *U_Type) UpdateWithStr(in string) error {
	if ut == nil {
		return fmt.Errorf("cannot update a nil U-format instruction")
	}

	// Split mnemonic and operands.
	parts := strings.SplitN(strings.TrimSpace(in), " ", 2)
	if len(parts) != 2 {
		return theInterface.ErrMalformedInput
	}
	mnemonic := strings.TrimSpace(parts[0])
	if mnemonic != "lui" {
		return theInterface.ErrOptionNotSupported
	}

	// Operands: "x5 , 0x003d1"
	operands := strings.Split(parts[1], ",")
	if len(operands) != 2 {
		return theInterface.ErrMalformedInput
	}

	rdStr := strings.TrimSpace(operands[0])
	rdBin, ok := theInterface.Reg2Bin[rdStr]
	if !ok {
		return theInterface.ErrRegNotSupported
	}

	immStr := strings.TrimSpace(operands[1])
	// Accept binary immediate (existing behavior) or hexadecimal immediate.
	if theInterface.ValidateBin(immStr) {
		// U-format immediate is 20 bits.
		if len(immStr) != 20 {
			return theInterface.ErrInvalidLn
		}
	} else {
		converted, err := theInterface.HexImmediateToBinary(immStr, 20)
		if err != nil {
			return theInterface.ErrMalformedInput
		}
		immStr = converted
	}

	ut.Imm = immStr
	ut.Rd = rdBin
	// Opcode for lui is "0110111" (7 bits).
	ut.OpCode = "0110111"

	return nil
}
