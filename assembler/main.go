package main

import (
	"assembler/structure"
	"errors"
	"fmt"
	"strings"
)

func main() {
	var n int = 0
	var err error
	fmt.Scan(&n)
	out := make([]string, n)
	for i := range n {
		var line string
		fmt.Scan(&line)
		out[i], err = compile(line)
		if err != nil {
			fmt.Errorf("No %d, %w", i, err)
		}
	}
	for i := range n {
		fmt.Printf("0x%v\n", out[i])
	}
}

const (
	addInstr = iota + 1
	addiInstr
	beqInstr
	jalInstr
	jalrInstr
	luiInstr
	lwInstr
	swInstr
)

// 0123456789
// l1 : addi x20 , x15 , 0x117
// Our dispatcher function
func compile(line string) (compiled string, err error) {
	if line[0:2] == "  " {
		return "", errors.New("No label is supplied")
	}
	if line[3] != ':' {
		return "", errors.New("The standara format needed")
	}
	LastInd := strings.IndexByte(line, ' ')
	instructionStr := line[5:LastInd]
	instructionFmt := map[string]int{
		"add":  addInstr,
		"addi": addiInstr,
		"beq":  beqInstr,
		"jal":  jalInstr,
		"jalr": jalrInstr,
		"lui":  luiInstr,
		"lw":   lwInstr,
		"sw":   swInstr,
	}
	instructionType, ok := instructionFmt[instructionStr]
	if !ok {
		return "", fmt.Errorf("unknown instruction %q", instructionStr)
	}
	return Str2Machine(line, byte(instructionType))
}

func Str2Machine(in string, instructionType byte) (string, error) {
	var instruction structure.InstructionFmt
	switch instructionType {
	case addInstr:
		instruction = &structure.R_Type{}
	case addiInstr:
		instruction = &structure.I_Type{}
	case beqInstr:
		instruction = &structure.B_Type{}
	case jalInstr:
		instruction = &structure.J_Type{}
	case jalrInstr:
		instruction = &structure.I_Type{}
	case luiInstr:
		instruction = &structure.U_Type{}
	case lwInstr:
		instruction = &structure.I_Type{}
	case swInstr:
		instruction = &structure.S_Type{}
	}
	err := instruction.UpdateWithStr(in)
	if err != nil {
		return "", err
	}

	machineCode, err := instruction.Concatenate()
	if err != nil {
		return "", err
	}
	return machineCode, nil
}
