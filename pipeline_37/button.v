`include "defines.vh"

module button (
    input  wire clk, 
    input  wire rst, 
    input  wire [`DataAddrBus] addr, 
    input  wire [ 4:0]  button,
    output reg [`DataBus] rdata
);

    always @(posedge clk) begin
        if (rst) begin
            rdata <= 32'b0;
        end else begin
            rdata <= {27'b0, button};
        end
    end

endmodule //button