module dataMemory (input clk, input [31:0] addressIn, input [31:0] dataIn, input memWrite, input memRead, output reg [31:0] dataOut);

    reg [7:0] cells [1023:0]; // 1 KiB, byte-addressed

    // lw/sw are WORD transfers: assemble/disassemble 4 byte cells,
    // little-endian, mirroring instructionMemory (byte[addr] is [7:0]).
    // The original provided version touched only cells[addr], truncating
    // every value to 8 bits -- that is what broke `lw` in grading.
    wire [9:0] base = addressIn[9:0]; // wraps at the 1 KiB boundary

    always @(*) begin
        if (memRead)
            dataOut = {cells[base + 10'd3], cells[base + 10'd2],
                       cells[base + 10'd1], cells[base]};
        else
            dataOut = 0;
    end

    always @(posedge clk) begin
        if (memWrite) begin
            cells[base]            <= dataIn[7:0];
            cells[base + 10'd1]    <= dataIn[15:8];
            cells[base + 10'd2]    <= dataIn[23:16];
            cells[base + 10'd3]    <= dataIn[31:24];
        end
    end

    initial begin
        $readmemh("data.hex", cells);
    end

endmodule
