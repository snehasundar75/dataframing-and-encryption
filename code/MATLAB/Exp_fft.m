
clear; clc; close all;

fs_sample   = 500e3;
fs_transmit = 2e6;

frame_duration = 1e-3; 

N_samples = fs_sample * frame_duration; 

t_sample = (0:N_samples-1) / fs_sample; 

sig_50k = sin(2*pi*50e3 * t_sample);   
sig_10k = sin(2*pi*10e3 * t_sample);   
dc_high = 5 * ones(1, N_samples);      
dc_low  = 0 * ones(1, N_samples);      

tdm_stream = [sig_50k, sig_10k, dc_high, dc_low];

t_transmit = (0:length(tdm_stream)-1) / fs_transmit;


rx_50k = tdm_stream(1:500);
rx_10k = tdm_stream(501:1000);


figure('Name', '500 kHz Sampling over 2 MHz Channel', 'Color', 'w');

N_fft = length(rx_50k); % 500 samples
fft_50k = abs(fft(rx_50k) / N_fft);
fft_50k_single = fft_50k(1:N_fft/2+1);
fft_50k_single(2:end-1) = 2 * fft_50k_single(2:end-1);

f_axis = fs_sample * (0:(N_fft/2)) / N_fft; 

plot(f_axis, fft_50k_single, 'b', 'LineWidth', 1.5);
title('FFT of Reconstructed 50 kHz Signal (no Data Loss)');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;
