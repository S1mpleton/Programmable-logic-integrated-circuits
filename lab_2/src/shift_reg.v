`timescale 1ns / 1ps
`default_nettype none

// WIDTH >= 2. Защита от выталкивания единственной единицы за край.
module shift_reg #(
    parameter WIDTH = 16
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             tick,
    input  wire             direction,
    output reg  [WIDTH-1:0] q
);

    always @(posedge clk) begin
        if (rst) begin
            q <= {{(WIDTH-1){1'b0}}, 1'b1};       // сброс в позицию 0
        end else if (tick) begin
            if (!direction && !q[WIDTH-1])
                q <= {q[WIDTH-2:0], 1'b0};         // сдвиг влево
            else if (direction && !q[0])
                q <= {1'b0, q[WIDTH-1:1]};         // сдвиг вправо
        end
    end

endmodule

`default_nettype wire
