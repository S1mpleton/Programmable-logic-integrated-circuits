`timescale 1ns / 1ps
`default_nettype none

module tb_score_bcd;
    integer errors = 0;
    integer checks = 0;
    reg [7:0] score;
    wire [11:0] digits;
    integer i;
    score_bcd dut (.score(score), .digits(digits));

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
        $dumpfile("tb_score_bcd.vcd");
        $dumpvars(0, tb_score_bcd);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_score_bcd: timeout");
        $finish;
    end

    initial begin
        for (i = 0; i < 256; i = i+1) begin
            score = i[7:0]; #1;
            check(digits[11:8] < 10 && digits[7:4] < 10 && digits[3:0] < 10,
                  "legal decimal digits");
            check(100*digits[11:8] + 10*digits[7:4] + {28'b0, digits[3:0]} == i, "binary to BCD");
        end
        $display("All 256 binary scores decoded");
        if (errors == 0)
            $display("PASS tb_score_bcd: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_score_bcd: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
