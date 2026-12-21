`timescale 1ns / 1ps
`default_nettype none

// BTNU имитирует разворот. BTNL сохраняет текущий результат.
// ССИ показывает две пары HEX: текущий счёт и сохранённый результат.
module top_lab3 #(
    parameter integer STABLE = 1_000_000,
    parameter integer SCAN_DIV = 25_000
)(
    input  wire clk, rst_btn, start_btn, dir_btn,
    output wire [15:0] led,
    output wire [6:0] seg,
    output wire [3:0] an,
    output wire dp
);
    wire rst, inc, save, tick;
    wire [7:0] count, saved;
    wire [1:0] level;
    wire [24:0] period;
    reg blink;
    controls #(.STABLE(STABLE)) buttons (
        .clk(clk), .rst_btn(rst_btn), .start_btn(start_btn), .dir_btn(dir_btn),
        .rst(rst), .start_down(), .dir_down(), .start_pulse(inc), .dir_pulse(save)
    );
    result_cnt #(.SATURATE(1)) score (.clk(clk), .rst(rst), .inc(inc), .q(count));
    result_reg snapshot (.clk(clk), .rst(rst), .save(save), .data(count), .saved(saved));
    speed_reg speed (.clk(clk), .rst(rst), .faster(inc), .level(level));
    speed_rom table_speed (.level(level), .period(period));
    tick_gen timer (.clk(clk), .rst(rst), .enable(1'b1), .period(period), .tick(tick));
    always @(posedge clk) begin
        if (rst)       blink <= 1'b0;
        else if (tick) blink <= !blink;
    end
    assign led = {blink, 11'b0, (4'b0001 << level)};
    seg_driver #(.SCAN_DIV(SCAN_DIV)) display (
        .clk(clk), .rst(rst), .val({count, saved}), .seg(seg), .an(an), .dp(dp)
    );
endmodule

`default_nettype wire
