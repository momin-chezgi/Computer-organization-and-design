package theInterface

import (
	"errors"
	"math"
	"slices"
	"strconv"
)

const ()

var (
	// for U-format, there are more than one OpCodes
	Reg2Bin = map[string]string{
		"x0":  "00000",
		"x1":  "00001",
		"x2":  "00010",
		"x3":  "00011",
		"x4":  "00100",
		"x5":  "00101",
		"x6":  "00110",
		"x7":  "00111",
		"x8":  "01000",
		"x9":  "01001",
		"x10": "01010",
		"x11": "01011",
		"x12": "01100",
		"x13": "01101",
		"x14": "01110",
		"x15": "01111",
		"x16": "10000",
		"x17": "10001",
		"x18": "10010",
		"x19": "10011",
		"x20": "10100",
		"x21": "10101",
		"x22": "10110",
		"x23": "10111",
		"x24": "11000",
		"x25": "11001",
		"x26": "11010",
		"x27": "11011",
		"x28": "11100",
		"x29": "11101",
		"x30": "11110",
		"x31": "11111",
	}
	ErrInvalidLn          = errors.New("The length of the field is invalid")
	ErrOptionNotSupported = errors.New("This option is not supported")
	ErrRegNotSupported    = errors.New("This register is not supported")
	ErrInvalidLabel       = errors.New("Invalid label name or format!")
	ErrIntOverFlow        = errors.New("The integer is bigger than what we expected")
	ErrMalformedInput     = errors.New("Malformed input")
)

type InstructionFmt interface {
	// Concatenate() method just checks the length of each field.
	// It doesn't check the logical accuracy of the answer
	Concatenate() (string, error)
	// UpdateWithStr() updates the instruct format from the given string
	// The string should not contain the lable and the values should be binary
	UpdateWithStr(in string) error
}

func Dec2Bin(n int, bitNum int) (string, error) {
	if n >= int(math.Pow(2.0, float64(bitNum))) {
		return "", ErrIntOverFlow
	}
	i := n
	var out []byte
	for i > 0 {
		out = append(out, []byte(strconv.Itoa(i%2))...)
		i /= 2
	}
	for len(out) < 20 {
		out = append(out, '0')
	}
	slices.Reverse(out)
	return string(out), nil
}

func ValidateBin(s string) bool {
	for _, sub := range s {
		if sub != '0' && sub != '1' {
			return false
		}
	}
	return true
}
