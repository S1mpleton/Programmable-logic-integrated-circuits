`timescale 1ns / 1ps
`default_nettype none

// Фиксирует число разворотов в момент завершения партии.
module result_reg #(
    parameter integer WIDTH = 8
)(
    input  wire clk, rst, save,
    input  wire [WIDTH-1:0] data,
    output reg  [WIDTH-1:0] saved
);
    always @(posedge clk) begin
        if (rst)       saved <= {WIDTH{1'b0}};
        else if (save) saved <= data;
    end
endmodule

`default_nettype wire
