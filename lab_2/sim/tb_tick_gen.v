`timescale 1ns / 1ps
`default_nettype none

module tb_tick_gen;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, enable = 0;
    reg [3:0] period = 4;
    wire tick;
    integer i;
    tick_gen #(.BITS(4)) dut (
        .clk(clk), .rst(rst), .enable(enable), .period(period), .tick(tick)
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

    task cycle;
        input en;
        input [3:0] div;
        input expected;
        begin
            enable = en;
            period = div;
            // tick служит разрешением; проверяем ДО активного фронта.
            #4;
            check(tick == expected, "clock enable at next edge");
            @(negedge clk);
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_tick_gen.vcd");
        $dumpvars(0, tb_tick_gen);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_tick_gen: timeout");
        $finish;
    end

    initial begin
        @(negedge clk);
        cycle(0, 4, 0);
        rst = 0;
        for (i = 1; i <= 12; i = i+1) cycle(1, 4, i % 4 == 0);
        cycle(1, 4, 0);
        cycle(0, 4, 0);
        cycle(0, 4, 0);
        for (i = 1; i <= 6; i = i+1) cycle(1, 3, i % 3 == 0);
        for (i = 1; i <= 15; i = i+1) cycle(1, 15, i == 15);
        cycle(1, 1, 1);
        cycle(1, 0, 1);
        cycle(1, 8, 0);
        cycle(1, 8, 0);
        cycle(1, 2, 1); // Новая граница ниже уже накопленного значения.
        rst = 1;
        cycle(1, 1, 0);
        $display("Exact periods 4, 3, 15, 1, disable, retune, reset");
        if (errors == 0)
            $display("PASS tb_tick_gen: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_tick_gen: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
