`timescale 1ns / 1ps

module carry_gate (input c4, input mode, output c_hi);
    assign c_hi = c4 & ~mode;
endmodule

module simd_adder8 (
    input [7:0] a, input [7:0] b, input cin, input mode,
    output [7:0] sum, output cout, output c4
);
    wire c_hi;

    cla4       u_cla0 (a[3:0], b[3:0], cin, sum[3:0], c4);
    carry_gate u_gate (c4, mode, c_hi);
    cla4       u_cla1 (a[7:4], b[7:4], c_hi, sum[7:4], cout);
endmodule

module adder8_base (
    input [7:0] a, input [7:0] b, input cin,
    output [7:0] sum, output cout
);
    wire c4;

    cla4 u_cla0 (a[3:0], b[3:0], cin, sum[3:0], c4);
    cla4 u_cla1 (a[7:4], b[7:4], c4, sum[7:4], cout);
endmodule

module simd_adder8_reg (
    input clk, input rst, input en,
    input [7:0] a, input [7:0] b, input cin, input mode,
    output reg [7:0] sum, output reg cout, output reg c4
);
    reg [7:0] a_q, b_q;
    reg cin_q, mode_q;
    wire [7:0] s;
    wire co, c4_w;

    simd_adder8 u_add (a_q, b_q, cin_q, mode_q, s, co, c4_w);

    always @(posedge clk) begin
        if (rst) begin
            a_q <= 0; b_q <= 0; cin_q <= 0; mode_q <= 0;
            sum <= 0; cout <= 0; c4 <= 0;
        end else if (en) begin
            a_q <= a; b_q <= b; cin_q <= cin; mode_q <= mode;
            sum <= s; cout <= co; c4 <= c4_w;
        end
    end
endmodule
