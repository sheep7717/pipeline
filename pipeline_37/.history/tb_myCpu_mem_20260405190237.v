`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU_mem;

    reg cpu_clk;
    reg cpu_rst;

`ifdef RUN_TRACE
    wire [15:0] inst_addr;
`else
    wire [13:0] inst_addr;
`endif
    wire [31:0] inst;

    wire [31:0] Bus_addr;
    wire [31:0] Bus_rdata;
    wire        Bus_we;
    wire [31:0] Bus_wdata;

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
    myCPU dut (
        .cpu_rst(cpu_rst),
        .cpu_clk(cpu_clk),

        .inst_addr(inst_addr),
        .inst(inst),

        .Bus_addr(Bus_addr),
        .Bus_rdata(Bus_rdata),
        .Bus_we(Bus_we),
        .Bus_wdata(Bus_wdata)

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
    // Instruction ROM
    //========================================================
    reg [31:0] imem [0:255];
    assign inst = imem[inst_addr];

    //========================================================
    // Data RAM
    // 说明：
    // 1) 按字寻址保存
    // 2) 异步读
    // 3) 同步写
    //========================================================
    reg [31:0] dmem [0:255];
    assign Bus_rdata = dmem[Bus_addr[31:2]];

    always @(posedge cpu_clk) begin
        if (Bus_we) begin
            dmem[Bus_addr[31:2]] <= Bus_wdata;
        end
    end

    //========================================================
    // Shadow Register File：根据 debug_wb 回写结果记录寄存器值
    //========================================================
    reg [31:0] regfile_shadow [0:31];
    integer i;

    always @(posedge cpu_clk) begin
`ifdef RUN_TRACE
        if (!cpu_rst && debug_wb_have_inst) begin
            $display("t=%0t PC=%08h wb_ena=%b wb_reg=%0d wb_value=%08h",
                     $time, debug_wb_pc, debug_wb_ena, debug_wb_reg, debug_wb_value);

            if (debug_wb_ena && (debug_wb_reg != 5'd0)) begin
                regfile_shadow[debug_wb_reg] <= debug_wb_value;
            end
        end
`endif
    end

    //========================================================
    // 时钟
    //========================================================
    initial begin
        cpu_clk = 1'b0;
        forever #5 cpu_clk = ~cpu_clk;
    end

    //========================================================
    // 指令编码函数
    //========================================================
    function [31:0] enc_addi;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_addi = {imm[11:0], rs1, 3'b000, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_lui;
        input [4:0] rd;
        input [19:0] imm20;
        begin
            enc_lui = {imm20, rd, 7'b0110111};
        end
    endfunction

    function [31:0] enc_load;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        input [2:0] funct3;
        begin
            enc_load = {imm[11:0], rs1, funct3, rd, 7'b0000011};
        end
    endfunction

    function [31:0] enc_store;
        input [4:0] rs2;
        input [4:0] rs1;
        input integer imm;
        input [2:0] funct3;
        begin
            enc_store = {imm[11:5], rs2, rs1, funct3, imm[4:0], 7'b0100011};
        end
    endfunction

    function [31:0] enc_nop;
        begin
            enc_nop = 32'h00000013; // addi x0, x0, 0
        end
    endfunction

    //========================================================
    // 仿真程序
    //
    // 地址基址：
    // x1 = 0x00000100
    //
    // 目标：
    // 1) sb + lb/lbu
    // 2) sh + lh/lhu
    // 3) sw + lw
    //========================================================
    initial begin
        // 清空 ROM / RAM / shadow reg
        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013;
            dmem[i] = 32'h00000000;
        end

        for (i = 0; i < 32; i = i + 1) begin
            regfile_shadow[i] = 32'h00000000;
        end

        // 程序装载
        i = 0;

        // x1 = 0x100
        imem[i] = enc_addi(5'd1, 5'd0, 12'h100); i = i + 1;

        //---------- 测试 sb / lb / lbu ----------
        // x2 = -128 = 0xFFFFFF80
        imem[i] = enc_addi(5'd2, 5'd0, -128); i = i + 1;
        // sb x2, 0(x1)   -> mem[0x100] = 0x80
        imem[i] = enc_store(5'd2, 5'd1, 0, 3'b000); i = i + 1;

        // x2 = 127 = 0x7F
        imem[i] = enc_addi(5'd2, 5'd0, 127); i = i + 1;
        // sb x2, 1(x1)   -> mem[0x101] = 0x7F
        imem[i] = enc_store(5'd2, 5'd1, 1, 3'b000); i = i + 1;

        // 插几个 nop，避免你当前流水线若处理不稳时影响观察
        imem[i] = enc_nop(); i = i + 1;
        imem[i] = enc_nop(); i = i + 1;

        // lbu x3, 0(x1)  => 0x00000080
        imem[i] = enc_load(5'd3, 5'd1, 0, 3'b100); i = i + 1;
        // lb  x4, 0(x1)  => 0xFFFFFF80
        imem[i] = enc_load(5'd4, 5'd1, 0, 3'b000); i = i + 1;
        // lbu x5, 1(x1)  => 0x0000007F
        imem[i] = enc_load(5'd5, 5'd1, 1, 3'b100); i = i + 1;
        // lb  x6, 1(x1)  => 0x0000007F
        imem[i] = enc_load(5'd6, 5'd1, 1, 3'b000); i = i + 1;

        //---------- 测试 sh / lh / lhu ----------
        // x9 = 0x00008001
        imem[i] = enc_lui (5'd9, 20'h00008);  i = i + 1;   // 0x00008000
        imem[i] = enc_addi(5'd9, 5'd9, 1);    i = i + 1;   // 0x00008001

        // sh x9, 4(x1)   -> mem[0x104..0x105] = 0x8001
        imem[i] = enc_store(5'd9, 5'd1, 4, 3'b001); i = i + 1;

        imem[i] = enc_nop(); i = i + 1;
        imem[i] = enc_nop(); i = i + 1;

        // lhu x10, 4(x1) => 0x00008001
        imem[i] = enc_load(5'd10, 5'd1, 4, 3'b101); i = i + 1;
        // lh  x11, 4(x1) => 0xFFFF8001
        imem[i] = enc_load(5'd11, 5'd1, 4, 3'b001); i = i + 1;

        //---------- 测试 sw / lw ----------
        // x12 = 0x11223344
        imem[i] = enc_lui (5'd12, 20'h11223); i = i + 1;   // 0x11223000
        imem[i] = enc_addi(5'd12, 5'd12, 12'h344); i = i + 1; // 0x11223344

        // sw x12, 8(x1)
        imem[i] = enc_store(5'd12, 5'd1, 8, 3'b010); i = i + 1;

        imem[i] = enc_nop(); i = i + 1;
        imem[i] = enc_nop(); i = i + 1;

        // lw x13, 8(x1) => 0x11223344
        imem[i] = enc_load(5'd13, 5'd1, 8, 3'b010); i = i + 1;

        // 再额外测一个字节读取
        // lbu x14, 8(x1) => 0x00000044
        imem[i] = enc_load(5'd14, 5'd1, 8, 3'b100); i = i + 1;

        // 结束前塞几个 nop
        imem[i] = enc_nop(); i = i + 1;
        imem[i] = enc_nop(); i = i + 1;
        imem[i] = enc_nop(); i = i + 1;
    end

    //========================================================
    // 复位与结束检查
    //========================================================
    initial begin
        cpu_rst = 1'b1;
        #20;
        cpu_rst = 1'b0;

        // 跑足够长时间
        #500;

        $display("========================================");
        $display("Final register check");
        $display("x3  = %08h (expect 00000080)", regfile_shadow[3]);
        $display("x4  = %08h (expect ffffff80)", regfile_shadow[4]);
        $display("x5  = %08h (expect 0000007f)", regfile_shadow[5]);
        $display("x6  = %08h (expect 0000007f)", regfile_shadow[6]);
        $display("x10 = %08h (expect 00008001)", regfile_shadow[10]);
        $display("x11 = %08h (expect ffff8001)", regfile_shadow[11]);
        $display("x13 = %08h (expect 11223344)", regfile_shadow[13]);
        $display("x14 = %08h (expect 00000044)", regfile_shadow[14]);

        $display("========================================");
        $display("Final memory check");
        $display("dmem[64] = %08h (word @ 0x100, expect 00007f80)", dmem[32'h100 >> 2]);
        $display("dmem[65] = %08h (word @ 0x104, expect 00008001)", dmem[32'h104 >> 2]);
        $display("dmem[66] = %08h (word @ 0x108, expect 11223344)", dmem[32'h108 >> 2]);
        $display("========================================");

        // 自动判定
        if (regfile_shadow[3]  !== 32'h00000080) $display("FAIL: lbu x3");
        if (regfile_shadow[4]  !== 32'hFFFFFF80) $display("FAIL: lb  x4");
        if (regfile_shadow[5]  !== 32'h0000007F) $display("FAIL: lbu x5");
        if (regfile_shadow[6]  !== 32'h0000007F) $display("FAIL: lb  x6");
        if (regfile_shadow[10] !== 32'h00008001) $display("FAIL: lhu x10");
        if (regfile_shadow[11] !== 32'hFFFF8001) $display("FAIL: lh  x11");
        if (regfile_shadow[13] !== 32'h11223344) $display("FAIL: lw  x13");
        if (regfile_shadow[14] !== 32'h00000044) $display("FAIL: lbu x14");

        if (dmem[32'h100 >> 2] !== 32'h00007F80) $display("FAIL: sb merge @0x100");
        if (dmem[32'h104 >> 2] !== 32'h00008001) $display("FAIL: sh merge @0x104");
        if (dmem[32'h108 >> 2] !== 32'h11223344) $display("FAIL: sw @0x108");

        $finish;
    end

endmodule