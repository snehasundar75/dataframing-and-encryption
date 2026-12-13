//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.07.2026 19:19:04
// Design Name: 
// Module Name: system_top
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


`timescale 1ns / 1ps

module system_top (
    input  wire clk,
    input  wire rst,
    
    // Original signals (outputted for testbench error calculation)
    output wire [7:0] orig_sig_50k,
    output wire [7:0] orig_sig_10k,
    output wire [7:0] orig_dc_high,
    output wire [7:0] orig_dc_low,
    
    // Final reconstructed signals
    output wire [7:0] final_50k_wave,
    output wire [7:0] final_10k_wave,
    output wire [7:0] final_dc_high_wave,
    output wire [7:0] final_dc_low_wave,
    
    // Tick output to synchronize testbench file writing/delay line
    output wire tick_500k_out
);

    wire tick_500k_wire;
    wire tick_2m_wire;
    
    wire [7:0] tx_serial_plain;
    wire [7:0] tx_serial_encrypted;
    wire [7:0] rx_serial_decrypted;
    
    // Delay registers for ticks
    reg tick_500k_d1, tick_500k_d2;
    reg tick_2m_d1, tick_2m_d2, tick_2m_d3;
    
    always @(posedge clk) begin
        tick_500k_d1 <= tick_500k_wire;
        tick_500k_d2 <= tick_500k_d1;
        
        tick_2m_d1 <= tick_2m_wire;
        tick_2m_d2 <= tick_2m_d1;
        tick_2m_d3 <= tick_2m_d2;
    end
    
    // Pass the 500k tick to the testbench
    assign tick_500k_out = tick_500k_wire;

    tick_generator tick_inst (
        .clk(clk), .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire)
    );

    signal_generator sig_inst (
        .clk(clk),
        .master_count(9'd0),
        .tick_500k(tick_500k_wire),
        .sig_50k(orig_sig_50k),
        .sig_10k(orig_sig_10k),
        .dc_high(orig_dc_high),
        .dc_low(orig_dc_low)
    );

    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .tick_2m(tick_2m_wire),
        .sig_50k(orig_sig_50k),
        .sig_10k(orig_sig_10k),
        .dc_high(orig_dc_high),
        .dc_low(orig_dc_low),
        .tx_serial(tx_serial_plain)
    );

    aes_ctr_wrapper serial_encryptor (
        .clk(clk),
        .rst(rst),
        .tick_aes(tick_2m_d1),
        .stream_in(tx_serial_plain),
        .stream_out(tx_serial_encrypted)
    );

    aes_ctr_wrapper serial_decryptor (
        .clk(clk),
        .rst(rst),
        .tick_aes(tick_2m_d2),
        .stream_in(tx_serial_encrypted),
        .stream_out(rx_serial_decrypted)
    );

    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_d3),
        .rx_serial(rx_serial_decrypted),
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave),
        .final_dc_high_wave(final_dc_high_wave),
        .final_dc_low_wave(final_dc_low_wave)
    );

endmodule
