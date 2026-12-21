`timescale 1ns / 1ps
`default_nettype none

module tb_shift_reg;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, tick = 0, direction = 0;
    wire [15:0] q;
    integer i;
    shift_reg dut (.clk(clk), .rst(rst), .tick(tick), .direction(direction), .q(q));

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

    task move;
        input dir_in, permit;
        input integer index;
        begin
            direction = dir_in;
            tick = permit;
            @(negedge clk);
            check(q == (16'd1 << index), "one-hot position");
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_shift_reg.vcd");
        $dumpvars(0, tb_shift_reg);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_shift_reg: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(q == 1, "reset");
        rst = 0;
        for (i = 1; i < 16; i = i+1) move(0, 1, i);
        move(0, 1, 15); // Запрещён выход влево.
        move(1, 0, 15); // Изменение direction само по себе не сдвигает q.
        for (i = 14; i >= 0; i = i-1) move(1, 1, i);
        move(1, 1, 0);
        move(0, 1, 1);
        rst = 1;
        move(0, 1, 0);
        $display("LD0 -> LD15 -> LD0, both outward shifts blocked");
        if (errors == 0)
            $display("PASS tb_shift_reg: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_shift_reg: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
