`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [`ALU_OP_WIDTH] alu_op,      // 实际位宽与运算种类有�?
    input  wire alub_sel,
    input  wire [`RegBus] A,
    input  wire [`RegBus] rs2,
    input  wire [`RegBus] imm, 
    output reg [`RegBus] C,
    output reg f, 

    input  wire [`NPC_OP_WIDTH] npc_op_i, 
    input  wire rf_we_i, 
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i, 
    input  wire rf_ram_we_i, 
    input  wire [`RegAddrBus] wR_i, 
    input  wire [`RegBus] pc4_i, 
    input  wire have_inst_i,

    output wire [`NPC_OP_WIDTH] npc_op_o, 
    output wire rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire rf_ram_we_o,
    output wire [`RegAddrBus] wR_o,
    output wire [`RegBus] pc4_o, 
    output wire [`RegBus] imm_o,
    output wire [`RegBus] rs1_o, 
    output wire [`RegBus] rs2_o,
    output wire have_inst_o

);

    assign npc_op_o = npc_op_i;
    assign rf_we_o = rf_we_i;
    assign rf_wsel_o = rf_wsel_i;
    assign rf_ram_we_o = rf_ram_we_i;
    assign wR_o = wR_i;
    assign pc4_o = pc4_i;
    assign imm_o = imm;
    assign rs1_o = A;
    assign rs2_o = rs2;
    assign have_inst_o = have_inst_i;

    wire [`RegBus] B = alub_sel ? imm : rs2;
    wire [4: 0] shamt = B[4: 0];
 
    // inner logic of ALU
    always @( *) begin
        case (alu_op)
            `ALU_ADD: begin
                C = A + B;
                f = 0;
            end 
            `ALU_SUB: begin
                C = A + (~B) + 1 ;
                f = 0;
            end
            `ALU_AND: begin
                C = A & B;
                f = 0;
            end
            `ALU_OR:  begin
                C = A | B;
                f = 0;
            end 
            `ALU_XOR: begin 
                C = A ^ B;
                f = 0;
            end
            `ALU_SLL: begin 
                C = A << shamt;
                f = 0;
            end
            `ALU_SRL: begin
                 C = A >> shamt;
                 f = 0;
            end
            `ALU_SRA: begin 
                C = $signed(A) >>> shamt;
                f = 0;
            end
            `ALU_BEQ: f = (A == B) ? 1'b1 : 1'b0;
            `ALU_BNE: f = (A != B) ? 1'b1 : 1'b0;
            `ALU_BLT: begin
                 C = A + (~B) + 1;
                 f = (C[31]) ? 1'b1 : 1'b0;
            end
            `ALU_BGE: begin
                 C = A + (~B) + 1;
                 f = (C[31]) ? 1'b0 : 1'b1;
            end
            default: begin
                C = 32'b0;
                f = 1'b0;
            end
        endcase
    end

endmodule
