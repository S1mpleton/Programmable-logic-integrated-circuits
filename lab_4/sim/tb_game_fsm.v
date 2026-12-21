`timescale 1ns / 1ps
`default_nettype none

module tb_game_fsm;
    reg clk = 1'b0;
    always #5 clk = !clk;
    integer errors = 0;
    integer checks = 0;
    localparam [2:0] IDLE=0, RUN=1, REVERSE=2, RESULT=3, INIT=4;
    reg rst = 1, start = 0, button = 0, finish = 0, tick = 0, border = 0;
    wire running, clear, step, turn, save, done;
    wire [5:0] commands = {clear, running, step, turn, save, done};
    game_fsm dut (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .tick(tick), .border(border), .running(running), .clear(clear),
        .step(step), .turn(turn), .save(save), .done(done)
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

    function [8*7-1:0] state_name;
        input [2:0] value;
        begin
            case (value)
                IDLE:    state_name = "IDLE";
                RUN:     state_name = "RUN";
                REVERSE: state_name = "REVERSE";
                RESULT:  state_name = "RESULT";
                INIT:    state_name = "INIT";
                default: state_name = "BAD";
            endcase
        end
    endfunction

    task cycle;
        input [5:0] stimulus, expected;
        input [2:0] target;
        begin
            {rst, start, button, finish, tick, border} = stimulus;
            #2;
            check(commands == expected, "output vector before clock");
            check(!(step && (turn || save)) && !(turn && save), "exclusive commands");
            $display("t=%0d ns %0s in=%b out=%b", $time, state_name(dut.state),
                     stimulus, commands);
            @(negedge clk);
            check(dut.state == target, "state after clock");
        end
    endtask

`ifdef TRACE
    initial begin
        $dumpfile("tb_game_fsm.vcd");
        $dumpvars(0, tb_game_fsm);
    end
`endif
    initial begin
        #100000;
        $display("FAIL tb_game_fsm: timeout");
        $finish;
    end

    initial begin
        @(negedge clk); check(dut.state == IDLE, "initial reset");
        // Входы: rst start button finish tick border. Выходы см. commands.
        cycle(6'b000000, 6'b100000, IDLE);
        cycle(6'b010000, 6'b100000, RUN);
        cycle(6'b001000, 6'b010000, RUN); // До первого шага.
        cycle(6'b000010, 6'b011000, RUN);
        cycle(6'b001011, 6'b010000, REVERSE); // Успели на границе.
        cycle(6'b000001, 6'b000100, RUN);
        cycle(6'b001000, 6'b010000, RUN); // Двойной ввод.
        cycle(6'b000010, 6'b011000, RUN);
        cycle(6'b001000, 6'b010000, REVERSE);
        cycle(6'b000000, 6'b000100, RUN);
        cycle(6'b000010, 6'b011000, RUN);
        cycle(6'b000001, 6'b010000, RUN); // Край без tick.
        cycle(6'b000011, 6'b010010, RESULT);
        cycle(6'b001011, 6'b000001, RESULT);
        cycle(6'b010000, 6'b000001, INIT);
        cycle(6'b000000, 6'b100000, RUN);
        cycle(6'b000010, 6'b011000, RUN);
        cycle(6'b111111, 6'b100000, IDLE); // Сброс из RUN.
        cycle(6'b010000, 6'b100000, RUN);
        cycle(6'b000010, 6'b011000, RUN);
        cycle(6'b000011, 6'b010010, RESULT);
        cycle(6'b010100, 6'b100001, IDLE); // finish старше start.
        // Временное внесение недопустимого кода только в симуляторе.
        force dut.state = 3'b111;
        #1; check(commands == 6'b100000, "illegal state safe outputs");
        release dut.state;
        @(negedge clk); check(dut.state == IDLE, "illegal state recovery");
        if (errors == 0)
            $display("PASS tb_game_fsm: %0d checks, 0 errors", checks);
        else
            $display("FAIL tb_game_fsm: %0d checks, %0d errors", checks, errors);
        $finish;
    end
endmodule

`default_nettype wire
