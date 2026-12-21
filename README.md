# Advanced Optimization (T610036101) — EV charging project

Project for Advanced Optimization (T610036101), Faculty of Engineering, University of Southern Denmark.

Reproduction, sensitivity analysis and extension of

> Y. He, B. Venkatesh and L. Guan, "Optimal scheduling for charging and discharging of electric vehicles," *IEEE Transactions on Smart Grid*, vol. 3, no. 3, pp. 1095–1105, 2012.

The extension adds a time-of-use (TOU) electricity price and a per-vehicle minimum battery level to the locally optimal scheme.

## Repository layout

| Path | Content |
| --- | --- |
| `project/G_Main_cvx.m` | course code: global, local and equal allocation schemes (reproduction, Chapter 2; sensitivity, Chapter 3) |
| `project/func_group_cvx.m` | local problem of one group, extended with optional price and floor arguments |
| `project/shuffle.m` | random grouping of the EVs |
| `project/run_extensions.m` | runs all extension scenarios; the extension solvers are local functions at the bottom of the file |
| `project/make_outputs.m` | writes all figures and LaTeX tables of the report |
| `data/EV_info.txt` | arrival, departure and initial energy of the 200 EVs |
| `reproduce/results.mat` | workspace of `G_Main_cvx.m` (reproduction results) |
| `reproduce/extension_results.mat` | results of all extension scenarios |
| `reproduce/extension_summary.csv` | one-line summary per extension scenario |
| `paper_review/` | LaTeX source of the report (`main.tex`), figures, tables and `refs.bib` |
| `course_material/` | project description and reference paper |

## Requirements

- MATLAB (tested with R2026a)
- [CVX 2.2](http://cvxr.com/cvx) with the SDPT3 solver (the default)
- a LaTeX distribution with `latexmk` (only to rebuild the report)

CVX 2.2 needs a Java runtime, which recent MATLAB versions no longer ship. If `cvx_setup` fails, install a JDK (we used OpenJDK 17), point MATLAB to it with `jenv` and wrap the Java calls in `cvx_version.m` in `try/catch`.

## Reproducing the results

Run all commands from the **repository root** in MATLAB. `G_Main_cvx.m` and `run_extensions.m` locate `data/` and `reproduce/` relative to the current folder.

### 0. Setup

```matlab
addpath(genpath('/path/to/cvx'));
cvx_setup;
addpath('project');
```

### 1. Reproduction (Chapter 2)

```matlab
G_Main_cvx;
save('reproduce/results.mat');
```

This solves the global problem and the 2 × 24 local problems and prints the total costs (global 237.26, local 240.60, equal allocation 261.88 C$). The grouping uses `rng(1)`, so the local cost is reproducible. `save` stores the workspace that `make_outputs.m` uses for the reproduction figures.

### 2. Sensitivity study (Chapter 3)

The maximum charging power is set on the line `P_max=5; % in KW` in `project/G_Main_cvx.m`. For each value used in the report (3, 3.7, 5, 7.4, 11 and 22 kW), change that line, run `G_Main_cvx` and note the three total costs and peak loads. These numbers are entered in the `make_sensitivity_figures` section of `make_outputs.m`. Set `P_max` back to 5 afterwards.

The price-scaling results need no extra runs: scaling all prices by α only scales the objective, so the table and figure are computed from the default costs.

### 3. Extensions (Chapters 4–5)

```matlab
run_extensions;
```

This solves all scenarios (original, TOU and RTP price; minimum levels M0–M4; strict and soft floor) for the global, local and equal allocation schemes, and writes `reproduce/extension_results.mat` and `reproduce/extension_summary.csv`. The minimum levels use `rng(2)`. This step takes the longest.

### 4. Figures and tables

```matlab
make_outputs;
```

This writes all figures to `paper_review/figures/` and all tables to `paper_review/tables/`. It can be run from any folder. If `reproduce/results.mat` is missing, the reproduction and sensitivity figures are skipped with a warning.

### 5. Report

```sh
cd paper_review
latexmk -pdf main.tex
```

## Notes

- The report evaluates the extensions for the locally optimal scheme only. `run_extensions.m` also computes the global and equal allocation schemes and an RTP tariff; these appear in the `ext_*`, `noglobal_*` and extension tables, which the report does not use.
- `G_Main_cvx.m` is the course code with three small changes: the path of `EV_info.txt`, the `legend` syntax for recent MATLAB versions, and the fixed seed `rng(1)`. None of them changes the optimization problems.
