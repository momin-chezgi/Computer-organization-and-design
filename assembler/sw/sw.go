package sw

import "assembler/structure"

// S type instruction

func Str2Machine(in string) (string, error) {
	err := validate()
	if err != nil {
		return "", err
	}

}

func str2struct(in string) structure.S_Type
