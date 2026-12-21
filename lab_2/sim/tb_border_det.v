`timescale 1ns / 1ns

module tb_border_det #(parameter WIDTH = 16)();

    reg  [WIDTH-1:0] q;
    reg              direction;
    wire             border;

    integer i;
    integer errors;
    reg     expected;

    border_det #(.WIDTH(WIDTH)) DUT (
        .q         (q),
        .direction (direction),
        .border    (border)
    );

    initial begin
        errors = 0;

        // 1. Граница при движении влево
        q = {1'b1, {(WIDTH-1){1'b0}}}; direction = 1'b0; #10;
        expected = 1'b1;
        if (border !== expected) begin
            $display("ERROR: dir=0, q[MSB]=1, border=%b expected=%b", border, expected);
            errors = errors + 1;
        end

        // 2. Не граница при движении влево
        q = {1'b0, {(WIDTH-2){1'b0}}, 1'b1}; direction = 1'b0; #10;
        expected = 1'b0;
        if (border !== expected) begin
            $display("ERROR: dir=0, q[MSB]=0, border=%b expected=%b", border, expected);
            errors = errors + 1;
        end

        // 3. Граница при движении вправо
        q = {{(WIDTH-1){1'b0}}, 1'b1}; direction = 1'b1; #10;
        expected = 1'b1;
        if (border !== expected) begin
            $display("ERROR: dir=1, q[LSB]=1, border=%b expected=%b", border, expected);
            errors = errors + 1;
        end

        // 4. Не граница при движении вправо
        q = {1'b1, {(WIDTH-1){1'b0}}}; direction = 1'b1; #10;
        expected = 1'b0;
        if (border !== expected) begin
            $display("ERROR: dir=1, q[LSB]=0, border=%b expected=%b", border, expected);
            errors = errors + 1;
        end

        // 5. Полный перебор всех one-hot позиций
        for (i = 0; i < WIDTH; i = i + 1) begin
            q = {{(WIDTH-1){1'b0}}, 1'b1} << i;
            direction = 1'b0; #10;
            expected = (i == WIDTH-1);
            if (border !== expected) begin
                $display("ERROR: dir=0, pos=%0d, border=%b expected=%b", i, border, expected);
                errors = errors + 1;
            end
            direction = 1'b1; #10;
            expected = (i == 0);
            if (border !== expected) begin
                $display("ERROR: dir=1, pos=%0d, border=%b expected=%b", i, border, expected);
                errors = errors + 1;
            end
        end

        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end

endmodule