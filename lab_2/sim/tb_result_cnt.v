`timescale 1ns / 1ps
`default_nettype none

module tb_result_cnt;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, inc = 0;
    wire [3:0] q, sat;
    integer i;
    result_cnt #(.WIDTH(4)) dut (.clk(clk), .rst(rst), .inc(inc), .q(q));
    result_cnt #(.WIDTH(4), .SATURATE(1)) limited (
        .clk(clk), .rst(rst), .inc(inc), .q(sat)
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
        $dumpfile("tb_result_cnt.vcd");
        $dumpvars(0, tb_result_cnt);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_result_cnt: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(q == 0 && sat == 0, "reset");
        rst = 0; inc = 1;
        for (i = 1; i <= 18; i = i+1) begin
            @(negedge clk);
            check(q == i[3:0], "wrap");
            check(sat == ((i > 15) ? 4'd15 : i[3:0]), "saturation");
        end
        inc = 0; repeat (2) @(negedge clk);
        check(q == 2 && sat == 15, "hold");
        inc = 1; rst = 1; @(negedge clk);
        check(q == 0 && sat == 0, "reset wins over inc");
        $display("4-bit counters: 15 -> 0 (wrap), 15 -> 15 (saturate)");
        if (errors == 0)
            $display("PASS tb_result_cnt: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_result_cnt: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
