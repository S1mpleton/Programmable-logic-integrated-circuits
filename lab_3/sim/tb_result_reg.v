`timescale 1ns / 1ps
`default_nettype none

module tb_result_reg;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, save = 1;
    reg [7:0] data = 8'hff;
    wire [7:0] saved;
    result_reg dut (.clk(clk), .rst(rst), .save(save), .data(data), .saved(saved));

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

    task transaction;
        input we;
        input [7:0] value, old_value, new_value;
        begin
            save = we; data = value;
            #3; check(saved == old_value, "no asynchronous write");
            @(negedge clk); check(saved == new_value, "registered result");
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_result_reg.vcd");
        $dumpvars(0, tb_result_reg);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_result_reg: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(saved == 0, "reset over save");
        rst = 0;
        transaction(1, 8'h25, 0, 8'h25);
        transaction(0, 8'hff, 8'h25, 8'h25);
        transaction(1, 8'hff, 8'h25, 8'hff);
        transaction(1, 0, 8'hff, 0);
        transaction(1, 7, 0, 7);
        transaction(0, 0, 7, 7);
        rst = 1; save = 1; @(negedge clk); check(saved == 0, "clear saved score");
        $display("Capture, hold, FF, zero, consecutive writes, reset");
        if (errors == 0)
            $display("PASS tb_result_reg: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_result_reg: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
