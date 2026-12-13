`timescale 1ns / 1ps

module multiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,         // 500kHz: DDS generation clock
    input wire tick_2m,           // 2MHz: fast burst transmission clock
    input wire [7:0] sig_50k,     // encrypted 50kHz signal from AES
    input wire [7:0] sig_10k,     // encrypted 10kHz signal from AES
    input wire [7:0] dc_high,     // encrypted dc_high from AES
    input wire [7:0] dc_low,      // encrypted dc_low from AES
    output reg [7:0] tx_serial    // output wire to receiver
    );

    reg [10:0] master_count;

    // Master count for 2MHz bursts (counts 0 to 499 for 0.25ms total frame)
    always @(posedge clk) begin
        if (rst) begin
            master_count <= 11'd499; // Start at 499 to trigger pre-fetch on the very first tick!
        end else if (tick_2m) begin
            if (master_count == 499) master_count <= 11'd0;
            else master_count <= master_count + 1;
        end
    end

    wire [7:0] unified_dout;

    unified_buffer_tx unified_tx (
        .clk(clk),
        .rst(rst),
        .tick_write(tick_500k),
        .din({sig_50k, sig_10k, dc_high, dc_low}),
        .tick_read(tick_2m),
        .master_count(master_count),
        .dout(unified_dout)
    );

    always @(posedge clk) begin
        if (rst) begin
            tx_serial <= 0;
        end else if (tick_2m) begin
            tx_serial <= unified_dout; 
        end
    end

endmodule
