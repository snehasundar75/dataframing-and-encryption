`timescale 1ns / 1ps

module tick_generator #(
    parameter MAX_COUNT=199 )// counts from 0 to 199
    (
    input wire clk,
    input wire rst,
    output reg tick_500k,
    output reg tick_2m
    );
    reg [7:0] counter; // register to hold the current count;
    reg [5:0] counter_2m;
    always @(posedge clk or posedge rst) begin
       if (rst) begin
           counter <= 8'd0;
           counter_2m <= 6'd0;
           tick_500k <= 1'b0;
           tick_2m <= 1'b0;
       end else begin
           // 500kHz tick (div by 200)
           if(counter == MAX_COUNT) begin
              counter <= 8'd0;
              tick_500k <= 1'b1; 
           end else begin
              counter <= counter+ 8'd1;
              tick_500k <= 1'b0;
           end
           
           // 2MHz tick (div by 50)
           if(counter_2m == 6'd49) begin
              counter_2m <= 6'd0;
              tick_2m <= 1'b1;
           end else begin
              counter_2m <= counter_2m + 6'd1;
              tick_2m <= 1'b0;
           end
        end 
     end
 endmodule
