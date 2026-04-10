`timescale 1ns/1ps

module alu_tb;

    // 1. Khai báo các tín hiệu kết nối với ALU khớp với file thiết kế
    logic [31:0] i_op_a;
    logic [31:0] i_op_b;
    logic [3:0]  i_alu_op;
    logic [31:0] o_alu_data;

    // 2. Khởi tạo module ALU (Design Under Verification - DUV)
    alu dut (
        .i_op_a     (i_op_a),
        .i_op_b     (i_op_b),
        .i_alu_op   (i_alu_op),
        .o_alu_data (o_alu_data)
    );

    // 3. Task hỗ trợ hiển thị kết quả giúp code gọn hơn
    task check_result(input [31:0] expected_res, input string op_name);
        #5; // Đợi 5ns để mạch tổ hợp ổn định tín hiệu
        if (o_alu_data === expected_res) begin
            $display("[PASS] %s: A=%h, B=%h, Result=%h", op_name, i_op_a, i_op_b, o_alu_data);
        end else begin
            $display("[FAIL] %s: A=%h, B=%h, Expected=%h, Got=%h", op_name, i_op_a, i_op_b, expected_res, o_alu_data);
        end
    endtask

    // 4. Tiến trình kiểm tra chính
    initial begin
        $display("--- Bat dau kiem tra ALU cho RISC-V RV32I ---");

        // --- Test Case 1: ADD (i_alu_op = 4'b0000) ---
        i_op_a = 32'h0000_0005; 
        i_op_b = 32'h0000_000A; 
        i_alu_op = 4'b0000; 
        check_result(32'h0000_000F, "ADD");

        // --- Test Case 2: SUB (i_alu_op = 4'b0001) ---
        i_op_a = 32'h0000_0014; // 20
        i_op_b = 32'h0000_0006; // 6
        i_alu_op = 4'b0001; 
        check_result(32'h0000_000E, "SUB"); // 14

        // --- Test Case 3: AND (i_alu_op = 4'b1001) ---
        i_op_a = 32'hFFFF_0000;
        i_op_b = 32'hAAAA_BBBB;
        i_alu_op = 4'b1001;
        check_result(32'hAAAA_0000, "AND");

        // --- Test Case 4: OR (i_alu_op = 4'b1000) ---
        i_op_a = 32'h1234_0000;
        i_op_b = 32'h0000_5678;
        i_alu_op = 4'b1000;
        check_result(32'h1234_5678, "OR");

        // --- Test Case 5: XOR (i_alu_op = 4'b0101) ---
        i_op_a = 32'hFF00_FF00;
        i_op_b = 32'h0F0F_0F0F;
        i_alu_op = 4'b0101;
        check_result(32'hF00F_F00F, "XOR");

        $display("--- Ket thuc kiem tra ---");
        $finish;
    end

endmodule