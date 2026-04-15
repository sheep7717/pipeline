`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [`ALU_OP_WIDTH]  alu_op,
    input  wire                  alua_sel,
    input  wire                  alub_sel,
    input  wire [`RegBus]        A,
    input  wire [`RegBus]        rs2,
    input  wire [`RegBus]        imm,
    input  wire [`RegBus]        pc_i,
    output reg  [`RegBus]        C,
    output reg                   f,

    input  wire [`NPC_OP_WIDTH]  npc_op_i,
    input  wire                  rf_we_i,
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i,
    input  wire                  rf_ram_we_i,
    input  wire [`DMEM_OP_WIDTH] dmem_op_i,
    input  wire [`RegAddrBus]    wR_i,
    input  wire [`RegBus]        pc4_i,
    input  wire                  have_inst_i,

    output wire [`NPC_OP_WIDTH]  npc_op_o,
    output wire                  rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire                  rf_ram_we_o,
    output wire [`DMEM_OP_WIDTH] dmem_op_o,
    output wire [`RegAddrBus]    wR_o,
    output wire [`RegBus]        pc4_o,
    output wire [`RegBus]        imm_o,
    output wire [`RegBus]        rs1_o,
    output wire [`RegBus]        rs2_o,
    output wire                  have_inst_o
);

    assign npc_op_o     = npc_op_i;
    assign rf_we_o      = rf_we_i;
    assign rf_wsel_o    = rf_wsel_i;
    assign rf_ram_we_o  = rf_ram_we_i;
    assign dmem_op_o    = dmem_op_i;
    assign wR_o         = wR_i;
    assign pc4_o        = pc4_i;
    assign imm_o        = imm;
    assign have_inst_o  = have_inst_i;

    wire [`RegBus] alu_a;
    wire [`RegBus] B;
    wire [4:0] shamt;

    assign alu_a = alua_sel ? pc_i : A;
    assign B     = alub_sel ? imm : rs2;
    assign shamt = B[4:0];

    assign rs1_o = alu_a;
    assign rs2_o = rs2;

    always @(*) begin
        case (alu_op)
            `ALU_ADD: begin
                C = alu_a + B;
                f = 1'b0;
            end

            `ALU_SUB: begin
                C = alu_a + (~B) + 1'b1;
                f = 1'b0;
            end

            `ALU_AND: begin
                C = alu_a & B;
                f = 1'b0;
            end

            `ALU_OR: begin
                C = alu_a | B;
                f = 1'b0;
            end

            `ALU_XOR: begin
                C = alu_a ^ B;
                f = 1'b0;
            end

            `ALU_SLL: begin
                C = alu_a << shamt;
                f = 1'b0;
            end

            `ALU_SRL: begin
                C = alu_a >> shamt;
                f = 1'b0;
            end

            `ALU_SRA: begin
                C = $signed(alu_a) >>> shamt;
                f = 1'b0;
            end

            `ALU_SLT: begin
                C = ($signed(alu_a) < $signed(B)) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_SLTU: begin
                C = (alu_a < B) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_BEQ: begin
                C = 32'b0;
                f = (alu_a == B);
            end

            `ALU_BNE: begin
                C = 32'b0;
                f = (alu_a != B);
            end

            `ALU_BLT: begin
                C = alu_a + (~B) + 1'b1;
                f = C[31];
            end

            `ALU_BGE: begin
                C = alu_a + (~B) + 1'b1;
                f = ~C[31];
            end

            `ALU_BLTU: begin
                C = 32'b0;
                f = (alu_a < B);
            end

            `ALU_BGEU: begin
                C = 32'b0;
                f = (alu_a >= B);
            end

            default: begin
                C = 32'b0;
                f = 1'b0;
            end
        endcase
    end

endmodule
/*新增3.0`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [`ALU_OP_WIDTH] alu_op,
    input  wire alua_sel,
    input  wire alub_sel,
    input  wire [`RegBus] A,
    input  wire [`RegBus] rs2,
    input  wire [`RegBus] imm,
    input  wire [`RegBus] pc_i,
    output reg  [`RegBus] C,
    output reg  f,

    input  wire [`NPC_OP_WIDTH] npc_op_i,
    input  wire rf_we_i,
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i,
    input  wire rf_ram_we_i,
    input  wire [`RegAddrBus] wR_i,
    input  wire [`RegBus] pc4_i,
    input  wire have_inst_i,

    output wire [`NPC_OP_WIDTH] npc_op_o,
    output wire rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire rf_ram_we_o,
    output wire [`RegAddrBus] wR_o,
    output wire [`RegBus] pc4_o,
    output wire [`RegBus] imm_o,
    output wire [`RegBus] rs1_o,
    output wire [`RegBus] rs2_o,
    output wire have_inst_o
);

    assign npc_op_o = npc_op_i;
    assign rf_we_o = rf_we_i;
    assign rf_wsel_o = rf_wsel_i;
    assign rf_ram_we_o = rf_ram_we_i;
    assign wR_o = wR_i;
    assign pc4_o = pc4_i;
    assign imm_o = imm;
    assign have_inst_o = have_inst_i;

    wire [`RegBus] alu_a;
    wire [`RegBus] B;
    wire [4:0] shamt;

    assign alu_a = alua_sel ? pc_i : A;
    assign B = alub_sel ? imm : rs2;
    assign shamt = B[4:0];

    assign rs1_o = alu_a;
    assign rs2_o = rs2;

    always @(*) begin
        case (alu_op)
            `ALU_ADD: begin
                C = alu_a + B;
                f = 1'b0;
            end

            `ALU_SUB: begin
                C = alu_a + (~B) + 1'b1;
                f = 1'b0;
            end

            `ALU_AND: begin
                C = alu_a & B;
                f = 1'b0;
            end

            `ALU_OR: begin
                C = alu_a | B;
                f = 1'b0;
            end

            `ALU_XOR: begin
                C = alu_a ^ B;
                f = 1'b0;
            end

            `ALU_SLL: begin
                C = alu_a << shamt;
                f = 1'b0;
            end

            `ALU_SRL: begin
                C = alu_a >> shamt;
                f = 1'b0;
            end

            `ALU_SRA: begin
                C = $signed(alu_a) >>> shamt;
                f = 1'b0;
            end

            `ALU_SLT: begin
                C = ($signed(alu_a) < $signed(B)) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_SLTU: begin
                C = (alu_a < B) ? 32'b1 : 32'b0;
                f = 1'b0;
            end

            `ALU_BEQ: begin
                C = 32'b0;
                f = (alu_a == B) ? 1'b1 : 1'b0;
            end

            `ALU_BNE: begin
                C = 32'b0;
                f = (alu_a != B) ? 1'b1 : 1'b0;
            end

            `ALU_BLT: begin
                C = alu_a + (~B) + 1'b1;
                f = C[31] ? 1'b1 : 1'b0;
            end

            `ALU_BGE: begin
                C = alu_a + (~B) + 1'b1;
                f = C[31] ? 1'b0 : 1'b1;
            end

            `ALU_BLTU: begin
                C = 32'b0;
                f = (alu_a < B);
            end

            `ALU_BGEU: begin
                C = 32'b0;
                f = (alu_a >= B);
            end

            default: begin
                C = 32'b0;
                f = 1'b0;
            end
        endcase
    end

endmodule
*/
/*`timescale 1ns / 1ps
`include "defines.vh"

module ALU(
    input  wire [`ALU_OP_WIDTH] alu_op,      // 实际位宽与运算种类有�?
    input  wire alua_sel,              // 新增
    input  wire alub_sel,
    input  wire [`RegBus] A,
    input  wire [`RegBus] rs2,
    input  wire [`RegBus] imm, 
    output reg [`RegBus] C,
    output reg f, 

    input  wire [`NPC_OP_WIDTH] npc_op_i, 
    input  wire rf_we_i, 
    input  wire [`RF_WSEL_WIDTH] rf_wsel_i, 
    input  wire rf_ram_we_i, 
    input  wire [`RegAddrBus] wR_i, 
    input  wire [`RegBus] pc4_i, 
    input  wire have_inst_i,

    output wire [`NPC_OP_WIDTH] npc_op_o, 
    output wire rf_we_o,
    output wire [`RF_WSEL_WIDTH] rf_wsel_o,
    output wire rf_ram_we_o,
    output wire [`RegAddrBus] wR_o,
    output wire [`RegBus] pc4_o, 
    output wire [`RegBus] imm_o,
    output wire [`RegBus] rs1_o, 
    output wire [`RegBus] rs2_o,
    output wire have_inst_o

);

    assign npc_op_o = npc_op_i;
    assign rf_we_o = rf_we_i;
    assign rf_wsel_o = rf_wsel_i;
    assign rf_ram_we_o = rf_ram_we_i;
    assign wR_o = wR_i;
    assign pc4_o = pc4_i;
    assign imm_o = imm;
    //assign rs1_o = A;
    //assign rs2_o = rs2;
    assign have_inst_o = have_inst_i;

    //wire [`RegBus] B = alub_sel ? imm : rs2;
    //wire [4: 0] shamt = B[4: 0];
    //改为：
    wire [`RegBus] alu_a;
    wire [`RegBus] B;
    wire [4:0] shamt;

    assign alu_a = alua_sel ? pc_i : A;   // 关键：A端可选 PC 或 rs1
    assign B     = alub_sel ? imm : rs2;
    assign shamt = B[4:0];

    assign rs1_o = alu_a;   // 如果你后面流水寄存器/调试要看真实ALU输入，就输出 alu_a
    assign rs2_o = rs2;
//ALU 内部所有原来用 A 的地方，改成 alu_a

    // inner logic of ALU
    always @( *) begin
        case (alu_op)
            `ALU_ADD: begin
                C = alu_a + B;
                f = 0;
            end 
            `ALU_SUB: begin
                C = alu_a + (~B) + 1 ;
                f = 0;
            end
            `ALU_AND: begin
                C = alu_a & B;
                f = 0;
            end
            `ALU_OR:  begin
                C = alu_a | B;
                f = 0;
            end 
            `ALU_XOR: begin 
                C = alu_a ^ B;
                f = 0;
            end
            `ALU_SLL: begin 
                C = alu_a << shamt;
                f = 0;
            end
            `ALU_SRL: begin
                C = alu_a >> shamt;
                f = 0;
            end
            `ALU_SRA: begin 
                C = $signed(alu_a) >>> shamt;
                f = 0;
            end
            `ALU_BEQ: f = (alu_a == B) ? 1'b1 : 1'b0;
            `ALU_BNE: f = (alu_a != B) ? 1'b1 : 1'b0;
            `ALU_BLT: begin
                C = alu_a + (~B) + 1;
                f = (C[31]) ? 1'b1 : 1'b0;
            end
            `ALU_BGE: begin
                C = alu_a + (~B) + 1;
                f = (C[31]) ? 1'b0 : 1'b1;
            end
            //新增指令
            `ALU_SLT:  C = ($signed(alu_a) < $signed(B)) ? 32'b1 : 32'b0;
            `ALU_SLTU: C = (alu_a < B) ? 32'b1 : 32'b0;

            `ALU_BLTU: f = (alu_a < B);
            `ALU_BGEU: f = (alu_a >= B);
            default: begin
                C = 32'b0;
                f = 1'b0;
            end
        endcase
    end

endmodule
*/