`timescale 1ns / 1ps

module top_simd8 (
    input clk,
    input [15:0] sw,
    input [3:0] btn,
    output [15:0] led,
    output [3:0] d0_an, output [7:0] d0_seg,
    output [3:0] d1_an, output [7:0] d1_seg,
    output [7:0] ja,
    output [7:0] jb
);
    reg test = 0;
    wire p3;
    debounce u_b3 (clk, btn[3], p3);

    always @(posedge clk) begin
        if (p3) test <= ~test;
    end

    wire mode = btn[1];
    wire rst  = btn[2];

    reg [6:0] cnt = 0;
    reg cin_test = 0;
    always @(posedge clk) begin
        if (cnt == 99) cnt <= 0;
        else cnt <= cnt + 1;
        if (cnt == 49) cin_test <= ~cin_test;
    end

    wire en       = test ? (cnt == 99) : 1'b1;
    wire slow_clk = (cnt < 50);

    wire [7:0] a   = test ? 8'hFF : sw[7:0];
    wire [7:0] b   = test ? 8'h00 : sw[15:8];
    wire       cin = test ? cin_test : btn[0];

    wire [7:0] sum;
    wire cout, c4;
    simd_adder8_reg u_add (clk, rst, en, a, b, cin, mode, sum, cout, c4);

    assign led = {test, 6'b0, cout, c4, sum};

    sevenseg u_disp (clk, {a, b, (mode ? 4'hD : 4'h8), 2'b0, cout, c4, sum}, d0_an, d0_seg, d1_an, d1_seg);

    assign ja = sum;
    assign jb = {3'b0, slow_clk, cin, mode, cout, c4};
endmodule
