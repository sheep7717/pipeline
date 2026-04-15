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
    // 指令ROM：按字地址取指
    always @(*) begin
    case (inst_addr)
        16'd0: inst = 32'h00002083; // lw   x1, 0(x0)
        16'd1: inst = 32'h00308133; // add  x2, x1, x3
        16'd2: inst = 32'h00100213; // addi x4, x0, 1
        16'd3: inst = 32'h00000013; // nop
        16'd4: inst = 32'h00000013; // nop
        16'd5: inst = 32'h00000013; // nop
        16'd6: inst = 32'h00000013; // nop
        default: inst = 32'h00000013;
    endcase
end

// 数据存储器返回
    always @(*) begin
    case (Bus_addr)
        32'h00000000: Bus_rdata = 32'h00000011;
        default:      Bus_rdata = 32'h00000000;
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