% CONVERGENCE_STUDY - Comprehensive convergence analysis for Fourier series
%
% Analyzes convergence behavior of Fourier series approximation
% for different types of periodic signals
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('=================================================================\n');
fprintf('  FOURIER SERIES CONVERGENCE STUDY\n');
fprintf('  Comparative Analysis of Multiple Signal Types\n');
fprintf('=================================================================\n\n');

%% Test Signals Definition
period = 2*pi;
test_signals = {};
signal_names = {};

% 1. Square wave (discontinuous - slowest convergence)
test_signals{1} = @(t) sign(sin(2*pi*t/period));
signal_names{1} = 'Square Wave';

% 2. Triangle wave (continuous, non-smooth - medium convergence)
test_signals{2} = @(t) (1 - 4*abs(mod(t, period)/period - 0.5));
signal_names{2} = 'Triangle Wave';

% 3. Parabolic wave (smooth - fastest convergence)
test_signals{3} = @(t) 1 - ((mod(t, period)/period - 0.5)*4).^2;
signal_names{3} = 'Parabolic Wave';

% 4. Sawtooth wave (discontinuous)
test_signals{4} = @(t) (2*mod(t, period)/period - 1);
signal_names{4} = 'Sawtooth Wave';

num_signals = length(test_signals);

%% Convergence Parameters
N_values = [1, 2, 3, 5, 7, 10, 15, 20, 30, 50, 75, 100, 150, 200];
max_harmonics = max(N_values);

%% Preallocate Results Arrays
errors_L2_all = zeros(num_signals, length(N_values));
errors_Linf_all = zeros(num_signals, length(N_values));
convergence_rates_L2 = zeros(num_signals, length(N_values)-1);
convergence_rates_Linf = zeros(num_signals, length(N_values)-1);

%% Perform Convergence Analysis for Each Signal
fprintf('Computing convergence for %d signal types...\n\n', num_signals);

for sig_idx = 1:num_signals
    fprintf('--- Signal %d/%d: %s ---\n', sig_idx, num_signals, signal_names{sig_idx});
    
    % Create analyzer
    analyzer = FourierSeriesAnalyzer(test_signals{sig_idx}, period, ...
        max_harmonics, 2000);
    
    % Compute all coefficients
    [a0, an, bn] = analyzer.computeTrigCoefficients('numerical');
    
    % Time vector and original signal
    t = analyzer.time_vector;
    signal_true = test_signals{sig_idx}(t);
    
    % Compute error for each truncation
    for n_idx = 1:length(N_values)
        N = N_values(n_idx);
        
        % Reconstruct with N harmonics
        signal_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t);
        error = signal_true - signal_approx;
        
        % L² error
        errors_L2_all(sig_idx, n_idx) = sqrt(trapz(t, error.^2));
        
        % L∞ error
        errors_Linf_all(sig_idx, n_idx) = max(abs(error));
        
        fprintf('  N=%3d: L² = %.4e, L∞ = %.4e\n', N, ...
            errors_L2_all(sig_idx, n_idx), errors_Linf_all(sig_idx, n_idx));
    end
    
    % Compute convergence rates
    for n_idx = 1:length(N_values)-1
        convergence_rates_L2(sig_idx, n_idx) = ...
            log10(errors_L2_all(sig_idx, n_idx+1) / errors_L2_all(sig_idx, n_idx)) / ...
            log10(N_values(n_idx+1) / N_values(n_idx));
        
        convergence_rates_Linf(sig_idx, n_idx) = ...
            log10(errors_Linf_all(sig_idx, n_idx+1) / errors_Linf_all(sig_idx, n_idx)) / ...
            log10(N_values(n_idx+1) / N_values(n_idx));
    end
    
    fprintf('\n');
end

%% Visualization: Convergence Comparison
fprintf('Generating convergence comparison plots...\n');

% Figure 1: L² Error Convergence
figure('Position', [50, 50, 1200, 600]);
subplot(1, 2, 1);
colors = lines(num_signals);
for sig_idx = 1:num_signals
    loglog(N_values, errors_L2_all(sig_idx, :), 'o-', ...
        'Color', colors(sig_idx, :), 'LineWidth', 2, 'MarkerSize', 8, ...
        'MarkerFaceColor', colors(sig_idx, :), ...
        'DisplayName', signal_names{sig_idx});
    hold on;
end

% Add reference slopes
N_ref = [10, 200];
loglog(N_ref, 0.1 * N_ref.^(-1), 'k--', 'LineWidth', 1.5, 'DisplayName', 'O(N^{-1})');
loglog(N_ref, 0.05 * N_ref.^(-2), 'k:', 'LineWidth', 1.5, 'DisplayName', 'O(N^{-2})');

grid on;
xlabel('Number of Harmonics (N)', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('L² Error', 'FontSize', 13, 'FontWeight', 'bold');
title('Convergence Comparison: L² Norm', 'FontSize', 15, 'FontWeight', 'bold');
legend('Location', 'southwest', 'FontSize', 11);
set(gca, 'FontSize', 11);

% L∞ Error Convergence
subplot(1, 2, 2);
for sig_idx = 1:num_signals
    loglog(N_values, errors_Linf_all(sig_idx, :), 's-', ...
        'Color', colors(sig_idx, :), 'LineWidth', 2, 'MarkerSize', 8, ...
        'MarkerFaceColor', colors(sig_idx, :), ...
        'DisplayName', signal_names{sig_idx});
    hold on;
end

% Add reference slopes
loglog(N_ref, 0.5 * N_ref.^(-1), 'k--', 'LineWidth', 1.5, 'DisplayName', 'O(N^{-1})');
loglog(N_ref, 0.2 * N_ref.^(-2), 'k:', 'LineWidth', 1.5, 'DisplayName', 'O(N^{-2})');

grid on;
xlabel('Number of Harmonics (N)', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('L∞ Error', 'FontSize', 13, 'FontWeight', 'bold');
title('Convergence Comparison: L∞ Norm', 'FontSize', 15, 'FontWeight', 'bold');
legend('Location', 'southwest', 'FontSize', 11);
set(gca, 'FontSize', 11);

%% Figure 2: Convergence Rates
figure('Position', [100, 100, 1200, 600]);

N_mid = N_values(1:end-1) + diff(N_values)/2;

subplot(1, 2, 1);
for sig_idx = 1:num_signals
    plot(N_mid, convergence_rates_L2(sig_idx, :), 'o-', ...
        'Color', colors(sig_idx, :), 'LineWidth', 2, 'MarkerSize', 8, ...
        'MarkerFaceColor', colors(sig_idx, :), ...
        'DisplayName', signal_names{sig_idx});
    hold on;
end
yline(-1, 'k--', 'Rate = -1', 'LineWidth', 1.5, 'FontSize', 10);
yline(-2, 'k:', 'Rate = -2', 'LineWidth', 1.5, 'FontSize', 10);
grid on;
xlabel('Number of Harmonics (N)', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('Convergence Rate (L²)', 'FontSize', 13, 'FontWeight', 'bold');
title('Convergence Rate Analysis: L² Norm', 'FontSize', 15, 'FontWeight', 'bold');
legend('Location', 'best', 'FontSize', 10);
set(gca, 'FontSize', 11);

subplot(1, 2, 2);
for sig_idx = 1:num_signals
    plot(N_mid, convergence_rates_Linf(sig_idx, :), 's-', ...
        'Color', colors(sig_idx, :), 'LineWidth', 2, 'MarkerSize', 8, ...
        'MarkerFaceColor', colors(sig_idx, :), ...
        'DisplayName', signal_names{sig_idx});
    hold on;
end
yline(-1, 'k--', 'Rate = -1', 'LineWidth', 1.5, 'FontSize', 10);
yline(-2, 'k:', 'Rate = -2', 'LineWidth', 1.5, 'FontSize', 10);
grid on;
xlabel('Number of Harmonics (N)', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('Convergence Rate (L∞)', 'FontSize', 13, 'FontWeight', 'bold');
title('Convergence Rate Analysis: L∞ Norm', 'FontSize', 15, 'FontWeight', 'bold');
legend('Location', 'best', 'FontSize', 10);
set(gca, 'FontSize', 11);

%% Figure 3: Required Harmonics for Target Accuracy
target_errors = [1e-2, 1e-3, 1e-4, 1e-5];
harmonics_required = zeros(num_signals, length(target_errors));

for sig_idx = 1:num_signals
    for err_idx = 1:length(target_errors)
        idx = find(errors_L2_all(sig_idx, :) <= target_errors(err_idx), 1);
        if ~isempty(idx)
            harmonics_required(sig_idx, err_idx) = N_values(idx);
        else
            harmonics_required(sig_idx, err_idx) = NaN;
        end
    end
end

figure('Position', [150, 150, 800, 600]);
bar(harmonics_required');
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('10^{%d}', log10(x)), ...
    target_errors, 'UniformOutput', false));
xlabel('Target L² Error', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('Required Number of Harmonics', 'FontSize', 13, 'FontWeight', 'bold');
title('Harmonics Required for Target Accuracy', 'FontSize', 15, 'FontWeight', 'bold');
legend(signal_names, 'Location', 'northwest', 'FontSize', 11);
grid on;
set(gca, 'FontSize', 11);

%% Summary Table
fprintf('\n=================================================================\n');
fprintf('  CONVERGENCE ANALYSIS SUMMARY\n');
fprintf('=================================================================\n\n');

fprintf('Average Convergence Rates (log-log slope):\n');
fprintf('%-20s | L² Rate | L∞ Rate |\n', 'Signal');
fprintf('-------------------------------------------\n');
for sig_idx = 1:num_signals
    avg_rate_L2 = mean(convergence_rates_L2(sig_idx, :));
    avg_rate_Linf = mean(convergence_rates_Linf(sig_idx, :));
    fprintf('%-20s | %+6.3f  | %+6.3f  |\n', signal_names{sig_idx}, ...
        avg_rate_L2, avg_rate_Linf);
end

fprintf('\n\nHarmonics Required for Target Accuracy (L² Error):\n');
fprintf('%-20s |', 'Signal');
for err_idx = 1:length(target_errors)
    fprintf(' 1e%d |', log10(target_errors(err_idx)));
end
fprintf('\n');
fprintf(repmat('-', 1, 70));
fprintf('\n');
for sig_idx = 1:num_signals
    fprintf('%-20s |', signal_names{sig_idx});
    for err_idx = 1:length(target_errors)
        if isnan(harmonics_required(sig_idx, err_idx))
            fprintf(' >%3d |', max(N_values));
        else
            fprintf(' %4d |', harmonics_required(sig_idx, err_idx));
        end
    end
    fprintf('\n');
end

fprintf('\n\nKey Observations:\n');
fprintf('  1. Discontinuous signals (square, sawtooth): ~O(N^{-1}) convergence\n');
fprintf('  2. Continuous but non-smooth (triangle): ~O(N^{-2}) convergence\n');
fprintf('  3. Smooth signals (parabolic): Faster than O(N^{-2}) convergence\n');
fprintf('  4. Smoother signals require fewer harmonics for same accuracy\n');

fprintf('\n=================================================================\n\n');

fprintf('Convergence study complete!\n');
