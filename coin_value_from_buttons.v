`timescale 1ns / 1ps

module coin_value_from_buttons (
    input  wire [2:0] btn,
    output reg  [6:0] coin_cents
);
    always @(*) begin
        case (btn)
            3'b001: coin_cents = 7'd5;     // nickel
            3'b010: coin_cents = 7'd10;    // dime
            3'b100: coin_cents = 7'd25;    // quarter
            default: coin_cents = 7'd0;
        endcase
    end
endmodule
