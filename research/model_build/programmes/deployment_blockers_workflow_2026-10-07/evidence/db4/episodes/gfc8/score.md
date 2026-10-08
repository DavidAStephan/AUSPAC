<!-- DB4.3 episode gfc8: origin 2008Q2, horizon scored 12 of 12; the record model launched at the origin (T0), conditioned on the outturn legs (cond) and unconditional (uncond); statistic = score.py's -->
# Episode gfc8 (2008Q2, h = 1..12): RMSE / bias against outturns

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
|---|---|---|---|---|---|
| GDP_YE | 2.82 / +1.03 | 1.61 / +0.41 | 0.90 / +0.79 | 1.47 / +1.39 | 1.13 / +1.05 |
| CPI_YE | 2.12 / +1.59 | 1.69 / +1.21 | 1.93 / +1.71 | 0.85 / +0.31 | 1.07 / +0.52 |
| U | 0.35 / -0.03 | 0.75 / +0.21 | 0.99 / -0.88 | 0.93 / -0.82 | 0.46 / -0.28 |
| CASH | 3.45 / +3.24 | 3.38 / +3.16 | 3.08 / +2.88 | 2.14 / +1.83 | 2.14 / +1.84 |

**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 1/3 vs 1/3; CPI_YE 1/3 vs 2/3; U 3/3 vs 3/3; CASH 0/3 vs 1/3

## Model-only variables against the record database (changes from the launch quarter; no-change benchmark only)

| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
|---|---|---|---|
| AU_IB_M (mining investment, % change from launch) | 9.08 / -0.02 | 11.63 / +0.96 | 11.46 / -1.94 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 15.85 / +6.73 | 15.30 / +6.30 | 12.68 / -6.90 |
| AU_E_L (NEER log level x100: pp change from launch) | 15.72 / +9.65 | 13.70 / +7.36 | 11.32 / -5.99 |
| AU_Q_NM (non-mining market output, % change from launch) | 3.59 / +1.83 | 2.20 / +1.03 | 2.20 / -0.77 |
