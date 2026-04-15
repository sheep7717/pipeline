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
    input  wire [4:0] rR1,
    input  wire [4:0] rR2,

    output wire [`NPC_OP_WIDTH] npc_op,
    output wire       rf_we,
    output wire [`RF_WSEL_WIDTH] rf_wsel,
    output wire [`SEXT_OP_WIDTH] sext_op,
    output wire [`ALU_OP_WIDTH] alu_op,
    output wire       alua_sel,
    output wire       alub_sel,
    output wire       ram_we,
    output wire [2:0] dmem_op,

    input  wire [`RegBus] pc4_i,
    output wire [`RegBus] pc4_o,

    output wire have_inst,
    output wire stallreq,
    output wire flushreq
);

    assign pc4_o = pc4_i;

    // instruction type
    wire r_typ     = (opcode == `OP_R);
    wire i_typ     = (opcode == `OP_I);
    wire load_typ  = (opcode == `OP_LW);
    wire jalr_typ  = (opcode == `OP_JALR);
    wire s_typ     = (opcode == `OP_S);
    wire b_typ     = (opcode == `OP_B);
    wire lui_typ   = (opcode == `OP_LUI);
    wire auipc_typ = (opcode == `OP_AUIPC);
    wire j_typ     = (opcode == `OP_J);

    // R-type
    wire inst_add  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_0);
    wire inst_sub  = r_typ & (funct7 == `F7_1) & (funct3 == `F3_0);
    wire inst_sll  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_slt  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_2);
    wire inst_sltu = r_typ & (funct7 == `F7_0) & (funct3 == `F3_3);
    wire inst_xor  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_4);
    wire inst_srl  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_sra  = r_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_or   = r_typ & (funct7 == `F7_0) & (funct3 == `F3_6);
    wire inst_and  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_7);

    // I-type
    wire inst_addi  = i_typ & (funct3 == `F3_0);
    wire inst_slli  = i_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_slti  = i_typ & (funct3 == `F3_2);
    wire inst_sltiu = i_typ & (funct3 == `F3_3);
    wire inst_xori  = i_typ & (funct3 == `F3_4);
    wire inst_srli  = i_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_srai  = i_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_ori   = i_typ & (funct3 == `F3_6);
    wire inst_andi  = i_typ & (funct3 == `F3_7);

    // load
    wire inst_lb   = load_typ & (funct3 == `F3_0);
    wire inst_lh   = load_typ & (funct3 == `F3_1);
    wire inst_lw   = load_typ & (funct3 == `F3_2);
    wire inst_lbu  = load_typ & (funct3 == `F3_4);
    wire inst_lhu  = load_typ & (funct3 == `F3_5);

    // jalr
    wire inst_jalr = jalr_typ & (funct3 == `F3_0);

    // store
    wire inst_sb   = s_typ & (funct3 == `F3_0);
    wire inst_sh   = s_typ & (funct3 == `F3_1);
    wire inst_sw   = s_typ & (funct3 == `F3_2);

    // branch
    wire inst_beq  = b_typ & (funct3 == `F3_0);
    wire inst_bne  = b_typ & (funct3 == `F3_1);
    wire inst_blt  = b_typ & (funct3 == `F3_4);
    wire inst_bge  = b_typ & (funct3 == `F3_5);
    wire inst_bltu = b_typ & (funct3 == `F3_6);
    wire inst_bgeu = b_typ & (funct3 == `F3_7);

    // upper / jump
    wire inst_lui   = lui_typ;
    wire inst_auipc = auipc_typ;
    wire inst_jal   = j_typ;

    assign have_inst =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_jalr |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu |
        inst_lui  | inst_auipc| inst_jal;

    assign npc_op =
        inst_jalr ? `NPC_JALR :
        (inst_beq | inst_bne | inst_blt | inst_bge | inst_bltu | inst_bgeu) ? `NPC_BR :
        inst_jal ? `NPC_JAL :
        `NPC_PC4;

    assign rf_we =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_jalr | inst_lui  | inst_auipc| inst_jal;

    assign rf_wsel =
        (inst_lb | inst_lh | inst_lw | inst_lbu | inst_lhu) ? `WB_DRAM :
        (inst_jalr | inst_jal) ? `WB_PC4 :
        inst_lui ? `WB_EXT :
        `WB_ALU;

    assign sext_op =
        (inst_addi | inst_slti | inst_sltiu | inst_xori | inst_ori | inst_andi |
         inst_lb   | inst_lh   | inst_lw    | inst_lbu  | inst_lhu | inst_jalr) ? `EXT_I :
        (inst_sb   | inst_sh   | inst_sw) ? `EXT_S :
        (inst_beq  | inst_bne  | inst_blt   | inst_bge  | inst_bltu | inst_bgeu) ? `EXT_B :
        (inst_lui  | inst_auipc) ? `EXT_U :
        inst_jal ? `EXT_J :
        (inst_slli | inst_srli | inst_srai) ? `EXT_SHIFT :
        3'b000;

    assign alu_op =
        (inst_add | inst_addi | inst_lb | inst_lh | inst_lw | inst_lbu | inst_lhu |
         inst_jalr | inst_sb | inst_sh | inst_sw | inst_auipc) ? `ALU_ADD :
        inst_sub ? `ALU_SUB :
        (inst_and | inst_andi) ? `ALU_AND :
        (inst_or  | inst_ori ) ? `ALU_OR  :
        (inst_xor | inst_xori) ? `ALU_XOR :
        (inst_sll | inst_slli) ? `ALU_SLL :
        (inst_srl | inst_srli) ? `ALU_SRL :
        (inst_sra | inst_srai) ? `ALU_SRA :
        (inst_slt | inst_slti) ? `ALU_SLT :
        (inst_sltu | inst_sltiu) ? `ALU_SLTU :
        inst_beq  ? `ALU_BEQ  :
        inst_bne  ? `ALU_BNE  :
        inst_blt  ? `ALU_BLT  :
        inst_bge  ? `ALU_BGE  :
        inst_bltu ? `ALU_BLTU :
        inst_bgeu ? `ALU_BGEU :
        4'b0000;

    assign alua_sel = inst_auipc ? `ALUA_PC : `ALUA_RS1;

    assign alub_sel =
    (inst_add | inst_sub | inst_sll | inst_slt | inst_sltu |
     inst_xor | inst_srl | inst_sra | inst_or | inst_and |
     inst_beq | inst_bne | inst_blt | inst_bge | inst_bltu | inst_bgeu) ? `ALUB_RS2 :
    `ALUB_EXT;

    /*assign alub_sel =
        (inst_add | inst_sub | inst_sll | inst_slt | inst_sltu |
         inst_xor | inst_srl | inst_sra |
         inst_beq | inst_bne | inst_blt | inst_bge | inst_bltu | inst_bgeu) ? `ALUB_RS2 :
        `ALUB_EXT;*/

    assign ram_we = inst_sb | inst_sh | inst_sw;

    assign dmem_op =
        inst_lb  ? `DMEM_LB  :
        inst_lh  ? `DMEM_LH  :
        inst_lw  ? `DMEM_LW  :
        inst_lbu ? `DMEM_LBU :
        inst_lhu ? `DMEM_LHU :
        inst_sb  ? `DMEM_SB  :
        inst_sh  ? `DMEM_SH  :
        inst_sw  ? `DMEM_SW  :
        3'b000;

    wire use_rs1, use_rs2;
    wire load_use_hazard;

    assign use_rs1 =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu |
        inst_jalr;

    assign use_rs2 =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu;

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
/*`timescale 1ns / 1ps
`include "defines.vh"

module Ctrl(
    input  wire [6:0] opcode,
    input  wire [6:0] funct7,
    input  wire [2:0] funct3,

    // 来自 EX 阶段
    input  wire               ex_is_load,
    input  wire [`RegAddrBus] ex_wR,

    // 当前指令源寄存器
    input  wire [4:0] rR1,
    input  wire [4:0] rR2,

    output wire [`NPC_OP_WIDTH] npc_op,
    output wire       rf_we,
    output wire [`RF_WSEL_WIDTH] rf_wsel,
    output wire [`SEXT_OP_WIDTH] sext_op,
    output wire [`ALU_OP_WIDTH] alu_op,
    output wire       alua_sel,   // 新增：0=rs1, 1=pc
    output wire       alub_sel,
    output wire       ram_we,
    output wire [2:0] dmem_op,    // 新增：访存类型

    input  wire [`RegBus] pc4_i,
    output wire [`RegBus] pc4_o,

    output wire have_inst,
    output wire stallreq,
    output wire flushreq,

    //新增up
    output wire alua_sel
    //新增down
);


    assign pc4_o = pc4_i;
    //up
    assign alua_sel = inst_auipc ? `ALUA_PC : `ALUA_RS1;

    //down

    // ----------------------------
    // instruction type
    // ----------------------------
    wire r_typ     = (opcode == `OP_R);
    wire i_typ     = (opcode == `OP_I);
    wire load_typ  = (opcode == `OP_LW);     // 你原工程里 OP_LW 实际上是 LOAD 类 opcode
    wire jalr_typ  = (opcode == `OP_JALR);
    wire s_typ     = (opcode == `OP_S);
    wire b_typ     = (opcode == `OP_B);
    wire lui_typ   = (opcode == `OP_LUI);
    wire auipc_typ = (opcode == `OP_AUIPC);
    wire j_typ     = (opcode == `OP_J);

    // ----------------------------
    // R-type
    // ----------------------------
    wire inst_add  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_0);
    wire inst_sub  = r_typ & (funct7 == `F7_1) & (funct3 == `F3_0);
    wire inst_sll  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_slt  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_2);
    wire inst_sltu = r_typ & (funct7 == `F7_0) & (funct3 == `F3_3);
    wire inst_xor  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_4);
    wire inst_srl  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_sra  = r_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_or   = r_typ & (funct7 == `F7_0) & (funct3 == `F3_6);
    wire inst_and  = r_typ & (funct7 == `F7_0) & (funct3 == `F3_7);

    // ----------------------------
    // I-type arith
    // ----------------------------
    wire inst_addi  = i_typ & (funct3 == `F3_0);
    wire inst_slli  = i_typ & (funct7 == `F7_0) & (funct3 == `F3_1);
    wire inst_slti  = i_typ & (funct3 == `F3_2);
    wire inst_sltiu = i_typ & (funct3 == `F3_3);
    wire inst_xori  = i_typ & (funct3 == `F3_4);
    wire inst_srli  = i_typ & (funct7 == `F7_0) & (funct3 == `F3_5);
    wire inst_srai  = i_typ & (funct7 == `F7_1) & (funct3 == `F3_5);
    wire inst_ori   = i_typ & (funct3 == `F3_6);
    wire inst_andi  = i_typ & (funct3 == `F3_7);

    // ----------------------------
    // loads
    // ----------------------------
    wire inst_lb   = load_typ & (funct3 == `F3_0);
    wire inst_lh   = load_typ & (funct3 == `F3_1);
    wire inst_lw   = load_typ & (funct3 == `F3_2);
    wire inst_lbu  = load_typ & (funct3 == `F3_4);
    wire inst_lhu  = load_typ & (funct3 == `F3_5);

    // ----------------------------
    // jalr
    // ----------------------------
    wire inst_jalr = jalr_typ & (funct3 == `F3_0);

    // ----------------------------
    // stores
    // ----------------------------
    wire inst_sb   = s_typ & (funct3 == `F3_0);
    wire inst_sh   = s_typ & (funct3 == `F3_1);
    wire inst_sw   = s_typ & (funct3 == `F3_2);

    // ----------------------------
    // branches
    // ----------------------------
    wire inst_beq  = b_typ & (funct3 == `F3_0);
    wire inst_bne  = b_typ & (funct3 == `F3_1);
    wire inst_blt  = b_typ & (funct3 == `F3_4);
    wire inst_bge  = b_typ & (funct3 == `F3_5);
    wire inst_bltu = b_typ & (funct3 == `F3_6);
    wire inst_bgeu = b_typ & (funct3 == `F3_7);

    // ----------------------------
    // upper/jump
    // ----------------------------
    wire inst_lui   = lui_typ;
    wire inst_auipc = auipc_typ;
    wire inst_jal   = j_typ;

    // ----------------------------
    // have_inst
    // ----------------------------
    assign have_inst =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_jalr |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu |
        inst_lui  | inst_auipc| inst_jal;

    // ----------------------------
    // npc_op
    // ----------------------------
    assign npc_op =
        (inst_jalr) ? `NPC_JALR :
        (inst_beq | inst_bne | inst_blt | inst_bge | inst_bltu | inst_bgeu) ? `NPC_BR :
        (inst_jal)  ? `NPC_JAL :
        `NPC_PC4;

    // ----------------------------
    // rf_we
    // ----------------------------
    assign rf_we =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_jalr | inst_lui  | inst_auipc| inst_jal;

    // ----------------------------
    // rf_wsel
    // ----------------------------
    assign rf_wsel =
        (inst_lb | inst_lh | inst_lw | inst_lbu | inst_lhu) ? `WB_DRAM :
        (inst_jalr | inst_jal) ? `WB_PC4 :
        inst_lui ? `WB_EXT :
        `WB_ALU;   // 其余写回 ALU，包括 AUIPC

    // ----------------------------
    // sext_op
    // ----------------------------
    assign sext_op =
        (inst_addi | inst_slti | inst_sltiu | inst_xori | inst_ori | inst_andi |
         inst_lb   | inst_lh   | inst_lw    | inst_lbu  | inst_lhu | inst_jalr) ? `EXT_I :
        (inst_sb   | inst_sh   | inst_sw) ? `EXT_S :
        (inst_beq  | inst_bne  | inst_blt   | inst_bge  | inst_bltu | inst_bgeu) ? `EXT_B :
        (inst_lui  | inst_auipc) ? `EXT_U :
        (inst_jal) ? `EXT_J :
        (inst_slli | inst_srli | inst_srai) ? `EXT_SHIFT :
        3'b000;

    // ----------------------------
    // alu_op
    // ----------------------------
    assign alu_op =
        (inst_add | inst_addi | inst_lb | inst_lh | inst_lw | inst_lbu | inst_lhu |
         inst_jalr | inst_sb | inst_sh | inst_sw | inst_auipc) ? `ALU_ADD :
        (inst_sub) ? `ALU_SUB :
        (inst_and | inst_andi) ? `ALU_AND :
        (inst_or  | inst_ori ) ? `ALU_OR  :
        (inst_xor | inst_xori) ? `ALU_XOR :
        (inst_sll | inst_slli) ? `ALU_SLL :
        (inst_srl | inst_srli) ? `ALU_SRL :
        (inst_sra | inst_srai) ? `ALU_SRA :
        (inst_slt | inst_slti) ? `ALU_SLT :
        (inst_sltu| inst_sltiu)? `ALU_SLTU :
        (inst_beq)  ? `ALU_BEQ  :
        (inst_bne)  ? `ALU_BNE  :
        (inst_blt)  ? `ALU_BLT  :
        (inst_bge)  ? `ALU_BGE  :
        (inst_bltu) ? `ALU_BLTU :
        (inst_bgeu) ? `ALU_BGEU :
        {`ALU_OP_WIDTH{1'b0}};

    // ----------------------------
    // ALU A select
    // ----------------------------
    assign alua_sel = inst_auipc ? `ALUA_PC : `ALUA_RS1;

    // ----------------------------
    // ALU B select
    // ----------------------------
    assign alub_sel =
        (inst_add | inst_sub | inst_sll | inst_slt | inst_sltu |
         inst_xor | inst_srl | inst_sra |
         inst_beq | inst_bne | inst_blt | inst_bge | inst_bltu | inst_bgeu) ? `ALUB_RS2 :
        `ALUB_EXT;

    // ----------------------------
    // ram_we
    // ----------------------------
    assign ram_we = inst_sb | inst_sh | inst_sw;

    // ----------------------------
    // dmem_op
    // ----------------------------
    assign dmem_op =
        inst_lb  ? `DMEM_LB  :
        inst_lh  ? `DMEM_LH  :
        inst_lw  ? `DMEM_LW  :
        inst_lbu ? `DMEM_LBU :
        inst_lhu ? `DMEM_LHU :
        inst_sb  ? `DMEM_SB  :
        inst_sh  ? `DMEM_SH  :
        inst_sw  ? `DMEM_SW  :
        3'b000;

    // ----------------------------
    // hazard detect
    // ----------------------------
    wire use_rs1, use_rs2;
    wire load_use_hazard;

    assign use_rs1 =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_addi | inst_slli | inst_slti | inst_sltiu|
        inst_xori | inst_srli | inst_srai | inst_ori  | inst_andi |
        inst_lb   | inst_lh   | inst_lw   | inst_lbu  | inst_lhu  |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu |
        inst_jalr;

    assign use_rs2 =
        inst_add  | inst_sub  | inst_sll  | inst_slt  | inst_sltu |
        inst_xor  | inst_srl  | inst_sra  | inst_or   | inst_and  |
        inst_sb   | inst_sh   | inst_sw   |
        inst_beq  | inst_bne  | inst_blt  | inst_bge  | inst_bltu | inst_bgeu;

    assign load_use_hazard =
        ex_is_load &&
        (ex_wR != `RegNumLog2'h0) &&
        (
            (use_rs1 && (rR1 == ex_wR)) ||
            (use_rs2 && (rR2 == ex_wR))
        );

    assign stallreq = load_use_hazard;

    // 这里只保留你原来的静态 flush 逻辑
    assign flushreq = inst_jal | inst_jalr;

endmodule
*/