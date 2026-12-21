`timescale 1ns / 1ps
`default_nettype none

// Двоичный код 0...255 -> три десятичные цифры методом сдвига с поправкой.
module score_bcd (
    input  wire [7:0] score,
    output reg [11:0] digits
);
    integer i;
    always @(*) begin
        digits = 12'd0;
        for (i = 7; i >= 0; i = i - 1) begin
            if (digits[3:0] >= 5) digits[3:0] = digits[3:0] + 4'd3;
            if (digits[7:4] >= 5) digits[7:4] = digits[7:4] + 4'd3;
            digits = {digits[10:0], score[i]};
        end
    end
endmodule

`default_nettype wire
