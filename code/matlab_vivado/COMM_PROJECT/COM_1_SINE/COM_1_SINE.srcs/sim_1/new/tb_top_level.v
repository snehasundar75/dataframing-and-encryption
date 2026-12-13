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

    // Pipeline serialized encrypted streams
    wire [7:0] tx_serial_enc;
    wire [7:0] rx_serial_dec;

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
    // 3. AES ENCRYPTOR (operates at 2MHz on the multiplexed serial line)
    // -------------------------------------------------------------------------
    aes_ctr_wrapper encryptor_tx (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_2m_wire), // Run at 2MHz!
        .stream_in(tx_serial),
        .stream_out(tx_serial_enc)
    );

    // -------------------------------------------------------------------------
    // 4. MULTIPLEXER (uses d2 for buffer_tx writer)
    // -------------------------------------------------------------------------
    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d2),
        .tick_2m(tick_2m_wire),
        .sig_50k(sig_50k_wire), // Direct unencrypted signal
        .sig_10k(sig_10k_wire), // Direct unencrypted signal
        .dc_high(dc_high_wire), // Direct unencrypted signal
        .dc_low(dc_low_wire),  // Direct unencrypted signal
        .tx_serial(tx_serial)
    );

    // -------------------------------------------------------------------------
    // 5. DEMULTIPLEXER (uses tick_500k_wire for buffer_rx reader, data ready at d1)
    // -------------------------------------------------------------------------
    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire),
        .rx_serial(rx_serial_dec), // Reads decrypted serial data
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave),
        .final_dc_high_wave(final_dc_high_wave),
        .final_dc_low_wave(final_dc_low_wave)
    );

    // -------------------------------------------------------------------------
    // 6. AES DECRYPTOR (operates at 2MHz)
    // The encryptor delays the data by 1 tick_2m cycle.
    // To perfectly match the AES-CTR keystream bytes, the decryptor must also
    // start its AES-CTR byte_index sequence exactly 1 tick_2m cycle later than the encryptor.
    // -------------------------------------------------------------------------
    reg rst_decryptor;
    reg dec_started;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rst_decryptor <= 1;
            dec_started <= 0;
        end else if (tick_2m_wire) begin
            if (!dec_started) begin
                dec_started <= 1;
            end
        end else if (dec_started) begin
            rst_decryptor <= 0;
        end
    end

    aes_ctr_wrapper decryptor_rx (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_500k(tick_2m_wire), // Run at 2MHz!
        .stream_in(tx_serial_enc),
        .stream_out(rx_serial_dec)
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
