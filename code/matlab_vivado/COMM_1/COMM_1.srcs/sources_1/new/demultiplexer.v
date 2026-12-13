`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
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
    reg        synced;

    always @(posedge clk) begin
        if (rst) begin
            rx_count <= 11'd497; 
            synced   <= 1;  
        end else if (tick_2m) begin


            if (rx_count == 499) begin
                rx_count <= 0;
            end else begin
                rx_count <= rx_count + 1;
            end
        end
    end

    wire write_en_50k = synced && (rx_count >= 1   && rx_count <= 125);

    wire write_en_10k = synced && (rx_count >= 126 && rx_count <= 250);

    wire write_en_dc_high = synced && (rx_count >= 251 && rx_count <= 375);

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
