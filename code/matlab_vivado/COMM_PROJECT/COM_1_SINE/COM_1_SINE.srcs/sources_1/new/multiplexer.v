`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// multiplexer.v  (project_1_crypto - 1ms frame with 4 equal slots)
//
// Frame = 1ms = 1000us = 1250 ticks at 1.25MHz
// DDS generates 500 samples per frame at 500kHz
//
// Time slot layout (no zero padding):
//   SLOT 1: sig_50k  → 125 samples
//   SLOT 2: sig_10k  → 125 samples
//   SLOT 3: dc_high  → 125 samples
//   SLOT 4: dc_low   → 125 samples
//   Total frame = 500 ticks at 2MHz (0.25ms)
//////////////////////////////////////////////////////////////////////////////////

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

    // Read enable: pre-fetch 1 tick early to perfectly align with tx_serial register update!
    // 50k is transmitted from 0..124, so pre-fetch from 499..123
    wire read_en_50k = (master_count == 499) || (master_count < 124);
    // 10k is transmitted from 125..249, so pre-fetch from 124..248
    wire read_en_10k = (master_count >= 124 && master_count < 249);
    // dc_high is transmitted from 250..374, so pre-fetch from 249..373
    wire read_en_dc_high = (master_count >= 249 && master_count < 374);
    // dc_low is transmitted from 375..499, so pre-fetch from 374..498
    wire read_en_dc_low = (master_count >= 374 && master_count < 499);

    wire [7:0] burst_50k;
    wire [7:0] burst_10k;
    wire [7:0] burst_dc_high;
    wire [7:0] burst_dc_low;

    buffer_tx tx_buf_50k (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(sig_50k),
        .tick_read(tick_2m), .read_en(read_en_50k),
        .dout(burst_50k)
    );

    buffer_tx tx_buf_10k (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(sig_10k),
        .tick_read(tick_2m), .read_en(read_en_10k),
        .dout(burst_10k)
    );

    buffer_tx tx_buf_dc_high (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(dc_high),
        .tick_read(tick_2m), .read_en(read_en_dc_high),
        .dout(burst_dc_high)
    );

    buffer_tx tx_buf_dc_low (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(dc_low),
        .tick_read(tick_2m), .read_en(read_en_dc_low),
        .dout(burst_dc_low)
    );

    always @(posedge clk) begin
        if (rst) begin
            tx_serial <= 0;
        end else if (tick_2m) begin
            // SLOT 1: 125 ticks for sig_50k
            if (master_count < 125) begin
                tx_serial <= burst_50k;
            end
            // SLOT 2: 125 ticks for sig_10k
            else if (master_count < 250) begin
                tx_serial <= burst_10k;
            end
            // SLOT 3: 125 ticks for dc_high
            else if (master_count < 375) begin
                tx_serial <= burst_dc_high;
            end
            // SLOT 4: 125 ticks for dc_low
            else begin
                tx_serial <= burst_dc_low;
            end
        end
    end

endmodule
