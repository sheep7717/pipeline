`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU;

    reg         cpu_clk;
    reg         cpu_rst;
    wire [13:0] inst_addr;
    reg  [31:0] inst;

    wire [31:0] Bus_addr;
    reg  [31:0] Bus_rdata;
    wire        Bus_we;
    wire [31:0] Bus_wdata;

    myCPU uut (
        .cpu_rst   (cpu_rst),
        .cpu_clk   (cpu_clk),
        .inst_addr (inst_addr),
        .inst      (inst),
        .Bus_addr  (Bus_addr),
        .Bus_rdata (Bus_rdata),
        .Bus_we    (Bus_we),
        .Bus_wdata (Bus_wdata)
    );

    // 时钟
    initial begin
        cpu_clk = 0;
        forever #5 cpu_clk = ~cpu_clk;
    end

    // 复位
    initial begin
        cpu_rst = 1;
        #20;
        cpu_rst = 0;
    end

    // 极简指令ROM
    always @(*) begin
        case (inst_addr)
            14'd0: inst = 32'h00500093; // addi x1, x0, 5
            14'd1: inst = 32'h00300113; // addi x2, x0, 3
            14'd2: inst = 32'h002081b3; // add  x3, x1, x2
            14'd3: inst = 32'h00000013; // nop
            default: inst = 32'h00000013; // nop
        endcase
    end

    // 数据总线先给0
    initial begin
        Bus_rdata = 32'b0;
    end

    // 仿真结束
    initial begin
        #200;
        $finish;
    end

endmodule