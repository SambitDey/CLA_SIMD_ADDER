`timescale 1ns / 1ps

module tb_simd8;
    reg [7:0] a, b;
    reg cin, mode;
    wire [7:0] sum, sum_base;
    wire cout, c4, cout_base;

    reg clk = 0, rst = 1;
    wire [7:0] rsum;
    wire rcout, rc4;

    integer i, errors = 0;
    reg [8:0] exp8;
    reg [4:0] exp_lo, exp_hi;

    simd_adder8     dut  (a, b, cin, mode, sum, cout, c4);
    adder8_base     base (a, b, cin, sum_base, cout_base);
    simd_adder8_reg dut2 (clk, rst, 1'b1, a, b, cin, mode, rsum, rcout, rc4);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_simd8.vcd");
        $dumpvars(0, tb_simd8);
        $dumpoff;

        mode = 0;
        for (i = 0; i < 131072; i = i + 1) begin
            {cin, a, b} = i;
            #1;
            exp8 = a + b + cin;
            if ({cout, sum} !== exp8 || {cout_base, sum_base} !== exp8)
                errors = errors + 1;
        end
        $display("Test 1 (8-bit mode, all inputs) done, errors = %0d", errors);

        mode = 1;
        for (i = 0; i < 131072; i = i + 1) begin
            {cin, a, b} = i;
            #1;
            exp_lo = a[3:0] + b[3:0] + cin;
            exp_hi = a[7:4] + b[7:4];
            if (sum !== {exp_hi[3:0], exp_lo[3:0]} || c4 !== exp_lo[4] || cout !== exp_hi[4])
                errors = errors + 1;
        end
        $display("Test 2 (dual 4-bit mode, all inputs) done, errors = %0d", errors);

        $dumpon;
        rst = 0;
        a = 8'hFF; b = 8'h00; cin = 0; mode = 0;
        repeat (3) begin @(negedge clk) cin = 1; @(negedge clk) cin = 0; end
        mode = 1;
        repeat (3) begin @(negedge clk) cin = 1; @(negedge clk) cin = 0; end
        @(negedge clk) begin a = 8'h0F; b = 8'h01; cin = 0; mode = 0; end
        @(negedge clk) mode = 1;
        @(negedge clk) begin a = 8'h88; b = 8'h88; mode = 0; end
        @(negedge clk) mode = 1;
        @(negedge clk) begin a = 8'hAA; b = 8'h55; cin = 1; mode = 0; end
        @(negedge clk) mode = 1;
        @(negedge clk);
        @(negedge clk);

        for (i = 0; i < 200; i = i + 1) begin
            @(negedge clk) begin a = $random; b = $random; cin = $random; mode = $random; end
            @(posedge clk) begin
                exp_lo = a[3:0] + b[3:0] + cin;
                exp_hi = a[7:4] + b[7:4] + (exp_lo[4] & ~mode);
            end
            @(posedge clk) #1;
            if ({rcout, rsum} !== {exp_hi[4], exp_hi[3:0], exp_lo[3:0]}) begin
                errors = errors + 1;
                $display("ERROR (registered): a=%h b=%h cin=%b mode=%b sum=%h", a, b, cin, mode, rsum);
            end
        end
        $display("Test 4 (registered, 200 random) done, errors = %0d", errors);

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("TESTS FAILED, errors = %0d", errors);
        $finish;
    end
endmodule
