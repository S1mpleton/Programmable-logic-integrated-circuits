`timescale 1ns / 1ps
`default_nettype none

// Замкнутый контур управления: автомат, позиция, направление и скорость.
module game_motion #(
    parameter integer WIDTH = 16,
    parameter [24:0] D0 = 25_000_000, D1 = 20_000_000,
                     D2 = 12_500_000, D3 = 10_000_000
)(
    input  wire clk, rst, start, button, finish,
    output wire [WIDTH-1:0] position,
    output wire [1:0] level,
    output wire direction, clear, turn, save, done
);
    wire border, running, tick, step;
    wire [24:0] period;

    game_fsm controller (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .tick(tick), .border(border), .clear(clear), .running(running),
        .step(step), .turn(turn), .save(save), .done(done)
    );
    direction_reg heading (.clk(clk), .rst(clear), .turn(turn), .direction(direction));
    shift_reg #(.WIDTH(WIDTH)) cursor (
        .clk(clk), .rst(clear), .tick(step), .direction(direction), .q(position)
    );
    border_det #(.WIDTH(WIDTH)) edge_check (
        .q(position), .direction(direction), .border(border)
    );
    speed_reg speed (.clk(clk), .rst(clear), .faster(turn), .level(level));
    speed_rom #(.D0(D0), .D1(D1), .D2(D2), .D3(D3)) rates (
        .level(level), .period(period)
    );
    // В REVERSE таймер очищается. Новый интервал отсчитывается целиком.
    tick_gen timer (.clk(clk), .rst(rst), .enable(running), .period(period), .tick(tick));
endmodule

`default_nettype wire
