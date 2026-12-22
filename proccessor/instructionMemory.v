module instructionMemory (input [31:0] addressIn, output [31:0] instruction);
    // 2^10 Ki 2^20 Mi 2^30 Gi
     // 2^32 byte = 4 GiB;
    reg [7:0] cells [1023:0]; // 1 KiB
    // little endian instruction memory
    assign instruction [7:0] = cells[addressIn[9:0]];
    assign instruction [15:8] = cells[addressIn[9:0] + 1];
    assign instruction [23:16] = cells[addressIn[9:0] + 2];
    assign instruction [31:24] = cells[addressIn[9:0] + 3];

    // change the output to output reg [31:0] instruction
    // always @(*) begin
    //     instruction [7:0] = cells[addressIn[9:0]];
    //     instruction [15:8] = cells[addressIn[9:0] + 1];
    //     instruction [23:16] = cells[addressIn[9:0] + 2];
    //     instruction [31:24] = cells[addressIn[9:0] + 3];
    // end

    initial begin
        $readmemh ("instructions.hex", cells);
    end

endmodule