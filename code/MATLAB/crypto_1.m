clc; clear; close all;

file_path = "C:\Users\sneha\Desktop\Internship\DRDO\matlab_vivado\project_1_crypto\project_1_crypto.sim\sim_1\behav\xsim\reconstructed_encdec_1ms_orig.txt";

data = readmatrix(file_path);

time_us = data(:, 1);
rx_50k  = data(:, 2);
rx_10k  = data(:, 3);
%rx_50k(rx_50k > 127) = rx_50k(rx_50k > 127) - 256;
%rx_10k(rx_10k > 127) = rx_10k(rx_10k > 127) - 256;

t_sec = time_us * 1e-6;
amplitude = 127;
offset = 0;
latency1 =3e-3;
latency2 = 3e-3;
t_analog = linspace(0, 6.0e-3, 10000);

orig_50k = amplitude * sin(2 * pi * 50000 * (t_analog-latency1)) + offset;
orig_10k = amplitude * sin(2 * pi * 10000 * (t_analog-latency2)) + offset;

subplot(2,1,1);
plot(t_analog, orig_50k, 'k-', 'LineWidth', 1.5); 
hold on;
plot(t_sec, rx_50k, "g--");
hold off;
title('50 kHz Channel: Original vs Reconstruction');
xlabel('Time (s)'); ylabel('Amplitude (8-bit)');
legend('Theoretical Analog Wave', 'Vivado Output');
xlim([2e-3, 3e-3]); 
grid on;

subplot(2,1,2);
plot(t_analog, orig_10k, 'k-', 'LineWidth', 1.5); 
hold on;
plot(t_sec, rx_10k, "g--");
hold off;
title('10 kHz Channel: Original vs. Reconstruction');
xlabel('Time (s)'); ylabel('Amplitude (8-bit)');
legend('Theoretical Analog Wave', 'Vivado Output');
xlim([2e-3, 3e-3]);
grid on;

saveas(gcf, 'Verification.jpg');