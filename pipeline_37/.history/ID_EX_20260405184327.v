`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [`ALU_OP_WIDTH]  alu_op,
    input  wire                  alua_sel,
    input  wire                  alub_sel,
    input  wire [`RegBus]        A,
    input  wire [`RegBus]        rs2,
    input  wire [`RegBus]        imm,
    input  wire [`RegBus]        pc_i,
    output reg  [`RegBus]        C,
    output reg                   f,

    input  wire [`NPC_OP_WIDTH]  npc_op_i,
    input  wire                  rf_we_i,
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i,
    input  wire                  rf_ram_we_i,
    input  wire [`DMEM_OP_WIDTH] dmem_op_i,
    input  wire [`RegAddrBus]    wR_i,
    input  wire [`RegBus]        pc4_i,
    input  wire                  have_inst_i,

    output wire [`NPC_OP_WIDTH]  npc_op_o,
    output wire                  rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire                  rf_ram_we_o,
    output wire [`DMEM_OP_WIDTH] dmem_op_o,
    output wire [`RegAddrBus]    wR_o,
    output wire [`RegBus]        pc4_o,
    output wire [`RegBus]        imm_o,
    output wire [`RegBus]        rs1_o,
    output wire [`RegBus]        rs2_o,
    output wire                  have_inst_o
);

    assign npc_op_o     = npc_op_i;
    assign rf_we_o      = rf_we_i;
    assign rf_wsel_o    = rf_wsel_i;
    assign rf_ram_we_o  = rf_ram_we_i;
    assign dmem_op_o    = dmem_op_i;
    assign wR_o         = wR_i;
    assign pc4_o        = pc4_i;
    assign imm_o        = imm;
    assign have_inst_o  = have_inst_i;

    wire [`RegBus] alu_a;
    wire [`RegBus] B;
    wire [4:0] shamt;

    assign alu_a = alua_sel ? pc_i : A;
    assign B     = alub_sel ? imm : rs2;
    assign shamt = B[4:0];

    assign rs1_o = alu_a;
    assign rs2_o = rs2;

    always @(*) begin
        case (alu_op)
            `ALU_ADD: begin
                C = alu_a + B;
                f = 1'b0;
            end

            `ALU_SUB: begin
                C = alu_a + (~B) + 1'b1;
                f = 1'b0;
            end

            `ALU_AND: begin
                C = alu_a & B;
                f = 1'b0;
            end

            `ALU_OR: begin
                C = alu_a | B;
                f = 1'b0;
            end

            `ALU_XOR: begin
                C = alu_a ^ B;
                f = 1'b0;
            end

            `ALU_SLL: begin
                C = alu_a << shamt;
                f = 1'b0;
            end

            `ALU_SRL: begin
                C = alu_a >> shamt;
                f = 1'b0;
            end

            `ALU_SRA: begin
                C = $signed(alu_a) >>> shamt;
                f = 1'b0;
            end

            `ALU_SLT: begin
                C = ($signed(alu_a) < $signed(B)) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_SLTU: begin
                C = (alu_a < B) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_BEQ: begin
                C = 32'b0;
                f = (alu_a == B);
            end

            `ALU_BNE: begin
                C = 32'b0;
                f = (alu_a != B);
            end

            `ALU_BLT: begin
                C = alu_a + (~B) + 1'b1;
                f = C[31];
            end

            `ALU_BGE: begin
                C = alu_a + (~B) + 1'b1;
                f = ~C[31];
            end

            `ALU_BLTU: begin
                C = 32'b0;
                f = (alu_a < B);
            end

            `ALU_BGEU: begin
                C = 32'b0;
                f = (alu_a >= B);
            end

            default: begin
                C = 32'b0;
                f = 1'b0;
            end
        endcase
    end

endmodule
/*`include "defines.vh"

module ID_EX (
    input  wire clk, 
    input  wire rst, 

    input  wire flush, 

    input  wire [`NPC_OP_WIDTH]  id_npc_op, 
    input  wire id_rf_we,
    input  wire [`RF_WSEL_WIDTH] id_rf_wsel, 
    input  wire [`ALU_OP_WIDTH]  id_alu_op, 
    input  wire id_alua_sel,
    input  wire id_alub_sel, 
    input  wire id_ram_we,
    input  wire [`RegBus] id_rs1, 
    input  wire [`RegBus] id_rs2, 
    input  wire [`RegAddrBus] id_wR, 
    input  wire [`RegBus] id_imm,
    input  wire [`RegBus] id_pc4, 
    input  wire id_have_inst, 

    output reg [`NPC_OP_WIDTH]  ex_npc_op, 
    output reg ex_rf_we,
    output reg [`RF_WSEL_WIDTH] ex_rf_wsel, 
    output reg [`ALU_OP_WIDTH]  ex_alu_op, 
    output reg ex_alua_sel,
    output reg ex_alub_sel, 
    output reg ex_ram_we, 
    output reg [`RegBus] ex_rs1, 
    output reg [`RegBus] ex_rs2, 
    output reg [`RegAddrBus] ex_wR, 
    output reg [`RegBus] ex_imm, 
    output reg [`RegBus] ex_pc4,
    output reg ex_have_inst
);

    always @(posedge clk) begin
        if (rst) begin
            ex_npc_op <= 0;
            ex_rf_we <= 0;
            ex_rf_wsel <= 0;
            ex_alu_op <= 0;
            ex_alua_sel <= 0;
            ex_alub_sel <= 0;
            ex_ram_we <= 0;
            ex_rs1 <= 0;
            ex_rs2 <= 0;
            ex_wR <= 0;
            ex_imm <= 0;
            ex_pc4 <= 0;
            ex_have_inst <= 0;
        end else if (flush) begin
            ex_npc_op <= 0;
            ex_rf_we <= 0;
            ex_rf_wsel <= 0;
            ex_alu_op <= 0;
            ex_alua_sel <= 0;
            ex_alub_sel <= 0;
            ex_ram_we <= 0;
            ex_rs1 <= 0;
            ex_rs2 <= 0;
            ex_wR <= 0;
            ex_imm <= 0;
            ex_pc4 <= 0;
            ex_have_inst <= 0;
        end else begin
            ex_npc_op <= id_npc_op;
            ex_rf_we <= id_rf_we;
            ex_rf_wsel <= id_rf_wsel;
            ex_alu_op <= id_alu_op;
            ex_alua_sel <= id_alua_sel;
            ex_alub_sel <= id_alub_sel;
            ex_ram_we <= id_ram_we;
            ex_rs1 <= id_rs1;
            ex_rs2 <= id_rs2;
            ex_wR <= id_wR;
            ex_imm <= id_imm;
            ex_pc4 <= id_pc4;
            ex_have_inst <= id_have_inst;
        end
    end

endmodule //ID_EX
*/
/*`include "defines.vh"

module ID_EX (
    input  wire clk, 
    input  wire rst, 

    input  wire flush, 

    input  wire [`NPC_OP_WIDTH]  id_npc_op, 
    input  wire id_rf_we,
    input  wire [`RF_WSEL_WIDTH] id_rf_wsel, 
    input  wire [`ALU_OP_WIDTH]  id_alu_op, 
    input  wire id_alub_sel, 
    input  wire id_ram_we,
    input  wire [`RegBus] id_rs1, 
    input  wire [`RegBus] id_rs2, 
    input  wire [`RegAddrBus] id_wR, 
    input  wire [`RegBus] id_imm,
    input  wire [`RegBus] id_pc4, 
    input  wire id_have_inst, 

    output reg [`NPC_OP_WIDTH]  ex_npc_op, 
    output reg ex_rf_we,
    output reg [`RF_WSEL_WIDTH] ex_rf_wsel, 
    output reg [`ALU_OP_WIDTH]  ex_alu_op, 
    output reg ex_alub_sel, 
    output reg ex_ram_we, 
    output reg [`RegBus] ex_rs1, 
    output reg [`RegBus] ex_rs2, 
    output reg [`RegAddrBus] ex_wR, 
    output reg [`RegBus] ex_imm, 
    output reg [`RegBus] ex_pc4,
    output reg ex_have_inst

);

    always @(posedge clk) begin
        if (rst) begin
            ex_npc_op <= 0;
            ex_rf_we <= 0;
            ex_rf_wsel <= 0;
            ex_alu_op <= 0;
            ex_alub_sel <= 0;
            ex_ram_we <= 0;
            ex_rs1 <= 0;
            ex_rs2 <= 0;
            ex_wR <= 0;
            ex_imm <= 0;
            ex_pc4 <= 0;
            ex_have_inst <= 0;
        end else if (flush) begin
            ex_npc_op <= 0;
            ex_rf_we <= 0;
            ex_rf_wsel <= 0;
            ex_alu_op <= 0;
            ex_alub_sel <= 0;
            ex_ram_we <= 0;
            ex_rs1 <= 0;
            ex_rs2 <= 0;
            ex_wR <= 0;
            ex_imm <= 0;
            ex_pc4 <= 0;
            ex_have_inst <= 0;
        end else begin
            ex_npc_op <= id_npc_op;
            ex_rf_we <= id_rf_we;
            ex_rf_wsel <= id_rf_wsel;
            ex_alu_op <= id_alu_op;
            ex_alub_sel <= id_alub_sel;
            ex_ram_we <= id_ram_we;
            ex_rs1 <= id_rs1;
            ex_rs2 <= id_rs2;
            ex_wR <= id_wR;
            ex_imm <= id_imm;
            ex_pc4 <= id_pc4;
            ex_have_inst <= id_have_inst;
        end
    end
    


endmodule //ID_EX
*/