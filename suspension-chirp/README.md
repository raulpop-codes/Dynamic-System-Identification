# Active suspension: chirp excitation

[← Back to the project overview](../README.md)

Identifies the same kind of second-order model from a swept sine, using the resonance peak.

## Method

1. **Excitation:** a chirp whose frequency range is calibrated around the cut-off region of the plant.
2. **Static gain:** `K` from the first clear output and input peaks at low frequency.
3. **Resonance:** the gain `M_r` is the ratio of the amplitudes at the peak, and the resonance frequency comes from the local oscillation period.
4. **Parameters:** `ζ = √((1 − √(1 − (K/M_r)²)) / 2)` and `ωn = ω_r / √(1 − 2ζ²)`.

| Chirp experiment | Bode diagram of the identified model |
|---|---|
| ![Chirp input and suspension output](assets/suspension_chirp_signals.png) | ![Bode diagram](assets/suspension_chirp_bode.png) |

## Result

| K | ζ | ωn |
|---|---|---|
| 0.0066 | 0.2008 | 4.5443 rad/s |

The state-space model reaches ε_MPN = 3.20 % against the Butterworth-filtered output and 2.82 % against the moving-average one.

![State-space model validation](assets/suspension_chirp_validation.png)

The transfer-function simulation starts from zero initial conditions, which raises its error to about 14 %.

![Transfer-function model validation](assets/suspension_chirp_validation_tf.png)

## Limitations

The resonance-peak formula assumes the swept sine passes slowly enough through resonance to reach a quasi-steady amplitude; too fast a sweep would underestimate `M_r` and bias `ζ`. The chirp's frequency range was calibrated against the plant's own cut-off to avoid this, and the 3.20 % validation error is the direct check that it worked — not a method-independent proof. That independent check is the [step-response experiment](../suspension-step-regression): a different excitation and a different estimator, on the same physical suspension, landing in the same error range.

## Files

| File | Role |
|---|---|
| `setup_suspensie_activa_chirp.m` | experiment setup, data acquisition and identification |
| `suspensie_activa_chirp.slx` | Simulink process model |

## Run

```matlab
setup_suspensie_activa_chirp
```
