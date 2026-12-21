`timescale 1ns / 1ps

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
            if (direction == 1'b0)
                q <= {q[WIDTH-2:0], 1'b0};         // сдвиг влево
            else
                q <= {1'b0, q[WIDTH-1:1]};         // сдвиг вправо
        end
    end

endmodule