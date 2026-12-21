`timescale 1ns / 1ps
`default_nettype none

module tb_top_lab5;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst_btn = 1, start_btn = 0, dir_btn = 0, finish_btn = 0;
    wire [15:0] led;
    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    integer i;
    top_lab5 #(.STABLE(3), .SCAN_DIV(2), .D0(32), .D1(24), .D2(16), .D3(8)) dut (
        .clk(clk), .rst_btn(rst_btn), .start_btn(start_btn), .dir_btn(dir_btn),
        .finish_btn(finish_btn), .led(led), .seg(seg), .an(an), .dp(dp)
    );

    task check;
        input condition;
        input [8*52-1:0] label_text;
        begin
            checks = checks + 1;
            if (condition !== 1'b1) begin
                errors = errors + 1;
                $display("ERROR t=%0d ns: %0s", $time, label_text);
            end
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_top_lab5.vcd");
        $dumpvars(0, tb_top_lab5);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_top_lab5: timeout");
        $finish;
    end

    initial begin
        repeat (8) @(negedge clk); rst_btn = 0;
        repeat (9) @(negedge clk);

        check(led == 1 && dut.score == 0 && !dut.done, "power up with BTNC");
        start_btn = 1; repeat (2) @(negedge clk);
        start_btn = 0; repeat (40) @(negedge clk);
        check(led == 1 && !dut.game.motion.running, "short start glitch rejected");
        start_btn = 1; repeat (45) @(negedge clk);
        check(led == 2 && dut.game.motion.running, "one start");
        start_btn = 0;
        dir_btn = 1; @(negedge clk); dir_btn = 0; @(negedge clk);
        dir_btn = 1; repeat (2) @(negedge clk); dir_btn = 0;
        repeat (7) @(negedge clk);
        check(dut.score == 0 && led == 2, "bounce rejected");
        dir_btn = 1; repeat (14) @(negedge clk);
        check(dut.score == 1 && led == 2, "one valid press");
        i = 0;
        while (!dut.done && i < 65) begin @(negedge clk); i = i+1; end
        check(dut.done && led == 1 && dut.score == 1, "held button generates no replay");
        $display("t=%0d ns RESULT led=%h score=%0d", $time, led, dut.score);
        repeat (8) begin
            @(negedge clk);
            check(an == 14 || an == 13 || an == 11 || an == 7, "one active anode");
            if (an == 14) check(seg == 7'b1111001 && !dp, "units: 1 and dot");
            else          check(seg == 7'b1000000 &&  dp, "other digits: zero");
        end
        dir_btn = 0; finish_btn = 1; repeat (10) @(negedge clk);
        check(!dut.done && dut.score == 0 && led == 1 && dp, "BTND to IDLE");
        finish_btn = 0; start_btn = 1; repeat (45) @(negedge clk);
        check(led == 2, "restart");
        rst_btn = 1; repeat (6) @(negedge clk);
        check(led == 1 && dut.score == 0 && !dut.done, "BTNC during RUN");
        $display("Debounce, long press, anodes, segments, decimal point, BTND and BTNC");
        if (errors == 0)
            $display("PASS tb_top_lab5: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_top_lab5: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
