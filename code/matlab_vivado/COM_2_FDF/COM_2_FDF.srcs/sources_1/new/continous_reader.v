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
         read_addr <= 0;
    end else if (tick_500k) begin
        if (read_addr == 49) begin
            read_addr<= 0;
        end else begin
            read_addr <= read_addr+1;
        end
        end
        end
endmodule
