`timescale 1ns / 1ps

module tb_top_level();
    reg clk;
    reg rst;

    // Original signals
    wire [7:0] sig_50k_wire;
    wire [7:0] sig_10k_wire;
    wire [7:0] dc_high_wire;
    wire [7:0] dc_low_wire;

    // Final reconstructed signals
    wire [7:0] final_50k_wave;
    wire [7:0] final_10k_wave;
    wire [7:0] final_dc_high_wave;
    wire [7:0] final_dc_low_wave;
    
    wire tick_500k_wire;

    // 100 MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset sequence
    initial begin
        rst = 1;
        #100;
        rst = 0;
    end

    // Instantiate the hardware top module
    system_top uut (
        .clk(clk),
        .rst(rst),
        .orig_sig_50k(sig_50k_wire),
        .orig_sig_10k(sig_10k_wire),
        .orig_dc_high(dc_high_wire),
        .orig_dc_low(dc_low_wire),
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave),
        .final_dc_high_wave(final_dc_high_wave),
        .final_dc_low_wave(final_dc_low_wave),
        .tick_500k_out(tick_500k_wire)
    );

    // --- SIMPLE 250-SAMPLE DELAY SHIFT REGISTER ---
    wire [31:0] all_signals = {sig_50k_wire, sig_10k_wire, dc_high_wire, dc_low_wire};
    reg  [31:0] delay_line [0:250];
    
    integer i;
    always @(posedge clk) begin
        if (tick_500k_wire) begin
            // Shift the 32-bit bundle down the line
            delay_line[0] <= all_signals;
            for (i=0; i<250; i=i+1) begin
                delay_line[i+1] <= delay_line[i];
            end
        end
    end
    
    // Unpack the delayed signals from the 250th stage
    wire [7:0] delayed_50k     = delay_line[249][31:24];
    wire [7:0] delayed_10k     = delay_line[249][23:16];
    wire [7:0] delayed_dc_high = delay_line[249][15:8];
    wire [7:0] delayed_dc_low  = delay_line[249][7:0];
    
    // Calculate the error for all 4 channels (Reconstructed - Delayed Original)
    wire [7:0] error_50k     = final_50k_wave     - delayed_50k;
    wire [7:0] error_10k     = final_10k_wave     - delayed_10k;
    wire [7:0] error_dc_high = final_dc_high_wave - delayed_dc_high;
    wire [7:0] error_dc_low  = final_dc_low_wave  - delayed_dc_low;

    // --- FILE WRITING LOGIC ---
    integer file_id;
    real time_us = 0.0;

    // To delay tick_500k for writing accurately
    reg tick_500k_d1;
    always @(posedge clk) begin
        tick_500k_d1 <= tick_500k_wire;
    end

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