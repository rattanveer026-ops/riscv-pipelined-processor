`timescale 1ns / 1ps
module instruction_mem(
    input  logic [31:0] addr,
    output logic [31:0] instr
);
    logic [31:0] rom [63:0];
    
    initial begin
        $readmemh("program.txt",rom);
    end
    
    always_comb begin
        if(addr[31:2] <64) begin
            instr= rom[addr[31:2]];
        end else begin
            instr = 32'h0000_0000;
        end
    end
endmodule
