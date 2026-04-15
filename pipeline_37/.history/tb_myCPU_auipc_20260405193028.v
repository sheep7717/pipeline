`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU_auipc;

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
    // Dummy RAM
    //========================================================
    reg [31:0] dmem [0:255];
    assign Bus_rdata = dmem[Bus_addr[31:2]];

    always @(posedge cpu_clk) begin
        if (Bus_we) begin
            dmem[Bus_addr[31:2]] <= Bus_wdata;
        end
    end

    //========================================================
    // Shadow register file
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
        cpu_clk = 0;
        forever #5 cpu_clk = ~cpu_clk;
    end

    //========================================================
    // AUIPC 编码函数
    //========================================================
    function [31:0] enc_auipc;
        input [4:0] rd;
        input [19:0] imm20;
        begin
            enc_auipc = {imm20, rd, 7'b0010111};
        end
    endfunction

    function [31:0] enc_nop;
        begin
            enc_nop = 32'h00000013;
        end
    endfunction

    //========================================================
    // Program
    //========================================================
    integer p;
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'h00000013;
            dmem[i] = 0;
        end

        for (i = 0; i < 32; i = i + 1) begin
            regfile_shadow[i] = 0;
        end

        p = 0;

        // PC = 0x0
        // x1 = 0x00001000
        imem[p] = enc_auipc(5'd1, 20'h00001); p = p + 1;

        // PC = 0x4
        // x2 = 0x12345000 + 0x4 = 0x12345004
        imem[p] = enc_auipc(5'd2, 20'h12345); p = p + 1;

        // PC = 0x8
        // x3 = 0xfffff000 + 0x8 = 0xfffff008
        imem[p] = enc_auipc(5'd3, 20'hfffff); p = p + 1;

        // padding
        imem[p] = enc_nop(); p = p + 1;
        imem[p] = enc_nop(); p = p + 1;
    end

    //========================================================
    // Reset & Check
    //========================================================
    initial begin
        cpu_rst = 1;
        #20;
        cpu_rst = 0;

        #200;

        $display("========================================");
        $display("Final register check");

        $display("x1 = %08h (expect 00001000)", regfile_shadow[1]);
        $display("x2 = %08h (expect 12345004)", regfile_shadow[2]);
        $display("x3 = %08h (expect fffff008)", regfile_shadow[3]);

        if (regfile_shadow[1] !== 32'h00001000) $display("FAIL: auipc x1");
        if (regfile_shadow[2] !== 32'h12345004) $display("FAIL: auipc x2");
        if (regfile_shadow[3] !== 32'hFFFFF008) $display("FAIL: auipc x3");

        $display("========================================");

        $finish;
    end

endmodule