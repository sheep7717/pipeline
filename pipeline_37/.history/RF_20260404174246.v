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
reg [`RegBus] regs[0:`RegNum-1];
integer i;

// 写寄存器 + reset清零
always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < `RegNum; i = i + 1)
            regs[i] <= 32'b0;
    end
    else begin
        if (we && (wR != 5'd0)) begin
            regs[wR] <= wD;
        end
        regs[0] <= 32'b0; // x0永远为0
    end
end

// 读端口1
always @(*) begin
    if (rst) begin
        rD1 = 32'b0;
    end else if (rR1 == `RegNumLog2'h0) begin
        rD1 = 32'b0;
    end else if (ex_rf_we && rR1 == ex_wR && rR1 != `RegNumLog2'h0) begin
        rD1 = ex_wD;
    end else if (mem_rf_we && rR1 == mem_wR && rR1 != `RegNumLog2'h0) begin
        rD1 = mem_wD;
    end else if (we && rR1 == wR && rR1 != `RegNumLog2'h0) begin
        rD1 = wD;
    end else begin
        rD1 = regs[rR1];
    end
end
// 读端口2
always @(*) begin
    if (rst) begin
        rD2 = 32'b0;
    end else if (rR2 == `RegNumLog2'h0) begin
        rD2 = 32'b0;
    end else if (ex_rf_we && rR2 == ex_wR && rR2 != `RegNumLog2'h0) begin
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
