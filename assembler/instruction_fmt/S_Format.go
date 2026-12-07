package instruction_fmt

import "assembler/theInterface"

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
	return (s_opCode + st.Imm2 + st.Funct3 + st.Rs1 + st.Rs2 + st.Imm1), nil
}

func (st *S_Type) UpdateWithStr(in string) error {
	return nil
}
