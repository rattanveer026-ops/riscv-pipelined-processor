`timescale 1ns / 1ps
import riscv_def::*;
 
module alu(
    input  logic[31:0]   rs1,
    input  logic[31:0]   rs2,
    input  alu_ctrl_e     alu_control,
    output logic[31:0]   result,
    output logic         zero_flag  
);

    always_comb begin
        case(alu_control)
            alu_add : result = rs1 + rs2;
            alu_sub : result = rs1 - rs2;
            alu_xor : result = rs1 ^ rs2;
            alu_or  : result = rs1 | rs2;
            alu_and : result = rs1 & rs2;
            alu_sll : result = rs1 << rs2[4:0]; 
            alu_srl : result = rs1 >> rs2[4:0];
            alu_sra : result = $signed(rs1) >>> rs2[4:0];
            alu_slt : result = ($signed(rs1) < $signed(rs2)) ? 32'h1 : 32'h0;
            alu_sltu: result = (rs1 < rs2) ? 32'h1 : 32'h0;
            default : result = 32'h0;
        endcase
    end
 
   
    assign zero_flag = (result == 32'h0);
     
endmodule