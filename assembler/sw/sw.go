package sw

import "assembler/structure"

// S type instruction

func Str2Machine(in string, instructionType byte) (string, error) {
	instruction, err := str2struct(in, instructionType)
	if err != nil {
		return "", err
	}
	machineCode, err := instruction.Concatenate()
	if err != nil {
		return "", err
	}
	return machineCode, nil
}

func str2struct(in string, instructionType byte) (structure.S_Type, error)
