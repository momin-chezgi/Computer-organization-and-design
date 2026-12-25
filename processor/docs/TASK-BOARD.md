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
| T8 | Data memory wiring (addr, wdata, rdata, MemRead) | T7 | DONE |
| T9 | Write-back mux | T6, T8 | DONE |
| T10 | Next-PC logic | T4 | DONE |
| T11 | Integration & per-instruction tests | T6, T9, T10 | DONE |
| T12 | Compliance checklist | T11 | DONE |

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

- [x] **T8 — Data memory wiring (addr, wdata, rdata, MemRead)** 
  - Deps: T7
  - Exit: `sw` then `lw` round-trips correctly; `dm` uses byte-addressed `aluResult` directly, `rs2_val` as write data, synchronous `MemWrite` for `sw`, and combinational `MemRead` for `lw`.
  - DoDs (2026-12-25, CPU-level `src/dataMemory_tb.v`): (1) SPEC §6 sketch `addi x1,x0,16; sw x2,0(x1); lw x3,0(x1)` round-trips (`x3=x2`, value ≤255 per PLAN §3 byte-cell caveat); (2) address is `aluResult` unshifted — +4/−4 offsets and an odd +1 offset each hit exactly `cells[aluResult]`; (3) write data is `rs2Val`, landing only on the `sw` posedge; (4) `MemRead` gates `dmDataOut`: 0 for non-`lw`, the stored byte combinationally for `lw` (must be visible *before* the edge); (5) non-store instructions never write `dm.cells`. Provided `dataMemory` untouched.
  - Status: DONE (verified 2026-12-25: new `src/dataMemory_tb.v` — SPEC §6 sketch round-trips `x2=42 → sw → lw x3=42`; offsets +4/−4/odd+1 hit exactly `cells[20]/[12]/[17]` (unshifted byte address); `dmDataOut=0` pre-edge for `sw` despite sentinel, combinational 42 pre-edge for `lw`; `addi x5,300` leaves dm alone, `sw` of 300 reads back 44 (byte-cell truncation, PLAN §3). `cpu.v` only: `.addressIn(aluOut) .dataIn(rs2Val) .memWrite(memWrite) .memRead(memRead)`; provided `dataMemory` untouched. Regressions pass)

- [x] **T9 — Write-back mux** 
  - Deps: T6, T8
  - Exit: All 3 WB sources observable in waveform.
  - DoDs (2026-12-25, CPU-level `src/writeBack_tb.v`): each source is made *distinguishable* from the others and observed both combinationally (`wrData` before the edge) and architecturally (`rf.cells[rd]` after it): (1) `add` → `aluResult` (includes `addi`); (2) `lw` → `dmDataOut` under `MemToReg`, ≠ `aluResult` address; (3) `jal`/`jalr` → `pcPlus4` link under `Jump`, ≠ target/`aluResult`; (4) `sw`/`beq` write nothing (T7 `RegWrite` gate, unchanged). Jump-vs-MemToReg priority is untestable-by-construction (opcodes are mutually exclusive) and stated as such.
  - Status: DONE (verified 2026-12-25: new `src/writeBack_tb.v` — `add` wrData/rd=13 via `aluOut`; `lw` wrData/rd=77 via `dmDataOut` while `aluOut=32` (address ≠ data, so a wrong mux pick is caught); `jal` x6=12 link with PC→16, `jalr` x7=20 link while `aluOut`/PC target=28; landing `addi` via `aluOut` again. `cpu.v`: `wrData = jump ? pcPlus4 : memToReg ? dmDataOut : aluOut`. All prior testbenches still PASS — T11's per-instruction matrix is now unblocked)

- [x] **T10 — Next-PC logic** 
  - Deps: T4
  - Exit: Each branch/jump type redirects PC to the right target; `beq` uses `Branch & zero` (ALU `sub` result zero), `jalr` clears bit 0, `jal`/`jalr` write `PC+4` as link value.
  - Exit criterion (2026-12-25): a CPU-level simulation (`src/nextPC_tb.v`, sequential execution through the real PC register, not only combinational pokes) shows, for every redirect class, that PC lands on the target instruction — the skipped instruction has no effect and the landing instruction executes. **DoDs:**
    1. Default: non-control instructions advance `PC += 4` (T2 `cpu_tb` PC-walk still passes).
    2. `beq` not taken (`Branch & zero == 0`): `nextPC = PC+4`, fall-through instruction executes.
    3. `beq` taken (`Branch & zero == 1`, ALU `sub`): `nextPC = PC + immB`, including a backward (negative `immB`) branch that loops until its exit condition.
    4. `jal`: `nextPC = PC + immJ` (forward and backward), and `rd` receives `PC+4` (link; x0-gated by T7, so `jal x0,...` writes nothing but still redirects).
    5. `jalr`: `nextPC = (rs1_val + immI) & ~32'd1` — bit 0 cleared even for an odd sum — and `rd` receives `PC+4`, distinct from the target.
    6. Priority is an explicit mux chain (jalr > jal > taken-branch > PC+4, PLAN §2.4), never additive double-counting; immediates are consumed pre-shifted from `immGen` (no re-shift).
    7. No regression: `cpu_tb`, `alu_tb`, `immGen_tb`, `registerFile_tb` still pass (testbenches refactored where T10 changes the PC their programs assumed).
  - Scope note: the link-value write is the `Jump -> PC+4` slice of the write-back mux (PLAN §2.3). The `lw`/`MemToReg` source (T8/T9) is out of scope for T10 and stays TODO.
  - Status: DONE (verified 2026-12-25: new `src/nextPC_tb.v` executes sequentially through the PC register — beq not-taken fall-through, beq taken forward (skips sentinel `addi x2,x0,99`), `jal` forward + backward (`jal x0,-8` loop back-edge) with `rd=PC+4`, `jalr` odd target 49→48 (`&~1`, link 44 ≠ target) and `jalr`+imm (60+4→64, link 60), loop `x7: 3→0` exiting via taken `beq` to `x8=9`; `cpu.v` mux chain jalr > jal > `Branch&zero` > PC+4 plus `wrData = jump ? pcPlus4 : aluOut`. No regressions: `cpu_tb` (refactored to plant its program instead of relying on the 4-byte `instructions.hex`), `registerFile_tb` (its `beq x2,x2` changed to not-taken `beq x2,x3` so its sequential steps hold under T10), `alu_tb`, `immGen_tb` all PASS. Remaining `lw` write-back source is T9)

- [x] **T11 — Integration & per-instruction tests**
  - Deps: T6, T9, T10
  - Exit: All 8 rows of [SPEC.md](./SPEC.md) §6 TEST MATRIX pass.
  - Status: Done

- [x] **T12 — Compliance checklist** 
  - Deps: T11
  - Exit: All boxes in [SPEC.md](./SPEC.md) §8 COMPLIANCE CHECKLIST ticked.
  - Status: DONE (verified 2026-12-25, all 9 §8 boxes ticked in SPEC.md): `cpu.v:1` is exactly `module cpu (input clk, rst);`; `wire [31:0] pcOut;` now has its own declaration, driven by `register PC ... .q(pcOut)`; instances `instructionMemory im` / `dataMemory dm` / `RegisterFile rf` with `im.addressIn`←`pcOut`; `cells` arrays untouched — `git diff` empty for `instructionMemory.v`/`dataMemory.v`/`registerFile.v`/`register.v` (provided modules neither renamed nor modified); only `.hex` references in `src/` are the provided modules' bare relative filenames; `make clean && make all && make test_all` → ALL PASS from clean, and `iverilog -Wall` shows no warnings from `cpu.v`/our modules (only provided-module `@*`-array-sensitivity notices, unavoidable without modifying provided code). PLAN §6 definition-of-done gate also met: T11 matrix + this checklist + naming/cells conditions. Note: SPEC §8 text cites "PLAN §7"; the definition of done is PLAN §6 — doc cross-reference typo, substance unaffected)

## How to use this board

Work top-down through the dependency graph in [PLAN.md](./PLAN.md) §4. Start a
task only when its deps are DONE; set its `Status:` to DOING and leave the
checkbox open. When the exit criterion is verified by a simulation or waveform,
tick `[x]` and set `Status: DONE`. If an answer from T1 is missing, mark the task
BLOCKED with the exact question — never guess. Update the Summary table in the
same edit so the board stays internally consistent.
