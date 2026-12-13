`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.06.2026 16:27:49
// Design Name: 
// Module Name: tb_master_counter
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


module tb_master_counter();

    // Inputs to the system
    reg clk;
    reg rst;
    
    // Internal wire connecting Step 1 to Step 2
    wire tick_500k_wire; 
    
    // Output from the counter
    wire [6:0] count;

    // ----------------------------------------------------
    // Place Module 1: The Tick Generator
    // ----------------------------------------------------
    tick_generator #(
        .MAX_COUNT(199)
    ) tick_gen_inst (
        .clk(clk), 
        .rst(rst), 
        .tick_500k(tick_500k_wire) // Output goes onto the wire
    );

    // ----------------------------------------------------
    // Place Module 2: The Master Counter
    // ----------------------------------------------------
    master_counter #(
        .MAX_SAMPLE(124)
    ) counter_inst (
        .clk(clk), 
        .rst(rst), 
        .tick_500k(tick_500k_wire), // Input comes from the wire
        .count(count)
    );

    // Generate our 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // Test sequence
    initial begin
        rst = 1;
        #100;
        rst = 0;

        // One full 125-sample subframe takes 250 us (250,000 ns).
        // We will run the simulation for 260 us to watch the counter 
        // successfully hit 124 and cleanly loop back to 0.
        #260000; 
        
        $finish;
    end

endmodule
