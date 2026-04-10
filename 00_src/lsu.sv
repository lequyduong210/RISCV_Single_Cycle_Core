module lsu (
	input logic 		  i_clk,
	input logic 		  i_rst,	
	input logic  [31:0] i_lsu_addr,
	input logic  [31:0] i_st_data,
	input logic   		  i_lsu_wren,
	input	logic  [31:0] i_io_sw,
	input logic  [2:0]  i_funct3,
	output logic [31:0] o_io_ledr,
	output logic [31:0] o_io_ledg,
	output logic [31:0] o_io_lcd,
	output logic [6:0]  o_io_hex0,
	output logic [6:0]  o_io_hex1,
	output logic [6:0]  o_io_hex2,
	output logic [6:0]  o_io_hex3,
	output logic [6:0]  o_io_hex4,
	output logic [6:0]  o_io_hex5,
	output logic [6:0]  o_io_hex6,
	output logic [6:0]  o_io_hex7,
	output logic [31:0] o_ld_data
);
	localparam [19:0] INPUT_BUFFER  = 20'h1001_0;
	localparam [15:0] OUTPUT_BUFFER = 16'h1000;
	localparam [15:0] DATA_MEM		  = 16'h0000;
	
	logic output_we, dmem_we;
	logic [31:0] o_io_hex0_reg;
	logic [31:0] o_io_hex4_reg;
	logic [31:0] o_output_buffer;
	logic [31:0] o_input_buffer;
	logic [31:0] o_dmem;
	
	// call back các module
	dmem dmem_inst(
		.i_clk(i_clk),
		.i_rst(i_rst),
		.i_addr(i_lsu_addr),
		.i_funct3(i_funct3),
		.i_wren(dmem_we),
		.i_dataW(i_st_data),
		.o_dmem(o_dmem)
	);
	
	output_buffer output_buffer_inst(
		.i_clk(i_clk),
		.i_rst(i_rst),
		.i_output_data(i_st_data),
		.i_output_addr(i_lsu_addr),
		.i_output_we(output_we),
		.o_io_ledr(o_io_ledr),
		.o_io_ledg(o_io_ledg),
		.o_io_lcd(o_io_lcd),
		.o_io_hex0_hex3(o_io_hex0_reg),
		.o_io_hex4_hex7(o_io_hex4_reg),
		.o_output_buffer(o_output_buffer)
	);
	
	input_buffer input_buffer_inst(
		.i_io_sw(i_io_sw),
		.o_io_sw(o_input_buffer)
	);
	// Nối từng led 7seg
	always_comb begin 
		o_io_hex0 = o_io_hex0_reg[6:0];
		o_io_hex1 = o_io_hex0_reg[14:8];
		o_io_hex2 = o_io_hex0_reg[22:16];
		o_io_hex3 = o_io_hex0_reg[30:24];
		o_io_hex4 = o_io_hex4_reg[6:0];
		o_io_hex5 = o_io_hex4_reg[14:8];
		o_io_hex6 = o_io_hex4_reg[22:16];
		o_io_hex7 = o_io_hex4_reg[30:24];
	end
	
	// GHI
	always_comb begin
		output_we = 1'b0;
		dmem_we = 1'b0;
		if(i_lsu_addr[31:16] == OUTPUT_BUFFER) output_we = i_lsu_wren;
		if(i_lsu_addr[31:16] == DATA_MEM) dmem_we = i_lsu_wren;
	end
	
	//ĐỌC
	always_comb begin
		o_ld_data = 32'b0;
			  if(i_lsu_addr[31:12] == INPUT_BUFFER) o_ld_data = o_input_buffer;
		else if(i_lsu_addr[31:16] == OUTPUT_BUFFER) o_ld_data = o_output_buffer;
		else if(i_lsu_addr[31:16] == DATA_MEM) o_ld_data = o_dmem;
	end
endmodule

