# MATLAB Fourier Series Toolkit - Quick Reference Guide

## 📚 File Overview

| File | Purpose | Use When |
|------|---------|----------|
| `FourierSeriesAnalyzer.m` | Core analysis engine | All Fourier analysis tasks |
| `FourierVisualization.m` | Plotting toolkit | Creating visualizations |
| `FourierUtilities.m` | Helper functions | Advanced operations |
| `quick_start_guide.m` | Interactive tutorial | First time use |
| `test_suite.m` | Validation tests | Verifying installation |
| `example_square_wave.m` | Square wave demo | Learning discontinuous signals |
| `example_triangle_wave.m` | Triangle wave demo | Even function analysis |
| `example_sawtooth_wave.m` | Sawtooth demo | Odd function analysis |
| `example_custom_signal.m` | Template | Analyzing your own signals |
| `convergence_study.m` | Convergence comparison | Understanding approximation quality |
| `discrete_signal_fft.m` | FFT for data | Analyzing measured signals |

## 🚀 Quick Start Commands

### Basic Workflow
```matlab
% 1. Define signal
signal = @(t) sign(sin(t));  % Square wave example
period = 2*pi;

% 2. Create analyzer
analyzer = FourierSeriesAnalyzer(signal, period, 50);

% 3. Compute coefficients
[a0, an, bn] = analyzer.computeTrigCoefficients();

% 4. Reconstruct and visualize
t = analyzer.time_vector;
approx = analyzer.reconstructSignal(a0, an, bn, t);
FourierVisualization.plotTimeComparison(t, signal(t), approx, 50, 'My Signal');
```

## 📊 Common Tasks

### Analyze a Periodic Signal
```matlab
run('example_custom_signal.m')
% Then follow the prompts
```

### Run FFT on Measured Data
```matlab
% Edit discrete_signal_fft.m - Replace sample data with yours:
% signal = your_data;
% t = your_time_vector;
% Fs = your_sampling_frequency;
run('discrete_signal_fft.m')
```

### Compare Convergence Rates
```matlab
run('convergence_study.m')
```

### Interactive Tutorial
```matlab
run('quick_start_guide.m')
```

### Validate Installation
```matlab
run('test_suite.m')
```

## 🔧 Key Methods Reference

### FourierSeriesAnalyzer

| Method | Syntax | Returns |
|--------|--------|---------|
| Compute coefficients | `[a0, an, bn] = obj.computeTrigCoefficients()` | DC, cosine, sine coefficients |
| Complex coefficients | `[cn, freq] = obj.computeComplexCoefficients()` | Complex coefficients, frequencies |
| Reconstruct signal | `sig = obj.reconstructSignal(a0, an, bn, t)` | Reconstructed signal |
| Compute error | `[L2, Linf, rel] = obj.computeError(a0, an, bn)` | Error metrics |
| Spectrum | `[mag, phase, freq] = obj.computeSpectrum(an, bn)` | Magnitude, phase, frequency |
| FFT | `[mag, phase, freq] = obj.performFFT()` | FFT spectrum |
| Parseval | `ratio = obj.verifyParseval(a0, an, bn)` | Energy ratio |
| Symmetry | `obj.checkSymmetry()` | Console output |

### FourierVisualization

| Method | Syntax | Purpose |
|--------|--------|---------|
| Time comparison | `plotTimeComparison(t, orig, approx, N, name)` | Original vs approximation |
| Frequency spectrum | `plotFrequencySpectrum(freq, mag, phase, name)` | Magnitude & phase |
| FFT spectrum | `plotFFTSpectrum(freq, mag, name, maxF)` | FFT visualization |
| Convergence | `plotConvergenceAnalysis(Nvals, L2, Linf, name)` | Error vs harmonics |
| 3D view | `plot3DSpectrum(t, sig, freq, mag, name)` | 3D visualization |
| Coefficient decay | `plotCoefficientDecay(an, bn, name)` | Harmonic decay |
| Gibbs phenomenon | `plotGibbsPhenomenon(obj, a0, an, bn, disc)` | Discontinuity analysis |
| Animation | `animateSeriesReconstruction(obj, a0, an, bn, name)` | Progressive summation |

### FourierUtilities

| Method | Syntax | Purpose |
|--------|--------|---------|
| Detect period | `[T, conf] = detectPeriod(t, signal)` | Auto-detect period |
| Decompose | `[dc, fund, harm] = decomposeSignal(t, sig, T, N)` | Signal components |
| Filter | `filtered = frequencyFilter(t, sig, T, type, cutoff)` | Frequency filtering |
| SNR | `snr_db = calculateSNR(signal, noise)` | Signal-to-noise ratio |
| THD | `thd = calculateTHD(fund_mag, harm_mags)` | Total harmonic distortion |
| Export | `exportToCSV(file, freq, mag, phase)` | Export to CSV |
| Find optimal N | `N = findOptimalHarmonics(obj, a0, an, bn, target, type)` | Minimum harmonics |
| Compare | `compareWithAnalytical(num, anal, name)` | Validation plot |

## 📐 Mathematical Formulas

### Trigonometric Form
```
f(t) = a₀/2 + Σ[aₙcos(nω₀t) + bₙsin(nω₀t)]

a₀ = (2/T)∫₀ᵀ f(t)dt
aₙ = (2/T)∫₀ᵀ f(t)cos(nω₀t)dt
bₙ = (2/T)∫₀ᵀ f(t)sin(nω₀t)dt
```

### Complex Form
```
f(t) = Σ cₙ exp(jnω₀t)
cₙ = (1/T)∫₀ᵀ f(t)exp(-jnω₀t)dt
```

### Error Metrics
```
L² Error:  ||e||₂ = √(∫|f(t) - fₙ(t)|²dt)
L∞ Error:  ||e||∞ = max|f(t) - fₙ(t)|
Relative:  (||e||₂ / ||f||₂) × 100%
```

## 🎯 Signal Type Guide

| Signal Type | Symmetry | Coefficients | Convergence Rate |
|-------------|----------|--------------|------------------|
| Square wave | Odd | a₀=0, aₙ=0, bₙ=4/(nπ) odd | O(1/n) |
| Sawtooth | None | bₙ=-2/(nπ) | O(1/n) |
| Triangle | Even | a₀=0, aₙ=8/(n²π²) odd, bₙ=0 | O(1/n²) |
| Half-rect sine | None | Mixed | O(1/n) |
| Full-rect sine | Even | aₙ only | O(1/n²) |
| Smooth (C∞) | Varies | Decays fast | Exponential |

## ⚙️ Parameter Guidelines

### Sampling Rate
- Minimum: 100 points/period
- Recommended: 1000-2000 points/period
- High accuracy: 5000+ points/period

### Number of Harmonics
- Discontinuous signals: 50-100
- Continuous signals: 20-50
- Smooth signals: 10-30

### Integration Tolerance
- Default: `RelTol=1e-10, AbsTol=1e-12`
- High accuracy: `RelTol=1e-12, AbsTol=1e-14`
- Fast computation: `RelTol=1e-8, AbsTol=1e-10`

## 🐛 Troubleshooting

### Problem: Coefficients seem incorrect
**Solution:** 
- Check signal period is correct
- Increase sampling rate
- Verify signal is truly periodic

### Problem: Poor reconstruction
**Solution:**
- Increase number of harmonics
- Check for Gibbs phenomenon (discontinuities)
- Verify Parseval's theorem

### Problem: Slow computation
**Solution:**
- Reduce number of harmonics
- Decrease sampling rate (if acceptable)
- Use FFT for discrete data instead

### Problem: FFT noise floor
**Solution:**
- Apply windowing (Hann, Hamming)
- Increase signal duration
- Average multiple FFT windows

## 💡 Tips & Best Practices

1. **Always start with symmetry check** - Can halve computation time
2. **Verify with Parseval's theorem** - Confirms accuracy
3. **Use convergence studies** - Determine optimal harmonic count
4. **Plot coefficient decay** - Understand signal smoothness
5. **Compare with analytical solutions** - When available
6. **Export results to CSV** - For external analysis
7. **Save workspace** - `save('results.mat')` before closing
8. **Use descriptive signal names** - For clear visualization titles

## 📈 Performance Optimization

```matlab
% For large studies - preallocate
N_values = 10:10:100;
errors = zeros(size(N_values));

% Reuse computed coefficients
[a0, an, bn] = analyzer.computeTrigCoefficients();
for i = 1:length(N_values)
    % Use subset of precomputed coefficients
    errors(i) = computeError(a0, an(1:N_values(i)), bn(1:N_values(i)));
end
```

## 🎓 Learning Path

1. **Start:** `test_suite.m` - Verify everything works
2. **Tutorial:** `quick_start_guide.m` - Interactive learning
3. **Examples:** Run `example_square_wave.m` etc.
4. **Custom:** Modify `example_custom_signal.m`
5. **Advanced:** `convergence_study.m` and utilities

## 📞 Support & Documentation

- **Full documentation:** See `README.md`
- **Code comments:** All methods heavily documented
- **MATLAB help:** `help FourierSeriesAnalyzer`
- **Method help:** `help FourierSeriesAnalyzer.computeTrigCoefficients`

## 🔗 Integration Examples

### With Your Data
```matlab
% Load your data
load('my_signal_data.mat');  % Assumes variables: time, signal

% Detect period
[period, conf] = FourierUtilities.detectPeriod(time, signal);

% Create analyzer using interpolation
sig_func = @(t) interp1(time, signal, mod(t, period), 'linear', 'extrap');
analyzer = FourierSeriesAnalyzer(sig_func, period, 50, length(time));

% Continue analysis...
```

### Export for Python/R
```matlab
[a0, an, bn] = analyzer.computeTrigCoefficients();
[mag, phase, freq] = analyzer.computeSpectrum(an, bn);

% Export
FourierUtilities.exportToCSV('spectrum.csv', freq, mag, phase);
% Now readable by pandas, numpy, etc.
```

## ⚡ Keyboard Shortcuts

When using interactive guide (`quick_start_guide.m`):
- Press `0` to exit
- Press `6` for help
- Follow numeric menu options

---

**Version:** 1.0  
**Last Updated:** November 7, 2025  
**Compatibility:** MATLAB R2018b+

**Quick Test:** `run('test_suite.m')`  
**Get Started:** `run('quick_start_guide.m')`
