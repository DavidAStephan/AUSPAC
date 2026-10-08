<!-- DB4.3 episode unwind: origin 2012Q2, horizon scored 20 of 20; the record model launched at the origin (T0), conditioned on the outturn legs (cond) and unconditional (uncond); statistic = score.py's -->
# Episode unwind (2012Q2, h = 1..20): RMSE / bias against outturns

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
|---|---|---|---|---|---|
| GDP_YE | 1.41 / +0.23 | 1.40 / +0.55 | 1.84 / +1.78 | 1.08 / +1.01 | 0.64 / +0.53 |
| CPI_YE | 0.69 / +0.54 | 1.21 / +1.00 | 0.94 / -0.75 | 0.91 / +0.60 | 1.16 / +0.90 |
| U | 0.79 / -0.57 | 0.89 / -0.70 | 0.74 / -0.69 | 0.70 / -0.66 | 1.23 / -1.17 |
| CASH | 1.96 / +1.82 | 2.19 / +2.02 | 1.65 / +1.55 | 3.04 / +2.86 | 2.46 / +2.33 |

**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 4/5 vs 4/5; CPI_YE 4/5 vs 4/5; U 2/5 vs 2/5; CASH 1/5 vs 0/5

## Model-only variables against the record database (changes from the launch quarter; no-change benchmark only)

| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
|---|---|---|---|
| AU_IB_M (mining investment, % change from launch) | 22.53 / -5.58 | 28.10 / +5.61 | 54.12 / +40.62 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 11.11 / +10.62 | 9.59 / +8.81 | 13.41 / -10.92 |
| AU_E_L (NEER log level x100: pp change from launch) | 6.52 / +0.71 | 7.56 / -1.34 | 17.05 / -14.85 |
| AU_Q_NM (non-mining market output, % change from launch) | 3.26 / +1.90 | 4.47 / +3.02 | 4.63 / -3.89 |
