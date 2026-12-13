`timescale 1ns / 1ps

module demultiplexer(
    input wire clk,
    input wire rst,
    input wire tick_500k,
    input wire tick_2m,
    input wire [7:0] rx_serial,
    
    output wire [7:0] final_50k_wave,
    output wire [7:0] final_10k_wave
    ); 
    
    reg [9:0] rx_count;
    reg [7:0] prev_rx;
    reg       synced;
    
    always @(posedge clk) begin
        if(rst) begin
            rx_count <= 0; // Match multiplexer's master_count initialization
            prev_rx  <= 0;
            synced   <= 1; // Force sync to perfectly align from time 0
        end
        else if (tick_2m) begin
            prev_rx <= rx_serial;
            
            if (rx_count == 999) begin
                rx_count <= 0;
            end
            else begin
                rx_count <= rx_count + 1;
            end
        end
    end
    
    // Pipeline delay: data actually arrives 1 tick after master_count.
    // However, since demux samples rx_serial at the posedge simultaneously with mux,
    // the value of rx_serial reflects the PREVIOUS tick's master_count output!
    // So master_count 0's data is sampled exactly when rx_count becomes 2!
    // Therefore, valid window is 2..251
    wire write_en_50k = synced && (rx_count >= 2   && rx_count <= 251);
    
    // burst_10k valid data was transmitted at master_count 400..649. Arrives at rx_count 402..651.
    wire write_en_10k = synced && (rx_count >= 402 && rx_count <= 651);

    buffer_rx rx_buf_50k (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_50k), .din(rx_serial),
        .tick_read(tick_500k),
        .dout(final_50k_wave)
    );

    buffer_rx rx_buf_10k (
        .clk(clk), .rst(rst),
        .tick_write(tick_2m), .write_en(write_en_10k), .din(rx_serial),
        .tick_read(tick_500k),
        .dout(final_10k_wave)
    );

endmodule
