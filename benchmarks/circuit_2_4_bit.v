`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/23/2025 10:18:58 AM
// Design Name: 
// Module Name: add_mul_2
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ripplecarryadder(A, B, carryin, Y, carryout);
  parameter WIDTH=4;
  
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


module carrylookaheadadder (A, B, C0, Sum, carryout);
  // use width = 2 for 2 bit otherwise use width = 4 hybrid modules for higher bits
  parameter WIDTH=4;
  input  [WIDTH-1:0] A, B;
  input        C0;
  output [WIDTH-1:0] Sum;
  output       carryout;

  wire [WIDTH-1:0] P, G;
//  wire [WIDTH-1:0] C;
  
  wire [WIDTH:0] C;
  assign C[0] = C0;

  assign P = A ^ B;
  assign G = A & B;

    generate
      if (WIDTH == 2) begin
        assign C[1] = G[0] | (P[0] & C0);
        assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C0);
        assign Sum = P ^ { C[1], C0 };
        assign carryout = C[2];
      end else begin
        assign C[1] = G[0] | (P[0] & C0);
        assign C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C0);
        assign C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C0);
        assign C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & C0);
        assign Sum = P ^ { C[3], C[2], C[1], C0 };
        assign carryout = C[4];
      end
    endgenerate
endmodule

module shiftaddmultiplier(A, B, product);
    parameter WIDTH=4;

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





module circuit_2_4_bit(a, b, operation, Result);
parameter WIDTH=4;
input [WIDTH-1:0] a,b;
input [1:0] operation;
wire [WIDTH:0] a1, a2, a3;
wire [(WIDTH*2)-1:0] m1;

output reg [(WIDTH*2)-1:0] Result;

ripplecarryadder adder_ripplecarry_1(.A(a), .B(b), .carryin(1'b0), .Y(a1[WIDTH-1:0]), .carryout(a1[WIDTH]));
carrylookaheadadder adder_carrylookahead_2(.A(a), .B(b), .C0(1'b0), .Sum(a2[WIDTH-1:0]), .carryout(a2[WIDTH]));
carrylookaheadadder adder_carrylookahead_3(.A(a), .B(b), .C0(1'b0), .Sum(a3[WIDTH-1:0]), .carryout(a3[WIDTH]));
shiftaddmultiplier multiplier_shiftadd_1(.A(a), .B(b), .product(m1));

always@(*)
begin
    case(operation)
        2'b00: Result = {{(WIDTH-1){1'b0}}, a1};
        2'b01: Result = {{(WIDTH-1){1'b0}}, a2};
        2'b10: Result = {{(WIDTH-1){1'b0}}, a3};
        2'b11: Result = m1;
    endcase
end

endmodule
