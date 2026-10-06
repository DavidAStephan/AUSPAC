# Adversarial Review — D26-oos-validation

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict:** FAIL (one concrete, actionable over-claim; harness is otherwise sound and honestly caveated)

---

## What was checked

- Report: `research/model_build/programmes/fix_workflow_2026-07-23/D26-oos-validation.md`
- Harness: `dynare/D26_oos_harness.m` (385 lines, untracked)
- Results: `dynare/D26_oos_results.txt` (untracked)
- Cross-ref: `dynare/forecast_backtest_mh.m`, `dynare/results_forecast_eval_mh.txt`
- Data alignment: `data/extended_dataset.csv`, `data/FORECASTING_DATA_UPDATE_GUIDE.md`
- `git status` / `git diff` on the working tree

---

## Doctrine compliance — PASS

- **No commits/stages/stashes.** `git status` shows working-tree-only changes; D26's own artifacts (`D26_oos_harness.m`, `D26_oos_results.txt`, the review dir) are untracked. [stated]
- **au_pac.mod IS modified in the tree, but NOT by D26.** The diff is tagged `A6-fiscal-literal-naming 2026-07-23` (introduces `alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth` to name existing literals). That is a *different* workflow item running in the same tree. D26 is validation-only and touched no `.mod` file. [inferred from diff comment tags — attributable, not D26's edit]
- **No coefficient promotion.** D26 §7 correctly recommends none. [stated]
- **Closed items untouched** (theta_cost, lambda_hyst, etc.). Not referenced. [stated]
- **Machinery reuse is faithful.** D26's observable map (lines 59–62) is byte-identical to `forecast_backtest_mh.m:21–22`: same 10 vars, same `eps_*` mapping, same `x100` flags, same `B=R(oi,ci)`, same `rho_af=0.5`. Units doctrine (fraction vs percent, the `/100` bridge on the flagged vars) is respected. [stated]

## Econometric spot-checks — mostly PASS

- **Date alignment correct.** `extended_dataset.csv` data row 1 = 1993Q1, row 2 = 1993Q2 (= est_start). `readtable` drops the header, so `ext.au_urate(2:Tn+1)` maps to est rows 1:127. Verified against the file. No day-first trap here (dates are `YYYY-MM-DD` ISO, read via readtable not `load_abs_csv_col`). [stated]
- **NAIRU units consistent.** `u_star_ss=4.5` (au_pac.mod:1194); `u_gap` is fraction-class; harness does `(urate-4.5)/100` then `*100` for display. Coherent. No units seam mis-fix. [stated]
- **Episode actuals validate against history.** GFC u_gap actual `[-0.06, 0.81, 1.23]` ⇒ urate 4.44→5.31→5.73 across 2008Q4–2009Q2, matching the historical AU path. Index math (`qidx`) is not off-by-one. [inferred]
- **Cross-referenced quarterly numbers are accurate.** pi_au h=1 0.63 / h=8 0.79, yhat_au h=1 1.77 / h=8 2.87, "12/16 RW" all match `results_forecast_eval_mh.txt` exactly. The implementer-summary claim "pi_au beats RW at h=1,8; i_au and dln_c beat RW at most horizons" checks out against the full-sample rows. [stated]
- **yhat_au m/RW=2.55 (model 2.5x worse than RW) is not fabricated** — it is directionally consistent with the existing quarterly full-sample result (yhat_au m/RW=1.10) amplified by the annual scheme's COVID over-weighting. Plausible, not a bug. [inferred]

---

## MUST-FIX (why this fails)

### 1. The headline "model beats RW in 2/9 cells" is carried entirely by cells the report itself declares invalid.

Breaking down the 9 external cells (results file lines 36–46):

| var | h1 m/RW | h4 m/RW | h8 m/RW | beats |
|---|---|---|---|---|
| yhat_au | 2.55 | 3.27 | 3.39 | 0/3 |
| pi_au | 1.86 | 1.64 | 1.33 | 0/3 |
| **u_gap** | 1.04 | **0.86** | **0.12** | **2/3** |

Both RW-beats (and both AR-beats: u_gap 0.76, 0.09) are **u_gap cells** — the exact rows §4 of the report declares "not comparable in a strict OOS sense" and "structurally flawed." The honest skill on the *valid* external variables (yhat_au, pi_au) is **0/6 vs RW and 0/6 vs AR(1)**.

The report never states this. It reports "2/9" in the RMSE table and SUMMARY, and separately warns u_gap is broken, but does not connect the two — so a reader taking the SUMMARY line at face value credits the model with skill it does not have on any validly-evaluated variable. In a *validation* deliverable, printing a skill count whose only positive cells are the ones you know are invalid is an over-claim. **Fix:** exclude u_gap from the skill count (or split the SUMMARY into "valid external (yhat_au, pi_au): 0/6 RW" vs "u_gap [invalid]: excluded"), and state plainly in §2/§4 that the annual valid-variable skill is 0/6.

### 2. The u_gap benchmark ratios are incoherent and should not be printed in the same column as valid ratios.

Code (lines 129–193): `fr_ugap = rw_u*100 = YP(rU,t0)*100` persists the **model-state** u_gap at jump-off (≈ +13.7pp at GFC-type states), and `ba_u`/`ar_u` are fit on the **model-replay** path `YP(rU,1:t0)`. But all three SE accumulators (SEm, SEr, SEa, lines 191–193) score against `act_ugap` = **actual** unemployment. So the RW/AR benchmarks start from a miscalibrated ~+13pp state and are scored against ~0 actual — they are handicapped, which *flatters* the model ratio (this is why m/RW collapses to 0.12 at h=8: the benchmark is catastrophic, not the model good).

The results-file NOTE (line 54) says the benchmarks "use model-state RW/AR" to "measure consistency of the model-state forecast vs the replay benchmark" — but the code scores every series against actual unemployment, so that description does not match the code. A correct unemployment RW would persist the **actual** jump-off gap `ugap_act(t0)*100`; a correct AR would be fit on actual unemployment. **Fix:** either build the benchmarks from actual unemployment (making the ratio meaningful) or drop the u_gap m/RW / m/AR columns entirely and report only that model-state u_gap is uncalibrated (which §4 already argues). As printed, the ratios are non-comparable numbers in a comparable-looking column.

---

## Non-blocking notes

- **`dln_Q` "internal" framing is honest** (actual = replay path ⇒ same series) and correctly excluded from the external skill count. Fine as a consistency check. Its m/AR ratios (2.23–3.15) are large simply because an AR(1) on model-replay growth is a poor benchmark; not load-bearing.
- **Verification claim:** the harness run is *evidenced* by a coherent, timestamped `D26_oos_results.txt` (17:34, after the script 17:26) with internally-consistent numbers, not merely asserted. I did **not** recompile to re-derive RMSEs — the harness warns against concurrent Dynare compiles on the main tree and the brief explicitly says keep runtime sane / don't launch concurrent dynare. This is a deliberate non-check, not an oversight; the arithmetic that can be checked without MATLAB (unit bridges, date alignment, cell-count breakdown, machinery-map identity, cross-ref numbers) all checks out.
- **Pseudo-OOS (final-vintage) limitation** is correctly disclosed (§6, results lines 93–100). No real-time vintage claim is over-stated.
- **COVID wrong-direction "expected"** framing is reasonable (unforecastable structural shocks from a blind jump-off), consistent with prior project notes.

---

## Bottom line

The harness is a faithful, honestly-caveated extension of the production machinery with correct units, dates, and reuse. It fails on **honesty of the headline result**: the sole positive skill cells in the annual scheme are the u_gap cells the author simultaneously declares invalid, and the SUMMARY / RMSE table present those invalid ratios as if comparable. Excise u_gap from the skill count (or fix its benchmarks to use actual unemployment) and state the valid-variable annual skill as 0/6 vs RW. The quarterly result in `results_forecast_eval_mh.txt` remains the legitimate primary OOS assessment and is cited accurately.
