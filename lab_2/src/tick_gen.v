`timescale 1ns / 1ps

module tick_gen #(
    parameter DIV = 25_000_000   // 100 МГц / 25e6 = 4 Гц
)(
    input  wire clk,
    input  wire rst,
    input  wire enable,
    output reg  tick
);

    reg [31:0] cnt;

    always @(posedge clk) begin
        if (rst) begin
            cnt  <= 32'd0;
            tick <= 1'b0;
        end else if (enable) begin
            if (cnt == DIV - 1) begin
                cnt  <= 32'd0;
                tick <= 1'b1;
            end else begin
                cnt  <= cnt + 1'b1;
                tick <= 1'b0;
            end
        end else begin
            tick <= 1'b0;
        end
    end

endmodule