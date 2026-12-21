`timescale 1ns / 1ps
`default_nettype none

module tb_game_motion;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, start = 0, button = 0, finish = 0;
    wire [3:0] position;
    wire [1:0] level;
    wire direction, clear, turn, save, done;
    game_motion #(.WIDTH(4), .D0(10), .D1(8), .D2(5), .D3(4)) dut (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .position(position), .level(level), .direction(direction),
        .clear(clear), .turn(turn), .save(save), .done(done)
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

    task travel;
        input integer clocks;
        input [3:0] target;
        reg [3:0] previous;
        begin
            previous = position;
            repeat (clocks-1) begin
                @(negedge clk);
                check(position == previous && !done, "no early motion");
            end
            @(negedge clk);
            check(position == target && !done, "exact step");
        end
    endtask

    task reverse_at;
        input [3:0] edge_pos;
        input new_dir;
        input [1:0] expected_level;
        begin
            button = 1; @(negedge clk); button = 0;
            check(turn && position == edge_pos, "turn command");
            @(negedge clk);
            check(!turn && position == edge_pos && direction == new_dir, "turn once");
            check(level == expected_level, "accelerate");
            $display("t=%0d ns edge=%b dir=%b level=%d period=%0d", $time,
                     position, direction, level, dut.period);
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_game_motion.vcd");
        $dumpvars(0, tb_game_motion);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_game_motion: timeout");
        $finish;
    end

    initial begin
        repeat (2) @(negedge clk);
        check(clear && position == 1 && !direction && level == 0, "IDLE");
        rst = 0; start = 1; @(negedge clk); start = 0;
        travel(10, 4'h2); travel(10, 4'h4); travel(10, 4'h8);
        reverse_at(4'h8, 1, 1);
        travel(8, 4'h4); travel(8, 4'h2); travel(8, 4'h1);
        reverse_at(4'h1, 0, 2);
        travel(5, 4'h2); travel(5, 4'h4); travel(5, 4'h8);
        reverse_at(4'h8, 1, 3);
        travel(4, 4'h4); travel(4, 4'h2); travel(4, 4'h1);
        repeat (3) @(negedge clk);
        check(save && !done, "last allowed interval");
        @(negedge clk); check(done && position == 1, "miss at LD0");
        start = 1; @(negedge clk); start = 0;
        @(negedge clk); check(!done && level == 0 && !direction, "new game");
        travel(10, 4'h2);
        rst = 1; @(negedge clk); check(position == 1 && clear, "reset during RUN");
        if (errors == 0)
            $display("PASS tb_game_motion: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_game_motion: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
