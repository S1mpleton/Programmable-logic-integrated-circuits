`timescale 1ns / 1ps
`default_nettype none

// Асинхронное ПЗУ 4 x BITS. На Basys3 при 100 МГц получаем 4, 5, 8, 10 Гц.
// В тестбенче коэффициенты можно уменьшить без изменения логики.
module speed_rom #(
    parameter integer BITS = 25,
    parameter [BITS-1:0] D0 = 25_000_000,
    parameter [BITS-1:0] D1 = 20_000_000,
    parameter [BITS-1:0] D2 = 12_500_000,
    parameter [BITS-1:0] D3 = 10_000_000
)(
    input  wire [1:0] level,
    output reg  [BITS-1:0] period
);
    always @(*) begin
        case (level)
            2'd0: period = D0;
            2'd1: period = D1;
            2'd2: period = D2;
            2'd3: period = D3;
            default: period = D0;
        endcase
    end
endmodule

`default_nettype wire
