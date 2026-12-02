`timescale 1ns / 1ps

module top_cla4 (
    input clk,
    input [15:0] sw,
    input [3:0] btn,
    output [15:0] led,
    output [3:0] d0_an, output [7:0] d0_seg,
    output [3:0] d1_an, output [7:0] d1_seg,
    output [7:0] ja
);
    reg [6:0] cnt = 0;
    reg cin_test = 0;
    wire test = sw[15];

    always @(posedge clk) begin
        if (cnt == 99) cnt <= 0;
        else cnt <= cnt + 1;
        if (cnt == 49) cin_test <= ~cin_test;
    end

    wire en       = test ? (cnt == 99) : 1'b1;
    wire slow_clk = (cnt < 50);

    wire [3:0] a   = test ? 4'b1111 : sw[3:0];
    wire [3:0] b   = test ? 4'b0000 : sw[7:4];
    wire       cin = test ? cin_test : sw[8];

    wire [3:0] sum;
    wire cout;
    cla4_reg u_cla (clk, btn[0], en, a, b, cin, sum, cout);

    assign led = {test, 10'b0, cout, sum};
    sevenseg u_disp (clk, {a, b, 4'h0, 3'b0, cin, 8'h00, 3'b0, cout, sum}, d0_an, d0_seg, d1_an, d1_seg);

    assign ja = {1'b0, slow_clk, cin, cout, sum};
endmodule
