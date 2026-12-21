`timescale 1ns / 1ns

module tb_result_cnt #(parameter WIDTH = 4)();

    reg              clk = 0;
    reg              rst = 1;
    reg              inc = 0;
    wire [WIDTH-1:0] q;

    integer errors;

    result_cnt #(.WIDTH(WIDTH)) DUT (
        .clk (clk),
        .rst (rst),
        .inc (inc),
        .q   (q)
    );

    always #5 clk = ~clk;

    task do_inc;
        begin
            @(negedge clk); inc = 1;
            @(negedge clk); inc = 0;
        end
    endtask
integer i;
    initial begin
        errors = 0;

        // 1. Сброс
        @(negedge clk); rst = 1;
        @(negedge clk); rst = 0;
        if (q !== 0) begin
            $display("ERROR: reset q=%0d expected=0", q);
            errors = errors + 1;
        end

        // 2. Серия инкрементов
        for (i = 1; i <= 10; i = i + 1) begin
            do_inc();
            if (q !== i[WIDTH-1:0]) begin
                $display("ERROR: inc %0d q=%0d", i, q);
                errors = errors + 1;
            end
        end

        // 3. Переполнение
        rst = 1; @(negedge clk); rst = 0;
        for (i = 0; i < (1 << WIDTH); i = i + 1) do_inc();
        if (q !== 0) begin
            $display("ERROR: overflow q=%0d expected=0", q);
            errors = errors + 1;
        end

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule