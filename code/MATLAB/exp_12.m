clc; clear; close all;
fs = 500000;          
dt = 1/fs;            
frame_duration = 0.001;  
t = 0:dt:frame_duration-dt; 
s1   = cos(2*pi*50000*t);
s2   = cos(2*pi*10000*t);
high = 5 * ones(1, length(t));
low  = zeros(1, length(t));

subframes = 1;
N50 = round(0.4e-3 * fs); 
N10 = round(0.4e-3 * fs); 
NH  = round(0.08e-3 * fs);  
NL  = round(0.12e-3 * fs);  
serial_stream = framing(s1, s2, high, low, N50, N10, NH, NL, subframes);
[r_s1, r_s2, r_high, r_low] = deframing(serial_stream, N50, N10, NH, NL, subframes);
plot_results(dt, s1, s2, high, low, r_s1, r_s2, r_high, r_low, subframes);

subframes = 2;
N50 = round(0.2e-3 * fs); 
N10 = round(0.2e-3 * fs); 
NH  = round(0.04e-3 * fs);  
NL  = round(0.06e-3 * fs);  
serial_stream = framing(s1, s2, high, low, N50, N10, NH, NL, subframes);
[r_s1, r_s2, r_high, r_low] = deframing(serial_stream, N50, N10, NH, NL, subframes);
plot_results(dt, s1, s2, high, low, r_s1, r_s2, r_high, r_low, subframes);

subframes = 4;
N50 = round(0.1e-3 * fs); 
N10 = round(0.1e-3 * fs); 
NH  = round(0.02e-3 * fs);  
NL  = round(0.03e-3 * fs);  
serial_stream = framing(s1, s2, high, low, N50, N10, NH, NL, subframes);
[r_s1, r_s2, r_high, r_low] = deframing(serial_stream, N50, N10, NH, NL, subframes);
plot_results(dt, s1, s2, high, low, r_s1, r_s2, r_high, r_low, subframes);

function serial = framing(s1, s2, high, low, N50, N10, NH, NL, subframes)
    slots_subframe = N50 + N10 + NH + NL;
    frame = zeros(subframes, slots_subframe);
    i1 = 1; i2 = 1; i3 = 1; i4 = 1;
    
    for k = 1:subframes
        frame(k, 1:N50) = s1(i1:i1+N50-1);
        i1 = i1 + N50;
        
        frame(k, N50+1:N50+N10) = s2(i2:i2+N10-1);
        i2 = i2 + N10;
        
        frame(k, N50+N10+1:N50+N10+NH) = high(i3:i3+NH-1);
        i3 = i3 + NH;
        
        frame(k, N50+N10+NH+1:end) = low(i4:i4+NL-1);
        i4 = i4 + NL;
    end
    serial = reshape(frame.', 1, []);
end

function [r_s1, r_s2, r_high, r_low] = deframing(serial, N50, N10, NH, NL, subframes)
    r_s1 = [];
    r_s2 = [];
    r_high = [];
    r_low = [];
    p1 = 1;
    for k = 1:subframes
        r_s1 = [r_s1, serial(p1 : p1+N50-1)];
        p1 = p1 + N50;
        r_s2 = [r_s2, serial(p1 : p1+N10-1)];
        p1 = p1 + N10;
        r_high = [r_high, serial(p1 : p1+NH-1)];
        p1 = p1 + NH;
        r_low = [r_low, serial(p1 : p1+NL-1)];
        p1 = p1 + NL;
    end
end

function plot_results(dt, s1, s2, high, low, r_s1, r_s2, r_high, r_low, subframes)
    title_text = sprintf('No of frames = %d', subframes);
    
    figure('Name', title_text, 'NumberTitle', 'off', 'Position', [100, 100, 800, 800]);
    sgtitle(title_text, 'FontSize', 16, 'FontWeight', 'bold');
    t_rx1 = (0:length(r_s1)-1) * dt;
    subplot(4,1,1);
    plot(t_rx1, s1(1:length(r_s1)), 'k-'); hold on;
    plot(t_rx1, r_s1, 'g--'); hold off;
    title('Reconstructed 50 kHz Signal');
    legend('Original', 'Reconstructed'); 
   
    t_rx2 = (0:length(r_s2)-1) * dt;
    subplot(4,1,2);
    plot(t_rx2, s2(1:length(r_s2)), 'k-'); hold on;
    plot(t_rx2, r_s2, 'g--'); hold off;
    title('Reconstructed 10 kHz Signal');
    legend('Original', 'Reconstructed');
    
    t_rx3 = (0:length(r_high)-1) * dt;
    subplot(4,1,3);
    plot(t_rx3, high(1:length(r_high)), 'k-'); hold on;
    plot(t_rx3, r_high, 'g--'); hold off;
    title('Reconstructed DC High (5V)');
    legend('Original', 'Reconstructed');
    
    t_rx4 = (0:length(r_low)-1) * dt;
    subplot(4,1,4);
    plot(t_rx4, low(1:length(r_low))); hold on;
    plot(t_rx4, r_low, 'r--'); hold off;
    title('Reconstructed DC Low (0V)');
    legend('Original', 'Reconstructed');
end