module behavioral_multiplier(A, B, product);
    parameter WIDTH = 4;
    input  [WIDTH-1:0] A;
    input  [WIDTH-1:0] B;
    output [(2*WIDTH)-1:0] product;

    // Yosys will synthesize this into a highly complex, 
    // structurally divergent logic grid.
    assign product = A * B;
endmodule