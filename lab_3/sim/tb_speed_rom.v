`timescale 1ns / 1ps
`default_nettype none

module tb_speed_rom;
    integer errors = 0;
    integer checks = 0;
    reg [1:0] level;
    wire [24:0] period;
    speed_rom dut (.level(level), .period(period));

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
        $dumpfile("tb_speed_rom.vcd");
        $dumpvars(0, tb_speed_rom);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_speed_rom: timeout");
        $finish;
    end

    initial begin
        level = 0; #10; check(period == 25_000_000, "4 Hz");
        level = 1; #10; check(period == 20_000_000, "5 Hz");
        level = 2; #10; check(period == 12_500_000, "8 Hz");
        level = 3; #10; check(period == 10_000_000, "10 Hz");
        level = 0; #10; check(period == 25_000_000, "address 0 again");
        $display("ROM: 25000000 20000000 12500000 10000000");
        if (errors == 0)
            $display("PASS tb_speed_rom: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_speed_rom: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
