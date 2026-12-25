# TASK-BOARD.md — Execution Checklist

This board tracks **when** work happens and its status. Requirements are in
[SPEC.md](./SPEC.md); architecture and dependencies are in [PLAN.md](./PLAN.md).

## Summary

| ID | Task | Deps | Status |
|---|---|---|---|---|
| T0 | Installing the required apps and extensions | none | DONE |
| T1 | Environment & provided-code audit  | none | DONE |
| T2 | CPU skeleton & im/dm/rf instantiations  | T1 | DONE |
| T3 | Instruction field extraction | T2 | DONE |
| T4 | Immediate generator (I/S/B/J)  | T3 | DONE |
| T5 | Control unit | T4 (uses funct3/funct7 from T3) | DONE |
| T6 | ALU (add/sub/zero) | T5 | DONE |
| T7 | Register file wiring (read/write, x0) | T2, T3 | DONE |
| T8 | Data memory wiring (addr, wdata, rdata, MemRead) | T7 | TODO |
| T9 | Write-back mux | T6, T8 | TODO |
| T10 | Next-PC logic | T4 | TODO |
| T11 | Integration & per-instruction tests | T6, T9, T10 | TODO |
| T12 | Compliance checklist | T11 | TODO |

## WIP limits / status legend

- **TODO** — not started; checkbox stays `[ ]` and `Status: TODO`.
- **DOING** — actively being worked; `Status: DOING` (keep checkbox open).
- **BLOCKED** — cannot proceed; `Status: BLOCKED` plus the reason.
- **DONE** — exit criteria met and verified; tick `[x]` and `Status: DONE`.

WIP limit: at most **2** tasks in DOING per owner. Blocked work is recorded, not
silently skipped.

Status boxes are updated as work progresses; the checkbox is the source of truth
for DONE, and the inline `Status:` line carries DOING/BLOCKED detail.

## Task → document traceability

Each task maps to the section that defines its expected result.

| Task | Maps to |
|---|---|
| T0 | [SPEC.md](./SPEC.md) §6 | 
| T1 | [PLAN.md](./PLAN.md) §3 |
| T2 | [SPEC.md](./SPEC.md) §2; [PLAN.md](./PLAN.md) §2.1 |
| T3 | [SPEC.md](./SPEC.md) §3 |
| T4 | [SPEC.md](./SPEC.md) §4 |
| T5 | [SPEC.md](./SPEC.md) §5 |
| T6 | [SPEC.md](./SPEC.md) §5; [PLAN.md](./PLAN.md) §2.2 |
| T7 | [SPEC.md](./SPEC.md) §2, §7 |
| T8 | [PLAN.md](./PLAN.md) §3, §2.5 |
| T9 | [PLAN.md](./PLAN.md) §2.3 |
| T10 | [PLAN.md](./PLAN.md) §2.4 |
| T11 | [SPEC.md](./SPEC.md) §6 |
| T12 | [SPEC.md](./SPEC.md) §8 |

## Board

- [x] **T0 - Installing the required apps and extensions**
  - Deps: none
  - Exit: Icarus Verilog, Verilog-HDL/SystemVerilog extension for VSCode and GTKWave installed at the machine you're working with.
  - Status: DONE

- [x] **T1 — Environment & provided-code audit** 
  - Deps: none
  - Exit: Written notes answering every open question in [PLAN.md](./PLAN.md) §3. Findings recorded in [PLAN.md](./PLAN.md) §3.
  - Status: DONE

- [x] **T2 — CPU skeleton & im/dm/rf instantiations** 
  - Deps: T1
  - Exit: Compiles; PC walks 0, 4, 8, ... past reset.
  - Status: DONE

- [x] **T3 — Instruction field extraction** 
  - Deps: T2
  - Exit: opcode/rd/funct3/rs1/rs2/funct7 slices all wired.
  - Status: DONE

- [x] **T4 — Immediate generator (I/S/B/J)** 
  - Deps: T3
  - Exit: Each format unit-tested by hand on a known instruction.
  - Status: DONE

- [x] **T5 — Control unit** 
  - Deps: T4 (uses funct3/funct7 from T3)
  - Exit: Waveform shows correct control signals per opcode: `RegWrite`, `ALUSrc`, `MemWrite`, `MemRead`, `MemToReg`, `Jump`, `Branch`, `ALUOp` (see [SPEC.md](./SPEC.md) §5 and [PLAN.md](./PLAN.md) §2.5).
  - Status: DONE (verified 2026-12-24: 8-opcode assertion testbench over `add/sub/addi/lw/sw/jal/jalr/beq` in sequence — all control vectors match SPEC §5 plus `MemRead=1` only for `lw`; existing `cpu_tb` PC-walk still passes)

- [x] **T6 — ALU (add/sub/zero)**
  - Deps: T5
  - Exit: ALU result correct for all 8 instructions.
  - Status: DONE (verified 2026-12-24: combined `src/alu_tb.v` (directed unit + 100 checked random vectors + CPU-level check of all 8 instructions with x2=10, x3=3: add=13, sub=7, addi=15, lw addr=26, sw addr=19, jalr target=10, beq-not-taken zero=0, beq-taken zero=1, jal control-only (result unused); existing `cpu_tb` PC-walk still passes)

- [x] **T7 — Register file wiring (read/write, x0)** 
  - Deps: T2, T3
  - Exit: `add x1,x2,x3` produces correct sum in x1.
  - Status: DONE (verified 2026-12-25: `src/registerFile_tb.v` CPU-level test — add x1=x2+x3=13, addi-from-x0=5 with poisoned `cells[0]=999`, sub=7, `sw`/`beq` write nothing, `add x0,...` write suppressed; x0 done in `cpu.v` via `rs1Val`/`rs2Val` read masks + `rfRegWrite = regWrite && rd!=0`, provided `RegisterFile` untouched; existing `cpu_tb`/`alu_tb` still pass; `wrData=aluOut` remains until T9 write-back mux)

- [ ] **T8 — Data memory wiring (addr, wdata, rdata, MemRead)** 
  - Deps: T7
  - Exit: `sw` then `lw` round-trips correctly; `dm` uses byte-addressed `aluResult` directly, `rs2_val` as write data, synchronous `MemWrite` for `sw`, and combinational `MemRead` for `lw`.
  - Status: TODO

- [ ] **T9 — Write-back mux** 
  - Deps: T6, T8
  - Exit: All 3 WB sources observable in waveform.
  - Status: TODO

- [ ] **T10 — Next-PC logic** 
  - Deps: T4
  - Exit: Each branch/jump type redirects PC to the right target; `beq` uses `Branch & zero` (ALU `sub` result zero), `jalr` clears bit 0, `jal`/`jalr` write `PC+4` as link value.
  - Status: TODO

- [ ] **T11 — Integration & per-instruction tests**
  - Deps: T6, T9, T10
  - Exit: All 8 rows of [SPEC.md](./SPEC.md) §6 TEST MATRIX pass.
  - Status: TODO

- [ ] **T12 — Compliance checklist** 
  - Deps: T11
  - Exit: All boxes in [SPEC.md](./SPEC.md) §8 COMPLIANCE CHECKLIST ticked.
  - Status: TODO

## How to use this board

Work top-down through the dependency graph in [PLAN.md](./PLAN.md) §4. Start a
task only when its deps are DONE; set its `Status:` to DOING and leave the
checkbox open. When the exit criterion is verified by a simulation or waveform,
tick `[x]` and set `Status: DONE`. If an answer from T1 is missing, mark the task
BLOCKED with the exact question — never guess. Update the Summary table in the
same edit so the board stays internally consistent.
