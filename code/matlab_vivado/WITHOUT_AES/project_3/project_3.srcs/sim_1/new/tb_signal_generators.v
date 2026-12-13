`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07.06.2026 13:24:10
// Design Name: 
// Module Name: tb_signal_generators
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


module tb_signal_generators();

    // 1. System Inputs
    reg clk;
    reg rst;

    // 2. Internal wires connecting the modules
    wire tick_500k_wire;
    wire [8:0] count; // Based on your update to 499!

    // 3. The 4 Outputs we want to verify (plot)
    wire [7:0] sig_50k;
    wire [7:0] sig_10k;
    wire [7:0] dc_high;
    wire [7:0] dc_low;

    // ----------------------------------------------------
    // Plug in Module 1: The Tick Generator
    // ----------------------------------------------------
    tick_generator #(.MAX_COUNT(199)) tick_gen_inst (
        .clk(clk), 
        .rst(rst), 
        .tick_500k(tick_500k_wire)
    );

    // ----------------------------------------------------
    // Plug in Module 2: The Master Counter
    // ----------------------------------------------------
    master_counter #(.MAX_SAMPLE(499)) counter_inst (
        .clk(clk), 
        .rst(rst), 
        .tick_500k(tick_500k_wire),
        .count(count)
    );

    // ----------------------------------------------------
    // Plug in Module 3: The Signal Generators
    // ----------------------------------------------------
    signal_generators sig_gen_inst (
        .clk(clk),
        .master_count(count), 
        .sig_50k(sig_50k),
        .sig_10k(sig_10k),
        .dc_high(dc_high),
        .dc_low(dc_low)
    );

    // ----------------------------------------------------
    // Generate the 100 MHz Clock
    // ----------------------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // ----------------------------------------------------
    // Test Sequence (Let it run for a while)
    // ----------------------------------------------------
    initial begin
        rst = 1;
        #100;
        rst = 0;

        // Run for enough time to see multiple waves (120,000 ns)
        #120000; 
        
        $finish;
    end

endmodule
