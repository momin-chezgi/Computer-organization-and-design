# PLAN.md — Architecture, Decisions & Dependencies

This document defines **how** the processor is built: datapath, design decisions,
provided-module conventions to verify, task dependencies, phasing, and the
definition of done. Requirements and encodings are in [SPEC.md](./SPEC.md); task
status is in [TASK-BOARD.md](./TASK-BOARD.md).

## 1. ARCHITECTURE OVERVIEW

Single-cycle datapath: every instruction completes in one clock edge. The PC
feeds instruction memory, the decoded instruction drives the register file and
ALU, and the result is written back in the same cycle.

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
        |                                  |           |<-- pcOut+4 (link)
        |                                  +-----------+
        |                                        | wdata
        |                                        +-------> rf write data
        |
        +---- next-PC mux <-- PC+4 | PC+immB (beq taken)
                          <-- PC+immJ (jal)
                          <-- (rs1+immI) & ~1 (jalr)
```

Signal flow in words:

- `pcOut -> im.addressIn -> instr`
- `instr -> decode -> rf (rs1, rs2)`
- `rf -> ALU`, with the `ALUSrc` mux selecting `imm` on the B input
- `ALU result -> dm address` **and** `WB mux`
- `rf rs2 -> dm write data`
- `dm rdata -> WB mux`
- `pcOut+4 -> WB mux` (jal/jalr link value)
- `WB mux -> rf write data`
- next-PC: `PC+4` | `PC+immB` (beq taken) | `PC+immJ` (jal) |
  `(rs1+immI)&~1` (jalr)

Control-signal values and instruction encodings are defined only in
[SPEC.md](./SPEC.md) §3 and §5; do not restate them here.

## 2. SUBSYSTEM DESIGN DECISIONS

### 2.1 PC register

Edge-triggered on `posedge clk`. Reset sets PC to `0`; otherwise the register
loads `nextPC`. Reset polarity must match the provided PC example (see §3).

### 2.2 ALU

- Inputs: `aluA = rs1_val`, `aluB = ALUSrc ? imm : rs2_val`.
- Outputs: `aluResult`, `zero` (`aluResult == 0`).
- Operations: `add`, `sub` only. `ALUOp` (from the control unit) selects which.
- `zero` is consumed by the `beq` decision; `ALUOp=sub` is what makes `zero`
  mean "equal" (see [SPEC.md](./SPEC.md) §5).

### 2.3 Write-back mux

Three sources: `aluResult` | `memReadData` | `pcOut+4`. Selection is driven by
`MemToReg` and `Jump`:

- `lw` → `memReadData`
- `jal` / `jalr` → `pcOut+4` (link address)
- everything else that writes (`add`, `sub`, `addi`) → `aluResult`
- `sw`, `beq` → no write (gated by `RegWrite`)

### 2.4 Next-PC logic

An explicit mux chain in priority order — **not** additive sums:

1. `jalr`: `nextPC = (rs1_val + immI) & ~32'd1`
2. `jal` : `nextPC = pcOut + immJ`
3. `beq && rs1_val == rs2_val`: `nextPC = pcOut + immB`
4. default: `nextPC = pcOut + 4`

The priority order matters when controls are mutually exclusive but a mux chain
keeps intent explicit and avoids accidental double-add.

## 3. PROVIDED-MODULE CONVENTIONS TO VERIFY

Answer these **after** inspecting the provided `im`/`dm`/`rf` during T1. Do not
guess; record findings in the T1 notes.

- [ ] Are `im`/`dm` reads combinational or synchronous (`posedge`)?
- [ ] Is `dm` byte-addressed or word-addressed? (Affects whether the CPU passes
      `aluResult` or `aluResult[31:2]` to `dm`.)
- [ ] Does `rf` hardwire `x0 = 0`, or must the CPU mask it on read AND suppress
      writes when `rd == 0`?
- [ ] Is `rst` active-high or active-low? What is the reset PC (`0`)?
- [ ] Exact port names and bit widths of `im`/`dm`/`rf`?
- [ ] Does `im` take `pcOut` directly or `pcOut[31:2]`?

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
