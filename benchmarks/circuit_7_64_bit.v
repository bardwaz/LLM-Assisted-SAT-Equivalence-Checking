`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Innocent Mochahari
// 
// Create Date: 07/31/2025 12:39:57 PM
// Design Name: 
// Module Name: circuit_7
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


module carryskipblock_4_bit(A, B, carryin, Y, carryout);
  
  input [3:0] A, B;
  input carryin;
  output [3:0] Y;
  output carryout;
  
  wire carry_intermediate [0: 4]; 
  wire [3:0] propagate;
  wire select;
  
  assign carry_intermediate[0] = carryin;
  
  assign Y[0] = A[0] ^ B[0] ^ carry_intermediate[0];
  assign carry_intermediate[1] = (A[0] & B[0]) | (A[0] & carry_intermediate[0]) | (B[0] & carry_intermediate[0]);      
  assign propagate[0] = A[0] ^ B[0]; 
   
  assign Y[1] = A[1] ^ B[1] ^ carry_intermediate[1];
  assign carry_intermediate[2] = (A[1] & B[1]) | (A[1] & carry_intermediate[1]) | (B[1] & carry_intermediate[1]);  
  assign propagate[1] = A[1] ^ B[1];       
  
  assign Y[2] = A[2] ^ B[2] ^ carry_intermediate[2];
  assign carry_intermediate[3] = (A[2] & B[2]) | (A[2] & carry_intermediate[2]) | (B[2] & carry_intermediate[2]); 
  assign propagate[2] = A[2] ^ B[2];            
  
  assign Y[3] = A[3] ^ B[3] ^ carry_intermediate[3];
  assign carry_intermediate[4] = (A[3] & B[3]) | (A[3] & carry_intermediate[3]) | (B[3] & carry_intermediate[3]); 
  assign propagate[3] = A[3] ^ B[3];
  
  assign select = propagate[0] & propagate[1] & propagate[2] & propagate[3];
  
  assign carryout = select ? carryin : carry_intermediate[4];
  
endmodule

module carryskipadder(A, B, carryin, Y, carryout);
 parameter WIDTH = 4; 
 parameter TEMP = WIDTH / 4;
 input [WIDTH-1:0] A, B;
 input carryin;
 output [WIDTH-1:0] Y;
 output carryout;
 
 wire [TEMP:0] carry_intermediate_of_block;
 assign carry_intermediate_of_block[0] = carryin;
 
 genvar gi;
 generate
    for(gi = 0; gi < TEMP; gi = gi + 1) begin : blocks
//        localparam MSB = 3 + gi*4;
//        localparam LSB = 0 + gi*4;
//        carryskipblock_4_bit cskb_ins(.A(A[MSB:LSB]), .B(B[MSB:LSB]), .carryin(carry_intermediate_of_block[gi]), .Y(Y[MSB:LSB]), .carryout(carry_intermediate_of_block[gi+1]));
      carryskipblock_4_bit cskb_ins (
        .A       (A[gi*4 +: 4]),
        .B       (B[gi*4 +: 4]),
        .carryin (carry_intermediate_of_block[gi]),
        .Y       (Y[gi*4 +: 4]),
        .carryout(carry_intermediate_of_block[gi+1])
      );
    end 
 endgenerate 
 
assign carryout = carry_intermediate_of_block[TEMP];
 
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

module carrysaveadder(A, B, C, carryin, Y, carryout);
  parameter WIDTH=4;
  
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

module cla4 (A, B, C0, Sum, carryout);
  parameter WIDTH=4; //DO NOT CHANGE
  input  [WIDTH-1:0] A, B;
  input        C0;
  output reg [WIDTH-1:0] Sum;
  output reg      carryout;

  wire [WIDTH-1:0] P, G;
  
  reg [WIDTH:0] C;

  assign P = A ^ B;
  assign G = A & B;

  always@(*) begin
      C[0] = C0;
      C[1] = G[0] | (P[0] & C0);
      C[2] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & C0);
      C[3] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & C0);
      C[4] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & C0);
      Sum = P ^ { C[3], C[2], C[1], C0 };
      carryout = C[4];
   end
endmodule

module carrylookaheadadder(A, B, carryin, Sum, carryout);
    parameter WIDTH = 16;
    parameter TEMP = WIDTH / 4;
    input [WIDTH-1:0] A, B;
    input carryin;
    output [WIDTH-1:0] Sum;
    output carryout;
    
    wire [TEMP:0] carry;
    assign carry[0] = carryin;
    
    genvar gi;
    generate
    for (gi = 0; gi < TEMP; gi = gi + 1) begin : hybrid_cla_adder
        localparam MSB = 3 + gi*4;
        localparam LSB = 0 + gi*4;
        cla4 cla_ins(
            .A(A[MSB:LSB]), 
            .B(B[MSB:LSB]), 
            .C0(carry[gi]), 
            .Sum(Sum[MSB:LSB]), 
            .carryout(carry[gi+1])
        );
    end
    endgenerate
    
    assign carryout = carry[TEMP];
 
endmodule


module subtractor(A, B, Y);
    parameter WIDTH = 4;
    input [WIDTH-1:0] A, B;
    output reg [WIDTH-1:0] Y;
    always@(*) begin
        Y = A - B;
    end
endmodule

module comparator(A, B, greater, equal);
    parameter WIDTH = 4;
    input [WIDTH-1:0] A, B;
    output greater, equal;
    
    assign greater = (A > B) ? 1'b1 : 1'b0;
    assign equal = (A == B) ? 1'b1 : 1'b0;
    
endmodule

module circuit_7_64_bit(a, b, c, Result1, Result2);
    parameter WIDTH = 64;
    input [WIDTH-1:0] a, b, c;
    output reg [WIDTH-1:0] Result1;
    output [WIDTH*2-1:0] Result2;
    
    wire [WIDTH-1:0] a1, a2, a3, s1, s2;
    wire [WIDTH:0] a4;
    
//    reg [WIDTH-1:0] muxout;
    wire [1:0] compout;
    
    ripplecarryadder #(.WIDTH(WIDTH)) adder_ripplecarry_1(.A(a), .B(b), .carryin(1'b0), .Y(a1), .carryout());
    carrylookaheadadder #(.WIDTH(WIDTH)) adder_carrylookahead_2(.A(a), .B(b), .carryin(1'b0), .Sum(a2), .carryout());
    carryskipadder #(.WIDTH(WIDTH)) adder_carryskip_3(.A(a), .B(b), .carryin(1'b0), .Y(a3), .carryout());
    carrysaveadder #(.WIDTH(WIDTH)) adder_carrysave_4(.A(a), .B(b), .C(c), .carryin(1'b0), .Y(a4), .carryout());
    
    comparator #(.WIDTH(WIDTH)) comparator_1(.A(a1), .B(a2), .greater(compout[0]), .equal());
    comparator #(.WIDTH(WIDTH)) comparator_2(.A(a3), .B(a4[WIDTH-1:0]), .greater(compout[0]), .equal());
    
    always@(*) begin
        case (compout)
            2'b00 : Result1 = a1;
            2'b01 : Result1 = a2;
            2'b10 : Result1 = a3;
            2'b11 : Result1 = a4[WIDTH-1:0];
        endcase
    end 
    
    subtractor #(.WIDTH(WIDTH)) subtractor_1(.A(a), .B(b), .Y(s1));
    subtractor #(.WIDTH(WIDTH)) subtractor_2(.A(a), .B(b), .Y(s2));
    shiftaddmultiplier #(.WIDTH(WIDTH)) multiplier_1(.A(s1), .B(s2), .product(Result2));
    
endmodule