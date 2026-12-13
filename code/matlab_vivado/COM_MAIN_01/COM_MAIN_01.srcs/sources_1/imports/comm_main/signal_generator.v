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
     // --- NEW PN9 GENERATOR (x^9 + x^5 + 1) ---
    reg [8:0] pn9_lfsr = 9'h1FF; // Initial seed must be non-zero
    
    always @(posedge clk) begin
        // Shift at the 500k sample rate so it aligns with your data frames
        if (tick_500k) begin 
            pn9_lfsr <= {pn9_lfsr[0] ^ pn9_lfsr[4], pn9_lfsr[8:1]};
        end
    end
    
    // Take the bottom 8 bits of the sequence to replace the dc_low wire
    assign dc_low = pn9_lfsr[7:0]; 
endmodule
