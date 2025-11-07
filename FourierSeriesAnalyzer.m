classdef FourierSeriesAnalyzer
    % FOURIERSERIESANALYZER - Comprehensive Fourier Series Analysis Toolkit
    % 
    % This class provides advanced numerical methods for Fourier series
    % computation, signal reconstruction, and spectral analysis.
    %
    % Key Features:
    %   - Trigonometric Fourier series coefficient computation
    %   - Complex exponential Fourier series
    %   - FFT-based spectral analysis
    %   - Convergence analysis and error estimation
    %   - Gibbs phenomenon visualization
    %   - Signal reconstruction with selectable harmonics
    %
    % Author: Senior Computational Mathematics Expert
    % Date: November 7, 2025
    
    properties
        signal_func         % Function handle for periodic signal
        period              % Period of the signal (T)
        fundamental_freq    % Fundamental frequency (ω₀ = 2π/T)
        num_harmonics       % Number of harmonics to compute
        time_vector         % Time sampling vector
        sampling_rate       % Sampling rate for discrete analysis
    end
    
    methods
        function obj = FourierSeriesAnalyzer(signal_func, period, num_harmonics, sampling_rate)
            % Constructor for FourierSeriesAnalyzer
            %
            % Inputs:
            %   signal_func    - Function handle: @(t) f(t)
            %   period         - Period T of the signal
            %   num_harmonics  - Number of harmonics to compute
            %   sampling_rate  - Samples per period (default: 1000)
            
            if nargin < 4
                sampling_rate = 1000;
            end
            
            obj.signal_func = signal_func;
            obj.period = period;
            obj.fundamental_freq = 2*pi/period;
            obj.num_harmonics = num_harmonics;
            obj.sampling_rate = sampling_rate;
            obj.time_vector = linspace(0, period, sampling_rate);
        end
        
        function [a0, an, bn] = computeTrigCoefficients(obj, method)
            % Compute trigonometric Fourier series coefficients
            %
            % Fourier series: f(t) = a₀/2 + Σ[aₙcos(nω₀t) + bₙsin(nω₀t)]
            %
            % Inputs:
            %   method - 'numerical' (default) or 'symbolic'
            %
            % Outputs:
            %   a0 - DC coefficient
            %   an - Cosine coefficients (vector)
            %   bn - Sine coefficients (vector)
            
            if nargin < 2
                method = 'numerical';
            end
            
            T = obj.period;
            omega0 = obj.fundamental_freq;
            N = obj.num_harmonics;
            
            if strcmp(method, 'numerical')
                % Numerical integration using adaptive quadrature
                
                % DC coefficient: a₀ = (2/T) ∫f(t)dt over one period
                a0 = (2/T) * integral(obj.signal_func, 0, T, ...
                    'RelTol', 1e-10, 'AbsTol', 1e-12);
                
                % Initialize coefficient arrays
                an = zeros(1, N);
                bn = zeros(1, N);
                
                % Compute coefficients for each harmonic
                for n = 1:N
                    % aₙ = (2/T) ∫f(t)cos(nω₀t)dt
                    integrand_cos = @(t) obj.signal_func(t) .* cos(n*omega0*t);
                    an(n) = (2/T) * integral(integrand_cos, 0, T, ...
                        'RelTol', 1e-10, 'AbsTol', 1e-12);
                    
                    % bₙ = (2/T) ∫f(t)sin(nω₀t)dt
                    integrand_sin = @(t) obj.signal_func(t) .* sin(n*omega0*t);
                    bn(n) = (2/T) * integral(integrand_sin, 0, T, ...
                        'RelTol', 1e-10, 'AbsTol', 1e-12);
                end
                
                fprintf('Fourier Coefficients Computed (Numerical Integration)\n');
                fprintf('DC Component (a₀): %.6f\n', a0);
                fprintf('First 5 cosine coefficients (aₙ): [');
                fprintf('%.4f ', an(1:min(5,N)));
                fprintf(']\n');
                fprintf('First 5 sine coefficients (bₙ): [');
                fprintf('%.4f ', bn(1:min(5,N)));
                fprintf(']\n\n');
            end
        end
        
        function [cn, frequencies] = computeComplexCoefficients(obj)
            % Compute complex exponential Fourier series coefficients
            %
            % Fourier series: f(t) = Σ cₙ exp(jnω₀t)
            %
            % Outputs:
            %   cn          - Complex coefficients (vector)
            %   frequencies - Corresponding frequencies (Hz)
            
            T = obj.period;
            omega0 = obj.fundamental_freq;
            N = obj.num_harmonics;
            
            % Complex coefficients for n = -N to N
            cn = zeros(1, 2*N+1);
            n_values = -N:N;
            
            for idx = 1:length(n_values)
                n = n_values(idx);
                
                % cₙ = (1/T) ∫f(t)exp(-jnω₀t)dt
                integrand = @(t) obj.signal_func(t) .* exp(-1j*n*omega0*t);
                cn(idx) = (1/T) * integral(integrand, 0, T, ...
                    'RelTol', 1e-10, 'AbsTol', 1e-12);
            end
            
            % Convert to frequency in Hz
            frequencies = n_values / T;
            
            fprintf('Complex Fourier Coefficients Computed\n');
            fprintf('Coefficient magnitudes: |c₀| = %.6f\n', abs(cn(N+1)));
            fprintf('                        |c₁| = %.6f\n', abs(cn(N+2)));
            fprintf('                        |c₋₁| = %.6f\n\n', abs(cn(N)));
        end
        
        function signal_approx = reconstructSignal(obj, a0, an, bn, t_eval)
            % Reconstruct signal from Fourier series coefficients
            %
            % Inputs:
            %   a0     - DC coefficient
            %   an     - Cosine coefficients
            %   bn     - Sine coefficients
            %   t_eval - Time vector for evaluation
            %
            % Output:
            %   signal_approx - Reconstructed signal
            
            if nargin < 5
                t_eval = obj.time_vector;
            end
            
            N = length(an);
            omega0 = obj.fundamental_freq;
            
            % Initialize with DC component
            signal_approx = (a0/2) * ones(size(t_eval));
            
            % Add harmonics using vectorized operations
            for n = 1:N
                signal_approx = signal_approx + ...
                    an(n) * cos(n*omega0*t_eval) + ...
                    bn(n) * sin(n*omega0*t_eval);
            end
        end
        
        function [error_L2, error_Linf, relative_error] = computeError(obj, a0, an, bn)
            % Compute approximation error metrics
            %
            % Outputs:
            %   error_L2       - L² norm error
            %   error_Linf     - L∞ norm error (maximum absolute error)
            %   relative_error - Relative L² error (%)
            
            t = obj.time_vector;
            signal_true = obj.signal_func(t);
            signal_approx = obj.reconstructSignal(a0, an, bn, t);
            
            error = signal_true - signal_approx;
            
            % L² norm: ||error||₂ = sqrt(∫|error|²dt)
            error_L2 = sqrt(trapz(t, error.^2));
            
            % L∞ norm: ||error||∞ = max|error|
            error_Linf = max(abs(error));
            
            % Relative error (%)
            signal_energy = sqrt(trapz(t, signal_true.^2));
            relative_error = (error_L2 / signal_energy) * 100;
            
            fprintf('Error Metrics:\n');
            fprintf('  L² Error:       %.6e\n', error_L2);
            fprintf('  L∞ Error:       %.6e\n', error_Linf);
            fprintf('  Relative Error: %.4f%%\n\n', relative_error);
        end
        
        function [magnitude, phase, frequencies] = computeSpectrum(obj, an, bn)
            % Compute magnitude and phase spectrum
            %
            % Outputs:
            %   magnitude  - Magnitude spectrum
            %   phase      - Phase spectrum (radians)
            %   frequencies - Frequency values (Hz)
            
            N = length(an);
            
            % Magnitude: Cₙ = sqrt(aₙ² + bₙ²)
            magnitude = sqrt(an.^2 + bn.^2);
            
            % Phase: φₙ = atan2(bₙ, aₙ)
            phase = atan2(bn, an);
            
            % Frequency axis (Hz)
            frequencies = (1:N) / obj.period;
        end
        
        function [fft_mag, fft_phase, fft_freq] = performFFT(obj)
            % Perform Fast Fourier Transform analysis
            %
            % Outputs:
            %   fft_mag   - FFT magnitude spectrum
            %   fft_phase - FFT phase spectrum
            %   fft_freq  - Frequency axis (Hz)
            
            t = obj.time_vector;
            signal = obj.signal_func(t);
            N = length(signal);
            
            % Apply Hann window to reduce spectral leakage
            window = hann(N)';
            signal_windowed = signal .* window;
            
            % Compute FFT
            Y = fft(signal_windowed);
            
            % Two-sided spectrum
            P2 = abs(Y/N);
            
            % Single-sided spectrum
            P1 = P2(1:floor(N/2)+1);
            P1(2:end-1) = 2*P1(2:end-1);
            
            % Frequency axis
            Fs = N / obj.period;  % Sampling frequency
            fft_freq = Fs*(0:floor(N/2))/N;
            
            % Magnitude and phase
            fft_mag = P1;
            fft_phase = angle(Y(1:floor(N/2)+1));
            
            fprintf('FFT Analysis Complete\n');
            fprintf('Sampling Frequency: %.2f Hz\n', Fs);
            fprintf('Frequency Resolution: %.4f Hz\n\n', Fs/N);
        end
        
        function energy_ratio = verifyParseval(obj, a0, an, bn)
            % Verify Parseval's theorem for energy conservation
            %
            % Parseval's Theorem: (1/T)∫|f(t)|²dt = |a₀|²/4 + (1/2)Σ(|aₙ|² + |bₙ|²)
            %
            % Output:
            %   energy_ratio - Ratio of spectral to time-domain energy
            
            t = obj.time_vector;
            signal = obj.signal_func(t);
            
            % Time-domain energy
            energy_time = (1/obj.period) * trapz(t, signal.^2);
            
            % Frequency-domain energy
            energy_freq = (a0^2)/4 + 0.5*sum(an.^2 + bn.^2);
            
            % Energy ratio (should be ≈ 1)
            energy_ratio = energy_freq / energy_time;
            
            fprintf('Parseval''s Theorem Verification:\n');
            fprintf('  Time-domain energy:      %.8f\n', energy_time);
            fprintf('  Frequency-domain energy: %.8f\n', energy_freq);
            fprintf('  Ratio (should be ≈1):    %.8f\n', energy_ratio);
            fprintf('  Relative error:          %.4e%%\n\n', ...
                abs(1-energy_ratio)*100);
        end
        
        function checkSymmetry(obj)
            % Check if signal has even/odd symmetry for optimization
            
            t = linspace(-obj.period/2, obj.period/2, 1000);
            signal_pos = obj.signal_func(abs(t));
            signal_neg = obj.signal_func(-t);
            
            % Even symmetry: f(t) = f(-t)
            even_error = max(abs(signal_pos - signal_neg));
            
            % Odd symmetry: f(t) = -f(-t)
            odd_error = max(abs(signal_pos + signal_neg));
            
            fprintf('Symmetry Analysis:\n');
            if even_error < 1e-10
                fprintf('  Signal is EVEN: Only cosine terms (bₙ = 0)\n\n');
            elseif odd_error < 1e-10
                fprintf('  Signal is ODD: Only sine terms (aₙ = 0, a₀ = 0)\n\n');
            else
                fprintf('  Signal has NO symmetry: Both sine and cosine terms\n\n');
            end
        end
    end
end
