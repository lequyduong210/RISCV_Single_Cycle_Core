module dmem(
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic [31:0] i_addr,
    input  logic [2:0]  i_funct3, 
	 input logic i_wren,
  //input  logic [3:0]  i_bmask,
	 input  logic [31:0] i_dataW,
    output logic [31:0] o_dmem
);
	parameter N = 15; // dung luong 2 mu 15 thanh ghi 16 bit (16KB)
  	logic [31:0] dmem [0:(2**(N-2))-1]; 

    initial begin
      $readmemh("../02_test/isa.mem", dmem); 
    end

    localparam LB  = 3'b000;
    localparam LH  = 3'b001;
    localparam LW  = 3'b010;
    localparam LBU = 3'b100;
    localparam LHU = 3'b101;
  	 localparam SB  = 3'b000;
    localparam SH  = 3'b001;
    localparam SW  = 3'b010;

    // 2. Các biến trung gian
    logic [31:0] row_def;
    logic [7:0]  byte_data;
    logic [15:0] half_data;
  	 logic [31:0] data_copy;
    logic [3:0]  i_bmask;

    // Lấy nguyên 1 hàng ra
    assign row_def = dmem[i_addr[31:2]];

    // 3. Khối mạch tổ hợp chọn lọc và mở rộng dữ liệu
    always_comb begin
        // Xét byte 0, 1, 2 hay 3
        case (i_addr[1:0])
            2'b00: byte_data = row_def[7:0];
            2'b01: byte_data = row_def[15:8];
            2'b10: byte_data = row_def[23:16];
            2'b11: byte_data = row_def[31:24];
        endcase

        // Xét half word trong 1 hàng
        case (i_addr[1])
            1'b0: half_data = row_def[15:0];
            1'b1: half_data = row_def[31:16];
        endcase

        // Mở rộng dấu dựa vào funct3
        case (i_funct3)
            LB:  o_dmem = { {24{byte_data[7]}}, byte_data };
            LH:  o_dmem = { {16{half_data[15]}}, half_data };
            LW:  o_dmem = row_def;
            LBU: o_dmem = { 24'b0, byte_data };
            LHU: o_dmem = { 16'b0, half_data };
				default: o_dmem = 32'b0;
        endcase
    end
  // WRITE
always_comb begin
	i_bmask = 4'b0000;
  	data_copy = 32'b0;
  case(i_funct3) 
    SB: begin
      data_copy = {4{i_dataW[7:0]}};
      case(i_addr[1:0])
        2'b00: i_bmask = 4'b0001;
        2'b01: i_bmask = 4'b0010;
        2'b10: i_bmask = 4'b0100;
        2'b11: i_bmask = 4'b1000;
      endcase
    end // end SB
    SH: begin
      data_copy = {2{i_dataW[15:0]}};
      case(i_addr[1])
        1'b0: i_bmask = 4'b0011;
        1'b1: i_bmask = 4'b1100;
      endcase
    end // end SH
    SW: begin
      i_bmask = 4'b1111;
      data_copy = i_dataW;
    end // end SW
	 default: i_bmask = 4'b0000;
  endcase
  end
    
  always_ff @(posedge i_clk) begin
  if (i_wren) begin
      if(i_bmask[0]) dmem[i_addr[31:2]][7:0] <= data_copy[7:0];
      if(i_bmask[1]) dmem[i_addr[31:2]][15:8] <= data_copy[15:8];
      if(i_bmask[2]) dmem[i_addr[31:2]][23:16] <= data_copy[23:16];
      if(i_bmask[3]) dmem[i_addr[31:2]][31:24] <= data_copy[31:24];
  	end 
	end

endmodule