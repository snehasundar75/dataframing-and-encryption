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
    
    //  unused 50k sine wave from the DDS
    wire [7:0] unused_dds_50k;
    
    dds_signal_generator_wrapper my_dds (
        .clk(clk),
        .tick_500k(tick_500k),
        .sig_50k(unused_dds_50k),
        .sig_10k(sig_10k)
    );
    
    // Generate an 8-bit Pseudo-Random Signal  for sig_50k
    reg [7:0] random_val = 8'hAC; 
    always @(posedge clk) begin
        if (tick_500k) begin
            // 8-bit  polynomial: x^8 + x^6 + x^5 + x^4 + 1
            random_val <= {random_val[6:0], random_val[7] ^ random_val[5] ^ random_val[4] ^ random_val[3]};
        end
    end
    
    assign sig_50k = random_val; //  signal instead of the sine wave
    
    assign dc_high = 8'd127;
    assign dc_low  = 8'd0;
endmodule
