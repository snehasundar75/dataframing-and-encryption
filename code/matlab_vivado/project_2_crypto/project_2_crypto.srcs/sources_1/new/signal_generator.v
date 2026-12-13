`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.06.2026 11:06:49
// Design Name: 
// Module Name: signal_generator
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


module signal_generator(
    input wire clk,
    input wire [8:0] master_count,
    input wire tick_500k,
    output wire [7:0] sig_50k,
    output wire [7:0] sig_10k,
    output wire [7:0] dc_high,
    output wire [7:0] dc_low
    );
    dds_signal_generator_wrapper my_dds (
    .clk(clk),
    .tick_500k(tick_500k),
    .sig_50k(sig_50k),
    .sig_10k(sig_10k)
    );
    assign dc_high= 8'd127;
    assign dc_low= 8'd0;
endmodule
