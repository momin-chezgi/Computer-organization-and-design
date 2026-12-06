package instruction_fmt

import "assembler/theInterface"

// R type format
// name: 	[funct7,	rs2,	 rs1,	funct3,		rd,		opcode]
// range: [31:25.	24:20,		19:15,	14:12,		11:7,	6:0]
type R_Type struct {
	Funct7 string
	Rs2    string
	Rs1    string
	Funct3 string
	Rd     string
	// We don't make a new field for OpCode
	// because there is just one OpCode for R-Format instructions
}

const (
	r_opCode = "0110011"
)

func (rt R_Type) Concatenate() (string, error) {
	if len(rt.Funct7) != 7 ||
		len(rt.Funct3) != 3 ||
		len(rt.Rs2) != 5 ||
		len(rt.Rs1) != 5 ||
		len(rt.Rd) != 5 {
		return "", theInterface.ErrInvalidLn
	}
	return (r_opCode + rt.Rd + rt.Funct3 + rt.Rs1 + rt.Rs2 + rt.Funct7), nil
}

func (rt *R_Type) UpdateWithStr(in string) error
