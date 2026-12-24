module fourbAdder_tb;
    ...  [3:0] a;
    ... [3:0] b;
    ... [3:0] s;
    ... cout;
    fourbAdder AdderInst(
        .a(a),
        .b(b),
        .s(s),
        .cout(cout)
    )
    integer i;
    always @(*) begin
        for (i=0 ; i < 10; i = i + 1) begin
            a = $urandom
            b = $urandom
            #1
            $display("%d + %d = %d (with carry %d)"a,b,s, cout)
        end
    end
endmodule