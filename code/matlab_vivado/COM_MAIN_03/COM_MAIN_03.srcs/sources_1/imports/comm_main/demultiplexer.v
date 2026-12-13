`timescale 1ns / 1ps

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
            rx_count <= 11'd499; // Match multiplexer's master_count initialization
            synced   <= 1;   
        end else if (tick_2m) begin
            if (rx_count == 499) begin
                rx_count <= 0;
            end else begin
                rx_count <= rx_count + 1;
            end
        end
    end

    wire [31:0] combined_dout;

    unified_buffer_rx rx_buf (
        .clk(clk),
        .rst(rst),
        .tick_write(tick_2m),
        .write_en(synced),
        .rx_count(rx_count),
        .din(rx_serial),
        .tick_read(tick_500k),
        .dout(combined_dout)
    );

    assign final_50k_wave = combined_dout[31:24];
    assign final_10k_wave = combined_dout[23:16];
    assign final_dc_high_wave = combined_dout[15:8];
    assign final_dc_low_wave = combined_dout[7:0];

endmodule
