clc;clear;
close all;
fs = 500000;          
dt = 1/fs;            
frame_duration = 0.001;  
t = 0:dt:frame_duration-dt; 
f1 = 50000;
f2 = 10000;
s1 = cos(2*pi*f1*t);
s2 = cos(2*pi*f2*t);
high = 1*ones(1,length(t));
low  = zeros(1,length(t));
subframes = 4;
T50 = 0.1e-3;   % 0.4 ms - 50 kHz
T10 = 0.1e-3;   % 0.4 ms - 10 kHz
TH  = 0.02e-3;  % 0.08 ms - 5v
TL  = 0.03e-3;  % 0.12 ms - 0v

N50 = round(T50 * fs); 
N10 = round(T10 * fs); 
NH  = round(TH * fs);  
NL  = round(TL * fs);  
slots_subframe = N50 + N10 + NH + NL;
total_slots = slots_subframe * subframes;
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

fprintf('Frame (%d x %d):\n', subframes, slots_subframe);
disp(frame);
serial = reshape(frame.',1,[]);
fprintf('\nserialized stream length: %d\n', length(serial));
subframe_duration = T50 + T10 + TH + TL;
fprintf('\nFrame Size      = %g ms\n', frame_duration * 1000);
fprintf('Subframe Size   = %g ms\n', subframe_duration * 1000);
fprintf('Sampling Rate   = %g kHz\n\n', fs / 1000);
% Reconstruction-------------------------------------------------------
r_s1 = [];
r_s2 = [];
r_high = [];
r_low = [];
pointer = 1;
for k = 1:subframes
    r_s1 = [r_s1, serial(pointer : pointer+N50-1)];
    pointer = pointer + N50;
    
    r_s2 = [r_s2, serial(pointer : pointer+N10-1)];
    pointer = pointer + N10;
    
    r_high = [r_high, serial(pointer : pointer+NH-1)];
    pointer = pointer + NH;
    
    r_low = [r_low, serial(pointer : pointer+NL-1)];
    pointer = pointer + NL;
end
t_reconstructed = (0:length(r_s1)-1) * dt;
subplot(4,1,1);
plot(t_reconstructed, s1(1:length(r_s1)), 'k-');
hold on;
plot(t_reconstructed, r_s1, 'r--'); 
title('Reconstructed 50 kHz Signal');
xlabel('Time (s)'); ylabel('Amplitude');
hold off;
t_reconstructed=(0: length(r_s2)-1)*dt;
subplot(4,1,2)
plot(t_reconstructed,s2(1:length(r_s2)));
hold on;
plot(t_reconstructed,r_s2,"b--");
title("Reconstruction of 10 kHz");
legend ;
hold off;
t_reconstructed=(0: length(r_high)-1)*dt;
subplot(4,1,3)
plot(t_reconstructed, high(1:length(r_high)),"k--");
title('Reconstructed Dc high Signal');

hold on;
plot(t_reconstructed, r_high);
legend orignsl-signal reconstructed_signal;
hold off;
t_reconstructed=(0: length(r_low)-1)*dt;
subplot(4,1,4);
plot(t_reconstructed,low(1:length(r_low)),"g");
hold on;
plot(t_reconstructed, r_low,"r--");
title('Reconstructed Dc low Signal');

legend orignal_signal reconstructed_signal;
hold off;
figure; % Opens a new window for the serial plot
t_serial = (0:length(serial)-1) * dt; % Create a continuous time vector for the whole stream

plot(t_serial, serial, 'k-', 'LineWidth', 1.2);
title('Serialized TDM Stream (Combined Frame)');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

% Optional: Add vertical lines to show exactly where the boundaries are!
hold on;
xline(T50, 'r--', '10k Start');
xline(T50 + T10, 'r--', 'High Start');
xline(T50 + T10 + TH, 'r--', 'Low Start');
hold off;
