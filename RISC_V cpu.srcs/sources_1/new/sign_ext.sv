`timescale 1ns / 1ps

module sign_ext(
    input  logic [31:0] instrc,
    input  logic [2:0]  itype,
    output logic [31:0] extr
);

    always_comb begin
        case(itype)
            3'b000 : extr = { {20{instrc[31]}}, instrc[31:20] };  // I-type            
            3'b001 : extr = { {20{instrc[31]}}, instrc[31:25], instrc[11:7] }; // S-type          
            3'b010 : extr = { {19{instrc[31]}}, instrc[31], instrc[7], instrc[30:25], instrc[11:8], 1'b0 };// B-type
            3'b011 : extr = { instrc[31:12], 12'b0 }; // U-type: 20-bit upper immediate is placed in upper bits, lower 12 bits zeroed
            3'b100 : extr = { {11{instrc[31]}}, instrc[31], instrc[19:12], instrc[20], instrc[30:21], 1'b0 };// J-type
            default: extr = 32'h0;
        endcase
    end

endmodule