package structure

import "errors"

const (
	r_opCode = "0110011"
	// For I-format, there are two OpCodes
	s_opCode = "0100011"
)

var (
	errInvalidLn = errors.New("The length of the field is invalid")
)

// `Concatenate` method just checks the length of each field.
// It doesn't check the logical accuracy of the answer
type InstructionFmt interface {
	Concatenate() (string, error)
}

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

func (rt R_Type) Concatenate() (string, error) {
	if len(rt.Funct7) != 7 ||
		len(rt.Funct3) != 3 ||
		len(rt.Rs2) != 5 ||
		len(rt.Rs1) != 5 ||
		len(rt.Rd) != 5 {
		return "", errInvalidLn
	}
	return (r_opCode + rt.Rd + rt.Funct3 + rt.Rs1 + rt.Rs2 + rt.Funct7), nil
}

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

func (it I_Type) Concatenate() (string, error) {
	if len(it.Imm) != 12 ||
		len(it.Funct3) != 3 ||
		len(it.Rs1) != 5 ||
		len(it.Rd) != 5 ||
		len(it.OpCode) != 7 {
		return "", errInvalidLn
	}
	return (s_opCode + it.Rd + it.Funct3 + it.Rs1 + it.Imm), nil
}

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

func (st S_Type) Concatenate() (string, error) {
	if len(st.Imm1) != 7 ||
		len(st.Funct3) != 3 ||
		len(st.Rs2) != 5 ||
		len(st.Rs1) != 5 ||
		len(st.Imm2) != 5 {
		return "", errInvalidLn
	}
	return (s_opCode + st.Imm2 + st.Funct3 + st.Rs1 + st.Rs2 + st.Imm1), nil
}
