`timescale 1ns / 1ps

module riscv_top (
    input  logic clk,
    input  logic rst
);

    // Signals
    logic [31:0] pc, pc_next, pc_plus4, pc_target;
    logic [31:0] instr;
    logic [31:0] rs1_data, rs2_data, src_b, alu_result, read_mem_data, write_back_data;
    logic [31:0] imm_ext;
    logic        zero_flag, pc_src;
    
    // Control Signals
    logic        reg_write, alu_src, mem_write, branch, jump;
    logic [1:0]  result_src;
    logic [2:0]  imm_src;
    logic [3:0]  alu_control;

    // --- Program Counter ---
    always_ff @(posedge clk or posedge rst) begin
        if (rst) pc <= 32'h0;
        else     pc <= pc_next;
    end

    assign pc_plus4  = pc + 32'd4;
    assign pc_target = pc + imm_ext;
    assign pc_src    = (branch & zero_flag) | jump;
    assign pc_next   = pc_src ? pc_target : pc_plus4;

    // --- Modules Instantiation ---
    instruction_mem imem (
        .addr(pc),
        .instr(instr)
    );

    control_unit cu (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7_5(instr[30]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .result_src(result_src),
        .branch(branch),
        .jump(jump),
        .imm_src(imm_src),
        .alu_control(alu_control)
    );

    reg_file rf (
        .clk(clk),
        .we(reg_write),
        .rs1_addr(instr[19:15]),
        .rs2_addr(instr[24:20]),
        .rd_addr(instr[11:7]),
        .wd(write_back_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    sign_ext se (
        .instr(instr),
        .immsrc(imm_src),
        .extr(imm_ext)
    );

    assign src_b = alu_src ? imm_ext : rs2_data;

    alu alu_inst (
        .rs1(rs1_data),
        .rs2(src_b),
        .alu_control(alu_control),
        .result(alu_result),
        .zero_flag(zero_flag)
    );

    data_mem dmem (
        .clk(clk),
        .we(mem_write),
        .addr(alu_result),
        .write_data(rs2_data),
        .read_data(read_mem_data)
    );

    // Writeback Multiplexer
    always_comb begin
        case (result_src)
            2'b00: write_back_data = alu_result;
            2'b01: write_back_data = read_mem_data;
            2'b10: write_back_data = pc_plus4;
            default: write_back_data = alu_result;
        endcase
    end

endmodule