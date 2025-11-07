% DISCRETE_SIGNAL_FFT - FFT analysis for discrete measured data
%
% Analyzes discrete signal data using FFT for spectral analysis
% when analytical function is not available
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FFT ANALYSIS FOR DISCRETE SIGNAL DATA\n');
fprintf('=================================================================\n\n');

%% Generate Sample Data (Replace with your actual measured data)
fprintf('--- Generating Sample Signal Data ---\n');

% Sampling parameters
Fs = 1000;              % Sampling frequency (Hz)
T = 1/Fs;               % Sampling period
L = 2000;               % Length of signal
t = (0:L-1)*T;          % Time vector

% Example: Composite signal with multiple frequencies
% Replace this with your actual data: signal = your_data;
f1 = 10;  % 10 Hz component
f2 = 25;  % 25 Hz component
f3 = 50;  % 50 Hz component

signal = 1.5*sin(2*pi*f1*t) + 0.8*sin(2*pi*f2*t) + 0.3*sin(2*pi*f3*t) + 0.2*randn(size(t));

fprintf('Signal Statistics:\n');
fprintf('  Sampling Frequency: %d Hz\n', Fs);
fprintf('  Duration: %.2f seconds\n', L*T);
fprintf('  Number of Samples: %d\n', L);
fprintf('  Mean: %.4f\n', mean(signal));
fprintf('  Std Dev: %.4f\n', std(signal));
fprintf('  Min/Max: [%.4f, %.4f]\n\n', min(signal), max(signal));

%% Perform FFT Analysis
fprintf('--- Performing FFT Analysis ---\n');

% Apply window function to reduce spectral leakage
window = hann(L)';
signal_windowed = signal .* window;

% Compute FFT
Y = fft(signal_windowed);
P2 = abs(Y/L);                      % Two-sided spectrum
P1 = P2(1:floor(L/2)+1);            % Single-sided spectrum
P1(2:end-1) = 2*P1(2:end-1);

% Frequency domain
f = Fs*(0:(floor(L/2)))/L;

% Phase spectrum
phase = angle(Y(1:floor(L/2)+1));

% Power spectral density
PSD = (abs(Y).^2) / (L * Fs);
PSD_single = PSD(1:floor(L/2)+1);
PSD_single(2:end-1) = 2*PSD_single(2:end-1);

fprintf('FFT Results:\n');
fprintf('  Frequency Resolution: %.4f Hz\n', Fs/L);
fprintf('  Maximum Frequency: %.2f Hz\n', Fs/2);
fprintf('  Spectral Points: %d\n\n', length(f));

%% Find Dominant Frequencies
fprintf('--- Identifying Dominant Frequencies ---\n');

% Find peaks in magnitude spectrum
[peaks, locs] = findpeaks(P1, 'MinPeakHeight', 0.1*max(P1), 'SortStr', 'descend');
num_peaks = min(10, length(peaks));

fprintf('Top %d Dominant Frequencies:\n', num_peaks);
fprintf('  Rank | Frequency (Hz) | Magnitude | Phase (deg) | Power\n');
fprintf('  -----|----------------|-----------|-------------|-------\n');
for i = 1:num_peaks
    freq_peak = f(locs(i));
    mag_peak = peaks(i);
    phase_peak = phase(locs(i)) * 180/pi;
    power_peak = PSD_single(locs(i));
    fprintf('   %2d  |    %8.4f    |  %7.4f  |   %7.2f   | %.2e\n', ...
        i, freq_peak, mag_peak, phase_peak, power_peak);
end
fprintf('\n');

%% Compute Total Harmonic Distortion (THD)
if num_peaks >= 2
    fundamental_power = peaks(1)^2;
    harmonic_power = sum(peaks(2:end).^2);
    THD = sqrt(harmonic_power / fundamental_power) * 100;
    fprintf('Total Harmonic Distortion: %.2f%%\n\n', THD);
end

%% Signal-to-Noise Ratio
signal_power = sum(P1(locs(1:num_peaks)).^2);
total_power = sum(P1.^2);
noise_power = total_power - signal_power;
SNR = 10*log10(signal_power / noise_power);
fprintf('Signal-to-Noise Ratio: %.2f dB\n\n', SNR);

%% Visualizations
fprintf('--- Generating Visualizations ---\n');

% Figure 1: Time-domain signal
figure('Position', [50, 50, 1200, 800]);

subplot(3, 2, 1);
plot(t, signal, 'b-', 'LineWidth', 1);
grid on;
xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Amplitude', 'FontSize', 11, 'FontWeight', 'bold');
title('Original Signal (Time Domain)', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(0.5, max(t))]);  % Show first 0.5 seconds

subplot(3, 2, 2);
plot(t, signal_windowed, 'r-', 'LineWidth', 1);
grid on;
xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Amplitude', 'FontSize', 11, 'FontWeight', 'bold');
title('Windowed Signal (Hann Window)', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(0.5, max(t))]);

% Figure 2: Magnitude spectrum (linear)
subplot(3, 2, 3);
plot(f, P1, 'b-', 'LineWidth', 1.5);
hold on;
plot(f(locs(1:num_peaks)), peaks(1:num_peaks), 'ro', 'MarkerSize', 10, ...
    'MarkerFaceColor', 'r');
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Magnitude', 'FontSize', 11, 'FontWeight', 'bold');
title('Magnitude Spectrum (Linear Scale)', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(200, max(f))]);

% Figure 3: Magnitude spectrum (logarithmic)
subplot(3, 2, 4);
semilogy(f, P1, 'b-', 'LineWidth', 1.5);
hold on;
semilogy(f(locs(1:num_peaks)), peaks(1:num_peaks), 'ro', 'MarkerSize', 10, ...
    'MarkerFaceColor', 'r');
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Magnitude (log scale)', 'FontSize', 11, 'FontWeight', 'bold');
title('Magnitude Spectrum (Log Scale)', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(200, max(f))]);

% Figure 4: Power Spectral Density
subplot(3, 2, 5);
plot(f, 10*log10(PSD_single), 'b-', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Power/Frequency (dB/Hz)', 'FontSize', 11, 'FontWeight', 'bold');
title('Power Spectral Density', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(200, max(f))]);

% Figure 5: Phase spectrum
subplot(3, 2, 6);
plot(f, phase*180/pi, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Phase (degrees)', 'FontSize', 11, 'FontWeight', 'bold');
title('Phase Spectrum', 'FontSize', 13, 'FontWeight', 'bold');
xlim([0, min(200, max(f))]);
ylim([-200, 200]);

%% Spectrogram (Time-Frequency Analysis)
fprintf('Generating spectrogram...\n');

figure('Position', [100, 100, 1200, 500]);
spectrogram(signal, hamming(256), 250, 256, Fs, 'yaxis');
title('Spectrogram: Time-Frequency Analysis', 'FontSize', 14, 'FontWeight', 'bold');
colorbar;
ylim([0, 0.2]);  % Focus on lower frequencies

%% Reconstruction from FFT
fprintf('Reconstructing signal from FFT coefficients...\n');

% Reconstruct using inverse FFT
signal_reconstructed = real(ifft(Y));

% Remove window effect
signal_reconstructed = signal_reconstructed ./ window;
signal_reconstructed(window < 0.01) = signal(window < 0.01);  % Handle zeros

% Compute reconstruction error
recon_error = signal - signal_reconstructed;
rmse = sqrt(mean(recon_error.^2));

figure('Position', [150, 150, 1200, 400]);
subplot(1, 2, 1);
plot(t, signal, 'b-', 'LineWidth', 1.5);
hold on;
plot(t, signal_reconstructed, 'r--', 'LineWidth', 1);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
title('Signal Reconstruction from FFT', 'FontSize', 14, 'FontWeight', 'bold');
legend('Original', 'Reconstructed', 'Location', 'best');
xlim([0, min(0.5, max(t))]);

subplot(1, 2, 2);
plot(t, recon_error, 'k-', 'LineWidth', 1);
grid on;
xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Error', 'FontSize', 12, 'FontWeight', 'bold');
title(sprintf('Reconstruction Error (RMSE: %.2e)', rmse), ...
    'FontSize', 14, 'FontWeight', 'bold');
xlim([0, min(0.5, max(t))]);

%% Frequency Band Analysis
fprintf('\n--- Frequency Band Power Analysis ---\n');

% Define frequency bands
bands = [0 5; 5 15; 15 30; 30 60; 60 100];
band_names = {'DC-5 Hz', '5-15 Hz', '15-30 Hz', '30-60 Hz', '60-100 Hz'};
band_power = zeros(size(bands, 1), 1);

for i = 1:size(bands, 1)
    idx = (f >= bands(i,1)) & (f <= bands(i,2));
    band_power(i) = sum(PSD_single(idx));
end

total_power = sum(band_power);
band_power_percent = (band_power / total_power) * 100;

fprintf('Frequency Band Power Distribution:\n');
fprintf('  Band         | Power      | Percentage\n');
fprintf('  -------------|------------|------------\n');
for i = 1:length(band_names)
    fprintf('  %-12s | %.4e | %6.2f%%\n', band_names{i}, ...
        band_power(i), band_power_percent(i));
end
fprintf('\n');

% Visualize band power
figure('Position', [200, 200, 800, 500]);
bar(band_power_percent, 'FaceColor', [0.2 0.6 0.8]);
set(gca, 'XTickLabel', band_names);
xlabel('Frequency Band', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Power (%)', 'FontSize', 12, 'FontWeight', 'bold');
title('Power Distribution Across Frequency Bands', ...
    'FontSize', 14, 'FontWeight', 'bold');
grid on;
xtickangle(45);

%% Export Results
fprintf('--- Exporting Results ---\n');

% Create results structure
results.signal = signal;
results.time = t;
results.sampling_freq = Fs;
results.frequency = f;
results.magnitude = P1;
results.phase = phase;
results.PSD = PSD_single;
results.dominant_frequencies = f(locs(1:num_peaks));
results.dominant_magnitudes = peaks(1:num_peaks);
results.SNR_dB = SNR;
if exist('THD', 'var')
    results.THD_percent = THD;
end

% Save to file
save('fft_analysis_results.mat', 'results');
fprintf('Results saved to: fft_analysis_results.mat\n');

% Export to CSV
csvwrite('frequency_spectrum.csv', [f' P1' phase*180/pi]);
fprintf('Spectrum exported to: frequency_spectrum.csv\n');

fprintf('\n=================================================================\n');
fprintf('  FFT ANALYSIS COMPLETE\n');
fprintf('=================================================================\n');
fprintf('Sampling Rate: %d Hz\n', Fs);
fprintf('Signal Duration: %.2f s\n', L*T);
fprintf('Frequency Resolution: %.4f Hz\n', Fs/L);
fprintf('Number of Dominant Frequencies: %d\n', num_peaks);
fprintf('Signal-to-Noise Ratio: %.2f dB\n', SNR);
if exist('THD', 'var')
    fprintf('Total Harmonic Distortion: %.2f%%\n', THD);
end
fprintf('=================================================================\n\n');

fprintf('✓ All FFT analysis complete!\n');
fprintf('✓ Results saved and figures generated.\n\n');
