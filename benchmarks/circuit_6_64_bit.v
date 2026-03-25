`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Innocent Mochahari
// 
// Create Date: 07/31/2025 12:39:57 PM
// Design Name: 
// Module Name: circuit_6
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
 parameter WIDTH = 64; 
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

module subtractor(A, B, Y);
    parameter WIDTH = 64;
    input [WIDTH-1:0] A, B;
    output reg [WIDTH-1:0] Y;
    always@(*) begin
        Y = A - B;
    end
endmodule

module comparator(A, B, greater, equal);
    parameter WIDTH = 64;
    input [WIDTH-1:0] A, B;
    output greater, equal;
    
    assign greater = (A > B) ? 1'b1 : 1'b0;
    assign equal = (A == B) ? 1'b1 : 1'b0;
    
endmodule

module circuit_6_64_bit(a, b, Result);
    parameter WIDTH = 64;
    input [WIDTH-1:0] a, b;
    output [WIDTH-1:0] Result;
    
    wire [WIDTH-1:0] a1, s1;
    wire greater_1;
    
    carryskipadder adder_carryskip_1(.A(a), .B(b), .carryin(1'b0), .Y(a1), .carryout());
    subtractor subtractor_1(.A(a), .B(b), .Y(s1));
    
    comparator comparator_1(.A(a), .B(b), .greater(greater_1), .equal());
    
    assign Result = greater_1 ? a1 : s1;
    
endmodule