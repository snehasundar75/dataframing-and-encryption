`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// multiplexer.v  (project_1_crypto - 1ms frame with Original Durations)
//
// Frame = 1ms = 1000us = 1250 ticks at 1.25MHz
// DDS generates 500 samples per frame at 500kHz
//
// Time slot layout:
//   SLOT 1: sig_50k  → 400us = 500 ticks of 1.25MHz (exactly 500 samples!)
//   SLOT 2: sig_10k  → 400us = 500 ticks of 1.25MHz (exactly 500 samples!)
//   SLOT 3: dc_high  →  80us = 100 ticks of 1.25MHz (sync word)
//   SLOT 4: dc_low   → 120us = 150 ticks of 1.25MHz (quiet gap)
//   Total frame = 400 + 400 + 80 + 120 = 1000us = 1ms
//////////////////////////////////////////////////////////////////////////////////

module multiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,         // 500kHz: DDS generation clock
    input wire tick_1_25m,        // 1.25MHz: fast burst transmission clock
    input wire [7:0] sig_50k,     // encrypted 50kHz signal from AES
    input wire [7:0] sig_10k,     // encrypted 10kHz signal from AES
    input wire [7:0] dc_high,     // sync word value (127)
    input wire [7:0] dc_low,      // quiet gap value (0)
    output reg [7:0] tx_serial    // output wire to receiver
    );

    reg [10:0] master_count;

    // Master count for 1.25MHz bursts (counts 0 to 1249 for 1ms total frame)
    always @(posedge clk) begin
        if (rst) begin
            master_count <= 11'd1249; // Start at 1249 to trigger pre-fetch on the very first tick!
        end else if (tick_1_25m) begin
            if (master_count == 1249) master_count <= 11'd0;
            else master_count <= master_count + 1;
        end
    end

    // Read enable: pre-fetch 1 tick early to perfectly align with tx_serial register update!
    // 50k is transmitted from 0..499, so pre-fetch from 1249..498
    wire read_en_50k = (master_count == 1249) || (master_count < 499);
    // 10k is transmitted from 500..999, so pre-fetch from 499..998
    wire read_en_10k = (master_count >= 499 && master_count < 999);

    wire [7:0] burst_50k;
    wire [7:0] burst_10k;

    buffer_tx tx_buf_50k (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(sig_50k),
        .tick_read(tick_1_25m), .read_en(read_en_50k),
        .dout(burst_50k)
    );

    buffer_tx tx_buf_10k (
        .clk(clk), .rst(rst),
        .tick_write(tick_500k), .din(sig_10k),
        .tick_read(tick_1_25m), .read_en(read_en_10k),
        .dout(burst_10k)
    );

    always @(posedge clk) begin
        if (rst) begin
            tx_serial <= 0;
        end else if (tick_1_25m) begin
            // SLOT 1: 400us for sig_50k (500 ticks)
            if (master_count < 500) begin
                tx_serial <= burst_50k;
            end
            // SLOT 2: 400us for sig_10k (500 ticks)
            else if (master_count < 1000) begin
                tx_serial <= burst_10k;
            end
            // SLOT 3: 80us for dc_high sync word (100 ticks)
            else if (master_count < 1100) begin
                tx_serial <= dc_high;
            end
            // SLOT 4: 120us quiet gap (150 ticks)
            else begin
                tx_serial <= dc_low;
            end
        end
    end

endmodule
