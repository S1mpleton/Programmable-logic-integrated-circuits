`timescale 1ns / 1ps
`default_nettype none

module tb_direction_reg;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, turn = 0;
    wire direction;
    direction_reg dut (.clk(clk), .rst(rst), .turn(turn), .direction(direction));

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
        $dumpfile("tb_direction_reg.vcd");
        $dumpvars(0, tb_direction_reg);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_direction_reg: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(!direction, "reset");
        rst = 0; turn = 1; @(negedge clk); check(direction, "right");
        turn = 0; repeat (4) @(negedge clk); check(direction, "hold");
        turn = 1; @(negedge clk); check(!direction, "left");
        rst = 1; @(negedge clk); check(!direction, "reset priority");
        if (errors == 0)
            $display("PASS tb_direction_reg: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_direction_reg: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
