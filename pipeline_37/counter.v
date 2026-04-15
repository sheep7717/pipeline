/*
2026.4.6.下午
上版本的问题：
1.cnt_inc多余，而且一旦为1一直为1，we无效，除非复位
    -> 去掉cnt_inc，直接用we
2.cnt_end是组合逻辑，有毛刺风险（cnt与END的比较器会有传播延迟，可能会对dig产生于影响）
    -> 改cnt_end为时序逻辑
3.时序逻辑的always没必要写else -> 删去这样的else
*/

`timescale 1ns / 1ps

module counter #(
    parameter END=24999,
    parameter WIDTH=32
)(
    input clk, 
    input rst, 
    input we, 
    output reg cnt_end
);
    
    reg cnt;
    
    always @(posedge clk or posedge rst) begin
        if (rst)begin
            cnt_end <= 1'b0;
            cnt     <= 1'b0;
        end
        else if (we)begin
            if(cnt == END)begin
                cnt_end <= 1'b1;
                cnt     <= 1'b0;
            end
            else begin
                cnt_end <= 1'b0;
                cnt     <= cnt+1'b1;
            end
        end
        else begin 
            cnt_end <= 1'b0;
        end
    end
    
endmodule
