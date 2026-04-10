module branch(
	input  logic [31:0] i_rs1_data,
	input  logic [31:0] i_rs2_data,
	input  logic        i_br_un,
	output logic        o_br_less,
	output logic        o_br_equal
);
	logic [31:0] sub_result;
	logic v_flag, c_borrow;
	
	// Khởi tạo bộ trừ 32-bit
	full_sub_32bit fs_inst(
		.A(i_rs1_data), 
		.B(i_rs2_data),
		.C_in(1'b1),
		.S(sub_result),
		.V_flag(v_flag),
		.C_borrow(c_borrow),
		.C_out() 
	); 
	
	always_comb begin 
		// 1. Tính cờ Bằng Nhau (Unconditional - luôn luôn tính)
		// Dùng toán tử == cho chuẩn SystemVerilog thay vì XOR toàn bộ bit
		if (i_rs1_data ^ i_rs2_data) begin
			o_br_equal = 1'b0;
		end else begin
			o_br_equal = 1'b1;
		end
		
		// 2. Tính cờ Nhỏ Hơn (Phụ thuộc vào cờ i_br_un)
		if (i_br_un) begin
			// Nhảy KHÔNG DẤU (BLTU, BGEU): Dùng cờ Mượn
			o_br_less = c_borrow; // nếu c_borrow = 1 chứng tỏ rs1 < rs2, = 0 thì rs1 > rs2
		end else begin
			// Nhảy CÓ DẤU (BLT, BGE): Dùng N XOR V
			o_br_less = sub_result[31] ^ v_flag; // rs1 - rs2 
		end
	end
endmodule