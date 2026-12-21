`timescale 1ns / 1ps
`default_nettype none

// Счётчик с переполнением по модулю 2^WIDTH или насыщением (SATURATE=1). На одно событие подаётся один inc.
module result_cnt #(
    parameter WIDTH = 8,
    parameter SATURATE = 0
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             inc,
    output reg  [WIDTH-1:0] q
);

    always @(posedge clk) begin
        if (rst)
            q <= {WIDTH{1'b0}};
        else if (inc && !((SATURATE != 0) && (&q)))
            q <= q + 1'b1;
    end

endmodule

`default_nettype wire
