<!-- DB4.3 episode boom: origin 2003Q4, horizon scored 40 of 40; the record model launched at the origin (T0), conditioned on the outturn legs (cond) and unconditional (uncond); statistic = score.py's -->
# Episode boom (2003Q4, h = 1..40): RMSE / bias against outturns

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
|---|---|---|---|---|---|
| GDP_YE | 1.76 / +0.06 | 1.51 / -0.62 | 1.42 / +1.14 | 1.27 / +0.95 | 0.96 / +0.48 |
| CPI_YE | 1.40 / +0.91 | 0.98 / +0.22 | 0.89 / -0.32 | 0.85 / -0.19 | 1.00 / +0.51 |
| U | 0.84 / +0.45 | 1.16 / +1.03 | 0.80 / +0.65 | 0.95 / +0.83 | 0.64 / +0.27 |
| CASH | 1.53 / +0.60 | 1.06 / -0.17 | 1.30 / +0.15 | 1.52 / +0.79 | 1.29 / -0.43 |

**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 7/10 vs 9/10; CPI_YE 9/10 vs 8/10; U 5/10 vs 3/10; CASH 4/10 vs 6/10

## Model-only variables against the record database (changes from the launch quarter; no-change benchmark only)

| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
|---|---|---|---|
| AU_IB_M (mining investment, % change from launch) | 72.36 / -62.22 | 115.43 / -102.09 | 100.96 / -85.29 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 10.26 / +6.36 | 15.13 / +11.85 | 12.89 / +9.11 |
| AU_E_L (NEER log level x100: pp change from launch) | 8.94 / +3.59 | 25.74 / +23.28 | 12.48 / +9.52 |
| AU_Q_NM (non-mining market output, % change from launch) | 2.45 / -0.38 | 5.05 / -4.82 | 17.17 / -15.17 |
