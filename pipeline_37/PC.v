`timescale 1ns / 1ps
`include "defines.vh"

module PC(
    input  wire        rst,
    input  wire        clk,
    input  wire        stall,

    input  wire [`InstAddrBus] din,
    output reg  [`InstAddrBus] pc
);

    // inner logic of PC
    always @(posedge clk) begin
        if (rst) begin
            pc <= 32'h00000000;
        end
        else if (stall) begin
            pc <= pc;
        end
        else begin
            pc <= din;
        end
    end
    

endmodule
