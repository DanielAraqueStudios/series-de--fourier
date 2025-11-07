% EXAMPLE_TRIANGLE_WAVE - Fourier analysis of triangle wave
%
% Demonstrates Fourier series analysis for a triangle wave signal
% showing even function properties and cosine-only coefficients
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FOURIER SERIES ANALYSIS: TRIANGLE WAVE\n');
fprintf('=================================================================\n\n');

%% Signal Definition
amplitude = 1;
period = 2*pi;
num_harmonics = 50;

% Triangle wave (even function): f(t) = A(1 - 4|t/T - 0.5|)
triangle_wave = @(t) amplitude * (1 - 4*abs(mod(t, period)/period - 0.5));

fprintf('Signal Parameters:\n');
fprintf('  Type: Triangle Wave (Even Function)\n');
fprintf('  Amplitude: %.2f\n', amplitude);
fprintf('  Period: %.4f s\n', period);
fprintf('  Number of Harmonics: %d\n\n', num_harmonics);

%% Create Analyzer and Perform Analysis
analyzer = FourierSeriesAnalyzer(triangle_wave, period, num_harmonics, 2000);

% Symmetry check (should be even)
analyzer.checkSymmetry();

% Compute coefficients (expect bn ≈ 0)
[a0, an, bn] = analyzer.computeTrigCoefficients('numerical');

% Analytical solution: a₀ = 0, aₙ = 8A/(n²π²) for n odd, 0 for n even, bₙ = 0
an_analytical = zeros(1, num_harmonics);
for n = 1:num_harmonics
    if mod(n, 2) == 1
        an_analytical(n) = 8*amplitude / (n^2 * pi^2);
    end
end

fprintf('Analytical vs Numerical:\n');
fprintf('  Max cosine coefficient error: %.4e\n', max(abs(an - an_analytical)));
fprintf('  Max sine coefficient (should be ~0): %.4e\n\n', max(abs(bn)));

%% Visualization
t_eval = analyzer.time_vector;
signal_original = triangle_wave(t_eval);
signal_reconstructed = analyzer.reconstructSignal(a0, an, bn, t_eval);

% Time-domain comparison
FourierVisualization.plotTimeComparison(t_eval, signal_original, ...
    signal_reconstructed, num_harmonics, 'Triangle Wave');

% Frequency spectrum
[magnitude, phase, frequencies] = analyzer.computeSpectrum(an, bn);
FourierVisualization.plotFrequencySpectrum(frequencies, magnitude, ...
    phase, 'Triangle Wave');

% Coefficient decay (expect 1/n² decay)
FourierVisualization.plotCoefficientDecay(an, bn, 'Triangle Wave');

% Demonstrate faster convergence than square wave
figure('Position', [100, 100, 1000, 400]);
N_compare = [3, 10, 30];
for i = 1:length(N_compare)
    N = N_compare(i);
    signal_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
    
    subplot(1, 3, i);
    plot(t_eval, signal_original, 'b-', 'LineWidth', 2);
    hold on;
    plot(t_eval, signal_approx, 'r--', 'LineWidth', 1.5);
    grid on;
    title(sprintf('N = %d harmonics', N), 'FontSize', 12, 'FontWeight', 'bold');
    xlabel('Time (s)');
    ylabel('Amplitude');
    legend('Original', 'Approximation', 'Location', 'best');
end

%% Error Analysis
[error_L2, error_Linf, relative_error] = analyzer.computeError(a0, an, bn);

%% Summary
fprintf('=================================================================\n');
fprintf('  ANALYSIS SUMMARY: TRIANGLE WAVE\n');
fprintf('=================================================================\n');
fprintf('Period: %.4f s\n', period);
fprintf('Harmonics: %d\n', num_harmonics);
fprintf('L² Error: %.4e\n', error_L2);
fprintf('L∞ Error: %.4e\n', error_Linf);
fprintf('Relative Error: %.4f%%\n', relative_error);
fprintf('Characteristic: Even function (cosine only, 1/n² decay)\n');
fprintf('Convergence: Faster than square wave (smoother signal)\n');
fprintf('=================================================================\n\n');
