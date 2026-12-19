# A4 extension: minimum battery level per EV — first results

Status: implemented and run, **not yet in the PDF**.

## What was implemented

Each EV $i$ gets its own minimum battery level $E_i^{\min}$. V2G may never discharge the battery below it:

$$E_{i,t} = E_{i,0} + \tau \sum_{k \le t} F_{i,k}\, x_{i,k} \;\ge\; E_i^{\text{floor}} = \min\big(E_i^{\min},\, E_{i,0}\big) \qquad \forall i,t$$

The $\min(\cdot)$ is needed because many EVs arrive with less energy than their minimum. Without it they would have to be above $E_i^{\min}$ in their first hour, which can be infeasible with $P^{\max}$. With it, an EV that arrives below its minimum can still be discharged, but never below its arrival level. The constraint is linear, so the problem stays a convex QP.

### Code changes

| File | Change |
|---|---|
| `project/G_Main_cvx.m` | new parameter `E_min_range=[0.2 0.5]` (fraction of the 16 kWh battery; `[0 0]` = original model) |
| `project/G_Main_cvx.m` | after loading `EV_info`: `rng(2)` (fixed seed), random `E_min` per EV drawn uniformly from `E_min_range`, `E_floor=min(E_min, E0)` |
| `project/G_Main_cvx.m` | global scheme: right-hand side of the "energy ≥ 0" constraint (`In_b1`) changed to `E0 - E_floor`, i.e. energy ≥ `E_floor` |
| `project/G_Main_cvx.m` | local scheme: `E_floor` is stored as column 9 of `EV_Matrix`, so it is passed to every group via `Current_EV` |
| `project/func_group_cvx.m` | local scheme: `In_b1 = max(current energy - E_floor, 0)` |
| `project/G_Main_cvx.m` | new printouts: number of EVs below their minimum and total discharged energy, per scheme |

The equal allocation scheme is a fixed heuristic, so it was **not** changed. Its schedule is the same in every scenario; only the violation count is reported.

**Reproducibility:** `E_min` uses `rng(2)`. The existing `rng(1)` before the group shuffle is reset afterwards, so the local scheme's group split is the same as in A2/A3. To reproduce a row in the table below, set `E_min_range` and run `G_Main_cvx.m` from the repo root.

## Scenarios

All other parameters at default ($P^{\max} = 5$ kW, 200 V2G EVs, 16 kWh battery, target 90%).

| Scenario | `E_min_range` | mean $E^{\min}$ [kWh] | EVs arriving below $E^{\min}$ | mean $E^{\text{floor}}$ [kWh] |
|---|---|---|---|---|
| S0 (original) | [0 0] | 0 | 0 | 0 |
| S1 | [0.1 0.3] | 3.10 | 51 | 2.66 |
| S2 (default) | [0.2 0.5] | 5.44 | 86 | 4.13 |
| S2g (one global value) | [0.35 0.35] | 5.60 | 89 | 4.31 |
| S3 | [0.4 0.7] | 8.64 | 145 | 5.48 |
| S4 | [0.6 0.9] | 11.84 | 191 | 5.98 |

## Results

### Total cost [C$]

| Scenario | Global | Local | Equal |
|---|---|---|---|
| S0 | 237.26 | 240.60 | 261.88 |
| S1 | 237.26 | 240.23 | 261.88 |
| S2 | 237.27 | 239.50 | 261.88 |
| S2g | 237.28 | 239.53 | 261.88 |
| S3 | 237.65 | 239.25 | 261.88 |
| S4 | 238.08 | 239.45 | 261.88 |

S0 matches the original results (237.26 / 240.60 / 261.88), so the change does not affect the base model.

### Peak load [kW] and highest hourly price [C$/kWh]

Base-load peak: 1505 kW. The price at that peak: 0.1807 C$/kWh.

| Scenario | Peak global | Peak local | Peak equal | Max price global | Max price local |
|---|---|---|---|---|---|
| S0 | 1470 | 1541 | 1595 | 0.1765 | 0.1850 |
| S1 | 1470 | 1540 | 1595 | 0.1765 | 0.1849 |
| S2 | 1470 | 1541 | 1595 | 0.1765 | 0.1850 |
| S2g | 1470 | 1541 | 1595 | 0.1766 | 0.1851 |
| S3 | 1481 | 1544 | 1595 | 0.1778 | 0.1853 |
| S4 | 1486 | 1545 | 1595 | 0.1784 | 0.1855 |

### V2G and constraint check

| Scenario | Discharged global [kWh] | Discharged local [kWh] | EVs below min: global / local / equal |
|---|---|---|---|
| S0 | 644 | 866 | 0 / 0 / 0 |
| S1 | 659 | 808 | 0 / 0 / 19 |
| S2 | 645 | 696 | 0 / 0 / 30 |
| S2g | 637 | 684 | 0 / 0 / 31 |
| S3 | 526 | 556 | 0 / 0 / 39 |
| S4 | 479 | 503 | 0 / 0 / 50 |

## Does the price increase?

**Globally optimal scheme: yes, but only slightly, and only for high minimum levels.**
- Up to a mean minimum of about 5.5 kWh (S1, S2, S2g) the cost and the load profile are practically unchanged (+0.02 C$).
- At S4 the cost rises by 0.82 C$ (+0.35%). The highest hourly price rises from 0.1765 to 0.1784 C$/kWh (+1.1%). The average cost per kWh charged rises from 0.1421 to 0.1426 C$/kWh.
- The clearer effect is on the **peak**. The global scheme reduced the base peak by 35 kW (1505 → 1470). At S4 it only reduces it by 19 kW (→ 1486), so about half the peak shaving is lost. Discharged energy drops from 644 to 479 kWh (−26%).

**Locally optimal scheme: the cost goes *down*** (240.60 → 239.25–239.50). Without the limit, the local scheme discharges much more than the global one (866 vs 644 kWh). Each group plans with a forecast and ignores the other group, so part of that discharging is wasted: energy is sold and then has to be bought back at a similar or higher price. The minimum level limits this over-discharging, and that pays off more than the lost flexibility costs. Its peak still rises slightly (1541 → 1545 kW). This fits the A3 finding that uncoordinated schemes behave differently from the global optimum.

**Equal allocation: unchanged** (it ignores the constraint). The number of EVs it drives below their minimum grows from 19 to 50, which shows the heuristic is not acceptable once users set a minimum level.

## Why the effect is so small

1. **Most V2G energy is charged during the same stay.** The global optimum charges at night and discharges at the daytime/evening plateau (hours 12–23 are flat at 1470 kW in S0). The minimum level only restricts energy the EV *arrived with*. Energy it charged itself can still be sold, down to its floor.
2. **The floor is capped at the arrival energy.** As $E^{\min}$ increases, more EVs arrive below it (191 of 200 in S4). For those EVs the floor is their arrival energy, so the mean floor stops growing at about 6 kWh even when the mean $E^{\min}$ is 11.8 kWh. With this definition, the constraint mainly prevents discharging **below the arrival level**.
3. **Per-EV vs one global value:** S2 (per EV, mean 5.44 kWh) and S2g (everyone 5.6 kWh) give practically the same results (237.27 vs 237.28 C$). The total amount matters, not how it is spread over the EVs, at least at this level.

## Caveats

- **Discharged energy per EV is not unique.** $\beta = 0$ in the code (no battery-degradation cost), so many individual schedules give the same total load and cost. This is why global discharging in S1 (659 kWh) is slightly *higher* than in S0 (644 kWh) while the total load is identical. Cost and total load are reliable; discharged energy per EV should be read as one of several optimal solutions.
- **The definition is lenient.** An EV that arrives at 2 kWh with $E^{\min} = 10$ kWh may charge to 14 kWh and then be discharged back to 2 kWh. A stricter but still linear version: a time-dependent floor $E_{i,t}^{\text{floor}} = \min\big(E_i^{\min},\, E_{i,0} + P^{\max}\tau\,(t - t_i^{\text{arr}})\big)$. The EV must then climb towards $E_i^{\min}$ as fast as the charger allows and can never be drained below it later. This would likely show a larger effect on cost and peak.
- One day, one EV dataset and one random draw of $E^{\min}$ (seed 2).

## Possible next steps

- Try the stricter time-dependent floor above.
- Combine with the feeder limit $z_t \le Z^{\max}$. With less V2G energy available, a $Z^{\max}$ below 1505 kW should become infeasible at some $E^{\min}$ (feasibility map for A5).
- Turn the tables into figures (cost/peak vs mean $E^{\min}$, load profiles for S0 vs S4) for the report.
