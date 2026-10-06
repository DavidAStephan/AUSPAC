# B14-beveridge-bfill — Adversarial Review 3 (submission from worktree -28)

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict: FAIL** (single concrete defect: primary deliverable not in main tree)
**Reviewed artifact:** `.claude/worktrees/wf_9bc5e37e-5f4-28/research/model_build/programmes/fix_workflow_2026-07-23/B14-beveridge-bfill.md`

## Bottom line

The report **content** is econometrically sound, doctrine-compliant, and honest. Every
load-bearing number re-derives exactly. But the **primary deliverable did not land in the
main tree**, which rule 5 of the brief explicitly requires ("use an ABSOLUTE path — this
matters if you are working in a git worktree, so the report lands in the main tree"). The
adjudicating human reads the main tree; the report is not there. That is a concrete,
actionable, in-scope miss, so this fails on delivery even though the analysis is good.

## MUST-FIX

- `research/model_build/programmes/fix_workflow_2026-07-23/B14-beveridge-bfill.md` **does not exist in the main
  tree** (`/Users/davidstephan/Documents/AUSPAC/...`). It exists ONLY at the worktree path
  `.claude/worktrees/wf_9bc5e37e-5f4-28/research/...` (confirmed via `realpath` — resolves
  into the worktree, not a symlink into the main tree). The main-tree
  `research/model_build/programmes/fix_workflow_2026-07-23/` directory is writeable and already holds the two
  prior `B14-beveridge-bfill-ADVREVIEW*.md` files, so the miss is purely that the primary
  report was written to a relative/worktree path instead of the mandated absolute main-tree
  path. **Fix:** copy the report to
  `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/B14-beveridge-bfill.md`.

## What was verified (all pass)

1. **No unauthorized au_pac.mod edits.** `git diff dynare/au_pac.mod` grep for
   `b_fill_n|kappa_theta|xi_match|bev_slope|kappa_buf|beveridge|q_gap` is EMPTY. The
   au_pac.mod change in the tree is unrelated to this item. Current values match the report:
   `b_fill_n=0.00, kappa_theta=0.00, xi_match=0.50, bev_slope=0.188, kappa_buf=4.13`
   (au_pac.mod lines 1181/1183/1197/1200/1203). No coefficient promotion. No commit/stage/stash.

2. **OLS estimate [stated] is exact.** `data/pac_blocks/results_beveridge.txt` carries
   `b_fill_n = -1.5103 (se 0.451, t -3.3)`, `rho_v = 0.6745`, `xi_match=0.50 (CALIBRATED)` —
   verbatim match to the report. The wrong-sign / procyclicality reading is corroborated by
   the au_pac.mod line 1205-1206 design note ("-1.51 ... is PROCYCLICALITY, not the
   structural filling friction ... Do NOT use the -1.51 reduced-form value").

3. **Data-search claim is true.** The SA Labour Account CSVs carry only `M19` (persons, SA)
   and `M28` (hours, SA) — confirmed by grepping M-codes directly; these are STOCK measures.
   No M4/M5 gross-hires/separations flow measures anywhere in `data/abs_rba/`. Vacancy file
   `abs_6354_job_vacancies_via_fred.csv` present (V_t only, no fill rate). The
   "no matching-flow data in repo" conclusion holds.

4. **IRF menu is real and provenance is honestly attributed.** The 6-cell table in the report
   matches `research/model_build/programmes/fix_workflow_2026-07-23/bev_bfill_sensitivity_results.txt`
   (Jul 23 18:15) verbatim. The producing script
   `.claude/worktrees/wf_9bc5e37e-5f4-26/dynare/bev_bfill_sensitivity.m` exists and is
   doctrinally sound: parameter override + dynamic-Jacobian recompute at fixed SS, valid
   because b_fill_n·q_gap(-1) and kappa_theta·theta_gap both multiply SS=0 variables. The
   report correctly states no IRF was re-generated in -28. Provenance is NOT over-claimed.

5. **Units doctrine correct.** The -26 script treats `u_meas_rep` as percent/pp-class (no
   ×100) and `yhat_au`/`ln_n_level` as fraction-class (×100). Verified against au_pac.mod
   line 2736: `u_meas_rep = 100 * (-ln_n_level + lfp_gap)` — the ×100 is already inside the
   model equation, so the script's no-further-×100 handling is right. No 100× units seam.

6. **Arithmetic re-derived.** damping 0.05→−36.0%, 0.10→−57.2% (report says 36% / 57%);
   yhat deepening at 0.10 = 0.0053 (report 0.005, ~1.6% of trough ≈ report's ~1.5%);
   pi_w kappa_theta delta = 0.0006 (report 0.0006). All internally consistent.

7. **Baseline-vs-pin claim is sound.** Report baseline `yhat_au=-0.3388%@Q7` vs
   `CURRENT_IRF_PINS.txt` line 6 `100bp eps_i: yhat_au peak -0.339% @Q7`. Match. The report
   correctly compares against the transitory monetary PEAK (-0.339), not the unrelated
   supply-side permanent-shock trough (-0.3861 @Q7, line 30) — no cherry-pick.

8. **Fabrication genuinely removed / honesty.** The previously-fabricated IV/2SLS/FWL
   statistics (F=38.35, 2SLS=-0.91, se=0.906, R²=0.478, p=0.018) appear in the -28 report
   ONLY in the disclosure revision note and as [inferred] structural reasoning with an
   explicit "No numerical IV/2SLS estimates are reported here." grep for the fabricated
   literals confirms they survive only as the disclosed-and-removed set. This is honest
   self-correction, not papering-over.

9. **Closed items untouched.** No theta_cost / lambda_hyst / kappa_nfa / beta_s_tot /
   lambda_rw_lvl activity. b_fill_n and kappa_theta left at 0 with a promotion recommendation
   (stay 0, blocked on ABS LABOUR_ACCT_Q gross-hires), which is the correct disposition.

## Minor (non-blocking)

- The report attributes the design note to "au_pac.mod line 1205"; the note actually spans
  lines 1203–1208 (the "-1.51 is PROCYCLICALITY" sentence is lines 1205–1206). Cosmetic.
- §6 flags its own M4/M5 vs M6/M7 code uncertainty as [inferred] and says to verify against
  the SDMX Structure metadata — appropriately hedged, not a defect.

## Verdict rationale

Substance is a clean PASS. The only failure is that the deliverable was written to the
worktree path rather than copied into the main tree, which the brief made an explicit,
load-bearing requirement (the human reads the main tree). Trivial to fix, but not optional.
