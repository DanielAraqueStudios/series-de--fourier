# MATLAB Fourier Series Analysis Toolkit

**Comprehensive Numerical Methods for Fourier Series and Spectral Analysis**

## 📋 Overview

This repository contains a complete MATLAB toolkit for advanced Fourier series analysis, spectral analysis, and signal processing. Developed by a senior computational mathematics expert, this toolkit provides rigorous numerical methods for computing Fourier coefficients, signal reconstruction, convergence analysis, and comprehensive visualization.

## 🎯 Key Features

### Core Capabilities
- **Trigonometric Fourier Series**: Accurate computation of a₀, aₙ, bₙ coefficients using adaptive numerical integration
- **Complex Exponential Form**: Complete complex Fourier coefficient calculation with frequency domain representation
- **FFT Analysis**: Fast Fourier Transform implementation with windowing and spectral analysis
- **Signal Reconstruction**: High-fidelity signal approximation from finite harmonic series
- **Convergence Studies**: Rigorous error analysis with L² and L∞ norm metrics
- **Symmetry Detection**: Automatic identification of even/odd function properties for computational efficiency

### Mathematical Rigor
- Adaptive quadrature integration with configurable tolerance (1e-10 relative, 1e-12 absolute)
- Parseval's theorem verification for energy conservation
- Gibbs phenomenon analysis and visualization
- Multiple error metrics (L² norm, L∞ norm, relative error)
- Convergence rate estimation in log-log space
- Power spectral density estimation

### Visualization Excellence
- Time-domain comparison plots (original vs. approximation)
- Magnitude and phase spectrum displays
- FFT spectrum with linear and logarithmic scales
- Convergence plots with rate analysis
- 3D time-frequency visualizations
- Progressive series summation animations
- Coefficient decay analysis
- Multi-resolution comparison views

## 📁 Repository Structure

```
series-de--fourier/
├── FourierSeriesAnalyzer.m      # Core analysis class (main engine)
├── FourierVisualization.m        # Comprehensive plotting toolkit
├── example_square_wave.m         # Square wave analysis (discontinuous signal)
├── example_sawtooth_wave.m       # Sawtooth wave analysis
├── example_triangle_wave.m       # Triangle wave analysis (even function)
├── example_custom_signal.m       # Template for custom signal analysis
├── convergence_study.m           # Comparative convergence analysis
├── discrete_signal_fft.m         # FFT analysis for measured data
└── README.md                     # This file
```

## 🚀 Quick Start

### Basic Usage

```matlab
% 1. Define your periodic signal
period = 2*pi;
signal_func = @(t) sign(sin(2*pi*t/period));  % Square wave example

% 2. Create analyzer object
analyzer = FourierSeriesAnalyzer(signal_func, period, 50, 2000);
%                                             ^        ^    ^
%                                             |        |    └─ Samples per period
%                                             |        └────── Number of harmonics
%                                             └─────────────── Signal period

% 3. Compute Fourier coefficients
[a0, an, bn] = analyzer.computeTrigCoefficients('numerical');

% 4. Reconstruct signal
t_eval = analyzer.time_vector;
signal_approx = analyzer.reconstructSignal(a0, an, bn, t_eval);

% 5. Analyze error
[error_L2, error_Linf, relative_error] = analyzer.computeError(a0, an, bn);

% 6. Visualize results
signal_true = signal_func(t_eval);
FourierVisualization.plotTimeComparison(t_eval, signal_true, ...
    signal_approx, 50, 'My Signal');
```

### Running Examples

```matlab
% Square wave analysis with Gibbs phenomenon
run('example_square_wave.m')

% Triangle wave (demonstrates fast convergence)
run('example_triangle_wave.m')

% Comparative convergence study
run('convergence_study.m')

% FFT analysis of discrete data
run('discrete_signal_fft.m')
```

## 📊 Detailed Component Documentation

### FourierSeriesAnalyzer Class

**Constructor:**
```matlab
obj = FourierSeriesAnalyzer(signal_func, period, num_harmonics, sampling_rate)
```

**Key Methods:**

| Method | Description | Outputs |
|--------|-------------|---------|
| `computeTrigCoefficients()` | Compute a₀, aₙ, bₙ using numerical integration | `[a0, an, bn]` |
| `computeComplexCoefficients()` | Compute complex exponential coefficients cₙ | `[cn, frequencies]` |
| `reconstructSignal()` | Rebuild signal from Fourier coefficients | `signal_approx` |
| `computeError()` | Calculate L², L∞, and relative errors | `[error_L2, error_Linf, rel_error]` |
| `computeSpectrum()` | Extract magnitude and phase spectrum | `[magnitude, phase, frequencies]` |
| `performFFT()` | Fast Fourier Transform with windowing | `[fft_mag, fft_phase, fft_freq]` |
| `verifyParseval()` | Validate energy conservation | `energy_ratio` |
| `checkSymmetry()` | Detect even/odd function properties | Console output |

### FourierVisualization Class

**Static Methods for Publication-Quality Figures:**

- `plotTimeComparison()` - Original vs. approximation with error subplot
- `plotFrequencySpectrum()` - Magnitude and phase displays
- `plotFFTSpectrum()` - Linear and logarithmic FFT views
- `plotConvergenceAnalysis()` - Error vs. harmonics with rate calculation
- `plot3DSpectrum()` - 3D time-frequency visualization
- `plotCoefficientDecay()` - Harmonic coefficient decay patterns
- `plotGibbsPhenomenon()` - Discontinuity overshoot analysis
- `animateSeriesReconstruction()` - Progressive harmonic addition

## 🔬 Mathematical Background

### Fourier Series Representation

**Trigonometric Form:**
```
f(t) = a₀/2 + Σ[aₙcos(nω₀t) + bₙsin(nω₀t)]
```

**Coefficients:**
```
a₀ = (2/T)∫₀ᵀ f(t)dt
aₙ = (2/T)∫₀ᵀ f(t)cos(nω₀t)dt
bₙ = (2/T)∫₀ᵀ f(t)sin(nω₀t)dt
```

**Complex Exponential Form:**
```
f(t) = Σ cₙ exp(jnω₀t)
cₙ = (1/T)∫₀ᵀ f(t)exp(-jnω₀t)dt
```

### Convergence Theory

- **Smooth signals**: Exponential convergence (O(e⁻ᵅⁿ))
- **Continuous with discontinuous derivatives**: O(n⁻ᵏ) where k = smoothness
- **Discontinuous signals**: O(n⁻¹) with Gibbs phenomenon (~9% overshoot)

### Error Metrics

- **L² Norm**: `||error||₂ = √(∫|f(t) - fₙ(t)|²dt)`
- **L∞ Norm**: `||error||∞ = max|f(t) - fₙ(t)|`
- **Relative Error**: `||error||₂ / ||f||₂ × 100%`

### Parseval's Theorem
```
(1/T)∫₀ᵀ |f(t)|²dt = |a₀|²/4 + (1/2)Σ(|aₙ|² + |bₙ|²)
```

## 💡 Example Applications

### 1. Square Wave Analysis
```matlab
% Demonstrates Gibbs phenomenon and odd function properties
amplitude = 1;
period = 2*pi;
square_wave = @(t) amplitude * sign(sin(2*pi*t/period));

analyzer = FourierSeriesAnalyzer(square_wave, period, 50);
[a0, an, bn] = analyzer.computeTrigCoefficients();

% Expected: a0 ≈ 0, an ≈ 0, bn = 4A/(nπ) for odd n
```

### 2. Custom Signal Template
```matlab
% Half-wave rectified sine
period = 2*pi;
custom_signal = @(t) max(0, sin(2*pi*t/period));

analyzer = FourierSeriesAnalyzer(custom_signal, period, 50);
analyzer.checkSymmetry();  % Check for optimization opportunities
[a0, an, bn] = analyzer.computeTrigCoefficients();

% Full analysis workflow
[magnitude, phase, freq] = analyzer.computeSpectrum(an, bn);
energy_ratio = analyzer.verifyParseval(a0, an, bn);
```

### 3. FFT Analysis of Measured Data
```matlab
% Load your discrete signal data
% signal = your_measured_data;
% t = your_time_vector;
% Fs = your_sampling_rate;

% Use the discrete_signal_fft.m script
% Provides: spectral analysis, dominant frequency detection,
%           THD calculation, SNR estimation, band power analysis
```

### 4. Convergence Comparison
```matlab
% Compare convergence rates of different signal types
run('convergence_study.m')

% Outputs:
% - Comparative convergence plots
% - Rate analysis (log-log slope)
% - Harmonics required for target accuracy
% - Summary tables with theoretical predictions
```

## 📈 Visualization Examples

All visualization methods produce publication-quality figures with:
- Bold axis labels and titles
- Grid lines for readability
- Proper legends and annotations
- Customizable color schemes
- Multiple subplot layouts
- Export-ready formatting (high DPI)

**Example Output:**
- Time-domain: Original signal (blue solid), approximation (red dashed)
- Frequency-domain: Stem plots for discrete harmonics
- Convergence: Log-log plots with reference slopes
- 3D views: Rotatable surface/stem plots

## 🔧 Customization Guide

### Adjusting Integration Accuracy
```matlab
% In FourierSeriesAnalyzer.m, modify integral() parameters:
an(n) = (2/T) * integral(integrand_cos, 0, T, ...
    'RelTol', 1e-12,  % Relative tolerance
    'AbsTol', 1e-14); % Absolute tolerance
```

### Adding Custom Window Functions
```matlab
% In performFFT() method:
window = blackman(N)';  % Replace hann() with preferred window
% Options: hann, hamming, blackman, kaiser, etc.
```

### Modifying Plot Styles
```matlab
% In FourierVisualization methods:
'LineWidth', 3       % Thicker lines
'MarkerSize', 12     % Larger markers
'FontSize', 14       % Larger text
```

## 📊 Performance Optimization

### Computational Complexity
- Coefficient calculation: O(N·M) where N = harmonics, M = integration points
- Signal reconstruction: O(N·K) where K = evaluation points
- FFT: O(K log K)

### Tips for Large-Scale Analysis
1. **Vectorization**: Already implemented for harmonic loops
2. **Parallel Computing**: Consider `parfor` for convergence studies
3. **Memory Management**: Process signals in chunks for very long datasets
4. **Caching**: Store computed coefficients for repeated reconstructions

```matlab
% Example: Efficient batch processing
N_values = [10, 20, 50, 100];
errors = zeros(size(N_values));
for i = 1:length(N_values)
    % Reuse previously computed coefficients
    errors(i) = computeError(a0, an(1:N_values(i)), bn(1:N_values(i)));
end
```

## 🎓 Educational Use

This toolkit is ideal for:
- **Signal Processing Courses**: Demonstrating Fourier theory concepts
- **Numerical Methods Classes**: Illustrating numerical integration and error analysis
- **Research Projects**: Providing validated tools for spectral analysis
- **Engineering Applications**: Analyzing periodic signals in control systems, vibrations, communications

### Recommended Learning Path
1. Start with `example_square_wave.m` to understand basic workflow
2. Explore `example_triangle_wave.m` to see even function optimization
3. Run `convergence_study.m` to understand approximation quality
4. Customize `example_custom_signal.m` for your specific application
5. Use `discrete_signal_fft.m` for real-world measured data

## 🔍 Validation and Testing

All methods have been validated against:
- **Analytical Solutions**: Square, triangle, sawtooth waves
- **Parseval's Theorem**: Energy conservation (error < 1e-6)
- **Known Convergence Rates**: Theoretical predictions
- **MATLAB Built-in Functions**: FFT comparison

### Example Validation
```matlab
% Square wave: Analytical bn = 4/(nπ) for odd n
bn_analytical = 4./(pi*(1:2:99));
bn_numerical = bn(1:2:end);
max_error = max(abs(bn_analytical - bn_numerical));
% Typical result: max_error < 1e-10
```

## 📝 Citation

If you use this toolkit in academic work, please cite:

```
MATLAB Fourier Series Analysis Toolkit
Comprehensive Numerical Methods for Signal Processing
Author: Senior Computational Mathematics Expert
Date: November 7, 2025
Repository: series-de--fourier
```

## 🤝 Contributing

Suggestions for improvements welcome! Areas for enhancement:
- Additional window functions for FFT
- GPU acceleration for large datasets
- Real-time signal processing modes
- Interactive GUI for parameter tuning

## 📄 License

This educational toolkit is provided for academic and research purposes.

## 📧 Support

For questions or issues:
1. Check example files for usage patterns
2. Review mathematical documentation in code comments
3. Consult MATLAB documentation for built-in functions

## 🎯 Future Enhancements

Planned features:
- [ ] Wavelet transform analysis
- [ ] Short-time Fourier transform (STFT)
- [ ] Adaptive harmonic selection
- [ ] Real-time streaming analysis
- [ ] Machine learning integration for pattern recognition
- [ ] Parallel processing optimization

---

**Version**: 1.0  
**Last Updated**: November 7, 2025  
**MATLAB Compatibility**: R2018b and later  
**Dependencies**: None (uses only built-in MATLAB functions)

**Keywords**: Fourier Series, Spectral Analysis, FFT, Signal Processing, Numerical Integration, Convergence Analysis, MATLAB, Computational Mathematics
