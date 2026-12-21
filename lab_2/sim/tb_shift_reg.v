`timescale 1ns / 1ns

module tb_shift_reg #(parameter WIDTH = 16)();

    reg              clk = 0;
    reg              rst = 1;
    reg              tick = 0;
    reg              direction = 0;
    wire [WIDTH-1:0] q;

    integer errors;
    reg [WIDTH-1:0] expected;

    shift_reg #(.WIDTH(WIDTH)) DUT (
        .clk       (clk),
        .rst       (rst),
        .tick      (tick),
        .direction (direction),
        .q         (q)
    );

    always #5 clk = ~clk;

    task do_tick;
        begin
            @(negedge clk); tick = 1;
            @(negedge clk); tick = 0;
        end
    endtask
integer i;
    initial begin
        errors = 0;

        // 1. Сброс
        @(negedge clk); rst = 1;
        @(negedge clk); rst = 0;
        expected = {{(WIDTH-1){1'b0}}, 1'b1};
        if (q !== expected) begin
            $display("ERROR: reset q=%b expected=%b", q, expected);
            errors = errors + 1;
        end

        // 2. Сдвиг влево до границы
        direction = 0;
        for (i = 1; i < WIDTH; i = i + 1) begin
            do_tick();
            expected = {{(WIDTH-1){1'b0}}, 1'b1} << i;
            if (q !== expected) begin
                $display("ERROR: left shift i=%0d q=%b expected=%b", i, q, expected);
                errors = errors + 1;
            end
        end

        // 3. Сдвиг вправо до границы
        direction = 1;
        for (i = WIDTH-2; i >= 0; i = i - 1) begin
            do_tick();
            expected = {{(WIDTH-1){1'b0}}, 1'b1} << i;
            if (q !== expected) begin
                $display("ERROR: right shift i=%0d q=%b expected=%b", i, q, expected);
                errors = errors + 1;
            end
        end

        // 4. tick без сдвига не меняет состояние
        tick = 0;
        @(negedge clk);
        if (q !== expected) begin
            $display("ERROR: no tick changed q");
            errors = errors + 1;
        end

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule