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
    reg [7:0]  prev_rx;
    reg        synced;
    
    always @(posedge clk) begin
        if (rst) begin
            rx_count <= 0;
            prev_rx  <= 0;
            synced   <= 1;
        end
        else if (tick_2m) begin
            prev_rx <= rx_serial;
            
            // Sync on the falling edge of dc_high
            // master_count=289: tx_serial gets 127
            // master_count=290: tx_serial gets 0 (dc_low)
            // master_count=291: rx_serial sees 0, prev_rx sees 127
            // master_count=292: condition is true. We set rx_count to 292 to perfectly match master_count.
            if (prev_rx == 127 && rx_serial == 0) begin
                rx_count <= 292;
                synced   <= 1;
            end
            else if (rx_count == 499) begin
                rx_count <= 0;
            end
            else begin
                rx_count <= rx_count + 1;
            end
        end
    end
    
    // Pipeline delay: data actually arrives 1 tick after master_count.
    // burst_50k valid data was transmitted at master_count 0..124. Arrives at 1..125.
    // The rest of the slot (125..199) is zero-padded, we IGNORE it completely.
    wire write_en_50k = synced && (rx_count >= 1   && rx_count <= 125);
    
    // burst_10k valid data was transmitted at master_count 125..249. Arrives at 126..250.
    wire write_en_10k = synced && (rx_count >= 126 && rx_count <= 250);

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
