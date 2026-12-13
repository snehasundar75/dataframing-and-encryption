`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.06.2026 12:14:38
// Design Name: 
// Module Name: master_counter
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


module master_counter #(
    parameter MAX_SAMPLE= 249
    )(
        input wire clk,
        input wire rst,
        input wire tick_500k,
        output reg [8:0] count
        );
        always @(posedge clk or posedge rst) begin
            if(rst) begin
                count <= 7'd0;
            end else if (tick_500k) begin
                if (count == MAX_SAMPLE) begin
                    count <= 7'd0;
                end else begin
                    count <= count + 7'd1;
                end
            end
end                
endmodule
