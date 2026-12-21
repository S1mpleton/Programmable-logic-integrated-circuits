`timescale 1ns / 1ps
`default_nettype none

// ССИ Basys3. Общий анод, активный ноль. seg[0] = a, seg[6] = g.
module seg_driver #(
    parameter integer SCAN_DIV = 25_000
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] val,
    output reg  [6:0]  seg,
    output reg  [3:0]  an,
    output wire        dp
);
    wire scan;
    reg [1:0] digit_sel;
    reg [3:0] nibble;
    assign dp = 1'b1;

    // 100 МГц / 25 000 / 4 = 1 кГц на один разряд.
    localparam integer SCAN_BITS = $clog2(SCAN_DIV + 1);
    tick_gen #(.BITS(SCAN_BITS)) refresh (
        .period(SCAN_DIV[SCAN_BITS-1:0]),
        .clk(clk), .rst(rst), .enable(1'b1), .tick(scan)
    );
    always @(posedge clk) begin
        if (rst)       digit_sel <= 2'd0;
        else if (scan) digit_sel <= digit_sel + 1'b1;
    end

    always @(*) begin
        case (digit_sel)
            2'd0: begin an = 4'b1110; nibble = val[3:0];   end
            2'd1: begin an = 4'b1101; nibble = val[7:4];   end
            2'd2: begin an = 4'b1011; nibble = val[11:8];  end
            2'd3: begin an = 4'b0111; nibble = val[15:12]; end
            default: begin an = 4'b1111; nibble = 4'd0; end
        endcase
    end

    always @(*) begin
        case (nibble)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;
        endcase
    end

endmodule

`default_nettype wire
