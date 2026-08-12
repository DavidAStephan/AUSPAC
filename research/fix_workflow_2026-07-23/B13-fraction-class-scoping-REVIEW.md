# Adversarial Review — B13-fraction-class-scoping (correction run)

**Reviewer:** adversarial econometrics + repo-doctrine
**Date:** 2026-07-24
**Verdict:** PASS (with two required report-text corrections; no blocking defect)

## What was checked and verified

### 1. The math correction is CORRECT [verified]
Model L2668: `pv_u_gap = (1 - beta_w)*u_gap + beta_w*pv_u_gap(+1)`, beta_w=0.98 (L1246). If
`E_t[u_gap(t+k)] = rho^k u_gap(t)`, the closed form is
`lambda = (1-beta_w)/(1-beta_w*rho)`. Re-derived independently:
- lambda_HYBRID = 0.02/(1-0.98*0.9123) = 0.02/0.10594 = **0.18878** [matches report 0.1888]
- HYBRID effective slope = 351.7*0.18878 = **66.39** [matches 66.4]
- Differential vs VAR (34.33) = **+93.4% ≈ +94%** [matches]
- Prior-error reproduction: 1/(1-beta_w*rho)=9.4388; 351.7/9.4388=**37.22** [reproduces the wrong 37.2, confirming the diagnosed divide-vs-multiply + dropped-(1-beta_w) errors]
- Invariant check: 351.7*0.0976 = 34.326 ≈ 34.32 target; 34.32/0.0976 = 351.64 [matches modfile L1162 kappa_w derivation]

The correction is arithmetically sound and the diagnosis of the two prior compounding errors is exact.

### 2. Prototype is REAL and bit-identity is genuinely EVIDENCED [verified]
- Worktree `wf_9bc5e37e-5f4-27` carries `beta_u = 0.644` (L1097) AND the explicit bridge
  `- beta_u * (100 * u_gap(-1))` in the Taylor rule (L2104). The re-parameterisation was actually applied.
- A compiled `+au_pac` dir and `check_bk_var_report.txt` (mtime 07:26, matching the au_pac.mod edit) exist —
  an actual Dynare run was performed, not asserted.
- That report shows VAR GATE PASS with yhat_au peak **-0.3388%@Q7**, s_gap **-0.6241%@Q6**, pi_au -0.0578, pi_w -0.1063 —
  **identical to the main-tree committed check_bk_var_report.txt** and CURRENT_IRF_PINS. Bit-identity holds against the committed baseline.
- NB: the report header cites the prototype as wf...-26 but the actual edit is in wf...-27 (Section 4 cites -27 correctly). Cosmetic worktree-number slip; the substantive edit exists.

### 3. Doctrine compliance — CLEAN [verified]
- No coefficient promotion: main au_pac.mod still carries beta_u=64.4, beta_u_belief=9.90, kappa_w=351.7 unchanged.
- No B13 main-tree edits. (The main-tree au_pac.mod and check_tier3_sync.sh working-tree diffs belong to OTHER items — the check_tier3_sync.sh diff is self-labelled "A5-pv-literal-guard", a PV-literal checksum, NOT B13's kappa_w lambda guard. B13's cache lives only in the worktree.)
- No commits/stashes attributable to B13 (prototype worktree HEAD is the pre-existing c3933e8).
- Closed items untouched in the prototype worktree: lambda_rw_lvl=0.055, beta_s_tot=0.0003, lambda_hyst=0, kappa_nfa=0.

## Required corrections (non-blocking, but should be fixed before human adjudication)

### FIX-1 [honesty / over-claim] — "direction secure" is not secure
The report leads with "+94% (near-doubling)" and states the direction (HYBRID > VAR) is "secure",
resting only on a caveat that the number is first-order. But the derivation substitutes the **belief-VAR**
AR(1) persistence rho_u_gap=0.9123 (the b_u_gap equation, L1245/1943) into a **live-side** forward sum.
In HYBRID the actual u_gap is `-ln_n_level + phi_lfp*lfp_gap` (L2662) — a fully endogenous model-solved
object driven by the employment PACs, not an AR(1) at 0.9123. The break-even is:
`lambda_HYBRID > lambda_VAR` iff model-solved u_gap persistence > **~0.81/quarter** (0.02/(1-0.98*rho)>0.0976).
At rho_live=0.7 the ratio is 0.65 (HYBRID *weaker* than VAR); at 0.8 it is 0.95. A monetary-shock output
gap that mean-reverts as capital adjusts could plausibly sit below 0.81, which would **flip the sign** of the
claimed differential. The report should downgrade "direction secure" to "sign and magnitude both contingent
on the unmeasured HYBRID u_gap persistence (break-even ≈0.81/q); the REGIME=2 diag_pv_u_scale.m analog is a
prerequisite, not merely a refinement." The OWED-measurement flag is present and correct; only the
"secure" characterization over-reaches.

### FIX-2 [provenance accuracy] — 0.644 is NOT "the OLS value"
Sections 2.2.1, 3, 4, and 6 repeatedly call beta_u=0.644 "the OLS value" / "OLS natural value" /
"restores OLS coefficient values". The modfile L1112 states 0.644 is an **impact-matched Okun-equivalent
calibration** (`beta_i/|okun_coeff| = 0.0837/0.13`, derived in percent units), not a direct OLS Taylor-rule
estimate. This does not affect the bit-identity (0.644*100==64.4 regardless of provenance, so the prototype
stands), but the "OLS value" framing mis-states what the coefficient is and should read "impact-matched
Okun-equivalent value" or "the pre-x100 calibrated value". (beta_u_belief=0.099 and kappa_pi_belief≈0.05118
ARE BVAR-native, so those provenance claims are fine; 0.05118*100=5.118≈5.1182 checks out.)

## Not defects (checked, cleared)
- The `kappa_w = 34.32/lambda` invariant and lambda_VAR=0.0976 match the modfile (L1154-1163) and
  diag_pv_u_scale.m — [stated]-accurate.
- The Leg C limitation (guards REGIME=0 only, cannot see HYBRID slope) is correctly and prominently stated.
- The cross-class inventory (explicit /100 bridges vs implicit rescales) is a units-seam catalogue, not a
  bug list — correctly framed per doctrine; okun_coeff/a_rKB_uc/b2_c correctly classified "no seam".
- 100x coefficients (beta_u=64.4, kappa_w=351.7) are treated as units seams, not "findings" — doctrine-compliant.

## Bottom line
Core deliverable (corrected math + a genuinely-run, gate-passing, bit-identical prototype) is sound and
verified with real output, not assertion. Doctrine compliance is clean. The two required fixes are
report-text accuracy corrections on an otherwise-verified item; neither invalidates the prototype or the
corrected arithmetic. PASS.
