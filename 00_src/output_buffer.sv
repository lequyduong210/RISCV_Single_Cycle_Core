module output_buffer(
	input logic			  i_clk,
	input logic 		  i_rst,
	input logic  [31:0] i_output_data, 
	input logic  [31:0] i_output_addr,
	input logic 		  i_output_we,
	
	output logic [31:0] o_io_ledr,
	output logic [31:0] o_io_ledg,
	output logic [31:0] o_io_lcd,
	output logic [31:0] o_io_hex0_hex3,
	output logic [31:0] o_io_hex4_hex7,
	output logic [31:0] o_output_buffer
);
	logic [3:0] io_sel;
	assign io_sel = i_output_addr[15:12];
	
	// GHI
	always_ff @(posedge i_clk or posedge i_rst)
	if(i_rst) begin
		o_io_ledr 		<= 32'b0;
		o_io_ledg 		<= 32'b0;
		o_io_lcd  		<= 32'b0;
		o_io_hex0_hex3 <= 32'b0;
		o_io_hex4_hex7 <= 32'b0;
	end else if (i_output_we) begin // đợi tín hiệu wren từ lsu tới output buffer
		// mapped memory cấp 2 xác định ngoại vi nào
		case(io_sel) 
			4'h0 : o_io_ledr <= i_output_data;
			4'h1 : o_io_ledg <= i_output_data;
			4'h2 : o_io_hex0_hex3 <= i_output_data;
			4'h3 : o_io_hex4_hex7 <= i_output_data;
			4'h4 : o_io_lcd <= i_output_data;
			default : ;
		endcase
	end
	
	// ĐỌC
	always_comb begin
			o_output_buffer = 32'b0;
				  if (io_sel == 4'h0) o_output_buffer = o_io_ledr;
			else if (io_sel == 4'h1) o_output_buffer = o_io_ledg;
			else if (io_sel == 4'h2) o_output_buffer = o_io_hex0_hex3;
			else if (io_sel == 4'h3) o_output_buffer = o_io_hex4_hex7;
			else if (io_sel == 4'h4) o_output_buffer = o_io_lcd;
	end
endmodule