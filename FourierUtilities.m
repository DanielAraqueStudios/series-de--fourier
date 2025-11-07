% FOURIER_UTILITIES - Helper functions for Fourier analysis
%
% Collection of utility functions for signal processing and analysis
%
% Author: Senior Computational Mathematics Expert
% Date: November 7, 2025

classdef FourierUtilities
    methods (Static)
        
        function [period, confidence] = detectPeriod(t, signal)
            % Automatically detect signal period using autocorrelation
            %
            % Inputs:
            %   t      - Time vector
            %   signal - Signal values
            %
            % Outputs:
            %   period     - Detected period
            %   confidence - Confidence metric (0-1)
            
            % Compute autocorrelation
            [acf, lags] = xcorr(signal, 'normalized');
            
            % Find peaks in positive lags
            half_idx = ceil(length(acf)/2);
            acf_pos = acf(half_idx:end);
            lags_pos = lags(half_idx:end);
            
            % Find first significant peak after zero lag
            [peaks, locs] = findpeaks(acf_pos, 'MinPeakHeight', 0.5);
            
            if isempty(locs)
                period = NaN;
                confidence = 0;
                warning('Could not detect period reliably');
                return;
            end
            
            % Period corresponds to first peak location
            dt = mean(diff(t));
            period = lags_pos(locs(1)) * dt;
            confidence = peaks(1);
            
            fprintf('Period Detection:\n');
            fprintf('  Detected Period: %.4f\n', period);
            fprintf('  Confidence: %.2f%%\n\n', confidence*100);
        end
        
        function [dc, fundamental, harmonics] = decomposeSignal(t, signal, period, N)
            % Decompose signal into DC, fundamental, and harmonic components
            %
            % Inputs:
            %   t      - Time vector
            %   signal - Signal values
            %   period - Signal period
            %   N      - Number of harmonics to extract
            %
            % Outputs:
            %   dc          - DC component
            %   fundamental - Fundamental frequency component
            %   harmonics   - Higher harmonic components (matrix)
            
            % Create analyzer
            signal_func = @(x) interp1(t, signal, mod(x, period), 'linear', 'extrap');
            analyzer = FourierSeriesAnalyzer(signal_func, period, N, length(t));
            
            % Compute coefficients
            [a0, an, bn] = analyzer.computeTrigCoefficients();
            
            % DC component
            dc = a0/2 * ones(size(t));
            
            % Fundamental (n=1)
            omega0 = 2*pi/period;
            fundamental = an(1)*cos(omega0*t) + bn(1)*sin(omega0*t);
            
            % Harmonics (n=2 to N)
            harmonics = zeros(N-1, length(t));
            for n = 2:N
                harmonics(n-1, :) = an(n)*cos(n*omega0*t) + bn(n)*sin(n*omega0*t);
            end
            
            fprintf('Signal Decomposition:\n');
            fprintf('  DC Power: %.4f\n', sum(dc.^2));
            fprintf('  Fundamental Power: %.4f\n', sum(fundamental.^2));
            fprintf('  Harmonics Power: %.4f\n\n', sum(harmonics(:).^2));
        end
        
        function filtered_signal = frequencyFilter(t, signal, period, filter_type, cutoff_harmonics)
            % Apply frequency-domain filtering
            %
            % Inputs:
            %   t                - Time vector
            %   signal          - Signal values
            %   period          - Signal period
            %   filter_type     - 'lowpass', 'highpass', or 'bandpass'
            %   cutoff_harmonics - Cutoff harmonic number(s)
            %
            % Output:
            %   filtered_signal - Filtered signal
            
            % Setup
            N_max = 100;
            signal_func = @(x) interp1(t, signal, mod(x, period), 'linear', 'extrap');
            analyzer = FourierSeriesAnalyzer(signal_func, period, N_max, length(t));
            
            % Compute all coefficients
            [a0, an, bn] = analyzer.computeTrigCoefficients();
            
            % Apply filter
            switch lower(filter_type)
                case 'lowpass'
                    N_cutoff = cutoff_harmonics;
                    an_filt = [an(1:N_cutoff), zeros(1, N_max-N_cutoff)];
                    bn_filt = [bn(1:N_cutoff), zeros(1, N_max-N_cutoff)];
                    
                case 'highpass'
                    N_cutoff = cutoff_harmonics;
                    an_filt = [zeros(1, N_cutoff), an(N_cutoff+1:end)];
                    bn_filt = [zeros(1, N_cutoff), bn(N_cutoff+1:end)];
                    a0 = 0;  % Remove DC
                    
                case 'bandpass'
                    if length(cutoff_harmonics) ~= 2
                        error('Bandpass requires two cutoff harmonics [low, high]');
                    end
                    N_low = cutoff_harmonics(1);
                    N_high = cutoff_harmonics(2);
                    
                    an_filt = zeros(1, N_max);
                    bn_filt = zeros(1, N_max);
                    an_filt(N_low:N_high) = an(N_low:N_high);
                    bn_filt(N_low:N_high) = bn(N_low:N_high);
                    a0 = 0;
                    
                otherwise
                    error('Unknown filter type. Use lowpass, highpass, or bandpass');
            end
            
            % Reconstruct filtered signal
            filtered_signal = analyzer.reconstructSignal(a0, an_filt, bn_filt, t);
            
            fprintf('Frequency Filtering Applied:\n');
            fprintf('  Type: %s\n', filter_type);
            fprintf('  Cutoff: %s\n', mat2str(cutoff_harmonics));
            fprintf('  Output power ratio: %.2f%%\n\n', ...
                100*sum(filtered_signal.^2)/sum(signal.^2));
        end
        
        function snr_db = calculateSNR(signal, noise)
            % Calculate Signal-to-Noise Ratio
            %
            % Inputs:
            %   signal - Clean signal
            %   noise  - Noise component
            %
            % Output:
            %   snr_db - SNR in decibels
            
            signal_power = mean(signal.^2);
            noise_power = mean(noise.^2);
            snr_db = 10*log10(signal_power / noise_power);
            
            fprintf('Signal-to-Noise Ratio: %.2f dB\n\n', snr_db);
        end
        
        function thd_percent = calculateTHD(fundamental_magnitude, harmonic_magnitudes)
            % Calculate Total Harmonic Distortion
            %
            % Inputs:
            %   fundamental_magnitude - Magnitude of fundamental frequency
            %   harmonic_magnitudes   - Vector of harmonic magnitudes
            %
            % Output:
            %   thd_percent - THD as percentage
            
            harmonic_power = sum(harmonic_magnitudes.^2);
            fundamental_power = fundamental_magnitude^2;
            
            thd_percent = sqrt(harmonic_power / fundamental_power) * 100;
            
            fprintf('Total Harmonic Distortion: %.2f%%\n\n', thd_percent);
        end
        
        function exportToCSV(filename, frequencies, magnitudes, phases, varargin)
            % Export Fourier analysis results to CSV
            %
            % Inputs:
            %   filename    - Output filename
            %   frequencies - Frequency values
            %   magnitudes  - Magnitude spectrum
            %   phases      - Phase spectrum (optional)
            %   varargin    - Additional columns (name-value pairs)
            
            % Create data matrix
            data = [frequencies(:), magnitudes(:)];
            headers = {'Frequency_Hz', 'Magnitude'};
            
            if nargin > 3 && ~isempty(phases)
                data = [data, phases(:)];
                headers{end+1} = 'Phase_rad';
            end
            
            % Add additional columns
            for i = 1:2:length(varargin)
                data = [data, varargin{i+1}(:)];
                headers{end+1} = varargin{i};
            end
            
            % Write to file
            fid = fopen(filename, 'w');
            fprintf(fid, '%s', strjoin(headers, ','));
            fprintf(fid, '\n');
            fclose(fid);
            
            dlmwrite(filename, data, '-append', 'precision', '%.8f');
            
            fprintf('Data exported to: %s\n', filename);
            fprintf('  Rows: %d\n', size(data, 1));
            fprintf('  Columns: %d (%s)\n\n', size(data, 2), strjoin(headers, ', '));
        end
        
        function optimized_N = findOptimalHarmonics(analyzer, a0, an, bn, target_error, error_type)
            % Find minimum harmonics needed for target error
            %
            % Inputs:
            %   analyzer     - FourierSeriesAnalyzer object
            %   a0, an, bn   - Full coefficient set
            %   target_error - Desired error threshold
            %   error_type   - 'L2' or 'Linf'
            %
            % Output:
            %   optimized_N - Minimum number of harmonics
            
            N_max = length(an);
            t = analyzer.time_vector;
            signal_true = analyzer.signal_func(t);
            
            for N = 1:N_max
                signal_approx = analyzer.reconstructSignal(a0, an(1:N), bn(1:N), t);
                error = signal_true - signal_approx;
                
                if strcmpi(error_type, 'L2')
                    current_error = sqrt(trapz(t, error.^2));
                else % L-infinity
                    current_error = max(abs(error));
                end
                
                if current_error <= target_error
                    optimized_N = N;
                    fprintf('Optimal Harmonics Found:\n');
                    fprintf('  Required harmonics: %d\n', optimized_N);
                    fprintf('  Achieved %s error: %.4e\n', error_type, current_error);
                    fprintf('  Target error: %.4e\n\n', target_error);
                    return;
                end
            end
            
            optimized_N = N_max;
            fprintf('Warning: Target error not achieved with %d harmonics\n', N_max);
            fprintf('  Final error: %.4e\n', current_error);
            fprintf('  Target error: %.4e\n\n', target_error);
        end
        
        function compareWithAnalytical(numerical_coeffs, analytical_coeffs, coeff_name)
            % Compare numerical and analytical coefficients
            %
            % Inputs:
            %   numerical_coeffs  - Numerically computed coefficients
            %   analytical_coeffs - Analytical solution
            %   coeff_name        - Name for display ('a0', 'an', or 'bn')
            
            error = numerical_coeffs - analytical_coeffs;
            max_error = max(abs(error));
            mean_error = mean(abs(error));
            rel_error = max_error / max(abs(analytical_coeffs));
            
            fprintf('Coefficient Validation: %s\n', coeff_name);
            fprintf('  Maximum absolute error: %.4e\n', max_error);
            fprintf('  Mean absolute error: %.4e\n', mean_error);
            fprintf('  Relative error: %.4e (%.4f%%)\n\n', rel_error, rel_error*100);
            
            % Plot comparison
            figure('Position', [100, 100, 1000, 400]);
            
            subplot(1, 2, 1);
            n = 1:min(20, length(numerical_coeffs));
            plot(n, analytical_coeffs(n), 'bo-', 'LineWidth', 2, 'MarkerSize', 8, ...
                'DisplayName', 'Analytical');
            hold on;
            plot(n, numerical_coeffs(n), 'rx--', 'LineWidth', 1.5, 'MarkerSize', 8, ...
                'DisplayName', 'Numerical');
            grid on;
            xlabel('Harmonic Number', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Coefficient Value', 'FontSize', 12, 'FontWeight', 'bold');
            title(sprintf('%s Comparison', coeff_name), 'FontSize', 14, 'FontWeight', 'bold');
            legend('Location', 'best');
            
            subplot(1, 2, 2);
            semilogy(n, abs(error(n)), 'ko-', 'LineWidth', 2, 'MarkerSize', 6);
            grid on;
            xlabel('Harmonic Number', 'FontSize', 12, 'FontWeight', 'bold');
            ylabel('Absolute Error', 'FontSize', 12, 'FontWeight', 'bold');
            title('Numerical Error', 'FontSize', 14, 'FontWeight', 'bold');
        end
    end
end
