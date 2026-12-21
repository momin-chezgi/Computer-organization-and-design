package instruction_fmt

import (
	"fmt"
	"strings"

	"assembler/theInterface"
)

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

var rInstructions = map[string]R_Type{
	"add": {Funct7: "0000000", Funct3: "000"},
}

func (rt R_Type) Concatenate() (string, error) {
	if len(rt.Funct7) != 7 ||
		len(rt.Funct3) != 3 ||
		len(rt.Rs2) != 5 ||
		len(rt.Rs1) != 5 ||
		len(rt.Rd) != 5 {
		return "", theInterface.ErrInvalidLn
	}
	return (rt.Funct7 + rt.Rs2 + rt.Rs1 + rt.Funct3 + rt.Rd + r_opCode), nil
}

// sample:
// `add x28 , x20 , x25`
func (rt *R_Type) UpdateWithStr(in string) error {
	if rt == nil {
		return fmt.Errorf("cannot update a nil R-format instruction")
	}

	parts := strings.Split(in, ",")
	if len(parts) != 3 {
		return fmt.Errorf("invalid R-format instruction %q: expected three comma-separated operands", in)
	}

	head := strings.Fields(strings.TrimSpace(parts[0]))
	if len(head) != 2 {
		return fmt.Errorf("invalid R-format instruction %q: expected a mnemonic and destination register", in)
	}

	definition, ok := rInstructions[head[0]]
	if !ok {
		return fmt.Errorf("%w: %q", theInterface.ErrOptionNotSupported, head[0])
	}

	registers := [3]string{head[1]}
	for i, part := range parts[1:] {
		fields := strings.Fields(part)
		if len(fields) != 1 {
			return fmt.Errorf("invalid R-format instruction %q: expected one register per operand", in)
		}
		registers[i+1] = fields[0]
	}

	rd, ok := theInterface.Reg2Bin[registers[0]]
	if !ok {
		return fmt.Errorf("invalid destination register %q", registers[0])
	}
	rs1, ok := theInterface.Reg2Bin[registers[1]]
	if !ok {
		return fmt.Errorf("invalid source register %q", registers[1])
	}
	rs2, ok := theInterface.Reg2Bin[registers[2]]
	if !ok {
		return fmt.Errorf("invalid source register %q", registers[2])
	}

	definition.Rd = rd
	definition.Rs1 = rs1
	definition.Rs2 = rs2
	*rt = definition
	return nil
}
