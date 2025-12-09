`timescale 1ns / 1ps

module vending_controller (
    input  wire        clk,
    input  wire        clr,
    input  wire [2:0]  btn,
    input  wire [3:0]  sw,

    output reg  [6:0]  balance_cents,
    output wire [6:0]  cost_cents_display,
    output wire        error_led,
    output reg  [3:0]  led,
    output wire        state_is_vend
);

    reg [2:0] btn_sync_0, btn_sync_1;
    reg [3:0] sw_sync_0,  sw_sync_1;

    always @(posedge clk) begin
        btn_sync_0 <= btn;
        btn_sync_1 <= btn_sync_0;
        sw_sync_0  <= sw;
        sw_sync_1  <= sw_sync_0;
    end

    wire [2:0] btn_level = btn_sync_1;
    wire [3:0] sw_level  = sw_sync_1;
    wire any_button = |btn_level;
    wire any_sw_on  = |sw_level;

    reg pressed;
    reg sel_stable_high;
    reg [2:0] sel_cnt;

    wire [6:0] coin_cents;
    coin_value_from_buttons u_coin (btn_level, coin_cents);

    // ---------------------------------------------------------
    // NEW: mask out already-purchased products for cost logic
    //      If LED[i] = 1, that product is already bought.
    //      We ignore its switch for cost/error calculation.
    // ---------------------------------------------------------
    wire [3:0] sw_for_cost = sw_level & ~led;

    wire [7:0] cost_cents_raw;
    wire       cost_error;

    // *** Use sw_for_cost instead of sw_level here ***
    cost_from_switches u_cost (
        .sw        (sw_for_cost),
        .cost_cents(cost_cents_raw),
        .cost_error(cost_error)
    );

    assign error_led = cost_error;
    assign cost_cents_display =
        (cost_cents_raw > 95) ? 95 : cost_cents_raw[6:0];

    wire can_vend = sel_stable_high &&
                    !cost_error &&
                    (cost_cents_raw > 0) &&
                    (balance_cents >= cost_cents_raw[6:0]);

    reg prev_can_vend;
    wire vend_request = can_vend && !prev_can_vend;

    localparam S_WAIT = 1'b0;
    localparam S_VEND = 1'b1;
    reg state, next_state;

    assign state_is_vend = (state == S_VEND);

    always @(*) begin
        next_state = state;
        if (state == S_WAIT && vend_request)
            next_state = S_VEND;
        else if (state == S_VEND)
            next_state = S_WAIT;
    end

    always @(posedge clk or posedge clr) begin
        if (clr) begin
            state           <= S_WAIT;
            balance_cents   <= 0;
            pressed         <= 0;
            led             <= 0;
            sel_cnt         <= 0;
            sel_stable_high <= 0;
            prev_can_vend   <= 0;
        end else begin
            state         <= next_state;
            prev_can_vend <= can_vend;

            // Selection must be stable high for a few cycles
            if (!any_sw_on) begin
                sel_stable_high <= 0;
                sel_cnt         <= 0;
            end else if (!sel_stable_high) begin
                if (sel_cnt == 4) begin
                    sel_stable_high <= 1;
                    sel_cnt         <= 0;
                end else begin
                    sel_cnt <= sel_cnt + 1;
                end
            end else begin
                sel_cnt <= 0;
            end

            case (state)
                S_WAIT: begin
                    // Button edge detection
                    if (!any_button)
                        pressed <= 0;

                    if (any_button && !pressed && coin_cents != 0) begin
                        if (balance_cents + coin_cents >= 95)
                            balance_cents <= 95;
                        else
                            balance_cents <= balance_cents + coin_cents;
                        pressed <= 1;
                    end

                    // LEDs follow switches: turning a product switch OFF
                    // clears its LED, so it can be purchased again later.
                    led <= led & sw_level;
                end

                S_VEND: begin
                    // Subtract the cost of *only the not-yet-purchased* products
                    balance_cents <= balance_cents - cost_cents_raw[6:0];

                    // Turn ON LEDs for any selected product(s),
                    // and keep any that were already on.
                    led <= led | sw_level;
                end
            endcase
        end
    end
endmodule
