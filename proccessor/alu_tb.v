module alu_tb;
    reg [31:0] a, b;
    wire [31:0] o;
    reg [1:0] c;
    alu aluInstance (
        .a(a),
        .b(b),
        .c(c),
        .o(o)
    );
    integer i;
    initial begin
        for (i = 0; i < 100; i = i + 1) begin
            a = $urandom; // generates a 32 bit pseudo random integer
            b = $urandom;
            c = $urandom;
            #1;
            $display (o);
        end
        // a = 32'd54;
        // b = 32'd32;
        // c = 1;
        // #1;
        // if (o == 22)
        //     $display ("%d is correct", o);
        // else
            // $display ("%d is incorrect", o);
    end

endmodule