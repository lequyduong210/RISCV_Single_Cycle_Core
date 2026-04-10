module input_buffer(
	input logic [31:0] i_io_sw,
	output logic [31:0] o_io_sw
);
	assign o_io_sw = i_io_sw;
endmodule