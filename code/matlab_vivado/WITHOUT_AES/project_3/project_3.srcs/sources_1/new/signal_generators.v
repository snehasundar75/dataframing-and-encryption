`timescale 1ns / 1ps

module signal_generators(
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

    // ------------------------------------------------------------------
    // Synchronization Pulses (Routed to the Multiplexer)
    // ------------------------------------------------------------------
    assign dc_high = 8'd127; 
    assign dc_low  = 8'd0;    

endmodule