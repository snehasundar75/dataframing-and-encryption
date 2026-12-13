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
    
    // Master count for 2MHz bursts (counts 0 to 499 for 250us total frame length)
    always @(posedge clk) begin
        if (rst) begin
            master_count <= 10'd0;
        end else if (tick_2m) begin
            if (master_count == 499) master_count <= 10'd0;
            else master_count <= master_count + 1;
        end
    end

    // Only enable reading for the EXACT 125 samples of valid data we have!
    wire read_en_50k = (master_count >= 0 && master_count < 125);
    wire read_en_10k = (master_count >= 125 && master_count < 250);
    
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
            // SLOT 1: 125 ticks for sig_50k
            if (master_count < 125) begin
                tx_serial <= burst_50k;
            end
            // SLOT 2: 125 ticks for sig_10k
            else if (master_count < 250) begin
                tx_serial <= burst_10k;
            end
            // SLOT 3: 40 ticks for sync pulse dc_high
            else if (master_count < 290) begin
                tx_serial <= dc_high;
            end
            // SLOT 4: Remaining ticks padded out to 500-tick frame
            else begin
                tx_serial <= dc_low;
            end
        end
    end
endmodule
