package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"

	"assembler/instruction_fmt"
	"assembler/theInterface"
)

func main() {
	scanner := bufio.NewScanner(os.Stdin)
	if !scanner.Scan() {
		fmt.Fprintln(os.Stderr, "error: missing line count")
		os.Exit(1)
	}
	var n int
	if _, err := fmt.Sscanf(scanner.Text(), "%d", &n); err != nil {
		fmt.Fprintf(os.Stderr, "error: invalid line count: %v\n", err)
		os.Exit(1)
	}

	out := make([]string, 0, n)
	for i := 0; i < n; i++ {
		if !scanner.Scan() {
			fmt.Fprintf(os.Stderr, "error: expected %d lines, got %d\n", n, i)
			os.Exit(1)
		}
		line := scanner.Text()
		compiled, err := compile(line)
		if err != nil {
			fmt.Fprintf(os.Stderr, "line %d: %v\n", i, err)
			os.Exit(1)
		}
		hexOut, err := theInterface.Bin2Hex(compiled)
		if err != nil {
			fmt.Fprintf(os.Stderr, "line %d: %v\n", i, err)
			os.Exit(1)
		}
		out = append(out, hexOut)
	}
	if err := scanner.Err(); err != nil {
		fmt.Fprintf(os.Stderr, "read error: %v\n", err)
		os.Exit(1)
	}

	for _, s := range out {
		fmt.Println(s)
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

func compile(line string) (compiled string, err error) {
	colonIdx := strings.IndexByte(line, ':')
	if colonIdx < 0 {
		return "", fmt.Errorf("missing label (expected 'label:') in %q", line)
	}

	label := strings.TrimSpace(line[:colonIdx])
	if label == "" {
		return "", fmt.Errorf("empty label before ':' in %q", line)
	}

	labelNum, err := strconv.Atoi(label[1:])
	if err != nil {
		return "", theInterface.ErrMalformedInput
	}
	theInterface.ProgramCounter = labelNum - 1

	instructionPart := strings.TrimSpace(line[colonIdx+1:])
	if instructionPart == "" {
		return "", fmt.Errorf("missing instruction after label in %q", line)
	}

	fields := strings.Fields(instructionPart)
	mnemonic := fields[0]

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

	instructionType, ok := instructionFmt[mnemonic]
	if !ok {
		return "", fmt.Errorf("unknown instruction %q", mnemonic)
	}

	return Str2Machine(instructionPart, byte(instructionType))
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
	default:
		return "", fmt.Errorf("unsupported instruction type %d", instructionType)
	}

	if err := instruction.UpdateWithStr(in); err != nil {
		return "", err
	}
	return instruction.Concatenate()
}

// BinToHex converts a binary string to a lowercase "0x…" hex string.
// The binary string must have a non-zero length that is a multiple of 4,
// so a 32-bit encoding becomes "0x" plus 8 hex digits.
func Bin2Hex(s string) (string, error) {
	if len(s) == 0 || len(s)%4 != 0 {
		return "", fmt.Errorf("binary string length must be a positive multiple of 4, got %d", len(s))
	}
	v, err := strconv.ParseUint(s, 2, 64)
	if err != nil {
		return "", fmt.Errorf("invalid binary string: %w", err)
	}
	width := len(s) / 4 // number of hex digits
	return fmt.Sprintf("0x%0*x", width, v), nil
}
