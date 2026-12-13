`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.06.2026 17:06:42
// Design Name: 
// Module Name: demultiplexer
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

module demultiplexer (
    input wire clk,
    input wire rst,
    input wire tick_500k,         // NEW: The 500 kHz speed limit!
    input wire [7:0] rx_serial, 

    output reg we_50k,            
    output reg [7:0] addr_50k,    
    output reg [7:0] data_50k,    

    output reg we_10k,
    output reg [7:0] addr_10k,
    output reg [7:0] data_10k
);

    reg [8:0] rx_count;
    reg [7:0] prev_rx; 

    always @(posedge clk) begin
        if (rst) begin
            rx_count <= 0;
            prev_rx <= 0;
            we_50k <= 0;
            we_10k <= 0;
        end 
        else if (tick_500k) begin 
            prev_rx <= rx_serial; 
            
            if (prev_rx == 127 && rx_serial == 0) begin
                rx_count <= 440;
            end 
            else if (rx_count == 499) begin
                rx_count <= 0; 
            end 
            else begin
                rx_count <= rx_count + 1; 
            end

           
            we_50k   <= 0;
            we_10k   <= 0;
            addr_50k <= 0; // Lock to safe address 0 when idle
            addr_10k <= 0; // Lock to safe address 0 when idle
            data_50k <= 0;
            data_10k <= 0;

            // Channel 1 Window
            if (rx_count < 200) begin
                we_50k   <= 1;
                addr_50k <= rx_count;
                data_50k <= rx_serial;
            end 
            else if (rx_count >= 200 && rx_count < 400) begin
                we_10k   <= 1;
                addr_10k <= rx_count - 200;
                data_10k <= rx_serial;
            end
            else begin
            end
        end
    end
endmodule