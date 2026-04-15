`include "defines.vh"

module MEM (
    input  wire [`RegBus] imm_i, 
    input  wire [`RegBus] pc4_i, 
    input  wire [`RegBus] alu_c_i, 
    input  wire rf_we_i, 
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i, 
    input  wire [`RegAddrBus] wR_i,
    input  wire have_inst_i,

    output wire [`RegBus] imm_o, 
    output wire [`RegBus] pc4_o, 
    output wire [`RegBus] alu_c_o, 
    output wire rf_we_o, 
    output wire [`RF_WSEL_WIDTH] rf_wsel_o, 
    output wire [`RegAddrBus] wR_o,
    output wire have_inst_o
);

    assign imm_o = imm_i;
    assign pc4_o = pc4_i;
    assign alu_c_o = alu_c_i;
    assign rf_we_o = rf_we_i;
    assign rf_wsel_o = rf_wsel_i;
    assign wR_o = wR_i;
    assign have_inst_o = have_inst_i;


endmodule //MEM