`include "defines.vh"

module EX_MEM (
    input  wire                  clk, 
    input  wire                  rst, 

    input  wire [`RegBus]        ex_alu_c, 
    input  wire                  ex_rf_we, 
    input  wire [`RF_WSEL_WIDTH] ex_rf_wsel, 
    input  wire [`RegBus]        ex_imm, 
    input  wire [`RegBus]        ex_pc4, 
    input  wire [`RegAddrBus]    ex_wR, 
    input  wire                  ex_ram_we,
    input  wire [`DMEM_OP_WIDTH] ex_dmem_op,
    input  wire [`RegBus]        ex_rs2, 
    input  wire                  ex_have_inst, 

    output reg  [`RegBus]        mem_alu_c, 
    output reg                   mem_rf_we, 
    output reg  [`RF_WSEL_WIDTH] mem_rf_wsel, 
    output reg  [`RegBus]        mem_imm, 
    output reg  [`RegBus]        mem_pc4,
    output reg  [`RegAddrBus]    mem_wR, 
    output reg                   mem_ram_we, 
    output reg  [`DMEM_OP_WIDTH] mem_dmem_op,
    output reg  [`RegBus]        mem_rs2, 
    output reg                   mem_have_inst
);

    always @(posedge clk) begin
        if (rst) begin
            mem_alu_c     <= 0;
            mem_rf_we     <= 0;
            mem_rf_wsel   <= 0;
            mem_imm       <= 0;
            mem_pc4       <= 0;
            mem_wR        <= 0;
            mem_ram_we    <= 0;
            mem_dmem_op   <= 0;
            mem_rs2       <= 0;
            mem_have_inst <= 0;
        end else begin
            mem_alu_c     <= ex_alu_c;
            mem_rf_we     <= ex_rf_we;
            mem_rf_wsel   <= ex_rf_wsel;
            mem_imm       <= ex_imm;
            mem_pc4       <= ex_pc4;
            mem_wR        <= ex_wR;
            mem_ram_we    <= ex_ram_we;
            mem_dmem_op   <= ex_dmem_op;
            mem_rs2       <= ex_rs2;
            mem_have_inst <= ex_have_inst;
        end
    end

endmodule
/*`include "defines.vh"

module EX_MEM (
    input  wire clk, 
    input  wire rst, 

    input  wire [`RegBus] ex_alu_c, 
    input  wire ex_rf_we, 
    input  wire [`RF_WSEL_WIDTH] ex_rf_wsel, 
    input  wire [`RegBus] ex_imm, 
    input  wire [`RegBus] ex_pc4, 
    input  wire [`RegAddrBus] ex_wR, 
    input  wire ex_ram_we,
    input  wire [`RegBus] ex_rs2, 
    input  wire ex_have_inst, 

    output reg [`RegBus] mem_alu_c, 
    output reg mem_rf_we, 
    output reg [`RF_WSEL_WIDTH] mem_rf_wsel, 
    output reg [`RegBus] mem_imm, 
    output reg [`RegBus] mem_pc4,
    output reg [`RegAddrBus] mem_wR, 
    output reg mem_ram_we, 
    output reg [`RegBus] mem_rs2, 
    output reg mem_have_inst

);

    always @(posedge clk) begin
        if (rst) begin
            mem_alu_c <= 0;
            mem_rf_we <= 0;
            mem_rf_wsel <= 0;
            mem_imm <= 0;
            mem_pc4 <= 0;
            mem_wR <= 0;
            mem_ram_we <= 0;
            mem_rs2 <= 0;
            mem_have_inst <= 0;
        end else begin
            mem_alu_c <= ex_alu_c;
            mem_rf_we <= ex_rf_we;
            mem_rf_wsel <= ex_rf_wsel;
            mem_imm <= ex_imm;
            mem_pc4 <= ex_pc4;
            mem_wR <= ex_wR;
            mem_ram_we <= ex_ram_we;
            mem_rs2 <= ex_rs2;
            mem_have_inst <= ex_have_inst;
        end
    end

    

endmodule //EX_MEM
*/