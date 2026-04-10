	module immgen(
    input  logic [31:0] instr,     // Lệnh đầu vào
    output logic [31:0] o_immgen   // Giá trị immediate đầu ra
);
    
    always_comb begin
        case (instr[6:2])
            7'b00100: // I-type (ALU immediate instructions)
                o_immgen = {{20{instr[31]}}, instr[31:20]};
				 7'b01000: // S-type
                o_immgen = {{20{instr[31]}}, instr[31:25], instr[11:7]};
				7'b00000: // I-load (Load instructions)
                o_immgen = {{20{instr[31]}}, instr[31:20]};
				7'b11000: // B-type
                o_immgen = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            7'b11011: // JAL-type
                o_immgen = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
				7'b11001: // I-type (JALR instruction)
                o_immgen = {{20{instr[31]}}, instr[31:20]};
				7'b01101: // U-type - LUI
                o_immgen = {instr[31:12], 12'b0};
				7'b00101: // AUIPC 
                o_immgen = {instr[31:12], 12'b0};
            
         /*   7'b00000: // I-load (Load instructions)
                o_immgen = {{20{instr[31]}}, instr[31:20]};
           
            7'b11001: // I-type (JALR instruction)
                o_immgen = {{20{instr[31]}}, instr[31:20]};
            
            7'b01000: // S-type
                o_immgen = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            
           7'b11000: // B-type
                o_immgen = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            
            7'b01101: // U-type - LUI
                o_immgen = {instr[31:12], 12'b0};
            
            7'b00101: // AUIPCAUIPC
                o_immgen = {instr[31:12], 12'b0};

            7'b11011: // JAL-type
                o_immgen = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            */
            default:
                o_immgen = 32'b0; 
        endcase
    end
endmodule


