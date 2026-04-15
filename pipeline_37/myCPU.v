/*
2026.4.6下午
上版本的问题：
1.缺顶层reset控制
（各个模块都有reset保护了，但是在关键点还是需要reset，保证整个cpu的正常运转）
    缺：flushreq_from_ex,flushreq_from_id,NPC_npc,NPC输入,stallreq,IF_ID flush,wb_rf_we_i,Bus_we,Bus_addr,Bus_wdata
    建议对debug_wb_have_inst加reset保护
2.ID_EX flush逻辑错误
    -> 改.flush (safe_stallreq | safe_flushreq_from_ex)为.flush (safe_flush)
*/

//"关键点"-改变系统行动轨迹
/*
1.pc控制路径（下一条指令去哪）：
    npc_op,branch的条件(ex_alu_f_o),rs1/imm,NPC输出
2.pipeline控制信号（流水线是否行进/清空）：
    stallreq,flushreq
3.写使能类信号（改变系统状态）：
    rf_we,ram_we,Bus_we
4.对外输出/debug信号（被外部系统或测评使用）：
    debug_wb_*,inst_addr,Bus_*
*/

`timescale 1ns / 1ps

`include "defines.vh"

module myCPU (
    input  wire         cpu_rst,
    input  wire         cpu_clk,

    // Interface to IROM
`ifdef RUN_TRACE
    output wire [15:0]  inst_addr,
`else
    output wire [13:0]  inst_addr,
`endif
    input  wire [31:0]  inst,
    
    // Interface to Bridge
    output wire [31:0]  Bus_addr,
    input  wire [31:0]  Bus_rdata,
    output wire         Bus_we,
    output wire [31:0]  Bus_wdata

`ifdef RUN_TRACE
    ,// Debug Interface
    output wire         debug_wb_have_inst,
    output wire [31:0]  debug_wb_pc,
    output              debug_wb_ena,
    output wire [ 4:0]  debug_wb_reg,
    output wire [31:0]  debug_wb_value
`endif
);

    // npc to pc
    wire [`InstBus] NPC_npc;

    // pc to irom/npc
    wire [`InstBus] PC_pc;
    
    // if to if/id
    wire [`RegBus]  if_pc4_o;
    wire [`InstBus] if_inst_o = inst;

    // if/id to id
    wire [`RegBus]  id_pc4_i;
    wire [`InstBus] id_inst_i;

    // ID outputs
    wire [`NPC_OP_WIDTH]  id_npc_op_o;
    wire                  id_rf_we_o;
    wire [`RF_WSEL_WIDTH] id_rf_wsel_o; 
    wire [`ALU_OP_WIDTH]  id_alu_op_o; 
    wire                  id_alua_sel_o;//新增
    wire                  id_alub_sel_o; 
    wire                  id_ram_we_o;
    wire [`DMEM_OP_WIDTH] id_dmem_op_o;//新增3.0
    wire [`RegBus]        id_rs1_o; 
    wire [`RegBus]        id_rs2_o; 
    wire [`RegBus]        id_imm_o;
    wire [`RegAddrBus]    id_rR1_o;
    wire [`RegAddrBus]    id_rR2_o;
    wire [`RegAddrBus]    id_rd_o; 
    wire [`RegBus]        id_pc4_o; 
    wire                  id_have_inst_o;

    // id/ex to ex
    wire [`NPC_OP_WIDTH]  ex_npc_op_i;
    wire                  ex_rf_we_i;
    wire [`RF_WSEL_WIDTH] ex_rf_wsel_i; 
    wire [`ALU_OP_WIDTH]  ex_alu_op_i; 
    wire                  ex_alua_sel_i;//新增
    wire                  ex_alub_sel_i; 
    wire                  ex_ram_we_i;
    wire [`DMEM_OP_WIDTH] ex_dmem_op_i;//新增3.0
    wire [`RegBus]        ex_rs1_i; 
    wire [`RegBus]        ex_rs2_i; 
    wire [`RegBus]        ex_imm_i;
    wire [`RegBus]        ex_pc4_i; 
    wire [`RegAddrBus]    ex_wR_i;
    wire                  ex_have_inst_i;

    // ex to ex/mem 
    wire [`NPC_OP_WIDTH]  ex_npc_op_o;
    wire                  ex_rf_we_o;
    wire [`RF_WSEL_WIDTH] ex_rf_wsel_o; 
    wire                  ex_ram_we_o;
    wire [`DMEM_OP_WIDTH] ex_dmem_op_o;//新增3.0
    wire [`RegBus]        ex_imm_o;
    wire [`RegBus]        ex_pc4_o; 
    wire [`RegAddrBus]    ex_wR_o;
    wire [`RegBus]        ex_alu_c_o; 
    wire                  ex_alu_f_o; 
    wire [`RegBus]        ex_rs1_o;
    wire [`RegBus]        ex_rs2_o;
    wire                  ex_have_inst_o;

    // ex/mem to mem
    wire                  mem_rf_we_i;
    wire [`RF_WSEL_WIDTH] mem_rf_wsel_i; 
    wire                  mem_ram_we_i;
    wire [`DMEM_OP_WIDTH] mem_dmem_op;//新增
    wire [`RegBus]        mem_imm_i;
    wire [`RegBus]        mem_pc4_i; 
    wire [`RegAddrBus]    mem_wR_i;
    wire [`RegBus]        mem_alu_c_i; 
    wire [`RegBus]        mem_rs2_i;
    wire                  mem_have_inst_i;

    // mem to mem/wb
    wire                  mem_rf_we_o;
    wire [`RF_WSEL_WIDTH] mem_rf_wsel_o; 
    wire [`RegBus]        mem_imm_o;
    wire [`RegBus]        mem_pc4_o; 
    wire [`RegAddrBus]    mem_wR_o;
    wire [`RegBus]        mem_alu_c_o; 
    wire                  mem_have_inst_o;
    wire [`RegBus]        mem_dram_rdo;//新增3.0
    wire [`RegBus]        mem_dram_rdata;//新增3.0
    wire [`RegBus]        mem_store_wdata;//新增3.0

    // mem/wb to regfile
    wire                  wb_rf_we_i;
    wire [`RF_WSEL_WIDTH] wb_rf_wsel_i; 
    wire [`RegBus]        wb_imm_i;
    wire [`RegBus]        wb_pc4_i; 
    wire [`RegAddrBus]    wb_wR_i;
    wire [`RegBus]        wb_alu_c_i; 
    wire [`RegBus]        wb_dram_rdo_i;
    wire                  wb_have_inst_i;
    //对wb_rf_we_i的reset保护
    wire safe_wb_rf_we_i = cpu_rst ? 1'b0 : wb_rf_we_i;

    // debug
    wire [`RegBus] RF_wD;

    // forward
    wire [`RegBus] ex_wD;
    wire [`RegBus] mem_wD;
    wire ex_is_load;

    // stall
    wire stallreq;
    //stallreq的reset保护
    wire safe_stallreq = cpu_rst ? 1'b0 : stallreq;
    
    // flush
    wire flushreq_from_id;
    wire flushreq_from_ex;
    
    assign flushreq_from_ex =
        ((ex_npc_op_o == `NPC_BR) && ex_alu_f_o) ||
        (ex_npc_op_o == `NPC_JAL) ||
        (ex_npc_op_o == `NPC_JALR);
    //flushreq_from_ex的reset保护
    wire safe_flushreq_from_ex = cpu_rst ? 1'b0 : flushreq_from_ex;
    //flushreq_from_id的reset保护
    wire safe_flushreq_from_id = cpu_rst ? 1'b0 : flushreq_from_id;
    //对IF_ID flush的reset保护
    wire safe_flush = cpu_rst ? 1'b1 :(safe_flushreq_from_id | safe_flushreq_from_ex);
    

    // npc
    wire [`InstBus]       pc_i;
    wire [`NPC_OP_WIDTH]  npc_op_i;
    wire [`RegBus]        rs1_i;
    wire [`RegBus]        imm_i;
    //npc的reset保护
    wire [`InstBus]       safe_pc_i     = cpu_rst ? 32'b0 : pc_i;
    wire [`NPC_OP_WIDTH]  safe_npc_op_i = cpu_rst ? `NPC_PC4 : npc_op_i;
    wire [`RegBus]        safe_rs1_i    = cpu_rst ? 32'b0 : rs1_i;
    wire [`RegBus]        safe_imm_i    = cpu_rst ? 32'b0 : imm_i;
    
    wire [`InstBus] safe_NPC_npc = cpu_rst ? 32'b0 : NPC_npc;
    
    PC U_PC (
        .rst        (cpu_rst),
        .clk        (cpu_clk),
        .stall      (safe_stallreq), 
        .din        (safe_NPC_npc),
        .pc         (PC_pc)
    );

    assign inst_addr = PC_pc[15:2];

    flush_mux u_flush_mux (
        .rst                (cpu_rst), 
        .flushreq_from_id   (safe_flushreq_from_id), 
        .flushreq_from_ex   (safe_flushreq_from_ex), 

        .if_pc              (PC_pc),

        .id_pc              (id_pc4_o - 4), 
        .id_npc_op          (id_npc_op_o), 
        .id_rs1             (id_rs1_o), 
        .id_offset          (id_imm_o), 

        .ex_pc              (ex_pc4_o - 4), 
        .ex_npc_op          (ex_npc_op_o), 
        .ex_rs1             (ex_rs1_o), 
        .ex_offset          (ex_imm_o), 

        .pc                 (safe_pc_i), 
        .npc_op             (safe_npc_op_i), 
        .rs1                (safe_rs1_i), 
        .offset             (safe_imm_i) 
    );

    NPC U_NPC (
        .PC         (safe_pc_i),
        .rs1        (safe_rs1_i), 
        .offset     (safe_imm_i), 
        .br         (ex_alu_f_o), 
        .npc_op     (safe_npc_op_i),
        .npc        (NPC_npc),
        .PC4        (if_pc4_o)
    );

    IF_ID u_IF_ID (
        .clk        (cpu_clk),
        .rst        (cpu_rst),
        .stall      (safe_stallreq), 
        .flush      (safe_flush),

        .if_inst    (if_inst_o), 
        .if_pc4     (if_pc4_o),

        .id_inst    (id_inst_i),
        .id_pc4     (id_pc4_i)
    );

    wD_mux u_wD_mux1 (
        .rf_wsel    (wb_rf_wsel_i), 
        .alu_c      (wb_alu_c_i), 
        .dram_rdo   (wb_dram_rdo_i), 
        .pc4        (wb_pc4_i), 
        .imm        (wb_imm_i),
        .wD         (RF_wD)
    );

    ID U_ID (
        .clk        (cpu_clk),
        .rst        (cpu_rst),

        .id_inst    (id_inst_i),
        .id_pc4     (id_pc4_i),

        // WB
        .wb_rf_we   (safe_wb_rf_we_i),
        .wb_wR      (wb_wR_i),
        .wb_wD      (RF_wD),

        // EX forwarding
        .ex_rf_we   (ex_rf_we_o),
        .ex_wR      (ex_wR_o),
        .ex_wD      (ex_wD),
        .ex_is_load (ex_is_load),

        // MEM forwarding
        .mem_rf_we  (mem_rf_we_o),
        .mem_wR     (mem_wR_o),
        .mem_wD     (mem_wD),

        // 控制信号
        .npc_op     (id_npc_op_o),
        .rf_we      (id_rf_we_o),
        .rf_wsel    (id_rf_wsel_o),
        .sext_op    (),                 
        .alu_op     (id_alu_op_o),
        .alua_sel   (id_alua_sel_o),//新增
        .alub_sel   (id_alub_sel_o),
        .ram_we     (id_ram_we_o),
        .dmem_op    (id_dmem_op_o),//新增3.0

        // 数据
        .rD1        (id_rs1_o),
        .rD2        (id_rs2_o),
        .ext        (id_imm_o),

        // 寄存器号
        .rs1        (id_rR1_o),
        .rs2        (id_rR2_o),
        .rd         (id_rd_o),

        .id_pc4_o   (id_pc4_o),

        .have_inst  (id_have_inst_o),
        .stallreq   (stallreq),
        .flushreq   (flushreq_from_id)
    );

    ID_EX u_ID_EX (
        .clk        (cpu_clk),
        .rst        (cpu_rst),
        .flush      (safe_flush), 

        .id_npc_op  (id_npc_op_o), 
        .id_rf_we   (id_rf_we_o), 
        .id_rf_wsel (id_rf_wsel_o), 
        .id_alu_op  (id_alu_op_o), 
        .id_alua_sel (id_alua_sel_o),//新增
        .id_alub_sel(id_alub_sel_o), 
        .id_ram_we  (id_ram_we_o), 
        .id_dmem_op (id_dmem_op_o),//新增3.0
        .id_rs1     (id_rs1_o), 
        .id_rs2     (id_rs2_o), 
        .id_wR      (id_rd_o), 
        .id_imm     (id_imm_o), 
        .id_pc4     (id_pc4_o), 
        .id_have_inst(id_have_inst_o),

        .ex_npc_op  (ex_npc_op_i), 
        .ex_rf_we   (ex_rf_we_i), 
        .ex_rf_wsel (ex_rf_wsel_i), 
        .ex_alu_op  (ex_alu_op_i), 
        .ex_alua_sel (ex_alua_sel_i),//新增
        .ex_alub_sel(ex_alub_sel_i), 
        .ex_ram_we  (ex_ram_we_i), 
        .ex_dmem_op (ex_dmem_op_i),//新增3.0
        .ex_rs1     (ex_rs1_i), 
        .ex_rs2     (ex_rs2_i), 
        .ex_wR      (ex_wR_i), 
        .ex_imm     (ex_imm_i), 
        .ex_pc4     (ex_pc4_i), 
        .ex_have_inst(ex_have_inst_i)
    );

    assign ex_is_load = (ex_rf_wsel_i == `WB_DRAM);

    ALU U_ALU (
        .alu_op     (ex_alu_op_i),
        .alua_sel   (ex_alua_sel_i),//新增
        .alub_sel   (ex_alub_sel_i), 
        .A          (ex_rs1_i),
        .rs2        (ex_rs2_i), 
        .imm        (ex_imm_i),
        .pc_i       (ex_pc4_i - 32'd4),//新增
        .C          (ex_alu_c_o),
        .f          (ex_alu_f_o),

        .npc_op_i   (ex_npc_op_i), 
        .rf_we_i    (ex_rf_we_i), 
        .rf_wsel_i  (ex_rf_wsel_i), 
        .rf_ram_we_i(ex_ram_we_i), 
        .dmem_op_i  (ex_dmem_op_i),//新增3.0
        .wR_i       (ex_wR_i), 
        .pc4_i      (ex_pc4_i),
        .have_inst_i(ex_have_inst_i), 

        .npc_op_o   (ex_npc_op_o), 
        .rf_we_o    (ex_rf_we_o), 
        .rf_wsel_o  (ex_rf_wsel_o), 
        .rf_ram_we_o(ex_ram_we_o), 
        .dmem_op_o  (ex_dmem_op_o),//新增3.0
        .wR_o       (ex_wR_o), 
        .pc4_o      (ex_pc4_o),
        .imm_o      (ex_imm_o),
        .rs1_o      (ex_rs1_o), 
        .rs2_o      (ex_rs2_o), 
        .have_inst_o(ex_have_inst_o)
    );

    wD_mux u_wD_mux2 (
        .rf_wsel    (ex_rf_wsel_o), 
        .alu_c      (ex_alu_c_o), 
        .dram_rdo   (), 
        .pc4        (ex_pc4_o), 
        .imm        (ex_imm_o),
        .wD         (ex_wD)
    );

    EX_MEM u_EM_MEM (
        .clk        (cpu_clk),
        .rst        (cpu_rst), 

        .ex_alu_c   (ex_alu_c_o), 
        .ex_rf_we   (ex_rf_we_o),
        .ex_rf_wsel (ex_rf_wsel_o), 
        .ex_imm     (ex_imm_o),
        .ex_pc4     (ex_pc4_o),
        .ex_wR      (ex_wR_o), 
        .ex_ram_we  (ex_ram_we_o),
        .ex_dmem_op (ex_dmem_op_o),//新增3.0
        .ex_rs2     (ex_rs2_o),
        .ex_have_inst(ex_have_inst_o), 

        .mem_alu_c   (mem_alu_c_i), 
        .mem_rf_we   (mem_rf_we_i),
        .mem_rf_wsel (mem_rf_wsel_i), 
        .mem_imm     (mem_imm_i),
        .mem_pc4     (mem_pc4_i), 
        .mem_wR      (mem_wR_i),
        .mem_ram_we  (mem_ram_we_i), 
        .mem_dmem_op (mem_dmem_op),//新增3.0
        .mem_rs2     (mem_rs2_i), 
        .mem_have_inst(mem_have_inst_i)
    );


    /*assign Bus_we    = mem_ram_we_i;
    assign Bus_addr  = mem_alu_c_i;
    assign Bus_wdata = mem_rs2_i;*/
    //对Bus_we,Bus_addr的reset保护
    assign Bus_we         = cpu_rst ? 1'b0 : mem_ram_we_i;
    assign Bus_addr       = cpu_rst ? 32'b0 : mem_alu_c_i;
    assign mem_dram_rdata = Bus_rdata;

    assign mem_store_wdata =
            (mem_dmem_op == `DMEM_SB) ?
            ((mem_alu_c_i[1:0] == 2'b00) ? {mem_dram_rdata[31:8],  mem_rs2_i[7:0]} :
            (mem_alu_c_i[1:0] == 2'b01) ? {mem_dram_rdata[31:16], mem_rs2_i[7:0], mem_dram_rdata[7:0]} :
            (mem_alu_c_i[1:0] == 2'b10) ? {mem_dram_rdata[31:24], mem_rs2_i[7:0], mem_dram_rdata[15:0]} :
                                           {mem_rs2_i[7:0], mem_dram_rdata[23:0]}) :
        (mem_dmem_op == `DMEM_SH) ?
            (mem_alu_c_i[1] ? {mem_rs2_i[15:0], mem_dram_rdata[15:0]} :
                              {mem_dram_rdata[31:16], mem_rs2_i[15:0]}) :
        mem_rs2_i;

    //对Bus_wdata的reset保护
    assign Bus_wdata = cpu_rst ? 32'b0 : mem_store_wdata;

    MEM u_MEM (
        .imm_i       (mem_imm_i), 
        .pc4_i       (mem_pc4_i), 
        .alu_c_i     (mem_alu_c_i), 
        .rf_we_i     (mem_rf_we_i), 
        .rf_wsel_i   (mem_rf_wsel_i), 
        .wR_i        (mem_wR_i),  
        .have_inst_i (mem_have_inst_i),

        .imm_o       (mem_imm_o), 
        .pc4_o       (mem_pc4_o), 
        .alu_c_o     (mem_alu_c_o), 
        .rf_we_o     (mem_rf_we_o), 
        .rf_wsel_o   (mem_rf_wsel_o), 
        .wR_o        (mem_wR_o),
        .have_inst_o (mem_have_inst_o),
        //新增2.0up
        .dram_rdata_i (mem_dram_rdata),
        .dmem_op_i    (mem_dmem_op),
        .dram_rdo_o   (mem_dram_rdo)
        //新增2.0down
    );

    wD_mux u_wD_mux3 (
        .rf_wsel    (mem_rf_wsel_o), 
        .alu_c      (mem_alu_c_o), 
        //.dram_rdo   (Bus_rdata), 
        .dram_rdo   (mem_dram_rdo), //新增3.0
        .pc4        (mem_pc4_o), 
        .imm        (mem_imm_o),
        .wD         (mem_wD)
    );

    MEM_WB u_MEM_WB (
        .clk          (cpu_clk),
        .rst          (cpu_rst),

        .mem_imm      (mem_imm_o), 
        //.mem_dram_rdo (Bus_rdata), 
        .mem_dram_rdo (mem_dram_rdo),//新增3.0 
        .mem_pc4      (mem_pc4_o), 
        .mem_alu_c    (mem_alu_c_o), 
        .mem_rf_we    (mem_rf_we_o),
        .mem_rf_wsel  (mem_rf_wsel_o), 
        .mem_wR       (mem_wR_o), 
        .mem_have_inst(mem_have_inst_o), 

        .wb_imm       (wb_imm_i), 
        .wb_dram_rdo  (wb_dram_rdo_i), 
        .wb_pc4       (wb_pc4_i), 
        .wb_alu_c     (wb_alu_c_i), 
        .wb_rf_we     (wb_rf_we_i),
        .wb_rf_wsel   (wb_rf_wsel_i), 
        .wb_wR        (wb_wR_i), 
        .wb_have_inst (wb_have_inst_i)
    );

`ifdef RUN_TRACE
    assign debug_wb_have_inst = cpu_rst ? 1'b0 : wb_have_inst_i;
    assign debug_wb_pc        = debug_wb_have_inst ? wb_pc4_i - 4 : 32'b0;
    assign debug_wb_ena       = debug_wb_have_inst ? safe_wb_rf_we_i : 1'b0;
    assign debug_wb_reg       = debug_wb_have_inst ? (debug_wb_ena ? wb_wR_i : 5'b0) : 5'b0;
    assign debug_wb_value     = debug_wb_have_inst ? (debug_wb_ena ? RF_wD : 32'b0) : 32'b0;
`endif

endmodule