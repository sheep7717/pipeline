`timescale 1ns / 1ps
`include "defines.vh"

module MEM (
    input  wire [`RegBus] imm_i,
    input  wire [`RegBus] pc4_i,
    input  wire [`RegBus] alu_c_i,
    input  wire rf_we_i,
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i,
    input  wire [`RegAddrBus] wR_i,
    input  wire have_inst_i,

    input  wire [`RegBus] dram_rdata_i,         // 数据存储器原始读出数据
    input  wire [2:0] dmem_op_i,                // 访存类型

    output wire [`RegBus] imm_o,
    output wire [`RegBus] pc4_o,
    output wire [`RegBus] alu_c_o,
    output wire rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire [`RegAddrBus] wR_o,
    output wire have_inst_o,

    output reg  [`RegBus] dram_rdo_o            // 处理后的读数据，送WB
);

    wire [1:0] addr_low;
    assign addr_low = alu_c_i[1:0];

    always @(*) begin
        case (dmem_op_i)
            `DMEM_LB: begin
                case (addr_low)
                    2'b00: dram_rdo_o = {{24{dram_rdata_i[7]}},   dram_rdata_i[7:0]};
                    2'b01: dram_rdo_o = {{24{dram_rdata_i[15]}},  dram_rdata_i[15:8]};
                    2'b10: dram_rdo_o = {{24{dram_rdata_i[23]}},  dram_rdata_i[23:16]};
                    2'b11: dram_rdo_o = {{24{dram_rdata_i[31]}},  dram_rdata_i[31:24]};
                    default: dram_rdo_o = 32'b0;
                endcase
            end

            `DMEM_LBU: begin
                case (addr_low)
                    2'b00: dram_rdo_o = {24'b0, dram_rdata_i[7:0]};
                    2'b01: dram_rdo_o = {24'b0, dram_rdata_i[15:8]};
                    2'b10: dram_rdo_o = {24'b0, dram_rdata_i[23:16]};
                    2'b11: dram_rdo_o = {24'b0, dram_rdata_i[31:24]};
                    default: dram_rdo_o = 32'b0;
                endcase
            end

            `DMEM_LH: begin
                case (addr_low[1])
                    1'b0: dram_rdo_o = {{16{dram_rdata_i[15]}}, dram_rdata_i[15:0]};
                    1'b1: dram_rdo_o = {{16{dram_rdata_i[31]}}, dram_rdata_i[31:16]};
                    default: dram_rdo_o = 32'b0;
                endcase
            end

            `DMEM_LHU: begin
                case (addr_low[1])
                    1'b0: dram_rdo_o = {16'b0, dram_rdata_i[15:0]};
                    1'b1: dram_rdo_o = {16'b0, dram_rdata_i[31:16]};
                    default: dram_rdo_o = 32'b0;
                endcase
            end

            `DMEM_LW: begin
                dram_rdo_o = dram_rdata_i;
            end

            default: begin
                dram_rdo_o = dram_rdata_i;
            end
        endcase
    end

    assign imm_o       = imm_i;
    assign pc4_o       = pc4_i;
    assign alu_c_o     = alu_c_i;
    assign rf_we_o     = rf_we_i;
    assign rf_wsel_o   = rf_wsel_i;
    assign wR_o        = wR_i;
    assign have_inst_o = have_inst_i;

endmodule
/*`include "defines.vh"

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
*/