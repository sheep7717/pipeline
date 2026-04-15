`timescale 1ns / 1ps
`define RUN_TRACE
`include "defines.vh"

module tb_myCPU_extreme;

    reg         cpu_clk;
    reg         cpu_rst;
    wire [15:0] inst_addr;
    reg  [31:0] inst;

    wire [31:0] Bus_addr;
    reg  [31:0] Bus_rdata;
    wire        Bus_we;
    wire [31:0] Bus_wdata;

    wire        debug_wb_have_inst;
    wire [31:0] debug_wb_pc;
    wire        debug_wb_ena;
    wire [4:0]  debug_wb_reg;
    wire [31:0] debug_wb_value;

    myCPU dut (
        .cpu_rst            (cpu_rst),
        .cpu_clk            (cpu_clk),

        .inst_addr          (inst_addr),
        .inst               (inst),

        .Bus_addr           (Bus_addr),
        .Bus_rdata          (Bus_rdata),
        .Bus_we             (Bus_we),
        .Bus_wdata          (Bus_wdata),

        .debug_wb_have_inst (debug_wb_have_inst),
        .debug_wb_pc        (debug_wb_pc),
        .debug_wb_ena       (debug_wb_ena),
        .debug_wb_reg       (debug_wb_reg),
        .debug_wb_value     (debug_wb_value)
    );

    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:255];

    integer i;
    integer commit_cnt;

    always #5 cpu_clk = ~cpu_clk;

    always @(*) begin
        inst = imem[inst_addr];
    end

    always @(*) begin
        Bus_rdata = dmem[Bus_addr[9:2]];
    end

    always @(posedge cpu_clk) begin
        if (Bus_we) begin
            dmem[Bus_addr[9:2]] <= Bus_wdata;
            $display("t=%0t MEM_WRITE addr=%08x data=%08x", $time, Bus_addr, Bus_wdata);
        end
    end

    always @(posedge cpu_clk) begin
        if (debug_wb_have_inst) begin
            commit_cnt <= commit_cnt + 1;
            $display("t=%0t COMMIT pc=%08x ena=%b rd=%0d val=%08x",
                     $time, debug_wb_pc, debug_wb_ena, debug_wb_reg, debug_wb_value);
        end
    end

    initial begin
        cpu_clk    = 1'b0;
        cpu_rst    = 1'b1;
        Bus_rdata  = 32'b0;
        inst       = 32'h00000013;
        commit_cnt = 0;

        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013; // nop = addi x0,x0,0
            dmem[i] = 32'h0;
        end

        // 预置数据存储器
        dmem[0] = 32'h11223344;
        dmem[1] = 32'h55667788;

        // =========================================================
        // 指令程序：故意混合 reset / load-use / branch / jal / jalr
        // =========================================================
        //
        // 0x0000: addi x1, x0, 5
        // 0x0004: addi x2, x0, 8
        // 0x0008: sw   x2, 0(x0)
        // 0x000c: lw   x3, 0(x0)
        // 0x0010: add  x4, x3, x1        // load-use hazard
        // 0x0014: beq  x4, x0, +8        // 不应跳
        // 0x0018: addi x5, x0, 1
        // 0x001c: beq  x5, x5, +8        // 必跳，flush下一条
        // 0x0020: addi x6, x0, 99        // 应被flush
        // 0x0024: addi x7, x0, 7
        // 0x0028: jal  x8, +8            // 跳到0x0030
        // 0x002c: addi x9, x0, 9         // 应被flush
        // 0x0030: addi x10, x0, 10
        // 0x0034: jalr x11, 0(x10)       // 如果x10=10，则跳到0x0008（低位清零）
        // 这里是故意做极端控制流，检查 PC 是否异常循环/错写
        //
        // 后面放几个 nop

        imem[ 0] = 32'h00500093; // addi x1, x0, 5
        imem[ 1] = 32'h00800113; // addi x2, x0, 8
        imem[ 2] = 32'h00202023; // sw   x2, 0(x0)
        imem[ 3] = 32'h00002183; // lw   x3, 0(x0)
        imem[ 4] = 32'h00118233; // add  x4, x3, x1
        imem[ 5] = 32'h00020463; // beq  x4, x0, +8
        imem[ 6] = 32'h00100293; // addi x5, x0, 1
        imem[ 7] = 32'h00528463; // beq  x5, x5, +8
        imem[ 8] = 32'h06300313; // addi x6, x0, 99
        imem[ 9] = 32'h00700393; // addi x7, x0, 7
        imem[10] = 32'h0080046f; // jal  x8, +8
        imem[11] = 32'h00900493; // addi x9, x0, 9
        imem[12] = 32'h00a00513; // addi x10, x0, 10
        imem[13] = 32'h000505e7; // jalr x11, 0(x10)
        imem[14] = 32'h00000013; // nop
        imem[15] = 32'h00000013; // nop
        imem[16] = 32'h00000013; // nop
        imem[17] = 32'h00000013; // nop

        // =========================================================
        // reset 测试：先长复位，再中途插入一次短复位
        // =========================================================
        #40;
        cpu_rst = 1'b0;

        // 跑一段，观察提交
        #220;

        // 中途再来一次 reset，专门测边界
        cpu_rst = 1'b1;
        #20;
        cpu_rst = 1'b0;

        // 再跑一段
        #300;

        $display("======================================");
        $display("Simulation finished");
        $display("commit_cnt = %0d", commit_cnt);
        $display("dmem[0]    = %08x", dmem[0]);
        $display("dmem[1]    = %08x", dmem[1]);
        $display("======================================");
        $finish;
    end

    // =============================================================
    // 自动检查：reset期间关键输出不应长期为 X
    // =============================================================
    always @(posedge cpu_clk) begin
        if (cpu_rst) begin
            if (^inst_addr === 1'bx)
                $display("ERROR: inst_addr is X during reset at t=%0t", $time);
            if (^Bus_we === 1'bx)
                $display("ERROR: Bus_we is X during reset at t=%0t", $time);
            if (^debug_wb_have_inst === 1'bx)
                $display("ERROR: debug_wb_have_inst is X during reset at t=%0t", $time);
        end
    end

endmodule