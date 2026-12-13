`timescale 1ns / 1ps

module tb_top_level();
    reg clk;
    reg rst;

    wire tick_500k_wire;
    wire tick_2m_wire;
    wire [7:0] sig_50k_wire;
    wire [7:0] sig_10k_wire;
    wire [7:0] dc_high_wire;
    wire [7:0] dc_low_wire;
    
    wire [7:0] tx_serial_plain;
    wire [7:0] tx_serial_encrypted;
    wire [7:0] rx_serial_decrypted;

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

    tick_generator tick_inst (
        .clk(clk), .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire)
    );

    reg tick_500k_d1;
    reg tick_500k_d2;
    reg tick_2m_d1;
    reg tick_2m_d2;
    reg tick_2m_d3;
    
    always @(posedge clk) begin
        tick_500k_d1 <= tick_500k_wire;
        tick_500k_d2 <= tick_500k_d1;
        
        tick_2m_d1 <= tick_2m_wire;
        tick_2m_d2 <= tick_2m_d1;
        tick_2m_d3 <= tick_2m_d2;
    end

    signal_generator sig_inst (
        .clk(clk),
        .master_count(9'd0),
        .tick_500k(tick_500k_wire),
        .sig_50k(sig_50k_wire),
        .sig_10k(sig_10k_wire),
        .dc_high(dc_high_wire),
        .dc_low(dc_low_wire)
    );

    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d1),
        .tick_2m(tick_2m_wire),
        .sig_50k(sig_50k_wire),
        .sig_10k(sig_10k_wire),
        .dc_high(dc_high_wire),
        .dc_low(dc_low_wire),
        .tx_serial(tx_serial_plain)
    );

    aes_ctr_wrapper serial_encryptor (
        .clk(clk),
        .rst(rst),
        .tick_aes(tick_2m_d1),
        .stream_in(tx_serial_plain),
        .stream_out(tx_serial_encrypted)
    );

    aes_ctr_wrapper serial_decryptor (
        .clk(clk),
        .rst(rst),
        .tick_aes(tick_2m_d2),
        .stream_in(tx_serial_encrypted),
        .stream_out(rx_serial_decrypted)
    );

    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_d3),
        .rx_serial(rx_serial_decrypted),
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave),
        .final_dc_high_wave(final_dc_high_wave),
        .final_dc_low_wave(final_dc_low_wave)
    );

    integer file_id;
    real time_us = 0.0;

    initial begin
        file_id = $fopen("reconstructed_serial_aes.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k,Dc_high,Dc_low");
    end
    
    always @(posedge clk) begin
        if (tick_500k_d1) begin
            $fdisplay(file_id, "%f,%d,%d,%d,%d", time_us,
                      $signed(final_50k_wave),
                      $signed(final_10k_wave),
                      $signed(final_dc_high_wave),
                      $signed(final_dc_low_wave));
            time_us = time_us + 2.0;
        end
    end

    initial begin
        #6000000;          // simulate 6ms to see the output!
        $fclose(file_id);
        $finish;
    end

endmodule
