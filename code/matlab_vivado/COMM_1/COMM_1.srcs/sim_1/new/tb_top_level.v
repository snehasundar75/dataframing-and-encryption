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
    wire [7:0] tx_serial;

    
    // Final reconstructed (decrypted) waves
    wire [7:0] tx_serial_enc;
    wire [7:0] rx_serial_dec;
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
    always @(posedge clk) begin
        tick_500k_d1 <= tick_500k_wire;
        tick_500k_d2 <= tick_500k_d1;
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

    aes_ctr_wrapper encryptor_tx (
        .clk(clk),
        .rst(rst),
        .tick_clk(tick_2m_wire),
        .stream_in(tx_serial),
        .stream_out(tx_serial_enc)
    );

    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_d2),
        .tick_2m(tick_2m_wire),
        .sig_50k(sig_50k_wire),
        .sig_10k(sig_10k_wire),
        .dc_high(dc_high_wire),
        .dc_low(dc_low_wire),
        .tx_serial(tx_serial)
    );

    

    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire),
        .rx_serial(rx_serial_dec),
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave),
        .final_dc_high_wave(final_dc_high_wave),
        .final_dc_low_wave(final_dc_low_wave)
    );

    // 6. AES DECRYPTORS
    // The total delay from buffer_tx (Frame 0) to buffer_rx readout is exactly 2 frames (500 us).
    // At 500kHz, 2 frames = 250 ticks. 
    // We hold the decryptors in reset for exactly 250 ticks so their AES counter starts at 0 precisely
    // when the first valid sample arrives from the receiver buffer.
    reg rst_decryptor;
    reg dec_started;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rst_decryptor <= 1;
            dec_started<=0;
        end else if (tick_2m_wire) begin
            if (!dec_started) begin
                dec_started <= 1;
            end
            end else if (dec_started) begin
                rst_decryptor <=0;
            end
        end
    
    aes_ctr_wrapper decryptor_rx (
        .clk(clk),
        .rst(rst_decryptor),
        .tick_clk(tick_2m_wire),
        .stream_in(tx_serial_enc),
        .stream_out(rx_serial_dec)
    );

    // -------------------------------------------------------------------------
    // 7. ERROR CHECKING & DELAY LINE
    // -------------------------------------------------------------------------
    // Create a 251-tick shift register to delay the original signals (indices 0 to 250)
    reg [7:0] delay_50k [0:250];
    reg [7:0] delay_10k [0:250];
    
    integer i;
    initial begin
        for (i = 0; i <= 250; i = i + 1) begin
            delay_50k[i] = 0;
            delay_10k[i] = 0;
        end
    end

    // Shift original data into the delay line on tick_500k_d1
    always @(posedge clk) begin
        if (tick_500k_wire) begin
            for (i = 250; i > 0; i = i - 1) begin
                delay_50k[i] <= delay_50k[i-1];
                delay_10k[i] <= delay_10k[i-1];
            end
            delay_50k[0] <= sig_50k_wire;
            delay_10k[0] <= sig_10k_wire;
        end
    end

    // The delayed expected signals
    wire [7:0] expected_50k = delay_50k[249];
    wire [7:0] expected_10k = delay_10k[249];   
    // Compute the difference (error)
    wire [7:0] error_50k = expected_50k - final_50k_wave;
    wire [7:0] error_10k = expected_10k - final_10k_wave;
    /*reg [7:0] error_50k;
    reg [7:0] error_10k;
    always @(posedge clk) begin
        // Only compute the error after both signals are fully settled
        if (tick_500k_d2) begin
            error_50k <= expected_50k - final_50k_wave;
            error_10k <= expected_10k - final_10k_wave;
        end
    end
*/
    // -------------------------------------------------------------------------
    // 8. FILE OUTPUT
    // -------------------------------------------------------------------------
    integer file_id;
    real time_us = 0.0;

    initial begin
        file_id = $fopen("reconstructed_4frame.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k,Dc_high,Dc_low,Expected_50k,Error_50k");
    end

    always @(posedge clk) begin
        if (tick_500k_d2) begin
            $fdisplay(file_id, "%f,%d,%d,%d,%d,%d,%d", time_us,
                      $signed(final_50k_wave),
                      $signed(final_10k_wave),
                      $signed(final_dc_high_wave),
                      $signed(final_dc_low_wave),
                      $signed(expected_50k),
                      $signed(error_50k));
            time_us = time_us + 2.0;
        end
    end

    initial begin
        #6000000;          // simulate 6ms (6 full frames) to see the output!
        $fclose(file_id);
        $finish;
    end

endmodule
