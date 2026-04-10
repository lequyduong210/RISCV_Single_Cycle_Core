module mux3(
	input logic [31:0] I0,
	input logic [31:0] I1,
	input logic [31:0] I2,
	input logic [1:0]	sel,
	output logic [31:0] out
);
	assign out = (sel == 2'b10) ? I2 : (sel == 2'b01) ? I1 : I0;
endmodule	