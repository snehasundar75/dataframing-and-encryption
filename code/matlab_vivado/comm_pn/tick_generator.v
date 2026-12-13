`timescale 1ns / 1ps

module tick_generator(
    input wire clk,
    input wire rst,
    output reg tick_500k,
    output reg tick_2m
    );

    // 500kHz: period = 200 clocks , toggle at 200
    reg [7:0] counter_500k;
    always @(posedge clk) begin
        if (rst) begin
            counter_500k <= 0;
            tick_500k    <= 0;
        end else begin
            if (counter_500k == 199) begin
                counter_500k <= 0;
                tick_500k    <= 1;
            end else begin
                counter_500k <= counter_500k + 1;
                tick_500k    <= 0;
            end
        end
    end

    // 2MHz: period = 50 clocks, toggle at 50
    reg [5:0] counter_2m;
    always @(posedge clk) begin
        if (rst) begin
            counter_2m <= 0;
            tick_2m    <= 0;
        end else begin
            if (counter_2m == 49) begin
                counter_2m <= 0;
                tick_2m    <= 1;
            end else begin
                counter_2m <= counter_2m + 1;
                tick_2m    <= 0;
            end
        end
    end

endmodule
