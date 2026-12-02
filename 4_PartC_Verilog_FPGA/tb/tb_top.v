`timescale 1ns / 1ps

module tb_top;
    reg clk = 0;
    reg [15:0] sw4 = 16'h8000;
    reg [3:0] btn4 = 0, btn8 = 0;
    wire [15:0] led4, led8;
    wire [3:0] an0, an1, an2, an3;
    wire [7:0] sg0, sg1, sg2, sg3;
    wire [7:0] ja4, ja8, jb8;

    top_cla4  u4 (clk, sw4, btn4, led4, an0, sg0, an1, sg1, ja4);
    top_simd8 u8 (clk, 16'h0000, btn8, led8, an2, sg2, an3, sg3, ja8, jb8);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_top.vcd");
        $dumpvars(1, tb_top);

        u8.test = 1;
        btn8[1] = 0;
        #10000;
        $display("simd8 mode 0: sum = %h cout = %b", ja8, jb8[1]);
        btn8[1] = 1;
        #10000;
        $display("simd8 mode 1: sum = %h cout = %b", ja8, jb8[1]);
        $display("cla4 test mode: sum = %b cout = %b", ja4[3:0], ja4[4]);
        $finish;
    end
endmodule
