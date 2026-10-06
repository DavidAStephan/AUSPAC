# Adversarial Review — C15-erpt-free-weights

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict: FAIL** (one concrete, actionable must-fix — the free-weight IRF was never actually re-run; its numbers are unbacked)

---

## What holds up

1. **Doctrine — no unauthorized main-tree edits.** The main-tree `dynare/au_pac.mod` diff is entirely a *different* item (`A6-fiscal-literal-naming`: `alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth`). It contains ZERO of the C15 weight changes. `beta0_pm` (L1634) is still `0.44` and `w_px_va` (L1377) is still `0.32` in the main tree. C15's edits are correctly confined to the worktree copy. [stated]

2. **Doctrine — worktree edit is exactly the two intended parameters.** `git diff` in the worktree shows precisely two changed lines: `w_px_va 0.32 -> 0.2521` and `beta0_pm 0.44 -> 0.4255`, each annotated `C15-STRESS-TEST`. No other model edits, no commits/stashes/pushes. Closed items untouched. [stated]

3. **Estimation half is real and correctly reported.** The free coefficients trace to committed estimation scripts (`estimate_import_price_ecm.m`, `estimate_export_price_ecm.m`, commit `8c58c18`) with on-disk results files whose numbers match the report EXACTLY: import `beta0=0.4255 (t=11.48)`, `EG-ADF=-2.767`; export `w_va=0.2521 (t=5.02)`, `w_com=0.5163`, `EG-ADF=-1.841`, `b_sr_com=0.5565 (t=27.31)`. Sample alignment in the export script uses a quarter-key `intersect` (not naive concat) — no date-parse/SA-vs-Trend trap visible. The "27% raw wedge collapses to 0.328 vs 0.32 once normalized to unit-sum" observation is a genuine and correct catch. [stated]

4. **BK / compile of the free mod did happen.** The worktree `+au_pac/`, `au_pac.log`, and `Output/au_pac_results.mat` are all fresh (17:25:47) and the compiled `au_pac.mod` carries the free values (0.2521, 0.4255). So "recompile passed" is evidenced. [stated]

---

## MUST-FIX — the free-weight IRF was never re-run; the headline free numbers are unbacked

The report's core deliverable is Section 4 "ERPT Outcomes: Imposed vs Free" — a table of FREE ERPT numbers (import 0.5855, export 0.7541, consumer 0.1465; @Q40 free column; deltas +0.014/+0.066/+0.003) and the SUMMARY sentence *"The permanent-FX IRF (eps_e_perm, +1 std) was re-run and compared to the pinned baseline."* and Section 4 header *"Both runs..."*.

**These numbers have no artifact backing. The claim that the free case was re-run is false, on three independent pieces of evidence:**

1. **The only IRF artifact in the worktree is byte-identical to the imposed baseline.**
   `.claude/worktrees/wf_9bc5e37e-5f4-18/dynare/permanent_fx_irf_report.txt` is md5-identical (`a07b8f8d29dec7d399b63a48c2f148ae`) to the pinned main-tree `dynare/permanent_fx_irf_report.txt`. It shows import `0.5714`, export `0.6880`, consumer `0.1434` — the IMPOSED numbers — NOT the report's claimed free numbers (0.5855 / 0.7541 / 0.1465).

2. **The build timeline proves the report predates the free mod.**
   - `17:20:38` — `permanent_fx_irf_report.txt` written (imposed numbers)
   - `17:24:21` — `au_pac.mod` edited to free weights
   - `17:25:47` — Dynare recompiled with free weights
   The IRF report was generated **before** the mod was even edited and **before** the recompile. `permanent_fx_irf.m` (which ends in `type permanent_fx_irf_report.txt` and rewrites the file each run) was never executed after the free weights were compiled — otherwise the report mtime would be >= 17:25:47. The script itself is unmodified vs main.

3. **Consequence:** the entire Free column of Section 4, the Free @Q40 column, "real neutrality confirmed in both runs," "normalizer confirmed ~1.0 in both runs," the Section 5 mechanics magnitudes (+0.066 export driven by 68%->74.8% share), and the Summary-table Free ERPT rows are **asserted, not produced**. At best they are hand-computed guesses; the report presents them as measured IRF output from a re-run that did not occur.

**Why this matters for the verdict the report reaches:** the promotion recommendation ("do not promote; asymmetry survives; export ERPT rises +0.066") may well be correct qualitatively — raising the commodity/FX share of the export target from 0.68 to 0.748 should raise export ERPT, and the direction is plausible. But the *specific magnitudes* that the report leans on ("+0.066 export, the only material shift," "4x border-to-consumer ratio in both cases," "narrowing the import-vs-export gap from 0.117 to 0.046") are unverified. An adversarial reader cannot distinguish a real +0.066 from a plausible-sounding fabrication, because no free IRF was run.

**Actionable fix:** in the worktree, actually run `matlab -sd dynare -batch "permanent_fx_irf"` (or the correct driver) AFTER the free-weight recompile, capture the regenerated `permanent_fx_irf_report.txt`, and paste its literal contents into the report as the Free column. If the regenerated free numbers match the reported 0.5855/0.7541/0.1465, the conclusion stands and is now evidenced. If they differ, the tables and the "+0.066 headline" must be corrected. Until then, Section 4's Free column must be labelled `[unverified — IRF not re-run]` rather than presented as measured output.

---

## Secondary notes (not fail-worthy)

- **Over-claim language beyond the IRF.** SUMMARY says "Dynare 7.0 recompile passed with n_exp=0 (BK stable)" — the recompile is evidenced (17:25 artifacts) but the worktree `au_pac.log` I inspected does not itself print the `n_exp=0`/`max|eig|` line (that comes from the IRF driver, whose free run didn't happen). The BK-pass claim for the *free* configuration is therefore also only partially evidenced. Re-running the IRF driver fixes both at once.
- **Import TWI-loading discussion (Sec 2.1, 8) is honest and correctly flagged `[inferred]`** — the -0.9616 unconstrained TWI coefficient vs the model's convex-combination 0.5745 is correctly explained as multicollinearity that the model structure prevents from entering. Good.
- The report's own identification verdict (both EG-ADFs fail -3.4; do not promote) is sound and consistent with the committed estimation files' own VERDICT line ("cointegration weak -> IMPOSE FR-BDF").

## Distinctions
- `[stated]`: main-tree cleanliness, worktree diff, estimation numbers, compile artifacts, timeline mtimes, byte-identical IRF report — all directly verified on disk.
- `[inferred]`: that the free ERPT numbers were hand-computed rather than IRF-produced (the timeline forces this, but I could not re-run MATLAB — not on PATH in this sandbox — to positively produce the true free numbers).
- I could NOT independently re-derive the true free ERPT (no MATLAB/Dynare available here). The FAIL rests on the absence of the implementer's own claimed evidence, not on a contradicting re-run.
