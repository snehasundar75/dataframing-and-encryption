`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.06.2026 15:33:50
// Design Name: 
// Module Name: tb_tick_generator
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




module tb_tick_generator();

    // Inputs to the module under test
    reg clk;
    reg rst;

    // Output from the module under test
    wire tick_500k;

    // Instantiate the module
    tick_generator #(
        .MAX_COUNT(199)
    ) uut (
        .clk(clk), 
        .rst(rst), 
        .tick_500k(tick_500k)
    );

    // Generate a 100 MHz clock (10ns period -> toggles every 5ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // Test sequence
    initial begin
        // Initialize Inputs
        rst = 1;

        // Wait 100 ns for global reset to finish
        #100;
        
        // Release reset
        rst = 0;

        // Let it run for 10 microseconds to observe a few ticks
        #10000;
        
        // Stop simulation
        $finish;
    end

endmodule