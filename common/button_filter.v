`timescale 1ns / 1ps
`default_nettype none

// Два триггера синхронизации, подтверждение устойчивого уровня и детектор нажатия.
// Вход может быть асинхронным. На удержание формируется ровно один импульс.
module button_filter #(
    parameter integer STABLE = 1_000_000
)(
    input  wire clk,
    input  wire rst,
    input  wire raw,
    output reg  level,
    output reg  pressed
);
    localparam integer N = STABLE > 1 ? $clog2(STABLE) : 1;
    localparam integer LIMIT = STABLE - 1;
    (* ASYNC_REG = "TRUE" *) reg [1:0] sync;
    reg [N-1:0] count;
    always @(posedge clk) begin
        if (rst) sync <= 2'b00;
        else     sync <= {sync[0], raw};
    end

    always @(posedge clk) begin
        pressed <= 1'b0;
        if (rst) begin
            level <= 1'b0;
            count <= {N{1'b0}};
        end else if (sync[1] == level) begin
            count <= {N{1'b0}};
        end else if (count == LIMIT[N-1:0]) begin
            level <= sync[1];
            pressed <= sync[1];
            count <= {N{1'b0}};
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule

`default_nettype wire
