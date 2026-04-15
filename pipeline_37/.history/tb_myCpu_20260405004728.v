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

    // 实例化CPU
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

    // =========================
    // 指令ROM（字地址）
    // =========================
    always @(*) begin
        case (inst_addr)
            16'd0: inst = 32'h00002083; // lw   x1, 0(x0)
            16'd1: inst = 32'h00308133; // add  x2, x1, x3
            16'd2: inst = 32'h00100213; // addi x4, x0, 1
            16'd3: inst = 32'h00000013; // nop
            16'd4: inst = 32'h00000013;
            16'd5: inst = 32'h00000013;
            16'd6: inst = 32'h00000013;
            default: inst = 32'h00000013;
        endcase
    end

    // =========================
    // 数据存储器模拟
    // =========================
    always @(*) begin
        case (Bus_addr)
            32'h00000000: Bus_rdata = 32'h00000011; // lw读出17
            default:      Bus_rdata = 32'h00000000;
        endcase
    end

    // =========================
    // 监控（关键！！！）
    // =========================
    initial begin
        $monitor("t=%0t rst=%b PC=%h inst=%h stall=%b",
                $time, cpu_rst, inst_addr, inst, uut.stallreq);
    end

    // 写回观察
    always @(posedge cpu_clk) begin
        if (!cpu_rst && uut.wb_rf_we && (uut.wb_wR != 0)) begin
            $display("WB: PC=%h REG[%d]=%h",
                    uut.wb_pc,
                    uut.wb_wR,
                    uut.wb_wD);
        end
    end

    // 结束仿真
    initial begin
        #200;
        $finish;
    end

endmodule