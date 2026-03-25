`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Innocent Mochahari
// 
// Create Date: 07/31/2025 12:39:57 PM
// Design Name: 
// Module Name: circuit_8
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


module carrylookaheadadder(A, B, carryin, Sum, carryout);
    parameter WIDTH = 4;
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

module circuit_8_32_bit(a, b, y1, y2, y3, y4);
    parameter WIDTH = 32;
    input [WIDTH-1:0] a, b;
    output [WIDTH:0] y1, y2;
    output [WIDTH-1:0] y3;
    output [WIDTH*2-1:0] y4;
    
    carryskipadder #(.WIDTH(WIDTH)) adder_carryskip_1(.A(a), .B(b), .carryin(1'b0), .Y(y1[WIDTH-1:0]), .carryout(y1[WIDTH]));
    carrylookaheadadder #(.WIDTH(WIDTH)) adder_carrylookahead_2(.A(a), .B(b), .carryin(1'b0), .Sum(y2[WIDTH-1:0]), .carryout(y2[WIDTH]));
    subtractor #(.WIDTH(WIDTH)) subtractor_1(.A(a), .B(b), .Y(y3));
    shiftaddmultiplier #(.WIDTH(WIDTH)) multiplier_1(.A(a), .B(b), .product(y4));
    
endmodule