
// FULL SUBTRACTOR 32 bit
module full_sub_32bit(
  input logic [31:0] A, B,
  input logic C_in,
  output logic [31:0] S,
  output logic  C_borrow,
  output logic V_flag,
  output logic C_out
);
  // ngõ ra B xor C_in = 1 tính bù 2 của B
  logic [31:0] B_1;
  assign B_1 = B ^ {32{C_in}};
  full_adder_32bit full_sub_32bit_inst(.A(A), .B(B_1), .S(S), .C_in(C_in), .C_out(C_out), .V_flag(V_flag));
  assign C_borrow = ~C_out;
endmodule


// FULL ADDER 1 bit
module FULL_ADDER(
	output logic S, C_out,
	input logic A, B, C_in
);

  wire HA0_C, HA0_S, HA1_C;
  
  HALF_ADDER HA0(.S(HA0_S), .C(HA0_C), .A(A), .B(B));
  HALF_ADDER HA1(.S(S), .C(HA1_C), .A(HA0_S), .B(C_in));
  or or_gate0(C_out, HA0_C, HA1_C);
  
endmodule

// FULL ADDER 4 bit
module full_adder_4bit(
	input logic  [3:0] A,
	input logic  [3:0] B,
	input logic	   C_in,
	output logic [3:0] S,
	output logic	   C_out
);	
	logic [2:0] carry;

	FULL_ADDER fa0(.S(S[0]), .C_out(carry[0]), .A(A[0]), .B(B[0]), .C_in(C_in));
	FULL_ADDER fa1(.S(S[1]), .C_out(carry[1]), .A(A[1]), .B(B[1]), .C_in(carry[0]));
	FULL_ADDER fa2(.S(S[2]), .C_out(carry[2]), .A(A[2]), .B(B[2]), .C_in(carry[1]));
	FULL_ADDER fa3(.S(S[3]), .C_out(C_out), .A(A[3]), .B(B[3]), .C_in(carry[2]));
endmodule

// FULL ADDER 8 bit
module full_adder_8bit(
	input logic  [7:0] A,
	input logic  [7:0] B,
	input logic	   C_in,
	output logic [7:0] S,
	output logic	   C_out
);	
	logic carry;

	full_adder_4bit fa0(.S(S[3:0]), .C_out(carry), .A(A[3:0]), .B(B[3:0]), .C_in(C_in));
	full_adder_4bit fa1(.S(S[7:4]), .C_out(C_out), .A(A[7:4]), .B(B[7:4]), .C_in(carry));

endmodule

// FULL ADDER 16 bit
module full_adder_16bit(
	input logic  [15:0] A,
	input logic  [15:0] B,
	input logic	    C_in,
	output logic [15:0] S,
	output logic	    C_out
);	
	logic carry;

	full_adder_8bit fa0(.S(S[7:0]), .C_out(carry), .A(A[7:0]), .B(B[7:0]), .C_in(C_in));
	full_adder_8bit fa1(.S(S[15:8]), .C_out(C_out), .A(A[15:8]), .B(B[15:8]), .C_in(carry));

endmodule

// FULL ADDER 32 bit
module full_adder_32bit(
	input logic  [31:0] A,
	input logic  [31:0] B,
	input logic	    C_in,
	output logic [31:0] S,
	output logic	    C_out,
	output logic 	    V_flag
);	
	logic carry;

	full_adder_16bit fa0(.S(S[15:0]), .C_out(carry), .A(A[15:0]), .B(B[15:0]), .C_in(C_in));
	full_adder_16bit fa1(.S(S[31:16]), .C_out(C_out), .A(A[31:16]), .B(B[31:16]), .C_in(carry));

	assign V_flag = (~A[31] & ~B[31] & S[31]) | (A[31] & B[31] & ~S[31]);
endmodule

// HALF ADDER
module HALF_ADDER(
	input logic A, B,
	output logic S, C
);  

  xor xor_gate0(S, A, B);
  and and_gate0(C, A, B);
  
endmodule

// Module SLL
module alu_sll(
    input  logic [31:0] i_data,
    input  logic [4:0]  i_shift,
    output logic [31:0] o_sll
);
    logic [31:0] s1, s2, s3, s4, s5;

    // xét bit n (0 -> 4) thanh ghi rs2 , nếu = 1 thì chèn 2^n bit 0 vào LSB, số bit
    // giữ lại = 31 - 2^n, = 0  thì giữ nguyên
    assign s1 = i_shift[0] ? {i_data[30:0], 1'b0} : i_data; 
    assign s2 = i_shift[1] ? {s1[29:0], 2'b00} : s1;
    assign s3 = i_shift[2] ? {s2[27:0], 4'h0} : s2; 
    assign s4 = i_shift[3] ? {s3[23:0], 8'h00} : s3; 
    assign s5 = i_shift[4] ? {s4[15:0], 16'h0000} : s4; 
    assign o_sll = s5; 
endmodule

// Module SRL
module alu_srl(
    input  logic [31:0] i_data,
    input  logic [4:0]  i_shift,
    output logic [31:0] o_srl
);
    logic [31:0] s1, s2, s3, s4, s5;

    // xét bit n (0 -> 4) thanh ghi rs2, nếu = 1 thì chèn 2^n bit 0 vào MSB
    assign s1 = i_shift[0] ? {1'b0, i_data[31:1]} : i_data;
    assign s2 = i_shift[1] ? {2'b0, s1[31:2]} : s1;
    assign s3 = i_shift[2] ? {4'h0, s2[31:4]} : s2;
    assign s4 = i_shift[3] ? {8'h00, s3[31:8]} : s3;
    assign s5 = i_shift[4] ? {16'h0000, s4[31:16]} : s4;
    assign o_srl = s5; 
endmodule

// Module SRA
module alu_sra(
    input  logic [31:0] i_data,
    input  logic [4:0]  i_shift,
    output logic [31:0] o_sra
);
    logic [31:0] s1, s2, s3, s4, s5;
   
    // xét bit n (0 -> 4) thanh ghi rs2, nếu = 1 thì chèn 2^n bit thứ 31 vào MSB
    assign s1 = i_shift[0] ? {i_data[31], i_data[31:1]} : i_data;
    assign s2 = i_shift[1] ? {{2{i_data[31]}}, s1[31:2]} : s1;
    assign s3 = i_shift[2] ? {{4{i_data[31]}}, s2[31:4]} : s2;
    assign s4 = i_shift[3] ? {{8{i_data[31]}}, s3[31:8]} : s3;
    assign s5 = i_shift[4] ? {{16{i_data[31]}}, s4[31:16]} : s4;
    assign o_sra = s5; 
endmodule

module alu_slt(
	input logic [31:0] i_data1,
	input logic [31:0] i_data2,
	output logic o_slt
);
	logic 	     v_flag;
	logic [31:0] sub_result;
	full_sub_32bit full_sub_inst(.A(i_data1), .B(i_data2), .C_in(1'b1), .S(sub_result), .C_borrow(), .V_flag(v_flag), .C_out());
	assign o_slt = sub_result[31] ^ v_flag;
endmodule

module alu_sltu(
	input logic [31:0] i_data1,
	input logic [31:0] i_data2,
	output logic o_sltu
);
	logic 		 c_borrow;
	logic [31:0] sub_result;
	full_sub_32bit full_sub_inst(.A(i_data1), .B(i_data2), .C_in(1'b1), .S(), .C_borrow(c_borrow), .V_flag(), .C_out());
	assign o_sltu = c_borrow;
endmodule
	