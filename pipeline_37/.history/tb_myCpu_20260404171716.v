`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU;

    reg         cpu_clk;
    reg         cpu_rst;
    wire [15:0] inst_addr;
    reg  [31:0] inst;

    wire [31:0] Bus_addr;
    reg  [31:0] Bus_rdata;
    wire [3:0]  Bus_we;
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
        Bus_rdata = 32'b0;
        #20;
        cpu_rst = 0;
    end

    // 指令ROM：按字节地址取指
    always @(*) begin
        case (inst_addr)
            16'h0000: inst = 32'h00500093; // addi x1, x0, 5
            16'h0004: inst = 32'h00300113; // addi x2, x0, 3
            16'h0008: inst = 32'h002081b3; // add  x3, x1, x2
            16'h000c: inst = 32'h00000013; // nop
            16'h0010: inst = 32'h00000013; // nop
            16'h0014: inst = 32'h00000013; // nop
            16'h0018: inst = 32'h00000013; // nop
            default:  inst = 32'h00000013; // nop
        endcase
    end

    // 观察关键信号
    initial begin
        $monitor("t=%0t rst=%b PC=%h inst=%h Bus_we=%b",
                 $time, cpu_rst, inst_addr, inst, Bus_we);
    end

    // 仿真结束
    initial begin
        #200;
        $finish;
    end

endmodule