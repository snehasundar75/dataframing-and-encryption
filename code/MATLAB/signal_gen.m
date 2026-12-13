data = readmatrix('dds_blockdesign_output.txt');
time_us = data(:, 1);
rx_50k  = data(:, 2);
rx_10k  = data(:, 3);

rx_50k(isnan(rx_50k)) = 0;
rx_10k(isnan(rx_10k)) = 0;
latency= 30e-6;

rx_50k(rx_50k > 127) = rx_50k(rx_50k > 127) - 256;
rx_10k(rx_10k > 127) = rx_10k(rx_10k > 127) - 256;

t_sec = time_us * 1e-6;

amplitude = 127;
offset =0; 
t_analog = linspace(0, 2.0e-3, 10000);

orig_50k = amplitude * sin(2 * pi * 50000 * (t_analog-latency)) + offset;
orig_10k = amplitude * sin(2 * pi * 10000 * (t_analog-latency)) + offset;
subplot(2,1,1);
plot(t_analog, orig_50k, 'k-', 'LineWidth', 1.5); 
hold on;
stairs(t_sec, rx_50k, 'r', 'LineWidth', 1.5);
plot(t_sec, rx_50k, 'ro', 'MarkerSize', 3, 'MarkerFaceColor', 'r');
hold off;

xlabel('Time (s)'); ylabel('Amplitude (8-bit)');
legend('Theoretical Analog Wave', 'Vivado Output ', 'Location', 'best');
xlim([0.4e-3, 0.6e-3]); 
grid on;
subplot(2,1,2);
plot(t_analog, orig_10k, 'y-', 'LineWidth', 1.5); 
hold on;
plot(t_sec, rx_10k);
hold off;

title('10 kHz Channel: Original Math vs. Hardware Reconstruction');
xlabel('Time (s)'); ylabel('Amplitude (8-bit)');
legend('Theoretical Analog Wave', 'Vivado Output' , 'Location', 'best');
xlim([0.8e-3, 1.4e-3]);
grid on;
saveas(gcf, 'TDM_input_Verification.jpg');