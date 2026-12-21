`timescale 1ns / 1ps
`default_nettype none

// Структурный эквивалент Block Design для моделирования и сборки без IP.
// Здесь используется штатный генератор Basys3 100 МГц, без умножения и деления.
module top_lab5 #(
    parameter integer STABLE = 1_000_000,
    parameter integer SCAN_DIV = 25_000,
    parameter [24:0] D0 = 25_000_000, D1 = 20_000_000,
                     D2 = 12_500_000, D3 = 10_000_000
)(
    input  wire clk, rst_btn, start_btn, dir_btn, finish_btn,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);
    wire rst, start, button, finish, done;
    wire [7:0] score;
    wire [15:0] position;
    basys3_io #(.STABLE(STABLE), .SCAN_DIV(SCAN_DIV)) panel (
        .clk(clk), .locked(1'b1), .rst_btn(rst_btn), .start_btn(start_btn),
        .dir_btn(dir_btn), .finish_btn(finish_btn),
        .position(position), .score(score), .done(done),
        .rst(rst), .start(start), .button(button), .finish(finish),
        .led(led), .seg(seg), .an(an), .dp(dp)
    );
    running_light #(.D0(D0), .D1(D1), .D2(D2), .D3(D3)) game (
        .clk(clk), .rst(rst), .start(start), .button(button), .finish(finish),
        .position(position), .score(score), .done(done)
    );
endmodule

`default_nettype wire
