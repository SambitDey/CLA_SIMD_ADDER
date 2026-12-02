`timescale 1ns / 1ps

module debounce (input clk, input btn, output press);
    reg [19:0] cnt = 0;
    reg b1 = 0, b2 = 0;
    always @(posedge clk) begin
        cnt <= cnt + 1;
        if (cnt == 0) begin
            b1 <= btn;
            b2 <= b1;
        end
    end
    assign press = (cnt == 0) & b1 & ~b2;
endmodule

module sevenseg (
    input clk, input [31:0] value,
    output reg [3:0] an0, output reg [7:0] seg0,
    output reg [3:0] an1, output reg [7:0] seg1
);
    reg [16:0] cnt = 0;
    wire [1:0] digit = cnt[16:15];
    reg [3:0] d0, d1;

    function [6:0] hex7(input [3:0] h);
        case (h)
            0: hex7 = 7'h3F;  1: hex7 = 7'h06;  2: hex7 = 7'h5B;  3: hex7 = 7'h4F;
            4: hex7 = 7'h66;  5: hex7 = 7'h6D;  6: hex7 = 7'h7D;  7: hex7 = 7'h07;
            8: hex7 = 7'h7F;  9: hex7 = 7'h6F; 10: hex7 = 7'h77; 11: hex7 = 7'h7C;
           12: hex7 = 7'h39; 13: hex7 = 7'h5E; 14: hex7 = 7'h79; 15: hex7 = 7'h71;
        endcase
    endfunction

    always @(posedge clk) begin
        cnt <= cnt + 1;
        d0 = value[digit*4 +: 4];
        d1 = value[16 + digit*4 +: 4];
        an0  <= ~(4'b0001 << digit);
        an1  <= ~(4'b0001 << digit);
        seg0 <= {1'b1, ~hex7(d0)};
        seg1 <= {1'b1, ~hex7(d1)};
    end
endmodule
