module dataflowAdder/*Subtractor*/ (input [3:0] a, b, output [4:0] s/*, sub*/);
    // assign sub = a - b;
    assign s = a + b;
endmodule