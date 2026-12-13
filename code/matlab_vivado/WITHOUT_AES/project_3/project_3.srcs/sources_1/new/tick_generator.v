 `timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.06.2026 15:32:56
// Design Name: 
// Module Name: tick_generator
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


module tick_generator #(
    parameter MAX_COUNT = 199 
)(
    input wire clk,       
    input wire rst,       
    output reg tick_500k  
);

    // Register to hold the current count
    reg [7:0] counter; 

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 8'd0;
            tick_500k <= 1'b0;
        end else begin
            if (counter == MAX_COUNT) begin
                counter <= 8'd0;       
                tick_500k <= 1'b1;     
            end else begin
                counter <= counter + 8'd1; 
                tick_500k <= 1'b0;        
            end
        end
    end

endmodule
