# Adversarial Review — B13-fraction-class-scoping

**Reviewer:** adversarial econometrics + repo-doctrine
**Date:** 2026-07-24
**Verdict:** FAIL (one concrete, actionable numerical error in the kappa_w regime-dependence analysis; everything else is sound)

---

## What was verified as CORRECT

1. **Prototype is worktree-only; no main-tree leakage.** Main tree `dynare/au_pac.mod` still
   carries `beta_u = 64.4` and `beta_u_belief = 9.90` (grep confirmed). The 96-line main-tree
   `au_pac.mod` diff is from OTHER items — it contains no `PROTOTYPE-B13` markers and no
   `100*u_gap`/`100*b_u_gap` bridges. The 4-line B13 change lives only in
   `.claude/worktrees/wf_9bc5e37e-5f4-27/dynare/au_pac.mod`. [stated — git diff]

2. **The algebraic identity is rigorous, not just asserted.** `0.644*100 == 64.4` and
   `0.099*100 == 9.9` are EXACT in IEEE-754 double (verified: `repr(0.644*100)=='64.4'`).
   Both operands are machine-representable and the products round-trip exactly, so the
   "bit-identical" claim is genuinely a machine-precision identity, not a ~1e-16 approximation.

3. **The IRF verification is EVIDENCED, not asserted.** `check_bk_var_report.txt` exists in the
   worktree (mtime 07-24 07:26, matching the run), and its numbers match the report exactly:
   yhat_au -0.3388%@Q7, s_gap -0.6241%@Q6, pi_au -0.0578%/q, pi_w -0.1063%/q, VAR GATE PASS.
   These also match the committed pin (`CURRENT_IRF_PINS.txt`: "100bp eps_i: yhat_au peak -0.339%@Q7").
   Minor evidentiary gap: only the AFTER-state report artifact exists; the BEFORE state is
   asserted. Given the provable exact identity this is acceptable, but the report should not
   imply two saved gate runs when one artifact is present. [stated / inferred]

4. **Doctrine compliance is clean.** No commits/stage/stash (both trees show unstaged-only).
   No coefficient promotion into main tree. Closed items (theta_cost, lambda_hyst, kappa_nfa,
   beta_s_tot, lambda_rw_lvl, +1 PV, MCE recursion, belief-VAR) untouched and correctly listed
   in Section 8. The REVERT instructions embedded in the worktree comments are exemplary.

5. **The beta_u_belief rounding resolution is correct.** 9.90/100 = 0.0990 exactly; the prior
   comment's "0.0992" was a comment error. The report correctly adopts 0.0990. (Note: the OLD
   comment literally reads "percent-native 0.0992 x100", and 0.0992*100 = 9.92 ≠ 9.90 — so the
   comment was internally inconsistent; the modfile literal 9.90 was always the canonical value.
   Report's resolution stands.)

6. **beta_u/kappa_w seam inventory is accurate.** kappa_w = 34.32/0.0976 = 351.7 confirmed
   (351.639 rounds to 351.7); lambda=0.0976, corr=0.664 confirmed against the modfile comment
   (L1162) and `diag_pv_u_scale.m`. No SA-vs-Trend / day-first / generated-regressor issues arise
   because Phase 1 does NO re-estimation — it restores already-documented OLS literals.

---

## MUST FIX — the kappa_w HYBRID effective-slope number is wrong by ~an order of magnitude, in the direction that UNDERSTATES the flagged hazard

The report (Section 2.2.3, Section 5) and the created cache file both claim the HYBRID-regime
effective Phillips slope is "~37.2 vs 34.32 target, about +8% stronger." This is derived from:

```
lambda_HYBRID ≈ 1/(1 - beta_w*rho_u) ≈ 1/(1-0.98*0.9123) ≈ 9.45
effective slope ≈ 351.7 / 9.45 ≈ 37.2
```

Two compounding errors:

**(a) Divide-vs-multiply inconsistency.** The report's OWN invariant (used correctly for VAR) is
`effective_slope = kappa_w * lambda`: VAR gives `351.7 * 0.0976 = 34.32`. For HYBRID it then
DIVIDES: `351.7 / 9.45`. Same quantity, two different operations. If lambda_HYBRID really were
9.45, the consistent effective slope would be `351.7 * 9.45 = 3324`, not 37.2.

**(b) Dropped `(1-beta_w)` numerator.** lambda is DEFINED (report + cache) as `pv_u_gap/u_gap`.
For the HYBRID recursion `pv_u_gap = (1-beta_w)*u_gap + beta_w*pv_u_gap(+1)` with u_gap ~ AR(1)(rho),
the closed-form ratio is:

```
pv_u_gap/u_gap = (1-beta_w) / (1 - beta_w*rho)
```

NOT `1/(1-beta_w*rho)`. With beta_w=0.98, rho=0.9123: correct ratio = 0.1888 (not 9.45).

**The correct first-order HYBRID effective slope:**
```
kappa_w * lambda_HYBRID = 351.7 * 0.1888 ≈ 66.4   (vs 34.32 VAR)
```
i.e. roughly **+90–95% stronger in HYBRID**, not +8%. (rho=0.90 → ~60; rho=0.95 → ~102.)

The two errors partially cancel, which is why the wrong method produced a plausible-looking
"+8%." But the number is wrong in the WORST direction: it makes the regime differential look like
a minor 8% nuisance when the first-order estimate is a near-doubling of the wage-Phillips slack
response. That materially changes the framing of "known differential, not a bug — but requires
guarding": a ~2x regime-dependent slope is a first-order model-property concern, not a footnote.

**Actionable fix:**
- Recompute lambda_HYBRID = (1-beta_w)/(1-beta_w*rho) and the effective slope kappa_w*lambda in
  both the report (Sections 2.2.3, 5, 10) and `dynare/aux/kappa_w_lambda_cache.txt` (the "~8%
  stronger" / "~9.4" lines). State ~+90% (first-order) subject to the caveat below.
- Add the honest caveat: ALL of these (VAR and HYBRID) are back-of-envelope. The true HYBRID
  effective slope depends on the model-SOLVED u_gap process under Blanchard-Kahn, not a
  hand-assumed AR(1) rho_u. The defensible way to quantify the HYBRID differential is to run the
  companion/solved simulation in REGIME=2 and measure pv_u_gap/u_gap directly (analogous to
  diag_pv_u_scale.m for VAR), NOT a closed-form AR(1) shortcut. Until that is done, the "+8%" (or
  any point estimate) should be labelled [inferred, order-of-magnitude only].

This does not touch Phase-1 promotability (beta_u/beta_u_belief re-expression is a genuine exact
identity and is fine). It DOES undercut the report's characterization of the kappa_w hazard, which
is the item's stated headline deliverable (brief point 4), and it has been written into a cache
file proposed for promotion "as infrastructure" — so the error would propagate.

---

## Secondary (non-blocking) notes

- The proposed Leg-C guard threshold (`|kappa_w*lambda_fresh - 34.32|/34.32 < 0.001`) only guards
  the VAR-regime lambda. The guard as designed cannot detect the HYBRID differential (it is not a
  drift in the VAR companion; it is a structural regime property). The report is honest that the
  cache "applies to REGIME=0 only," but combined with the wrong "+8%" number, a reader could
  conclude the HYBRID gap is guarded/negligible. It is neither. Recommend the corrected report
  state explicitly that Leg C does NOT bound the HYBRID slope and that a separate REGIME=2
  measurement is owed.
- Bit-identity: save/attach a BEFORE gate report too (or state plainly that identity is by exact
  arithmetic and only the after-run was retained), rather than tabulating two columns from one run.

## Doctrine ledger
- Commits/stage/stash/push: NONE. PASS.
- Unauthorized main-tree au_pac.mod edit: NONE (B13 is worktree-only). PASS.
- Coefficient promotion: NONE (main tree literals unchanged). PASS.
- Closed items: untouched. PASS.
- Report path: written under research/model_build/programmes/fix_workflow_2026-07-23/. PASS.
