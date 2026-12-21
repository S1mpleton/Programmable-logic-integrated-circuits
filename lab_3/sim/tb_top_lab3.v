`timescale 1ns / 1ps
`default_nettype none

module tb_top_lab3;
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
    top_lab3 #(.STABLE(3), .SCAN_DIV(2)) dut (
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
        $dumpfile("tb_top_lab3.vcd");
        $dumpvars(0, tb_top_lab3);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_top_lab3: timeout");
        $finish;
    end

    initial begin
        repeat (8) @(negedge clk); rst_btn = 0;
        repeat (9) @(negedge clk);

        check(led[3:0] == 1 && dut.saved == 0, "speed 0");
        start_btn = 1; repeat (20) @(negedge clk);
        check(led[3:0] == 2 && dut.count == 1, "one increment");
        start_btn = 0; dir_btn = 1; repeat (10) @(negedge clk);
        check(dut.saved == 1, "snapshot");
        dir_btn = 0;
        for (i = 0; i < 3; i = i+1) begin
            start_btn = 1; repeat (10) @(negedge clk);
            start_btn = 0; repeat (10) @(negedge clk);
        end
        check(led[3:0] == 8 && dut.count == 4 && dut.saved == 1, "level limit and hold");
        $display("Saved 01 while the live counter reached 04, level=3");
        if (errors == 0)
            $display("PASS tb_top_lab3: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_top_lab3: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
