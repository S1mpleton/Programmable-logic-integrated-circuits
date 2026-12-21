`timescale 1ns / 1ps
`default_nettype none

// Программируемый делитель. period задаёт число тактов до очередного шага.
// На остановке фаза обнуляется. Для period=0 и 1 разрешён каждый фронт.
module tick_gen #(
    parameter integer BITS = 25
)(
    input  wire clk, rst, enable,
    input  wire [BITS-1:0] period,
    output wire tick
);
    reg [BITS-1:0] cnt;
    wire [BITS-1:0] last_count = period - 1'b1;
    assign tick = enable && !rst && ((period == 0) || (cnt >= last_count));

    always @(posedge clk) begin
        if (rst || !enable || tick)
            cnt <= {BITS{1'b0}};
        else
            cnt <= cnt + 1'b1;
    end
endmodule

`default_nettype wire
