<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: f96c0a84 | written 2026-10-09 00:55 BEFORE any episode run | workflow §6 DB4.3; SCOPE_DB4_3.md -->
# Pre-registration: DB4.3 — four episode replications on the record model (R0, T0, outturn-conditioned); numbers published, no bar

## §0 The object
The record model (blob 8234b53d3a93, its estimates and calibration) launched at four historical origins in a scratch clone
(`run_origin.sh T0`, the forecast evaluation's recipe: the baseline launched at the origin from the data to the origin, trend drifts from the
whole database as that recipe states), run twice each: CONDITIONED on the outturn paths of the episode's drivers (the harness's leg loop,
`condition_path` partnered for the cash-rate and exchange-rate legs, the log-residual step for AU_G/AU_IG) and UNCONDITIONAL. Scored
against outturns with the evaluation's own statistic. No bar: the row publishes the numbers (the limitations note, the paper's validation
section at DB6.2).

| episode | origin | H | legs |
|---|---|---|---|
| GFC | 2008Q2 | 12 | the eight foreign/fiscal drivers + the cash-rate gap (`res_AU_I_GAP`, partnered) + the real exchange-rate gap (`res_AU_S_GAP`, partnered) |
| mining boom | 2003Q4 | 40 | commodity prices (`res_AU_PCOM`) and world demand (a driver) only; rule on, FX endogenous |
| mining unwind | 2012Q2 | 20 | as the boom |
| pandemic | 2019Q4 | 12 | as the GFC; T0 on the record model, said so (the T2 recursion cannot run here, DB4.1) |

## Instruments (built 2026-10-09 00:40–00:55)
`tools/make_episode_legs.py` (legs from `auspac/data/dbase_updated.mat` outturns at t+1..t+H; cut at the database's end and said so);
`tools/db4_3_episodes.sh` (the eight runs; `FE_H` the horizon; `FE_EXTRA` appends mining investment, the exchange-rate gap and level and
non-mining output to the harness's `paths.csv`, a one-line backward-compatible addition to `forecast_eval_origin.m`); `tools/score_episode.py`
(RMSE and bias per variable and horizon for GDP y/y, CPI y/y, unemployment and the cash rate against the no-change, AR(BIC) and BVAR
benchmarks, `score.py`'s functions at the episode's horizon; a sign-agreement count on the 4-quarter changes; the model-only variables
against the database with a no-change benchmark only).

## Controls (clause 4) — a failed control voids the episode's numbers, it does not revert anything (no model change)
1. Each run's `walls.txt` ends `FE_DONE … WALLS PASS`: WALL3 (launch = origin), WALL4 (the inverted history reproduces the data), WALL5 (the
   simulation finite); the conditioned run's legs hit to 1e-10 and only the legs' own residuals (and the two belief partners) moved.
2. The unconditional path is printed beside the conditioned one in every table (the harness's own ex-ante run).
3. The scorer reproduces the evaluation's statistic: on the GFC origin at H = 12 the no-change and AR benchmarks must equal `score.py`'s
   for the same origin to print precision when such a run exists in `runs/exante/T0/2008Q2` (else noted).
4. The main tree is untouched (run_origin's witness-mtime check).

## REPORTED
Per episode: the table of RMSE/bias (conditioned, unconditional, RW, AR, BVAR) and the sign counts; for the mining episodes the direction
and size of mining investment, the real exchange rate and the AUD level, and non-mining output against the data (B5's commodity→AUD channel
read on history). What this cannot say: the T0 launch uses the record's estimates (fitted on data to 2026Q2), so the episodes are
in-sample replications, not forecasts; said so in every table.
