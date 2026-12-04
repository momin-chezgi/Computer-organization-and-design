package main

import (
	"assembler/add"
	"assembler/addi"
	"assembler/beq"
	"assembler/jal"
	"assembler/lui"
	"assembler/lw"
	"assembler/sw"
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
	instruction := line[5:LastInd]
	refersTo := map[string]func(string) (string, error){
		"add":  add.Str2Machine,
		"addi": addi.Str2Machine,
		"beq":  beq.Str2Machine,
		"jal":  jal.Str2Machine,
		"jalr": jal.Str2Machine,
		"lui":  lui.Str2Machine,
		"lw":   lw.Str2Machine,
		"sw":   sw.Str2Machine,
	}
	compiled, err = refersTo[instruction](line[5:])
	return compiled, err
}
