module shiftaddmultiplier(A, B, product);
    parameter WIDTH=32;

    input  [WIDTH-1:0] A;
    input  [WIDTH-1:0] B;
    output [(2*WIDTH)-1:0] product;

    wire [(2*WIDTH)-1:0] partial_prod [0:WIDTH-1];
    wire [(2*WIDTH)-1:0] sum [0:WIDTH-1];

    genvar gi;
    generate
        for (gi = 0; gi < WIDTH; gi = gi + 1) begin : partial_generation
            assign partial_prod[gi] = B[gi] ? (A << gi) : {(2*WIDTH){1'b0}};
        end
    endgenerate

    assign sum[0] = partial_prod[0];
    generate
        for (gi = 1; gi < WIDTH; gi = gi + 1) begin : addition_chain
            assign sum[gi] = sum[gi-1] + partial_prod[gi];
        end
    endgenerate

    assign product = sum[WIDTH-1];
endmodule



module ripplecarryadder(A, B, carryin, Y, carryout);
  parameter WIDTH=32;
  
  input [WIDTH-1:0] A, B;
  input carryin;
  output [WIDTH-1:0] Y;
  output carryout;
  
  wire carry_intermediate [0: WIDTH]; 
  
  assign carry_intermediate[0] = carryin;
  
  genvar gi;
  generate
    for (gi = 0; gi < WIDTH; gi = gi + 1) begin : chain
        assign Y[gi] = A[gi] ^ B[gi] ^ carry_intermediate[gi];
        assign carry_intermediate[gi + 1] = (A[gi] & B[gi]) | (A[gi] & carry_intermediate[gi]) | (B[gi] & carry_intermediate[gi]);        
    end 
  endgenerate

  assign carryout = carry_intermediate[WIDTH];
  
endmodule


module circuit_1_32_bit(a, b, Result);
parameter WIDTH=32;
input [WIDTH-1:0] a, b;
output [(WIDTH*2)-1:0] Result;
wire [WIDTH-1:0] w1, w2;

ripplecarryadder adder_ripplecarrry_1(.A(a), .B(b), .carryin(1'b0), .Y(w1), .carryout());
ripplecarryadder adder_ripplecarrry_2(.A(a), .B(b), .carryin(1'b0), .Y(w2), .carryout());
shiftaddmultiplier multiplier_shiftadd_1(.A(w1), .B(w2), .product(Result));

endmodule