package instruction_fmt

import "assembler/theInterface"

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
		len(ut.OpCode) != 6 {
		return "", theInterface.ErrInvalidLn
	}
	return (ut.OpCode + ut.Rd + ut.Imm), nil
}

func (ut *U_Type) UpdateWithStr(in string) error {
	return nil
}
