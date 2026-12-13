`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.06.2026 00:11:14
// Design Name: 
// Module Name: receiver_bram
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


module receiver_bram (
    input wire clk,
    
    input wire we_a,
    input wire [7:0] addr_a,
    input wire [7:0] data_a,
    
    input wire [7:0] addr_b,
    output reg [7:0] data_b
);

    reg [7:0] memory [0:255]; 
    
    always @(posedge clk) begin
        if (we_a) begin
            memory[addr_a] <= data_a;
        end
        
        data_b <= memory[addr_b]; 
    end

endmodule