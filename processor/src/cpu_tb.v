`define period 10
module cpu_tb;

    reg clk, rst;

    cpu dut (.clk(clk), .rst(rst));

    integer i;
    integer errors;
    reg [31:0] expectedPC;

    // Plant a known sequential program (registerFile_tb/alu_tb style) instead
    // of relying on sim/instructions.hex, which holds only the first
    // instruction -- bytes past it are uninitialized, and since T10 the
    // next-PC mux decodes the fetched opcode. add x1,x2,x3 at 0 (the same
    // word the hex file held, so the field checks below are unchanged),
    // then NOPs (addi x0,x0,0), which take the default PC+4 path.
    task putInstr; input [31:0] addr; input [31:0] instr; begin
        dut.im.cells[addr[9:0]]   = instr[7:0];
        dut.im.cells[addr[9:0]+1] = instr[15:8];
        dut.im.cells[addr[9:0]+2] = instr[23:16];
        dut.im.cells[addr[9:0]+3] = instr[31:24];
    end endtask

    initial begin
        errors = 0;
        clk = 0;
        rst = 1; // active-high reset: PC register clears pcOut to 0
        #1;

        if (dut.pcOut !== 32'd0) begin
            errors = errors + 1;
            $display("FAIL: after reset PC=%0d, expected 0", dut.pcOut);
        end

        rst = 0;

        putInstr(4*0, 32'h003100b3); // add x1,x2,x3
        putInstr(4*1, 32'h00000013); // addi x0,x0,0 (NOP)
        putInstr(4*2, 32'h00000013); // addi x0,x0,0 (NOP)
        putInstr(4*3, 32'h00000013); // addi x0,x0,0 (NOP)
        putInstr(4*4, 32'h00000013); // addi x0,x0,0 (NOP)
        putInstr(4*5, 32'h00000013); // addi x0,x0,0 (NOP)
        dut.PC.q = 32'd0;

        if (dut.opcode !== 7'b0110011 || dut.rd !== 5'd1 || dut.funct3 !== 3'b000 ||
            dut.rs1 !== 5'd2 || dut.rs2 !== 5'd3 || dut.funct7 !== 7'b0000000) begin
            errors = errors + 1;
            $display("FAIL: fields opcode=%b rd=%0d funct3=%b rs1=%0d rs2=%0d funct7=%b",
             dut.opcode, dut.rd, dut.funct3, dut.rs1, dut.rs2, dut.funct7);
        end

        // Each iteration checks the current PC, then applies one clock edge.
        // add/NOP take the default next-PC path (T10 mux branch 4), so PC
        // walks 0, 4, 8, ... -- branch/jump redirects are covered by nextPC_tb.
        for (i = 0; i < 5; i = i + 1) begin
            expectedPC = i * 4;

            if (dut.pcOut !== expectedPC) begin
                errors = errors + 1;
                $display("FAIL: PC=%0d, expected %0d", dut.pcOut, expectedPC);
            end else begin
                $display("PC=%0d OK", dut.pcOut);
            end

            clk = 1; // posedge clk: PC loads pcIn (= pcOut + 4)
            #(`period/2);
            clk = 0;
            #(`period/2);
        end

        if (dut.pcOut !== 32'd20) begin
            errors = errors + 1;
            $display("FAIL: after 5 clock edges PC=%0d, expected 20", dut.pcOut);
        end else begin
            $display("PC=%0d OK (after 5 clock edges)", dut.pcOut);
        end

        if (errors == 0)
            $display("PASS: PC walked 0, 4, 8, 12, 16, 20 past reset");
        else
            $display("FAIL: %0d PC check(s) failed", errors);

        $finish;
    end
endmodule
