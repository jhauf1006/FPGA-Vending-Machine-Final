`timescale 1ns / 1ps

module cost_from_switches (
    input  wire [3:0] sw,
    output reg  [7:0] cost_cents,
    output reg        cost_error
);

    always @(*) begin
        cost_cents = 8'd0;
        cost_error = 1'b0;

        case (sw)
            4'b0000: begin cost_cents = 8'd0;   cost_error = 1'b0; end
            4'b0001: begin cost_cents = 8'd25;  cost_error = 1'b0; end
            4'b0010: begin cost_cents = 8'd50;  cost_error = 1'b0; end
            4'b0011: begin cost_cents = 8'd75;  cost_error = 1'b0; end
            4'b0100: begin cost_cents = 8'd65;  cost_error = 1'b0; end
            4'b0101: begin cost_cents = 8'd90;  cost_error = 1'b0; end
            4'b0110: begin cost_cents = 8'd115; cost_error = 1'b1; end
            4'b0111: begin cost_cents = 8'd140; cost_error = 1'b1; end
            4'b1000: begin cost_cents = 8'd80;  cost_error = 1'b0; end
            4'b1001: begin cost_cents = 8'd105; cost_error = 1'b1; end
            4'b1010: begin cost_cents = 8'd130; cost_error = 1'b1; end
            4'b1011: begin cost_cents = 8'd155; cost_error = 1'b1; end
            4'b1100: begin cost_cents = 8'd145; cost_error = 1'b1; end
            4'b1101: begin cost_cents = 8'd170; cost_error = 1'b1; end
            4'b1110: begin cost_cents = 8'd195; cost_error = 1'b1; end
            4'b1111: begin cost_cents = 8'd220; cost_error = 1'b1; end
        endcase
    end

endmodule
