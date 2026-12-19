# A4/A5 extension: time-varying prices and minimum battery level

Status: implemented, solved and included in the final report
(`paper_review/main.pdf`, Chapter 4--5 and Appendix A).

## Model

* Time-varying price: `p_t(z_t) = k_0 + k_1 z_t + delta_t`, with zero-mean
  TOU and RTP-like profiles. `delta_t = 0` recovers the original model.
* Minimum battery level: each EV has `E_min(m)`. The strict floor is
  `phi(m,t) = min(E_min(m), E_m^0 + P_max*max(0,t-arrival_m))`, so a V2G EV
  never discharges below the minimum once reached and an EV may arrive below
  it (it must then charge up before discharging). The soft reference floor is
  `min(E_min(m), E_m^0)`.

## Code

* `project/solve_global_cvx.m`, `project/solve_local_cvx.m`
* `project/func_group_cvx.m` (extended, backward compatible)
* `project/equal_allocation.m`, `project/floor_matrix.m`,
  `project/evaluate_schedule.m`, `project/case_data.m`
* `project/run_extensions.m` -> `reproduce/extension_results.mat`,
  `reproduce/extension_summary.csv`
* `project/make_extension_figures.m`, `project/make_extension_tables.m`

## Key results

* Baseline M0/original reproduces A2: 237.26 / 240.60 / 261.88 C$ for
  global / local / equal.
* TOU global: `J_pi = 147.28`, `J_0 = 251.52` C$, peak 1644.3 kW.
* RTP global: `J_pi = 130.42`, `J_0 = 273.07` C$, peak 1748.5 kW.
* RTP local: `J_0 = 305.96` C$, peak 1937.0 kW.
* Strict minimum M4 (original price): global 242.08 C$, peak 1514.7 kW
  (above the 1505 kW base peak), discharged energy 371.5 kWh.
* Soft M4: global 237.94 C$, peak 1484.8 kW; the strict floor is much more
  restrictive when most EVs arrive below their minimum.

All optimisation runs are convex QPs solved with CVX 2.2/SDPT3 4.0; the
global and local schemes have zero strict-floor violations in every scenario.
