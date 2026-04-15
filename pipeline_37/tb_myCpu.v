`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU;

    reg         cpu_clk;
    reg         cpu_rst;
    wire [15:0] inst_addr;
    reg  [31:0] inst;

    wire [31:0] Bus_addr;
    reg  [31:0] Bus_rdata;
    wire        Bus_we;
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
    // 指令ROM：按字地址取指
always @(*) begin
    case (inst_addr)
        16'd0: inst = 32'h00100093; // addi x1, x0, 1
        16'd1: inst = 32'h00100113; // addi x2, x0, 1
        16'd2: inst = 32'h00208463; // beq  x1, x2, +8  -> 跳到第4条
        16'd3: inst = 32'h00500193; // addi x3, x0, 5   // 应该被flush
        16'd4: inst = 32'h00700213; // addi x4, x0, 7   // 应该执行
        16'd5: inst = 32'h00000013; // nop
        16'd6: inst = 32'h00000013; // nop
        16'd7: inst = 32'h00000013; // nop
        default: inst = 32'h00000013;
    endcase
end

    // =========================
    // 数据存储器模拟
    // =========================
    always @(*) begin
    Bus_rdata = 32'h00000000;
end

    // =========================
    // 监控（关键！！！）
    // =========================
    initial begin
        $monitor("t=%0t rst=%b PC=%h inst=%h stall=%b",
                $time, cpu_rst, inst_addr, inst, uut.stallreq);
    end



    // 结束仿真
    initial begin
        #200;
        $finish;
    end

endmodule