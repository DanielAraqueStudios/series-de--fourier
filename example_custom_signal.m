% EXAMPLE_CUSTOM_SIGNAL - Fourier analysis of user-defined custom signal
%
% Template for analyzing custom periodic signals with full Fourier toolkit
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FOURIER SERIES ANALYSIS: CUSTOM SIGNAL\n');
fprintf('=================================================================\n\n');

%% Signal Definition - CUSTOMIZE THIS SECTION
% Define your custom periodic signal here
% Examples:
% 1. Half-wave rectified sine: @(t) max(0, sin(2*pi*t/T))
% 2. Full-wave rectified sine: @(t) abs(sin(2*pi*t/T))
% 3. Pulse train: @(t) double(mod(t, T) < T*duty_cycle)
% 4. Combination: @(t) sin(2*pi*t/T) + 0.3*sin(6*pi*t/T)

period = 2*pi;              % Signal period (T)
num_harmonics = 50;         % Number of harmonics to compute

% Example: Half-wave rectified sine wave
custom_signal = @(t) max(0, sin(2*pi*t/period));
signal_name = 'Half-Wave Rectified Sine';

% Alternative examples (uncomment to use):
% custom_signal = @(t) abs(sin(2*pi*t/period));
% signal_name = 'Full-Wave Rectified Sine';

% custom_signal = @(t) exp(-mod(t, period)/period);
% signal_name = 'Exponential Decay (Periodic)';

fprintf('Signal Parameters:\n');
fprintf('  Type: %s\n', signal_name);
fprintf('  Period: %.4f s\n', period);
fprintf('  Fundamental Frequency: %.4f Hz\n', 1/period);
fprintf('  Number of Harmonics: %d\n\n', num_harmonics);

%% Create Fourier Analyzer
analyzer = FourierSeriesAnalyzer(custom_signal, period, num_harmonics, 2000);

%% Symmetry Analysis
fprintf('--- Checking Signal Symmetry ---\n');
analyzer.checkSymmetry();

%% Compute Fourier Coefficients
fprintf('--- Computing Fourier Coefficients ---\n');
[a0, an, bn] = analyzer.computeTrigCoefficients('numerical');

%% Signal Reconstruction
t_eval = analyzer.time_vector;
signal_original = custom_signal(t_eval);
signal_reconstructed = analyzer.reconstructSignal(a0, an, bn, t_eval);

fprintf('Signal Statistics:\n');
fprintf('  Original: Mean = %.4f, RMS = %.4f\n', ...
    mean(signal_original), sqrt(mean(signal_original.^2)));
fprintf('  Reconstructed: Mean = %.4f, RMS = %.4f\n\n', ...
    mean(signal_reconstructed), sqrt(mean(signal_reconstructed.^2)));

%% Error Analysis
fprintf('--- Error Analysis ---\n');
[error_L2, error_Linf, relative_error] = analyzer.computeError(a0, an, bn);

%% Frequency Spectrum Analysis
fprintf('--- Frequency Spectrum ---\n');
[magnitude, phase, frequencies] = analyzer.computeSpectrum(an, bn);

% Find dominant harmonics
[sorted_mag, idx] = sort(magnitude, 'descend');
dominant_harmonics = idx(1:min(5, length(idx)));

fprintf('Top 5 Dominant Harmonics:\n');
for i = 1:length(dominant_harmonics)
    n = dominant_harmonics(i);
    fprintf('  Harmonic %d: Frequency = %.4f Hz, Magnitude = %.4f\n', ...
        n, frequencies(n), magnitude(n));
end
fprintf('\n');

%% FFT Analysis
fprintf('--- FFT Analysis ---\n');
[fft_mag, fft_phase, fft_freq] = analyzer.performFFT();

%% Complex Fourier Series
fprintf('--- Complex Exponential Form ---\n');
[cn, freq_complex] = analyzer.computeComplexCoefficients();

%% Parseval's Theorem Verification
fprintf('--- Energy Conservation ---\n');
energy_ratio = analyzer.verifyParseval(a0, an, bn);

%% Convergence Study
fprintf('--- Convergence Analysis ---\n');
N_values = round(logspace(0, log10(num_harmonics), 10));
N_values = unique(min(N_values, num_harmonics));
errors_L2 = zeros(size(N_values));
errors_Linf = zeros(size(N_values));

for i = 1:length(N_values)
    N = N_values(i);
    sig_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
    err = signal_original - sig_approx;
    errors_L2(i) = sqrt(trapz(t_eval, err.^2));
    errors_Linf(i) = max(abs(err));
end

fprintf('Convergence Results:\n');
for i = 1:min(5, length(N_values))
    fprintf('  N=%3d: L² = %.4e, L∞ = %.4e\n', ...
        N_values(i), errors_L2(i), errors_Linf(i));
end
fprintf('\n');

%% Comprehensive Visualizations
fprintf('=================================================================\n');
fprintf('  GENERATING VISUALIZATIONS\n');
fprintf('=================================================================\n\n');

% 1. Time-domain comparison
fprintf('[1/8] Time-domain comparison...\n');
FourierVisualization.plotTimeComparison(t_eval, signal_original, ...
    signal_reconstructed, num_harmonics, signal_name);

% 2. Frequency spectrum (magnitude and phase)
fprintf('[2/8] Frequency spectrum...\n');
FourierVisualization.plotFrequencySpectrum(frequencies, magnitude, ...
    phase, signal_name);

% 3. FFT spectrum
fprintf('[3/8] FFT analysis...\n');
FourierVisualization.plotFFTSpectrum(fft_freq, fft_mag, signal_name, ...
    min(20, max(frequencies)));

% 4. Convergence analysis
fprintf('[4/8] Convergence study...\n');
FourierVisualization.plotConvergenceAnalysis(N_values, errors_L2, ...
    errors_Linf, signal_name);

% 5. 3D visualization
fprintf('[5/8] 3D spectrum...\n');
FourierVisualization.plot3DSpectrum(t_eval, signal_original, ...
    frequencies(1:min(20, length(frequencies))), ...
    magnitude(1:min(20, length(magnitude))), signal_name);

% 6. Coefficient decay
fprintf('[6/8] Coefficient decay...\n');
FourierVisualization.plotCoefficientDecay(an, bn, signal_name);

% 7. Multi-resolution comparison
fprintf('[7/8] Multi-resolution comparison...\n');
N_compare = round(linspace(5, num_harmonics, 4));
figure('Position', [100, 100, 1200, 800]);
for i = 1:4
    N = N_compare(i);
    signal_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
    
    subplot(2, 2, i);
    plot(t_eval, signal_original, 'b-', 'LineWidth', 2);
    hold on;
    plot(t_eval, signal_approx, 'r--', 'LineWidth', 1.5);
    grid on;
    xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Amplitude', 'FontSize', 11, 'FontWeight', 'bold');
    title(sprintf('%s: %d Harmonics', signal_name, N), ...
        'FontSize', 12, 'FontWeight', 'bold');
    legend('Original', 'Fourier', 'Location', 'best');
end

% 8. Spectral power distribution
fprintf('[8/8] Power spectral density...\n');
figure('Position', [100, 100, 1000, 500]);
power = magnitude.^2;
total_power = sum(power);
power_percent = (power / total_power) * 100;

subplot(1, 2, 1);
bar(frequencies(1:min(20, length(frequencies))), ...
    power(1:min(20, length(power))), 'FaceColor', [0.2, 0.6, 0.8]);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Power', 'FontSize', 12, 'FontWeight', 'bold');
title(sprintf('%s: Power Spectral Density', signal_name), ...
    'FontSize', 14, 'FontWeight', 'bold');

subplot(1, 2, 2);
cumulative_power = cumsum(power_percent);
plot(1:length(cumulative_power), cumulative_power, 'b-', 'LineWidth', 2);
grid on;
xlabel('Harmonic Number', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Cumulative Power (%)', 'FontSize', 12, 'FontWeight', 'bold');
title('Cumulative Power Distribution', 'FontSize', 14, 'FontWeight', 'bold');
yline(90, 'r--', '90%', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');
yline(99, 'g--', '99%', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');

% Find harmonics needed for 90% and 99% power
N_90 = find(cumulative_power >= 90, 1);
N_99 = find(cumulative_power >= 99, 1);
fprintf('\nPower Distribution:\n');
fprintf('  Harmonics for 90%% power: %d\n', N_90);
fprintf('  Harmonics for 99%% power: %d\n\n', N_99);

fprintf('All visualizations complete!\n\n');

%% Optional: Progressive Animation
fprintf('--- Optional Features ---\n');
user_choice = input('Run progressive series animation? (y/n): ', 's');
if strcmpi(user_choice, 'y')
    FourierVisualization.animateSeriesReconstruction(analyzer, a0, an, bn, ...
        signal_name);
end

%% Filtering Example (Optional)
user_choice = input('Demonstrate frequency filtering? (y/n): ', 's');
if strcmpi(user_choice, 'y')
    fprintf('\n--- Frequency Domain Filtering ---\n');
    
    % Low-pass filter: Keep only first N harmonics
    N_lowpass = 10;
    an_filtered = [an(1:N_lowpass), zeros(1, num_harmonics - N_lowpass)];
    bn_filtered = [bn(1:N_lowpass), zeros(1, num_harmonics - N_lowpass)];
    signal_lowpass = analyzer.reconstructSignal(a0, an_filtered, bn_filtered, t_eval);
    
    % High-pass filter: Remove first N harmonics
    N_highpass = 5;
    an_hp = [zeros(1, N_highpass), an(N_highpass+1:end)];
    bn_hp = [zeros(1, N_highpass), bn(N_highpass+1:end)];
    signal_highpass = analyzer.reconstructSignal(0, an_hp, bn_hp, t_eval);
    
    figure('Position', [100, 100, 1200, 600]);
    subplot(2, 2, 1);
    plot(t_eval, signal_original, 'b-', 'LineWidth', 2);
    grid on; title('Original Signal');
    xlabel('Time (s)'); ylabel('Amplitude');
    
    subplot(2, 2, 2);
    plot(t_eval, signal_lowpass, 'r-', 'LineWidth', 2);
    grid on; title(sprintf('Low-Pass Filtered (N≤%d)', N_lowpass));
    xlabel('Time (s)'); ylabel('Amplitude');
    
    subplot(2, 2, 3);
    plot(t_eval, signal_highpass, 'g-', 'LineWidth', 2);
    grid on; title(sprintf('High-Pass Filtered (N>%d)', N_highpass));
    xlabel('Time (s)'); ylabel('Amplitude');
    
    subplot(2, 2, 4);
    plot(t_eval, signal_lowpass + signal_highpass, 'm-', 'LineWidth', 2);
    grid on; title('Reconstructed (LP + HP)');
    xlabel('Time (s)'); ylabel('Amplitude');
    
    fprintf('Filtering demonstration complete!\n\n');
end

%% Summary Report
fprintf('=================================================================\n');
fprintf('  COMPREHENSIVE ANALYSIS SUMMARY\n');
fprintf('=================================================================\n');
fprintf('Signal: %s\n', signal_name);
fprintf('Period: %.4f s (Frequency: %.4f Hz)\n', period, 1/period);
fprintf('Harmonics Computed: %d\n', num_harmonics);
fprintf('\nAccuracy Metrics:\n');
fprintf('  L² Error: %.6e\n', error_L2);
fprintf('  L∞ Error: %.6e\n', error_Linf);
fprintf('  Relative Error: %.4f%%\n', relative_error);
fprintf('\nEnergy Conservation:\n');
fprintf('  Parseval Ratio: %.8f (ideal: 1.0)\n', energy_ratio);
fprintf('\nSpectral Characteristics:\n');
fprintf('  DC Component (a₀): %.6f\n', a0);
fprintf('  Dominant Harmonic: #%d (%.4f Hz)\n', dominant_harmonics(1), ...
    frequencies(dominant_harmonics(1)));
fprintf('  Power in first 10 harmonics: %.2f%%\n', cumulative_power(min(10, end)));
fprintf('\nComputational Efficiency:\n');
fprintf('  Sampling Rate: %d points/period\n', length(t_eval));
fprintf('  Harmonics for 90%% accuracy: %d\n', N_90);
fprintf('  Harmonics for 99%% accuracy: %d\n', N_99);
fprintf('=================================================================\n\n');

fprintf('✓ Analysis complete! Results available in workspace.\n');
fprintf('✓ All figures generated and ready for export.\n\n');

%% Save Results (Optional)
user_choice = input('Save results to file? (y/n): ', 's');
if strcmpi(user_choice, 'y')
    % Create results structure
    results.signal_name = signal_name;
    results.period = period;
    results.num_harmonics = num_harmonics;
    results.a0 = a0;
    results.an = an;
    results.bn = bn;
    results.error_L2 = error_L2;
    results.error_Linf = error_Linf;
    results.relative_error = relative_error;
    results.magnitude_spectrum = magnitude;
    results.phase_spectrum = phase;
    results.frequencies = frequencies;
    results.energy_ratio = energy_ratio;
    
    % Save to MAT file
    filename = sprintf('fourier_analysis_%s.mat', ...
        strrep(lower(signal_name), ' ', '_'));
    save(filename, 'results');
    fprintf('Results saved to: %s\n', filename);
    
    % Export summary to text file
    fid = fopen(sprintf('summary_%s.txt', strrep(lower(signal_name), ' ', '_')), 'w');
    fprintf(fid, 'FOURIER SERIES ANALYSIS SUMMARY\n');
    fprintf(fid, '================================\n\n');
    fprintf(fid, 'Signal: %s\n', signal_name);
    fprintf(fid, 'Period: %.4f s\n', period);
    fprintf(fid, 'Harmonics: %d\n', num_harmonics);
    fprintf(fid, 'L² Error: %.6e\n', error_L2);
    fprintf(fid, 'L∞ Error: %.6e\n', error_Linf);
    fprintf(fid, 'Relative Error: %.4f%%\n', relative_error);
    fprintf(fid, 'Parseval Ratio: %.8f\n', energy_ratio);
    fclose(fid);
    fprintf('Summary exported to text file.\n\n');
end

fprintf('MATLAB Fourier Analysis Session Complete!\n');
