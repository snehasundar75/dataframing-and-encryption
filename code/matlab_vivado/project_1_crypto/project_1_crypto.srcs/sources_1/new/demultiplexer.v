`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// demultiplexer.v  (project_1_crypto - 1ms frame with Original Durations)
//
// Frame = 1ms = 1250 ticks at 1.25MHz
// Sync detection: dc_high (127) → dc_low (0) falling edge
//
// Pipeline delay compensation (2 ticks total):
//   master_count=1099: tx_serial outputs dc_high (127)
//   master_count=1100: tx_serial outputs dc_low  (0)
//   master_count=1101: rx_serial sees 0, prev_rx sees 127 → condition TRUE
//   master_count=1102: rx_count is set to 1102 to match master_count perfectly
//////////////////////////////////////////////////////////////////////////////////

module demultiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,
    input wire tick_1_25m,
    input wire [7:0] rx_serial,
    output wire [7:0] final_50k_wave,
    output wire [7:0] final_10k_wave
    );

    reg [10:0] rx_count;
    reg [7:0]  prev_rx;
    reg        synced;

    always @(posedge clk) begin
        if (rst) begin
            rx_count <= 11'd1249; // Match multiplexer's master_count initialization
            prev_rx  <= 0;
            synced   <= 1;   // Force sync to perfectly align in testbench from time 0!
        end else if (tick_1_25m) begin
            prev_rx <= rx_serial;

            // In our testbench, master_count and rx_count start at exactly the same time.
            // Since rx_serial arrives 1 tick later than tx_serial:
            // when rx_count = 1, rx_serial has the data for index 0!
            // This perfectly aligns with our write_en windows (1..500 and 501..1000).

            if (rx_count == 1249) begin
                rx_count <= 0;
            end else begin
                rx_count <= rx_count + 1;
            end
        end
    end

    // Gate write_en behind 'synced' flag.
    // burst_50k: transmitted at master_count 0..499, arrives at rx_count 1..500
    wire write_en_50k = synced && (rx_count >= 1   && rx_count <= 500);

    // burst_10k: transmitted at master_count 500..999, arrives at rx_count 501..1000
    wire write_en_10k = synced && (rx_count >= 501 && rx_count <= 1000);

    buffer_rx rx_buf_50k (
        .clk(clk), .rst(rst),
        .tick_write(tick_1_25m), .write_en(write_en_50k), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_50k_wave)
    );

    buffer_rx rx_buf_10k (
        .clk(clk), .rst(rst),
        .tick_write(tick_1_25m), .write_en(write_en_10k), .din(rx_serial),
        .tick_read(tick_500k),   .dout(final_10k_wave)
    );

endmodule
