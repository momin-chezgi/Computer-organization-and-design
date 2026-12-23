module dataMemory (input clk, input [31:0] addressIn, input [31:0] dataIn, input memWrite, input memRead, output reg [31:0] dataOut);

    reg [7:0] cells [1023:0]; // 1 KiB

    always @(*) begin
        if (memRead)
            dataOut = cells[addressIn[9:0]];
        else
            dataOut = 0;
    end

    always @(posedge clk) begin
        if (memWrite) begin
            cells[addressIn[9:0]] <= dataIn;
        end
    end

    initial begin
        $readmemh("data.hex", cells);
    end

endmodule