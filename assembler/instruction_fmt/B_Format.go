package instruction_fmt

import "assembler/theInterface"

// B type format
// name: [imm[12|10:5],		 rs2,		 rs1,	 funct3,	 imm[4:1|11],	 opcode]
// range: [31:25,			24:20,		19:15,		14:12,		11:7,		6:0]
type B_Type struct {
	Imm1   string
	Rs2    string
	Rs1    string
	Funct3 string
	Imm2   string
}

const (
	b_opCode = "1100011"
)

func (bt B_Type) Concatenate() (string, error) {
	if len(bt.Imm1) != 7 ||
		len(bt.Rs2) != 5 ||
		len(bt.Rs1) != 5 ||
		len(bt.Funct3) != 3 ||
		len(bt.Imm2) != 5 {
		return "", theInterface.ErrInvalidLn
	}
	return (b_opCode + bt.Imm2 + bt.Funct3 + bt.Rs1 + bt.Rs2 + bt.Imm1), nil
}

func (rt *B_Type) UpdateWithStr(in string) error {
	return nil
}
