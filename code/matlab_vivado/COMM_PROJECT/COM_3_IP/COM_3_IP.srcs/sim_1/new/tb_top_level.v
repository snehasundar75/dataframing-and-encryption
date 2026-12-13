`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// tb_top_level.v  (project_1_crypto - 1ms frame with original slot sizes)
//////////////////////////////////////////////////////////////////////////////////

module tb_top_level();
    reg clk;
    reg rst;

    wire tick_500k_wire;
    wire tick_2m_wire;
    wire [7:0] sig_50k_wire;
    wire [7:0] sig_10k_wire;
    wire [7:0] dc_high_wire;
    wire [7:0] dc_low_wire;
    wire [7:0] tx_serial;

    // Encrypted signals (output of AES encryptors)
    wire [7:0] enc_50k;
    wire [7:0] enc_10k;
    wire [7:0] enc_dc_high;
    wire [7:0] enc_dc_low;

    // Final reconstructed (decrypted) waves
    wire [7:0] final_50k_wave;
    wire [7:0] final_10k_wave;
    wire [7:0] final_dc_high_wave;
    wire [7:0] final_dc_low_wave;

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1;
        #100;
        rst = 0;
    end

    // -------------------------------------------------------------------------
    // 1. TICK GENERATOR & PIPELINE ALIGNMENT
    // -------------------------------------------------------------------------
    tick_generator tick_inst (
        .clk(clk), .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire)
    );

    // Pipeline ticks to prevent sample shifting across modules
    reg tick_500k_d1;
    reg tick_500k_d2;
    always @(posedge clk) begin
        tick_500k_d1 <= tick_500k_wire;
        tick_500k_d2 <= tick_500k_d1;
    end

    // -------------------------------------------------------------------------
    // 2. SIGNAL GENERATOR (uses tick_500k_wire, data ready at d1)
    // -------------------------------------------------------------------------
    signal_generator sig_inst (
        .clk(clk),
        .master_count(9'd0),
        .tick_500k(tick_500k_wire),
        .sig_50k(sig_50k_wire),
        .sig_10k(sig_10k_wire),
        .dc_high(dc_high_wire),
        .dc_low(dc_low_wire)
    );

    // -------------------------------------------------------------------------
    // 3. AES ENCRYPTORS (uses d1, data ready at d2)
    // -------------------------------------------------------------------------
    aes_ctr_wrapper encryptor_50k (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .stream_in(sig_50k_wire),
        .stream_out(enc_50k)
    );

    aes_ctr_wrapper encryptor_10k (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .stream_in(sig_10k_wire),
        .stream_out(enc_10k)
    );

    aes_ctr_wrapper encryptor_dc_high (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .stream_in(dc_high_wire),
        .stream_out(enc_dc_high)
    );

    aes_ctr_wrapper encryptor_dc_low (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .stream_in(dc_low_wire),
        .stream_out(enc_dc_low)
    );

    // -------------------------------------------------------------------------
    // 4. MULTIPLEXER (uses d2 for buffer_tx writer)
    // -------------------------------------------------------------------------
    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d2),
        .tick_2m(tick_2m_wire),
        .sig_50k(enc_50k),
        .sig_10k(enc_10k),
        .dc_high(enc_dc_high),
        .dc_low(enc_dc_low),
        .tx_serial(tx_serial)
    );

    // -------------------------------------------------------------------------
    // 5. DEMULTIPLEXER (uses tick_500k_wire for buffer_rx reader, data ready at d1)
    // -------------------------------------------------------------------------
    wire [7:0] enc_50k_rx;
    wire [7:0] enc_10k_rx;
    wire [7:0] enc_dc_high_rx;
    wire [7:0] enc_dc_low_rx;

    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire),
        .rx_serial(tx_serial),
        .final_50k_wave(enc_50k_rx),
        .final_10k_wave(enc_10k_rx),
        .final_dc_high_wave(enc_dc_high_rx),
        .final_dc_low_wave(enc_dc_low_rx)
    );

    // -------------------------------------------------------------------------
    // 6. AES DECRYPTORS
    // The total pipeline delay from buffer_tx (Frame 0) to buffer_rx readout is exactly 2 frames (500 us).
    // At 500kHz, 2 frames = 250 ticks. 
    // We hold the decryptors in reset for exactly 250 ticks so their AES counter starts at 0 precisely
    // when the first valid sample arrives from the receiver buffer.
    // -------------------------------------------------------------------------
    reg [10:0] frame_delay_count;
    reg rst_decryptor;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            frame_delay_count <= 0;
            rst_decryptor <= 1;
        end else if (tick_500k_wire) begin
            if (frame_delay_count == 250) begin
                rst_decryptor <= 0;
            end else begin
                frame_delay_count <= frame_delay_count + 1;
            end
        end
    end

    // Decryptors use d1, data ready at d2
    aes_ctr_wrapper decryptor_50k (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_500k(tick_500k_d1),
        .stream_in(enc_50k_rx),
        .stream_out(final_50k_wave)
    );

    aes_ctr_wrapper decryptor_10k (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_500k(tick_500k_d1),
        .stream_in(enc_10k_rx),
        .stream_out(final_10k_wave)
    );

    aes_ctr_wrapper decryptor_dc_high (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_500k(tick_500k_d1),
        .stream_in(enc_dc_high_rx),
        .stream_out(final_dc_high_wave)
    );

    aes_ctr_wrapper decryptor_dc_low (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_500k(tick_500k_d1),
        .stream_in(enc_dc_low_rx),
        .stream_out(final_dc_low_wave)
    );

    // -------------------------------------------------------------------------
    // 7. FILE OUTPUT (uses d2 since decrypted data is ready at d2)
    // -------------------------------------------------------------------------
    integer file_id;
    real time_us = 0.0;

    initial begin
        file_id = $fopen("reconstructed_4frame.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k,Dc_high,Dc_low");
    end

    always @(posedge clk) begin
        if (tick_500k_d2) begin
            $fdisplay(file_id, "%f,%d,%d,%d,%d", time_us,
                      $signed(final_50k_wave),
                      $signed(final_10k_wave),
                      $signed(final_dc_high_wave),
                      $signed(final_dc_low_wave));
            time_us = time_us + 2.0;
        end
    end

    initial begin
        #6000000;          // simulate 6ms (6 full frames) to see the output!
        $fclose(file_id);
        $finish;
    end

endmodule
