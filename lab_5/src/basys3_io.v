`timescale 1ns / 1ps
`default_nettype none

// Интерфейсный IP. До захвата частоты Clocking Wizard игра находится в сбросе.
module basys3_io #(
    parameter integer STABLE = 1_000_000,
    parameter integer SCAN_DIV = 25_000
)(
    input  wire clk, locked, rst_btn, start_btn, dir_btn, finish_btn,
    input  wire [15:0] position,
    input  wire [7:0] score,
    input  wire done,
    output wire rst, start, button, finish,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);
    wire [11:0] digits;
    controls #(.STABLE(STABLE)) buttons (
        .clk(clk), .rst_btn(rst_btn || !locked), .start_btn(start_btn), .dir_btn(dir_btn),
        .rst(rst), .start_down(), .dir_down(), .start_pulse(start), .dir_pulse(button)
    );
    finish_filter #(.STABLE(STABLE)) finish_key (
        .clk(clk), .rst(rst), .finish_btn(finish_btn), .finish(finish)
    );
    score_bcd convert (.score(score), .digits(digits));
    seg_driver #(.SCAN_DIV(SCAN_DIV)) display (
        .clk(clk), .rst(rst), .val({4'd0, digits}), .seg(seg), .an(an), .dp()
    );
    assign led = position;
    // Точка у разряда единиц горит только после проигрыша.
    assign dp = !(done && !an[0]);
endmodule

`default_nettype wire
