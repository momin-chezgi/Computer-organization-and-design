module dff0 (input clk, rst, d, output reg q);
    always @(posedge clk /*negedge clk*/) begin // synchronous reset
        if (rst == 1) // active high
            q <= 0;
        else
            q <= d;
    end
endmodule

module dff1 (input clk, rst, d, output reg q);
    always @(posedge clk) begin // synchronous reset
        if (rst == 0) // active low
            q <= 0;
        else
            q <= d;
    end
endmodule

module dff2 (input clk, rst, d, output reg q);
    always @(posedge clk, posedge rst) begin // asynchronous reset
        if (rst == 1) // active high
            q <= 0;
        else
            q <= d;
    end
endmodule

module dff3 (input clk, rst, d, output reg q);
    always @(posedge clk, negedge rst) begin // asynchronous reset
        if (rst == 0) // active low
            q <= 0;
        else
            q <= d;
    end
endmodule
