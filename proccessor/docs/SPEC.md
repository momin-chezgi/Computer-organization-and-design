# SPEC.md — Requirements & Interface Contract

This document defines **what** the single-cycle RISC-V processor must do. It is the
authoritative source for requirements, naming, encodings, control values, and
acceptance tests. Architecture and sequencing live in [PLAN.md](./PLAN.md); work
tracking lives in [TASK-BOARD.md](./TASK-BOARD.md).

## 1. OVERVIEW

The project is a single-cycle RISC-V (RV32I subset) processor written in Verilog,
grown from a provided "add-only" example. Exactly eight instructions must work
end-to-end in one clock cycle per instruction: **add, sub, addi, lw, sw, jalr,
jal, beq**. The processor must instantiate the provided instruction memory (`im`),
data memory (`dm`), and register file (`rf`) modules **as-is** — not rewritten and
not renamed — because the grader inspects their internal `cells` arrays
hierarchically.

Initial state comes from three hex files placed by the grader next to the
submission:

| Hex file | Role |
|---|---|
| `instructions.hex` | Program image loaded into the instruction memory backing array (`im.cells`) |
| `data.hex` | Initial data-memory contents loaded into `dm.cells` |
| `reg.hex` | Initial register-file contents loaded into `rf.cells` |

No hard-coded filesystem paths to these files may appear in the design.

## 2. NAMING & INTERFACE CONTRACT

These are **hard acceptance criteria**. Any deviation fails grading.

| Item | Required name/form |
|---|---|
| Top-level module | `module cpu (input clk, rst);` |
| PC output wire | `pcOut` |
| Instruction memory instance | `im` |
| Data memory instance | `dm` |
| Register file instance | `rf` |
| Instruction memory addr port | `addressIn` |
| Backing storage array | `cells` (do NOT rename) |

> **WARNING — hierarchical inspection.** The grader peeks directly into
> `cpu.im.cells`, `cpu.dm.cells`, and `cpu.rf.cells`. Renaming the instances,
> the `cells` arrays, or the `addressIn` port breaks grading even if the logic is
> otherwise correct.

The top-level port list must be exactly `module cpu (input clk, rst);`.
`pcOut` must be a declared wire driven by the PC register.

## 3. ISA ENCODING REFERENCE

| Instruction | Opcode | funct3 | funct7 | Format | Semantics |
|---|---|---|---|---|---|
| `add` | `0110011` | `000` | `0000000` | R | `rd = rs1 + rs2` |
| `sub` | `0110011` | `000` | `0100000` | R | `rd = rs1 - rs2` |
| `addi` | `0010011` | `000` | — | I | `rd = rs1 + immI` |
| `lw` | `0000011` | `010` | — | I | `rd = mem[rs1 + immI]` |
| `sw` | `0100011` | `010` | — | S | `mem[rs1 + immS] = rs2` |
| `jal` | `1101111` | — | — | J | `rd = PC+4; PC += immJ` |
| `jalr` | `1100111` | `000` | — | I | `rd = PC+4; PC = (rs1+immI) & ~1` |
| `beq` | `1100011` | `000` | — | B | `if (rs1==rs2) PC += immB` |

Instruction field slices:

```
opcode = instr[6:0]
rd     = instr[11:7]
funct3 = instr[14:12]
rs1    = instr[19:15]
rs2    = instr[24:20]
funct7 = instr[31:25]
```

## 4. IMMEDIATE FORMATS

A mux selects the immediate by `opcode`. All formats sign-extend from bit 31.

```
I (addi, lw, jalr): {{20{instr[31]}}, instr[31:20]}
S (sw):             {{20{instr[31]}}, instr[31:25], instr[11:7]}
B (beq):            {{19{instr[31]}}, instr[31], instr[7],
                     instr[30:25], instr[11:8], 1'b0}
J (jal):            {{11{instr[31]}}, instr[31], instr[19:12],
                     instr[20], instr[30:21], 1'b0}
```

## 5. CONTROL SIGNAL TABLE

Exact required values:

| Signal | add | sub | addi | lw | sw | jal | jalr | beq |
|---|---|---|---|---|---|---|---|---|
| RegWrite | 1 | 1 | 1 | 1 | 0 | 1 | 1 | 0 |
| ALUSrc | 0 | 0 | 1 | 1 | 1 | 0 | 1 | 0 |
| MemWrite | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| MemToReg | 0 | 0 | 0 | 1 | x | 0 | 0 | 0 |
| Jump | 0 | 0 | 0 | 0 | 0 | 1 | 1 | 0 |
| Branch | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| ALUOp | add | sub | add | add | add | add | add | sub |

Notes:

- `add` vs `sub` selection: `(opcode==0110011 && funct3==000 && funct7[5]==1)`
  means `sub`; otherwise `add`.
- `beq` uses `ALUOp=sub` so that the ALU `zero` flag means equality.
- `MemToReg` is don't-care for `sw` (no write-back); implement it deterministically.

## 6. TEST MATRIX

Simulate with ModelSim or Icarus Verilog. A `.do` script or assertions may check
final memory/register state.

| Instruction | Sketch program | Expected result |
|---|---|---|
| `add` | `add x1,x2,x3` | `x1 = x2+x3` |
| `sub` | `sub x1,x2,x3` | `x1 = x2-x3` |
| `addi` | `addi x1,x0,5` | `x1 = 5` |
| `lw`/`sw` | `addi x1,x0,16; sw x2,0(x1); lw x3,0(x1)` | `x3 = x2` |
| `beq` taken | `addi x1,x0,0; beq x1,x1,8; addi x2,x0,1` | `x2 == 0` |
| `beq` not taken | `addi x1,x0,1; beq x1,x0,8; addi x2,x0,1` | `x2 == 1` |
| `jal` | `jal x1, +8` | `x1=PC+4; PC jumps` |
| `jalr` | `addi x2,x0,20; jalr x1,x2,0` | `x1=PC+4; PC=20` |

## 7. PITFALLS

1. `jalr` must clear target LSB: `(rs1 + imm) & ~32'd1`.
2. `jal`/`jalr` write `PC+4` (not `PC`, not target) to `rd`.
3. `beq` must NOT assert `RegWrite` — gate with opcode.
4. Byte vs word addressing of `dm` — mismatch breaks `lw`/`sw` silently.
5. `x0` hardwiring — if `rf` doesn't zero `x0`, mask on read AND write.
6. Reset polarity — match the provided PC example exactly.
7. `im`/`dm` read timing (comb vs sync) dictates whether addresses must be
   registered before use.
8. Sign-extend all I/S/B/J immediates from bit 31.
9. Never rename `cells` — grader inspects `cpu.im.cells` etc.
10. Word-addressed `im` may require `addressIn = pcOut[31:2]`; byte-addressed
    requires full `pcOut` — confirm in T1 (see [PLAN.md](./PLAN.md) §3).

## 8. PRE-SUBMISSION COMPLIANCE CHECKLIST

- [ ] `module cpu (input clk, rst);` — exact
- [ ] `wire pcOut` declared
- [ ] instance `im` named `im`
- [ ] instance `dm` named `dm`
- [ ] instance `rf` named `rf`
- [ ] `im` has port `.addressIn` connected to `pcOut`
- [ ] `cells` arrays in `im`/`dm`/`rf` untouched
- [ ] no hard-coded paths to `.hex` files
- [ ] clean compile, no avoidable warnings

---

**Definition of done.** The project is complete only when every row of the
[§6 TEST MATRIX](#6-test-matrix) passes in simulation and every box in the
[§8 COMPLIANCE CHECKLIST](#8-pre-submission-compliance-checklist) is ticked
without renaming or modifying the provided modules. The single authoritative
statement of "done" — including the no-rename and provided-module-untouched
conditions — is [PLAN.md](./PLAN.md) §7 DEFINITION OF DONE; treat that section
as the final gate before submission.
