% QUICK_START_GUIDE - Interactive guide for Fourier analysis toolkit
%
% This script provides an interactive walkthrough of the
% Fourier Series Analysis Toolkit capabilities
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

clear all; close all; clc;

fprintf('\n');
fprintf('╔════════════════════════════════════════════════════════════════╗\n');
fprintf('║                                                                ║\n');
fprintf('║     MATLAB FOURIER SERIES ANALYSIS TOOLKIT                    ║\n');
fprintf('║     Quick Start Guide & Interactive Tutorial                  ║\n');
fprintf('║                                                                ║\n');
fprintf('╚════════════════════════════════════════════════════════════════╝\n');
fprintf('\n');

%% Menu System
while true
    fprintf('\n=================================================================\n');
    fprintf('  MAIN MENU - Select Analysis Type\n');
    fprintf('=================================================================\n');
    fprintf('  [1] Quick Demo - Square Wave Analysis\n');
    fprintf('  [2] Custom Signal Analysis (Define Your Own)\n');
    fprintf('  [3] FFT Analysis for Discrete Data\n');
    fprintf('  [4] Convergence Study Comparison\n');
    fprintf('  [5] View All Example Signals\n');
    fprintf('  [6] Help & Documentation\n');
    fprintf('  [0] Exit\n');
    fprintf('=================================================================\n');
    
    choice = input('Enter your choice: ', 's');
    
    switch choice
        case '1'
            % Quick Demo - Square Wave
            fprintf('\n--- QUICK DEMO: Square Wave Analysis ---\n\n');
            
            % Parameters
            period = 2*pi;
            num_harmonics = 30;
            square_wave = @(t) sign(sin(2*pi*t/period));
            
            fprintf('Analyzing square wave with %d harmonics...\n', num_harmonics);
            
            % Create analyzer
            analyzer = FourierSeriesAnalyzer(square_wave, period, num_harmonics, 1000);
            
            % Compute coefficients
            [a0, an, bn] = analyzer.computeTrigCoefficients();
            
            % Visualize
            t = analyzer.time_vector;
            signal_true = square_wave(t);
            signal_approx = analyzer.reconstructSignal(a0, an, bn, t);
            
            FourierVisualization.plotTimeComparison(t, signal_true, ...
                signal_approx, num_harmonics, 'Square Wave Demo');
            
            [magnitude, phase, frequencies] = analyzer.computeSpectrum(an, bn);
            FourierVisualization.plotFrequencySpectrum(frequencies, magnitude, ...
                phase, 'Square Wave Demo');
            
            fprintf('\n✓ Demo complete! Check the generated figures.\n');
            input('\nPress Enter to continue...', 's');
            
        case '2'
            % Custom Signal Analysis
            fprintf('\n--- CUSTOM SIGNAL ANALYSIS ---\n\n');
            fprintf('Select a predefined signal or define your own:\n');
            fprintf('  [1] Half-wave rectified sine\n');
            fprintf('  [2] Full-wave rectified sine\n');
            fprintf('  [3] Exponential pulse\n');
            fprintf('  [4] Triangular pulse\n');
            fprintf('  [5] Custom mathematical expression\n');
            
            sig_choice = input('Enter choice: ', 's');
            
            period = 2*pi;
            
            switch sig_choice
                case '1'
                    custom_signal = @(t) max(0, sin(2*pi*t/period));
                    signal_name = 'Half-Wave Rectified Sine';
                case '2'
                    custom_signal = @(t) abs(sin(2*pi*t/period));
                    signal_name = 'Full-Wave Rectified Sine';
                case '3'
                    custom_signal = @(t) exp(-5*mod(t, period)/period);
                    signal_name = 'Exponential Pulse';
                case '4'
                    duty = 0.5;
                    custom_signal = @(t) (mod(t, period) < duty*period) .* ...
                        (2*mod(t, period)/(duty*period)) + ...
                        (mod(t, period) >= duty*period) .* ...
                        (2 - 2*mod(t, period)/(duty*period));
                    signal_name = 'Triangular Pulse';
                case '5'
                    fprintf('\nEnter your signal as a function of t (e.g., sin(t) + 0.5*sin(3*t)):\n');
                    expr = input('f(t) = ', 's');
                    custom_signal = eval(['@(t) ' expr]);
                    signal_name = 'Custom Signal';
                otherwise
                    fprintf('Invalid choice. Using default (half-wave rectified sine).\n');
                    custom_signal = @(t) max(0, sin(2*pi*t/period));
                    signal_name = 'Half-Wave Rectified Sine';
            end
            
            % Get number of harmonics
            num_harm = input('Number of harmonics to compute [default: 50]: ', 's');
            if isempty(num_harm)
                num_harm = 50;
            else
                num_harm = str2double(num_harm);
            end
            
            fprintf('\nAnalyzing %s...\n', signal_name);
            
            % Perform analysis
            analyzer = FourierSeriesAnalyzer(custom_signal, period, num_harm, 1500);
            analyzer.checkSymmetry();
            [a0, an, bn] = analyzer.computeTrigCoefficients();
            
            % Visualizations
            t = analyzer.time_vector;
            sig_true = custom_signal(t);
            sig_approx = analyzer.reconstructSignal(a0, an, bn, t);
            
            FourierVisualization.plotTimeComparison(t, sig_true, sig_approx, ...
                num_harm, signal_name);
            
            [mag, ph, freq] = analyzer.computeSpectrum(an, bn);
            FourierVisualization.plotFrequencySpectrum(freq, mag, ph, signal_name);
            
            FourierVisualization.plotCoefficientDecay(an, bn, signal_name);
            
            [error_L2, error_Linf, rel_error] = analyzer.computeError(a0, an, bn);
            analyzer.verifyParseval(a0, an, bn);
            
            fprintf('\n✓ Custom signal analysis complete!\n');
            input('\nPress Enter to continue...', 's');
            
        case '3'
            % FFT Analysis
            fprintf('\n--- FFT ANALYSIS FOR DISCRETE DATA ---\n\n');
            fprintf('This demonstrates FFT analysis on a sample signal.\n');
            fprintf('For your own data, modify discrete_signal_fft.m\n\n');
            
            run_fft = input('Run FFT demo? (y/n): ', 's');
            if strcmpi(run_fft, 'y')
                run('discrete_signal_fft.m');
            end
            
        case '4'
            % Convergence Study
            fprintf('\n--- CONVERGENCE STUDY ---\n\n');
            fprintf('This compares convergence rates of different signal types.\n');
            fprintf('Warning: This may take 1-2 minutes to complete.\n\n');
            
            run_conv = input('Run convergence study? (y/n): ', 's');
            if strcmpi(run_conv, 'y')
                run('convergence_study.m');
            end
            
        case '5'
            % View all examples
            fprintf('\n--- EXAMPLE SIGNALS SHOWCASE ---\n\n');
            
            period = 2*pi;
            t = linspace(0, period, 1000);
            
            signals = {
                @(t) sign(sin(2*pi*t/period)), 'Square Wave';
                @(t) 2*mod(t, period)/period - 1, 'Sawtooth Wave';
                @(t) 1 - 4*abs(mod(t, period)/period - 0.5), 'Triangle Wave';
                @(t) max(0, sin(2*pi*t/period)), 'Half-Wave Rectified';
                @(t) abs(sin(2*pi*t/period)), 'Full-Wave Rectified';
                @(t) exp(-5*mod(t, period)/period), 'Exponential Decay';
            };
            
            figure('Position', [50, 50, 1200, 800]);
            for i = 1:length(signals)
                subplot(3, 2, i);
                signal = signals{i, 1}(t);
                plot(t, signal, 'b-', 'LineWidth', 2);
                grid on;
                xlabel('Time', 'FontSize', 11);
                ylabel('Amplitude', 'FontSize', 11);
                title(signals{i, 2}, 'FontSize', 13, 'FontWeight', 'bold');
                ylim([min(signal)*1.2, max(signal)*1.2]);
            end
            
            fprintf('Displaying all example signals...\n');
            fprintf('\n✓ Figure generated!\n');
            input('\nPress Enter to continue...', 's');
            
        case '6'
            % Help & Documentation
            fprintf('\n=================================================================\n');
            fprintf('  HELP & DOCUMENTATION\n');
            fprintf('=================================================================\n\n');
            
            fprintf('AVAILABLE FILES:\n');
            fprintf('  • FourierSeriesAnalyzer.m    - Core analysis engine\n');
            fprintf('  • FourierVisualization.m     - Plotting toolkit\n');
            fprintf('  • example_square_wave.m      - Square wave demo\n');
            fprintf('  • example_sawtooth_wave.m    - Sawtooth wave demo\n');
            fprintf('  • example_triangle_wave.m    - Triangle wave demo\n');
            fprintf('  • example_custom_signal.m    - Customizable template\n');
            fprintf('  • convergence_study.m        - Comparative analysis\n');
            fprintf('  • discrete_signal_fft.m      - FFT for measured data\n');
            fprintf('  • README.md                  - Full documentation\n\n');
            
            fprintf('BASIC WORKFLOW:\n');
            fprintf('  1. Define signal:  f = @(t) your_function(t)\n');
            fprintf('  2. Create analyzer: analyzer = FourierSeriesAnalyzer(f, T, N)\n');
            fprintf('  3. Compute:        [a0, an, bn] = analyzer.computeTrigCoefficients()\n');
            fprintf('  4. Reconstruct:    signal = analyzer.reconstructSignal(a0, an, bn)\n');
            fprintf('  5. Visualize:      FourierVisualization.plotTimeComparison(...)\n\n');
            
            fprintf('KEY METHODS:\n');
            fprintf('  • computeTrigCoefficients()    - Calculate a0, an, bn\n');
            fprintf('  • computeComplexCoefficients() - Calculate complex cn\n');
            fprintf('  • reconstructSignal()          - Rebuild from coefficients\n');
            fprintf('  • computeError()               - L2, Linf, relative error\n');
            fprintf('  • performFFT()                 - Fast Fourier Transform\n');
            fprintf('  • verifyParseval()             - Energy conservation check\n\n');
            
            fprintf('VISUALIZATION METHODS:\n');
            fprintf('  • plotTimeComparison()         - Original vs. approximation\n');
            fprintf('  • plotFrequencySpectrum()      - Magnitude & phase\n');
            fprintf('  • plotFFTSpectrum()            - FFT visualization\n');
            fprintf('  • plotConvergenceAnalysis()    - Error vs. harmonics\n');
            fprintf('  • plotCoefficientDecay()       - Harmonic decay\n');
            fprintf('  • animateSeriesReconstruction()- Progressive animation\n\n');
            
            fprintf('For complete documentation, see README.md\n');
            input('\nPress Enter to continue...', 's');
            
        case '0'
            % Exit
            fprintf('\nThank you for using the Fourier Analysis Toolkit!\n');
            fprintf('For questions or feedback, refer to README.md\n\n');
            break;
            
        otherwise
            fprintf('\n⚠ Invalid choice. Please select 0-6.\n');
    end
end

fprintf('Session ended.\n\n');
