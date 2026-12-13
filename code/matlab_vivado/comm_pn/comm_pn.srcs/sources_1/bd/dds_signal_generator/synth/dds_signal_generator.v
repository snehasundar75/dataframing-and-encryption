//Copyright 1986-2019 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2019.1 (win64) Build 2552052 Fri May 24 14:49:42 MDT 2019
//Date        : Mon Jul  6 13:23:03 2026
//Host        : LAPTOP-JT8VD20Q running 64-bit major release  (build 9200)
//Command     : generate_target dds_signal_generator.bd
//Design      : dds_signal_generator
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "dds_signal_generator,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=dds_signal_generator,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=2,numReposBlks=2,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=OOC_per_IP}" *) (* HW_HANDOFF = "dds_signal_generator.hwdef" *) 
module dds_signal_generator
   (clk,
    sig_10k,
    sig_50k,
    tick_500k);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 CLK.CLK CLK" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CLK.CLK, CLK_DOMAIN dds_signal_generator_clk, FREQ_HZ 100000000, INSERT_VIP 0, PHASE 0.000" *) input clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.SIG_10K DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.SIG_10K, LAYERED_METADATA undef" *) output [7:0]sig_10k;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.SIG_50K DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.SIG_50K, LAYERED_METADATA undef" *) output [7:0]sig_50k;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clockenable:1.0 CE.TICK_500K CE" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME CE.TICK_500K, POLARITY ACTIVE_LOW" *) input tick_500k;

  wire clk_1;
  wire [7:0]dds_compiler_0_m_axis_data_tdata;
  wire [7:0]dds_compiler_1_m_axis_data_tdata;
  wire tick_500k_1;

  assign clk_1 = clk;
  assign sig_10k[7:0] = dds_compiler_1_m_axis_data_tdata;
  assign sig_50k[7:0] = dds_compiler_0_m_axis_data_tdata;
  assign tick_500k_1 = tick_500k;
  dds_signal_generator_dds_compiler_0_0 dds_compiler_0
       (.aclk(clk_1),
        .aclken(tick_500k_1),
        .m_axis_data_tdata(dds_compiler_0_m_axis_data_tdata));
  dds_signal_generator_dds_compiler_1_0 dds_compiler_1
       (.aclk(clk_1),
        .aclken(tick_500k_1),
        .m_axis_data_tdata(dds_compiler_1_m_axis_data_tdata));
endmodule
