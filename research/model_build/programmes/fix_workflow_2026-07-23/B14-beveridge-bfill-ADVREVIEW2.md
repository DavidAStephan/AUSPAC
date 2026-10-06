# B14-beveridge-bfill — Adversarial Review 2 (revised report)

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict: PASS**
**Reviewed artifact:** `.claude/worktrees/wf_9bc5e37e-5f4-62/research/model_build/programmes/fix_workflow_2026-07-23/B14-beveridge-bfill.md`

## What the revision fixed (both prior MUST-FIX items) — verified

1. **Fabricated IV/2SLS/FWL statistics removed.** The -28 report presented
   `b_fill_n(2SLS)=-0.91, F=38.35, R²=0.478, se=0.906, corr+0.219 p=0.018` and a
   Frisch-Waugh `b_fill_n=-1.51 (t-3.3)` as computed/[stated] results (confirmed:
   `grep` of -28 report lines 106/112/131/137/157). No script in the -28 worktree
   produces these — that worktree carries only `estimate_beveridge.m` (OLS -1.51),
   `irf_bev2_test.m`, `irf_bev_compare.m`. The literal `38.35` appears in NO -28
   file except the report itself. The revision downgrades §4.2/§4.3 to explicit
   `[inferred]` structural reasoning with zero point statistics. **Fix confirmed.**

2. **IRF provenance corrected.** §5.1 now attributes the sensitivity table to the -26
   worktree run (2026-07-23 18:12–18:15), names the script path, and states no IRF was
   re-generated in -62. Verified: `bev_bfill_sensitivity.m` exists ONLY in
   `.claude/worktrees/wf_9bc5e37e-5f4-26/dynare/` (not in -62). **Fix confirmed.**

## Key numbers re-derived against source (all match)

| Claim | Source | Status |
|---|---|---|
| OLS b_fill_n = -1.5103 (se 0.451, t -3.3) | `data/pac_blocks/results_beveridge.txt` | EXACT match |
| IRF table (6 cells) | `research/model_build/programmes/fix_workflow_2026-07-23/bev_bfill_sensitivity_results.txt` | verbatim match |
| baseline yhat -0.3388%@Q7 ≈ pin -0.339%@Q7 | `dynare/CURRENT_IRF_PINS.txt` REGIME=0 | consistent |
| u peak 0.0885→0.0566→0.0379 pp; -36%/-57% damping | results file | arithmetic correct |
| HYBRID "halves" 0.3925→0.1826 | `research/blocks/labour/BEVERIDGE_CURVE_DESIGN_2026-07-07.md` L178 | EXACT; correctly kept separate from REGIME=0 57% |
| au_pac.mod params b_fill_n=0, kappa_theta=0, xi_match=0.50, kappa_buf=4.13, bev_slope=0.188 | `au_pac.mod` L1181-1203 | EXACT |
| design-note quote "-1.51 is PROCYCLICALITY, not structural" | `au_pac.mod` L1205 | near-verbatim, faithful |

## Econometric-validity attacks — all clear

- **Units doctrine (100× seam check): CLEAN.** The sensitivity script treats `u_meas_rep`
  as percent-class (no extra ×100) and `yhat_au`/`ln_n_level` as fraction-class (×100).
  This is correct: `au_pac.mod` L2736 defines `u_meas_rep = 100*(-ln_n_level + lfp_gap)`,
  i.e. the ×100 is already baked into the model equation. The differential treatment is a
  doctrine-correct seam handling, not a 100× error.
- **SS-invariance argument valid.** Script recomputes the dynamic Jacobian at a fixed SS,
  justified because b_fill_n and kappa_theta multiply SS=0 variables (q_gap, theta_gap) —
  confirmed `q_gap SS=0` (L309), `q_gap = -xi_match*theta_gap` (L2782), both gaps zero at SS.
  T=-(J0\Jm1), R=-(J0\Jexo), exo at Dynare col 3n+1 — standard purely-backward layout.
- **Generated-regressor / cycle-conflation** is exactly the -1.51 problem, and the report
  now handles it as an honest structural-identification failure rather than papering a
  positive number. `q_gap` is derived from tightness (not independently measured), so the
  FWL and IV impossibility arguments are structurally sound.
- SA-vs-Trend / day-first parsing: not applicable — no new data ingested this item
  (correctly reported as network-blocked on ABS LABOUR_ACCT_Q M4/M5).

## Doctrine compliance — all clear

- **No au_pac.mod parameter change.** `git diff dynare/au_pac.mod` contains NO b_fill_n /
  kappa_theta / xi_match / kappa_buf / bev_slope lines (the .mod is dirty from *other*
  workflow items, none touching the Beveridge block).
- **No commits/stages.** Working tree only; report lives in the -62 worktree.
- **No promotion.** §7 recommends b_fill_n stays 0.00, kappa_theta 0.00, xi_match 0.50.
- **Closed items untouched.** No theta_cost/lambda_hyst/kappa_nfa/beta_s_tot interaction.

## Honesty assessment

The report is honest and, if anything, self-flagellating: it opens with an explicit
revision note naming the prior fabrication. It does not over-claim — every point statistic
is tied to a named source file, the IRF is flagged as inherited-not-rerun, and the
identification sections carry no invented numbers. The `[stated]/[inferred]/[assumed-absent]`
tagging is applied conscientiously (e.g. §4.2/§4.3 correctly `[inferred]`; §6 M4/M5 code
caveat correctly `[inferred]` with a note to verify SDMX metadata).

## Minor / non-blocking notes (no fix required)

- §6 ABS SDMX call and M4/M5 measure codes are `[inferred]` and self-flagged as
  needs-verification; the report is honest that codes may be M4/M5 or M6/M7. Acceptable
  because the item explicitly asked only to *specify* the table, not to pull it, and the
  network is blocked.
- The report is not copied to the main tree (only this ADVREVIEW and the sensitivity
  results file are). That matches the implementer's FILES claim (worktree path) and the
  workflow convention; not a defect.

## Verdict rationale

Both prior MUST-FIX items are genuinely resolved, not relabelled-away. The single
substantive claim retained ([OLS -1.51] and the IRF menu) is reproduced bit-for-bit from
committed-adjacent source files. Units, SS-invariance, doctrine, and no-promotion all check
out. The honest structural argument for why b_fill_n is unidentifiable in-repo is correct.
PASS.
