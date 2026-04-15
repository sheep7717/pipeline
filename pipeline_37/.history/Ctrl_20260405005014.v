`timescale 1ns / 1ps
`include "defines.vh"

module Ctrl(
    input  wire [6:0] opcode,
    input  wire [6:0] funct7,
    input  wire [2:0] funct3,

    // 来自 EX 阶段
    input  wire               ex_is_load,
    input  wire [`RegAddrBus] ex_wR,
    // 当前指令源寄存器
    input wire [4:0]  rR1,
    input wire [4:0]  rR2,

    output wire [`NPC_OP_WIDTH] npc_op, 
    output wire       rf_we,
    output wire [`RF_WSEL_WIDTH] rf_wsel,
    output wire [`SEXT_OP_WIDTH] sext_op, 
    output wire [`ALU_OP_WIDTH] alu_op,
    output wire       alub_sel,
    output wire       ram_we,

    input  wire [`RegBus] pc4_i, 
    output wire [`RegBus] pc4_o,

    output wire have_inst, 
    output wire stallreq,
    output wire flushreq
);

    assign pc4_o = pc4_i;
    
    // inner logic of CTRL

    wire r_typ = (opcode == `OP_R) ? 1'b1 : 1'b0;
    wire i_typ = (opcode == `OP_I) ? 1'b1 : 1'b0;
    wire lw_typ = (opcode == `OP_LW) ? 1'b1 : 1'b0;
    wire jalr_typ = (opcode == `OP_JALR) ? 1'b1 : 1'b0;
    wire s_typ = (opcode == `OP_S) ? 1'b1 : 1'b0;
    wire b_typ = (opcode == `OP_B) ? 1'b1 : 1'b0;
    wire lui_typ = (opcode == `OP_LUI) ? 1'b1 : 1'b0;
    wire j_typ = (opcode == `OP_J) ? 1'b1 : 1'b0;

    wire inst_add = r_typ & (funct7 == `F7_0) & (funct3 == `F3_0);
    wire inst_sub = r_typ & (funct7 == `F7_1) & (funct3 == `F3_0);
    wire inst_and = r_typ & (funct7 == `F7_0) & (funct3 == `F3_7);
    wire inst_or = r_typ & (funct7 == `F7_0) & (funct3 == `F3_6);
    wire inst_xor = r_typ & (funct7 == `F7_0) & (funct3 == `F3_4);
    wire inst_sll = r_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_srl = r_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_sra = r_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_addi = i_typ & (funct3 == `F3_0);
    wire inst_andi = i_typ & (funct3 == `F3_7);
    wire inst_ori = i_typ & (funct3 == `F3_6);
    wire inst_xori = i_typ & (funct3 == `F3_4);
    wire inst_slli = i_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_srli = i_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_srai = i_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_lw = lw_typ & (funct3 == `F3_2);
    wire inst_jalr = jalr_typ & (funct3 == `F3_0);
    wire inst_sw = s_typ & (funct3 == `F3_2);
    wire inst_beq = b_typ & (funct3 == `F3_0);
    wire inst_bne = b_typ & (funct3 == `F3_1);
    wire inst_blt = b_typ & (funct3 == `F3_4);
    wire inst_bge = b_typ & (funct3 == `F3_5);
    wire inst_lui = lui_typ;
    wire inst_jal = j_typ;

    assign have_inst = (inst_add  | inst_sub  | inst_and  |
                        inst_or   | inst_xor  | inst_sll  | 
                        inst_srl  | inst_sra  | inst_addi |
                        inst_andi | inst_ori  | inst_xori |
                        inst_slli | inst_srli | inst_srai | 
                        inst_lw   | inst_jalr | inst_sw   |
                        inst_beq  | inst_bne  | inst_blt  | 
                        inst_bge  | inst_lui  | inst_jal);

    assign npc_op = (inst_add  | inst_sub  | inst_and  | 
                     inst_or   | inst_xor  | inst_sll  | 
                     inst_srl  | inst_sra  | inst_addi |
                     inst_andi | inst_ori  | inst_xori | 
                     inst_slli | inst_srli | inst_srai | 
                     inst_lw   | inst_sw   | inst_lui) ? `NPC_PC4 : 
                     inst_jalr ? `NPC_JALR : 
                     (inst_beq | inst_bne | inst_blt | inst_bge) ? `NPC_BR : 
                     inst_jal ? `NPC_JAL : 2'b00;

    assign rf_we   = (inst_add  | inst_sub  | inst_and  |
                      inst_or   | inst_xor  | inst_sll  | 
                      inst_srl  | inst_sra  | inst_addi | 
                      inst_andi | inst_ori  | inst_xori | 
                      inst_slli | inst_srli | inst_srai | 
                      inst_lw   | inst_jalr | inst_lui  | 
                      inst_jal) ? 1'b1 : 1'b0;

    assign  rf_wsel = (inst_add  | inst_sub  | inst_and  |
                      inst_or   | inst_xor  | inst_sll  | 
                      inst_srl  | inst_sra  | inst_addi | 
                      inst_andi | inst_ori  | inst_xori | 
                      inst_slli | inst_srli | inst_srai) ? `WB_ALU : 
                      inst_lw ? `WB_DRAM : 
                      (inst_jalr | inst_jal) ? `WB_PC4 :
                      inst_lui ? `WB_EXT : 2'b00;    

    assign sext_op = (inst_add  | inst_andi | inst_ori  | 
                      inst_xori | inst_lw   | inst_jalr) ? `EXT_I :
                      inst_sw ? `EXT_S : 
                      (inst_beq | inst_bne | inst_blt | inst_bge) ? `EXT_B :
                      inst_lui ? `EXT_U : 
                      inst_jal ? `EXT_J : 
                      (inst_slli | inst_srli | inst_srai) ? `EXT_SHIFT : 3'b000;

    assign alu_op  = (inst_add  | inst_addi | inst_lw  | 
                      inst_jalr | inst_sw) ? `ALU_ADD : 
                      inst_sub ? `ALU_SUB : 
                      (inst_and | inst_andi) ? `ALU_AND : 
                      (inst_or | inst_ori) ? `ALU_OR :
                      (inst_xor | inst_xori) ? `ALU_XOR :
                      (inst_sll | inst_slli) ? `ALU_SLL :
                      (inst_srl | inst_srli) ? `ALU_SRL : 
                      (inst_sra | inst_srai) ? `ALU_SRA : 
                      inst_beq ? `ALU_BEQ :
                      inst_bne ? `ALU_BNE :
                      inst_blt ? `ALU_BLT :
                      inst_bge ? `ALU_BGE : 3'b000;

    assign alub_sel = (inst_add  | inst_sub  | inst_and  | 
                       inst_or   | inst_xor  | inst_sll  | 
                       inst_srl  | inst_sra  | inst_beq  | 
                       inst_bne  | inst_blt  | inst_bge) ? `ALUB_RS2 : 
                       (inst_addi | inst_andi | inst_ori  | 
                        inst_xori | inst_slli | inst_srli |
                        inst_srai | inst_lw   | inst_jalr | 
                        inst_sw) ? `ALUB_EXT : 1'b0;

    assign ram_we   = inst_sw ? 1'b1 : 1'b0;
    
     //新增 hazard 检测逻辑
    wire use_rs1, use_rs2;
    wire load_use_hazard;

    assign use_rs1 = inst_add  | inst_sub  | inst_and  | inst_or   |
                inst_xor  | inst_sll  | inst_srl  | inst_sra  |
                inst_addi | inst_andi | inst_ori  | inst_xori |
                inst_slli | inst_srli | inst_srai |
                inst_lw   | inst_sw   | inst_beq  | inst_bne  |
                inst_blt  | inst_bge  | inst_jalr;

    assign use_rs2 = inst_add | inst_sub | inst_and | inst_or  |
                inst_xor | inst_sll | inst_srl | inst_sra |
                inst_sw  | inst_beq | inst_bne | inst_blt |
                inst_bge;

    assign load_use_hazard =
    ex_is_load &&
    (ex_wR != `RegNumLog2'h0) &&
    (
        (use_rs1 && (rR1 == ex_wR)) ||
        (use_rs2 && (rR2 == ex_wR))
    );
    assign stallreq = load_use_hazard;
    assign flushreq = inst_jal | inst_jalr;


endmodule
