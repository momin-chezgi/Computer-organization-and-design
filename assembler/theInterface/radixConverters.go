package theInterface

import (
	"fmt"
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
