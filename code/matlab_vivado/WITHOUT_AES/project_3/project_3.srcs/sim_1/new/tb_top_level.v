 `timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.06.2026 12:19:52
// Design Name: 
// Module Name: tb_top_level
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_top_level();

    reg clk;
    reg rst;

    wire tick_500k_wire;
    wire [8:0] count;
    wire [7:0] sig_50k;
    wire [7:0] sig_10k;
    wire [7:0] dc_high;
    wire [7:0] dc_low;
    wire [7:0] tx_serial;

    wire we_50k_rx;
    wire [7:0] addr_50k_rx;
    wire [7:0] data_50k_rx;
    
    wire we_10k_rx;
    wire [7:0] addr_10k_rx;
    wire [7:0] data_10k_rx;

    tick_generator #(.MAX_COUNT(199)) tick_gen_inst (
        .clk(clk), .rst(rst), .tick_500k(tick_500k_wire)
    );

    master_counter #(.MAX_SAMPLE(499)) counter_inst (
        .clk(clk), .rst(rst), .tick_500k(tick_500k_wire), .count(count)
    );

    signal_generators sig_gen_inst (
        .clk(clk), .master_count(count), .tick_500k(tick_500k_wire),
        .sig_50k(sig_50k), .sig_10k(sig_10k), .dc_high(dc_high), .dc_low(dc_low)
    );

    multiplexer mux_inst (
        .clk(clk), .master_count(count), 
        .sig_50k(sig_50k), .sig_10k(sig_10k), .dc_high(dc_high), .dc_low(dc_low), 
        .tx_serial(tx_serial)
    );

    demultiplexer demux_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire), 
        .rx_serial(tx_serial), 
        
        .we_50k(we_50k_rx),
        .addr_50k(addr_50k_rx),
        .data_50k(data_50k_rx),
        
        .we_10k(we_10k_rx),
        .addr_10k(addr_10k_rx),
        .data_10k(data_10k_rx)
    );

    wire [7:0] steady_read_addr;
    
    continuous_reader reader_inst (
        .clk(clk),
        .rst(rst),
        .tick_500k(tick_500k_wire),
        .read_addr(steady_read_addr) 
    );

    wire [7:0] final_50k_wave;
    wire [7:0] final_10k_wave;

    receiver_bram rx_tank_50k (
        .clk(clk),
        .we_a(we_50k_rx),             
        .addr_a(addr_50k_rx),     
        .data_a(data_50k_rx),         
        
        .addr_b(steady_read_addr),   
        .data_b(final_50k_wave)       
    );

    receiver_bram rx_tank_10k (
        .clk(clk),
        .we_a(we_10k_rx),           
        .addr_a(addr_10k_rx),         
        .data_a(data_10k_rx),       
        
        .addr_b(steady_read_addr),    
        .data_b(final_10k_wave)      
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    integer file_id;
    real time_us = 0.0;

    initial begin
        file_id = $fopen("reconstructed_output.txt", "w");
        $fdisplay(file_id, "Time_us,Sig_50k,Sig_10k");
    end

    always @(posedge clk) begin
        if (tick_500k_wire) begin
            $fdisplay(file_id, "%f,%d,%d", time_us, $signed(final_50k_wave), $signed(final_10k_wave));
            time_us = time_us + 2.0; 
        end
    end

    initial begin
        rst = 1;
        #100;
        rst = 0;
        #2000000; 
        $fclose(file_id); 
        $finish;
    end
endmodule
