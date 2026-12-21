`timescale 1ns / 1ps

module top_lab2 (
    input  wire        clk,        // 100 МГц
    input  wire        rst_btn,    // btnC — сброс
    input  wire        start_btn,  // btnU — старт/разрешение
    input  wire        dir_btn,    // btnL — направление
    output wire [15:0] led,
    output wire [6:0]  seg,
    output wire [3:0]  an,
    output wire        dp
);

    // Синхронизация кнопки направления
    reg [1:0] btn_sync;
    always @(posedge clk) btn_sync <= {btn_sync[0], dir_btn};
    wire dir = btn_sync[1];

    wire        tick;
    wire        border;
    wire [15:0] q;
    wire [7:0]  result;

    // tick_gen: DIV=25_000_000 -> 4 Гц
    tick_gen #(.DIV(25_000_000)) u_tick (
        .clk    (clk),
        .rst    (rst_btn),
        .enable (start_btn),
        .tick   (tick)
    );

    // shift_reg
    shift_reg #(.WIDTH(16)) u_shift (
        .clk       (clk),
        .rst       (rst_btn),
        .tick      (tick),
        .direction (dir),
        .q         (q)
    );

    // border_det
    border_det #(.WIDTH(16)) u_border (
        .q         (q),
        .direction (dir),
        .border    (border)
    );

    // result_cnt: считаем развороты
    result_cnt #(.WIDTH(8)) u_cnt (
        .clk (clk),
        .rst (rst_btn),
        .inc (dir && !border),
        .q   (result)
    );

    assign led = q;

    // ССИ: выводим result
    seg_driver u_seg (
        .clk (clk),
        .rst (rst_btn),
        .val ({8'd0, result}),
        .seg (seg),
        .an  (an),
        .dp  (dp)
    );

endmodule