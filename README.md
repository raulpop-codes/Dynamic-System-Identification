<p align="center">
  <img src="assets/banner.svg" alt="System Identification: active suspension and HDD microactuator, from input/output data to validated models" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/MATLAB-0E2A1F?style=for-the-badge">
  <img src="https://img.shields.io/badge/Simulink-0E2A1F?style=for-the-badge">
  <img src="https://img.shields.io/badge/System%20Identification%20Toolbox-0E2A1F?style=for-the-badge">
  <img src="https://img.shields.io/badge/LaTeX-0E2A1F?style=for-the-badge&logo=latex&logoColor=3FB27F">
</p>

Identification of two dynamic plants from input/output data alone: an **active suspension** (second-order, non-parametric methods) and a **piezoelectric HDD microactuator** (parametric models). Each experiment goes through excitation design, pre-processing, estimation and validation on the measured response.

<p align="center">
  <img src="hdd-parametric/assets/hdd_experiment.png" width="700" alt="HDD experiment: trapezoidal command with a superimposed PRBS and the measured head displacement">
</p>

<p align="center"><sub>The HDD experiment: a trapezoidal command with a superimposed PRBS (top) and the measured head displacement (bottom).</sub></p>

---

**Contents** · [Why this exists](#why-this-exists) · [Results](#results) · [Project parts](#project-parts) · [Tech stack](#tech-stack) · [Repository layout](#repository-layout) · [Getting started](#getting-started)

---

## Why this exists

Built alongside a university System Identification course. The plants are Simulink models treated as black boxes: only the recorded input and output are used to find a model, and every model has to be checked against data before it is trusted.

The full write-up, with the theory behind each method, is in [`docs/Documentatie_proiect.pdf`](docs/Documentatie_proiect.pdf) (in Romanian).

## Results

### Active suspension

A standard second-order model `H(s) = K·ωn² / (s² + 2ζ·ωn·s + ωn²)`, identified twice with independent experiments.

| Method | Excitation | ε_MPN (state-space model) |
|---|---|---|
| Linear regression on the damped oscillation | Step | 1.25 % |
| Resonance analysis | Chirp | 3.20 % |

ε_MPN is the norm of the simulation error divided by the norm of the mean-removed output, measured here against the Butterworth-filtered output. The chirp experiment gave K = 0.0066, ζ = 0.2008, ωn = 4.5443 rad/s.

### HDD microactuator

Models estimated on one data window and validated on a second one (767 samples each, 120 µs sampling after decimation).

| Model | FIT (simulation) | Parameters | Residual autocorrelation | Input cross-correlation |
|---|---|---|---|---|
| **ARMAX [8 6 8 1]** | **82.87 %** | 22 | pass | pass |
| Box–Jenkins [5 2 6 9 1] | 82.18 % | 22 | fail | pass |
| FIR, n_B = 363 | 80.33 % | 365 | fail | pass (borderline) |
| State space, order 8 | 82.26 % | 89 | fail | borderline |

ARMAX was selected. Its poles show the three resonance modes of the actuator:

| Mode | Natural frequency | Damping ratio |
|---|---|---|
| 1 | 303.5 Hz | 0.050 |
| 2 | 630.8 Hz | 0.035 |
| 3 | 1516 Hz | 0.031 |

Residual tests use the 99 % confidence band drawn by MATLAB's `resid`.

## Project parts

Each part has its own folder with its scripts, its Simulink model and a more detailed README.

### 1. Active suspension: step response and linear regression

The peaks of the damped oscillation decay exponentially, so a line fitted to their logarithm gives `−ζ·ωn`, and the oscillation period gives the damped frequency.

![State-space model against the measured step response](suspension-step-regression/assets/suspension_step_validation.png)

**[Method, figures and files →](suspension-step-regression)**

### 2. Active suspension: chirp excitation

A swept sine exposes the resonance, and its gain and frequency give `ζ` and `ωn`.

| Chirp experiment | Bode diagram of the identified model |
|---|---|
| ![Chirp input and suspension output](suspension-chirp/assets/suspension_chirp_signals.png) | ![Bode diagram](suspension-chirp/assets/suspension_chirp_bode.png) |

**[Method, figures and files →](suspension-chirp)**

### 3. HDD microactuator: parametric identification

A step experiment calibrates the PRBS, then four model structures are estimated and compared on validation data. Identification uses the lower operating level only: the first attempts, on the upper level, stayed below 70 % FIT, most likely because of the actuator's stiffness nonlinearity.

| ARMAX vs. validation data | ARMAX residual analysis |
|---|---|
| ![ARMAX comparison](hdd-parametric/assets/hdd_armax_compare.png) | ![ARMAX residuals](hdd-parametric/assets/hdd_armax_residuals.png) |

**[All four models, data preparation and files →](hdd-parametric)**

## Tech stack

| Layer | Technology |
|---|---|
| Simulation | MATLAB, Simulink |
| Identification | System Identification Toolbox (`armax`, `bj`, `impulseest`, `ssest`) |
| Signal processing | Signal Processing Toolbox (`butter`, `filtfilt`) |
| Model analysis | Control System Toolbox (`tf`, `ss`, `lsim`, `bode`) |
| Documentation | LaTeX |

## Repository layout

```
System-Identification-MATLAB
├── suspension-step-regression/   # part 1: script, model, README, assets/
├── suspension-chirp/             # part 2: script, model, README, assets/
├── hdd-parametric/               # part 3: scripts, signal generator, model, README, assets/
├── docs/                         # project documentation (PDF, Romanian)
└── assets/                       # banner
```

## Getting started

### Prerequisites

- MATLAB with Simulink (the models are saved in R2022b format)
- Control System, Signal Processing and System Identification toolboxes

### Run

Set the current folder to one of the three parts and run its script. Each script simulates the experiment, then identifies the model.

```matlab
cd suspension-chirp
setup_suspensie_activa_chirp
```

The sample indices in the scripts were picked from the plots of this specific data set, so a different plant configuration needs new indices.

## Credits

The process models and the setup templates come from the university course and are shared with the instructor's permission. The identification work, analysis and documentation are by Raul Pop.

## Status

A personal write-up of a university System Identification project. Feedback and suggestions are welcome.

---

<p align="center">
  <a href="https://github.com/raulpop-codes"><img src="https://img.shields.io/badge/More%20of%20my%20work-0E2A1F?style=for-the-badge&logo=github&logoColor=3FB27F"></a>
</p>
