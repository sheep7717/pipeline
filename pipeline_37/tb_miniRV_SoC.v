`timescale 1ns / 1ps
`define RUN_TRACE
`include "defines.vh"

module tb_miniRV_SoC;

    reg         fpga_rst;
    reg         fpga_clk;
    reg  [23:0] sw;
    reg  [4:0]  button;

    wire [7:0]  dig_en;
    wire        DN_A;
    wire        DN_B;
    wire        DN_C;
    wire        DN_D;
    wire        DN_E;
    wire        DN_F;
    wire        DN_G;
    wire        DN_DP;
    wire [23:0] led;

    wire        debug_wb_have_inst;
    wire [31:0] debug_wb_pc;
    wire        debug_wb_ena;
    wire [4:0]  debug_wb_reg;
    wire [31:0] debug_wb_value;

    miniRV_SoC uut (
        .fpga_rst           (fpga_rst),
        .fpga_clk           (fpga_clk),
        .sw                 (sw),
        .button             (button),
        .dig_en             (dig_en),
        .DN_A               (DN_A),
        .DN_B               (DN_B),
        .DN_C               (DN_C),
        .DN_D               (DN_D),
        .DN_E               (DN_E),
        .DN_F               (DN_F),
        .DN_G               (DN_G),
        .DN_DP              (DN_DP),
        .led                (led),

        .debug_wb_have_inst (debug_wb_have_inst),
        .debug_wb_pc        (debug_wb_pc),
        .debug_wb_ena       (debug_wb_ena),
        .debug_wb_reg       (debug_wb_reg),
        .debug_wb_value     (debug_wb_value)
    );

    // 1. 时钟：10ns周期
    initial begin
        fpga_clk = 1'b0;
        forever #5 fpga_clk = ~fpga_clk;
    end

    // 2. 复位 + 外设输入初始化
    initial begin
        fpga_rst = 1'b1;
        sw       = 24'h0;
        button   = 5'b0;

        #100;
        fpga_rst = 1'b0;
    end

    // 3. 波形导出
    initial begin
        $dumpfile("tb_miniRV_SoC.vcd");
        $dumpvars(0, tb_miniRV_SoC);
    end

    // 4. 打印写回信息
    always @(posedge fpga_clk) begin
        if (!fpga_rst && debug_wb_have_inst) begin
            $display("t=%0t PC=%h wb_ena=%b wb_reg=%0d wb_value=%h",
                     $time, debug_wb_pc, debug_wb_ena, debug_wb_reg, debug_wb_value);
        end
    end

    // 5. 超时结束
    initial begin
        #20000;
        $display("Simulation timeout.");
        $finish;
    end

endmodule