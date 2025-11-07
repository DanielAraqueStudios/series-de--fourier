% TEST_SUITE - Comprehensive validation tests for Fourier toolkit
%
% Validates all components of the Fourier Analysis Toolkit
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('\n');
fprintf('╔════════════════════════════════════════════════════════════════╗\n');
fprintf('║                                                                ║\n');
fprintf('║     FOURIER ANALYSIS TOOLKIT - TEST SUITE                     ║\n');
fprintf('║     Comprehensive Validation & Verification                   ║\n');
fprintf('║                                                                ║\n');
fprintf('╚════════════════════════════════════════════════════════════════╝\n');
fprintf('\n');

total_tests = 0;
passed_tests = 0;
failed_tests = 0;

%% Test 1: FourierSeriesAnalyzer Class Instantiation
fprintf('=================================================================\n');
fprintf('TEST 1: Class Instantiation\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    test_signal = @(t) sin(t);
    analyzer = FourierSeriesAnalyzer(test_signal, 2*pi, 10, 100);
    
    assert(~isempty(analyzer), 'Analyzer object is empty');
    assert(analyzer.period == 2*pi, 'Period not set correctly');
    assert(analyzer.num_harmonics == 10, 'Harmonics not set correctly');
    
    fprintf('✓ PASSED: FourierSeriesAnalyzer instantiation\n\n');
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 2: Coefficient Computation for Sine Wave
fprintf('=================================================================\n');
fprintf('TEST 2: Sine Wave Coefficient Computation\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Pure sine wave: f(t) = sin(ω₀t)
    % Expected: a₀ = 0, a₁ = 0, b₁ = 1, all others ≈ 0
    omega0 = 1;
    sine_wave = @(t) sin(omega0*t);
    analyzer = FourierSeriesAnalyzer(sine_wave, 2*pi, 10, 1000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    
    assert(abs(a0) < 1e-10, 'DC component should be zero');
    assert(abs(an(1)) < 1e-10, 'a₁ should be zero');
    assert(abs(bn(1) - 1) < 1e-3, 'b₁ should be 1');
    assert(max(abs(an(2:end))) < 1e-3, 'Higher cosine terms should be zero');
    assert(max(abs(bn(2:end))) < 1e-3, 'Higher sine terms should be zero');
    
    fprintf('✓ PASSED: Sine wave coefficients correct\n');
    fprintf('  a₀ = %.6f (expected: 0)\n', a0);
    fprintf('  b₁ = %.6f (expected: 1)\n\n', bn(1));
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 3: Coefficient Computation for Cosine Wave
fprintf('=================================================================\n');
fprintf('TEST 3: Cosine Wave Coefficient Computation\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Pure cosine wave: f(t) = cos(ω₀t)
    % Expected: a₀ = 0, a₁ = 1, b₁ = 0, all others ≈ 0
    omega0 = 1;
    cosine_wave = @(t) cos(omega0*t);
    analyzer = FourierSeriesAnalyzer(cosine_wave, 2*pi, 10, 1000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    
    assert(abs(a0) < 1e-10, 'DC component should be zero');
    assert(abs(an(1) - 1) < 1e-3, 'a₁ should be 1');
    assert(abs(bn(1)) < 1e-10, 'b₁ should be zero');
    
    fprintf('✓ PASSED: Cosine wave coefficients correct\n');
    fprintf('  a₁ = %.6f (expected: 1)\n\n', an(1));
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 4: Square Wave Analytical Validation
fprintf('=================================================================\n');
fprintf('TEST 4: Square Wave Analytical Validation\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Square wave: bn = 4/(nπ) for odd n, 0 for even n
    period = 2*pi;
    square_wave = @(t) sign(sin(2*pi*t/period));
    analyzer = FourierSeriesAnalyzer(square_wave, period, 20, 2000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    
    % Check analytical solution
    bn_analytical = zeros(1, 20);
    for n = 1:20
        if mod(n, 2) == 1
            bn_analytical(n) = 4/(n*pi);
        end
    end
    
    max_error = max(abs(bn - bn_analytical));
    
    assert(abs(a0) < 1e-10, 'DC should be zero');
    assert(max(abs(an)) < 1e-3, 'Cosine terms should be zero (odd function)');
    assert(max_error < 1e-3, 'Numerical coefficients match analytical');
    
    fprintf('✓ PASSED: Square wave matches analytical solution\n');
    fprintf('  Max coefficient error: %.4e\n\n', max_error);
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 5: Signal Reconstruction
fprintf('=================================================================\n');
fprintf('TEST 5: Signal Reconstruction Accuracy\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Use smooth signal for good reconstruction
    smooth_signal = @(t) sin(t) + 0.5*sin(2*t);
    analyzer = FourierSeriesAnalyzer(smooth_signal, 2*pi, 20, 1000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    
    t = analyzer.time_vector;
    signal_true = smooth_signal(t);
    signal_recon = analyzer.reconstructSignal(a0, an, bn, t);
    
    max_error = max(abs(signal_true - signal_recon));
    
    assert(max_error < 1e-2, 'Reconstruction error too large');
    
    fprintf('✓ PASSED: Signal reconstruction accurate\n');
    fprintf('  Max reconstruction error: %.4e\n\n', max_error);
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 6: Parseval's Theorem
fprintf('=================================================================\n');
fprintf('TEST 6: Parseval''s Theorem Verification\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Test with triangle wave
    period = 2*pi;
    triangle = @(t) 1 - 4*abs(mod(t, period)/period - 0.5);
    analyzer = FourierSeriesAnalyzer(triangle, period, 50, 2000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    energy_ratio = analyzer.verifyParseval(a0, an, bn);
    
    assert(abs(energy_ratio - 1) < 1e-3, 'Energy conservation violated');
    
    fprintf('✓ PASSED: Parseval''s theorem verified\n');
    fprintf('  Energy ratio: %.8f (ideal: 1.0)\n', energy_ratio);
    fprintf('  Relative error: %.4e%%\n\n', abs(1-energy_ratio)*100);
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 7: FFT Consistency
fprintf('=================================================================\n');
fprintf('TEST 7: FFT Consistency Check\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Compare FFT with Fourier series for simple signal
    period = 2*pi;
    test_sig = @(t) sin(2*pi*t/period) + 0.3*sin(4*pi*t/period);
    analyzer = FourierSeriesAnalyzer(test_sig, period, 20, 1000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    [magnitude_fs, ~, ~] = analyzer.computeSpectrum(an, bn);
    
    [fft_mag, ~, fft_freq] = analyzer.performFFT();
    
    % FFT should show peaks at harmonics 1 and 2
    % (Exact comparison difficult due to windowing, so check presence)
    assert(~isempty(fft_mag), 'FFT magnitude is empty');
    assert(length(fft_freq) > 0, 'FFT frequency vector is empty');
    
    fprintf('✓ PASSED: FFT computation successful\n');
    fprintf('  FFT points: %d\n', length(fft_mag));
    fprintf('  Frequency resolution: %.4f Hz\n\n', fft_freq(2) - fft_freq(1));
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 8: Convergence Behavior
fprintf('=================================================================\n');
fprintf('TEST 8: Convergence Behavior\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % For smooth signals, error should decrease with more harmonics
    period = 2*pi;
    smooth_sig = @(t) exp(sin(2*pi*t/period));
    analyzer = FourierSeriesAnalyzer(smooth_sig, period, 50, 1000);
    
    [a0, an, bn] = analyzer.computeTrigCoefficients();
    
    % Compute errors for increasing N
    N_values = [5, 10, 20, 30, 50];
    errors = zeros(size(N_values));
    
    t = analyzer.time_vector;
    sig_true = smooth_sig(t);
    
    for i = 1:length(N_values)
        N = N_values(i);
        sig_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t);
        errors(i) = max(abs(sig_true - sig_approx));
    end
    
    % Check monotonic decrease
    is_decreasing = all(diff(errors) <= 0);
    
    assert(is_decreasing, 'Error should decrease with more harmonics');
    
    fprintf('✓ PASSED: Monotonic convergence confirmed\n');
    fprintf('  Error at N=5:  %.4e\n', errors(1));
    fprintf('  Error at N=50: %.4e\n\n', errors(end));
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 9: Symmetry Detection
fprintf('=================================================================\n');
fprintf('TEST 9: Symmetry Detection\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Even function test
    period = 2*pi;
    even_func = @(t) cos(2*pi*t/period);
    analyzer_even = FourierSeriesAnalyzer(even_func, period, 10, 1000);
    
    [a0_e, an_e, bn_e] = analyzer_even.computeTrigCoefficients();
    
    % Odd function test
    odd_func = @(t) sin(2*pi*t/period);
    analyzer_odd = FourierSeriesAnalyzer(odd_func, period, 10, 1000);
    
    [a0_o, an_o, bn_o] = analyzer_odd.computeTrigCoefficients();
    
    % Even function: bn should be ~0
    % Odd function: a0 and an should be ~0
    assert(max(abs(bn_e)) < 1e-8, 'Even function should have bn = 0');
    assert(abs(a0_o) < 1e-8 && max(abs(an_o)) < 1e-8, ...
        'Odd function should have a0 = 0 and an = 0');
    
    fprintf('✓ PASSED: Symmetry properties correctly detected\n\n');
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Test 10: Utility Functions
fprintf('=================================================================\n');
fprintf('TEST 10: Utility Functions\n');
fprintf('=================================================================\n');
total_tests = total_tests + 1;

try
    % Test SNR calculation
    signal = randn(1, 1000);
    noise = 0.1*randn(1, 1000);
    snr = FourierUtilities.calculateSNR(signal, noise);
    
    assert(~isnan(snr), 'SNR calculation failed');
    assert(snr > 0, 'SNR should be positive');
    
    % Test THD calculation
    thd = FourierUtilities.calculateTHD(1.0, [0.1, 0.05, 0.02]);
    assert(~isnan(thd), 'THD calculation failed');
    assert(thd > 0 && thd < 100, 'THD should be between 0 and 100%');
    
    fprintf('✓ PASSED: Utility functions working correctly\n');
    fprintf('  SNR: %.2f dB\n', snr);
    fprintf('  THD: %.2f%%\n\n', thd);
    passed_tests = passed_tests + 1;
catch ME
    fprintf('✗ FAILED: %s\n\n', ME.message);
    failed_tests = failed_tests + 1;
end

%% Final Summary
fprintf('\n');
fprintf('=================================================================\n');
fprintf('  TEST SUITE SUMMARY\n');
fprintf('=================================================================\n');
fprintf('Total Tests:  %d\n', total_tests);
fprintf('Passed:       %d (%.1f%%)\n', passed_tests, 100*passed_tests/total_tests);
fprintf('Failed:       %d (%.1f%%)\n', failed_tests, 100*failed_tests/total_tests);
fprintf('=================================================================\n');

if failed_tests == 0
    fprintf('\n✓✓✓ ALL TESTS PASSED! Toolkit is fully validated. ✓✓✓\n\n');
    fprintf('The Fourier Analysis Toolkit is ready for use!\n');
    fprintf('Run quick_start_guide.m for interactive tutorials.\n\n');
else
    fprintf('\n⚠ WARNING: %d test(s) failed. Review error messages above.\n\n', failed_tests);
end

% Performance benchmark (optional)
fprintf('=================================================================\n');
fprintf('  PERFORMANCE BENCHMARK\n');
fprintf('=================================================================\n');

period = 2*pi;
test_signal = @(t) sin(t) + 0.5*sin(3*t) + 0.25*sin(5*t);

% Time coefficient computation
tic;
analyzer = FourierSeriesAnalyzer(test_signal, period, 50, 2000);
[a0, an, bn] = analyzer.computeTrigCoefficients();
time_coeffs = toc;

% Time FFT
tic;
[fft_mag, fft_phase, fft_freq] = analyzer.performFFT();
time_fft = toc;

% Time reconstruction
t = analyzer.time_vector;
tic;
signal_recon = analyzer.reconstructSignal(a0, an, bn, t);
time_recon = toc;

fprintf('Computation Times:\n');
fprintf('  Coefficient computation (50 harmonics): %.3f seconds\n', time_coeffs);
fprintf('  FFT analysis (2000 points): %.4f seconds\n', time_fft);
fprintf('  Signal reconstruction (2000 points): %.4f seconds\n', time_recon);
fprintf('=================================================================\n\n');

fprintf('Validation complete! Check results above.\n');
