`include "defines.vh"

module IF_ID (
    input  wire clk, 
    input  wire rst, 

    input  wire stall, 
    input  wire flush, 

    input  wire[`InstAddrBus] if_inst, 
    input  wire[`RegBus] if_pc4,

    output reg[`InstAddrBus] id_inst, 
    output reg[`InstBus] id_pc4 
);

    always @(posedge clk) begin
    if (rst) begin
        id_inst <= 0;
        id_pc4  <= 0;
    end 
    else if (flush) begin   //  优先级最高
        id_inst <= 0;
        id_pc4  <= 0;
    end 
    else if (!stall) begin //  stall时保持
        id_inst <= if_inst;
        id_pc4  <= if_pc4;
    end
    // stall时自动保持（什么都不写）
end


endmodule //IF_ID