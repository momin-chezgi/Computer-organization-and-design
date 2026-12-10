package instruction_fmt

import (
	"assembler/theInterface"
	"fmt"
	"strings"
)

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
	return (it.Imm + it.Rs1 + it.Funct3 + it.Rd + it.OpCode), nil
}

func (it *I_Type) UpdateWithStr(in string) error {
	if it == nil {
		return fmt.Errorf("cannot update a nil R-format instruction")
	}
	head := strings.Split(in, " ")[0]
	switch head {
	case "addi":
		splitted := strings.Split(in, ",")
		if len(splitted) < 3 {
			return theInterface.ErrInvalidLn
		}
		secondPart := strings.Split(splitted[0], " ")[1]
		rd, ok := theInterface.Reg2Bin[strings.TrimSpace(secondPart)]
		if !ok {
			return theInterface.ErrMalformedInput
		}
		rs, ok := theInterface.Reg2Bin[strings.TrimSpace(splitted[1])]
		if !ok {
			return theInterface.ErrMalformedInput
		}
		// by the time it gives the binary format of immediate
		imm := strings.TrimSpace(splitted[2])
		if ok := theInterface.ValidateBin(imm); !ok {
			return theInterface.ErrMalformedInput
		}
		it.Rd = rd
		it.Rs1 = rs
		it.Imm = imm
		it.OpCode = "0010011"
		it.Funct3 = "000"
		return nil
	case "jalr":
		// For Jalr, we need its pc
		// then we add pc and 4
		err := it.offsetFormats(in)
		if err != nil {
			return err
		}
		it.OpCode = "1100111"
		it.Funct3 = "000"
		return nil
	case "lw":
		err := it.offsetFormats(in)
		if err != nil {
			return err
		}
		it.OpCode = "0000011"
		it.Funct3 = "010"
		return nil
	}
	return theInterface.ErrOptionNotSupported
}

func (it *I_Type) offsetFormats(in string) error {
	splitted := strings.Split(in, ",")
	if len(splitted) < 2 {
		return theInterface.ErrMalformedInput
	}
	head := splitted[0]
	offset := strings.TrimSpace(strings.Split(splitted[1], "(")[0])
	rs := strings.TrimSpace(strings.Split(strings.Split(splitted[1], "(")[1], ")")[0])
	rd := strings.Split(head, " ")[1]

	rsBin, ok := theInterface.Reg2Bin[rs]
	if !ok {
		return theInterface.ErrMalformedInput
	}
	rdBin, ok := theInterface.Reg2Bin[rd]
	if !ok {
		return theInterface.ErrMalformedInput
	}
	// some validation checks...
	it.Imm = offset
	it.Rs1 = rsBin
	it.Rd = rdBin
	return nil
}
