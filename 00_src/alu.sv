module alu(
  input logic  [31:0] i_op_a,
  input logic  [31:0] i_op_b,
  input logic  [3:0]  i_alu_op,
  output logic [31:0] o_alu_data
);
	
	
	logic [31:0] add_result;
	logic [31:0] sub_result;
	logic [31:0] sll_result;
  	logic [31:0] srl_result;
	logic [31:0] sra_result;
	logic 	     slt_result;
	logic 	     sltu_result;
	logic 	     v_flag_add;
	logic 	     c_out_add;
	logic        v_flag_sub;
	logic 	     c_out_sub;
	logic        c_borrow;
	
	
    localparam ALU_ADD      = 4'b0000;
    localparam ALU_SUB      = 4'b0001;
    localparam ALU_SLL      = 4'b0010;
    localparam ALU_SLT      = 4'b0011;
    localparam ALU_SLTU     = 4'b0100;
    localparam ALU_XOR      = 4'b0101;
    localparam ALU_SRL      = 4'b0110;
    localparam ALU_SRA      = 4'b0111;
    localparam ALU_OR       = 4'b1000;
    localparam ALU_AND      = 4'b1001;
    localparam ALU_LUI	    = 4'b1010;
    //localparam ALU_XXX      = 4'b1111;
  full_adder_32bit fa_inst(
			.A(i_op_a), 
			.B(i_op_b),
			.C_in(1'b0),
			.S(add_result),
			.V_flag(v_flag_add),
			.C_out(c_out_add)
			);
		
	full_sub_32bit fs_inst(
			.A(i_op_a), 
			.B(i_op_b),
			.C_in(1'b1),
			.S(sub_result),
			.V_flag(v_flag_sub),
			.C_out(c_out_sub),
			.C_borrow(c_borrow)
			);
			
	alu_sll sll_inst(
			.i_data(i_op_a),
			.i_shift(i_op_b[4:0]),
			.o_sll	(sll_result)
	);

	alu_srl srl_inst(
			.i_data(i_op_a),
			.i_shift(i_op_b[4:0]),
			.o_srl	(srl_result)
	);
	
	alu_sra sra_inst(
			.i_data(i_op_a),
			.i_shift(i_op_b[4:0]),
			.o_sra	(sra_result)
	);
	
	alu_slt slt_inst(
			.i_data1(i_op_a),
			.i_data2(i_op_b),
			.o_slt(slt_result)
	);
	
	alu_sltu sltu_inst(
			.i_data1(i_op_a),
			.i_data2(i_op_b),
			.o_sltu(sltu_result)
	);
		
	
  always_comb begin
    case (i_alu_op)
      ALU_ADD:	o_alu_data = add_result;
      ALU_SUB: o_alu_data = sub_result;
      ALU_AND:	o_alu_data = i_op_a & i_op_b;
      ALU_OR:	o_alu_data = i_op_a | i_op_b;
      ALU_XOR:	o_alu_data = i_op_a ^ i_op_b;
      ALU_SLL:	o_alu_data = sll_result;
      ALU_SRL:	o_alu_data = srl_result;
      ALU_SRA:	o_alu_data = sra_result;
		ALU_LUI: o_alu_data = i_op_b;
		ALU_SLT: o_alu_data = {31'b0, slt_result};
		ALU_SLTU:o_alu_data = {31'b0, sltu_result};
      default : o_alu_data = 32'hdeadbeef;
    endcase
  end
endmodule