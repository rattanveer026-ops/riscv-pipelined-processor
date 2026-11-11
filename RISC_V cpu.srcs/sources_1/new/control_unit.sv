`timescale 1ns / 1ps

module control_unit (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic       funct7_5,
    output logic       reg_write,
    output logic       alu_src,
    output logic       mem_write,
    output logic [1:0] result_src, // 00: ALU, 01: DataMem, 10: PC+4
    output logic       branch,
    output logic       jump,
    output logic [2:0] imm_src,
    output logic [3:0] alu_control
);

    logic [1:0] alu_op;

    // Main Decoder
    always_comb begin
        case (opcode)
            7'b0000011: begin // Load (lw)
                reg_write  = 1'b1;
                imm_src    = 3'b000;
                alu_src    = 1'b1;
                mem_write  = 1'b0;
                result_src = 2'b01;
                branch     = 1'b0;
                jump       = 1'b0;
                alu_op     = 2'b00;
            end
            7'b0100011: begin // Store (sw)
                reg_write  = 1'b0;
                imm_src    = 3'b001;
                alu_src    = 1'b1;
                mem_write  = 1'b1;
                result_src = 2'b00;
                branch     = 1'b0;
                jump       = 1'b0;
                alu_op     = 2'b00;
            end
            7'b0110011: begin // R-type
                reg_write  = 1'b1;
                imm_src    = 3'b000;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                result_src = 2'b00;
                branch     = 1'b0;
                jump       = 1'b0;
                alu_op     = 2'b10;
            end
            7'b0010011: begin // I-type ALU
                reg_write  = 1'b1;
                imm_src    = 3'b000;
                alu_src    = 1'b1;
                mem_write  = 1'b0;
                result_src = 2'b00;
                branch     = 1'b0;
                jump       = 1'b0;
                alu_op     = 2'b10;
            end
            7'b1100011: begin // Branch (beq, bne)
                reg_write  = 1'b0;
                imm_src    = 3'b010;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                result_src = 2'b00;
                branch     = 1'b1;
                jump       = 1'b0;
                alu_op     = 2'b01;
            end
            7'b1101111: begin // JAL
                reg_write  = 1'b1;
                imm_src    = 3'b100;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                result_src = 2'b10;
                branch     = 1'b0;
                jump       = 1'b1;
                alu_op     = 2'b00;
            end
            default: begin
                reg_write  = 1'b0;
                imm_src    = 3'b000;
                alu_src    = 1'b0;
                mem_write  = 1'b0;
                result_src = 2'b00;
                branch     = 1'b0;
                jump       = 1'b0;
                alu_op     = 2'b00;
            end
        endcase
    end

    // ALU Decoder
    always_comb begin
        case (alu_op)
            2'b00: alu_control = 4'b0000; // ADD (for load/store/jal)
            2'b01: alu_control = 4'b0001; // SUB (for branch compare)
            default: begin
                case (funct3)
                    3'b000: alu_control = (opcode[5] && funct7_5) ? 4'b0001 : 4'b0000; // SUB/ADD
                    3'b001: alu_control = 4'b0101; // SLL
                    3'b010: alu_control = 4'b1000; // SLT
                    3'b100: alu_control = 4'b0010; // XOR
                    3'b101: alu_control = funct7_5 ? 4'b0111 : 4'b0110; // SRA/SRL
                    3'b110: alu_control = 4'b0011; // OR
                    3'b111: alu_control = 4'b0100; // AND
                    default: alu_control = 4'b0000;
                endcase
            end
        endcase
    end

endmodule