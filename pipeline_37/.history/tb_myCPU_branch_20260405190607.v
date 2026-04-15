`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU_branch;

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
    //========================================================
    reg [31:0] dmem [0:255];
    assign Bus_rdata = dmem[Bus_addr[31:2]];

    always @(posedge cpu_clk) begin
        if (Bus_we) begin
            dmem[Bus_addr[31:2]] <= Bus_wdata;
        end
    end

    //========================================================
    // Shadow Register File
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
    // Clock
    //========================================================
    initial begin
        cpu_clk = 1'b0;
        forever #5 cpu_clk = ~cpu_clk;
    end

    //========================================================
    // Instruction encode functions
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

    function [31:0] enc_jal;
        input [4:0] rd;
        input integer imm;
        reg [20:0] simm;
        begin
            simm = imm[20:0];
            enc_jal = {simm[20], simm[10:1], simm[11], simm[19:12], rd, 7'b1101111};
        end
    endfunction

    function [31:0] enc_jalr;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_jalr = {imm[11:0], rs1, 3'b000, rd, 7'b1100111};
        end
    endfunction

    function [31:0] enc_branch;
        input [4:0] rs1;
        input [4:0] rs2;
        input integer imm;
        input [2:0] funct3;
        reg [12:0] simm;
        begin
            simm = imm[12:0];
            enc_branch = {simm[12], simm[10:5], rs2, rs1, funct3, simm[4:1], simm[11], 7'b1100011};
        end
    endfunction

    function [31:0] enc_nop;
        begin
            enc_nop = 32'h00000013;
        end
    endfunction

    //========================================================
    // Program
    //
    // 每条分支都用“是否给某个寄存器赋值”来判断是否跳转正确
    //========================================================
    integer p;
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013;
            dmem[i] = 32'h00000000;
        end

        for (i = 0; i < 32; i = i + 1) begin
            regfile_shadow[i] = 32'h00000000;
        end

        p = 0;

        // x1 = 5, x2 = 5, x3 = -1, x4 = 1
        imem[p] = enc_addi(5'd1, 5'd0, 5);   p = p + 1;
        imem[p] = enc_addi(5'd2, 5'd0, 5);   p = p + 1;
        imem[p] = enc_addi(5'd3, 5'd0, -1);  p = p + 1;
        imem[p] = enc_addi(5'd4, 5'd0, 1);   p = p + 1;

        // ----------------------------------------------------
        // BEQ: x1 == x2, 应跳转
        // branch from PC=0x10 to PC=0x18, offset = +8
        // x10 不应被写成 1
        // x11 应被写成 2
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd1, 5'd2, 8, 3'b000); p = p + 1; // beq
        imem[p] = enc_addi  (5'd10, 5'd0, 1);        p = p + 1; // should skip
        imem[p] = enc_addi  (5'd11, 5'd0, 2);        p = p + 1; // target

        // ----------------------------------------------------
        // BNE: x1 != x2 为假，不跳
        // x12 应写成 3
        // x13 应写成 4
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd1, 5'd2, 8, 3'b001); p = p + 1; // bne
        imem[p] = enc_addi  (5'd12, 5'd0, 3);        p = p + 1; // execute
        imem[p] = enc_addi  (5'd13, 5'd0, 4);        p = p + 1; // execute

        // ----------------------------------------------------
        // BLT: x3=-1 < x4=1，成立，应跳
        // x14 不应写成 5
        // x15 应写成 6
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd3, 5'd4, 8, 3'b100); p = p + 1; // blt
        imem[p] = enc_addi  (5'd14, 5'd0, 5);        p = p + 1; // should skip
        imem[p] = enc_addi  (5'd15, 5'd0, 6);        p = p + 1; // target

        // ----------------------------------------------------
        // BGE: x4=1 >= x3=-1，成立，应跳
        // x16 不应写成 7
        // x17 应写成 8
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd4, 5'd3, 8, 3'b101); p = p + 1; // bge
        imem[p] = enc_addi  (5'd16, 5'd0, 7);        p = p + 1; // should skip
        imem[p] = enc_addi  (5'd17, 5'd0, 8);        p = p + 1; // target

        // ----------------------------------------------------
        // BLTU: 0xffffffff < 1 (无符号) 为假，不跳
        // x18 应写成 9
        // x19 应写成 10
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd3, 5'd4, 8, 3'b110); p = p + 1; // bltu
        imem[p] = enc_addi  (5'd18, 5'd0, 9);        p = p + 1; // execute
        imem[p] = enc_addi  (5'd19, 5'd0, 10);       p = p + 1; // execute

        // ----------------------------------------------------
        // BGEU: 0xffffffff >= 1 (无符号) 为真，应跳
        // x20 不应写成 11
        // x21 应写成 12
        // ----------------------------------------------------
        imem[p] = enc_branch(5'd3, 5'd4, 8, 3'b111); p = p + 1; // bgeu
        imem[p] = enc_addi  (5'd20, 5'd0, 11);       p = p + 1; // should skip
        imem[p] = enc_addi  (5'd21, 5'd0, 12);       p = p + 1; // target

        // ----------------------------------------------------
        // JAL:
        // jal x22, +8
        // x22 应写回 PC+4
        // x23 不应写成 13
        // x24 应写成 14
        // ----------------------------------------------------
        imem[p] = enc_jal   (5'd22, 8);              p = p + 1;
        imem[p] = enc_addi  (5'd23, 5'd0, 13);       p = p + 1; // should skip
        imem[p] = enc_addi  (5'd24, 5'd0, 14);       p = p + 1; // target

        // ----------------------------------------------------
        // JALR:
        // x25 = target byte addr
        // jalr x26, x25, 0
        // x26 应写回 jalr 的 PC+4
        // x27 不应写成 15
        // x28 应写成 16
        // ----------------------------------------------------
        // 这里目标地址放到后面一段：假设当前 p 对应 PC = p*4
        // 先预留两条，再跳到 target_jalr
        imem[p] = enc_addi(5'd25, 5'd0, 0);          p = p + 1; // placeholder
        imem[p] = enc_jalr(5'd26, 5'd25, 0);         p = p + 1;
        imem[p] = enc_addi(5'd27, 5'd0, 15);         p = p + 1; // should skip
        imem[p] = enc_nop();                         p = p + 1; // padding

        // target_jalr 所在位置
        // 记录一下索引
        i = p;

        imem[p] = enc_addi(5'd28, 5'd0, 16);         p = p + 1;

        // 回填 x25 = target_jalr 的字节地址
        imem[25] = enc_addi(5'd25, 5'd0, i * 4);

        // 结束填充
        imem[p] = enc_nop(); p = p + 1;
        imem[p] = enc_nop(); p = p + 1;
        imem[p] = enc_nop(); p = p + 1;
    end

    //========================================================
    // Reset / Finish
    //========================================================
    initial begin
        cpu_rst = 1'b1;
        #20;
        cpu_rst = 1'b0;

        #700;

        $display("========================================");
        $display("Final register check");
        $display("x10 = %08h (expect 00000000)", regfile_shadow[10]);
        $display("x11 = %08h (expect 00000002)", regfile_shadow[11]);
        $display("x12 = %08h (expect 00000003)", regfile_shadow[12]);
        $display("x13 = %08h (expect 00000004)", regfile_shadow[13]);
        $display("x14 = %08h (expect 00000000)", regfile_shadow[14]);
        $display("x15 = %08h (expect 00000006)", regfile_shadow[15]);
        $display("x16 = %08h (expect 00000000)", regfile_shadow[16]);
        $display("x17 = %08h (expect 00000008)", regfile_shadow[17]);
        $display("x18 = %08h (expect 00000009)", regfile_shadow[18]);
        $display("x19 = %08h (expect 0000000a)", regfile_shadow[19]);
        $display("x20 = %08h (expect 00000000)", regfile_shadow[20]);
        $display("x21 = %08h (expect 0000000c)", regfile_shadow[21]);
        $display("x22 = %08h (expect 0000005c)", regfile_shadow[22]);
        $display("x23 = %08h (expect 00000000)", regfile_shadow[23]);
        $display("x24 = %08h (expect 0000000e)", regfile_shadow[24]);
        $display("x26 = %08h (expect 00000068)", regfile_shadow[26]);
        $display("x27 = %08h (expect 00000000)", regfile_shadow[27]);
        $display("x28 = %08h (expect 00000010)", regfile_shadow[28]);
        $display("========================================");

        if (regfile_shadow[10] !== 32'h00000000) $display("FAIL: beq skip x10");
        if (regfile_shadow[11] !== 32'h00000002) $display("FAIL: beq target x11");

        if (regfile_shadow[12] !== 32'h00000003) $display("FAIL: bne fall-through x12");
        if (regfile_shadow[13] !== 32'h00000004) $display("FAIL: bne next x13");

        if (regfile_shadow[14] !== 32'h00000000) $display("FAIL: blt skip x14");
        if (regfile_shadow[15] !== 32'h00000006) $display("FAIL: blt target x15");

        if (regfile_shadow[16] !== 32'h00000000) $display("FAIL: bge skip x16");
        if (regfile_shadow[17] !== 32'h00000008) $display("FAIL: bge target x17");

        if (regfile_shadow[18] !== 32'h00000009) $display("FAIL: bltu fall-through x18");
        if (regfile_shadow[19] !== 32'h0000000A) $display("FAIL: bltu next x19");

        if (regfile_shadow[20] !== 32'h00000000) $display("FAIL: bgeu skip x20");
        if (regfile_shadow[21] !== 32'h0000000C) $display("FAIL: bgeu target x21");

        if (regfile_shadow[22] !== 32'h0000005C) $display("FAIL: jal link x22");
        if (regfile_shadow[23] !== 32'h00000000) $display("FAIL: jal skip x23");
        if (regfile_shadow[24] !== 32'h0000000E) $display("FAIL: jal target x24");

        if (regfile_shadow[26] !== 32'h00000068) $display("FAIL: jalr link x26");
        if (regfile_shadow[27] !== 32'h00000000) $display("FAIL: jalr skip x27");
        if (regfile_shadow[28] !== 32'h00000010) $display("FAIL: jalr target x28");

        $finish;
    end

endmodule