`timescale 1ns / 1ps
package riscv_def;
    typedef enum logic[3:0]{
    alu_add = 4'b0000,
    alu_sub = 4'b0001,
    alu_xor = 4'b0010,
    alu_or  = 4'b0011,
    alu_and = 4'b0100,
    alu_sll = 4'b0101,
    alu_srl = 4'b0110,
    alu_sra = 4'b0111,
    alu_slt = 4'b1000,
    alu_sltu= 4'b1001
    } alu_ctrl_e;
    
    typedef enum logic[6:0]{
    op_R      = 7'b0110011,
    op_I      = 7'b0010011,
    op_LOAD   = 7'b0000011,
    op_STORE  = 7'b0100011,
    op_BRANCH = 7'b1100011,
    op_LUI    = 7'b0110111,
    op_AUIPC  = 7'b0010111,
    op_JAL    = 7'b1101111,
    op_JALR   = 7'b1100111
    } opcode_e;
 endpackage