`timescale 1ns / 1ps
module data_mem(
    input  logic        clk,
    input  logic        we,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data

    );
    
    logic [31:0] ram[63:0];
    
    always_ff @(negedge clk) begin
        if(we) begin
            if(addr[31:2] <64) begin
                ram[addr[31:2]] <= write_data;
            end
        end
    end
    
    always_comb begin
        if(addr[31:2]<64) begin
            read_data = ram[addr[31:2]];
        end else begin
            read_data = 32'h0000_0000;
        end
    end
    
endmodule
