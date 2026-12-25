# Makefile -- compile checks + simulations for the single-cycle RV32I CPU.
#
# Layout:   src/  design modules        tb/  testbenches
#           sim/  .hex images           build/  generated .vvp + .log (created)
#
# Simulations run with cwd=sim/ because the provided im/dm/rf modules load
# instructions.hex / data.hex / reg.hex by relative path ($readmemh).
#
# Usage:
#   make            compile-check every module          (default goal: all)
#   make test_all   compile + run every testbench
#   make test_alu   compile + run one testbench         (test_<name>)
#   make clean      remove build/
#
# Notes:
#   * vvp exits 0 even when a testbench prints FAIL ($finish), so each test
#     target fails the build if its log contains FAIL or lacks PASS.
#   * test_register / test_mux / test_dataflowAdder / test_generateAdder are
#     compile-checks only: no testbench exists for those modules yet.
#   * test_pc runs tb/cpu_tb.v; test_x0 runs tb/registerFile_tb.v (the x0
#     checks live there), so test_all includes test_registerFile once instead
#     of running that testbench twice.

# Shell handling on Windows needs care: GNU make *directly execs* simple
# recipe lines (e.g. `cat x`, `rm -rf x`) without any shell, which fails when
# the tool is not on the Windows PATH. Lines containing shell metacharacters
# (; && || >) do go through $(SHELL). So: pin an absolute sh (found regardless
# of PATH), put /usr/bin on PATH for it, and keep metacharacters in recipes
# that use rm/cat/grep/mkdir. Plain `make` then works with no PATH setup.
# On a machine without MSYS2 at this path, set SHELL=sh (or your sh) instead.
SHELL := C:/msys64/usr/bin/sh.exe
export PATH := /usr/bin:$(PATH)

IVERILOG := iverilog
VVP      := vvp
SRC      := src
TB       := tb
SIM      := sim
BUILD    := build

# Everything cpu.v instantiates: PC register, im, dm, rf, alu, immGen.
CPU_SRCS := $(SRC)/cpu.v $(SRC)/register.v $(SRC)/instructionMemory.v \
            $(SRC)/dataMemory.v $(SRC)/registerFile.v $(SRC)/alu.v $(SRC)/immGen.v

.PHONY: all clean help cpu instructionMemory alu immGen register registerFile \
        mux dataMemory fourbAdder fulladder generateAdder dataflowAdder \
        test_all test_fourbAdder test_fulladder test_immGen test_alu test_pc \
        test_x0 test_registerFile test_dataMemory test_writeBack test_nextPC \
        test_register test_mux test_dataflowAdder test_generateAdder

.DEFAULT_GOAL := all

all: cpu instructionMemory alu immGen register registerFile mux dataMemory \
     fourbAdder fulladder generateAdder dataflowAdder
	@echo "All modules compiled into $(BUILD)/"

help:
	@echo "make            compile-check all modules"
	@echo "make test_all   run all testbenches (fails if any FAIL)"
	@echo "make test_<tb>  run one: fourbAdder fulladder immGen alu pc x0"
	@echo "                registerFile dataMemory writeBack nextPC"
	@echo "make clean      remove $(BUILD)/"

clean:
	@rm -rf $(BUILD) && echo "removed $(BUILD)/"

# ---------------------------------------------------------------------------
# Compile-checks: one module (+ its submodules) per target, top pinned by -s.
# ---------------------------------------------------------------------------

$(BUILD):
	@mkdir -p $(BUILD) || exit 1

cpu: $(BUILD)/cpu.vvp
$(BUILD)/cpu.vvp: $(CPU_SRCS) | $(BUILD)
	$(IVERILOG) -s cpu -o $@ $(CPU_SRCS)

instructionMemory: $(BUILD)/instructionMemory.vvp
$(BUILD)/instructionMemory.vvp: $(SRC)/instructionMemory.v | $(BUILD)
	$(IVERILOG) -s instructionMemory -o $@ $<

alu: $(BUILD)/alu.vvp
$(BUILD)/alu.vvp: $(SRC)/alu.v | $(BUILD)
	$(IVERILOG) -s alu -o $@ $<

immGen: $(BUILD)/immGen.vvp
$(BUILD)/immGen.vvp: $(SRC)/immGen.v | $(BUILD)
	$(IVERILOG) -s immGen -o $@ $<

register: $(BUILD)/register.vvp
$(BUILD)/register.vvp: $(SRC)/register.v | $(BUILD)
	$(IVERILOG) -s register -o $@ $<

registerFile: $(BUILD)/registerFile.vvp
$(BUILD)/registerFile.vvp: $(SRC)/registerFile.v | $(BUILD)
	$(IVERILOG) -s RegisterFile -o $@ $<

mux: $(BUILD)/mux.vvp
$(BUILD)/mux.vvp: $(SRC)/mux.v | $(BUILD)
	$(IVERILOG) -s mux -o $@ $<

dataMemory: $(BUILD)/dataMemory.vvp
$(BUILD)/dataMemory.vvp: $(SRC)/dataMemory.v | $(BUILD)
	$(IVERILOG) -s dataMemory -o $@ $<

fourbAdder: $(BUILD)/fourbAdder.vvp
$(BUILD)/fourbAdder.vvp: $(SRC)/fourbAdder.v $(SRC)/fulladder.v | $(BUILD)
	$(IVERILOG) -s fourbAdder -o $@ $(SRC)/fourbAdder.v $(SRC)/fulladder.v

fulladder: $(BUILD)/fulladder.vvp
$(BUILD)/fulladder.vvp: $(SRC)/fulladder.v | $(BUILD)
	$(IVERILOG) -s fulladder -o $@ $<

generateAdder: $(BUILD)/generateAdder.vvp
$(BUILD)/generateAdder.vvp: $(SRC)/generateAdder.v $(SRC)/fulladder.v | $(BUILD)
	$(IVERILOG) -s generateAdder -o $@ $(SRC)/generateAdder.v $(SRC)/fulladder.v

dataflowAdder: $(BUILD)/dataflowAdder.vvp
$(BUILD)/dataflowAdder.vvp: $(SRC)/dataflowAdder.v | $(BUILD)
	$(IVERILOG) -s dataflowAdder -o $@ $<

# ---------------------------------------------------------------------------
# Testbench builds. Unit testbenches need only their module; CPU-level ones
# (alu_tb included -- it also checks the ALU through the cpu) need CPU_SRCS.
# ---------------------------------------------------------------------------

$(BUILD)/fourbAdder_tb.vvp: $(SRC)/fourbAdder.v $(SRC)/fulladder.v $(TB)/fourbAdder_tb.v | $(BUILD)
	$(IVERILOG) -s fourbAdder_tb -o $@ $(SRC)/fourbAdder.v $(SRC)/fulladder.v $(TB)/fourbAdder_tb.v

$(BUILD)/fulladder_tb.vvp: $(SRC)/fulladder.v $(TB)/fulladder_tb.v | $(BUILD)
	$(IVERILOG) -s fulladder_tb -o $@ $(SRC)/fulladder.v $(TB)/fulladder_tb.v

$(BUILD)/immGen_tb.vvp: $(SRC)/immGen.v $(TB)/immGen_tb.v | $(BUILD)
	$(IVERILOG) -s immGen_tb -o $@ $(SRC)/immGen.v $(TB)/immGen_tb.v

$(BUILD)/alu_tb.vvp: $(CPU_SRCS) $(TB)/alu_tb.v | $(BUILD)
	$(IVERILOG) -s alu_tb -o $@ $(CPU_SRCS) $(TB)/alu_tb.v

$(BUILD)/cpu_tb.vvp: $(CPU_SRCS) $(TB)/cpu_tb.v | $(BUILD)
	$(IVERILOG) -s cpu_tb -o $@ $(CPU_SRCS) $(TB)/cpu_tb.v

$(BUILD)/registerFile_tb.vvp: $(CPU_SRCS) $(TB)/registerFile_tb.v | $(BUILD)
	$(IVERILOG) -s registerFile_tb -o $@ $(CPU_SRCS) $(TB)/registerFile_tb.v

$(BUILD)/dataMemory_tb.vvp: $(CPU_SRCS) $(TB)/dataMemory_tb.v | $(BUILD)
	$(IVERILOG) -s dataMemory_tb -o $@ $(CPU_SRCS) $(TB)/dataMemory_tb.v

$(BUILD)/writeBack_tb.vvp: $(CPU_SRCS) $(TB)/writeBack_tb.v | $(BUILD)
	$(IVERILOG) -s writeBack_tb -o $@ $(CPU_SRCS) $(TB)/writeBack_tb.v

$(BUILD)/nextPC_tb.vvp: $(CPU_SRCS) $(TB)/nextPC_tb.v | $(BUILD)
	$(IVERILOG) -s nextPC_tb -o $@ $(CPU_SRCS) $(TB)/nextPC_tb.v

# ---------------------------------------------------------------------------
# Tests. Each: run vvp in sim/, keep the log in build/, fail on FAIL/no-PASS.
# ---------------------------------------------------------------------------

test_all: test_fourbAdder test_fulladder test_register test_registerFile \
          test_mux test_immGen test_dataflowAdder test_generateAdder \
          test_dataMemory test_alu test_pc test_writeBack test_nextPC
	@echo "test_all: ALL PASS"

test_fourbAdder: $(BUILD)/fourbAdder_tb.vvp
	@echo "=== test_fourbAdder ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/fourbAdder_tb.vvp > ../$(BUILD)/fourbAdder_tb.log 2>&1
	@cat $(BUILD)/fourbAdder_tb.log; ! grep -q '^FAIL' $(BUILD)/fourbAdder_tb.log && grep -q '^PASS' $(BUILD)/fourbAdder_tb.log || { echo "test_fourbAdder FAILED"; exit 1; }

test_fulladder: $(BUILD)/fulladder_tb.vvp
	@echo "=== test_fulladder ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/fulladder_tb.vvp > ../$(BUILD)/fulladder_tb.log 2>&1
	@cat $(BUILD)/fulladder_tb.log; ! grep -q '^FAIL' $(BUILD)/fulladder_tb.log && grep -q '^PASS' $(BUILD)/fulladder_tb.log || { echo "test_fulladder FAILED"; exit 1; }

test_immGen: $(BUILD)/immGen_tb.vvp
	@echo "=== test_immGen ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/immGen_tb.vvp > ../$(BUILD)/immGen_tb.log 2>&1
	@cat $(BUILD)/immGen_tb.log; ! grep -q '^FAIL' $(BUILD)/immGen_tb.log && grep -q '^PASS' $(BUILD)/immGen_tb.log || { echo "test_immGen FAILED"; exit 1; }

test_alu: $(BUILD)/alu_tb.vvp
	@echo "=== test_alu ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/alu_tb.vvp > ../$(BUILD)/alu_tb.log 2>&1
	@cat $(BUILD)/alu_tb.log; ! grep -q '^FAIL' $(BUILD)/alu_tb.log && grep -q '^PASS' $(BUILD)/alu_tb.log || { echo "test_alu FAILED"; exit 1; }

test_pc: $(BUILD)/cpu_tb.vvp
	@echo "=== test_pc (tb/cpu_tb.v) ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/cpu_tb.vvp > ../$(BUILD)/cpu_tb.log 2>&1
	@cat $(BUILD)/cpu_tb.log; ! grep -q '^FAIL' $(BUILD)/cpu_tb.log && grep -q '^PASS' $(BUILD)/cpu_tb.log || { echo "test_pc FAILED"; exit 1; }

test_x0: $(BUILD)/registerFile_tb.vvp
	@echo "=== test_x0 (tb/registerFile_tb.v) ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/registerFile_tb.vvp > ../$(BUILD)/registerFile_tb.log 2>&1
	@cat $(BUILD)/registerFile_tb.log; ! grep -q '^FAIL' $(BUILD)/registerFile_tb.log && grep -q '^PASS' $(BUILD)/registerFile_tb.log || { echo "test_x0 FAILED"; exit 1; }

test_registerFile: $(BUILD)/registerFile_tb.vvp
	@echo "=== test_registerFile ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/registerFile_tb.vvp > ../$(BUILD)/registerFile_tb.log 2>&1
	@cat $(BUILD)/registerFile_tb.log; ! grep -q '^FAIL' $(BUILD)/registerFile_tb.log && grep -q '^PASS' $(BUILD)/registerFile_tb.log || { echo "test_registerFile FAILED"; exit 1; }

test_dataMemory: $(BUILD)/dataMemory_tb.vvp
	@echo "=== test_dataMemory ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/dataMemory_tb.vvp > ../$(BUILD)/dataMemory_tb.log 2>&1
	@cat $(BUILD)/dataMemory_tb.log; ! grep -q '^FAIL' $(BUILD)/dataMemory_tb.log && grep -q '^PASS' $(BUILD)/dataMemory_tb.log || { echo "test_dataMemory FAILED"; exit 1; }

test_writeBack: $(BUILD)/writeBack_tb.vvp
	@echo "=== test_writeBack ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/writeBack_tb.vvp > ../$(BUILD)/writeBack_tb.log 2>&1
	@cat $(BUILD)/writeBack_tb.log; ! grep -q '^FAIL' $(BUILD)/writeBack_tb.log && grep -q '^PASS' $(BUILD)/writeBack_tb.log || { echo "test_writeBack FAILED"; exit 1; }

test_nextPC: $(BUILD)/nextPC_tb.vvp
	@echo "=== test_nextPC ==="
	@cd $(SIM) && $(VVP) ../$(BUILD)/nextPC_tb.vvp > ../$(BUILD)/nextPC_tb.log 2>&1
	@cat $(BUILD)/nextPC_tb.log; ! grep -q '^FAIL' $(BUILD)/nextPC_tb.log && grep -q '^PASS' $(BUILD)/nextPC_tb.log || { echo "test_nextPC FAILED"; exit 1; }

# No testbench exists for these modules yet: compile-check only (see header).
test_register: register
	@echo "test_register: no testbench (tb/*register*_tb.v missing) -- compile-check only"

test_mux: mux
	@echo "test_mux: no testbench (tb/mux_tb.v missing) -- compile-check only"

test_dataflowAdder: dataflowAdder
	@echo "test_dataflowAdder: no testbench (tb/dataflowAdder_tb.v missing) -- compile-check only"

test_generateAdder: generateAdder
	@echo "test_generateAdder: no testbench (tb/generateAdder_tb.v missing) -- compile-check only"
