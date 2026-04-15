`include "defines.vh"

module wD_mux (
    input  wire[`RF_WSEL_WIDTH] rf_wsel, 
    input  wire[`RegBus] alu_c, 
    input  wire[`RegBus] dram_rdo, 
    input  wire[`RegBus] pc4, 
    input  wire[`RegBus] imm,

    output reg [`RegBus] wD
);

    always @( *) begin
        case (rf_wsel)
            `WB_ALU: wD = alu_c;
            `WB_DRAM: wD = dram_rdo;
            `WB_PC4: wD = pc4;
            `WB_EXT: wD = imm;
            default:  wD = 32'b0;
        endcase
    end

endmodule //wD_mux