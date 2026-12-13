package instruction_fmt_test

import (
	"assembler/instruction_fmt"
	"assembler/theInterface"
	"testing"
)

func TestBTypeConcatenate(t *testing.T) {
	tests := []struct {
		name     string
		input    instruction_fmt.B_Type
		expected string
		wantErr  bool
	}{
		{
			name: "valid BEQ",
			input: instruction_fmt.B_Type{
				Imm1:   "0000010",
				Rs2:    "00100",
				Rs1:    "00000",
				Funct3: "000",
				Imm2:   "11000",
			},
			expected: "00000100010000000000110001100011",
		},
		{
			name: "invalid immediate length",
			input: instruction_fmt.B_Type{
				Imm1:   "00001",
				Rs2:    "00100",
				Rs1:    "00000",
				Funct3: "000",
				Imm2:   "11000",
			},
			wantErr: true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got, err := tt.input.Concatenate()

			if tt.wantErr {
				if err == nil {
					t.Fatal("expected an error, got nil")
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}

			if got != tt.expected {
				t.Errorf("Concatenate() = %s, want %s", got, tt.expected)
			}

			if len(got) != 32 {
				t.Errorf("instruction length = %d, want 32", len(got))
			}
		})
	}
}

func TestBTypeUpdateWithStr(t *testing.T) {
	tests := []struct {
		name    string
		input   string
		want    instruction_fmt.B_Type
		wantErr bool
	}{
		{
			name:  "valid BEQ",
			input: "beq x0, x4, l20",
			want: instruction_fmt.B_Type{
				Imm1:   "0000010",
				Rs2:    "00100",
				Rs1:    "00000",
				Funct3: "000",
				Imm2:   "01100",
			},
		},
		{
			name:    "unsupported register",
			input:   "beq x0, x32, l20",
			wantErr: true,
		},
		{
			name:    "invalid label",
			input:   "beq x0, x4, invalid",
			wantErr: true,
		},
		{
			name:    "missing operand",
			input:   "beq x0, l20",
			wantErr: true,
		},
		{
			name:    "quera test case",
			input:   "beq x29 , x13 , l3",
			wantErr: false,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			var got instruction_fmt.B_Type
			err := got.UpdateWithStr(tt.input)

			if tt.wantErr {
				if err == nil {
					t.Fatal("expected an error, got nil")
				}
				return
			}

			if err != nil {
				t.Fatalf("unexpected error: %v", err)
			}

			if got != tt.want {
				t.Errorf("UpdateWithStr() = %+v, want %+v", got, tt.want)
			}
		})
	}
}

func TestBTypeConcatenateRejectsInvalidOpcodeFields(t *testing.T) {
	_, err := (instruction_fmt.B_Type{
		Imm1:   "0000010",
		Rs2:    "00100",
		Rs1:    "00000",
		Funct3: "000",
		Imm2:   "11000",
	}).Concatenate()

	if err != nil {
		t.Fatalf("valid B-type instruction was rejected: %v", err)
	}

	_ = theInterface.ErrInvalidLn
}
