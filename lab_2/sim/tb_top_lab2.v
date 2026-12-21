`timescale 1ns / 1ps
`default_nettype none

module tb_top_lab2;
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
    top_lab2 #(.STABLE(3), .SCAN_DIV(2), .DIV(8)) dut (
        .clk(clk), .rst_btn(rst_btn), .start_btn(start_btn), .dir_btn(dir_btn),
        .led(led), .seg(seg), .an(an), .dp(dp)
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
        $dumpfile("tb_top_lab2.vcd");
        $dumpvars(0, tb_top_lab2);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_top_lab2: timeout");
        $finish;
    end

    initial begin
        repeat (8) @(negedge clk); rst_btn = 0;
        repeat (9) @(negedge clk);

        check(led == 1 && dut.result == 0, "initial display");
        start_btn = 1; repeat (150) @(negedge clk);
        check(led == 16'h8000 && dut.result == 0, "held at left edge");
        dir_btn = 1; repeat (144) @(negedge clk);
        check(led == 1 && dut.result == 1, "one turn despite long press");
        start_btn = 0; repeat (10) @(negedge clk);
        dir_btn = 0; repeat (24) @(negedge clk);
        check(led == 1 && dut.result == 1, "disabled");
        start_btn = 1; repeat (15) @(negedge clk);
        check(led == 2 && dut.result == 2, "resume and turn");
        $display("LD15 and LD0 hold, counter increments on actual changes");
        if (errors == 0)
            $display("PASS tb_top_lab2: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_top_lab2: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
