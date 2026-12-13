//Copyright 1986-2019 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2019.1 (win64) Build 2552052 Fri May 24 14:49:42 MDT 2019
//Date        : Mon Jul  6 13:23:03 2026
//Host        : LAPTOP-JT8VD20Q running 64-bit major release  (build 9200)
//Command     : generate_target dds_signal_generator_wrapper.bd
//Design      : dds_signal_generator_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module dds_signal_generator_wrapper
   (clk,
    sig_10k,
    sig_50k,
    tick_500k);
  input clk;
  output [7:0]sig_10k;
  output [7:0]sig_50k;
  input tick_500k;

  wire clk;
  wire [7:0]sig_10k;
  wire [7:0]sig_50k;
  wire tick_500k;

  dds_signal_generator dds_signal_generator_i
       (.clk(clk),
        .sig_10k(sig_10k),
        .sig_50k(sig_50k),
        .tick_500k(tick_500k));
endmodule
