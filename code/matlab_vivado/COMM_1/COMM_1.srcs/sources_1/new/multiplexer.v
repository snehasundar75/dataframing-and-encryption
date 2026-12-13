`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////


module multiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,         // 500kHz
    input wire tick_2m,           // 2MHz
    input wire [7:0] sig_50k,     // encrypted 50kHz 
    input wire [7:0] sig_10k,     // encrypted 10kHz
    input wire [7:0] dc_high,     // encrypted dc_high
    input wire [7:0] dc_low,      // encrypted dc_low 
    output reg [7:0] tx_serial    
    );

    reg [10:0] master_count;

    always @(posedge clk) begin
        if (rst) begin
            master_count <= 11'd499;
        end else if (tick_2m) begin
            if (master_count == 499) master_count <= 11'd0;
            else master_count <= master_count + 1;
        end
    end

    wire read_en_50k = (master_count == 499) || (master_count < 124);
    wire read_en_10k = (master_count >= 124 && master_count < 249);
    wire read_en_dc_high = (master_count >= 249 && master_count < 374);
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
            if (master_count < 125) begin
                tx_serial <= burst_50k;
            end
            else if (master_count < 250) begin
                tx_serial <= burst_10k;
            end
            else if (master_count < 375) begin
                tx_serial <= burst_dc_high;
            end
            else begin
                tx_serial <= burst_dc_low;
            end
        end
    end

endmodule
