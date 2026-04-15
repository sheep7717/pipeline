`timescale 1ns / 1ps
`include "defines.vh"

module RF(
    input  wire        clk,
    input  wire        rst, 

    input  wire [`RegAddrBus] rR1,
    output reg [`RegBus] rD1,
    
    input  wire [`RegAddrBus] rR2,
    output reg [`RegBus] rD2,
    
    input  wire        we,
    input  wire [`RegAddrBus] wR,

    input wire  [`RF_WSEL_WIDTH] rf_wsel, 

    input  wire [`RegBus]wD, 

    input  wire ex_rf_we, 
    input  wire[`RegAddrBus] ex_wR,
    input  wire[`RegBus] ex_wD, 

    input  wire mem_rf_we, 
    input  wire[`RegAddrBus] mem_wR,
    input  wire[`RegBus] mem_wD
);

    // inner logic of RF
    reg[`RegBus] regs[0:`RegNum-1];

    always @(posedge clk) begin
        if (!rst) begin
            if (we && (wR != `RegNumLog2'h0)) begin
                regs[wR] <= wD;
            end
        end
    end

    always @( *) begin
        if (rst) begin
            rD1 = 0;
        end else if(ex_rf_we && rR1 == ex_wR && rR1 != `RegNumLog2'h0) begin
            rD1 = ex_wD;
        end else if (mem_rf_we && rR1 == mem_wR && rR1 != `RegNumLog2'h0) begin
            rD1 = mem_wD;
        end else if (we && rR1 == wR && rR1 != `RegNumLog2'h0) begin
            rD1 = wD;
        end
        else begin
            rD1 = regs[rR1];
        end
    end

    always @( *) begin
        if (rst) begin
            rD2 = 0;
        end else if(ex_rf_we && rR2 == ex_wR && rR2 != `RegNumLog2'h0) begin
            rD2 = ex_wD;
        end else if (mem_rf_we && rR2 == mem_wR && rR2 != `RegNumLog2'h0) begin
            rD2 = mem_wD;
        end else if (we && rR2 == wR && rR2 != `RegNumLog2'h0) begin
            rD2 = wD;
        end else begin
            rD2 = regs[rR2];
        end
    end
    
endmodule
