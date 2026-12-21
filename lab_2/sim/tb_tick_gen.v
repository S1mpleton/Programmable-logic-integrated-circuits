`timescale 1ns / 1ns

module tb_tick_gen #(parameter DIV = 8)();

    reg  clk = 0;
    reg  rst = 1;
    reg  enable = 0;
    wire tick;

    integer errors;
    integer tick_count;

    tick_gen #(.DIV(DIV)) DUT (
        .clk    (clk),
        .rst    (rst),
        .enable (enable),
        .tick   (tick)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (tick) tick_count = tick_count + 1;
    end

    initial begin
        errors = 0;
        tick_count = 0;

        // 1. Сброс
        @(negedge clk); rst = 1;
        @(negedge clk); rst = 0;

        // 2. enable = 0 -> tick не должен появляться
        repeat (DIV * 3) @(posedge clk);
        if (tick_count != 0) begin
            $display("ERROR: tick appeared while enable=0");
            errors = errors + 1;
        end

        // 3. enable = 1 -> tick каждые DIV тактов
        @(negedge clk); enable = 1;
        repeat (DIV * 5) @(posedge clk);
        if (tick_count < 4 || tick_count > 6) begin
            $display("ERROR: tick_count=%0d expected ~5", tick_count);
            errors = errors + 1;
        end

        // 4. Проверка остановки
        @(posedge clk); #1;
        @(posedge clk); #1
        @(posedge clk); #1
        @(negedge clk); enable = 0;
        tick_count = 0;
        repeat (DIV * 3) @(posedge clk);
        if (tick_count != 0) begin
            $display("ERROR: tick appeared after enable=0");
            errors = errors + 1;
        end

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule