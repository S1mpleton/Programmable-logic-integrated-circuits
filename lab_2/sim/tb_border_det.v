`timescale 1ns / 1ps
`default_nettype none

module tb_border_det;
    integer errors = 0;
    integer checks = 0;
    reg [15:0] q;
    reg direction;
    wire border;
    integer i;
    border_det dut (.q(q), .direction(direction), .border(border));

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
        $dumpfile("tb_border_det.vcd");
        $dumpvars(0, tb_border_det);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_border_det: timeout");
        $finish;
    end

    initial begin
        // Обе стороны во всех 16 допустимых позициях.
        for (i = 0; i < 16; i = i+1) begin
            q = 16'b1 << i;
            direction = 0; #10; check(border == (i == 15), "left bound");
            direction = 1; #10; check(border == (i == 0),  "right bound");
        end
        // Полная таблица трёх значимых битов, в том числе 0000 и FFFF.
        for (i = 0; i < 8; i = i+1) begin
            q = {i[2], {14{i[1]}}, i[1]};
            direction = i[0];
            #10; check(border == (i[0] ? i[1] : i[2]), "endpoint truth table");
        end
        $display("16 positions x 2 directions, 8 endpoint combinations");
        if (errors == 0)
            $display("PASS tb_border_det: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_border_det: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
