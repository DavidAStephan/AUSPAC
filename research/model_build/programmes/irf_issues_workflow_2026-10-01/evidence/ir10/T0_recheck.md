<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR10.3, reporting only; never a landing criterion) -->
# IR10.3 — the forecast evaluation's T0 tier re-run on the final record

The runset is `research/forecasting/forecast_evaluation_2026-10-01/runs/ir10_T0/` (59 launches, one session; 49 WALLS PASS; 48 of 58 scored, the
same origins as the original). It was scored with the frozen PREREG's `score.py` into `score_T0/`. The only change since the
evaluation's own T0 run is IR6.2's employment launch add-factor (R184/R186); the joint model is the same blob.

| headline (N = 40) | evaluation T0 (2026-10-01) | final record |
|---|---|---|
| U RMSE h1 / h2 / h4 / h8 | 0.745 / 1.471 / 1.666 / 1.340 | **0.353 / 0.594 / 0.789** / 1.491 |
| U ratio to AR(BIC) h1 / h2 / h4 / h8 | 4.37 / 6.05 / 4.67 / 2.95 | 2.07 / 2.44 / 2.21 / 3.28 |
| U mean forecast Δu h1 / h2 / h4 (outturn ≈ 0) | −0.25 / −0.41 / −0.42 | −0.11 / −0.11 / −0.07 |
| CASH ratio to AR h4 / h8 | 0.64 / 0.63 | 0.51 / 0.51 |
| GDP y/y and CPI y/y | — | within ±0.07 RMSE at every h |

It is identical to IR6.1's ρ = 0.9 scoring (`evidence/ir6/score_compare.txt`), as it must be.

**Not changed by IR4.** The evaluation's research harness (`forecast_eval_origin.m`) still calls `simul_backward_model` directly, not the
production `twin_simul_bw` fallback (R180), so the four solver-failing launches (2010Q3, 2011Q1, 2020Q4, 2023Q1) still drop out here. A
harness re-run through the wrapper would add them; that is not done (reporting only). The T2 re-run (~5 h) is run only if the principal
asks.
