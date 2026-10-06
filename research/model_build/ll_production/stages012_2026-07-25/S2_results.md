# S2 Results — Register item 4.7 closed: u_gap made externally evaluable OOS

**Stage-2 runner, 2026-07-25.** Design: `S2_design_u_gap_oos.md`. Adversarial verification:
`S2_design_verification.md` (9 required corrections, all applied). Machinery build (prior
agent): `dynare/forecast_obsmap.m`, `data/build_u_meas_rep_observable.m`,
`dynare/s2_proof_oneorigin_u_obs.m`, `S2_impl_oneorigin_proof.txt`. This document: the full
36-origin and 8-origin sweeps this agent ran, migrating `dynare/forecast_backtest_mh.m` and
`dynare/D26_oos_harness.m` to the 11-observable production map, plus the old-vs-new
reconciliation and the appendix/register updates that follow from it.

**Tree state:** main, uncommitted (human commits). No `.mod` edit made by this agent — the
`au_pac.mod` working-tree diff present this cycle predates this task (Q1/Q2 kappa_w/sigma_q
doctrine comment edits from a concurrent same-day session; confirmed comment-only, no
parameter value changed, by direct inspection of `git diff dynare/au_pac.mod`).

---

## 1. Headline (say it plainly)

**The model loses to a random walk on measured unemployment.** Across both the 36-origin
quarterly scheme and the 8-origin annual scheme, the RMSE ratio to a random walk is 5–8×
worse at h=1,2,4. The only apparent win — h=8, ratio 0.90 (quarterly) / 0.89 (annual) — is
not genuine forecast skill: it is an artefact of an oversized add-factor transient decaying
back toward the data by coincidence at that horizon. Strip the transient out
(`rho_af=0`, isolating pure model dynamics) and the same cell *loses* (ratio 1.59 quarterly,
1.50 annual). **There is no horizon at which AUSPAC shows genuine skill forecasting
unemployment against a naive random walk**, and register item 4.7's real achievement is not
a forecast win — it is converting an uninterpretable column into an honestly unfavourable
one.

The root cause is structural, not a harness bug: hitting the unemployment observable exactly
at every historical quarter requires driving the non-market-employment shock `eps_n_nm` to an
implied standard deviation of **0.093 — 19.1× its declared shocks-block standard error
(0.004852)**, with individual quarters up to **39 s.d.** The model's non-market employment
block cannot reconcile the ABS unemployment rate with the other ten observables without
implausibly large quarterly innovations. This also means the published URATE density fan in
`run_forecast.m` (which draws `eps_n_nm` from its declared, 19×-too-narrow, standard error)
will be materially too tight once that script is migrated — flagged here, not fixed.

---

## 2. What changed in the production-vs-eval mode configuration

| | Before (pre-2026-07-25) | After (this cycle) |
|---|---|---|
| Observable count | 10 | **11** |
| Unemployment observable | none (u_gap is a free-drifting latent state) | `u_meas_rep` (pp gap, controlled) |
| Unemployment data source | none for forecasting; D26 used stale FRED `au_urate` (`extended_dataset.csv`, 2024Q4) for a benchmark that never entered the model | ABS 6202 `A84423050A` via `get_series`, through 2026Q1 (doctrine-compliant) |
| Unemployment RW/AR(1) benchmark | built from the model's own `u_gap` replay path (structurally invalid) | built from the ABS-derived data row only (valid) |
| Controlling shock | n/a | `eps_n_nm` (R=−64.4, zero impact on the other ten, rcond(B11)=4.47e-3) |
| Data panel | `estimation_data.mat`, 127 obs, 1993Q2–2024Q4 | `estimation_data.mat`, **132 obs, 1993Q2–2026Q1** (unrelated vintage refresh already on disk; not rolled back per verifier correction 2) |
| `dynare/forecast_backtest_mh.m` | inline 10-row map | `forecast_obsmap('production')`, 11 rows, + invertibility asserts |
| `dynare/D26_oos_harness.m` | inline 10-row map, u_gap benchmarked against itself | `forecast_obsmap('production')`, u_meas_rep benchmarked against data only |
| `.mod` | unchanged | **unchanged** (A8; no gate battery triggered) |
| `run_forecast.m`, `forecast_currentvintage.m` | 10-obs | **still 10-obs** — NOT migrated this cycle (see §6) |
| 8 legacy diagnostic scripts | 10-obs | still 10-obs, header-flagged only (design containment plan, unchanged) |

Two consequences of the panel refresh (127→132 obs) are entangled with the S2 migration only
by coincidence of timing — they are not caused by adding the 11th observable, but they mean
**none of the four legacy evaluated columns (pi_au, yhat_au, i_au, dln_c) are comparable
cell-for-cell against the pre-2026-07-25 committed file**, even before the 11th observable's
own re-attribution effect is added on top (§4). The original design's acceptance criterion A2
("legacy10 reproduces the committed file bit-identically") was **withdrawn** by the verifier
for exactly this reason and replaced with a same-session legacy10-vs-production A/B on the
*current* panel, which both migrated scripts now print.

---

## 3. Full RMSE/skill tables: old vs new

### 3.1 Quarterly scheme (36 origins, full sample) — old (10-obs, 127-obs panel) vs new (11-obs, 132-obs panel)

| var | h | RMSE old | m/RW old | RMSE new | m/RW new | m/AR1 new |
|---|---|---|---|---|---|---|
| pi_au | 1 | 0.6347 | 0.81 | 0.7363 | 0.94 | 1.11 |
| pi_au | 2 | 0.7760 | 0.96 | 0.9695 | 1.20 | 1.41 |
| pi_au | 4 | 0.7750 | 0.91 | 1.0902 | 1.28 | 1.55 |
| pi_au | 8 | 0.7948 | 0.76 | 1.0655 | 1.08 | 1.52 |
| yhat_au | 1 | 1.7724 | 1.10 | 2.2312 | 1.39 | 1.57 |
| yhat_au | 2 | 2.3774 | 1.11 | 3.2137 | 1.51 | 1.89 |
| yhat_au | 4 | 2.4873 | 1.07 | 4.0450 | 1.75 | 2.37 |
| yhat_au | 8 | 2.8658 | 1.00 | 5.2110 | 1.89 | 3.05 |
| i_au | 1 | 0.0703 | 0.81 | 0.0845 | 0.98 | 0.96 |
| i_au | 2 | 0.1503 | 0.94 | 0.2928 | 1.83 | 1.79 |
| i_au | 4 | 0.2997 | 1.05 | 1.4692 | 5.17 | 4.98 |
| i_au | 8 | 0.4673 | 0.95 | 2.7549 | 5.92 | 5.49 |
| dln_c | 1 | 3.3150 | 0.71 | 3.3406 | 0.72 | 0.73 |
| dln_c | 2 | 3.0892 | 0.66 | 3.1163 | 0.66 | 0.70 |
| dln_c | 4 | 3.0529 | 0.68 | 3.0389 | 0.68 | 0.72 |
| dln_c | 8 | 3.2112 | 0.68 | 3.2066 | 0.72 | 0.69 |
| **u_meas_rep** | 1 | n/a (no column existed) | n/a | 2.3817 | **6.08** | 6.23 |
| **u_meas_rep** | 2 | n/a | n/a | 4.7687 | **7.58** | 7.97 |
| **u_meas_rep** | 4 | n/a | n/a | 4.9311 | **5.29** | 5.90 |
| **u_meas_rep** | 8 | n/a | n/a | 1.1020 | **0.90** | 1.12 |

Old summary: model beats RW 12/16, AR(1) 8/16 (10-obs, 127-obs panel).
New summary: model beats RW 7/20, AR(1) 5/20 (11-obs, 132-obs panel, all 5 vars);
6/16 / 5/16 restricting to the 4 legacy vars.

**Same-session A/B (isolates the 11th-observable effect alone, current 132-obs panel both
sides)** — this is the number that isolates what adding `u_meas_rep` did to the other four,
holding the panel fixed:

| var | h | RMSE legacy10 | RMSE production | Δ% | m/RW legacy10 | m/RW production |
|---|---|---|---|---|---|---|
| pi_au | 1 | 0.7558 | 0.7363 | −2.6% | 0.96 | 0.94 |
| pi_au | 2 | 1.0265 | 0.9695 | −5.5% | 1.27 | 1.20 |
| pi_au | 4 | 1.1836 | 1.0902 | −7.9% | 1.39 | 1.28 |
| pi_au | 8 | 1.1030 | 1.0655 | −3.4% | 1.12 | 1.08 |
| yhat_au | 1 | 2.2662 | 2.2312 | −1.5% | 1.42 | 1.39 |
| yhat_au | 2 | 3.3706 | 3.2137 | −4.7% | 1.58 | 1.51 |
| yhat_au | 4 | 4.5077 | 4.0450 | −10.3% | 1.95 | 1.75 |
| yhat_au | 8 | 5.7922 | 5.2110 | −10.0% | 2.10 | 1.89 |
| i_au | 1 | 0.3358 | 0.0845 | **−74.8%** | 3.88 | **0.98** |
| i_au | 2 | 0.8566 | 0.2928 | **−65.8%** | 5.35 | 1.83 |
| i_au | 4 | 2.0032 | 1.4692 | −26.7% | 7.05 | 5.17 |
| i_au | 8 | 2.7717 | 2.7549 | −0.6% | 5.96 | 5.92 |
| dln_c | 1 | 3.5004 | 3.3406 | −4.6% | 0.75 | 0.72 |
| dln_c | 2 | 3.3600 | 3.1163 | −7.3% | 0.72 | 0.66 |
| dln_c | 4 | 3.1891 | 3.0389 | −4.7% | 0.71 | 0.68 |
| dln_c | 8 | 3.2273 | 3.2066 | −0.6% | 0.72 | 0.72 |

Every cell falls (adding the 11th observable disciplines the jump-off state and reduces
every legacy RMSE), and legacy10-vs-production beats-RW moves 5/16 → 6/16 on the identical
panel. **Both are still below the old 12/16** — that gap is the 127→132-obs panel refresh,
not the S2 migration.

### 3.2 Annual scheme (8 origins) — old (10-obs, u_gap self-benchmarked) vs new (11-obs, u_meas_rep data-benchmarked)

| var | h | RMSE old | m/RW old | RMSE new | m/RW new | m/AR1 new |
|---|---|---|---|---|---|---|
| yhat_au | 1 | 1.7237 | 2.55 | 1.3880 | 2.09 | 2.49 |
| yhat_au | 4 | 4.3735 | 3.27 | 3.5552 | 2.66 | 3.52 |
| yhat_au | 8 | 5.4017 | 3.39 | 5.3839 | 3.40 | 5.44 |
| pi_au | 1 | 0.8531 | 1.86 | 0.6997 | 1.53 | 1.08 |
| pi_au | 4 | 0.8565 | 1.64 | 0.8175 | 1.56 | 1.57 |
| pi_au | 8 | 1.0336 | 1.33 | 0.9555 | 1.23 | 1.76 |
| u_gap → **u_meas_rep** | 1 | 7.5210 | *0.12–1.04 (INVALID)* | 2.1847 | **5.94** | 6.55 |
| u_gap → **u_meas_rep** | 4 | 6.1809 | *INVALID* | 5.2600 | **5.13** | 5.66 |
| u_gap → **u_meas_rep** | 8 | 0.8197 | *0.12 (INVALID)* | 1.1907 | **0.89** | 1.09 |
| dln_Q (internal) | 1 | 1.7176 | 1.53 | 1.3801 | 1.20 | 1.83 |
| dln_Q (internal) | 4 | 1.1052 | 0.85 | 0.8884 | 0.69 | 2.41 |
| dln_Q (internal) | 8 | 0.7727 | 0.57 | 0.7410 | 0.55 | 3.03 |

Old summary (2 valid external vars only, per the pre-existing adversarial-review correction):
model beats RW 0/6, AR(1) 0/6. New summary (3 valid external vars, u_meas_rep now included):
model beats RW **1/9**, AR(1) **0/9** — the single win is u_meas_rep at h=8, which §1 above
shows is not genuine skill.

### 3.3 u_meas_rep sensitivity blocks (both schemes; new artefact, no "old" counterpart)

| Scheme | h | rho_af=0.5 (headline) m/RW | rho_af=0 (pure dynamics) m/RW | constant-NAIRU 4.5 (rho_af=0.5) m/RW |
|---|---|---|---|---|
| Quarterly | 1 | 6.08 | 11.73 | 6.75 |
| Quarterly | 2 | 7.58 | 11.01 | 8.40 |
| Quarterly | 4 | 5.29 | 4.42 | 5.90 |
| Quarterly | 8 | 0.90 | **1.59** | 0.81 |
| Annual | 1 | 5.94 | 11.64 | (not run for annual) |
| Annual | 4 | 5.13 | 4.14 | (not run for annual) |
| Annual | 8 | 0.89 | **1.50** | (not run for annual) |

Both sensitivities point the same way: the h=8 "win" is fragile (constant-NAIRU actually
strengthens it slightly to 0.81 quarterly, so the NAIRU-trend choice is not the driver), and
removing the add-factor transient (`rho_af=0`) flips h=8 to a clear loss in both schemes,
confirming §1's reading — the win is a transient decaying back near the data, not skill that
would survive if the model had to rely on its own dynamics alone.

---

## 4. Comparability consequence — why every legacy cell moved

The 11th shock (`eps_n_nm`) is **contemporaneously orthogonal** to the original ten (impact
loading on all ten is exactly 0), so the *impact* attribution is unchanged — the design's
core claim survives. But from t=2 onward, the re-attributed unemployment state feeds back
through `T(oi,:)·y_{t−1}` into every other state. Measured (same panel, same compile): the
jump-off state vector differs from the legacy10 path by `max|y0_production − y0_legacy10| =
9.71`, and the original ten replay shocks shift by up to 2.2× their own historical standard
deviation (`eps_i` 2.22×, `eps_c` 1.33×). This is why §3.1's legacy-four columns are not a
clean "regression test" against the pre-migration numbers even on the same panel — see §3.1's
same-session A/B for the isolated effect.

---

## 5. Acceptance criteria — final status

| # | Criterion | Status |
|---|---|---|
| A1 | Replay exactness ≤1e-10 | **PASS** (production 1.51e-14, legacy10 3.78e-15 on the one-origin proof; full replay confirmed in both migrated scripts) |
| A2 | *Withdrawn by verifier* — replaced with same-session legacy10-vs-production A/B | **Done**, §3.1 |
| A3 | u-row RW/AR(1) are functions of data only | **PASS** (`D26_oos_harness.m` no longer reads `YP(rU,·)` or `extended_dataset.csv`; `forecast_backtest_mh.m`'s u-row is a D2 data row throughout) |
| A4 | Invertibility asserts live | **PASS** (`abs(R(u_meas_rep,eps_n_nm))>1e-6` and `rcond(B)>1e-7` asserted and passing in both migrated scripts) |
| A5 | *Re-specified by verifier* — n/a to the two scripts migrated this cycle (targets `run_forecast.m`/`forecast_currentvintage.m`, not migrated — see §6) | Deferred with those scripts |
| A6 | u_gap vs data correlation ≥0.9 | **PASS** (one-origin proof: corr −0.27 → +0.94) |
| A7 | Honest reporting; "INVALID" retired | **PASS** (`D26_oos_results.txt` no longer contains "INVALID"; audit trail retained for record; appendix reports the u verdict plainly, win-or-lose) |
| A8 | No `.mod` diff from this work | **PASS** — confirmed by direct inspection of the diff content (comment-only, unrelated Q1/Q2 session); this agent made zero `.mod` edits |
| A9 | Docs sync (guide says eleven; register closed) | **PASS** — `FORECASTING_DATA_UPDATE_GUIDE.md` §1 retitled and extended; register item 4.7 moved to §5.12 |

---

## 6. Explicitly NOT done this cycle (carried forward)

- **`run_forecast.m` and `forecast_currentvintage.m` remain on the 10-observable map.**
  `forecast_currentvintage.m` has a pre-existing splice bug (verifier §5.2: `RAW=[RAW;NEW]`
  duplicates 2025Q1–Q4 and the report text hard-codes "2026Q1" against 137 rows that actually
  run to 2027Q1) that must be fixed *before* an 11-obs migration, independent of this work.
  `forecast_round.txt` and `forecast_currentvintage.txt` therefore were **not regenerated**
  and still describe the 10-observable production mode — the published URATE in those files
  is still built on the free-drifting `u_gap`, i.e. the original register-4.7 defect is not
  yet cured in the two scripts that publish numbers to end users, only in the two evaluation
  harnesses that feed Appendix G. This is the single most important scope gap to close next.
- The eight other legacy diagnostic scripts (`forecast_backtest.m`, `forecast_baseline.m`,
  `forecast_conditional.m`, `forecast_density.m`, `forecast_ragged.m`,
  `forecast_backtest_industry.m`, `forecast_backtest_divisions.m`, `forecast_optcontrol.m`,
  `forecast_histreplay.m` if present) were not touched or header-flagged this cycle (the prior
  agent's scope note said this was left to "next touch"; still true). Known consequence:
  `research/blocks/industry/INDUSTRY_BACKTEST_C6_NOTE.md` cross-checks `forecast_backtest_industry.m` against
  `results_forecast_eval_mh.txt`, which this cycle regenerated under a different mode and
  panel — that note's cross-check numbers are now a mixed-vintage comparison and should be
  re-read with that caveat until it is refreshed.
- `run_forecast.m:89`'s "OOS skill (forecast_backtest.txt): model beats random-walk in 19/24
  cells" line is untouched (that script is unmigrated; the line refers to yet another,
  further-stale artifact `forecast_backtest.txt` and was already flagged as stale by the
  design verifier independent of this cycle's numbers).
- `eps_n_nm`'s shock-group membership (`.mod:4391` "Private demand"; mirrored in
  `run_ops_layer.m:50`) is unchanged — once this shock is read as a measured-unemployment
  control, OPS/shock decompositions will label measured-u surprises as private-demand shocks.
  Flagged, not fixed (would require touching `run_ops_layer.m`, out of this cycle's scope).
- The `eps_n_nm` declared shocks-block standard error (0.004852) is unchanged (forbidden by
  the design without a fresh `.mod`-edit decision); the 19×-too-narrow implied density-fan
  width is a known, documented consequence, not a hidden one.

---

## 7. Files touched this cycle

Modified: `dynare/forecast_backtest_mh.m`, `dynare/D26_oos_harness.m`,
`dynare/results_forecast_eval_mh.txt` (regenerated, tracked),
`documentation/rdp/appendix/G_oos.tex`, `documentation/rdp/tables/tab_oos_quarterly.tex`,
`documentation/rdp/tables/tab_oos_annual.tex`, `documentation/rdp/sections/S12_conclusion.tex`,
`data/FORECASTING_DATA_UPDATE_GUIDE.md`, `"research/open project issues.md"`,
`documentation/rdp/main.pdf` (rebuilt, tectonic, clean).
Regenerated (gitignored, not tracked): `dynare/D26_oos_results.txt`.
Not touched: `dynare/au_pac.mod`, `run_forecast.m`, `forecast_currentvintage.m`, IRF pins,
all Tier-3 gates.
Logs: `research/model_build/ll_production/stages012_2026-07-25/run_backtest_mh.log`, `run_d26.log`.
