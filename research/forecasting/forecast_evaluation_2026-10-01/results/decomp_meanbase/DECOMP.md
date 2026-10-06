# POST-HOC SENSITIVITY (NOT pre-registered): switched-off residuals held at their pre-window means
# Historical shock decomposition, 2019Q1–2026Q2 (PREREG §13; R0, record launch)

Written by `tools/decomp.py` from `decomp_vS.csv` (`tools/hist_decomp.m`); nothing typed. Contributions are in the variable's units (pp of year-ended growth/inflation; pp of the unemployment rate) and are deviations from the NO-RESIDUAL path (initial conditions at 2018Q4 and every non-residual exogenous driver at its data path). Groups: `P3_GROUPS.txt`.


## CPI_YE

All-on reproduces the data to 1.7e-07; Shapley efficiency error 1.8e-15; max |interaction remainder| 0.578.

| period | data | base path (residuals at pre-window means) | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +1.61 | +3.27 | -0.31 | -1.75 | +0.42 | +0.04 | -0.05 | -0.01 | +0.01 | -0.01 |
| 2020–21 | +1.86 | +3.74 | -2.31 | -0.67 | +0.00 | +0.19 | +0.37 | +0.34 | +0.20 | -0.06 |
| 2022–23 | +6.10 | +2.25 | -0.04 | +3.35 | -0.50 | +0.36 | +0.51 | +0.32 | -0.16 | -0.29 |
| 2024–26Q2 | +3.21 | +2.70 | +1.46 | +1.15 | +0.51 | -0.82 | -1.11 | -0.35 | -0.34 | +0.30 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.

## GDP_YE

All-on reproduces the data to 3.6e-08; Shapley efficiency error 3.6e-15; max |interaction remainder| 2.297.

| period | data | base path (residuals at pre-window means) | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +1.98 | +3.70 | -2.60 | -0.10 | +0.50 | +0.02 | +0.14 | +0.29 | +0.03 | -0.07 |
| 2020–21 | +1.70 | +1.32 | -2.03 | +0.43 | -0.32 | +0.02 | +1.17 | +1.31 | -0.20 | -0.18 |
| 2022–23 | +3.18 | +2.65 | -1.14 | +0.50 | -0.14 | +1.02 | +0.98 | -0.23 | -0.47 | -0.99 |
| 2024–26Q2 | +1.66 | +3.27 | +1.18 | -0.34 | +0.61 | -1.10 | -1.71 | -0.20 | -0.05 | +0.72 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.

## U

All-on reproduces the data to 8.4e-08; Shapley efficiency error 2.2e-15; max |interaction remainder| 0.953.

| period | data | base path (residuals at pre-window means) | demand | supply | foreign | commodity | policy | fiscal | beliefs | remainder (1-at-a-time) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2019 | +5.24 | +5.28 | +0.73 | +0.48 | -0.15 | -0.01 | -0.03 | -0.09 | -0.98 | +0.03 |
| 2020–21 | +5.98 | +3.29 | +4.36 | +3.20 | -0.47 | +0.02 | -0.75 | -0.93 | -2.74 | +0.31 |
| 2022–23 | +3.49 | +4.51 | +2.86 | +1.71 | +0.49 | -0.59 | -1.58 | -1.56 | -2.36 | +0.62 |
| 2024–26Q2 | +3.83 | +4.12 | +0.24 | +1.13 | -0.31 | +0.07 | +0.69 | -0.53 | -1.59 | -0.09 |

Shapley contributions, period means. One-at-a-time contributions are in `decomp_contributions.csv`.
