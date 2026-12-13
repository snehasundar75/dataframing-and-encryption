`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 23.06.2026 17:52:14
// Design Name: 
// Module Name: reciever_bram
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


module reciever_bram(
    input wire clk,
    input wire we_a,
    input wire [7:0] addr_a,
    input wire [7:0] data_a,
    input wire [7:0] addr_b,
    output reg [7:0] data_b

    );
    reg [7:0] memory [0:255];
    always @(posedge clk) begin
        if(we_a) begin
            memory[addr_a] <= data_a;
        end
        
        data_b <= memory[addr_b];
    end
    
endmodule
