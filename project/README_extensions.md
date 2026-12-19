# Extension: time-varying prices and per-vehicle minimum battery level

This folder contains the original reproduction code (`G_Main_cvx.m`,
`func_group_cvx.m`, `shuffle.m`) and the extension code used in the report.

## Model

Original marginal price:

    p_t(z_t) = k_0 + k_1 z_t

Time-varying price:

    p_t(z_t) = k_0 + k_1 z_t + delta_t

The objective is

    J_delta = sum_t [ (k_0 + delta_t)(z_t - L_t^bF)
                      + k_1/2 (z_t^2 - (L_t^bF)^2) ]
              + beta sum_{m,t} x_{mt}^2 f_{mt}.

The original model is recovered with `delta_t = 0`.

Per-vehicle minimum `E_min(m)`. The strict floor is

    phi_{m,t} = min( E_min(m),
                     E_m^0 + P_max * max(0, t - arrival_m) )

and the constraint is

    E_m^0 + sum_{s<=t} F_{m,s} x_{m,s} >= phi_{m,t}.

An EV may arrive below `E_min`; it then has to charge at the maximum rate
until the minimum is reached and cannot discharge before that. A charging-only
EV is never discharged and may simply charge above its minimum.

## Files

| File | Purpose |
| --- | --- |
| `G_Main_cvx.m` | original reproduction, unchanged |
| `func_group_cvx.m` | local group problem, extended with optional price and floor arguments |
| `solve_global_cvx.m` | global QP with price vector and floor |
| `solve_local_cvx.m` | sliding-window local scheme with price and floor |
| `equal_allocation.m` | equal-allocation heuristic, generalised to the price |
| `floor_matrix.m` | lower energy bound for none/soft/strict floor |
| `evaluate_schedule.m` | J0, Jpi, peak, std, discharged energy, violations |
| `case_data.m` | base-load and forecast data |
| `run_extensions.m` | runs all scenarios and writes `reproduce/extension_results.mat` |
| `make_extension_figures.m` | writes the report figures |
| `make_extension_tables.m` | writes the LaTeX tables |

## Run

From the repository root:

```matlab
addpath(genpath('/path/to/cvx')); addpath('project');
cvx_setup;
run_extensions;
make_extension_figures;
make_extension_tables;
```

Then compile `paper_review/main.tex` with `latexmk -pdf`.

The local scheme uses `rng(1)` for the group shuffle (same as the
reproduction) and `rng(2)` for the minimum-level draw. All optimisation
problems are convex QPs; CVX 2.2 with SDPT3 4.0 returns `Solved` for all runs.
