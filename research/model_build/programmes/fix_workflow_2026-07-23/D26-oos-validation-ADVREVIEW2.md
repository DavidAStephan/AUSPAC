# Adversarial Review #2 — D26-oos-validation (post-correction state)

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict:** PASS (the prior in-tree REVIEW's must-fix has been genuinely remediated; residual non-blocking notes below)

---

## Context: this is a re-review of the CORRECTED state

An earlier in-tree adversarial review (`D26-oos-validation-REVIEW.md`, 18:30) FAILED the item
because the annual-scheme headline "model beats RW in 2/9 cells" was carried entirely by the three
`u_gap` cells that §4 of the same report declared structurally invalid. The implementer then
corrected the harness (`D26_oos_harness.m`), the results file (`D26_oos_results.txt`, re-run 18:44),
and the report (`D26-oos-validation.md`) so all three now state the honest **0/6 vs RW, 0/6 vs AR(1)**
on the validly-evaluated external variables (yhat_au, pi_au). I reviewed the current corrected state.

---

## Doctrine compliance — PASS

- **No commits/stages/stashes.** `git status` shows only working-tree changes. D26's own artifacts
  (`D26_oos_harness.m`, `D26_oos_results.txt`, the review dir) are untracked. [stated]
- **au_pac.mod IS modified in the tree, but NOT by D26.** `git diff dynare/au_pac.mod` is a
  var/parameter-declaration prune + literal-naming change tagged `A6-fiscal-literal-naming` and
  `D27 NOTE (2026-07-23)` — different workflow items sharing the tree. The D26 harness only
  *compiles* au_pac.mod (line 41, `dynare au_pac.mod -DREGIME=0`); it contains no write to any
  `.mod` file (only `fopen`/`fprintf(fid,...)` to `D26_oos_results.txt`, lines 240–391). D26 did not
  edit the model. [stated — verified by diff-attribution grep]
- **No coefficient promotion.** §7 correctly recommends none; this is a validation exercise. [stated]
- **Closed items untouched.** theta_cost / lambda_hyst / kappa_nfa / beta_s_tot etc. not referenced. [stated]
- **Machinery reuse is faithful.** The observable map (lines 59–62) is byte-identical to
  `forecast_backtest_mh.m:21–22`: same 10 vars, same `eps_*` mapping, same x100 flags, same
  `B=R(oi,ci)`, same `rho_af=0.5`, same add-factor recursion `yf=T*yf+R*(rho_af^h)*uvT`. Units
  doctrine (fraction/percent, the /100 bridge on flagged vars) respected. [stated]

## Econometric spot-checks — PASS

- **Date alignment correct, no day-first trap.** `extended_dataset.csv` dates are ISO
  `YYYY-MM-DD` (`1993-01-01`), read via `readtable` (not `load_abs_csv_col`), so no day-first hazard.
  Row 1 = 1993Q1, row 2 = 1993Q2 = est_start; `ext.au_urate(2:Tn+1)` maps to est rows 1:127. [stated]
- **qidx indexing verified against raw data.** GFC u_gap actuals `[-0.06, 0.81, 1.23]` at
  2008Q4/2009Q1/2009Q2 correspond to raw au_urate `4.441 / 5.307 / 5.729` (extended_dataset.csv
  rows 65–67), i.e. `(urate-4.5)` = `-0.06 / 0.81 / 1.23`. Exact match. Jump-off 2008Q3 (row 64,
  urate 4.185) → h=1 is 2008Q4. No off-by-one. [stated]
- **NAIRU units consistent.** `u_star_ss=4.5` pp; harness does `(urate-4.5)/100` (fraction) then
  `*100` (pp) for display. No units seam mis-fix. [stated]
- **Benchmarks for the VALID (headline) variables are coherent.** RW persists the jump-off *actual*
  `D2(k,t0)` and AR(1) is fit on the *actual observed* `D2` series — identical construction to the
  vetted `forecast_backtest_mh.m` (lines 54–62). For yhat_au and pi_au (both varobs) these are
  actual observed data, so the m/RW and m/AR ratios are meaningful. [stated]
- **Cross-referenced quarterly numbers transcribed accurately.** pi_au h=1 0.6347/0.81, h=8
  0.7948/0.76; yhat_au h=1 1.7724/1.10, h=8 2.8658/1.00; i_au h=1 0.0703/0.81; dln_c h=1 3.3150/0.71;
  "12/16 RW, 8/16 AR" — all match `results_forecast_eval_mh.txt` exactly. [stated]

## Honesty — the prior over-claim is remediated

The earlier FAIL was on the annual headline. It is now corrected consistently in three places:
- `D26_oos_harness.m` line 309: `for v = 1:2` (u_gap v=3 excluded from the skill count).
- `D26_oos_results.txt` line 65: "model beats RW in 0/6 cells, AR(1) in 0/6" + WARNING block
  (lines 57–63) flagging the u_gap ratios as structurally invalid.
- Report §2 CORRECTION NOTE + §2 "Valid-external skill: 0/6 / 0/6" + §4 full diagnosis.

The negative headline (0/6) is now stated plainly and is not spun as a validation pass. This is
honest reporting of a genuinely unfavourable annual-scheme result, with the quarterly 36-origin
result correctly positioned as the primary (and more statistically powered) OOS assessment.

---

## Non-blocking notes (do not rise to fail)

1. **u_gap invalid ratios are still PRINTED (flagged), not removed.** The prior reviewer offered
   two fixes: (a) rebuild the u_gap RW/AR from *actual* unemployment, or (b) drop the u_gap m/RW /
   m/AR columns. The implementer did neither cleanly — the invalid ratios remain in the RMSE table
   (results lines 44–46) but are now excluded from the skill count and fenced with a WARNING block
   and per-row "INVALID" tags in the report. This is defensible (the raw RMSE_model column is the
   interpretable output, and the ratios are transparently labelled non-comparable), but a stricter
   fix would build the u_gap RW from `ugap_act(t0)` so the column is meaningful rather than fenced.
   Left as a documented apparatus gap in §4/§7 (11th observable `u_meas_bev`), which is the right
   disposition for a validation-only item. Not blocking.

2. **"12/16 primary" is the FULL (COVID-included) sample.** The report leans on the full-sample
   12/16 count. The ex-COVID split in `results_forecast_eval_mh.txt` is materially less favourable
   for yhat_au (ratios 2.45, 1.15, 1.20, 1.22 > 1 at h=1/2/4/8). The report does not misstate this
   (it cites the full-sample figure, which the reference file itself headlines), but a reader should
   note the primary count is the COVID-included one. Framing nuance, not fabrication.

3. **Verification is evidenced, not merely asserted.** `D26_oos_results.txt` exists (7415 bytes,
   18:44) with internally-consistent numbers and matches the report's tables. I did NOT recompile —
   the brief says keep runtime sane / do not launch concurrent Dynare on the main tree, and
   au_pac.mod is currently dirty (A6/D27 edits) so a compile now would not reproduce the pinned run
   anyway. Every check available without MATLAB (unit bridges, ISO-date alignment, qidx-vs-raw-data,
   machinery-map identity, cross-ref transcription, the 0/6 cell breakdown) passes. This is a
   deliberate, justified non-check.

4. **dln_Q "internal" framing is honest** (actual = same replay path) and correctly excluded from
   the external skill count.

5. **Pseudo-OOS (final-vintage, not real-time) limitation** is correctly disclosed (§6), with the
   revision-bias direction (large for HP-filter output gap, small for CPI) stated. No real-time claim
   is over-stated.

---

## Bottom line

The D26 harness is a faithful, honestly-caveated extension of the production forecast machinery with
correct units, dates, and reuse; it makes no unauthorized au_pac.mod edit and no coefficient
promotion. The one prior blocking issue — an annual headline carried entirely by cells the report
declared invalid — has been genuinely remediated across code, results file, and report to the honest
0/6. The residual items (u_gap ratios printed-but-fenced; full-sample vs ex-COVID framing) are
transparently documented and do not constitute over-claims. PASS.
