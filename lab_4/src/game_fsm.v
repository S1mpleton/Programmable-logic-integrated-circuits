`timescale 1ns / 1ps
`default_nettype none

// Синхронный автомат. start, button и finish — события длительностью один такт.
// На последнем допустимом такте кнопка имеет приоритет над проигрышем.
module game_fsm (
    input  wire clk, rst, start, button, finish, tick, border,
    output wire running,
    output reg  clear, step, turn, save, done
);
    localparam [2:0] IDLE = 3'd0, RUN = 3'd1, REVERSE = 3'd2,
                     RESULT = 3'd3, INIT = 3'd4;
    reg [2:0] state, next_state;
    // До первого шага и сразу после разворота очки на месте не начисляются.
    reg moved;
    wire accept = button && moved;
    // Отдельное разрешение таймера не зависит от его выхода tick.
    assign running = !rst && (state == RUN);

    always @(posedge clk) begin
        if (rst) state <= IDLE;
        else     state <= next_state;

        if (rst || clear || turn) moved <= 1'b0;
        else if (step)            moved <= 1'b1;
    end

    always @(*) begin
        next_state = state;
        case (state)
            IDLE:    if (start) next_state = RUN;
            RUN:     if (accept)              next_state = REVERSE;
                     else if (tick && border) next_state = RESULT;
            REVERSE: next_state = RUN;
            RESULT:  if (finish)     next_state = IDLE;
                     else if (start) next_state = INIT;
            INIT:    next_state = RUN;
            default: next_state = IDLE;
        endcase
    end

    // Мили: step и save зависят и от состояния, и от входных событий.
    always @(*) begin
        clear = 1'b0;
        step = 1'b0;
        turn = 1'b0;
        save = 1'b0;
        done = 1'b0;
        if (rst) clear = 1'b1;
        else begin
            case (state)
                IDLE, INIT: clear = 1'b1;
                RUN: begin
                    step = tick && !border && !accept;
                    save = tick &&  border && !accept;
                end
                REVERSE: turn = 1'b1;
                RESULT: begin
                    done = 1'b1;
                    clear = finish;
                end
                default: clear = 1'b1;
            endcase
        end
    end
endmodule

`default_nettype wire
