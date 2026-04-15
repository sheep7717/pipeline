`timescale 1ns / 1ps
`include "defines.vh"

module tb_myCPU_alu;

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
    // Dummy data memory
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
        cpu_clk = 1'b0;
        forever #5 cpu_clk = ~cpu_clk;
    end

    //========================================================
    // Encode functions
    //========================================================
    function [31:0] enc_addi;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_addi = {imm[11:0], rs1, 3'b000, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_slti;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_slti = {imm[11:0], rs1, 3'b010, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_sltiu;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_sltiu = {imm[11:0], rs1, 3'b011, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_xori;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_xori = {imm[11:0], rs1, 3'b100, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_ori;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_ori = {imm[11:0], rs1, 3'b110, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_andi;
        input [4:0] rd;
        input [4:0] rs1;
        input integer imm;
        begin
            enc_andi = {imm[11:0], rs1, 3'b111, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_slli;
        input [4:0] rd;
        input [4:0] rs1;
        input [4:0] shamt;
        begin
            enc_slli = {7'b0000000, shamt, rs1, 3'b001, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_srli;
        input [4:0] rd;
        input [4:0] rs1;
        input [4:0] shamt;
        begin
            enc_srli = {7'b0000000, shamt, rs1, 3'b101, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_srai;
        input [4:0] rd;
        input [4:0] rs1;
        input [4:0] shamt;
        begin
            enc_srai = {7'b0100000, shamt, rs1, 3'b101, rd, 7'b0010011};
        end
    endfunction

    function [31:0] enc_rtype;
        input [6:0] funct7;
        input [4:0] rs2;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        begin
            enc_rtype = {funct7, rs2, rs1, funct3, rd, 7'b0110011};
        end
    endfunction

    function [31:0] enc_nop;
        begin
            enc_nop = 32'h00000013;
        end
    endfunction

    // R-type shortcuts
    function [31:0] enc_add;
        input [4:0] rd, rs1, rs2;
        begin
            enc_add = enc_rtype(7'b0000000, rs2, rs1, 3'b000, rd);
        end
    endfunction

    function [31:0] enc_sub;
        input [4:0] rd, rs1, rs2;
        begin
            enc_sub = enc_rtype(7'b0100000, rs2, rs1, 3'b000, rd);
        end
    endfunction

    function [31:0] enc_sll;
        input [4:0] rd, rs1, rs2;
        begin
            enc_sll = enc_rtype(7'b0000000, rs2, rs1, 3'b001, rd);
        end
    endfunction

    function [31:0] enc_slt;
        input [4:0] rd, rs1, rs2;
        begin
            enc_slt = enc_rtype(7'b0000000, rs2, rs1, 3'b010, rd);
        end
    endfunction

    function [31:0] enc_sltu;
        input [4:0] rd, rs1, rs2;
        begin
            enc_sltu = enc_rtype(7'b0000000, rs2, rs1, 3'b011, rd);
        end
    endfunction

    function [31:0] enc_xor;
        input [4:0] rd, rs1, rs2;
        begin
            enc_xor = enc_rtype(7'b0000000, rs2, rs1, 3'b100, rd);
        end
    endfunction

    function [31:0] enc_srl;
        input [4:0] rd, rs1, rs2;
        begin
            enc_srl = enc_rtype(7'b0000000, rs2, rs1, 3'b101, rd);
        end
    endfunction

    function [31:0] enc_sra;
        input [4:0] rd, rs1, rs2;
        begin
            enc_sra = enc_rtype(7'b0100000, rs2, rs1, 3'b101, rd);
        end
    endfunction

    function [31:0] enc_or;
        input [4:0] rd, rs1, rs2;
        begin
            enc_or = enc_rtype(7'b0000000, rs2, rs1, 3'b110, rd);
        end
    endfunction

    function [31:0] enc_and;
        input [4:0] rd, rs1, rs2;
        begin
            enc_and = enc_rtype(7'b0000000, rs2, rs1, 3'b111, rd);
        end
    endfunction

    //========================================================
    // Program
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

        // base registers
        // x1 = 5
        // x2 = 3
        // x3 = -1
        // x4 = 0x80000000
        // x5 = 1
        imem[p] = enc_addi(5'd1, 5'd0, 5);         p = p + 1;
        imem[p] = enc_addi(5'd2, 5'd0, 3);         p = p + 1;
        imem[p] = enc_addi(5'd3, 5'd0, -1);        p = p + 1;
        imem[p] = {20'h80000, 5'd4, 7'b0110111};   p = p + 1; // lui x4,0x80000
        imem[p] = enc_addi(5'd5, 5'd0, 1);         p = p + 1;

        // R-type
        imem[p] = enc_add (5'd10, 5'd1, 5'd2);     p = p + 1; // 5+3=8
        imem[p] = enc_sub (5'd11, 5'd1, 5'd2);     p = p + 1; // 5-3=2
        imem[p] = enc_slt (5'd12, 5'd3, 5'd5);     p = p + 1; // -1 < 1 => 1
        imem[p] = enc_sltu(5'd13, 5'd3, 5'd5);     p = p + 1; // 0xffffffff < 1 => 0
        imem[p] = enc_sll (5'd14, 5'd5, 5'd2);     p = p + 1; // 1<<3 = 8
        imem[p] = enc_srl (5'd15, 5'd3, 5'd5);     p = p + 1; // 0xffffffff >>1 = 0x7fffffff
        imem[p] = enc_sra (5'd16, 5'd3, 5'd5);     p = p + 1; // arithmetic >>1 = 0xffffffff
        imem[p] = enc_and (5'd17, 5'd1, 5'd2);     p = p + 1; // 5&3=1
        imem[p] = enc_or  (5'd18, 5'd1, 5'd2);     p = p + 1; // 5|3=7
        imem[p] = enc_xor (5'd19, 5'd1, 5'd2);     p = p + 1; // 5^3=6

        // I-type
        imem[p] = enc_addi (5'd20, 5'd1, -2);      p = p + 1; // 5-2=3
        imem[p] = enc_slti (5'd21, 5'd3, 0);       p = p + 1; // -1 < 0 => 1
        imem[p] = enc_sltiu(5'd22, 5'd3, 1);       p = p + 1; // 0xffffffff < 1 => 0
        imem[p] = enc_xori (5'd23, 5'd1, 6);       p = p + 1; // 5^6=3
        imem[p] = enc_ori  (5'd24, 5'd1, 2);       p = p + 1; // 5|2=7
        imem[p] = enc_andi (5'd25, 5'd1, 6);       p = p + 1; // 5&6=4
        imem[p] = enc_slli (5'd26, 5'd5, 4);       p = p + 1; // 1<<4=16
        imem[p] = enc_srli (5'd27, 5'd3, 4);       p = p + 1; // 0xffffffff >>4 = 0x0fffffff
        imem[p] = enc_srai (5'd28, 5'd3, 4);       p = p + 1; // 0xffffffff >>>4 = 0xffffffff

        // extra signed edge case
        // x29 = x4 >>> 31 = 1 if logical? no, for arithmetic should 0xffffffff
        imem[p] = enc_srai (5'd29, 5'd4, 31);      p = p + 1;

        // ending nops
        imem[p] = enc_nop(); p = p + 1;
        imem[p] = enc_nop(); p = p + 1;
        imem[p] = enc_nop(); p = p + 1;
    end

    //========================================================
    // Reset / finish
    //========================================================
    initial begin
        cpu_rst = 1'b1;
        #20;
        cpu_rst = 1'b0;

        #650;

        $display("========================================");
        $display("Final register check");
        $display("x10 = %08h (expect 00000008)", regfile_shadow[10]);
        $display("x11 = %08h (expect 00000002)", regfile_shadow[11]);
        $display("x12 = %08h (expect 00000001)", regfile_shadow[12]);
        $display("x13 = %08h (expect 00000000)", regfile_shadow[13]);
        $display("x14 = %08h (expect 00000008)", regfile_shadow[14]);
        $display("x15 = %08h (expect 7fffffff)", regfile_shadow[15]);
        $display("x16 = %08h (expect ffffffff)", regfile_shadow[16]);
        $display("x17 = %08h (expect 00000001)", regfile_shadow[17]);
        $display("x18 = %08h (expect 00000007)", regfile_shadow[18]);
        $display("x19 = %08h (expect 00000006)", regfile_shadow[19]);
        $display("x20 = %08h (expect 00000003)", regfile_shadow[20]);
        $display("x21 = %08h (expect 00000001)", regfile_shadow[21]);
        $display("x22 = %08h (expect 00000000)", regfile_shadow[22]);
        $display("x23 = %08h (expect 00000003)", regfile_shadow[23]);
        $display("x24 = %08h (expect 00000007)", regfile_shadow[24]);
        $display("x25 = %08h (expect 00000004)", regfile_shadow[25]);
        $display("x26 = %08h (expect 00000010)", regfile_shadow[26]);
        $display("x27 = %08h (expect 0fffffff)", regfile_shadow[27]);
        $display("x28 = %08h (expect ffffffff)", regfile_shadow[28]);
        $display("x29 = %08h (expect ffffffff)", regfile_shadow[29]);
        $display("========================================");

        if (regfile_shadow[10] !== 32'h00000008) $display("FAIL: add");
        if (regfile_shadow[11] !== 32'h00000002) $display("FAIL: sub");
        if (regfile_shadow[12] !== 32'h00000001) $display("FAIL: slt");
        if (regfile_shadow[13] !== 32'h00000000) $display("FAIL: sltu");
        if (regfile_shadow[14] !== 32'h00000008) $display("FAIL: sll");
        if (regfile_shadow[15] !== 32'h7FFFFFFF) $display("FAIL: srl");
        if (regfile_shadow[16] !== 32'hFFFFFFFF) $display("FAIL: sra");
        if (regfile_shadow[17] !== 32'h00000001) $display("FAIL: and");
        if (regfile_shadow[18] !== 32'h00000007) $display("FAIL: or");
        if (regfile_shadow[19] !== 32'h00000006) $display("FAIL: xor");
        if (regfile_shadow[20] !== 32'h00000003) $display("FAIL: addi");
        if (regfile_shadow[21] !== 32'h00000001) $display("FAIL: slti");
        if (regfile_shadow[22] !== 32'h00000000) $display("FAIL: sltiu");
        if (regfile_shadow[23] !== 32'h00000003) $display("FAIL: xori");
        if (regfile_shadow[24] !== 32'h00000007) $display("FAIL: ori");
        if (regfile_shadow[25] !== 32'h00000004) $display("FAIL: andi");
        if (regfile_shadow[26] !== 32'h00000010) $display("FAIL: slli");
        if (regfile_shadow[27] !== 32'h0FFFFFFF) $display("FAIL: srli");
        if (regfile_shadow[28] !== 32'hFFFFFFFF) $display("FAIL: srai");
        if (regfile_shadow[29] !== 32'hFFFFFFFF) $display("FAIL: srai edge");

        $finish;
    end

endmodule