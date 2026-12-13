 `timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.06.2026 12:10:49
// Design Name: 
// Module Name: multiplexer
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


module multiplexer (
    input wire clk,
    input wire [8:0] master_count, 
    input wire [7:0] sig_50k,
    input wire [7:0] sig_10k,
    input wire [7:0] dc_high,
    input wire [7:0] dc_low,
    
    output reg [7:0] tx_serial 
);

    always @(posedge clk) begin
        
        if (master_count < 200) begin
            tx_serial <= sig_50k;
        end
        
        else if (master_count < 400) begin
            tx_serial <= sig_10k;
        end
        
        else if (master_count < 440) begin
            tx_serial <= dc_high;
        end
        
        else begin
            tx_serial <= dc_low;
        end
        
    end
endmodule
