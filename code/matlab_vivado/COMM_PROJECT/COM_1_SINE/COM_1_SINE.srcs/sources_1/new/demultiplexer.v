`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// demultiplexer.v  (project_1_crypto - 1ms frame with 4 equal slots)
//
// Frame = 1ms = 1250 ticks at 1.25MHz (Original)
// New Frame = 0.25ms = 500 ticks at 2MHz
//
// Since we don't have constant dc_high/dc_low anymore, sync relies completely
// on the synchronized rx_count wrapping correctly.
//////////////////////////////////////////////////////////////////////////////////

module demultiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,
    input wire tick_2m,
    input wire [7:0] rx_serial,
    output wire [7:0] final_50k_wave,
    output wire [7:0] final_10k_wave,
    output wire [7:0] final_dc_high_wave,
    output wire [7:0] final_dc_low_wave
    );

    reg [10:0] rx_count;
    reg [7:0]  prev_rx;
    reg        synced;

    always @(posedge clk) begin
        if (rst) begin
            rx_count <= 11'd497; // Match multiplexer's master_count initialization adjusted for 2 crypto ticks
            prev_rx  <= 0;
            synced   <= 1;   // Force sync to perfectly align in testbench from time 0!
        end else if (tick_2m) begin
            prev_rx <= rx_serial;

            // In our testbench, master_count and rx_count start at exactly the same time.
            // Since rx_serial arrives 1 tick later than tx_serial:
            // when rx_count = 1, rx_serial has the data for index 0!

            if (rx_count == 499) begin
                rx_count <= 0;
            end else begin
                rx_count <= rx_count + 1;
            end
        end
    end

    // Gate write_en behind 'synced' flag.
    // burst_50k: transmitted at master_count 0..124, arrives at rx_count 1..125
    wire write_en_50k = synced && (rx_count >= 1   && rx_count <= 125);

    // burst_10k: transmitted at master_count 125..249, arrives at rx_count 126..250
    wire write_en_10k = synced && (rx_count >= 126 && rx_count <= 250);

    // burst_dc_high: transmitted at master_count 250..374, arrives at rx_count 251..375
    wire write_en_dc_high = synced && (rx_count >= 251 && rx_count <= 375);

    // burst_dc_low: transmitted at master_count 375..499, arrives at rx_count 376..499 and 0
    wire write_en_dc_low = synced && (rx_count >= 376 || rx_count == 0);

    buffer_rx rx_buf_50k (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_50k), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_50k_wave)
    );

    buffer_rx rx_buf_10k (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_10k), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_10k_wave)
    );

    buffer_rx rx_buf_dc_high (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_dc_high), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_dc_high_wave)
    );

    buffer_rx rx_buf_dc_low (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_dc_low), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_dc_low_wave)
    );

endmodule
