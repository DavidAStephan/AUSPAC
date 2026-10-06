# Adversarial Review #3 — D26-oos-validation (independent re-verification)

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS

This is a fresh, independent review of the corrected D26 state (harness + results + report),
not a rubber-stamp of the two prior in-tree reviews. I re-derived the load-bearing numbers from
raw data where possible rather than trusting the prior reviews' assertions.

---

## Doctrine compliance — PASS

- **No commits/stages/stashes.** `git status` shows working-tree-only changes; D26 artifacts
  (`D26_oos_harness.m`, `D26_oos_results.txt`, the review dir) are untracked; results file is
  gitignored. [stated — verified via `git status`, `git check-ignore`]
- **au_pac.mod IS dirty in the tree but NOT from D26.** The `git diff HEAD -- dynare/au_pac.mod`
  is a var/parameter-declaration prune (removes `pv_c_aux`, `a_ib_pi`, `alpha_pcom`,
  `kappa_spread_LB`, `beta_px`, ...) attributable to other workflow items (A6/D27) sharing the
  tree. The D26 harness only *compiles* au_pac.mod (line 41, `dynare au_pac.mod -DREGIME=0`) and
  writes exclusively to `D26_oos_results.txt` (`grep -nE 'fopen|fprintf|fwrite|\.mod'` shows the
  only `fopen('w')` target is the results file, lines 240–391). D26 made no `.mod` edit. [stated]
- **No coefficient promotion.** §7 recommends none; validation-only exercise. [stated]
- **Closed items untouched.** `grep -niE 'theta_cost|lambda_hyst|kappa_nfa|beta_s_tot|lambda_rw_lvl'`
  over the harness and report returns nothing. Clean. [stated]

## Econometric re-derivation — PASS

- **Date alignment / no off-by-one (re-derived from raw CSV).** I initially flagged a suspected
  off-by-one but it was my own awk header-offset error. Correct chain, verified against
  `data/extended_dataset.csv`: data row 1 = 1993Q1 (one quarter pre-est-start, per harness line 86);
  `ugap_act = ext.au_urate(2:Tn+1)` maps data rows 2..128 → est-rows 1..127; est-row 1 = 1993Q2
  (confirmed by the `forecast_backtest_industry.m:36` "t=1 <-> 1993-04-01" comment). `qidx(2008,3)`
  = `(2008-1993)*4 + (3-2) + 1 = 62`; est-row 62 = 1993Q2 + 61q = **2008Q3** ✓. Jump-off is 2008Q3,
  not off by a quarter. [stated]
- **GFC actuals re-derived from raw urate.** `ugap_act(t0+h)` for h=1,2,3 → data rows 64,65,66 →
  dates 2008-10-01 / 2009-01-01 / 2009-04-01 → urates 4.441 / 5.307 / 5.729 → `(urate−4.5)` =
  −0.059 / 0.807 / 1.229 → matches the results file's `[-0.06, 0.81, 1.23]` exactly. [stated]
- **No day-first trap.** `extended_dataset.csv` dates are ISO `YYYY-MM-DD`, read via `readtable`
  (not `load_abs_csv_col`). No DAY-first hazard. [stated]
- **Units doctrine respected.** `u_star_ss=4.5` pp NAIRU; `(urate−4.5)/100` (fraction-class) then
  `*100` (pp display). The x100 flags in the observable map (col 3) and the fraction/percent bridge
  match `forecast_backtest_mh.m`. No coefficient-magnitude mis-fix. [stated]
- **Benchmark construction differs correctly by variable (re-read code).** For the VALID variables
  (yhat_au, pi_au) both RW (`rw_y=D2(k,t0)`) and AR (fit on `D2`) use **observed varobs data**, so
  their m/RW, m/AR ratios are coherent. For u_gap the RW (`rw_u=YP(rU,t0)`) and AR (fit on
  `YP(rU,1:t0)`) use the **model-state** path while the SE is scored against **actual** `ugap_act`
  (lines 131/125 vs 157/191–193). This confirms the report's §4 self-diagnosis is code-accurate:
  the u_gap ratios are incoherent (handicapped benchmark ⇒ artificially small ratio, e.g. m/RW=0.12
  at h=8). [stated]
- **Quarterly cross-ref numbers verbatim-accurate.** Every figure the report/results file cites from
  `results_forecast_eval_mh.txt` matches exactly: pi_au 0.6347/0.81 (h1), 0.7948/0.76 (h8);
  yhat_au 1.7724/1.10 (h1), 2.8658/1.00 (h8); i_au 0.0703/0.81; dln_c 3.3150/0.71; "12/16 RW,
  8/16 AR". [stated]

## Honesty — the prior over-claim is genuinely remediated, consistently

The REVIEW #1 must-fix (annual headline "2/9" carried entirely by cells the report itself declared
invalid) is corrected to **0/6 vs RW, 0/6 vs AR(1)** in all three artifacts, and the correction is
mutually consistent:
- Harness line 309 `for v = 1:2` (u_gap v=3 excluded from the skill count).
- Results file line 65 "0/6 cells ... AR(1) in 0/6" + WARNING block (57–63).
- Report §1 corrected headline, §2 "0/6", §2 CORRECTION NOTE, §4 full diagnosis, §6.3.
- The string "2/9" now appears ONLY inside explicit correction notes, never as a live claim.

The negative annual result is stated plainly and not spun; the quarterly 36-origin result is
correctly positioned as the more-powered primary OOS assessment. Pseudo-OOS (final-vintage, not
real-time) is disclosed with the correct revision-bias direction (large for HP-filter output gap,
small for CPI). COVID wrong-direction framing (unforecastable structural shocks from a blind
jump-off) is reasonable and consistent with project notes.

## Residual non-blocking notes (do NOT rise to fail)

1. **u_gap invalid ratios are still printed (fenced), not removed.** REVIEW #1 offered two clean
   fixes (rebuild RW/AR from actual unemployment, OR drop the columns); the implementer did neither
   cleanly. But the ratios are now (i) excluded from the skill count, (ii) fenced with a loud
   WARNING block in the results file, and (iii) tagged "INVALID" per-row in the report §2 and
   diagnosed fully in §4. A reader cannot reasonably be misled — every appearance carries a
   "do not cite" flag. Defensible disposition for a validation-only item; option (b) (dropping the
   columns) would be cleaner but is not required. Not blocking.

2. **"12/16 primary" is the full (COVID-included) sample.** The ex-COVID split is materially less
   favourable for yhat_au (m/RW 2.45/1.15/1.20/1.22, all >1). The report cites the full-sample
   figure the source file itself headlines and discloses the COVID sensitivity in §3. Framing
   nuance, not fabrication. Not blocking.

3. **Verification evidenced, not recompiled.** `D26_oos_results.txt` (timestamped, internally
   consistent, matches the report tables) evidences the run. I did NOT recompile: the brief warns
   against concurrent Dynare on the main tree, au_pac.mod is currently dirty (A6/D27), so a compile
   now would not reproduce the pinned run. Every MATLAB-free check (date/qidx alignment vs raw CSV,
   unit bridges, machinery-map identity, benchmark-source vs scoring-target, cross-ref transcription,
   the 0/6 cell breakdown) passes. Justified non-check.

## Bottom line

D26 is a faithful, honestly-caveated extension of the production forecast machinery with correct
units, dates (re-derived from raw), and machinery reuse. It makes no unauthorized au_pac.mod edit
and no coefficient promotion; closed items are untouched. The one prior blocking over-claim is
genuinely and consistently remediated to the honest 0/6, with the quarterly result correctly framed
as primary. The residual u_gap-ratios-printed-but-fenced and full-vs-ex-COVID framing items are
transparently documented and do not constitute over-claims. The actionable gap (u_gap needs an 11th
observable for a valid labour-market OOS) is correctly identified and left for future work. PASS.
