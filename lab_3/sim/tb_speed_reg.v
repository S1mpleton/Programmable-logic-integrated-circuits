`timescale 1ns / 1ps
`default_nettype none

module tb_speed_reg;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, faster = 1;
    wire [1:0] level;
    wire [24:0] period;
    speed_reg dut (.clk(clk), .rst(rst), .faster(faster), .level(level));
    speed_rom rom (.level(level), .period(period));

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
        $dumpfile("tb_speed_reg.vcd");
        $dumpvars(0, tb_speed_reg);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_speed_reg: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(level == 0, "reset priority");
        rst = 0; #3; check(level == 0, "no change before clock");
        @(negedge clk); check(level == 1 && period == 20_000_000, "level 1");
        faster = 0; @(negedge clk); check(level == 1, "hold");
        faster = 1; @(negedge clk); check(level == 2 && period == 12_500_000, "level 2");
        @(negedge clk); check(level == 3 && period == 10_000_000, "level 3");
        repeat (3) @(negedge clk); check(level == 3, "speed limit");
        rst = 1; @(negedge clk); check(level == 0 && period == 25_000_000, "restore");
        $display("Speed levels 0 -> 1 -> 2 -> 3 -> 3 -> 0");
        if (errors == 0)
            $display("PASS tb_speed_reg: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_speed_reg: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
