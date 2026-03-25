`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Innocent Mochahari
// 
// Create Date: 07/31/2025 12:39:57 PM
// Design Name: 
// Module Name: circuit_5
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

module subtractor(A, B, Y);
    parameter WIDTH = 64;
    input [WIDTH-1:0] A, B;
    output reg [WIDTH-1:0] Y;
    always@(*) begin
        Y = A - B;
    end
endmodule

module shiftaddmultiplier(A, B, product);
    parameter WIDTH=64;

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
  parameter WIDTH=64;
  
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

module carrysaveadder(A, B, C, carryin, Y, carryout);
  parameter WIDTH=64;
  
  input [WIDTH-1:0] A, B, C;
  input carryin;
  output [WIDTH:0] Y;
  output carryout;
  
  wire [WIDTH-1:0] carry;
  wire [WIDTH-1:0] sum;
  wire [WIDTH:0] rc;
  genvar gi;
  generate
    for (gi = 0; gi < WIDTH; gi = gi + 1) begin : carrysave
        assign sum[gi] = A[gi] ^ B[gi] ^ C[gi];
        assign carry[gi] = A[gi] & B[gi] | B[gi] & C[gi] | A[gi] & C[gi];
    end
  endgenerate
  
  ripplecarryadder #(.WIDTH(WIDTH)) rca_ins(.A({1'b0, sum[WIDTH-1:1]}), .B(carry), .carryin(1'b0), .Y(rc[WIDTH-1:0]), .carryout(rc[WIDTH]));
  
  assign carryout = rc[WIDTH];
  
  assign Y = {rc[WIDTH-1:0], sum[0]};
  
endmodule

module circuit_5_64_bit(a, b, c, operation, Result);
    parameter WIDTH = 64;
    input [WIDTH-1:0] a, b, c;
    input [1:0] operation;
    output reg [WIDTH-1:0] Result;
    
    wire [WIDTH:0] a1;
    wire [WIDTH-1:0] a2, s1, s2;
    
    
    carrysaveadder adder_carrysave_1(.A(a), .B(b), .C(c), .carryin(1'b0), .Y(a1), .carryout());
    ripplecarryadder adder_ripplecarry_2(.A(a), .B(b), .carryin(1'b0), .Y(a2), .carryout());
    subtractor subtractor_1(.A(a), .B(b), .Y(s1));
    subtractor subtractor_2(.A(b), .B(c), .Y(s2));
    
    always@(*)
    begin
        case(operation)
            2'b00: Result = a1[WIDTH-1:0];
            2'b01: Result = a2;
            2'b10: Result = s1;
            2'b11: Result = s2;
        endcase
    end
endmodule








