package structure

import "errors"

const (
	r_opCode = "0110011"
	// For I-format, there are more than one OpCodes
	s_opCode = "0100011"
	b_opCode = "1100011"
	j_opCode = "1101111"
	// for U-format, there are more than one OpCodes

	"x0"  = "00000"
	"x1"  = "00001"
	"x2"  = "00010"
	"x3"  = "00011"
	"x4"  = "00100"
	"x5"  = "00101"
	"x6"  = "00110"
	"x7"  = "00111"
	"x8"  = "01000"
	"x9"  = "01001"
	"x10" = "01010"
	"x11" = "01011"
	"x12" = "01100"
	"x13" = "01101"
	"x14" = "01110"
	"x15" = "01111"
	"x16" = "10000"
	"x17" = "10001"
	"x18" = "10010"
	"x19" = "10011"
	"x20" = "10100"
	"x21" = "10101"
	"x22" = "10110"
	"x23" = "10111"
	"x24" = "11000"
	"x25" = "11001"
	"x26" = "11010"
	"x27" = "11011"
	"x28" = "11100"
	"x29" = "11101"
	"x30" = "11110"
	"x31" = "11111"
)

var (
	errInvalidLn = errors.New("The length of the field is invalid")
)

type InstructionFmt interface {
	// Concatenate() method just checks the length of each field.
	// It doesn't check the logical accuracy of the answer
	Concatenate() (string, error)
	// UpdateWithStr() updates the instruct format from the given string
	// The string should not contain the lable and the values should be binary
	UpdateWithStr(in string) error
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

func (rt *R_Type) UpdateWithStr(in string) error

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

func (it *I_Type) UpdateWithStr(in string) error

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

func (st *S_Type) UpdateWithStr(in string) error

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

func (bt B_Type) Concatenate() (string, error) {
	if len(bt.Imm1) != 7 ||
		len(bt.Rs2) != 5 ||
		len(bt.Rs1) != 5 ||
		len(bt.Funct3) != 3 ||
		len(bt.Imm2) != 5 {
		return "", errInvalidLn
	}
	return (b_opCode + bt.Imm2 + bt.Funct3 + bt.Rs1 + bt.Rs2 + bt.Imm1), nil
}

func (rt *B_Type) UpdateWithStr(in string) error

// J type format:
//  word = imm[20|10:1|11|19:12] (20b) | rd (5b) | opcode (7b); Imm is imm[20:1] MSB-first (imm[0] implicit 0).
type J_Type struct {
	Imm string
	Rd  string
}

func (jt J_Type) Concatenate() (string, error) {
	if len(jt.Imm) != 20 || len(jt.Rd) != 5 || len(j_opCode) != 7 {
		return "", errInvalidLn
	}
	// Rearrange imm[20:1] (MSB-first) into J-type layout:
	// imm[20] | imm[10:1] | imm[11] | imm[19:12]
	imm := jt.Imm[0:1] + // imm[20]      (sign)
		jt.Imm[10:20] + // imm[10:1]    (10 bits)
		jt.Imm[9:10] + // imm[11]      (1 bit)
		jt.Imm[1:9] // imm[19:12]   (8 bits)

	// Final layout (MSB → LSB): imm-part | rd | opcode
	return imm + jt.Rd + j_opCode, nil // 20 + 5 + 7 = 32 bits
}

func (jt *J_Type) UpdateWithStr(in string) error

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
		return "", errInvalidLn
	}
	return (ut.OpCode + ut.Rd + ut.Imm), nil
}

func (ut *U_Type) UpdateWithStr(in string) error
