package instruction_fmt

import (
	"assembler/theInterface"
	"fmt"
	"strconv"
	"strings"
)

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
	return (bt.Imm1 + bt.Rs2 + bt.Rs1 + bt.Funct3 + bt.Imm2 + b_opCode), nil
}

func (bt *B_Type) UpdateWithStr(in string) error {
	if bt == nil {
		return fmt.Errorf("cannot update a nil B-format instruction")
	}

	parts := strings.Split(in, ",")
	if len(parts) != 3 {
		return theInterface.ErrMalformedInput
	}

	head := strings.Fields(strings.TrimSpace(parts[0]))
	if len(head) != 2 || head[0] != "beq" {
		return theInterface.ErrMalformedInput
	}

	rs1, ok := theInterface.Reg2Bin[head[1]]
	if !ok {
		return theInterface.ErrRegNotSupported
	}

	rs2Name := strings.TrimSpace(parts[1])
	rs2, ok := theInterface.Reg2Bin[rs2Name]
	if !ok {
		return theInterface.ErrRegNotSupported
	}

	target := strings.TrimSpace(parts[2])
	if len(target) < 2 || target[0] != 'l' {
		return theInterface.ErrInvalidLabel
	}

	targetIndex, err := strconv.Atoi(target[1:])
	if err != nil || targetIndex < 1 {
		return theInterface.ErrInvalidLabel
	}

	// Temporary convention: current instruction is l1.
	offset := int64(targetIndex-1-theInterface.ProgramCounter) * 4

	// B-type branch offsets are signed 13-bit byte offsets.
	if offset < -4096 || offset > 4094 {
		return theInterface.ErrIntOverFlow
	}

	// imm[12:1], with bit 0 implicitly zero.
	imm := fmt.Sprintf("%013b", uint64(offset)&0x1FFF)

	// Split the immediate according to the B-type layout.
	imm1 := imm[0:1] + imm[2:8]  // imm[12] | imm[10:5]
	imm2 := imm[8:12] + imm[1:2] // imm[4:1] | imm[11]

	// Update only after successful validation.
	*bt = B_Type{
		Imm1:   imm1,
		Rs2:    rs2,
		Rs1:    rs1,
		Funct3: "000", // beq
		Imm2:   imm2,
	}

	return nil
}
