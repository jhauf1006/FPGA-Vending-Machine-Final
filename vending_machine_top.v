`timescale 1ns / 1ps

module vending_machine_top (
    input  wire        clk,     // 100 MHz FPGA clock
    input  wire        clr,     // reset (BTNC)
    input  wire [2:0]  btn,     // coin buttons
    input  wire [3:0]  sw,      // product select switches

    // 7-segment display
    output wire [3:0]  an,
    output wire [6:0]  ca,

    // product LEDs and error LED
    output wire [3:0]  led,
    output wire        error_led,

    // Pmod OLED signals
    output wire        CS,
    output wire        SDIN,
    output wire        SCLK,
    output wire        DC,
    output wire        RES,
    output wire        VBAT,
    output wire        VDD
);

    // ---------------------------------------------------------
    // Slow clock for vending + OLED refresh
    // ---------------------------------------------------------
    wire slow_clk;

    clock_divider #(
        .DIV_COUNT(100_000)   // ~500 Hz
    ) u_div (
        .clk(clk),
        .clr(clr),
        .slow_clk(slow_clk)
    );

    // ---------------------------------------------------------
    // Vending controller
    // ---------------------------------------------------------
    wire [6:0] balance_cents;
    wire [6:0] cost_cents_display;
    wire       state_is_vend;   // 1-cycle pulse when a product is purchased

    vending_controller u_ctrl (
        .clk(slow_clk),
        .clr(clr),
        .btn(btn),
        .sw(sw),
        .balance_cents(balance_cents),
        .cost_cents_display(cost_cents_display),
        .error_led(error_led),
        .led(led),
        .state_is_vend(state_is_vend)
    );

    // ---------------------------------------------------------
    // Binary → BCD for 7-seg
    // ---------------------------------------------------------
    wire [3:0] bal_tens, bal_ones;
    wire [3:0] cost_tens, cost_ones;

    cents_to_bcd_0_to_95 u_bal_bcd (
        .cents(balance_cents),
        .tens(bal_tens),
        .ones(bal_ones)
    );

    cents_to_bcd_0_to_95 u_cost_bcd (
        .cents(cost_cents_display),
        .tens(cost_tens),
        .ones(cost_ones)
    );

    // ---------------------------------------------------------
    // 7-seg display driver
    // ---------------------------------------------------------
    four_digit_seven_segment_display u_disp (
        .clk(clk),
        .clr(clr),
        .dig1(bal_ones),
        .dig2(bal_tens),
        .dig3(cost_ones),
        .dig4(cost_tens),
        .an(an),
        .ca(ca)
    );

    // ---------------------------------------------------------
    // OLED ASCII Numbers
    // ---------------------------------------------------------
    wire [7:0] bal_tens_ascii  = 8'h30 + bal_tens;
    wire [7:0] bal_ones_ascii  = 8'h30 + bal_ones;
    wire [7:0] cost_tens_ascii = 8'h30 + cost_tens;
    wire [7:0] cost_ones_ascii = 8'h30 + cost_ones;

    // =========================================================
    // Vending animation timing (multi-cycle window)
    // =========================================================
    reg        vend_active;
    reg [10:0] vend_timer;

    // ~3 seconds at ~500 Hz (adjust if you want)
    localparam integer VEND_DURATION = 11'd1500;

    always @(posedge slow_clk or posedge clr) begin
        if (clr) begin
            vend_active <= 1'b0;
            vend_timer  <= 11'd0;
        end else begin
            if (state_is_vend) begin
                vend_active <= 1'b1;
                vend_timer  <= VEND_DURATION;
            end else if (vend_active) begin
                if (vend_timer > 0)
                    vend_timer <= vend_timer - 11'd1;
                else
                    vend_active <= 1'b0;
            end
        end
    end

    // =========================================================
    // Arrow-like animation: "VENDING", "VENDING>", "VENDING>>", "VENDING>>>"
    // =========================================================
    reg [7:0] anim_div;
    reg [1:0] anim_step;

    always @(posedge slow_clk or posedge clr) begin
        if (clr) begin
            anim_div  <= 8'd0;
            anim_step <= 2'd0;
        end else if (vend_active) begin
            if (anim_div == 8'd100) begin
                anim_div  <= 8'd0;
                anim_step <= anim_step + 2'd1;
            end else begin
                anim_div <= anim_div + 8'd1;
            end
        end else begin
            anim_div  <= 8'd0;
            anim_step <= 2'd0;
        end
    end

    // =========================================================
    // Blink for "PLEASE WAIT"
    // =========================================================
    reg [7:0] blink_div;
    reg       blink_on;

    always @(posedge slow_clk or posedge clr) begin
        if (clr) begin
            blink_div <= 8'd0;
            blink_on  <= 1'b0;
        end else if (vend_active) begin
            if (blink_div == 8'd120) begin
                blink_div <= 8'd0;
                blink_on  <= ~blink_on;
            end else begin
                blink_div <= blink_div + 8'd1;
            end
        end else begin
            blink_div <= 8'd0;
            blink_on  <= 1'b0;
        end
    end

    // =========================================================
    // OLED Page 0 - Name (normal) or blank during vending
    // =========================================================
    wire [127:0] oled_Page0_normal = {
        "J","A","K","E"," ",
        "H","A","U","F"," ",
        "V","M"," "," "," "," "
    };

    wire [127:0] oled_Page_blank = {16{8'h20}};  // 16 spaces

    wire [127:0] oled_Page0 = vend_active ? oled_Page_blank : oled_Page0_normal;

    // =========================================================
    // OLED Page 1 - WAIT text (normal) OR VENDING>>> animation
    // =========================================================
    wire [127:0] oled_Page1_wait = {
        "I","N","S","E","R","T"," ",
        "C","O","I","N","/","S","E","L"," "
    };

    // 16 chars each, centered-ish
    // "   VENDING      "
    wire [127:0] oled_Page1_anim0 = {
        " "," "," ","V","E","N","D","I","N","G"," "," "," "," "," "," "
    };

    // "   VENDING>     "
    wire [127:0] oled_Page1_anim1 = {
        " "," "," ","V","E","N","D","I","N","G",">"," "," "," "," "," "
    };

    // "   VENDING>>    "
    wire [127:0] oled_Page1_anim2 = {
        " "," "," ","V","E","N","D","I","N","G",">",">"," "," "," "," "
    };

    // "   VENDING>>>   "
    wire [127:0] oled_Page1_anim3 = {
        " "," "," ","V","E","N","D","I","N","G",">",">",">"," "," "," "
    };

    wire [127:0] oled_Page1_vend =
        (anim_step == 2'd0) ? oled_Page1_anim0 :
        (anim_step == 2'd1) ? oled_Page1_anim1 :
        (anim_step == 2'd2) ? oled_Page1_anim2 :
                              oled_Page1_anim3;

    wire [127:0] oled_Page1 =
        vend_active ? oled_Page1_vend : oled_Page1_wait;

    // =========================================================
    // OLED Page 2 - BAL (normal) or blinking "PLEASE WAIT"
    // =========================================================
    // Normal: "  BAL: NN CENTS  "
    wire [127:0] oled_Page2_normal = {
        " "," ",
        "B","A","L",":"," ",
        bal_tens_ascii, bal_ones_ascii,
        " ","C","E","N","T","S"," "," "
    };

    // Vending text: "  PLEASE WAIT   "
    wire [127:0] oled_Page2_vend_text = {
        " "," ",
        "P","L","E","A","S","E"," ",
        "W","A","I","T"," "," "," "
    };

    wire [127:0] oled_Page2_vend =
        (blink_on ? oled_Page2_vend_text : oled_Page_blank);

    wire [127:0] oled_Page2 =
        vend_active ? oled_Page2_vend : oled_Page2_normal;

    // =========================================================
    // OLED Page 3 - COST (normal) or blank during vending
    // =========================================================
    wire [127:0] oled_Page3_normal = {
        " "," ",
        "C","O","S","T",":"," ",
        cost_tens_ascii, cost_ones_ascii,
        " ","C","E","N","T","S"," "," "
    };

    wire [127:0] oled_Page3 =
        vend_active ? oled_Page_blank : oled_Page3_normal;

    // ---------------------------------------------------------
    // OLED Controller
    // ---------------------------------------------------------
    PmodOLEDCtrl u_oled (
        .CLK   (clk),
        .RST   (clr),
        .EN    (slow_clk),   // refresh trigger
        .Page0 (oled_Page0),
        .Page1 (oled_Page1),
        .Page2 (oled_Page2),
        .Page3 (oled_Page3),
        .CS    (CS),
        .SDIN  (SDIN),
        .SCLK  (SCLK),
        .DC    (DC),
        .RES   (RES),
        .VBAT  (VBAT),
        .VDD   (VDD),
        .FIN   ()
    );

endmodule
