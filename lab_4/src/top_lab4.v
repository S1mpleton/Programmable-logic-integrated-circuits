`timescale 1ns / 1ps
`default_nettype none

// Стенд автомата. ССИ показывает окончание, направление и ступень скорости.
module top_lab4 #(
    parameter integer STABLE = 1_000_000,
    parameter integer SCAN_DIV = 25_000
)(
    input  wire clk, rst_btn, start_btn, dir_btn, finish_btn,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);
    wire rst, start, button, finish, direction, done;
    wire [1:0] level;
    controls #(.STABLE(STABLE)) buttons (
        .clk(clk), .rst_btn(rst_btn), .start_btn(start_btn), .dir_btn(dir_btn),
        .rst(rst), .start_down(), .dir_down(), .start_pulse(start), .dir_pulse(button)
    );
    finish_filter #(.STABLE(STABLE)) finish_key (
        .clk(clk), .rst(rst), .finish_btn(finish_btn), .finish(finish)
    );
    game_motion motion (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .position(led), .level(level), .direction(direction),
        .clear(), .turn(), .save(), .done(done)
    );
    seg_driver #(.SCAN_DIV(SCAN_DIV)) display (
        .clk(clk), .rst(rst), .val({7'b0, done, 3'b0, direction, 2'b0, level}),
        .seg(seg), .an(an), .dp(dp)
    );
endmodule

`default_nettype wire
