`timescale 1ns / 1ps

module result_cnt #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             inc,
    output reg  [WIDTH-1:0] q
);

    always @(posedge clk) begin
        if (rst)
            q <= {WIDTH{1'b0}};
        else if (inc)
            q <= q + 1'b1;
    end

endmodule 