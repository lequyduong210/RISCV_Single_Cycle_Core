module regfile(
	input logic i_clk,
	input logic i_rst,
	input logic [4:0] i_rd,
	input logic [4:0] i_rs1_addr,
	input logic [4:0] i_rs2_addr,
	input logic [31:0] i_dataW,
	input logic i_RegWEn,
	output logic [31:0] o_rs1_data,
	output logic [31:0] o_rs2_data
);

	logic [31:0] regfile [31:0];
	
	 always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            // Khi reset, tất cả thanh ghi sẽ về giá trị 0
           regfile <= '{default: 32'b0};
		end else begin
					if (i_RegWEn && (i_rd != 5'd0)) begin
            // Ghi vào thanh ghi (ngoại trừ x0)
           	 regfile[i_rd] <= i_dataW;
            end
	end
    end

    // Đọc dữ liệu từ thanh ghi (bất đồng bộ)
    assign o_rs1_data = (i_rs1_addr == 5'd0) ? 32'b0 : regfile[i_rs1_addr];
    assign o_rs2_data = (i_rs2_addr == 5'd0) ? 32'b0 : regfile[i_rs2_addr];

endmodule