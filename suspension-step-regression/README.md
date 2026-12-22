# Active suspension: step response and linear regression

[← Back to the project overview](../README.md)

Finds `K`, `ζ` and `ωn` of a second-order model from a single step experiment.

## Method

1. **Static gain:** `K = (y_st − y_0) / (u_st − u_0)`, from averages taken before and after the step.
2. **Decay rate:** the peaks of `|y(t) − y_st|` decay exponentially. A straight line fitted by least squares to the logarithm of five of them has slope `α = −ζ·ωn`.
3. **Damped frequency:** `ω_d = 2π / T_osc`, from the oscillation period.
4. **Parameters:** `ζ = −α / √(α² + ω_d²)` and `ωn = −α / ζ`.

The model is then simulated both as a transfer function and in state space.

![Step input and suspension output](assets/suspension_step_signals.png)

| Damped oscillation | Regression line |
|---|---|
| ![Absolute deviation from steady state](assets/suspension_damped_oscillation.png) | ![Line fitted to the logarithm of the peaks](assets/suspension_regression_line.png) |

## Result

The state-space model reaches ε_MPN = 1.25 % against the Butterworth-filtered output.

![State-space model validation](assets/suspension_step_validation.png)

The transfer-function simulation has the same parameters but a much larger error (about 40 %), because `lsim` starts it from zero initial conditions.

![Transfer-function model validation](assets/suspension_step_validation_tf.png)

## Limitations

The regression line is fit to only five peaks: enough to constrain a straight line, but each one is a single noisy sample of a continuous decay, so the slope — and with it `ζ·ωn` — is more sensitive to which peaks are picked than a method using the full time series would be. The [chirp experiment](../suspension-chirp) estimates the same model from a completely different signal and method, and both converge to validation errors under the same 10 % threshold, which is the actual check on this method, not the single ε_MPN number above.

## Files

| File | Role |
|---|---|
| `POP_Raul_setup_suspensie_activa_regresie.m` | experiment setup, data acquisition and identification |
| `POP_Raul_suspensie_activa_regresie.slx` | Simulink process model |

## Run

```matlab
POP_Raul_setup_suspensie_activa_regresie
```
