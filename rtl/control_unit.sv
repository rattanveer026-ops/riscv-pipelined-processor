`timescale 1ns / 1ps
// control_unit.sv - full RV32I main decoder + ALU decoder
module control_unit
  import riscv_pkg::*;
(
  input  logic [31:0] instr,
  output ctrl_t       ctrl
);
  logic [6:0] opcode;
  logic [2:0] funct3;
  logic [6:0] funct7;

  assign opcode = instr[6:0];
  assign funct3 = instr[14:12];
  assign funct7 = instr[31:25];

  // ALU operation for OP / OP-IMM, decoded from funct3/funct7
  function automatic alu_op_e arith_op(input logic [2:0] f3, input logic f7_5, input logic is_reg);
    unique case (f3)
      3'b000:  return (is_reg && f7_5) ? ALU_SUB : ALU_ADD;
      3'b001:  return ALU_SLL;
      3'b010:  return ALU_SLT;
      3'b011:  return ALU_SLTU;
      3'b100:  return ALU_XOR;
      3'b101:  return f7_5 ? ALU_SRA : ALU_SRL;
      3'b110:  return ALU_OR;
      default: return ALU_AND;
    endcase
  endfunction

  always_comb begin
    // Safe defaults: a NOP that writes nothing
    ctrl           = '0;
    ctrl.src_a     = SRCA_RS1;
    ctrl.src_b     = SRCB_IMM;
    ctrl.alu_op    = ALU_ADD;
    ctrl.imm_type  = IMM_I;
    ctrl.wb_sel    = WB_ALU;

    unique case (opcode)
      OP_LUI: begin
        ctrl.reg_write = 1'b1;
        ctrl.src_a     = SRCA_ZERO;
        ctrl.imm_type  = IMM_U;
      end
      OP_AUIPC: begin
        ctrl.reg_write = 1'b1;
        ctrl.src_a     = SRCA_PC;
        ctrl.imm_type  = IMM_U;
      end
      OP_JAL: begin
        ctrl.reg_write = 1'b1;
        ctrl.src_a     = SRCA_PC;     // ALU computes PC + imm (target)
        ctrl.imm_type  = IMM_J;
        ctrl.wb_sel    = WB_PC4;
        ctrl.jal       = 1'b1;
      end
      OP_JALR: begin
        ctrl.reg_write = 1'b1;        // ALU computes rs1 + imm (target)
        ctrl.wb_sel    = WB_PC4;
        ctrl.jalr      = 1'b1;
        ctrl.illegal   = (funct3 != 3'b000);
      end
      OP_BRANCH: begin
        ctrl.src_a     = SRCA_PC;     // ALU computes PC + imm (target)
        ctrl.imm_type  = IMM_B;
        ctrl.branch    = 1'b1;
        ctrl.illegal   = (funct3 == 3'b010) || (funct3 == 3'b011);
      end
      OP_LOAD: begin
        ctrl.reg_write = 1'b1;
        ctrl.mem_read  = 1'b1;
        ctrl.wb_sel    = WB_MEM;
        ctrl.illegal   = !(funct3 inside {F3_B, F3_H, F3_W, F3_BU, F3_HU});
      end
      OP_STORE: begin
        ctrl.imm_type  = IMM_S;
        ctrl.mem_write = 1'b1;
        ctrl.illegal   = !(funct3 inside {F3_B, F3_H, F3_W});
      end
      OP_IMM: begin
        ctrl.reg_write = 1'b1;
        ctrl.alu_op    = arith_op(funct3, instr[30], 1'b0);
        // shifts need funct7 = 0000000 (or 0100000 for SRAI)
        ctrl.illegal   = (funct3 == 3'b001 && funct7 != 7'b0) ||
                         (funct3 == 3'b101 && (funct7 & 7'b1011111) != 7'b0);
      end
      OP_REG: begin
        ctrl.reg_write = 1'b1;
        ctrl.src_b     = SRCB_RS2;
        ctrl.alu_op    = arith_op(funct3, instr[30], 1'b1);
        ctrl.illegal   = (funct7 & 7'b1011111) != 7'b0 ||
                         (instr[30] && !(funct3 inside {3'b000, 3'b101}));
      end
      OP_MISC_MEM: begin
        // FENCE / FENCE.I: no-ops for an in-order core with a unified memory
      end
      OP_SYSTEM: begin
        // ECALL / EBREAK / CSR*: no-ops until Zicsr + traps land (Phase 2)
      end
      default: ctrl.illegal = 1'b1;
    endcase

    if (ctrl.illegal) begin
      ctrl.reg_write = 1'b0;
      ctrl.mem_read  = 1'b0;
      ctrl.mem_write = 1'b0;
      ctrl.branch    = 1'b0;
      ctrl.jal       = 1'b0;
      ctrl.jalr      = 1'b0;
    end
  end
endmodule
