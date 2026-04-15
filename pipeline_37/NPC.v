`timescale 1ns / 1ps
`include "defines.vh"

module NPC(
    input  wire [`InstAddrBus] PC,
    input  wire [`RegBus] rs1,  
    input  wire [`InstAddrBus] offset,
    input  wire        br,
    input  wire [`NPC_OP_WIDTH] npc_op,  
    output reg [`InstAddrBus] npc,
    output wire [`RegBus] PC4, 
    output reg [`StallBus] stallreq
);

    // inner logic of NPC
    always @( *) begin
        case (npc_op)
            `NPC_PC4: 
                npc = PC + 4;
            `NPC_JAL: 
                npc = PC + offset;
            `NPC_BR: 
                npc = br ? PC + offset : PC + 4;
            `NPC_JALR: 
                npc = rs1 + offset;
            default: npc = PC + 4;
        endcase
    end

    assign PC4 = PC + 4;

endmodule
