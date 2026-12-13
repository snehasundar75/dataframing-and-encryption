`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// tick_generator.v
// Generates tick_500k (DDS generation) and tick_1_25m (fast TX burst)
// System clock: 100 MHz
// tick_500k:  100MHz / 200 = 500kHz (1 pulse every 200 clocks)
// tick_1_25m: 100MHz / 80  = 1.25MHz (1 pulse every 80 clocks)
//////////////////////////////////////////////////////////////////////////////////

module tick_generator(
    input wire clk,
    input wire rst,
    output reg tick_500k,
    output reg tick_1_25m
    );

    // 500kHz: period = 200 clocks → toggle at 200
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

    // 1.25MHz: period = 80 clocks → toggle at 80
    reg [6:0] counter_1_25m;
    always @(posedge clk) begin
        if (rst) begin
            counter_1_25m <= 0;
            tick_1_25m    <= 0;
        end else begin
            if (counter_1_25m == 79) begin
                counter_1_25m <= 0;
                tick_1_25m    <= 1;
            end else begin
                counter_1_25m <= counter_1_25m + 1;
                tick_1_25m    <= 0;
            end
        end
    end

endmodule
