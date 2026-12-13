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

    // Instantiate 100MHz clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        rst = 1;
        #100;
        rst = 0;
    end
    
    // Generate both 500kHz continuous tick, and 2MHz burst tick
    tick_generator tick_inst (
        .clk(clk), .rst(rst), 
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire)
    );
    
    // Continuous DDS Generation at 500kHz
    signal_generator sig_inst (
        .clk(clk), 
        .master_count(9'd0), // Unused in sig generator now
        .tick_500k(tick_500k_wire), 
        .sig_50k(sig_50k_wire), 
        .sig_10k(sig_10k_wire), 
        .dc_high(dc_high_wire), 
        .dc_low(dc_low_wire)
    );
    
    // True TDM Multiplexer (Runs fast at 2MHz to absorb bursts)
    multiplexer mux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire),
        .sig_50k(sig_50k_wire),
        .sig_10k(sig_10k_wire),
        .dc_high(dc_high_wire),
        .dc_low(dc_low_wire),
        .tx_serial(tx_serial)
    );

    wire [7:0] final_50k_wave;
    wire [7:0] final_10k_wave;

    // True TDM Demultiplexer (Reads fast at 2MHz, outputs continuous at 500kHz)
    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .tick_2m(tick_2m_wire),
        .rx_serial(tx_serial), 
        .final_50k_wave(final_50k_wave),
        .final_10k_wave(final_10k_wave)
    );
    integer file_id;
    real time_us = 0.0;

    initial begin
        file_id = $fopen("recons_4f.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k");
    end

    always @(posedge clk) begin
        if (tick_500k_wire) begin
            $fdisplay(file_id, "%f,%d,%d", time_us, $signed(final_50k_wave), $signed(final_10k_wave));
            time_us = time_us + 2.0; 
        end
    end

    initial begin
        #6000000; 
        $fclose(file_id); 
        $finish;
    end

endmodule
