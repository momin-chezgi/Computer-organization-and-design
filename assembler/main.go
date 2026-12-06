package main

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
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
	var instruction theInterface.InstructionFmt
	switch instructionType {
	case addInstr:
		instruction = &instruction_fmt.R_Type{}
	case addiInstr:
		instruction = &instruction_fmt.I_Type{}
	case beqInstr:
		instruction = &instruction_fmt.B_Type{}
	case jalInstr:
		instruction = &instruction_fmt.J_Type{}
	case jalrInstr:
		instruction = &instruction_fmt.I_Type{}
	case luiInstr:
		instruction = &instruction_fmt.U_Type{}
	case lwInstr:
		instruction = &instruction_fmt.I_Type{}
	case swInstr:
		instruction = &instruction_fmt.S_Type{}
	}
	err := instruction.UpdateWithStr(in)
	if err != nil {
		return "", err
	}

	out, err := instruction.Concatenate()
	if err != nil {
		return "", err
	}
	return out, nil
}
