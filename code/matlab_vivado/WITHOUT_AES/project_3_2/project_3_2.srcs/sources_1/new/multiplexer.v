`timescale 1ns / 1ps

module multiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,
    input wire tick_2m,
    input wire [7:0] sig_50k,
    input wire [7:0] sig_10k,
    input wire [7:0] dc_high,
    input wire [7:0] dc_low,
    
    output reg [7:0] tx_serial
    );
    
    reg [9:0] master_count;
    
    // Master count for 2MHz bursts (counts 0 to 999 for 500us total frame length)
    always @(posedge clk) begin
        if (rst) begin
            master_count <= 10'd999; // Start at 999 to trigger pre-fetch on the very first tick!
        end else if (tick_2m) begin
            if (master_count == 999) master_count <= 10'd0;
            else master_count <= master_count + 1;
        end
    end

    // Only enable reading for the EXACT 250 samples of valid data we have!
    // Pre-fetch 1 tick early so the data is ready at the exact tick tx_serial gets assigned
    wire read_en_50k = (master_count == 999) || (master_count < 249);
    wire read_en_10k = (master_count >= 399 && master_count < 649);
    
    wire [7:0] burst_50k;
    wire [7:0] burst_10k;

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

    always @(posedge clk) begin
        if(rst) begin
             tx_serial <= 0;
        end
        else if (tick_2m) begin
            // SLOT 1: 200 us for sig_50k (400 ticks)
            if(master_count < 400) begin
                if (master_count < 250) tx_serial <= burst_50k; // Valid Data (125 us)
                else tx_serial <= 8'd0;                         // ZERO PADDING (75 us)
            end
            // SLOT 2: 200 us for sig_10k (400 ticks)
            else if(master_count < 800) begin
                if (master_count < 650) tx_serial <= burst_10k; // Valid Data (125 us)
                else tx_serial <= 8'd0;                         // ZERO PADDING (75 us)
            end
            // SLOT 3: 40 us for sync pulse (80 ticks)
            else if( master_count < 880) begin
                tx_serial <= dc_high;
            end
            // SLOT 4: 60 us for quiet gap (120 ticks) to pad out to 500us frame
            else begin
                tx_serial <= dc_low;
            end
        end
    end
endmodule
