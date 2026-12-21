`timescale 1ns / 1ps
`default_nettype none

// Последняя ступень сохраняется до сброса.
module speed_reg (
    input  wire clk, rst, faster,
    output reg [1:0] level
);
    always @(posedge clk) begin
        if (rst)                        level <= 2'd0;
        else if (faster && level != 3)  level <= level + 1'b1;
    end
endmodule

`default_nettype wire
