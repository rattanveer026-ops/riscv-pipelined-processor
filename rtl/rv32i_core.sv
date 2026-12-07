`timescale 1ns / 1ps
// rv32i_core.sv - single-cycle RV32I core
//
// The core talks to memory through two simple ports (instruction fetch and
// data). They are combinational-read today; Milestone 4 replaces them with a
// valid/ready handshake so caches and a bus can sit behind them.
module rv32i_core
  import riscv_pkg::*;
(
  input  logic        clk,
  input  logic        rst,

  // instruction port
  output logic [31:0] imem_addr,
  input  logic [31:0] imem_rdata,

  // data port
  output logic        dmem_req,      // load or store this cycle
  output logic        dmem_we,
  output logic [31:0] dmem_addr,     // word-aligned
  output logic [3:0]  dmem_wstrb,
  output logic [31:0] dmem_wdata,
  input  logic [31:0] dmem_rdata,

  // retirement info (for the testbench / future co-simulation)
  output logic        retire_valid,
  output logic [31:0] retire_pc,
  output logic [31:0] retire_instr,
  output logic        illegal_instr
);
  // ---------------- Fetch ----------------
  logic [31:0] pc, pc_next, pc_plus4;
  logic [31:0] instr;

  always_ff @(posedge clk) begin
    if (rst) pc <= RESET_PC;
    else     pc <= pc_next;
  end

  assign imem_addr = pc;
  assign instr     = imem_rdata;
  assign pc_plus4  = pc + 32'd4;

  // ---------------- Decode ----------------
  ctrl_t       ctrl;
  logic [31:0] imm, rs1_data, rs2_data, rd_data;

  control_unit u_ctrl (.instr(instr), .ctrl(ctrl));
  imm_gen      u_imm  (.instr(instr), .imm_type(ctrl.imm_type), .imm(imm));

  reg_file u_rf (
    .clk      (clk),
    .we       (ctrl.reg_write && !rst),
    .rs1_addr (instr[19:15]),
    .rs2_addr (instr[24:20]),
    .rd_addr  (instr[11:7]),
    .rd_data  (rd_data),
    .rs1_data (rs1_data),
    .rs2_data (rs2_data)
  );

  // ---------------- Execute ----------------
  logic [31:0] alu_a, alu_b, alu_result;
  logic        br_taken;

  always_comb begin
    unique case (ctrl.src_a)
      SRCA_PC:   alu_a = pc;
      SRCA_ZERO: alu_a = 32'b0;
      default:   alu_a = rs1_data;
    endcase
  end
  assign alu_b = (ctrl.src_b == SRCB_IMM) ? imm : rs2_data;

  alu u_alu (.a(alu_a), .b(alu_b), .op(ctrl.alu_op), .result(alu_result));

  branch_unit u_br (.rs1(rs1_data), .rs2(rs2_data), .funct3(instr[14:12]), .taken(br_taken));

  always_comb begin
    if (ctrl.jalr)                         pc_next = {alu_result[31:1], 1'b0};
    else if (ctrl.jal || (ctrl.branch && br_taken)) pc_next = alu_result;
    else                                   pc_next = pc_plus4;
  end

  // ---------------- Memory ----------------
  logic [31:0] load_data;

  lsu u_lsu (
    .funct3     (instr[14:12]),
    .addr_lo    (alu_result[1:0]),
    .store      (ctrl.mem_write),
    .store_data (rs2_data),
    .wstrb      (dmem_wstrb),
    .wdata      (dmem_wdata),
    .rdata_word (dmem_rdata),
    .load_data  (load_data)
  );

  assign dmem_req  = (ctrl.mem_read || ctrl.mem_write) && !rst;
  assign dmem_we   = ctrl.mem_write && !rst;
  assign dmem_addr = {alu_result[31:2], 2'b00};

  // ---------------- Writeback ----------------
  always_comb begin
    unique case (ctrl.wb_sel)
      WB_MEM:  rd_data = load_data;
      WB_PC4:  rd_data = pc_plus4;
      default: rd_data = alu_result;
    endcase
  end

  // ---------------- Retirement ----------------
  assign retire_valid  = !rst;
  assign retire_pc     = pc;
  assign retire_instr  = instr;
  assign illegal_instr = ctrl.illegal && !rst;

endmodule
