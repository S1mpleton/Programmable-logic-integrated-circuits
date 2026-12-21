`timescale 1ns / 1ps
`default_nettype none

module tb_running_light;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    reg rst = 1, start = 0, button = 0, finish = 0;
    wire [15:0] position;
    wire [7:0] score;
    wire done;
    integer i;
    running_light #(.D0(10), .D1(8), .D2(5), .D3(4)) dut (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .position(position), .score(score), .done(done)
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

    // Независимая проверка: во всех режимах должен гореть ровно один LED.
    always @(posedge clk) begin
        if (!rst)
            check(position != 0 && ((position & (position - 1'b1)) == 0), "one-hot");
    end

    task travel;
        input integer clocks, index;
        reg [15:0] previous;
        begin
            previous = position;
            repeat (clocks-1) begin
                @(negedge clk);
                check(!done && position == previous, "full interval before next step");
            end
            @(negedge clk);
            check(!done && position == (16'd1 << index), "next LED");
        end
    endtask

    task reverse_at;
        input [15:0] expected_pos;
        input [7:0] expected_score;
        begin
            button = 1; @(negedge clk); button = 0;
            check(!done && position == expected_pos, "no extra shift");
            @(negedge clk);
            check(!done && score == expected_score, "one point");
            $display("t=%0d ns TURN pos=%h score=%0d period=%0d", $time,
                     position, score, dut.motion.period);
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_running_light.vcd");
        $dumpvars(0, tb_running_light);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_running_light: timeout");
        $finish;
    end

    initial begin
        repeat (2) @(negedge clk); rst = 0;
        check(position == 1 && score == 0 && !done, "IDLE");
        repeat (12) @(negedge clk); check(position == 1, "wait for start");
        start = 1; @(negedge clk); start = 0;
        button = 1; @(negedge clk); button = 0;
        repeat (9) @(negedge clk);
        check(position == 2 && score == 0, "no score at start");
        for (i = 2; i < 16; i = i+1) travel(10, i);
        // Самый поздний допустимый разворот, одновременно с tick и border.
        repeat (9) @(negedge clk);
        check(dut.motion.tick && !done, "last chance on LD15");
        reverse_at(16'h8000, 1);
        for (i = 14; i >= 0; i = i-1) travel(8, i);
        reverse_at(16'h0001, 2);
        travel(5, 1);
        reverse_at(16'h0002, 3); // Ранний разворот.
        button = 1; @(negedge clk); button = 0;
        repeat (3) @(negedge clk);
        check(position == 1 && score == 3, "second press blocked without a step");
        reverse_at(16'h0001, 4);
        for (i = 1; i < 16; i = i+1) travel(4, i);
        repeat (3) @(negedge clk); check(!done, "can still reverse");
        @(negedge clk);
        check(done && score == 4 && position == 16'h8000, "loss and result");
        $display("t=%0d ns RESULT pos=%h score=%0d", $time, position, score);
        button = 1; repeat (10) @(negedge clk); button = 0;
        check(done && score == 4 && position == 16'h8000, "hold until restart");
        start = 1; @(negedge clk); start = 0; @(negedge clk);
        check(!done && score == 0 && position == 1, "restart through INIT");
        travel(10, 1);
        // Вторая партия без ввода. Проверяем предел времени ожидания.
        i = 0;
        while (!done && i < 151) begin @(negedge clk); i = i+1; end
        check(done && i == 150 && score == 0, "exact loss after 16 periods");
        finish = 1; @(negedge clk); finish = 0;
        repeat (12) @(negedge clk);
        check(!done && position == 1 && score == 0, "finish returns to IDLE");
        start = 1; @(negedge clk); start = 0; travel(10, 1);
        rst = 1; @(negedge clk);
        check(!done && position == 1 && score == 0, "active reset");
        $display("t=%0d ns restart, finish, new start and reset OK", $time);
        if (errors == 0)
            $display("PASS tb_running_light: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_running_light: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
