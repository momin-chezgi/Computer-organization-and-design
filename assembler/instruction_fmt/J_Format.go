package instruction_fmt

import (
	"assembler/theInterface"
	"fmt"
	"strconv"
	"strings"
)

// J type format:
//
//	word = imm[20|10:1|11|19:12] (20b) | rd (5b) | opcode (7b); Imm is imm[20:1] MSB-first (imm[0] implicit 0).
type J_Type struct {
	Imm string
	Rd  string
}

const (
	j_opCode = "1101111"
)

var jInstructions = map[string]J_Type{
	"jal": {Imm: "", Rd: ""},
}

func (jt J_Type) Concatenate() (string, error) {
	if len(jt.Imm) != 20 || len(jt.Rd) != 5 || len(j_opCode) != 7 {
		return "", theInterface.ErrInvalidLn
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

// sample:
// jal x0 , l5
func (jt *J_Type) UpdateWithStr(in string) error {
	if jt == nil {
		return fmt.Errorf("cannot update a nil R-format instruction")
	}

	parts := strings.Split(in, ",")
	if len(parts) != 2 {
		return fmt.Errorf("invalid J-format instruction %q: expected three comma-separated operands", in)
	}

	head := strings.Fields(strings.TrimSpace(parts[0]))
	if len(head) != 2 {
		return fmt.Errorf("invalid R-format instruction %q: expected a mnemonic and destination register", in)
	}

	definition, ok := jInstructions[head[0]]
	if !ok {
		return fmt.Errorf("%w: %q", theInterface.ErrOptionNotSupported, head[0])
	}

	rd, ok := theInterface.Reg2Bin[head[1]]
	if !ok {
		return fmt.Errorf("invalid destination register %q", rd)
	}
	labelInt, err := strconv.Atoi(strings.TrimSpace(parts[1])[1:])
	if err != nil {
		return theInterface.ErrInvalidLabel
	}

	half := 2 * (labelInt - 1 - theInterface.ProgramCounter)
	if half < -(1<<19) || half > (1<<19)-1 {
		return theInterface.ErrIntOverFlow
	}
	binIntLabel := fmt.Sprintf("%020b", uint32(half)&0xFFFFF)

	definition.Rd = rd
	definition.Imm = binIntLabel
	*jt = definition
	return nil
}
