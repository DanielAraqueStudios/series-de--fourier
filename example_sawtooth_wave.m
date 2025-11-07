% EXAMPLE_SAWTOOTH_WAVE - Fourier analysis of sawtooth wave
%
% Demonstrates Fourier series analysis for a sawtooth wave signal
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FOURIER SERIES ANALYSIS: SAWTOOTH WAVE\n');
fprintf('=================================================================\n\n');

%% Signal Definition
amplitude = 1;
period = 2*pi;
num_harmonics = 50;

% Sawtooth wave: f(t) = (2A/T)t - A for 0 < t < T
sawtooth_wave = @(t) amplitude * (2*mod(t, period)/period - 1);

fprintf('Signal Parameters:\n');
fprintf('  Type: Sawtooth Wave\n');
fprintf('  Amplitude: %.2f\n', amplitude);
fprintf('  Period: %.4f s\n', period);
fprintf('  Number of Harmonics: %d\n\n', num_harmonics);

%% Create Analyzer and Perform Analysis
analyzer = FourierSeriesAnalyzer(sawtooth_wave, period, num_harmonics, 2000);

% Symmetry check
analyzer.checkSymmetry();

% Compute coefficients
[a0, an, bn] = analyzer.computeTrigCoefficients('numerical');

% Analytical solution: a₀ = 0, aₙ = 0, bₙ = -2A/(nπ)
bn_analytical = -2*amplitude ./ ((1:num_harmonics)*pi);
fprintf('Coefficient comparison:\n');
fprintf('  Max analytical-numerical difference: %.4e\n\n', ...
    max(abs(bn - bn_analytical)));

%% Signal Reconstruction and Visualization
t_eval = analyzer.time_vector;
signal_original = sawtooth_wave(t_eval);
signal_reconstructed = analyzer.reconstructSignal(a0, an, bn, t_eval);

% Time-domain plot
FourierVisualization.plotTimeComparison(t_eval, signal_original, ...
    signal_reconstructed, num_harmonics, 'Sawtooth Wave');

% Frequency spectrum
[magnitude, phase, frequencies] = analyzer.computeSpectrum(an, bn);
FourierVisualization.plotFrequencySpectrum(frequencies, magnitude, ...
    phase, 'Sawtooth Wave');

% Coefficient decay (expect 1/n decay)
FourierVisualization.plotCoefficientDecay(an, bn, 'Sawtooth Wave');

%% Error Analysis
[error_L2, error_Linf, relative_error] = analyzer.computeError(a0, an, bn);

%% Convergence Study
N_values = [5, 10, 20, 30, 50];
errors_L2 = zeros(size(N_values));
errors_Linf = zeros(size(N_values));

for i = 1:length(N_values)
    N = N_values(i);
    sig_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t_eval);
    err = signal_original - sig_approx;
    errors_L2(i) = sqrt(trapz(t_eval, err.^2));
    errors_Linf(i) = max(abs(err));
end

FourierVisualization.plotConvergenceAnalysis(N_values, errors_L2, ...
    errors_Linf, 'Sawtooth Wave');

%% Summary
fprintf('=================================================================\n');
fprintf('  ANALYSIS SUMMARY: SAWTOOTH WAVE\n');
fprintf('=================================================================\n');
fprintf('Period: %.4f s\n', period);
fprintf('Harmonics: %d\n', num_harmonics);
fprintf('L² Error: %.4e\n', error_L2);
fprintf('L∞ Error: %.4e\n', error_Linf);
fprintf('Relative Error: %.4f%%\n', relative_error);
fprintf('Characteristic: All harmonics present (1/n decay)\n');
fprintf('=================================================================\n\n');
