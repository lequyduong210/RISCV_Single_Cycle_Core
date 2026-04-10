module pc(
	input logic i_clk,
	input logic [31:0]i_pc,
	input logic i_rst,
	output logic [31:0] o_pc
);
	  always_ff @(posedge i_clk) 
	begin
        if (i_rst) begin
            o_pc <= 32'b0;
        end else 
	    	o_pc <= i_pc ;
        end
endmodule

	