package instruction_fmt

import "assembler/theInterface"

// J type format:
//  word = imm[20|10:1|11|19:12] (20b) | rd (5b) | opcode (7b); Imm is imm[20:1] MSB-first (imm[0] implicit 0).
type J_Type struct {
	Imm string
	Rd  string
}

const (
	j_opCode = "1101111"
)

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
//jal x0 , l5
func (jt *J_Type) UpdateWithStr(in string) error {

}
