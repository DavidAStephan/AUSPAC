# Historical shock decomposition, 2019Q1–2026Q2 (PREREG §13; R0, record launch)

Written by `tools/decomp.py` from `decomp_vS.csv` (`tools/hist_decomp.m`); nothing typed. Contributions are in the variable's units (pp of year-ended growth/inflation; pp of the unemployment rate) and are deviations from the NO-RESIDUAL path (initial conditions at 2018Q4 and every non-residual exogenous driver at its data path). Groups: `P3_GROUPS.txt`.


## CPI_YE

All-on reproduces the data to 1.7e-07; Shapley efficiency error 2.7e-15; max |interaction remainder| 0.777.

| period | data | no-residual path | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +1.61 | +6.37 | -0.25 | -4.90 | +0.31 | +0.14 | -0.05 | -0.01 | +0.00 | -0.01 |
| 2020–21 | +1.86 | +7.95 | -2.29 | -4.84 | -0.22 | +0.43 | +0.40 | +0.33 | +0.09 | -0.05 |
| 2022–23 | +6.10 | +1.19 | -0.08 | +4.00 | -0.50 | +0.54 | +0.62 | +0.35 | -0.02 | -0.44 |
| 2024–26Q2 | +3.21 | +1.98 | +1.60 | +1.49 | +0.56 | -0.64 | -1.16 | -0.35 | -0.27 | +0.37 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.

## GDP_YE

All-on reproduces the data to 3.6e-08; Shapley efficiency error 1.8e-15; max |interaction remainder| 2.840.

| period | data | no-residual path | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +1.98 | +3.48 | -2.14 | -0.21 | +0.36 | +0.04 | +0.14 | +0.29 | +0.01 | -0.05 |
| 2020–21 | +1.70 | +0.94 | -2.13 | +0.71 | -0.50 | +0.18 | +1.26 | +1.32 | -0.09 | -0.37 |
| 2022–23 | +3.18 | +1.55 | -1.14 | +1.08 | -0.13 | +1.14 | +1.18 | -0.17 | -0.34 | -1.29 |
| 2024–26Q2 | +1.66 | +3.62 | +1.52 | -1.05 | +0.62 | -0.83 | -1.95 | -0.23 | -0.03 | +1.00 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.

## U

All-on reproduces the data to 8.4e-08; Shapley efficiency error 3.6e-15; max |interaction remainder| 1.276.

| period | data | no-residual path | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +5.24 | +4.44 | +0.62 | +0.88 | -0.11 | -0.01 | -0.03 | -0.09 | -0.45 | +0.02 |
| 2020–21 | +5.98 | -0.42 | +4.28 | +5.69 | -0.24 | -0.06 | -0.82 | -0.93 | -1.53 | +0.27 |
| 2022–23 | +3.49 | +5.81 | +2.82 | -0.10 | +0.70 | -0.72 | -1.78 | -1.60 | -1.64 | +0.98 |
| 2024–26Q2 | +3.83 | +6.14 | -0.02 | -0.97 | -0.23 | -0.18 | +0.62 | -0.57 | -0.96 | +0.04 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.
