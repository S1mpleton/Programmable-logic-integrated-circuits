`timescale 1ns / 1ps
`default_nettype none

// Функциональное ядро. Все управляющие входы, кроме rst, импульсные.
// Результат ограничен 255, чтобы переполнение не обнуляло удачную партию.
module running_light #(
    parameter integer WIDTH = 16,
    parameter [24:0] D0 = 25_000_000, D1 = 20_000_000,
                     D2 = 12_500_000, D3 = 10_000_000
)(
    input  wire clk, rst, start, button, finish,
    output wire [WIDTH-1:0] position,
    output wire [7:0] score,
    output wire done
);
    wire clear, turn, save;
    wire [7:0] current, saved;
    game_motion #(.WIDTH(WIDTH), .D0(D0), .D1(D1), .D2(D2), .D3(D3)) motion (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .position(position), .level(), .direction(), .clear(clear),
        .turn(turn), .save(save), .done(done)
    );
    result_cnt #(.WIDTH(8), .SATURATE(1)) counter (
        .clk(clk), .rst(clear), .inc(turn), .q(current)
    );
    result_reg #(.WIDTH(8)) snapshot (
        .clk(clk), .rst(clear), .save(save), .data(current), .saved(saved)
    );
    assign score = done ? saved : current;
endmodule

`default_nettype wire
