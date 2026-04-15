module IROM (
    input  [31:0] a,
    output [31:0] spo
);

    reg [31:0] rom [0:255];

    initial begin
        $readmemh("irom.coe", rom);  // 你可以换成自己的文件
    end

    assign spo = rom[a[9:2]];  // 按字对齐

endmodule