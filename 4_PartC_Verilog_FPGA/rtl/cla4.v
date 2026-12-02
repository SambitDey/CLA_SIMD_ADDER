`timescale 1ns / 1ps
module pg_block (input [3:0] a, input [3:0] b, output [3:0] p, output [3:0] g);
    assign p = a ^ b;
    assign g = a & b;
endmodule

module cla_block (input [3:0] p, input [3:0] g, input c0, output [4:1] c);
    assign c[1] = g[0] | (p[0] & c0);
    assign c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c0);
    assign c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0]) | (p[2] & p[1] & p[0] & c0);
    assign c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | (p[3] & p[2] & p[1] & g[0])
                | (p[3] & p[2] & p[1] & p[0] & c0);
endmodule

module sum_block (input [3:0] p, input [3:0] c, output [3:0] s);
    assign s = p ^ c;
endmodule

module cla4 (input [3:0] a, input [3:0] b, input cin, output [3:0] sum, output cout);
    wire [3:0] p, g;
    wire [4:1] c;

    pg_block  u_pg  (a, b, p, g);
    cla_block u_cla (p, g, cin, c);
    sum_block u_sum (p, {c[3:1], cin}, sum);
    assign cout = c[4];
endmodule

module cla4_reg (
    input clk, input rst, input en,
    input [3:0] a, input [3:0] b, input cin,
    output reg [3:0] sum, output reg cout
);
    reg [3:0] a_q, b_q;
    reg cin_q;
    wire [3:0] s;
    wire co;

    cla4 u_add (a_q, b_q, cin_q, s, co);

    always @(posedge clk) begin
        if (rst) begin
            a_q <= 0; b_q <= 0; cin_q <= 0;
            sum <= 0; cout <= 0;
        end else if (en) begin
            a_q <= a; b_q <= b; cin_q <= cin;
            sum <= s; cout <= co;
        end
    end
endmodule
