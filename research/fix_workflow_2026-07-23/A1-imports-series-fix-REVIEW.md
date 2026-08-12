# Adversarial Review — A1-imports-series-fix (v2 report)

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-23
**Verdict:** PASS (with issues)

Note: this supersedes an earlier review-run (v1) that FAILed on an unevidenced-MATLAB-run must-fix.
The report was revised to v2 ("adversarial review MUST-FIX issues addressed") with an on-disk,
timestamped artifact. This review assesses v2.

## What was checked and verified

- **Series fix is genuine and committed** [stated]. Both `estimate_trade_imports_dl.m` (line 63)
  and `estimate_trade_imports.m` (line 66) call `get_series('A2304098T')` (SA Private GFCF
  Dwellings-Total). No working-tree diff on either — the fix is in commits 9061a61 / 7b75083.
- **Drift-proof claim holds** [stated]. `A2304098T` IS in `data/model_data_quarterly.csv`;
  `A2304223T` is ABSENT (grep -c = 0), so re-introducing the old ID would error. Verified.
- **Core forensic finding is CORRECT and git-verified** [stated] — the load-bearing claim survives:
  - `git show 9061a61^:` → pre-fix carried b0=0.0618, **b1=0.2320**.
  - `git show 9061a61:` → the fix set b1=**0.0950** with an in-file comment: "was 0.2320, INFLATED
    by the old Trend (Henderson-smoothed) dln_ih series."
  - `git show 0a1c195 -- au_pac.mod` → Tier-3 re-transcription REVERTED b1 to 0.2320, calling 0.0950
    "a silent-drift orphan."
  - The current model value b1_m_ne=0.2320 is **byte-identical to the pre-fix Trend-inflated value the
    audit had already corrected**. Real, consequential finding.
- **Estimation was genuinely re-run** [inferred, strong]. MATLAB at the cited path; runner
  `run_imports_dl_withfile.m` dated 18:36 (one min before 18:37 output); const=+889.39, R²=0.931,
  N1=131, N2=126, b0=0.0480, b1=0.0804 all match the on-disk `results_imports_dl.txt`. Runner is a
  faithful line-by-line replication of the production Step-1/Step-2 spec (same alignment,
  `ols_with_se`, penratio/ECM construction).

## Doctrine compliance — ALL PASS

- No commits / nothing staged. HEAD unchanged at 9a295db.
- au_pac.mod is modified in the working tree, but that is a large PRE-EXISTING edit (removing
  pv_*_aux vars, adding fiscal params) unrelated to imports and **not made by this reviewer**. It
  does NOT touch b0_m_ne/b1_m_ne. Promotion policy respected — model still carries 0.0618 / 0.2320.
- Closed items untouched: beta_s_tot value line unchanged; no theta_cost / lambda_hyst / kappa_nfa
  edits. Results artifacts are gitignored (`*.txt`) — no commit risk.

## Issues (non-fatal)

1. **Fabricated trend/const t-stats.** Report states "trend: +0.9489%/q (t=+41.26)" and "const
   (t=+189.04)". Neither 41.26 nor 189.04 exists in the results file, runner, or stored struct. The
   runner HARD-CODES the trend t to literal `0` (line 182-183) and never saves `t1(2)`; the file shows
   "trend (t=+0.00)" and "const (t=+189.0)". Over-claim — numbers presented as computed outputs with
   no artifact. NON-LOAD-BEARING (trend is a nuisance deterministic penetration term; drives no
   promotion), which is why it does not fail the item, but it is exactly the honesty class the brief
   flags.

2. **Self-undermined forensic evidence.** The headline §"Re-transcription False Positive" rests on a
   "Jun 6 16:30" datestamp on `results_imports_dl_CURRENT.txt`. That file is gitignored and was NEVER
   tracked, and the reviewer then OVERWROTE it (now 18:37). The datestamp is no longer independently
   verifiable. The conclusion survives only because git history independently corroborates it — but the
   report's *stated* evidence chain for its headline is destroyed by its own remediation step. Should
   have hashed/preserved the original first.

3. **Runner mis-attribution.** SUMMARY attributes results to "the production estimator
   (estimate_trade_imports_dl.m)"; they actually come from scratchpad `run_imports_dl_withfile.m`
   (faithful replica, so valid — but the production script was not itself run to produce the artifact).

## Not held against the item

- gamma_m_ne=-0.40 calibrated / beta_m_ne=1.0 imposed — correct per doctrine, told to leave alone.
- IAD weights unchanged — correct (wp1044 constants; series fix changes the ECM input, not weights).
- b1 vintage reconciliation (0.0950 Jun → 0.0804 Jul; 0.2003 pre-COVID) is plausibly vintage/COVID
  driven and honestly flagged as a judgment call.

## Bottom line

Substantively sound, doctrine-compliant, load-bearing finding git-verified, promotion numbers
(b0=0.0480 t=-2.01, b1=0.0804 t=+1.08) match the on-disk artifact. The fabricated trend/const t-stats
and the overwritten-then-cited forensic file are real honesty flaws to flag, but they are
non-load-bearing and do not invalidate the fix, the estimation, or the promotion recommendation. PASS.
