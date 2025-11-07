% EXAMPLE_SQUARE_WAVE - Comprehensive Fourier analysis of square wave
%
% This script demonstrates complete Fourier series analysis workflow
% for a square wave signal including coefficient computation, signal
% reconstruction, convergence analysis, and spectral visualization.
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FOURIER SERIES ANALYSIS: SQUARE WAVE SIGNAL\n');
fprintf('=================================================================\n\n');

%% Signal Definition
% Square wave: f(t) = A for 0 < t < T/2, -A for T/2 < t < T
amplitude = 1;
period = 2*pi;
num_harmonics = 50;

% Define square wave function
square_wave = @(t) amplitude * sign(sin(2*pi*t/period));

fprintf('Signal Parameters:\n');
fprintf('  Type: Square Wave\n');
fprintf('  Amplitude: %.2f\n', amplitude);
fprintf('  Period: %.4f s\n', period);
fprintf('  Fundamental Frequency: %.4f Hz\n', 1/period);
fprintf('  Number of Harmonics: %d\n\n', num_harmonics);

%% Create Fourier Analyzer Object
analyzer = FourierSeriesAnalyzer(square_wave, period, num_harmonics, 2000);

%% Check Signal Symmetry
fprintf('--- Symmetry Analysis ---\n');
analyzer.checkSymmetry();

%% Compute Fourier Coefficients (Trigonometric Form)
fprintf('--- Computing Trigonometric Fourier Coefficients ---\n');
[a0, an, bn] = analyzer.computeTrigCoefficients('numerical');

%% Analytical Solution for Square Wave (Verification)
% For square wave: a₀ = 0, aₙ = 0, bₙ = (4A/nπ) for n odd, 0 for n even
fprintf('--- Analytical vs Numerical Comparison ---\n');
an_analytical = zeros(1, num_harmonics);
bn_analytical = zeros(1, num_harmonics);
for n = 1:num_harmonics
    if mod(n, 2) == 1  % Odd harmonics only
        bn_analytical(n) = (4*amplitude) / (n*pi);
    end
end

fprintf('First 5 analytical sine coefficients: [');
fprintf('%.4f ', bn_analytical(1:5));
fprintf(']\n');
fprintf('First 5 numerical sine coefficients:  [');
fprintf('%.4f ', bn(1:5));
fprintf(']\n');
fprintf('Maximum coefficient error: %.4e\n\n', max(abs(bn - bn_analytical)));

%% Signal Reconstruction
fprintf('--- Signal Reconstruction ---\n');
t_eval = analyzer.time_vector;
signal_original = square_wave(t_eval);
signal_reconstructed = analyzer.reconstructSignal(a0, an, bn, t_eval);

%% Error Analysis
fprintf('--- Error Metrics ---\n');
[error_L2, error_Linf, relative_error] = analyzer.computeError(a0, an, bn);

%% Frequency Spectrum
fprintf('--- Frequency Spectrum Analysis ---\n');
[magnitude, phase, frequencies] = analyzer.computeSpectrum(an, bn);
fprintf('Dominant frequency: %.4f Hz (magnitude: %.4f)\n', ...
    frequencies(1), magnitude(1));
fprintf('Number of significant harmonics: %d\n\n', ...
    sum(magnitude > 0.01*max(magnitude)));

%% FFT Analysis
fprintf('--- Fast Fourier Transform Analysis ---\n');
[fft_mag, fft_phase, fft_freq] = analyzer.performFFT();

%% Parseval's Theorem Verification
fprintf('--- Energy Conservation Check ---\n');
energy_ratio = analyzer.verifyParseval(a0, an, bn);

%% Convergence Study
fprintf('--- Convergence Analysis ---\n');
N_values = [1, 3, 5, 10, 20, 30, 50, 75, 100];
errors_L2 = zeros(size(N_values));
errors_Linf = zeros(size(N_values));

for i = 1:length(N_values)
    N = N_values(i);
    if N <= num_harmonics
        [~, ~, rel_err] = analyzer.computeError(a0, an(1:N), bn(1:N));
        sig_true = square_wave(t_eval);
        sig_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
        err = sig_true - sig_approx;
        errors_L2(i) = sqrt(trapz(t_eval, err.^2));
        errors_Linf(i) = max(abs(err));
    end
end

fprintf('Convergence Results:\n');
for i = 1:length(N_values)
    if N_values(i) <= num_harmonics
        fprintf('  N=%3d: L² Error = %.4e, L∞ Error = %.4e\n', ...
            N_values(i), errors_L2(i), errors_Linf(i));
    end
end
fprintf('\n');

%% Complex Fourier Coefficients
fprintf('--- Complex Exponential Form ---\n');
[cn, freq_complex] = analyzer.computeComplexCoefficients();

%% Visualizations
fprintf('=================================================================\n');
fprintf('  GENERATING VISUALIZATIONS\n');
fprintf('=================================================================\n\n');

% 1. Time-domain comparison
fprintf('Generating: Time-domain comparison plot...\n');
FourierVisualization.plotTimeComparison(t_eval, signal_original, ...
    signal_reconstructed, num_harmonics, 'Square Wave');

% 2. Frequency spectrum
fprintf('Generating: Frequency spectrum plots...\n');
FourierVisualization.plotFrequencySpectrum(frequencies, magnitude, ...
    phase, 'Square Wave');

% 3. FFT spectrum
fprintf('Generating: FFT spectrum analysis...\n');
FourierVisualization.plotFFTSpectrum(fft_freq, fft_mag, 'Square Wave', 20);

% 4. Convergence analysis
fprintf('Generating: Convergence analysis plots...\n');
valid_idx = N_values <= num_harmonics;
FourierVisualization.plotConvergenceAnalysis(N_values(valid_idx), ...
    errors_L2(valid_idx), errors_Linf(valid_idx), 'Square Wave');

% 5. 3D visualization
fprintf('Generating: 3D spectrum visualization...\n');
FourierVisualization.plot3DSpectrum(t_eval, signal_original, ...
    frequencies(1:20), magnitude(1:20), 'Square Wave');

% 6. Coefficient decay
fprintf('Generating: Coefficient decay plots...\n');
FourierVisualization.plotCoefficientDecay(an, bn, 'Square Wave');

% 7. Gibbs phenomenon
fprintf('Generating: Gibbs phenomenon visualization...\n');
discontinuities = [0, period/2, period];
FourierVisualization.plotGibbsPhenomenon(analyzer, a0, an, bn, discontinuities);

%% Progressive Reconstruction Animation (Optional)
fprintf('\n--- Optional: Progressive Series Animation ---\n');
user_choice = input('Run animation? (y/n): ', 's');
if strcmpi(user_choice, 'y')
    FourierVisualization.animateSeriesReconstruction(analyzer, a0, an, bn, ...
        'Square Wave');
end

%% Comparison with Different Number of Harmonics
fprintf('\n--- Multi-Resolution Comparison ---\n');
N_compare = [3, 10, 30, 50];
figure('Position', [100, 100, 1200, 800]);

for i = 1:length(N_compare)
    N = N_compare(i);
    signal_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
    
    subplot(2, 2, i);
    plot(t_eval, signal_original, 'b-', 'LineWidth', 2, 'DisplayName', 'Original');
    hold on;
    plot(t_eval, signal_approx, 'r--', 'LineWidth', 1.5, ...
        'DisplayName', sprintf('N=%d', N));
    grid on;
    xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold');
    ylabel('Amplitude', 'FontSize', 11, 'FontWeight', 'bold');
    title(sprintf('Square Wave: %d Harmonics', N), ...
        'FontSize', 12, 'FontWeight', 'bold');
    legend('Location', 'best');
    set(gca, 'FontSize', 10);
end

fprintf('\nAll visualizations generated successfully!\n');

%% Summary Report
fprintf('\n=================================================================\n');
fprintf('  ANALYSIS SUMMARY\n');
fprintf('=================================================================\n');
fprintf('Signal: Square Wave\n');
fprintf('Period: %.4f s\n', period);
fprintf('Harmonics Computed: %d\n', num_harmonics);
fprintf('Reconstruction Error (L²): %.4e\n', error_L2);
fprintf('Reconstruction Error (L∞): %.4e\n', error_Linf);
fprintf('Relative Error: %.4f%%\n', relative_error);
fprintf('Parseval Energy Ratio: %.8f\n', energy_ratio);
fprintf('Dominant Harmonics: Odd harmonics only (1, 3, 5, ...)\n');
fprintf('Convergence Rate: ~1/n (algebraic decay)\n');
fprintf('Gibbs Phenomenon: Present at discontinuities (~9%% overshoot)\n');
fprintf('=================================================================\n\n');

fprintf('Analysis complete! All results saved in workspace.\n');
