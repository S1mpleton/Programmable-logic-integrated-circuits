`timescale 1ns / 1ps
`default_nettype none

// Стенд ЛР2. BTNU удерживают для движения, BTNL выбирает направление.
module top_lab2 #(
    parameter integer DIV = 25_000_000,
    parameter integer STABLE = 1_000_000,
    parameter integer SCAN_DIV = 25_000
)(
    input  wire clk, rst_btn, start_btn, dir_btn,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);
    wire rst, enable, dir, tick, border;
    wire [7:0] result;
    reg last_dir;
    controls #(.STABLE(STABLE)) buttons (
        .clk(clk), .rst_btn(rst_btn), .start_btn(start_btn), .dir_btn(dir_btn),
        .rst(rst), .start_down(enable), .dir_down(dir),
        .start_pulse(), .dir_pulse()
    );
    localparam integer BITS = $clog2(DIV + 1);
    tick_gen #(.BITS(BITS)) u_tick (
        .period(DIV[BITS-1:0]),
        .clk(clk), .rst(rst), .enable(enable), .tick(tick)
    );
    border_det u_border (.q(led), .direction(dir), .border(border));
    wire step = tick && !border;
    shift_reg u_shift (
        .clk(clk), .rst(rst), .tick(step), .direction(dir), .q(led)
    );
    // Считаем только фактически выполненные смены направления.
    always @(posedge clk) begin
        if (rst)       last_dir <= 1'b0;
        else if (step) last_dir <= dir;
    end
    result_cnt u_cnt (
        .clk(clk), .rst(rst), .inc(step && (dir != last_dir)), .q(result)
    );
    seg_driver #(.SCAN_DIV(SCAN_DIV)) u_seg (
        .clk(clk), .rst(rst), .val({8'd0, result}), .seg(seg), .an(an), .dp(dp)
    );
endmodule

`default_nettype wire
