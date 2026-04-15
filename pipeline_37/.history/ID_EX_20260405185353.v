`include "defines.vh"

module ID_EX (
    input  wire clk, 
    input  wire rst, 
    input  wire flush, 

    input  wire [`NPC_OP_WIDTH]  id_npc_op, 
    input  wire                  id_rf_we,
    input  wire [`RF_WSEL_WIDTH] id_rf_wsel, 
    input  wire [`ALU_OP_WIDTH]  id_alu_op, 
    input  wire                  id_alua_sel,
    input  wire                  id_alub_sel, 
    input  wire                  id_ram_we,
    input  wire [`DMEM_OP_WIDTH] id_dmem_op,
    input  wire [`RegBus]        id_rs1, 
    input  wire [`RegBus]        id_rs2, 
    input  wire [`RegAddrBus]    id_wR, 
    input  wire [`RegBus]        id_imm,
    input  wire [`RegBus]        id_pc4, 
    input  wire                  id_have_inst, 

    output reg  [`NPC_OP_WIDTH]  ex_npc_op, 
    output reg                   ex_rf_we,
    output reg  [`RF_WSEL_WIDTH] ex_rf_wsel, 
    output reg  [`ALU_OP_WIDTH]  ex_alu_op, 
    output reg                   ex_alua_sel,
    output reg                   ex_alub_sel, 
    output reg                   ex_ram_we, 
    output reg  [`DMEM_OP_WIDTH] ex_dmem_op,
    output reg  [`RegBus]        ex_rs1, 
    output reg  [`RegBus]        ex_rs2, 
    output reg  [`RegAddrBus]    ex_wR, 
    output reg  [`RegBus]        ex_imm, 
    output reg  [`RegBus]        ex_pc4,
    output reg                   ex_have_inst
);

    always @(posedge clk) begin
        if (rst) begin
            ex_npc_op    <= 0;
            ex_rf_we     <= 0;
            ex_rf_wsel   <= 0;
            ex_alu_op    <= 0;
            ex_alua_sel  <= 0;
            ex_alub_sel  <= 0;
            ex_ram_we    <= 0;
            ex_dmem_op   <= 0;
            ex_rs1       <= 0;
            ex_rs2       <= 0;
            ex_wR        <= 0;
            ex_imm       <= 0;
            ex_pc4       <= 0;
            ex_have_inst <= 0;
        end else if (flush) begin
            ex_npc_op    <= 0;
            ex_rf_we     <= 0;
            ex_rf_wsel   <= 0;
            ex_alu_op    <= 0;
            ex_alua_sel  <= 0;
            ex_alub_sel  <= 0;
            ex_ram_we    <= 0;
            ex_dmem_op   <= 0;
            ex_rs1       <= 0;
            ex_rs2       <= 0;
            ex_wR        <= 0;
            ex_imm       <= 0;
            ex_pc4       <= 0;
            ex_have_inst <= 0;
        end else begin
            ex_npc_op    <= id_npc_op;
            ex_rf_we     <= id_rf_we;
            ex_rf_wsel   <= id_rf_wsel;
            ex_alu_op    <= id_alu_op;
            ex_alua_sel  <= id_alua_sel;
            ex_alub_sel  <= id_alub_sel;
            ex_ram_we    <= id_ram_we;
            ex_dmem_op   <= id_dmem_op;
            ex_rs1       <= id_rs1;
            ex_rs2       <= id_rs2;
            ex_wR        <= id_wR;
            ex_imm       <= id_imm;
            ex_pc4       <= id_pc4;
            ex_have_inst <= id_have_inst;
        end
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