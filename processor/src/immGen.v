// Immediate generator (T4): extracts and sign-extends I/S/B/J immediates
// from the instruction and selects one by opcode. Formats per SPEC.md S4.
// All formats sign-extend from instruction[31]; the /*...*/0 LSB of B/J is
// folded in here, so consumers must not shift again (PLAN.md S2.4).
module immGen (
    input  [31:0] instruction,
    output [31:0] immI,
    output [31:0] immS,
    output [31:0] immB,
    output [31:0] immJ,
    output [31:0] imm
);
    wire [6:0] opcode;

    assign opcode = instruction[6:0];

    // I-type (addi, lw, jalr)
    assign immI = {{20{instruction[31]}}, instruction[31:20]};
    // S-type (sw)
    assign immS = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
    // B-type (beq)
    assign immB = {{19{instruction[31]}}, instruction[31], instruction[7],
                   instruction[30:25], instruction[11:8], 1'b0};
    // J-type (jal)
    assign immJ = {{11{instruction[31]}}, instruction[31], instruction[19:12],
                   instruction[20], instruction[30:21], 1'b0};

    // Opcode-selected immediate for the datapath consumers (ALU in T5/T6,
    // next-PC in T10). R-type opcodes fall through to immI, which is unused
    // for them, keeping the output deterministic.
    assign imm = (opcode == 7'b0100011) ? immS :   // sw
                 (opcode == 7'b1100011) ? immB :   // beq
                 (opcode == 7'b1101111) ? immJ :   // jal
                                          immI;    // addi, lw, jalr, R-type

endmodule
