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
