`timescale 1ns / 1ps
`default_nettype none

// Ноль — к старшим разрядам. Разворот занимает один фронт.
module direction_reg (
    input  wire clk, rst, turn,
    output reg  direction
);
    always @(posedge clk) begin
        if (rst)       direction <= 1'b0;
        else if (turn) direction <= !direction;
    end
endmodule

`default_nettype wire
