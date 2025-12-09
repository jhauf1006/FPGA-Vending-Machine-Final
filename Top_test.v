`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/09/2020 01:14:52 AM
// Design Name: 
// Module Name: Top_test
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// An example on how you can use the PmodOLEDCtrl module
module Top_test(
    	CLK,
		RST,
		EN,
		SEL,
		CS,
		SDIN,
		SCLK,
		DC,
		RES,
		VBAT,
		VDD,
		FIN
    );
    
    
    	// ===========================================================================
	// 										Port Declarations
	// ===========================================================================
	input CLK;
	input RST;
	input EN;
	input SEL;
	output CS;
	output SDIN;
	output SCLK;
	output DC;
	output RES;
	output VBAT;
	output VDD;
	output FIN;

	// ===========================================================================
	// 							  Parameters, Regsiters, and Wires
	// ===========================================================================
	wire CS, SDIN, SCLK, DC;
	wire VDD, VBAT, RES;
	wire[127:0] Page0, Page1, Page2, Page3;
	wire[7:0] sel_disp;
	
	// "Welcome to"
    assign Page0 = {8'h57, 8'h65, 8'h6C, 8'h63, 8'h6F, 8'h6D, 8'h65, 8'h20, 8'h74, 8'h6F, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20};
    // "ENEB344"
    assign Page1 = {8'h45, 8'h4E, 8'h45, 8'h42, 8'h33, 8'h34, 8'h34, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20};
    // "Lab 11"
    assign Page2 = {8'h4C, 8'h61, 8'h62, 8'h20, 8'h31, 8'h31, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20};
    // "SW0=1/0"
    assign Page3 = {8'h53, 8'h57, 8'h30, 8'h3D, sel_disp, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20, 8'h20};
    assign sel_disp = SEL == 0? 8'h30 : 8'h31;
	
    PmodOLEDCtrl Test1(
		.CLK(CLK),
		.RST(RST),
		.EN(EN),
        .Page0(Page0),
        .Page1(Page1),
        .Page2(Page2),
        .Page3(Page3),
		.CS(CS),
		.SDIN(SDIN),
		.SCLK(SCLK),
		.DC(DC),
		.RES(RES),
		.VBAT(VBAT),
		.VDD(VDD),
		.FIN(FIN)
	);
	
	
endmodule
