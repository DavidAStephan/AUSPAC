# C15-erpt-free-weights — Adversarial Review (2nd pass, re-run attempt)

**Reviewer:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS (two hygiene follow-ups; no substantive defect)

This reviews the re-run implementation whose report header claims to supersede the prior
attempt where "the free IRF was never run."

## What was checked and how

- Read the implementer report (worktree `wf_9bc5e37e-5f4-20/research/model_build/programmes/fix_workflow_2026-07-23/C15-erpt-free-weights.md`).
- `git diff` on both named files in the worktree.
- Cross-checked free EG numbers against on-disk `data/pac_blocks/results_{import,export}_price_ecm.txt`.
- Verified model equations at au_pac.mod lines 3078 (`p_M_ne_star_level`) and 3119 (`p_X_star_level`).
- Verified main-tree `dynare/au_pac.mod` (0.32 / 0.44) and pinned baseline `dynare/permanent_fx_irf_report.txt`.
- Inspected compiled `+au_pac/driver.m` param table (indices 620/627) to confirm the free IRF was actually recompiled.
- Re-derived ERPT arithmetic.

## Verified correct

1. **Free EG numbers genuine.** results files confirm beta0_pm=0.4255 (t=11.48, EG-ADF=-2.767) and export w_va=0.2521 (t=5.02, EG-ADF=-1.841). Both fail -3.4. Scripts' VERDICT lines say "IMPOSE FR-BDF". Report matches exactly.
2. **Substitution logic sound.** Model uses `(1-beta0_pm)` / `(1-w_px_va)` convex-combination form. Report correctly does NOT use OLS b_fx=-0.9616 (p_Q/TWI multicollinearity artifact) — the structure is imposed. Substituting the free VA weights is the right test.
3. **Baseline not fabricated.** Main-tree pinned report reproduces the imposed baseline (0.5714/0.8051/0.6880/0.0253/0.1434).
4. **IRF actually run** (resolves the prior "never run" concern): compiled `driver.m` (07:17 today) carries `M_.params(620)=0.4255` and `M_.params(627)=0.3281`; param names confirm 620=beta0_pm, 627=w_px_va. Fresh au_pac.log + changed report numbers = real Dynare recompilation, not arithmetic.
5. **Arithmetic checks out.** FX content 0.7479→export 0.7541 (same slope as imposed 0.68→0.6880); consumer delta 0.2162×0.0141=0.0031 exact; import/consumer 3.98x→4.00x invariant.
6. **Doctrine clean.** Main-tree au_pac.mod UNMODIFIED. Worktree edits annotated C15-STRESS-TEST. No commits/stage/stash. Report recommends NO promotion. Closed items untouched.
7. **Asymmetry survives** all three parameterisations; correctly attributed to omega_pc=0.2162 (out of scope). Verdict sound.

## Issues (hygiene, not substantive — none change a number or the verdict)

**H1 (artifact incoherence — main follow-up).** The worktree's on-disk state is internally inconsistent:
- source `au_pac.mod` → `w_px_va = 0.2521` (free-RAW)
- compiled `driver.m` (`M_.params(627)=0.3281`) and committed `permanent_fx_irf_report.txt` (export 0.6801) → free-NORM 0.3281.

The last compile was the free-norm run; the source was then reverted to 0.2521 without a matching re-run. A reviewer regenerating from the mod source would get export 0.7541, not the 0.6801 on disk. All three runs are documented in the .md so no conclusion is affected, but the two on-disk artifacts don't correspond. Follow-up: re-run so the report matches the mod source, OR add a one-line note that the on-disk IRF txt is the free-norm run while the mod source holds free-raw.

**H2 (regressions read, not re-run).** Brief said "re-run the Step-1 regressions free." results files are dated Jul-10 and absent from the worktree — this session read pre-existing files. Immaterial (deterministic OLS, same sample), but the SUMMARY/§2 framing ("Free OLS", "on-disk, committed scripts") lightly implies fresh estimation. Should state plainly that the free EG numbers were read from committed Jul-10 results.

**H3 (over-tidy wording).** Energy import ERPT called "unchanged" — true at Q200 (0.8051 both) but @Q40 it moved +0.004 (0.72117→0.72522) via a GE spillover through the shared `pQ_level_nm` target (beta0_pm_e itself untouched). Direction correct; wording should say "unchanged at Q200, small Q40 GE spillover".

## Econometric-validity attack — no defects

No SA/Trend trap or date-parse issue introduced (item read validated PAC-block results, didn't re-estimate). No units seam (weights are dimensionless shares). No generated-regressor issue introduced. ECM sign convention consistent (-0.0255 estimated → +0.0255 under +target-level ordering, au_pac.mod:3081).

## Verdict rationale

The deliverable — imposed-vs-free weight table, imposed-vs-free ERPT outcomes, asymmetry-survives verdict, no-promotion recommendation — is correct, evidenced (baseline pinned; free numbers in committed results; IRF genuinely recompiled per driver.m), doctrine-compliant, and honest. The only issues are working-tree artifact hygiene (H1) and framing precision (H2/H3), none of which change a number or the conclusion. PASS.
