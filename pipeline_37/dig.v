/*
2026.4.6下午
上版本的问题
1.无声明wire cnt_end -> 添加声明
2.无给led[15:0]复位，在第一个时钟沿到来前整个led都是x -> 添加复位
3.最后那个alwasy块的写法不稳妥，
    if (rst) {DN_A, DN_B, DN_C, DN_D, DN_E, DN_F, DN_G, DN_DP} <= led[0];
    复位依赖led[0]变量 -> 改为32’b0
    （注意：同步复位用常量，避免变量依赖，或者用异步复位）
4.led是固定查找表，但会在时钟沿到来的时候重复赋值
    -> 用组合case写
    （非常长，但是是用“代码长度”换“电路正确性”）
    （对比赛来说，比initial更规范-对应硬件：LUT查找表（FPGA最擅长的东西））
    后续可以继续升级为函数封装+组合逻辑
5.对时序逻辑来说，always的else可以不写
*/

`include "defines.vh"

module dig (
    input  wire clk, 
    input  wire rst, 
    input  wire [`DataAddrBus] addr, 
    input  wire we, 
    input  wire [`DataBus] wdata, 

    output reg  [7:0] dig_en,
    output reg        DN_A,
    output reg        DN_B,
    output reg        DN_C,
    output reg        DN_D,
    output reg        DN_E,
    output reg        DN_F,
    output reg        DN_G,
    output reg        DN_DP
);

    reg  [31:0] wD;
    wire        cnt_end;
    reg  [7:0]  seg_data;

    always @(posedge clk) begin
        if (rst)
            wD <= 32'b0;
        else if (we && addr == `PERI_ADDR_DIG)
            wD <= wdata;
    end

    counter u_counter(
        .clk(clk),
        .rst(rst),
        .we(we),
        .cnt_end(cnt_end)
    );

    always @(posedge clk or posedge rst) begin
        if (rst)
            dig_en <= 8'b1111_1110;
        else if (cnt_end)
            dig_en <= {dig_en[6:0], dig_en[7]};
    end

    always @(*) begin
        case (dig_en)
            8'b11111110: begin
                case (wD[3:0])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b11111101: begin
                case (wD[7:4])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b11111011: begin
                case (wD[11:8])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b11110111: begin
                case (wD[15:12])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b11101111: begin
                case (wD[19:16])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b11011111: begin
                case (wD[23:20])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b10111111: begin
                case (wD[27:24])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            8'b01111111: begin
                case (wD[31:28])
                    4'h0: seg_data = 8'b00000011;
                    4'h1: seg_data = 8'b10011111;
                    4'h2: seg_data = 8'b00100101;
                    4'h3: seg_data = 8'b00001101;
                    4'h4: seg_data = 8'b10011001;
                    4'h5: seg_data = 8'b01001001;
                    4'h6: seg_data = 8'b01000001;
                    4'h7: seg_data = 8'b00011111;
                    4'h8: seg_data = 8'b00000001;
                    4'h9: seg_data = 8'b00001001;
                    4'hA: seg_data = 8'b00010001;
                    4'hB: seg_data = 8'b11000001;
                    4'hC: seg_data = 8'b01100011;
                    4'hD: seg_data = 8'b10000101;
                    4'hE: seg_data = 8'b01100001;
                    4'hF: seg_data = 8'b01110001;
                    default: seg_data = 8'b11111111;
                endcase
            end

            default: seg_data = 8'b11111111;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            {DN_A, DN_B, DN_C, DN_D, DN_E, DN_F, DN_G, DN_DP} <= 8'b00000011;
        else
            {DN_A, DN_B, DN_C, DN_D, DN_E, DN_F, DN_G, DN_DP} <= seg_data;
    end

endmodule

/*
函数封装

function [7:0] seg_decode;
    input [3:0] hex;
    begin
        case (hex)
            4'h0: seg_decode = 8'b00000011;
            4'h1: seg_decode = 8'b10011111;
            4'h2: seg_decode = 8'b00100101;
            4'h3: seg_decode = 8'b00001101;
            4'h4: seg_decode = 8'b10011001;
            4'h5: seg_decode = 8'b01001001;
            4'h6: seg_decode = 8'b01000001;
            4'h7: seg_decode = 8'b00011111;
            4'h8: seg_decode = 8'b00000001;
            4'h9: seg_decode = 8'b00001001;
            4'hA: seg_decode = 8'b00010001;
            4'hB: seg_decode = 8'b11000001;
            4'hC: seg_decode = 8'b01100011;
            4'hD: seg_decode = 8'b10000101;
            4'hE: seg_decode = 8'b01100001;
            4'hF: seg_decode = 8'b01110001;
            default: seg_decode = 8'b11111111;
        endcase
    end
endfunction
*/