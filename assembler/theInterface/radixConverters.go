package theInterface

import (
	"fmt"
	"math"
	"slices"
	"strconv"
	"strings"
)

func HexImmediateToBinary(hex string, bitWidth int) (string, error) {
	if bitWidth < 1 || bitWidth > 64 {
		return "", fmt.Errorf("invalid bit width: %d", bitWidth)
	}

	hex = strings.TrimSpace(hex)

	// Parse the hexadecimal signed integer.
	value, err := strconv.ParseInt(hex, 0, 64)
	if err != nil {
		return "", fmt.Errorf("invalid hexadecimal immediate: %s", hex)
	}

	// Check the signed range for the requested width.
	if bitWidth < 64 {
		min := -(int64(1) << (bitWidth - 1))
		max := (int64(1) << (bitWidth - 1)) - 1

		if value < min || value > max {
			return "", fmt.Errorf(
				"immediate %s does not fit in a signed %d-bit value",
				hex, bitWidth,
			)
		}
	}

	// Convert to two's complement representation.
	bits := uint64(value)

	if bitWidth < 64 {
		mask := (uint64(1) << bitWidth) - 1
		bits &= mask
	}

	return fmt.Sprintf("%0*b", bitWidth, bits), nil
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
