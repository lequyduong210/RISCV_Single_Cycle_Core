module singlecycle(
	input logic 			i_clk,
	input logic 			i_reset,
	input  logic [31:0]  i_io_sw,	 
   output logic [31:0]  o_io_ledr,
   output logic [31:0]  o_io_ledg,
   output logic [31:0]  o_io_lcd,
   output logic [6:0]   o_io_hex0,
   output logic [6:0]   o_io_hex1,
   output logic [6:0]   o_io_hex2,
   output logic [6:0]   o_io_hex3,
   output logic [6:0]   o_io_hex4,
   output logic [6:0]   o_io_hex5,
   output logic [6:0]   o_io_hex6,
   output logic [6:0]   o_io_hex7,
	output logic [31:0]  o_pc_debug,
	output logic 			o_insn_vld
);
	logic [31:0] mux2_pc_add;
	logic [31:0] pc_mux_4;
	logic [31:0] mux2_alu_rs1;
	logic [31:0] pc_imem_addr;
	logic [31:0] o_ins;
	logic [31:0] mux3_reg_dataW;
	logic 		 control_reg_RegWEn;
	logic [31:0] reg_brc_rs1;
	logic [31:0] reg_mux2_rs2;
	logic [31:0] imm_mux2_out;
	logic 		 control_mux2_opbsel;
	logic [3:0]  control_alu_op;
	logic 		 control_mux2_opasel;
	logic 		 control_mux2_pcsel;
	logic 		 control_brc_un;
	logic 		 brc_control_equal;
	logic 		 brc_control_less;
	logic [31:0] mux2_alu_out;	
	logic [2:0]  control_lsu_funct3;
	logic [31:0] alu_lsu_addr;
	logic 		 control_lsu_wren;
	logic [31:0] lsu_mux3_dataR;
	logic [1:0]  control_mux3_wbsel;
	
	
	pc pc_inst(
	.i_clk(i_clk),
	.i_pc(mux2_pc_add),
	.i_rst(i_reset),
	.o_pc(pc_imem_addr)
	);
	
	pc_add_4 pc_add_4_inst(
	.i_pc(pc_imem_addr),
	.o_pc_add_4(pc_mux_4)
	);
	
	imem imem_isnt(
	.i_addr(pc_imem_addr),
	.o_ins (o_ins)
	);
	
	regfile regfile_inst(
	.i_clk(i_clk),
	.i_rst(i_reset),
	.i_rd(o_ins[11:7]),
	.i_rs1_addr(o_ins[19:15]),
	.i_rs2_addr(o_ins[24:20]),
	.i_dataW(mux3_reg_dataW),
	.i_RegWEn(control_reg_RegWEn),
	.o_rs1_data(reg_brc_rs1),
	.o_rs2_data(reg_mux2_rs2)
	);
	
	immgen immgen_isnt(
	 .instr(o_ins),     // Lệnh đầu vào
    .o_immgen (imm_mux2_out)  // Giá trị immediate đầu ra
	 );
	 
	mux2 mux2_rs2(
			.I0(reg_mux2_rs2),
			.I1(imm_mux2_out),
         .sel(control_mux2_opbsel),
			.out(mux2_alu_out)
	);

	alu alu_inst(
			.i_op_a(mux2_alu_rs1),
			.i_op_b(mux2_alu_out),
			.i_alu_op(control_alu_op),
			.o_alu_data(alu_lsu_addr)
		);
		
	lsu lsu_inst(
		.i_clk(i_clk),
		.i_rst(i_reset),	
		.i_lsu_addr(alu_lsu_addr),
		.i_st_data(reg_mux2_rs2),
		.i_lsu_wren(control_lsu_wren),
		.i_io_sw(i_io_sw),
		.i_funct3(control_lsu_funct3),
		.o_io_ledr(o_io_ledr),
		.o_io_ledg(o_io_ledg),
		.o_io_lcd(o_io_lcd),
		.o_io_hex0(o_io_hex0),
		.o_io_hex1(o_io_hex1),
		.o_io_hex2(o_io_hex2),
		.o_io_hex3(o_io_hex3),
		.o_io_hex4(o_io_hex4),
		.o_io_hex5(o_io_hex5),
		.o_io_hex6(o_io_hex6),
		.o_io_hex7(o_io_hex7),
		.o_ld_data(lsu_mux3_dataR)
	);
		
	mux3 mux3_inst(
			.I0(lsu_mux3_dataR),
			.I1(alu_lsu_addr),
			.I2(pc_mux_4),
         .sel(control_mux3_wbsel),
			.out(mux3_reg_dataW)
);
  
	control_logic control_logic_inst(
			 .i_inst(o_ins),
			 .i_br_less(brc_control_less),
			 .i_br_equal(brc_control_equal),
			 .o_mem_wren(control_lsu_wren),
			 .o_rd_wren(control_reg_RegWEn),
			 .o_insn_vld(o_insn_vld),
			 .o_alu_op(control_alu_op),
			 .o_opb_sel(control_mux2_opbsel),
			 .o_wb_sel(control_mux3_wbsel),
			 .o_br_un(control_brc_un),
			 .o_opa_sel(control_mux2_opasel),
			 .o_pc_sel(control_mux2_pcsel),
			 .o_funct3(control_lsu_funct3)
			 );
	branch branch_inst(
			  .i_rs1_data(reg_brc_rs1),
			  .i_rs2_data(reg_mux2_rs2),
	        .i_br_un(control_brc_un),
	        .o_br_less(brc_control_less),
	        .o_br_equal(brc_control_equal)
			 );
	mux2 mux2_rs1(
			.I0(reg_brc_rs1),
			.I1(pc_imem_addr),
         .sel(control_mux2_opasel),
			.out(mux2_alu_rs1)
);
	
	mux2 mux2_pc(
			.I0(pc_mux_4),
			.I1(alu_lsu_addr),
         .sel(control_mux2_pcsel),
			.out(mux2_pc_add)
);
	
	
	assign o_pc_debug = pc_imem_addr;

endmodule

			 
	
	
	