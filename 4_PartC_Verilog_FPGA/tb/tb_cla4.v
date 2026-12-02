`timescale 1ns / 1ps

module tb_cla4;
    reg [3:0] a, b;
    reg cin;
    wire [3:0] sum;
    wire cout;

    reg clk = 0, rst = 1;
    wire [3:0] rsum;
    wire rcout;

    integer i, errors = 0;
    reg [4:0] expected;

    cla4     dut  (a, b, cin, sum, cout);
    cla4_reg dut2 (clk, rst, 1'b1, a, b, cin, rsum, rcout);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);

        for (i = 0; i < 512; i = i + 1) begin
            {cin, a, b} = i;
            #1;
            expected = a + b + cin;
            if ({cout, sum} !== expected) begin
                errors = errors + 1;
                $display("ERROR: a=%b b=%b cin=%b -> sum=%b cout=%b", a, b, cin, sum, cout);
            end
        end
        $display("Test 1 (all 512 inputs) done, errors = %0d", errors);

        rst = 0;
        a = 4'b1111; b = 4'b0000; cin = 0;
        repeat (4) begin
            @(negedge clk) cin = 1;
            @(negedge clk) cin = 0;
        end

        @(negedge clk) begin a = 4'b1111; b = 4'b1111; cin = 1; end
        @(negedge clk) begin a = 4'b0000; b = 4'b0000; cin = 0; end
        @(negedge clk) begin a = 4'b1010; b = 4'b0101; cin = 1; end
        @(negedge clk) begin a = 4'b0111; b = 4'b1001; cin = 0; end
        @(negedge clk);

        for (i = 0; i < 100; i = i + 1) begin
            @(negedge clk) begin a = $random; b = $random; cin = $random; end
            @(posedge clk) expected = a + b + cin;
            @(posedge clk) #1;
            if ({rcout, rsum} !== expected) begin
                errors = errors + 1;
                $display("ERROR (registered): got %b, expected %b", {rcout, rsum}, expected);
            end
        end
        $display("Test 4 (registered, 100 random) done, errors = %0d", errors);

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("TESTS FAILED, errors = %0d", errors);
        $finish;
    end
endmodule
