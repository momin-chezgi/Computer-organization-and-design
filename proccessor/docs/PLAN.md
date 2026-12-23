# PLAN.md — Architecture, Decisions & Dependencies

This document defines **how** the processor is built: datapath, design decisions,
provided-module conventions to verify, task dependencies, phasing, and the
definition of done. Requirements and encodings are in [SPEC.md](./SPEC.md); task
status is in [TASK-BOARD.md](./TASK-BOARD.md).

## 1. ARCHITECTURE OVERVIEW

Single-cycle datapath: every instruction completes in one clock edge. The PC
feeds instruction memory, the decoded instruction drives the register file and
ALU, and the result is written back in the same cycle.

The reference figures (`full_single_cycle_datapath.png` and
`datapath_with_control.png`) are the canonical P&H single-cycle diagrams drawn
for a 64-bit datapath. This project keeps their structure — PC, instruction
memory, register file, immediate generator, ALU with `ALUSrc` mux, data memory,
write-back mux, dedicated PC+4 and branch-target adders, and `Branch & Zero`
PC selection — adapted to the 32-bit RV32I subset in [SPEC.md](./SPEC.md) §3 and
extended with the `jal`/`jalr` link and jump-target paths required by
[SPEC.md](./SPEC.md) §6.

```
                         +---------------------------+
        +--------------->| im                        |
        |   addressIn    |  .cells[]                 |---- instr[31:0] ----+
        |                +---------------------------+                      |
        |                                                                   v
   +---------+   pcOut                                          +--------------------+
   |   PC    |------------------------------------------------->| decode: opcode,rd, |
   +---------+                                                  | funct3,rs1,rs2,    |
        ^                                                       | funct7             |
        |                                                       +--------------------+
        |                                                         |        |       |
        |                                                      rs1|     rs2|    ctrl
        |                                                         v        v       |
        |                                                    +------------------------+
        |                                                    | rf  (x0 handling)      |
        |                                                    +------------------------+
        |                                                      |rs1_val  |rs2_val
        |                                                              |        |
        |        +-----------+     ALUSrc mux                          |        |
        |        | imm gen   |------ imm --------------------+         |        |
        |        +-----------+                               v         v        |
        |                                              +-----------------+     |
        |                                              | ALU (add/sub)   |--> zero
        |                                              +-----------------+     |
        |                                                       | aluResult     |
        |                                        +--------------+--------------+|
        |                                        v                             vv
        |                                  +-----------+                +-------------+
        |                                  | dm addr   |                | dm wdata    |
        |                                  | dm        |<-- rs2_val --->|             |
        |                                  +-----------+                +-------------+
        |                                        | rdata
        |                                        v
        |                                  +-----------+
        |                                  |  WB mux   |<-- aluResult
        |                                  |           |<-- pcPlus4 (link)
        |                                  +-----------+
        |                                        | wdata
        |                                        +-------> rf write data
        |
        +---- PC mux / PCSrc (Branch & zero -> pcPlusImmB; otherwise pcPlus4)
                          plus jal -> pcPlusImmJ, jalr -> (rs1+immI) & ~1
```

Signal flow in words:

- `pcOut -> im.addressIn -> instr`
- `instr -> decode -> rf (rs1, rs2)`
- `rf -> ALU`, with the `ALUSrc` mux selecting `imm` on the B input
- `ALU result -> dm address` **and** `WB mux` (dm is byte-addressed; pass
  `aluResult` directly, see §3)
- `control -> dm MemWrite / MemRead` (the provided `dm` drives read data only
  while `MemRead` is asserted; see §2.5)
- `rf rs2 -> dm write data`
- `dm rdata -> WB mux`
- `pcPlus4 -> WB mux` (jal/jalr link value)
- `WB mux -> rf write data`
- PC select: `pcPlus4` | `pcPlusImmB` when `Branch & zero` |
  `pcPlusImmJ` (jal) | `(rs1+immI)&~1` (jalr)

Control-signal values and instruction encodings are defined only in
[SPEC.md](./SPEC.md) §3 and §5; do not restate them here.

## 2. SUBSYSTEM DESIGN DECISIONS

### 2.1 PC register

Edge-triggered on `posedge clk` with **active-high** reset, matching the
provided `register` module (§3). Reset sets PC to `0`; otherwise the register
loads `nextPC`.

### 2.2 ALU

- Inputs: `aluA = rs1_val`, `aluB = ALUSrc ? imm : rs2_val`.
- Outputs: `aluResult`, `zero` (`aluResult == 0`).
- Operations: `add`, `sub` only. `ALUOp` selects which.
- `zero` is consumed by the `Branch` decision: `PCSrc = Branch & zero`, as in
  `datapath_with_control.png`; `ALUOp=sub` is what makes `zero` mean "equal"
  (see [SPEC.md](./SPEC.md) §5).
- The reference figure splits main control (opcode) from ALU control
  (`ALUOp` + `funct3`/`funct7[5]`). For this eight-instruction subset the
  control unit produces the final `add`/`sub` `ALUOp` listed in
  [SPEC.md](./SPEC.md) §5 directly, so the separate ALU-control bubble is folded
  into the control unit.

### 2.3 Write-back mux

Three sources: `aluResult` | `memReadData` | `pcOut+4`. Selection is driven by
`MemToReg` and `Jump`:

- `lw` → `memReadData`
- `jal` / `jalr` → `pcOut+4` (link address)
- everything else that writes (`add`, `sub`, `addi`) → `aluResult`
- `sw`, `beq` → no write (gated by `RegWrite`)

### 2.4 Next-PC logic

Matches the reference datapath: a dedicated PC+4 adder and a branch-target adder
feed the PC-source mux, with `PCSrc = Branch & zero` (`zero` is the ALU's
`aluResult == 0` flag; `beq` uses `ALUOp=sub`). The two jump instructions
extend the same mux. An explicit mux chain in priority order — **not** additive
double-counting:

1. `jalr`: `nextPC = (rs1_val + immI) & ~32'd1`
2. `jal` : `nextPC = pcOut + immJ`
3. `Branch & zero`: `nextPC = pcOut + immB`
4. default: `nextPC = pcOut + 4`

The shifts shown as `Shift left 1` before the branch adder in the reference
figure are already folded into `immB`/`immJ` by the immediate generator
([SPEC.md](./SPEC.md) §4). Controls are mutually exclusive, but the mux chain
keeps intent explicit and avoids accidental double-add.

### 2.5 Memory read enable

`datapath_with_control.png` shows `MemRead` entering the data memory. The
provided `dm` has a `memRead` port and drives `dataOut` only while it is
asserted (otherwise `dataOut = 0`). The CPU must therefore generate and wire
`MemRead` (assert for loads, deassert for all other instructions) in addition
to `MemWrite`. [SPEC.md](./SPEC.md) §5's table omits `MemRead`; T5/T8 cover
this wiring.

## 3. PROVIDED-MODULE CONVENTIONS — T1 AUDIT FINDINGS

Verified by inspecting `instructionMemory.v`, `dataMemory.v`,
`RegisterFile.v`, and `register.v` on 2026-12-23. Do not modify these
provided modules or their `cells` arrays.

- [x] Reads are **combinationally** driven in `im` (continuous assigns), `dm`
      (combinational block gated by `memRead`), and `rf` (combinational
      block). Writes in `dm` and `rf` are synchronous on `posedge clk`.
- [x] `dm` is **byte-addressed**: `cells` is `reg [7:0] cells [1023:0]` and
      addresses with `addressIn[9:0]`, indexing individual bytes. Pass
      `aluResult` directly (not `aluResult[31:2]`). Caveat: each cell stores
      only 8 bits (`dataOut` zero-extends the byte to 32 bits), so 32-bit
      values above `0xFF` do not round-trip through the provided `dm`.
- [x] `rf` does **not** hardwire `x0` and does not guard `rd == 0`. The CPU
      must suppress writes when `rd == 0` (`regWrite && rd != 5'd0`) and mask
      reads for `rs1 == 0`/`rs2 == 0` to return `32'd0`. `rf` also has no
      reset; initial contents come from `reg.hex`.
- [x] `rst` is **active-high**. The PC `register` resets asynchronously to
      `32'd0` on `posedge rst` and loads `d` on `posedge clk` otherwise.
      `dm` and `rf` are not reset.
- [x] Ports and widths:
      - `instructionMemory`: `input [31:0] addressIn`, `output [31:0] instruction`; `reg [7:0] cells [1023:0]`; loads `instructions.hex` (little-endian, 4 bytes per word).
      - `dataMemory`: `input clk`, `input [31:0] addressIn`, `dataIn`, `input memWrite`, `memRead`, `output reg [31:0] dataOut`; `reg [7:0] cells [1023:0]`; loads `data.hex` (not present in `src/`; supplied by the grader).
      - `RegisterFile`: `input [4:0] rs1, rs2, rd`, `input clk`, `regWrite`, `input [31:0] wrData`, `output reg [31:0] rdData1, rdData2`; `reg [31:0] cells [31:0]`; loads `reg.hex`.
- [x] `im` takes `pcOut` **directly** (byte address; `addressIn[9:0]` selects
      the first byte and the module reads bytes +1, +2, +3). Do not shift
      `pcOut[31:2]`. All `$readmemh` paths are relative filenames.

## 4. DEPENDENCY GRAPH

```
      T1 -> T2 -> T3 -> T4 -> T5 -> T6 -+
                   T2 -> T7 -> T8 -> T9 -+-> T11 -> T12
                   T4 -> T10 ------------+
```

T-numbers refer to [TASK-BOARD.md](./TASK-BOARD.md).

## 5. PHASING STRATEGY

- **Phase A — Foundation (T1–T3):** environment audit, skeleton, field decode.
- **Phase B — Decode (T4–T6):** immediates, control unit, ALU.
- **Phase C — Datapath (T7–T10):** rf, dm, WB mux, next-PC.
- **Phase D — Integration (T11–T12):** per-instruction tests, compliance.

## 6. TEAM SPLIT (optional suggestion)

| Owner | Tasks |
|---|---|
| Owner A | T1, T2, T3, T12 (foundation + integration + compliance) |
| Owner B | T4, T5, T6 (decode + control + ALU) |
| Owner C | T7, T8, T9, T10 (datapath muxes + next-PC) |
| All | T11 (cross-test) |

## 7. DEFINITION OF DONE

The processor is done when a clean compile runs all eight rows of the
[SPEC.md](./SPEC.md) §6 test matrix correctly in simulation, every box in the
[SPEC.md](./SPEC.md) §8 compliance checklist is ticked, `pcOut` is a declared
wire and all instances are named `im`/`dm`/`rf` with `.addressIn` wired to
`pcOut`, the `cells` arrays are untouched, and none of the provided modules were
renamed or modified. Passing tests with renamed identifiers or edited provided
modules does **not** count as done.
