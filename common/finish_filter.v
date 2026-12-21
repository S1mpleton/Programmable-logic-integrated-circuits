`timescale 1ns / 1ps
`default_nettype none

// BTND — возврат из RESULT в IDLE.
module finish_filter #(
    parameter integer STABLE = 1_000_000
)(
    input wire clk, rst, finish_btn,
    output wire finish
);
    button_filter #(.STABLE(STABLE)) down (
        .clk(clk), .rst(rst), .raw(finish_btn), .level(), .pressed(finish)
    );
endmodule

`default_nettype wire
