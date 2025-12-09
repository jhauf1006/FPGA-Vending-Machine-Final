`timescale 1ns / 1ps

module cents_to_bcd_0_to_95 (
    input  wire [6:0] cents,
    output reg  [3:0] tens,
    output reg  [3:0] ones
);

    always @(*) begin
        case (cents)
            7'd0:  begin tens=4'd0; ones=4'd0; end
            7'd5:  begin tens=4'd0; ones=4'd5; end
            7'd10: begin tens=4'd1; ones=4'd0; end
            7'd15: begin tens=4'd1; ones=4'd5; end
            7'd20: begin tens=4'd2; ones=4'd0; end
            7'd25: begin tens=4'd2; ones=4'd5; end
            7'd30: begin tens=4'd3; ones=4'd0; end
            7'd35: begin tens=4'd3; ones=4'd5; end
            7'd40: begin tens=4'd4; ones=4'd0; end
            7'd45: begin tens=4'd4; ones=4'd5; end
            7'd50: begin tens=4'd5; ones=4'd0; end
            7'd55: begin tens=4'd5; ones=4'd5; end
            7'd60: begin tens=4'd6; ones=4'd0; end
            7'd65: begin tens=4'd6; ones=4'd5; end
            7'd70: begin tens=4'd7; ones=4'd0; end
            7'd75: begin tens=4'd7; ones=4'd5; end
            7'd80: begin tens=4'd8; ones=4'd0; end
            7'd85: begin tens=4'd8; ones=4'd5; end
            7'd90: begin tens=4'd9; ones=4'd0; end
            7'd95: begin tens=4'd9; ones=4'd5; end
            default: begin tens=4'd0; ones=4'd0; end
        endcase
    end

endmodule
