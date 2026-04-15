`timescale 1ns / 1ps
`include "defines.vh"

module ID(
    input  wire        clk,
    input  wire        rst,

    // from IF_ID
    input  wire [`InstBus] id_inst,
    input  wire [`RegBus]  id_pc4,

    // write back to RF
    input  wire        wb_rf_we,
    input  wire [`RegAddrBus] wb_wR,
    input  wire [`RegBus] wb_wD,

    // forwarding info from EX
    input  wire        ex_rf_we,
    input  wire [`RegAddrBus] ex_wR,
    input  wire [`RegBus] ex_wD,
    // hazard info from EX stage
    input  wire                  ex_is_load,


    // forwarding info from MEM
    input  wire        mem_rf_we,
    input  wire [`RegAddrBus] mem_wR,
    input  wire [`RegBus] mem_wD,

    // outputs to next stage / top
    output wire [`NPC_OP_WIDTH]  npc_op,
    output wire                  rf_we,
    output wire [`RF_WSEL_WIDTH] rf_wsel,
    output wire [`SEXT_OP_WIDTH] sext_op,
    output wire [`ALU_OP_WIDTH]  alu_op,
    output wire                  alua_sel,//新增
    output wire                  alub_sel,
    output wire                  ram_we,
    output wire [`DMEM_OP_WIDTH] dmem_op,//新增3.0

    output wire [`RegBus]        rD1,
    output wire [`RegBus]        rD2,
    output wire [`RegBus]        ext,

    output wire [`RegAddrBus]    rs1,
    output wire [`RegAddrBus]    rs2,
    output wire [`RegAddrBus]    rd,

    output wire [`RegBus]        id_pc4_o,

    output wire                  have_inst,
    output wire                  stallreq,
    output wire                  flushreq
);

    //==============================
    // instruction fields
    //==============================
    wire [6:0] opcode;
    wire [6:0] funct7;
    wire [2:0] funct3;
    wire [31:0] imm_raw;//imm
    reg  [31:0] imm_raw_r;

    //hazard
    wire [4:0] rR1 = id_inst[19:15];
    wire [4:0] rR2 = id_inst[24:20];

    assign imm_raw = imm_raw_r;
    always @(*) begin
    case (sext_op)
        `EXT_I: begin
            imm_raw_r = id_inst;
        end

        `EXT_S: begin
            imm_raw_r = {id_inst[31:25], id_inst[11:7]};
        end

        `EXT_B: begin
            imm_raw_r = {id_inst[31], id_inst[7], id_inst[30:25], id_inst[11:8]};
        end

        `EXT_U: begin
            imm_raw_r = id_inst;
        end

        `EXT_J: begin
            imm_raw_r = {id_inst[31], id_inst[19:12], id_inst[20], id_inst[30:21]};
        end

        `EXT_SHIFT: begin
            imm_raw_r = id_inst;
        end

        default: begin
            imm_raw_r = 32'b0;
        end
    endcase
end


    assign opcode = id_inst[6:0];
    assign funct3 = id_inst[14:12];
    assign funct7 = id_inst[31:25];

    assign rs1 = id_inst[19:15];
    assign rs2 = id_inst[24:20];
    assign rd  = id_inst[11:7];

    //==============================
    // CTRL
    //==============================
    Ctrl u_Ctrl(
        .opcode   (opcode),
        .funct7   (funct7),
        .funct3   (funct3),

        .rR1(rR1),
        .rR2(rR2),
        .ex_is_load(ex_is_load),
        .ex_wR(ex_wR),

        .npc_op   (npc_op),
        .rf_we    (rf_we),
        .rf_wsel  (rf_wsel),
        .sext_op  (sext_op),
        .alu_op   (alu_op),
        .alua_sel  (alua_sel),
        .alub_sel (alub_sel),
        .ram_we   (ram_we),
        .dmem_op  (dmem_op),//新增3.0

        .pc4_i    (id_pc4),
        .pc4_o    (id_pc4_o),

        

        .have_inst(have_inst),
        .stallreq (stallreq),
        .flushreq (flushreq)
    );

    //==============================
    // RF
    //==============================
    RF u_RF(
        .clk      (clk),
        .rst      (rst),

        .rR1      (rs1),
        .rD1      (rD1),

        .rR2      (rs2),
        .rD2      (rD2),

        .we       (wb_rf_we),
        .wR       (wb_wR),
        .rf_wsel  (rf_wsel),
        .wD       (wb_wD),

        .ex_rf_we (ex_rf_we),
        .ex_wR    (ex_wR),
        .ex_wD    (ex_wD),

        .mem_rf_we(mem_rf_we),
        .mem_wR   (mem_wR),
        .mem_wD   (mem_wD)
    );

    //==============================
    // SEXT
    //==============================
    SEXT u_SEXT(
        .imm      (id_inst),
        .sext_op  (sext_op),
        .ext      (ext)
    );

endmodule