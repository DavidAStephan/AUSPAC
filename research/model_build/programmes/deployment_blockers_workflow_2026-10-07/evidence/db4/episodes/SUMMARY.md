<!-- DB4.3 episode replications on the record 8234b53d3a93 (T0: the record's estimates and calibration launched at the origin), 2026-10-09 00:27-00:39; written by hand from evidence/db4/episodes/<ep>/score.md -->
# DB4.3 -- four episode replications, scored (RMSE / bias against outturns; benchmarks: no-change, AR(BIC), BVAR)

In-sample replications, not forecasts: the record's estimates were fitted on data to 2026Q2. T0 launch at the origin from the data to the origin; trend drifts from the whole database (the evaluation's recipe). Every run WALLS PASS unless said otherwise.

## Mining unwind, 2012Q2, h = 1..20 (commodity prices + world demand imposed; rule on, FX endogenous)

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
| GDP_YE | 1.41 / +0.23 | 1.40 / +0.55 | 1.84 / +1.78 | 1.08 / +1.01 | 0.64 / +0.53 |
| CPI_YE | 0.69 / +0.54 | 1.21 / +1.00 | 0.94 / -0.75 | 0.91 / +0.60 | 1.16 / +0.90 |
| U | 0.79 / -0.57 | 0.89 / -0.70 | 0.74 / -0.69 | 0.70 / -0.66 | 1.23 / -1.17 |
| CASH | 1.96 / +1.82 | 2.19 / +2.02 | 1.65 / +1.55 | 3.04 / +2.86 | 2.46 / +2.33 |
**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 4/5 vs 4/5; CPI_YE 4/5 vs 4/5; U 2/5 vs 2/5; CASH 1/5 vs 0/5
| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
| AU_IB_M (mining investment, % change from launch) | 22.53 / -5.58 | 28.10 / +5.61 | 54.12 / +40.62 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 11.11 / +10.62 | 9.59 / +8.81 | 13.41 / -10.92 |
| AU_E_L (NEER log level x100: pp change from launch) | 6.52 / +0.71 | 7.56 / -1.34 | 17.05 / -14.85 |
| AU_Q_NM (non-mining market output, % change from launch) | 3.26 / +1.90 | 4.47 / +3.02 | 4.63 / -3.89 |

## Mining boom, 2003Q4, h = 1..40 (commodity prices + world demand imposed)

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
| GDP_YE | 1.76 / +0.06 | 1.51 / -0.62 | 1.42 / +1.14 | 1.27 / +0.95 | 0.96 / +0.48 |
| CPI_YE | 1.40 / +0.91 | 0.98 / +0.22 | 0.89 / -0.32 | 0.85 / -0.19 | 1.00 / +0.51 |
| U | 0.84 / +0.45 | 1.16 / +1.03 | 0.80 / +0.65 | 0.95 / +0.83 | 0.64 / +0.27 |
| CASH | 1.53 / +0.60 | 1.06 / -0.17 | 1.30 / +0.15 | 1.52 / +0.79 | 1.29 / -0.43 |
**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 7/10 vs 9/10; CPI_YE 9/10 vs 8/10; U 5/10 vs 3/10; CASH 4/10 vs 6/10
| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
| AU_IB_M (mining investment, % change from launch) | 72.36 / -62.22 | 115.43 / -102.09 | 100.96 / -85.29 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 10.26 / +6.36 | 15.13 / +11.85 | 12.89 / +9.11 |
| AU_E_L (NEER log level x100: pp change from launch) | 8.94 / +3.59 | 25.74 / +23.28 | 12.48 / +9.52 |
| AU_Q_NM (non-mining market output, % change from launch) | 2.45 / -0.38 | 5.05 / -4.82 | 17.17 / -15.17 |

## GFC, 2008Q2, h = 1..12, the eight foreign/fiscal drivers imposed (rule on, FX endogenous) -- the CLEAN conditioned run

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
| GDP_YE | 2.82 / +1.03 | 1.61 / +0.41 | 0.90 / +0.79 | 1.47 / +1.39 | 1.13 / +1.05 |
| CPI_YE | 2.12 / +1.59 | 1.69 / +1.21 | 1.93 / +1.71 | 0.85 / +0.31 | 1.07 / +0.52 |
| U | 0.35 / -0.03 | 0.75 / +0.21 | 0.99 / -0.88 | 0.93 / -0.82 | 0.46 / -0.28 |
| CASH | 3.45 / +3.24 | 3.38 / +3.16 | 3.08 / +2.88 | 2.14 / +1.83 | 2.14 / +1.84 |
**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 1/3 vs 1/3; CPI_YE 1/3 vs 2/3; U 3/3 vs 3/3; CASH 0/3 vs 1/3
| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
| AU_IB_M (mining investment, % change from launch) | 9.08 / -0.02 | 11.63 / +0.96 | 11.46 / -1.94 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 15.85 / +6.73 | 15.30 / +6.30 | 12.68 / -6.90 |
| AU_E_L (NEER log level x100: pp change from launch) | 15.72 / +9.65 | 13.70 / +7.36 | 11.32 / -5.99 |
| AU_Q_NM (non-mining market output, % change from launch) | 3.59 / +1.83 | 2.20 / +1.03 | 2.20 / -0.77 |

## GFC, 2008Q2, h = 1..12, ten legs (the eight drivers + the cash rate + the exchange rate) -- INDICATIVE: the loop missed the two partnered legs (cash-rate gap 0.09 %/q, FX gap 0.23 pp after 60 iterations), WALL FAILED on the hit

| variable | model, conditioned RMSE / bias | model, unconditional RMSE / bias | no-change (RW) | AR(BIC) | BVAR |
| GDP_YE | 1.16 / +0.38 | 1.61 / +0.41 | 0.90 / +0.79 | 1.47 / +1.39 | 1.13 / +1.05 |
| CPI_YE | 2.78 / +0.90 | 1.69 / +1.21 | 1.93 / +1.71 | 0.85 / +0.31 | 1.07 / +0.52 |
| U | 0.72 / -0.01 | 0.75 / +0.21 | 0.99 / -0.88 | 0.93 / -0.82 | 0.46 / -0.28 |
| CASH | 0.24 / +0.20 | 3.38 / +3.16 | 3.08 / +2.88 | 2.14 / +1.83 | 2.14 / +1.84 |
**Sign agreement of the 4-quarter changes (h = 4, 8, …), conditioned / unconditional:** GDP_YE 2/3 vs 1/3; CPI_YE 2/3 vs 2/3; U 2/3 vs 3/3; CASH 3/3 vs 1/3
| variable | conditioned RMSE / bias | unconditional RMSE / bias | no-change |
| AU_IB_M (mining investment, % change from launch) | 9.08 / -0.02 | 11.63 / +0.96 | 11.46 / -1.94 |
| AU_S_GAP (real exchange-rate gap, pp change from launch) | 0.16 / +0.15 | 15.30 / +6.30 | 12.68 / -6.90 |
| AU_E_L (NEER log level x100: pp change from launch) | 4.17 / +3.16 | 13.70 / +7.36 | 11.32 / -5.99 |
| AU_Q_NM (non-mining market output, % change from launch) | 2.48 / +1.99 | 2.20 / +1.03 | 2.20 / -0.77 |

## Pandemic, 2019Q4: CANNOT LAUNCH on this model

auspac_baseline refuses the launch: `AU_REST_DEM terminal level must be positive to grow geometrically` (the residual demand component is negative at launches 2019Q2-2020Q1: the forecast evaluation's class 3, REPORT.md, R178). No run, no numbers; the limitations note already says the post-COVID origins cannot be launched.

## Readings

- **Unwind:** direction and size of the mining-investment decline reproduced (RMSE 22.5 % vs 54 % no-change, bias -5.6), the NEER within 6.5 pp (no-change 17); GDP growth beats no-change but not AR/BVAR; CPI beats every benchmark; unemployment and the cash rate are worse than no-change (the rate bias +1.8 pp: the rule holds the rate above the RBA's path).
- **Boom:** the mining-investment surge is under-predicted by 62 % even with commodity prices imposed (unconditional: the model has it FALLING); non-mining output tracks (2.5 % RMSE vs 17 % no-change); the AUD appreciates too little (NEER bias +3.6 pp, real gap +6.4 pp): the B5 commodity-to-AUD undershoot read on history; GDP and CPI worse than the benchmarks.
- **GFC (eight drivers):** unemployment is the model's strength (RMSE 0.35 pp, bias -0.03, 3/3 signs) but GDP growth is over-predicted (RMSE 2.8 vs 0.9 no-change: the domestic collapse is not in the foreign/fiscal drivers) and the cash rate stays 3.2 pp above the RBA's cuts (the estimated rule does not deliver the 2008-09 easing). With the rate and FX imposed as legs (indicative) GDP improves to 1.16 and the NEER to 4.2 pp.
- **Instruments fixed on the way:** the harness had no column for the mining variables (FE_EXTRA added); its history re-simulation used the plain backward call, which masked a 2008Q2/2003Q4 Newton failure as "Undefined function" (now auspac_simul_bw, the R180 route); score.py's repo path had been one level short since the §1.-733 move; run_origin.sh's clone paths likewise (§1.-762).
