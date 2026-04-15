`timescale 1ns / 1ps
`include "defines.vh"

module tb_miniRV_SoC();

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

`ifdef RUN_TRACE
    wire        debug_wb_have_inst;
    wire [31:0] debug_wb_pc;
    wire        debug_wb_ena;
    wire [4:0]  debug_wb_reg;
    wire [31:0] debug_wb_value;
`endif

    //========================================================
    // DUT
    //========================================================
    miniRV_SoC dut (
        .fpga_rst(fpga_rst),
        .fpga_clk(fpga_clk),

        .sw(sw),
        .button(button),

        .dig_en(dig_en),
        .DN_A(DN_A),
        .DN_B(DN_B),
        .DN_C(DN_C),
        .DN_D(DN_D),
        .DN_E(DN_E),
        .DN_F(DN_F),
        .DN_G(DN_G),
        .DN_DP(DN_DP),
        .led(led)

`ifdef RUN_TRACE
        ,
        .debug_wb_have_inst(debug_wb_have_inst),
        .debug_wb_pc(debug_wb_pc),
        .debug_wb_ena(debug_wb_ena),
        .debug_wb_reg(debug_wb_reg),
        .debug_wb_value(debug_wb_value)
`endif
    );

    //========================================================
    // Clock
    //========================================================
    initial begin
        fpga_clk = 1'b0;
        forever #5 fpga_clk = ~fpga_clk;   // 100MHz
    end

    //========================================================
    // Stimulus
    //========================================================
    initial begin
        fpga_rst = 1'b1;
        sw       = 24'h0;
        button   = 5'b0;

        // 复位一段时间
        #100;
        fpga_rst = 1'b0;

        // 下面这些只是示例输入激励
        #200;
        sw = 24'h000001;

        #200;
        sw = 24'h0000A5;

        #200;
        button[0] = 1'b1;
        #20;
        button[0] = 1'b0;

        #200;
        button[1] = 1'b1;
        #20;
        button[1] = 1'b0;

        // 继续跑一段时间观察
        #5000;

        $display("========================================");
        $display("Simulation finished");
        $display("led    = %h", led);
        $display("dig_en = %b", dig_en);
        $display("========================================");
        $finish;
    end

`ifdef RUN_TRACE
    //========================================================
    // Debug print
    //========================================================
    always @(posedge fpga_clk) begin
        if (!fpga_rst && debug_wb_have_inst) begin
            $display("t=%0t PC=%08h wb_ena=%b wb_reg=%0d wb_value=%08h",
                     $time, debug_wb_pc, debug_wb_ena, debug_wb_reg, debug_wb_value);
        end
    end
`endif

    //========================================================
    // Optional waveform dump
    //========================================================
    initial begin
        $dumpfile("tb_miniRV_SoC.vcd");
        $dumpvars(0, tb_miniRV_SoC);
    end

endmodule