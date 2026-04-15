`include "defines.vh"

module MEM_WB (
    input  wire clk, 
    input  wire rst, 

    input  wire [`RegBus] mem_imm, 
    input  wire [`RegBus] mem_dram_rdo, 
    input  wire [`RegBus] mem_pc4, 
    input  wire [`RegBus] mem_alu_c, 
    input  wire mem_rf_we, 
    input  wire [`RF_WSEL_WIDTH] mem_rf_wsel, 
    input  wire [`RegAddrBus] mem_wR,
    input  wire mem_have_inst,

    output reg [`RegBus] wb_imm, 
    output reg [`RegBus] wb_dram_rdo, 
    output reg [`RegBus] wb_pc4, 
    output reg [`RegBus] wb_alu_c,
    output reg wb_rf_we, 
    output reg [`RF_WSEL_WIDTH] wb_rf_wsel, 
    output reg [`RegAddrBus] wb_wR,
    output reg wb_have_inst

);

    always @(posedge clk) begin
        if (rst) begin
            wb_imm <= 0;
            wb_dram_rdo <= 0;
            wb_pc4 <= 0;
            wb_alu_c <= 0;
            wb_rf_we <= 0;
            wb_rf_wsel <= 0;
            wb_wR <= 0;
            wb_have_inst <= 0;
        end else begin
            wb_imm <= mem_imm;
            wb_dram_rdo <= mem_dram_rdo;
            wb_pc4 <= mem_pc4;
            wb_alu_c <= mem_alu_c;
            wb_rf_we <= mem_rf_we;
            wb_rf_wsel <= mem_rf_wsel;
            wb_wR <= mem_wR;
            wb_have_inst <= mem_have_inst;
        end
    end

endmodule //MEM_WB