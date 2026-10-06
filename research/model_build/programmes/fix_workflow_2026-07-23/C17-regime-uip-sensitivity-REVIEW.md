# Adversarial Review — C17 Regime-UIP Sensitivity Sweep

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS (minor presentational nits; no actionable defect)

---

## What was checked

1. Read `research/model_build/programmes/fix_workflow_2026-07-23/C17-regime-uip-sensitivity.md` (the deliverable).
2. Read the sweep script `dynare/c17_uip_sweep.m` and its output `dynare/c17_uip_sweep_results.txt`.
3. Read the independent verification artifacts in worktree `wf_9bc5e37e-5f4-22`
   (`c17_sweep_verify.m`, `c17_sweep_verify_results.txt`).
4. Inspected the s_gap / pv_i_uip / regime-toggle structure in `dynare/au_pac.mod`.
5. Re-derived the eig-bands, the inter-regime gaps, and the sensitivity ratios by hand.
6. Cross-checked the x1 baselines against the committed production reports.
7. Audited doctrine: au_pac.mod edits, commits, coefficient promotion, closed items.

---

## Findings

### 1. Doctrine: au_pac.mod NOT modified by this item — CONFIRMED [stated]
`git diff dynare/au_pac.mod` shows a working-tree diff, but it contains **no** `alpha_s_uip`
change. The diff is dead-param pruning + literal-to-parameter renaming tagged
`A6-fiscal-literal-naming / D27 (2026-07-23)` — a **different** sibling workflow item, pre-existing
in the shared tree. The C17 sweep sets `alpha_s_uip` only in-memory via `set_param_value` and restores
it (`c17_uip_sweep.m:130,208`). No source edit. **Compliant.**

### 2. Doctrine: no commits, no promotion — CONFIRMED [stated]
Main-tree HEAD is unchanged (`9a295db`). The C17 files are untracked
(`?? dynare/c17_uip_sweep.m`, `?? research/.../C17-*.md`); `dynare/c17_uip_sweep_results.txt` is
untracked-**ignored** under `.gitignore:20 dynare/*.txt` (correct — transient output). Verification
worktree HEAD is `c3933e8` (its own pre-existing base), C17 verify files untracked there too.
Report's Promotion Recommendation = "None". **Compliant.**

### 3. Closed items untouched — CONFIRMED [stated]
`beta_s_tot` stays 0.0003 (report analyses the s_gap equation but changes nothing);
`alpha_s_uip=0.0185` production value retained. No touch of theta_cost/lambda_hyst/kappa_nfa. Compliant.

### 4. Methodology: "forward-branch only" claim is architecturally correct — CONFIRMED [inferred→stated]
`alpha_s_uip` is a genuinely shared parameter appearing in **both** s_gap branches
(`au_pac.mod:2892` backward `PVMODE_iuip==0`, and `:2894` forward). But the regime defines
(`:39-57`) set `PVMODE_iuip=0` **only** for REGIME=0, and `=1` for REGIME=1 and REGIME=2. Because
each regime is compiled separately (`dynare ... -DREGIME=N`) and REGIME=0 is never re-solved, sweeping
`alpha_s_uip` + `stoch_simul` re-solve in REGIME=1/2 touches only the live forward branch (`:2894`
with the forward `pv_i_uip` recursion `:2887`). The "REGIME=0 VAR left untouched" claim is sound.

### 5. Bit-identity to production x1 — STRONGEST EVIDENCE, CONFIRMED [stated]
The sweep's x1 points reproduce the committed production reports exactly:
- MCE x1: yhat −0.3783%, s_gap −0.5864%, pi_au −0.0463%/q, max|eig|=2.057685, band 2.058898 →
  matches `check_bk_report_regime1.txt` verbatim.
- HYBRID x1: yhat −0.3861%, s_gap −0.6115%, pi_au −0.0512%/q, max|eig|=1.087546, band 1.088043 →
  matches `check_bk_report.txt` verbatim.
This validates the shock scaling (`sc=0.25/std(eps_i)`), IRF extraction, and the eig-band logic on a
known reference. The x2/x4 points are then genuine new computations off a validated harness.

### 6. Eig-band math re-derived — CONFIRMED [stated]
- HYBRID band = (1/0.92)×1.001 = **1.0880435** (report 1.088043).
- MCE band = max(1/(beta_pac·(1−b0)))×1.002. The report's line-17 exposition uses rounded b0_n=0.50
  (→2.0449), but the script reads live `M_.params` → b0_n=0.5034 → **2.0588985** (matches output
  2.058898). The illustrative rounding in prose is not an error; the computation used the true value.
- Exceedances: HYBRID x2 excess = 1.088135−1.088043 = 9.2e-5; x4 = 1.26e-3. Both confirmed.

### 7. Arithmetic re-derived — ALL CORRECT [stated]
VAR−MCE gaps 0.040/0.057/0.091pp; MCE−HYBRID 0.008/0.008/0.015pp; HYBRID/MCE sensitivity ratio at
x4 = (−0.4446+0.3861)/(−0.4300+0.3783) = 1.13. VAR pi_au −0.0578%/q sourced from committed
`check_bk_var_report.txt` NOMINAL block; VAR yhat −0.3388% / s_gap −0.6241% match that report.

### 8. Independent verification is real, not asserted — CONFIRMED [stated]
`wf_9bc5e37e-5f4-22/dynare/c17_sweep_verify_results.txt` exists and is bit-identical on every
headline number, plus an ORDERING CHECK block confirming VAR<MCE<HYBRID=1 at x1/x2/x4. Not a
paper claim — the file is on disk with matching content.

### 9. Honesty on BK failures — GOOD [stated]
HYBRID x2/x4 Tier-3 breaches are reported as FAIL in both the results files and the report (Finding 6,
footnote †), with explicit excesses, and the promotion recommendation explicitly declines to promote
above x1 *because* of the gate. Not papered over — brief-compliant.

### 10. Data-doctrine exposure — NONE [stated]
This item consumes model-generated IRFs only. No ABS spreadsheet read, no `load_abs_csv_col`, no
SA-vs-Trend column, no day-first date parse, no generated-regressor step. Units are handled by the
existing two-class scaling in check_bk.m (sc=0.25/σ, ×100 for gap-class, ×1 for pi_au percent-class),
which the x1 bit-identity confirms is applied correctly. No units seam.

---

## Nits (non-actionable, do not affect verdict)

- **N1 (minor overstatement):** Report line 48 / Finding 6 say the MCE max|eig| "does not move across
  multipliers" and is "alpha_s_uip-independent." The verification file shows it *does* move in the 6th
  decimal (2.057685→2.057674→2.057651, ~3.4e-5) — it is jumper-root-**dominated**, not literally
  invariant. Immaterial (margin to band is 1.2e-3), but "approximately invariant" would be more exact.
- **N2 (missed evidence):** The cleanest support for the brief's "forward FX peaks understated" premise
  is that at x1 *both* forward regimes have **smaller** s_gap than VAR (MCE −0.586 vs VAR −0.624, i.e.
  0.038pp understated; HYBRID −0.612, 0.013pp understated). The report notes the s_gap ordering
  (Finding 4) but never states this x1 "forward-below-VAR" fact, which is the direct evidence the RDP
  limitation is genuine. Presentational only.
- **N3:** Report Files table labels `c17_uip_sweep_results.txt` as a "main tree" file; it is on disk in
  the main tree but git-ignored (`dynare/*.txt`). Accurate as stated, just worth knowing it is not and
  cannot be tracked.

---

## Verdict

**PASS.** Econometrically valid (shared-coefficient artefact correctly isolated to the live forward
branch; x1 reproduces production bit-identically; all arithmetic and eig-bands re-derived clean).
Doctrine-clean (no au_pac.mod edit by this item, no commits, no promotion, closed items untouched).
Verification is evidenced with on-disk output, not asserted. BK failures reported honestly. No units
seam, no SA/Trend or date-parse exposure. The deliverable question is answered directly and correctly:
**the VAR<MCE<HYBRID ordering survives and does not flip in the swept range; the operative binding
constraint is the HYBRID Tier-3 eig-band at x2, not an ordering flip.** Nits N1–N3 are presentational
and non-blocking.
