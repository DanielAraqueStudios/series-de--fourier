classdef FourierVisualization
    % FOURIERVISUALIZATION - Advanced visualization toolkit for Fourier analysis
    %
    % Provides comprehensive plotting capabilities for Fourier series analysis
    % including time-domain, frequency-domain, convergence, and 3D visualizations.
    %
    % Author: Senior Computational Mathematics Expert
    % Date: November 7, 2025
    
    methods (Static)
        function plotTimeComparison(t, signal_true, signal_approx, num_harmonics, signal_name)
            % Plot original signal vs. Fourier approximation
            %
            % Inputs:
            %   t              - Time vector
            %   signal_true    - Original signal
            %   signal_approx  - Fourier approximation
            %   num_harmonics  - Number of harmonics used
            %   signal_name    - Signal name for title
            
            figure('Position', [100, 100, 1200, 400]);
            
            % Plot comparison
            subplot(1, 2, 1);
            plot(t, signal_true, 'b-', 'LineWidth', 2, 'DisplayName', 'Original Signal');
            hold on;
            plot(t, signal_approx, 'r--', 'LineWidth', 1.5, 'DisplayName', ...
                sprintf('Fourier Series (N=%d)', num_harmonics));
            grid on;
            xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s: Signal Reconstruction', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best', 'FontSize', 10);
            set(gca, 'FontSize', 10);
            
            % Plot error
            subplot(1, 2, 2);
            error = signal_true - signal_approx;
            plot(t, error, 'k-', 'LineWidth', 1.5);
            grid on;
            xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Error', 'FontSize', 12, 'FontWeight', 'bold');
            title('Reconstruction Error', 'FontSize', 14, 'FontWeight', 'bold');
            set(gca, 'FontSize', 10);
            
            % Add error statistics
            text(0.05, 0.95, sprintf('Max Error: %.4e\nRMS Error: %.4e', ...
                max(abs(error)), sqrt(mean(error.^2))), ...
                'Units', 'normalized', 'VerticalAlignment', 'top', ...
                'BackgroundColor', 'white', 'EdgeColor', 'black', ...
                'FontSize', 9);
        end
        
        function plotFrequencySpectrum(frequencies, magnitude, phase, signal_name)
            % Plot magnitude and phase spectrum
            %
            % Inputs:
            %   frequencies - Frequency values (Hz)
            %   magnitude   - Magnitude spectrum
            %   phase       - Phase spectrum (radians)
            %   signal_name - Signal name for title
            
            figure('Position', [100, 100, 1200, 500]);
            
            % Magnitude spectrum
            subplot(2, 1, 1);
            stem(frequencies, magnitude, 'b', 'LineWidth', 1.5, 'MarkerSize', 6);
            grid on;
            xlabel('Frequency (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Magnitude', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s: Magnitude Spectrum', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            set(gca, 'FontSize', 10);
            xlim([0, max(frequencies)*1.05]);
            
            % Phase spectrum
            subplot(2, 1, 2);
            stem(frequencies, phase*180/pi, 'r', 'LineWidth', 1.5, 'MarkerSize', 6);
            grid on;
            xlabel('Frequency (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Phase (degrees)', 'FontSize', 12, 'FontWeight', 'bold');
            title('Phase Spectrum', 'FontSize', 14, 'FontWeight', 'bold');
            set(gca, 'FontSize', 10);
            xlim([0, max(frequencies)*1.05]);
            ylim([-200, 200]);
        end
        
        function plotFFTSpectrum(fft_freq, fft_mag, signal_name, max_freq)
            % Plot FFT spectrum with logarithmic option
            %
            % Inputs:
            %   fft_freq    - Frequency axis
            %   fft_mag     - FFT magnitude
            %   signal_name - Signal name
            %   max_freq    - Maximum frequency to display (optional)
            
            if nargin < 4
                max_freq = max(fft_freq);
            end
            
            figure('Position', [100, 100, 1200, 500]);
            
            % Linear scale
            subplot(2, 1, 1);
            plot(fft_freq, fft_mag, 'b-', 'LineWidth', 1.5);
            grid on;
            xlabel('Frequency (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Magnitude', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s: FFT Spectrum (Linear Scale)', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            set(gca, 'FontSize', 10);
            xlim([0, max_freq]);
            
            % Logarithmic scale
            subplot(2, 1, 2);
            semilogy(fft_freq, fft_mag, 'r-', 'LineWidth', 1.5);
            grid on;
            xlabel('Frequency (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Magnitude (log scale)', 'FontSize', 12, 'FontWeight', 'bold');
            title('FFT Spectrum (Logarithmic Scale)', ...
                'FontSize', 14, 'FontWeight', 'bold');
            set(gca, 'FontSize', 10);
            xlim([0, max_freq]);
        end
        
        function plotConvergenceAnalysis(N_values, errors_L2, errors_Linf, signal_name)
            % Plot convergence of Fourier series approximation
            %
            % Inputs:
            %   N_values    - Number of harmonics tested
            %   errors_L2   - L² errors for each N
            %   errors_Linf - L∞ errors for each N
            %   signal_name - Signal name
            
            figure('Position', [100, 100, 1000, 600]);
            
            % Convergence plot
            subplot(2, 1, 1);
            semilogy(N_values, errors_L2, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, ...
                'MarkerFaceColor', 'b', 'DisplayName', 'L² Error');
            hold on;
            semilogy(N_values, errors_Linf, 'r-s', 'LineWidth', 2, 'MarkerSize', 8, ...
                'MarkerFaceColor', 'r', 'DisplayName', 'L∞ Error');
            grid on;
            xlabel('Number of Harmonics (N)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Error (log scale)', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s: Convergence Analysis', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best', 'FontSize', 11);
            set(gca, 'FontSize', 10);
            
            % Convergence rate
            subplot(2, 1, 2);
            if length(N_values) > 1
                % Compute convergence rate: log(error_n) / log(N)
                rate_L2 = diff(log10(errors_L2)) ./ diff(log10(N_values));
                rate_Linf = diff(log10(errors_Linf)) ./ diff(log10(N_values));
                
                N_mid = N_values(1:end-1) + diff(N_values)/2;
                
                plot(N_mid, rate_L2, 'b-o', 'LineWidth', 2, 'MarkerSize', 8, ...
                    'MarkerFaceColor', 'b', 'DisplayName', 'L² Rate');
                hold on;
                plot(N_mid, rate_Linf, 'r-s', 'LineWidth', 2, 'MarkerSize', 8, ...
                    'MarkerFaceColor', 'r', 'DisplayName', 'L∞ Rate');
                grid on;
                xlabel('Number of Harmonics (N)', 'FontSize', 12, 'FontWeight', 'bold');
                ylabel('Convergence Rate', 'FontSize', 12, 'FontWeight', 'bold');
                title('Convergence Rate (slope in log-log plot)', ...
                    'FontSize', 14, 'FontWeight', 'bold');
                legend('Location', 'best', 'FontSize', 11);
                set(gca, 'FontSize', 10);
            end
        end
        
        function plot3DSpectrum(t, signal, frequencies, magnitude, signal_name)
            % Create 3D visualization of signal and spectrum
            %
            % Inputs:
            %   t           - Time vector
            %   signal      - Signal values
            %   frequencies - Frequency values
            %   magnitude   - Magnitude spectrum
            %   signal_name - Signal name
            
            figure('Position', [100, 100, 1200, 600]);
            
            % 3D plot
            subplot(1, 2, 1);
            % Create mesh for time-domain signal
            [T, F] = meshgrid(t(1:10:end), 0:5);
            Z = repmat(signal(1:10:end), length(0:5), 1);
            surf(T, F, Z, 'EdgeColor', 'none', 'FaceAlpha', 0.7);
            hold on;
            plot3(t, zeros(size(t)), signal, 'b-', 'LineWidth', 2);
            grid on;
            xlabel('Time (s)', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
            zlabel('Amplitude', 'FontSize', 11, 'FontWeight', 'bold');
            title(sprintf('%s: 3D Time-Domain View', signal_name), ...
                'FontSize', 13, 'FontWeight', 'bold');
            view(45, 30);
            colormap(jet);
            
            % 3D spectrum
            subplot(1, 2, 2);
            stem3(frequencies, zeros(size(frequencies)), magnitude, ...
                'r', 'LineWidth', 2, 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            grid on;
            xlabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel('Phase', 'FontSize', 11, 'FontWeight', 'bold');
            zlabel('Magnitude', 'FontSize', 11, 'FontWeight', 'bold');
            title('3D Frequency Spectrum', 'FontSize', 13, 'FontWeight', 'bold');
            view(45, 30);
        end
        
        function animateSeriesReconstruction(analyzer, a0, an, bn, signal_name)
            % Animate progressive Fourier series summation
            %
            % Inputs:
            %   analyzer    - FourierSeriesAnalyzer object
            %   a0, an, bn  - Fourier coefficients
            %   signal_name - Signal name
            
            t = analyzer.time_vector;
            signal_true = analyzer.signal_func(t);
            N = length(an);
            
            figure('Position', [100, 100, 1000, 600]);
            
            % Initialize plot
            h_true = plot(t, signal_true, 'b-', 'LineWidth', 2, ...
                'DisplayName', 'Original Signal');
            hold on;
            h_approx = plot(t, a0/2*ones(size(t)), 'r--', 'LineWidth', 2, ...
                'DisplayName', 'Fourier Approximation');
            grid on;
            xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
            title_handle = title(sprintf('%s: Building Fourier Series (N=0)', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best');
            ylim([min(signal_true)*1.2, max(signal_true)*1.2]);
            
            % Animate
            for n = 1:N
                signal_approx = analyzer.reconstructSignal(a0, an(1:n), bn(1:n), t);
                set(h_approx, 'YData', signal_approx);
                set(title_handle, 'String', sprintf('%s: Building Fourier Series (N=%d)', ...
                    signal_name, n));
                drawnow;
                pause(0.1);
            end
            
            fprintf('Animation complete!\n\n');
        end
        
        function plotGibbsPhenomenon(analyzer, a0, an, bn, discontinuity_points)
            % Visualize Gibbs phenomenon near discontinuities
            %
            % Inputs:
            %   analyzer              - FourierSeriesAnalyzer object
            %   a0, an, bn           - Fourier coefficients
            %   discontinuity_points - Vector of discontinuity locations
            
            t = analyzer.time_vector;
            signal_true = analyzer.signal_func(t);
            signal_approx = analyzer.reconstructSignal(a0, an, bn, t);
            
            figure('Position', [100, 100, 1200, 600]);
            
            % Full view
            subplot(2, 1, 1);
            plot(t, signal_true, 'b-', 'LineWidth', 2, 'DisplayName', 'Original');
            hold on;
            plot(t, signal_approx, 'r--', 'LineWidth', 1.5, ...
                'DisplayName', sprintf('Fourier (N=%d)', length(an)));
            
            % Mark discontinuities
            for i = 1:length(discontinuity_points)
                xline(discontinuity_points(i), 'k--', 'LineWidth', 1.5, ...
                    'DisplayName', 'Discontinuity');
            end
            
            grid on;
            xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
            title('Gibbs Phenomenon: Full View', 'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best');
            
            % Zoomed view near first discontinuity
            if ~isempty(discontinuity_points)
                subplot(2, 1, 2);
                disc_point = discontinuity_points(1);
                zoom_range = 0.1;  % 10% of period around discontinuity
                
                idx = (t >= disc_point - zoom_range) & (t <= disc_point + zoom_range);
                
                plot(t(idx), signal_true(idx), 'b-', 'LineWidth', 2, ...
                    'DisplayName', 'Original');
                hold on;
                plot(t(idx), signal_approx(idx), 'r--', 'LineWidth', 1.5, ...
                    'DisplayName', 'Fourier Approximation');
                xline(disc_point, 'k--', 'LineWidth', 1.5);
                
                grid on;
                xlabel('Time (s)', 'FontSize', 12, 'FontWeight', 'bold');
                ylabel('Amplitude', 'FontSize', 12, 'FontWeight', 'bold');
                title(sprintf('Zoomed View: Gibbs Overshoot ≈ 9%% of jump'), ...
                    'FontSize', 14, 'FontWeight', 'bold');
                legend('Location', 'best');
            end
        end
        
        function plotCoefficientDecay(an, bn, signal_name)
            % Plot decay of Fourier coefficients
            %
            % Inputs:
            %   an, bn      - Fourier coefficients
            %   signal_name - Signal name
            
            N = length(an);
            n_values = 1:N;
            
            figure('Position', [100, 100, 1000, 500]);
            
            % Linear scale
            subplot(2, 1, 1);
            plot(n_values, abs(an), 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6, ...
                'DisplayName', '|aₙ| (cosine)');
            hold on;
            plot(n_values, abs(bn), 'r-s', 'LineWidth', 1.5, 'MarkerSize', 6, ...
                'DisplayName', '|bₙ| (sine)');
            grid on;
            xlabel('Harmonic Number (n)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Coefficient Magnitude', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s: Fourier Coefficient Decay', signal_name), ...
                'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best');
            
            % Logarithmic scale
            subplot(2, 1, 2);
            semilogy(n_values, abs(an), 'b-o', 'LineWidth', 1.5, 'MarkerSize', 6, ...
                'DisplayName', '|aₙ| (cosine)');
            hold on;
            semilogy(n_values, abs(bn), 'r-s', 'LineWidth', 1.5, 'MarkerSize', 6, ...
                'DisplayName', '|bₙ| (sine)');
            grid on;
            xlabel('Harmonic Number (n)', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Coefficient Magnitude (log)', 'FontSize', 12, 'FontWeight', 'bold');
            title('Coefficient Decay (Logarithmic Scale)', ...
                'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best');
        end
    end
end
