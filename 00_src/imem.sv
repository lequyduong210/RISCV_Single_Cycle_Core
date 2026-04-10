module imem(
	input logic [31:0] i_addr,
	output logic [31:0] o_ins	
);
		logic [31:0]mem[0:4095] ; //16KiB
		
	initial begin 
	 $readmemh("../02_test/isa.mem", mem);
    end
	assign o_ins = mem[i_addr[31:2]];
endmodule
// test
	