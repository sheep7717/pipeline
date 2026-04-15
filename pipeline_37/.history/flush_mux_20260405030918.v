
`include "defines.vh"

module flush_mux (
    input  wire rst, 
    input  wire flushreq_from_id,
    input  wire flushreq_from_ex,

    input  wire [`RegBus] if_pc, 

    input  wire [`RegBus] id_pc, 
    input  wire [`NPC_OP_WIDTH] id_npc_op, 
    input  wire [`RegBus] id_rs1, 
    input  wire [`RegBus] id_offset, 

    input  wire [`RegBus] ex_pc, 
    input  wire [`NPC_OP_WIDTH] ex_npc_op, 
    input  wire [`RegBus] ex_rs1, 
    input  wire [`RegBus] ex_offset, 


    output reg  [`RegBus] pc, 
    output reg  [`NPC_OP_WIDTH] npc_op, 
    output reg  [`RegBus] rs1, 
    output reg  [`RegBus] offset

);

    always @( *) begin
        if (flushreq_from_ex) begin
            pc = ex_pc;
            npc_op = ex_npc_op;
            rs1 = ex_rs1;
            offset = ex_offset;
        end else if (flushreq_from_id) begin
            pc = id_pc;
            npc_op = id_npc_op;
            rs1 = id_rs1;
            offset = id_offset;
        end else begin
            pc     = if_pc;
            npc_op = `NPC_PC4;
            rs1    = 32'b0;
            offset = 32'b0;
end
    end

endmodule //flush_mux
