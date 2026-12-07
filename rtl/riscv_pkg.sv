`timescale 1ns / 1ps
// riscv_pkg.sv - shared types and encodings for the RV32I core
package riscv_pkg;

  // ---------------- Opcodes ----------------
  typedef enum logic [6:0] {
    OP_LUI      = 7'b0110111,
    OP_AUIPC    = 7'b0010111,
    OP_JAL      = 7'b1101111,
    OP_JALR     = 7'b1100111,
    OP_BRANCH   = 7'b1100011,
    OP_LOAD     = 7'b0000011,
    OP_STORE    = 7'b0100011,
    OP_IMM      = 7'b0010011,
    OP_REG      = 7'b0110011,
    OP_MISC_MEM = 7'b0001111,
    OP_SYSTEM   = 7'b1110011
  } opcode_e;

  // ---------------- ALU operations ----------------
  typedef enum logic [3:0] {
    ALU_ADD  = 4'd0,
    ALU_SUB  = 4'd1,
    ALU_XOR  = 4'd2,
    ALU_OR   = 4'd3,
    ALU_AND  = 4'd4,
    ALU_SLL  = 4'd5,
    ALU_SRL  = 4'd6,
    ALU_SRA  = 4'd7,
    ALU_SLT  = 4'd8,
    ALU_SLTU = 4'd9
  } alu_op_e;

  // ---------------- Immediate formats ----------------
  typedef enum logic [2:0] {
    IMM_I = 3'd0,
    IMM_S = 3'd1,
    IMM_B = 3'd2,
    IMM_U = 3'd3,
    IMM_J = 3'd4
  } imm_type_e;

  // ---------------- Operand / writeback selects ----------------
  typedef enum logic [1:0] {
    SRCA_RS1  = 2'd0,
    SRCA_PC   = 2'd1,
    SRCA_ZERO = 2'd2
  } src_a_e;

  typedef enum logic [0:0] {
    SRCB_RS2 = 1'b0,
    SRCB_IMM = 1'b1
  } src_b_e;

  typedef enum logic [1:0] {
    WB_ALU = 2'd0,
    WB_MEM = 2'd1,
    WB_PC4 = 2'd2
  } wb_sel_e;

  // ---------------- funct3 encodings ----------------
  localparam logic [2:0] F3_BEQ  = 3'b000, F3_BNE  = 3'b001,
                         F3_BLT  = 3'b100, F3_BGE  = 3'b101,
                         F3_BLTU = 3'b110, F3_BGEU = 3'b111;

  localparam logic [2:0] F3_B  = 3'b000, F3_H  = 3'b001, F3_W = 3'b010,
                         F3_BU = 3'b100, F3_HU = 3'b101;

  // ---------------- Decoded control bundle ----------------
  typedef struct packed {
    logic      reg_write;
    src_a_e    src_a;
    src_b_e    src_b;
    alu_op_e   alu_op;
    imm_type_e imm_type;
    logic      mem_read;
    logic      mem_write;
    wb_sel_e   wb_sel;
    logic      branch;
    logic      jal;
    logic      jalr;
    logic      illegal;
  } ctrl_t;

  localparam logic [31:0] RESET_PC = 32'h8000_0000;

endpackage
