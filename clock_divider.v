`timescale 1ns / 1ps

module clock_divider #(
    parameter DIV_COUNT = 100_000  // default ~500 Hz from 100 MHz
)(
    input  wire clk,      // 100 MHz input clock
    input  wire clr,
    output reg  slow_clk  // divided-down clock
);

    reg [31:0] count;

    always @(posedge clk or posedge clr) begin
        if (clr) begin
            count    <= 32'd0;
            slow_clk <= 1'b0;
        end else begin
            if (count == DIV_COUNT - 1) begin
                count    <= 32'd0;
                slow_clk <= ~slow_clk;  // toggle slow clock
            end else begin
                count <= count + 1;
            end
        end
    end

endmodule
