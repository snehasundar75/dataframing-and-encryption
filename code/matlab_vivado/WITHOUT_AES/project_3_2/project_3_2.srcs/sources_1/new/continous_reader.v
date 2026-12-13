`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.06.2026 17:44:25
// Design Name: 
// Module Name: continous_reader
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


module continous_reader(
    input wire clk,
    input wire rst,
    input wire tick_500k,
    output reg [7:0] read_addr
);

    always @(posedge clk) begin
        if (rst) begin
            // THE REAL FIX: 25 guarantees we never hit Address 0 
            // at the 250-tick frame wrap-around!
            read_addr <= 25; 
        end else if (tick_500k) begin
            // Never jump, never skip. Just count perfectly.
            if (read_addr == 99) begin
                read_addr <= 0;
            end else begin
                read_addr <= read_addr + 1;
            end
        end
    end
endmodule