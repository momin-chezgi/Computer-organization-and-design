# RISC-V Assembler

A small command-line assembler for a subset of 32-bit RISC-V, written in Go for
the Computer Organization and Design course.

It reads labelled assembly from standard input and prints the machine code of
each instruction as a 32-bit hexadecimal word. The required instruction set is
defined in [`SPEC.md`](./SPEC.md).

## Supported instructions

| Mnemonic | Format | Syntax                                   | Opcode    | Example encoding |
| -------- | ------ | ---------------------------------------- | --------- | ---------------- |
| `add`    | R      | `l1 : add x28 , x20 , x25`               | `0110011` | `0x019a0e33`     |
| `addi`   | I      | `l2 : addi x9 , x6 , 0x600`              | `0010011` | `0x60030493`     |
| `beq`    | B      | `l3 : beq x0 , x4 , l20`                 | `1100011` | `0x04400263`     |
| `jal`    | J      | `l4 : jal x0 , l5`                       | `1101111` | `0x0040006f`     |
| `jalr`   | I      | `l5 : jalr x1 , 0x019 ( x25 )`           | `1100111` | `0x019c80e7`     |
| `lui`    | U      | `l6 : lui x5 , 0x003d1`                  | `0110111` | `0x003d12b7`     |
| `lw`     | I      | `l7 : lw x0 , 0x332 ( x25 )`             | `0000011` | `0x332ca003`     |
| `sw`     | S      | `l8 : sw x25 , 0x00a ( x21 )`            | `0100011` | `0x019aa523`     |

The encodings above are the exact output for these lines when they are passed
together, in this order, starting at `l1`. The `beq` and `jal` encodings depend
on their target labels and on the current program counter, so they change when
the instructions are moved to different lines.

Only the registers `x0`–`x31` are supported; assembly register names such as
`sp`, `ra` or `a0` are not recognised.

## Build and run

Requires Go 1.26.5 (see `go.mod`).

```sh
cd assembler
go build -o assembler.exe .
```

The program reads from standard input. The first line is the instruction count,
followed by exactly that many instruction lines:

```text
8
l1 : add x28 , x20 , x25
l2 : addi x9 , x6 , 0x600
l3 : beq x0 , x4 , l20
l4 : jal x0 , l5
l5 : jalr x1 , 0x019 ( x25 )
l6 : lui x5 , 0x003d1
l7 : lw x0 , 0x332 ( x25 )
l8 : sw x25 , 0x00a ( x21 )
```

Output (one 32-bit word per line, lowercase hexadecimal):

```text
0x019a0e33
0x60030493
0x04400263
0x0040006f
0x019c80e7
0x003d12b7
0x332ca003
0x019aa523
```

On Windows with `cmd.exe`, redirect the input file:

```bat
assembler.exe < input.txt
```

On Linux, macOS, WSL or Git Bash:

```sh
./assembler < input.txt
```

> **PowerShell note:** piping `Get-Content input.txt` into the program appends
> carriage returns that the scanner keeps, so the instruction count line is
> rejected. Use `cmd /c "assembler.exe < input.txt"` instead.

## Input rules

Each line must have the form:

```text
<label> : <instruction>
```

- The colon is mandatory.
- The label is `l` followed by a positive integer (`l1`, `l2`, …).
- There is one instruction per line; blank or comment lines are not supported.
- Mnemonics and register names are case-sensitive and must be lowercase.

### Labels and the program counter

There is no symbol table. A label is interpreted directly as an instruction
number: `lN` means "the N-th instruction", and the program counter for the
current line is set to `N - 1`. Consequently:

- Labels must match the position of the line, starting from `l1`.
- Commands that use relational instruction addresses(such as`beq` and `jal`) compute their offset from the current and target label
  numbers, not from a scan of the source.
- Keeping labels sequential and in order is required for correct branch and
  jump encodings.

### Immediate values

`addi`, `jalr`, `lw` and `sw` use a signed 12-bit immediate:

- a binary string of exactly 12 characters (`011000000000`), or
- a hexadecimal literal (`0x600`, `-0x1`) in the range `-2048 .. 2047`;
  it is converted to two's complement.

`lui` uses a signed 20-bit immediate:

- a binary string of exactly 20 characters, or
- a hexadecimal literal in the range `-524288 .. 524287`.

`beq` and `jal` take a label (`l20`, `l5`) as their branch/jump target; they do
not accept numeric offsets. `jalr` takes an offset and a base register in the
`offset ( register )` syntax.

## Project layout

```text
assembler/
├── main.go                     CLI: reads input, sets the PC, dispatches by mnemonic
├── SPEC.md                     Assignment's required instructions
├── instruction_fmt/
│   ├── R_Format.go             add
│   ├── I_Format.go             addi, jalr, lw
│   ├── S_Format.go             sw
│   ├── B_Format.go             beq
│   ├── U_Format.go             lui
│   └── J_Format.go             jal
├── theInterface/
│   ├── theInterface.go         Register table, shared errors, format interface
│   └── radixConverters.go      Hex/binary conversion helpers
└── test/instruction_fmt/       Unit tests for each format
```

Every format implements `theInterface.InstructionFmt`:

- `UpdateWithStr` parses the instruction text and fills the bit fields.
- `Concatenate` validates field widths and joins the fields into a 32-bit
  binary string in RISC-V order.

`main.go` converts the final binary string to hex and prints it. Errors are
written to standard error with the zero-based input line index, and the process
exits with status 1.

## Tests

```sh
cd assembler
go test ./...
```

> **Known issue:** `test/instruction_fmt/radixConverters_test.go` declares
> `package theInterface` while living in the `instruction_fmt_test` directory.
> Go rejects this mixed-package directory during test setup, so `go test ./...`
> currently fails before running any test.

## Limitations

- Only the eight instructions listed above are implemented.
- No pseudo-instructions, directives (`.text`, `.word`, …), comments, or
  multi-line expressions.
- Labels must be numeric (`lN`) and sequential; there are no named labels.
- Branch and jump targets must be labels, not numeric offsets.
- The assembler operates on a single instruction at a time; it has no
  symbol-resolution pass.
- `SPEC.md` notes that hexadecimal support would be added later. The current
  implementation already accepts hexadecimal immediates and emits hexadecimal
  output.
