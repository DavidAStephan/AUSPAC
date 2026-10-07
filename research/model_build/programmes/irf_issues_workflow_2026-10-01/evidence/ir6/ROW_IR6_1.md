<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR6.1, R171: SCOPING; an opt-in measurement path, default OFF; nothing landed) -->
# ROW IR6.1 (F1, R171) — the employment target's launch add-factor convention: scope

**What R171 asked:** scope a forecasting-mode launch convention that sets D_n = 0 at launch (BL1b's `tgtshift` pattern), show it is inert
on IRFs, re-score the T0 tier (reporting only), and return to the principal before anything lands.

## 1. What was built `[stated]`
The opt-in is **`TWIN_REBASE_NTGT_DECAY=ρ`** in `auspac/parity/auspac_baseline.m`, OFF by default. It follows the
`TWIN_REBASE_STOCKFLOW` precedent: a measurement path that changes nothing unless set.

When set, it does three things:
- it measures D_n = `AU_N_TARGET` − log `AU_N_MKT` at the launch quarter;
- it adds −D_n·ρ^h to `res_AU_N_O` over the projection;
- it shifts the launch state of `AU_N_O` and `AU_N_TARGET` by −D_n over their whole history, so no first difference jumps, and
  re-derives the auxiliary series as BL1b does.

**Why the add-factor decays.** `unconditional_close` calibrates NADD, a constant on the same residual, to pin the terminal state. A
permanent add-factor would therefore be undone by the next re-fit.

**Bit-identity.** With the option unset, `twin_baseline`'s init and innovations are bit-identical to a byte copy of the pre-edit file
(`scope.txt` (C)).

## 2. Measurements `[stated]`
Evidence: `scope.txt` / `scope_A.csv`, `h1.txt`, `score_compare.txt`, `launch_dive_means.txt`, `score_off/`, `score_ntgt09/`. The T0
runset `research/forecasting/forecast_evaluation_2026-10-01/runs/ir6_ntgt09/` (ρ = 0.9) is a new runset; the evaluation's recorded runsets are
untouched.

**(A) No-shock forecasts at the six IR2.B2 launches.** D_n is 0 at launch for every ρ.
- **The first-quarter unemployment move does not vanish.** It is the same for every ρ:

  | launch | h1 off | h1 on |
  |---|---|---|
  | 2010Q1 | −0.00 | −0.33 |
  | 2013Q2 | −0.01 | +0.32 |
  | 2015Q4 | −0.85 | −0.09 |
  | 2017Q4 | −0.99 | −0.63 |
  | 2023Q2 | +0.16 | −0.42 |
  | 2026Q2 (record) | +0.23 | +0.10 |

- Swings at h4–h8 remain, and depend on ρ: for example 2023Q2 h8 is +3.05 off and +3.19 to +3.64 on; 2015Q4 h4 is −0.69 off and −0.04 to
  +1.34 on.
- Terminal gaps at h40 move by ≤ 0.05 pp.

**(A′) Why the move survives (`h1.txt`).** The decomposition of the market-employment host closes exactly (the terms sum to Δlog N_MKT).
With D_n = 0 the ECM is zero, and h1 is carried by:
- the momentum term, 0.80 × the launch quarter's own employment growth: +0.86 at 2010Q1, +0.93 at 2017Q4, +0.48 at 2023Q2;
- the output-growth leg `au_n_dy·Δlog AU_Q_NM`: +0.38 at 2015Q4, +0.44 at 2017Q4;
- `pe_n_hat`: +0.58 at 2023Q2.

These are measured against structural employment growth of 0.38/q (`AU_NSTAR_L`). So the convention replaces the ECM pull with a
second launch effect: one data quarter's employment growth, carried forward by the 0.80 momentum term.

**(B) IRF inertness at the record launch.** Over every class-table arm (14, deviations on the convention-on baseline against the record
baseline), the worst |Δ deviation| / peak|deviation| is **7.97e-3** across unemployment, GDP, CPI and the policy rate, with ρ 0.8 and
0.95 both measured. That is small but not zero: the model is nonlinear in the launch state.

**(C) The T0 re-score (reporting only; PREREG frozen; the same 48 of 58 origins score in both runs; headline N = 40).**

| headline cell | off (record) | on (ρ = 0.9) |
|---|---|---|
| U RMSE h1 / h2 / h4 / h8 | 0.745 / 1.471 / 1.666 / 1.340 | **0.353 / 0.594 / 0.789** / 1.491 |
| U ratio to AR(BIC) | 4.37 / 6.05 / 4.67 / 2.95 | 2.07 / 2.44 / 2.21 / 3.28 |
| mean forecast Δu h1 / h2 / h4 / h8 (outturn −0.01 / −0.01 / +0.00 / +0.07) | −0.25 / −0.41 / −0.42 / +0.02 | −0.11 / −0.11 / −0.07 / −0.07 |
| cash-rate ratio to AR h4 / h8 | 0.64 / 0.63 | 0.51 / 0.51 |
| GDP y/y and CPI y/y | — | within ±0.07 RMSE at every h |

**At the record launch (2026Q2)** the forecast of record moves: Δu h1 +0.23 → +0.10, h4 +0.83 → +0.52, h8 +1.16 → +1.24 (ρ = 0.9).

## 3. Reading `[inferred from 2]`
- The convention removes most of the systematic launch dive on the evaluation's history. Unemployment RMSE halves at h1–h4, and the
  mean early move falls from −0.4 to −0.1 pp. It does this without touching any IRF beyond 0.8 % of a peak.
- It does not make the first year "driven by the forecast". The momentum term then carries the launch quarter's own employment growth.
  The model is still 2.1–2.4× AR on unemployment.
- It changes the forecast of record, so it is a forecasting-mode change (R74/R145 territory): a ruling, not a landing by measurement.
- ρ is a free choice. 0.9 was measured on T0; 0.5 to 0.95 were measured in (A).

## 4. For the principal (R184)
| option | what it does |
|---|---|
| (a) land the convention as the forecasting mode's default with ρ = 0.9 | a LIVE forecasting-mode row: the forecast of record and the six DH6 examples' baselines change; IRFs within 0.8 % of a peak; class table re-run; DISCLOSURES line 6 rewritten |
| (b) keep it as a documented opt-in sensitivity (OFF by default) | nothing changes; the T0 re-score is disclosed beside F1's disclosure line (R171) |
| (c) remove the opt-in | the R171 disclosure stands alone |

A momentum-aware variant (also netting the launch quarter's growth) was not measured; it would be a further scoping row.
