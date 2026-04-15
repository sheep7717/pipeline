module DRAM (
    input  wire        clk,
    input  wire [13:0] a,       // addr[15:2]
    input  wire [31:0] d,       // 写数据
    input  wire [3:0]  we,      // 写使能（按字节）
    output wire [31:0] spo      // 读数据
);

    // 16KB RAM（16384 x 32bit）
    reg [31:0] ram [0:16383];

    integer i;
    initial begin
        $readmemh("dram.coe", ram);  // 你可以换成自己的文件
    end

    // 读（组合读）
    assign spo = ram[a];

    // 写（按字节写）
    always @(posedge clk) begin
        if (we[0]) ram[a][7:0]   <= d[7:0];
        if (we[1]) ram[a][15:8]  <= d[15:8];
        if (we[2]) ram[a][23:16] <= d[23:16];
        if (we[3]) ram[a][31:24] <= d[31:24];
    end

endmodule