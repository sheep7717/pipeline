`timescale 1ns / 1ps
`include "defines.vh"

module SEXT(
    input  wire [`RegBus] imm,
    input  wire [`SEXT_OP_WIDTH] sext_op,  
    output reg [`RegBus] ext
);

    // inner logic of SEXT
    always @( *) begin
        case (sext_op)
        `EXT_I:
            ext = {{20{imm[31]}}, imm[31:20]};
        `EXT_S:
            ext = {{20{imm[31]}}, imm[31:25], imm[11:7]};
        `EXT_B:
            ext = {{19{imm[31]}}, imm[31], imm[7], imm[30:25], imm[11:8], 1'b0};
        `EXT_U:
            ext = {imm[31:12], 12'b0};
        `EXT_J:
            ext = {{12{imm[31]}}, imm[19:12], imm[20], imm[30:21], 1'b0};
        `EXT_SHIFT:
            ext = {27'b0, imm[24:20]};
        default:
            ext = 32'b0;
        endcase
    end

endmodule