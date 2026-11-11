`timescale 1ns/1ps
module reg_file(
    input  logic        clk,
    input  logic        we,
    input  logic [4:0]  rs1_addr,
    input  logic [4:0]  rs2_addr,
    input  logic [4:0]  rd_addr,
    input  logic [31:0] rd_data,
    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data
);
    logic [31:0] rf [31:0];
    
    always_ff @(negedge clk) begin 
        if(~we && rd_addr!=0)begin 
            rf[rd_addr]<= rd_data;
        end
    end
    
    assign rs1_data = (rs1_addr == 0) ? 32'b0 : rf[rs1_addr];
    assign rs2_data = (rs2_addr == 0) ? 32'b0 : rf[rs2_addr];
            
            

endmodule
