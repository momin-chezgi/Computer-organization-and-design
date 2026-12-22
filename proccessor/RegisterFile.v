module RegisterFile (input [4:0] rs1, rs2, rd, input clk, regWrite, input [31:0]wrData, output reg [31:0] rdData1, rdData2);

    // wire [31:0] register; // bit vector, packed array, this is a 32-bit number
    // wire register [31:0]; // unpacked array these are 32 1-bit numbers

    reg [31:0] cells [31:0];

    always @(posedge clk) begin
        if (regWrite)
            cells[rd] <= wrData;
    end

    always @(*) begin
        rdData1 = cells [rs1];
        rdData2 = cells [rs2];
    end

    initial begin
        $readmemh ("reg.hex", cells);
    end

endmodule