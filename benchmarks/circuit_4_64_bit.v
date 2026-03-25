`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Innocent Mochahari
// 
// Create Date: 07/31/2025 12:39:57 PM
// Design Name: 
// Module Name: add_mul_4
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

module circuit_4_64_bit(a, b, c, d, Result);
    parameter WIDTH = 64;
    input [WIDTH-1:0] a, b;
    input [WIDTH*2-1:0] c, d;
    output [WIDTH*2+1:0] Result;
    
    wire [WIDTH:0] a1, a2;
    wire [WIDTH*2-1:0] m1;
//    wire [WIDTH*2:0] a3;
    
    carryskipadder adder_carryskip_1(.A(a), .B(b), .carryin(1'b0), .Y(a1[WIDTH-1:0]), .carryout(a1[WIDTH]));
    ripplecarryadder adder_ripplecarry_2(.A(a), .B(b), .carryin(1'b0), .Y(a2[WIDTH-1:0]), .carryout(a2[WIDTH]));
    shiftaddmultiplier multiplier_shiftadd_1(.A(a1[WIDTH-1:0]), .B(a2[WIDTH-1:0]), .product(m1));
    
    carrysaveadder #(.WIDTH(WIDTH*2)) adder_carrysave_3(.A(m1), .B(c), .C(d), .carryin(1'b0), .Y(Result[WIDTH*2:0]), .carryout(Result[WIDTH*2+1]));
    


endmodule
