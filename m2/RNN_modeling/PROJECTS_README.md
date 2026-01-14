# RNN Modeling Project

Biophysically-detailed spiking network simulator for Hebbian assembly bistability research.

## Structure

```
RNN_modeling/
├── scripts/                      # All MATLAB code
│   ├── RNN_PARAMETERS.m          # Network setup (N, E/I split, biophysics)
│   ├── RNN_INITIALIZATION.m      # Allocate arrays, build connectivity
│   ├── RNN_SIMULATION.m          # Time-step solver (1ms resolution)
│   ├── RNN_ANALYSIS.m            # Firing rates, CV, synchrony
│   ├── RNN_GRAPHIC_PARAMETERS.m  # Plot config
│   ├── RNN_GRAPHICS.m            # Standard plots
│   │
│   ├── SPONT_HA_PARAMETERS.m     # Hebbian assembly config
│   ├── SPONT_HA_APPLY.m          # Scale intra-assembly weights
│   │
│   ├── BIS_BATCH.m               # Parameter sweep runner
│   ├── BIS_ONE_SHOT.m            # Single simulation test
│   ├── BIS_HA_SIM.m              # ON/OFF pulse protocol
│   ├── BIS_HA_ANALYSIS.m         # Extract phase-specific frequencies
│   ├── BIS_HA_LOGGING.m          # CSV output
│   ├── BIS_PLOT_RESULTS.m        # Heatmap generator
│   ├── BIS_PLOT_REGIME_MAPS.m    # Regime classification plots
│   ├── BIS_TEST_BISTABLE.m       # Validate bistable conditions
│   │
│   ├── RNN_ONE_SHOT.m            # Basic runner
│   ├── RNN_COMPARE.m             # Compare two runs
│   ├── RNN_DISPLAY.m             # Console display
│   ├── RNN_OPEN_SAVED.m          # Load .mat results
│   │
│   ├── VERIFY_OPTIMIZATION.m     # Correctness check
│   ├── VERIFY_ROLLING_BUFFER.m   # Memory optimization validation
│   ├── QUICK_START_OPTIMIZATION.m
│   └── BENCHMARK_ROLLING_BUFFER.m
│
├── notebooks/
│   └── BIS_PLOT_REGIME_MAPS.ipynb  # Python plotting alternative
│
├── results/                      # CSV outputs
│   └── *.csv
│
└── latex/                        # Documentation
    ├── RNN_methods.tex
    ├── RNN_Results.tex
    ├── HA_Bistability_Report.tex
    └── figs/
```

## Usage

### Quick Test

```matlab
cd RNN_modeling/scripts
BIS_ONE_SHOT
```

### Parameter Sweep

```matlab
BIS_BATCH      % Runs grid over assembly size and connectivity
```

### Linux/macOS Headless

```bash
cd RNN_modeling/scripts
matlab -batch "BIS_BATCH"
```

### Spontaneous Activity Only

Set `spontOnly = true` in `BIS_ONE_SHOT.m` or `BIS_BATCH.m` before running. Skips pulses and computes baseline metrics only.

### Baseline Mode (No Optimization)

Edit script and set:
```matlab
use_rolling_buffer = false;
use_single_precision = false;
```

Verification scripts:
```matlab
VERIFY_ROLLING_BUFFER
VERIFY_OPTIMIZATION
```

## What Each Script Does

### Bistability Protocol Scripts

| Script | Purpose | Input | Output |
|--------|---------|-------|--------|
| **BIS_BATCH** | Sweep over assembly size (`n_hA`) and connectivity scaling (`w_hA`); 1200ms protocol with ON/OFF pulses (or spontaneous-only if `spontOnly=true`) | `[1, ..., 1000]` neuron counts, `[0, 1, 2, 3, 4, 5]` scaling factors | `results/results_HA_bistability.csv` with spontaneous, persistent, recovery, and bistability detection metrics |
| **BIS_ONE_SHOT** | Single parameter set for rapid testing (bistability or spontaneous-only) | Hardcoded: `I_FF=1.1`, `rho_EI=5.0`, `n_hA=100`, `w_hA=4` | Console output + CSV append + time-series plots |
| **BIS_PLOT_RESULTS** | Read `results_HA_bistability.csv`; generate heatmaps | CSV file in `results/` | Figures: `f_spont`, `f_persistent`, bistability binary map |
| *Script Reference

**Bistability Protocol**
- `BIS_BATCH` — Sweep n_hA × w_hA grid (1200ms protocol)
- `BIS_ONE_SHOT` — Single run with fixed parameters
- `BIS_HA_SIM` — Pulse timing (ON at 500ms, OFF at 1000ms)
- `BIS_HA_ANALYSIS` — Extract phase frequencies
- `BIS_HA_LOGGING` — Append to CSV
- `BIS_PLOT_RESULTS` — Heatmaps from CSV
- `BIS_PLOT_REGIME_MAPS` — Regime classification
- `BIS_TEST_BISTABLE` — Validate detected bistable conditions

**Verification**
- `VERIFY_ROLLING_BUFFER` — Correctness check (optimized vs baseline)
- `VERIFY_OPTIMIZATION` — Quick optimization test
- `BENCHMARK_ROLLING_BUFFER` — Memory/speed measurements

### Detection Criteria
Metrics

**Frequency Extraction**
- `f_spont` — 250-500ms (baseline)
- `f_persistent` — 825-875ms (after ON pulse)
- `f_post_OFF` — 1425-1475ms (after OFF pulse)
- `f_rest` — Non-assembly excitatory neurons during baseline

**Detection Criteria**
- Spontaneous: `f_spont < f_rest + 2.5 Hz`
- Persistent: `f_persistent > f_spont + 5 Hz`
- Recovery: `|f_post_OFF - f_spont| ≤ 2.5 Hz`
- Saturated: `f_persistent > 100 Hz`

**spontOnly Mode**
Default: single precision + rolling buffer (2 timesteps).

RAM savings: ~50-80% depending on network size.

Disable:
```matlab
use_single_precision = false;
use_rolling_buffer = false;
```