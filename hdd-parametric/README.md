# HDD microactuator: parametric identification

[← Back to the project overview](../README.md)

Models a piezoelectric hard-disk microactuator: the input is the PZT command in volts, the output is the head displacement in nanometres.

## Excitation design

A step experiment gives the transient time (50.8 ms), rise time (0.67 ms) and settling time (34.7 ms). These set the PRBS: `N = 7` bits and clock divider `p = 38`, which gives a 48.3 ms period. The PRBS (±0.3 V) is added on the flat parts of a trapezoidal command.

![Identification experiment on the HDD microactuator](assets/hdd_experiment.png)

![Step response](assets/hdd_step_response.png)

## Data preparation

The lower flat part is split into two equal windows, one for identification and one for validation. Signals are low-pass filtered (4th-order Butterworth, 2 kHz, zero phase), decimated by 12 to a 120 µs sampling period, mean-removed and scaled from nm to µm.

![Identification and validation data](assets/hdd_data_windows.png)

## Models

| Model | Data used | FIT (simulation) | Parameters | Autocorrelation | Cross-correlation |
|---|---|---|---|---|---|
| **ARMAX [8 6 8 1]** | unfiltered | **82.87 %** | 22 | pass | pass |
| Box–Jenkins [5 2 6 9 1] | filtered | 82.18 % | 22 | fail | pass |
| FIR, n_B = 363 | filtered | 80.33 % | 365 | fail | pass (borderline) |
| State space, order 8 | unfiltered | 82.26 % | 89 | fail | borderline |

FIT values above are all computed the same way, by simulation on the unfiltered validation data. The figure titles show different values because `compare` also estimates the initial state.

| Model | Output comparison | Residual analysis |
|---|---|---|
| ARMAX | ![](assets/hdd_armax_compare.png) | ![](assets/hdd_armax_residuals.png) |
| Box–Jenkins | ![](assets/hdd_bj_compare.png) | ![](assets/hdd_bj_residuals.png) |
| FIR | ![](assets/hdd_fir_compare.png) | ![](assets/hdd_fir_residuals.png) |
| State space | ![](assets/hdd_ss_compare.png) | ![](assets/hdd_ss_residuals.png) |

## Model interpretation

The four structures are compared on more than FIT, because FIT alone can't distinguish a correct model from an overfit one.

**The three resonance modes agree across every structure**, despite very different assumptions and parameter counts:

| Mode | ARMAX | Box–Jenkins | State space (continuous) |
|---|---|---|---|
| 1 | 303.5 Hz, ζ = 0.050 | 303.2 Hz, ζ = 0.051 | 303.0 Hz, ζ = 0.051 |
| 2 | 630.8 Hz, ζ = 0.035 | 630.0 Hz, ζ = 0.033 | 630.0 Hz, ζ = 0.035 |
| 3 | 1516 Hz, ζ = 0.031 | 1516.2 Hz, ζ = 0.030 | 1515.6 Hz, ζ = 0.033 |

Three unrelated estimators landing within a percent of each other on frequency and damping is the actual evidence that these modes are physical, not an artifact of the structure chosen.

**The static gain also agrees**, across all four models and against a rough experimental sanity check (≈165 nm over 1.5 V between the two operating levels, ≈110 nm/V):

| Model | K [nm/V] |
|---|---|
| ARMAX | 115.42 |
| Box–Jenkins | 115.24 |
| FIR | 120.60 |
| State space | 112.92 |

**Not every pole is physical, and the state-space model doesn't hide it.** Its 8th order extracts the three expected resonances plus a fourth pole pair at ≈3.16 kHz with no physical counterpart — nearly cancelled by a zero pair at almost the same frequency, contributing little to the response. ARMAX, at order 8 but only 22 free parameters against the state-space model's 89, doesn't produce this spurious pair, which is part of why it was preferred even though its FIT is only marginally the best.

**FIR is the structure-free check.** It assumes nothing about model order, so its agreement with the other three on FIT (80.33 %, within 2.5 points) is independent evidence that 82–83 % is close to the ceiling for this data, not a number produced by a lucky choice of ARMAX orders.

## Files

| File | Role |
|---|---|
| `setup_hdd_microactuator_step.m` | step experiment and timing measurements |
| `setup_hdd_microactuator_spab.m` | PRBS experiment, pre-processing and the four models |
| `generate_input_signal.m` | builds the trapezoid plus PRBS command |
| `hdd_microactuator_id.slx` | Simulink process model |

## Run

```matlab
setup_hdd_microactuator_step   % calibration
setup_hdd_microactuator_spab   % identification
```
