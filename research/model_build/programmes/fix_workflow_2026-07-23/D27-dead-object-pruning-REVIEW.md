# D27 Dead-Object Pruning — Adversarial Review
**Reviewer:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS (with two minor traceability notes)

## What I verified against the actual working-tree diff (`git diff dynare/au_pac.mod`)

### Category 1 (pv_*_aux) — CORRECT
- 6 vars + 6 AR(1) eqs removed. Zero dangling references to any pv_*_aux name anywhere
  in the repo (grep incl aux/.inc). SS block no longer references them (the old
  "unassigned in steady_state_model" warnings in stale logs no longer apply).
- Coefficient-sharing audit VERIFIED and actually *corrects* a wrong in-file comment:
  the old comment claimed `a_rKB_i` was shared. It is NOT — live `rKB_hat` (line 2017)
  uses `a_rKB_uc`, so `a_rKB_i` was correctly pruned. `a_ib_y/a_ib_pi/a_ib_u` pruned
  (only `kappa_ib_y`, a different param, is live — no name collision). All genuinely
  shared coeffs (`rho_*_aux`, `a_pQ_*`@1959, `a_c_*`@2000, `a_n_*`@2064, `a_ih_*`@2037)
  confirmed live and retained.

### Category 2 (10 SS locals) — CORRECT. Zero references remain.

### Category 3 (8 retired params) — CORRECT. All removed from decl+calibration.
Residual occurrences of `beta_s_perm` (2892), `kappa_d2y_ph` (3444/3447) are in CODE
COMMENTS only, not live equations or declarations. `alpha_pcom/beta_px/beta_pm_e_com/
kappa_spread_*/b_PAC_c` = 0 occurrences (fully gone).

### Category 4 (h-vectors) — DEFERRED, correctly.
`patch_hpac.m` assertion guard genuinely exists (`error('patch_hpac:companionchanged')`
via `setdiff(new_keys, old_keys)`); `blocks_aux/blocks_pac` include aux_housing_inv/pac_ih
and aux_business_inv_nm/pac_ib_nm. Deleting the h-vectors without the coordinated block-list
edit would trip the assertion on next regen. Matches brief's "when in doubt, do not delete".
h_pac_ih_ (43) + h_pac_ib_nm_ (47) still present. Conservative deferral is sound.

## Doctrine
- No commits/stages/pushes; working-tree only. PASS.
- au_pac.mod edits were authorized by the brief. PASS.
- No coefficient promotion. The 3 fiscal named-params (alpha_tauG_y=0.05, alpha_bG_y=0.30,
  rho_wealth_smooth=0.98) are literal->name promotions with IDENTICAL values, attributed to
  A6-fiscal-literal-naming. PASS.
- Closed items (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, lambda_rw_lvl) untouched. PASS.

## Verification honesty
matlab/dynare NOT runnable in review shell. BUT `dynare/check_bk_var_report.txt`
(mtime 2026-07-24 07:30:07, AFTER au_pac.mod mtime 2026-07-23 18:55:34) contains the
EXACT verbatim gate output the report quotes: SS resid 4.441e-16, eps_i yhat_au peak
-0.3388%@Q7, VAR GATE ... => PASS. Numbers match CURRENT_IRF_PINS.txt (eps_pcom +0.203%@Q36,
eps_q_us +0.042%@Q4, eps_pcom s_gap -4.146%@Q13). The gate PASS is EVIDENCED by a fresh
artifact, not merely asserted.

## Minor notes (not fail-worthy)
1. Line-count baseline: report says 4406->4348 (-58). Committed HEAD is 4400; net vs HEAD
   is -52 (numstat 22 add / 74 del). "4406" is a post-A6 intermediate baseline (A6 +6 lines).
   Reconciles, and A6-first is disclosed, but a reader diffing the last commit sees -52.
2. Report quotes the gate output inline without citing the artifact file/timestamp as
   provenance. Claim holds (artifact is fresh), but the evidentiary pointer is implicit.

## Verdict: PASS. Conservative, correct, gated. No correctness or doctrine violations.
