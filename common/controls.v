`timescale 1ns / 1ps
`default_nettype none

// Общий входной тракт для четырёх лабораторных работ.
// BTNC удерживает схему в сбросе до устойчивого отпускания.
module controls #(
    parameter integer STABLE = 1_000_000
)(
    input  wire clk, rst_btn, start_btn, dir_btn,
    output wire rst, start_down, dir_down, start_pulse, dir_pulse
);
    // В Artix-7 триггеры без заданного INIT запускаются с нулём.
    // Два такта синхронизации и третий для начального сброса.
    (* ASYNC_REG = "TRUE" *) reg [2:0] released;
    always @(posedge clk)
        released <= {released[1:0], !rst_btn};

    localparam integer N = STABLE > 1 ? $clog2(STABLE) : 1;
    localparam integer LIMIT = STABLE - 1;
    reg [N-1:0] count;
    reg ready;
    always @(posedge clk) begin
        if (!released[2]) begin
            ready <= 1'b0;
            count <= {N{1'b0}};
        end else if (!ready) begin
            if (count == LIMIT[N-1:0]) ready <= 1'b1;
            else count <= count + 1'b1;
        end
    end
    assign rst = !released[2] || !ready;

    button_filter #(.STABLE(STABLE)) up (
        .clk(clk), .rst(rst), .raw(start_btn), .level(start_down), .pressed(start_pulse)
    );
    button_filter #(.STABLE(STABLE)) left (
        .clk(clk), .rst(rst), .raw(dir_btn), .level(dir_down), .pressed(dir_pulse)
    );
endmodule

`default_nettype wire
