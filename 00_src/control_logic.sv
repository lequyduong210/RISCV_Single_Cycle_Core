module control_logic(
	input logic [31:0] i_inst,
	input logic i_br_less,
	input logic i_br_equal,
	output logic o_rd_wren,
	output logic o_insn_vld,
	output logic [3:0]o_alu_op,
	output logic o_opa_sel,
	output logic o_opb_sel,
	output logic o_mem_wren,
	output logic [2:0] o_funct3,
	output logic o_br_un,
	output logic o_pc_sel,
	output logic [1:0] o_wb_sel
);
 localparam OP_R_TYPE = 7'b0110011;
 localparam OP_I_TYPE = 7'b0010011;
 localparam OP_I_LOAD = 7'b0000011;
 localparam OP_S_TYPE = 7'b0100011;
 localparam OP_B_TYPE = 7'b1100011;
 localparam OP_J_TYPE = 7'b1101111;
 localparam OP_I_JALR = 7'b1100111;
 localparam OP_U_LUI  = 7'b0110111;
 localparam OP_U_AUIPC = 7'b0010111;
 
 //cu the funct3
 localparam OP_ADD_SUB = 3'b000;
 localparam OP_AND = 3'b111;
 localparam OP_OR = 3'b110;
 localparam OP_XOR = 3'b100;
 localparam OP_SLL = 3'b001;
 localparam OP_SRL_SRA = 3'b101;
 localparam OP_BEQ = 3'b000;
 localparam OP_BNE = 3'b001;
 localparam OP_BLT = 3'b100;
 localparam OP_BGE = 3'b101;
 localparam OP_BLTU = 3'b110;
 localparam OP_BGEU = 3'b111;
 localparam OP_SLT  = 3'b010;
 localparam OP_SLTU = 3'b011;
 
 //alu_op
    localparam ALU_ADD      = 4'b0000;
    localparam ALU_SUB      = 4'b0001;
    localparam ALU_SLL      = 4'b0010;
    localparam ALU_XOR      = 4'b0101;
    localparam ALU_SRL      = 4'b0110;
    localparam ALU_SRA      = 4'b0111;
    localparam ALU_OR       = 4'b1000;
    localparam ALU_AND      = 4'b1001;
	 localparam ALU_LUI		 = 4'b1010;
	 localparam ALU_SLT  	 = 4'b0011;
	 localparam ALU_SLTU 	 = 4'b0100;


 always_comb begin 
	o_rd_wren = 1'b0;
	o_opb_sel = 1'b0;
	o_insn_vld = 1'b0;
	o_mem_wren = 1'b0;
	o_wb_sel = 2'b00;
	o_opa_sel =1'b0;
	o_pc_sel = 1'b0;
	o_alu_op = ALU_ADD;
	o_funct3 = i_inst [14:12];
	case (i_inst[6:0])
		OP_R_TYPE : begin
			o_rd_wren = 1'b1;
			o_insn_vld = 1'b1;
			o_wb_sel = 2'b01;
			
		case (i_inst[14:12])
		OP_ADD_SUB: o_alu_op = (i_inst[30]) ? ALU_SUB : ALU_ADD;
		OP_AND : o_alu_op = ALU_AND;
		OP_OR : o_alu_op = ALU_OR;
		OP_XOR : o_alu_op = ALU_XOR;
		OP_SLL : o_alu_op = ALU_SLL;
		OP_SRL_SRA : o_alu_op = (i_inst[30]) ? ALU_SRA : ALU_SRL;
		OP_SLT  : o_alu_op = ALU_SLT;  
      OP_SLTU : o_alu_op = ALU_SLTU;
		default: o_alu_op = 4'b0000;
		endcase
		end
		
	OP_I_TYPE : begin
		o_rd_wren = 1'b1;
		o_insn_vld = 1'b1;
		o_opb_sel = 1'b1;
		o_wb_sel =1'b01;
		case (i_inst[14:12])
		OP_ADD_SUB: o_alu_op = ALU_ADD;
		OP_AND : o_alu_op = ALU_AND;
		OP_OR : o_alu_op = ALU_OR;
		OP_XOR : o_alu_op = ALU_XOR;
		OP_SLL : o_alu_op = ALU_SLL;
		OP_SRL_SRA : o_alu_op = (i_inst[30]) ? ALU_SRA : ALU_SRL;
		OP_SLT  : o_alu_op = ALU_SLT;  
      OP_SLTU : o_alu_op = ALU_SLTU; 
		
		default: o_alu_op = 4'b0000;
			endcase
		end
	
	OP_I_LOAD : begin
		o_rd_wren = 1'b1;
		o_insn_vld = 1'b1;
		o_opb_sel = 1'b1;
		o_wb_sel = 2'b00;
		o_alu_op = ALU_ADD;
		o_mem_wren = 1'b0;
	 end

	OP_S_TYPE : begin
		o_rd_wren = 1'b0;
		o_insn_vld = 1'b1;
		o_opb_sel = 1'b1;
		o_wb_sel = 2'bxx;
		o_alu_op = ALU_ADD;
		o_mem_wren = 1'b1;
end
	 OP_B_TYPE : begin
		o_opb_sel = 1'b1;
		o_insn_vld = 1'b1;
		o_opa_sel =1'b1;
		o_wb_sel = 2'bxx;
		o_rd_wren = 1'b0;
		o_alu_op = ALU_ADD;
	case (i_inst[14:12])
		OP_BEQ : o_pc_sel = (i_br_equal) ? 1'b1 : 1'b0;
		OP_BNE : o_pc_sel = (i_br_equal) ? 1'b0 : 1'b1;
		OP_BLT : o_pc_sel = (i_br_less) ? 1'b1 : 1'b0;
		OP_BGE : o_pc_sel = (i_br_less) ? 1'b0 : 1'b1;
		OP_BLTU : o_pc_sel = (i_br_less) ? 1'b1 : 1'b0;
		OP_BGEU : o_pc_sel = (i_br_less) ? 1'b0 : 1'b1;
		default: o_pc_sel = 1'b0;
	endcase
	end
	OP_J_TYPE : begin
		o_rd_wren = 1'b1;
		o_opb_sel = 1'b1;
		o_insn_vld = 1'b1;
		o_wb_sel = 2'b10;
		o_opa_sel =1'b1;
		o_pc_sel = 1'b1;
		o_alu_op = ALU_ADD;
		end
		
	OP_I_JALR : begin
		o_rd_wren = 1'b1;
		o_opb_sel = 1'b1;
		o_insn_vld = 1'b1;
		o_wb_sel = 2'b10;
		o_opa_sel =1'b0;
		o_pc_sel = 1'b1;
		o_alu_op = ALU_ADD;
		end
		
	OP_U_LUI : begin
		o_rd_wren = 1'b1;
		o_opb_sel = 1'b1;
		o_insn_vld = 1'b1;
		o_wb_sel = 2'b01;
		o_pc_sel = 1'b0;
		o_alu_op = ALU_LUI;
		end
	OP_U_AUIPC : begin
		o_rd_wren = 1'b1;
		o_opb_sel = 1'b1;
		o_opa_sel = 1'b1;
		o_insn_vld = 1'b1;
		o_wb_sel = 2'b01;
		o_pc_sel = 1'b0;
		o_alu_op = ALU_ADD;
	end
	default: o_insn_vld = 1'b0;
	endcase
	end
	assign o_br_un = i_inst[13];
endmodule 

			
