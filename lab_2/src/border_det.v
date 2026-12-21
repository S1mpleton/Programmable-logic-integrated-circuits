`timescale 1ns / 1ps
`default_nettype none

// Комбинационный детектор границы
// direction = 0 -> движемся к MSB (влево), граница q[WIDTH-1]
// direction = 1 -> движемся к LSB (вправо), граница q[0]
module border_det #(
    parameter WIDTH = 16
)(
    input  wire [WIDTH-1:0] q,
    input  wire             direction,
    output wire             border
);

    assign border = (direction == 1'b0) ? q[WIDTH-1] : q[0];

endmodule

`default_nettype wire
