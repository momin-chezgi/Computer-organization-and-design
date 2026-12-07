package instruction_fmt

import "assembler/theInterface"

// I type format
// name: [imm[11:0],	 rs1,	 funct3,	rd,		 opcode]
// range: [31:20, 		19:15,	14:12,		11:7, 	6:0]
type I_Type struct {
	Imm    string
	Rs1    string
	Funct3 string
	Rd     string
	OpCode string
}

// For I-format, there are more than one OpCodes

func (it I_Type) Concatenate() (string, error) {
	if len(it.Imm) != 12 ||
		len(it.Funct3) != 3 ||
		len(it.Rs1) != 5 ||
		len(it.Rd) != 5 ||
		len(it.OpCode) != 7 {
		return "", theInterface.ErrInvalidLn
	}
	return (it.OpCode + it.Rd + it.Funct3 + it.Rs1 + it.Imm), nil
}

func (it *I_Type) UpdateWithStr(in string) error {
	return nil
}
