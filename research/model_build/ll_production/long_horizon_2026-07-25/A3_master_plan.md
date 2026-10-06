# A3 MASTER PLAN — B13 Phase 1+2 native re-expression (task 4.1) + D25 Stages 1+2 capital-share reconciliation (task 4.2)

**Date:** 2026-07-25. **Baseline:** clean main @ `0943d68`. **Author:** master planner (design only — no edits made).
**Executors:** PART-A = Sonnet (bridges), PART-B = Haiku (pruning), PART-C = Sonnet (docs). Execute in the order A → B → verification battery → C → PDF rebuild.
**Hard rules restated:** NO git commit/stash/push/branch. Do not touch: theta_cost=0, lambda_hyst=0, kappa_nfa=0, beta_s_tot=0.0003, lambda_rw_lvl=0.055, b_fill_n=0, a_to_stamp=1.50, the imposed +1 PV restriction, the insulated belief VAR (its aux/*.mod generators and frozen h/pv literals), the hand-rolled m=1 MCE recursion. alpha_c_r=0 is LOAD-BEARING.

All line numbers below are valid at HEAD `0943d68` BEFORE any edit. Implementers MUST locate by the given grep string, not by line number (PART-B deletions shift lines). Old-text blocks are verbatim (including leading TABs and UTF-8 em dashes where noted); `Edit` old_string must match byte-exactly.

---

## 0. PLANNER ADJUDICATIONS (binding)

### 0.1 IEEE-754 exactness — VERIFIED by the planner in MATLAB R2026a (2026-07-25)

All nine checks returned TRUE (`scratchpad/ieee_check.m` run, planner session):

```
0.644*100    == 64.4     TRUE      64.4/100   == 0.644     TRUE      (64.4/100)*100   == 64.4     TRUE
0.099*100    == 9.90     TRUE      9.90/100   == 0.099     TRUE      (9.90/100)*100   == 9.90     TRUE
0.051182*100 == 5.1182   TRUE      5.1182/100 == 0.051182  TRUE      (5.1182/100)*100 == 5.1182   TRUE
```

Consequence: the PRIMARY form (plain new literal + in-equation `100*` bridge) is bit-exact for every
parameter in scope. The implementer must still re-assert before editing (item A0). **Fallback ladder,
prescribed in case any assert unexpectedly fails on the implementer's machine (it should not — same
CPU/IEEE semantics):**
1. Write the parameter as an inline quotient of the OLD literal, e.g. `beta_u = 64.4/100;` — Dynare
   accepts expressions in calibration; this reproduces the old product bit-for-bit because
   `(64.4/100)*100 == 64.4` is TRUE (verified above). Document the form in the comment.
2. If even (1) fails its assert, DEFER that one parameter: leave the old literal and equation
   untouched, and record the ulp analysis in this file under an ADDENDUM heading.

**Silent ulp drift is NOT acceptable.** Ruling: with all asserts TRUE, expected pin drift is exactly
zero bits; ANY diff in `CURRENT_IRF_PINS.txt` at any printed digit, or any gate value differing at
printed precision, is a bug in the edits — stop, report, revert the offending edit. There is no
"immaterial drift" branch in this plan.

**Bridge form is load-bearing:** write the bridge exactly as `(100*u_gap(-1))` / `(100*b_u_gap)` —
parenthesised on the variable. The Dynare preprocessor then forms the Jacobian entry as
`param*100` (a single product, bit-equal to the old literal by the asserts above) chained into an
otherwise unchanged expression tree. Do NOT write `100*beta_u*u_gap(-1)` or distribute the 100 into
other terms.

### 0.2 B13 Phase 2 (kappa_pi_belief) — ADJUDICATED: DEFER the literal; upgrade documentation only

B13 §2.2.4 claimed the narrow option "requires full belief regen". **That claim is WRONG for the
narrow in-equation bridge** [planner adjudication]: rewriting the `b_pi_au_gap` equation as
`kappa_pi_belief*(100*(...))` with `kappa_pi_belief = 0.051182` changes no variable's class, no
solved coefficient, no h-vector, no PV literal — it forces NO regen. B13 conflated the narrow option
(a) with the class-change option (b).

**Nevertheless Phase 2 is DEFERRED, for three verified reasons:**
1. **Guard-pinned literal** [stated]: `dynare/aux/check_belief_sync.m` Tier 1a (lines 36–52)
   literal-compares au_pac.mod `kappa_pi_belief` against `aux_consumption.mod` `kappa_pi = 5.1182`
   (line 66 there) at tolerance 1e-12. A narrow in-au_pac re-expression to 0.051182 turns the guard
   RED. Keeping it green requires editing `aux_consumption.mod` — an h-vector GENERATOR, i.e. the
   insulated belief VAR, which is on the hard-rule no-touch list — and would leave the other five
   aux generators (which carry their own 5.1182-family literals) textually divergent.
2. **Frozen-vintage doctrine** [stated]: au_pac.mod L1099–1100 ("Must equal that vintage's
   coefficients") and the declaration-line comment at L700 ("frozen belief-Phillips vintage") pin
   these literals to the companion vintage's MODEL-UNIT values; 5.1182 IS the vintage coefficient,
   also published as such in `tables/tab_belief_var_A.tex` and the check_belief_sync report.
3. **Tier-3 ulp hazard** [inferred]: if the generators were bridged too, the regenerated h-vectors
   pass through a Dynare solve with a changed expression tree; bit-stability at the 16-digit
   precision of Tier-3 Leg A's `git diff` is not guaranteed (FP non-associativity in Jacobian
   evaluation), risking a spurious "new vintage" adjudication for zero substantive gain.

**Action taken instead:** comment upgrade at the kappa_pi_belief calibration (item A5) + doctrine
note rewrite (item A6) + register note (item C18). Re-express natively only at the next deliberate
belief regen, in the same pass that reminting the h-vectors already requires.
The frozen-vintage declaration list at L700 needs NO edit (declaration only, carries no value).

### 0.3 B13 Phase 1 safety checks performed by the planner

- `beta_u` appears in au_pac.mod ONLY at L560 (decl), L1112 (cal), L2172 (eq) [stated].
- `beta_u_belief` appears ONLY at L554 (decl), L1097 (cal), L1942 (eq) [stated]. It is NOT in the
  check_belief_sync.m Tier-1a pair list (pairs are lambda_pi/kappa_pi/alpha_pc/beta_pc_m/gamma_oil/
  rho_s only) [stated], so Phase 1 turns no guard red.
- The six `dynare/aux/aux_*.mod` h-generators carry their OWN `beta_u_belief = 9.90` literals and
  unbridged equations. They MUST NOT be edited (insulated belief VAR; numerically identical product;
  Tier-3 regen reads them, not au_pac.mod).
- `dynare/make_rdp_var_irfs.m` L79 hardcodes `beta_u_belief = 9.90` to build the companion A0 —
  that is the EFFECTIVE loading in b_u_gap space and must STAY 9.90; comment-only touch in C17.
- C18 `irf_uncertainty_bands.m` draws `gamma_ulc_nm`/`gamma_uck_nm` (the LIVE sector duals), not the
  dead aggregates — PART-B pruning cannot trip its missing-parameter hard error [stated].

### 0.4 D25 findings confirmed at HEAD 0943d68

- `alpha_k`/`gamma_ulc`/`gamma_uck` appear in ZERO live equations; all three are in the current
  Dynare "not used in the model" WARNING (see `dynare/gate_R0.log` line 29) [stated].
- The ONLY script reading `gp('alpha_k')` is `dynare/levels_ss.m` L29 (offline diagnostic, never
  `@#include`d) [stated]. `+au_pac_k/driver.m` is preprocessor-generated and regenerates on the next
  compile — never hand-edit it.
- `dynare/levels_ss_report.txt` line 9 still prints the retired Hicks formula
  `g_tfp=0.220  g_prod=g_tfp/(1-alpha_k)=0.400` — but the CURRENT `levels_ss.m` (L119) already
  prints the Harrod-neutral convention `g_lambdaN=…  g_prod=g_lambdaN=…`. **No report-text edit to
  the script is needed** (the scout brief's "update the report text" is already satisfied in-script);
  the report is regenerated by re-running `levels_ss` AFTER the pruning (item B7). Expected report
  diff: line 9 only.

### 0.5 Cascade statement (binding expectation)

Every PART-A and PART-B edit is an algebraic identity or a dead-object removal. Expected gate
outcomes, all at their CURRENT values:
- `check_bk_var`: PASS, `max|eig(T)| = 1.000000`
- `check_bk` (HYBRID): PASS, `max|eig| = 1.087599   [band <= 1.088043]`
- `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE): PASS, `max|eig| = 2.216785   [band <= 2.221267]`
- `check_gn_residuals`: GN identity PASS (max dev order 1e-16)
- `repin_irf`: `CURRENT_IRF_PINS.txt` bit-identical (empty `git diff`)
- `check_belief_sync`: PASS, same OK count, FAIL=0
**Any deviation whatsoever = a bug in the edits.** Note: `check_tier3_sync.sh` CANNOT run
mid-session — it aborts on a dirty `au_pac.mod` by design. It is a commit-time step for the human;
expected PASS 7/7 (no h_pac, kappa_c_gn, or PV literal is touched; aux generators untouched).

---

## PART-A — BRIDGES (implementer: Sonnet) — file `dynare/au_pac.mod` unless stated

### A0. Pre-edit IEEE assert (mandatory, before any A-item)

Run from repo root:
```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "assert(0.644*100==64.4); assert(0.099*100==9.90); fprintf('IEEE OK\n')"
```
Acceptance: prints `IEEE OK`. If either assert fails, apply the fallback ladder in §0.1 for that
parameter only and record it.

### A1. beta_u calibration → native 0.644 (L1112)

- Locate-by: `grep -n "^beta_u = 64.4;" dynare/au_pac.mod`
- OLD (one line, verbatim):
```
beta_u = 64.4;      // UNITS RESCALE (2026-07-03, deep-review M2): u_gap is FRACTION-class (0.01=1pp) while i_gap/pi_au_gap are percent-class -- the B1 value 0.644 (impact-matched Okun-equiv beta_i/|okun_coeff|=0.0837/0.13, derived in PERCENT units) was riding the seam at ~1/100 strength (effective ~2.6bp p.a. per 1pp; MODEL_HISTORY:715 "effective output response ~nil"). 64.4 = 0.644 x100 restores the intended 0.644 %/q per 1pp unemployment gap (~2.6pp annual, MARTIN-class). REVERT: git (branch fix-deep-review-2026-07-03); pre-fix value 0.644.
```
- NEW (one line):
```
beta_u = 0.644;     // NATIVE OLS value, %/q per 1pp u-gap; the x100 fraction-class bridge is now EXPLICIT in the Taylor rule (100*u_gap(-1)) -- B13 Phase 1, 2026-07-25. Bit-identical to the pre-bridge literal: 0.644*100==64.4 IEEE-exact (asserted at edit). HISTORY: the B1 value 0.644 (impact-matched Okun-equiv beta_i/|okun_coeff|=0.0837/0.13, derived in PERCENT units) rode the class seam at ~1/100 strength (effective ~2.6bp p.a. per 1pp; MODEL_HISTORY:715 "effective output response ~nil"); deep-review M2 (2026-07-03) rescaled the LITERAL to 64.4 = 0.644 x100; B13 Phase 1 (2026-07-25) moved the x100 into the equation as a visible bridge and restored the OLS literal. Intended response unchanged: 0.644 %/q per 1pp (~2.6pp annual, MARTIN-class).
```
- Acceptance: `grep -c "beta_u = 0.644;" dynare/au_pac.mod` == 1 and `grep -c "beta_u = 64.4;" dynare/au_pac.mod` == 0.

### A2. Live Taylor rule bridge (L2172)

- Locate-by: `grep -n "beta_u \* u_gap(-1)" dynare/au_pac.mod`
- OLD (one line, verbatim; leading TAB):
```
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) - beta_u * u_gap(-1)) + eps_i;   // B1 full-swap: live Taylor activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap. alpha_i_live = alpha_i (STRONG_TAYLOR -> 1.04)
```
- NEW (one line; leading TAB):
```
	i_gap =  lambda_i * i_gap(-1) + (1 - lambda_i) * (alpha_i_live * pi_au_gap(-1) - beta_u * (100*u_gap(-1))) + eps_i;   // B1 full-swap: live Taylor activity leg on the UNEMPLOYMENT gap (MARTIN), not the output gap. alpha_i_live = alpha_i (STRONG_TAYLOR -> 1.04). 100* = EXPLICIT fraction->percent bridge (u_gap 0.01=1pp; beta_u native 0.644 -- B13 Phase 1 2026-07-25, algebraic identity).
```
- Acceptance: `grep -c "beta_u \* (100\*u_gap(-1))" dynare/au_pac.mod` == 1.

### A3. beta_u_belief calibration → native 0.099 (L1097)

- Locate-by: `grep -n "^beta_u_belief = 9.90;" dynare/au_pac.mod`
- OLD (one line, verbatim):
```
beta_u_belief = 9.90;   // ESAT-BVAR 2026-07-03 final, MODEL UNITS (percent-native 0.0992 x100), CONTEMPORANEOUS b_u_gap: ~the LR-matched live response, stable under the triangular A0 (was explosive under lag-1 feedback; superseded the 2.73 compromise)
```
- NEW (one line):
```
beta_u_belief = 0.099;   // NATIVE percent-units value (= 9.90/100; the ESAT-BVAR 2026-07-03 posterior 0.0992 was promoted ROUNDED to 9.90 model units -- the committed product 9.90 is the invariant, so the native literal is 0.099, NOT 0.0992). x100 fraction-class bridge now EXPLICIT in the b_i_gap eq (100*b_u_gap) -- B13 Phase 1, 2026-07-25; 0.099*100==9.90 IEEE-exact (asserted at edit). CONTEMPORANEOUS b_u_gap: ~the LR-matched live response, stable under the triangular A0 (was explosive under lag-1 feedback; superseded the 2.73 compromise). NB: the six aux/aux_*.mod h-generators keep their own 9.90 literals (frozen companion vintage, numerically identical product) -- do NOT "sync" them.
```
- Acceptance: `grep -c "beta_u_belief = 0.099;" dynare/au_pac.mod` == 1.

### A4. Belief Taylor equation bridge (L1942)

- Locate-by: `grep -n "beta_u_belief\*b_u_gap" dynare/au_pac.mod`
- OLD (one line, verbatim; leading 4 spaces):
```
    b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i_belief*b_pi_au_gap(-1) - beta_u_belief*b_u_gap + eps_i;   // ESAT-BVAR 2026-07-03: CONTEMPORANEOUS b_u_gap (triangular A0 -- see beta_u_belief comment) + own alpha_i_belief (was borrowing live alpha_i)
```
- NEW (one line; leading 4 spaces):
```
    b_i_gap = a1_i*b_i_gap(-1) + a2_i*b_i_gap_lag(-1) + alpha_i_belief*b_pi_au_gap(-1) - beta_u_belief*(100*b_u_gap) + eps_i;   // ESAT-BVAR 2026-07-03: CONTEMPORANEOUS b_u_gap (triangular A0 -- see beta_u_belief comment) + own alpha_i_belief (was borrowing live alpha_i). 100* = EXPLICIT fraction->percent bridge (beta_u_belief native 0.099 -- B13 Phase 1 2026-07-25, algebraic identity).
```
- Acceptance: `grep -c "beta_u_belief\*(100\*b_u_gap)" dynare/au_pac.mod` == 1.

### A5. kappa_pi_belief comment upgrade — LITERAL UNCHANGED (Phase 2 deferral, §0.2) (L1101)

- Locate-by: `grep -n "^kappa_pi_belief" dynare/au_pac.mod`
- OLD (one line, verbatim):
```
kappa_pi_belief  = 5.1182;   // belief Phillips slope, MODEL UNITS (percent-native +0.0513 x100). ESAT-BVAR 2026-07-03: wrong-signed -0.0336 fossil RETIRED; belief inflation rises with the belief gap
```
- NEW (one line):
```
kappa_pi_belief  = 5.1182;   // belief Phillips slope, MODEL UNITS (percent-native +0.0513 x100). IMPLICIT-x100 seam DELIBERATELY KEPT (B13 Phase 2 adjudicated 2026-07-25): an in-equation 100* bridge would be an algebraic identity forcing NO regen, but this literal is the FROZEN companion vintage, guard-pinned by check_belief_sync.m Tier 1a against aux_consumption.mod kappa_pi=5.1182; re-expressing it natively requires touching the insulated belief-VAR generators (no-touch) or the guard. Re-express only at the next deliberate belief regen. ESAT-BVAR 2026-07-03: wrong-signed -0.0336 fossil RETIRED; belief inflation rises with the belief gap
```
- Acceptance: `grep -c "kappa_pi_belief  = 5.1182;" dynare/au_pac.mod` == 1 (value unchanged).

### A6. Shock-block doctrine note rewrite (L4236–4239)

- Locate-by: `grep -n "cross-class couplings estimated percent-on-percent" dynare/au_pac.mod`
- CAUTION: these lines contain UTF-8 em dashes (—); match byte-exactly.
- OLD (4 lines, verbatim):
```
// CAVEAT: cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff, ...) are
// implicitly ~100x stronger than literal OLS — that IS the published transmission; native fraction re-estimation
// is the eventual clean-up. kappa_w is the mirror case (fraction input -> percent output), re-scaled to apply the
// empirical wage-slack slope.
```
- NEW (7 lines):
```
// CAVEAT: cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff, ...) are
// implicitly ~100x stronger than literal OLS — that IS the published transmission; native fraction re-estimation
// of the remainder is the eventual clean-up (sigma_q needs IV/SVAR -- B13 Phase 3). kappa_w is the mirror case
// (fraction input -> percent output), re-scaled to apply the empirical wage-slack slope.
// UPDATE (2026-07-25, B13 Phase 1): the two Taylor-rule seams are now NATIVE — beta_u=0.644 and
// beta_u_belief=0.099 carry EXPLICIT 100* bridges in their equations (bit-identical re-expression of the old
// implicit x100 literals 64.4/9.90). kappa_pi_belief=5.1182 deliberately stays implicit-x100 (frozen companion
// vintage, guard-pinned — see its comment at the calibration).
```
- Acceptance: `grep -c "UPDATE (2026-07-25, B13 Phase 1)" dynare/au_pac.mod` == 1.

---

## PART-B — DEAD-OBJECT PRUNING, D25 Stage 2 (implementer: Haiku) — run AFTER Part A

### B1. Remove `alpha_k` declaration (L367)

- Locate-by: `grep -n "	alpha_k$" dynare/au_pac.mod` (TAB + name, whole line)
- OLD (3 lines, verbatim; leading TABs):
```
	alpha_i_live
	alpha_k
	// balanced-growth trend rates, %/quarter
```
- NEW (2 lines):
```
	alpha_i_live
	// balanced-growth trend rates, %/quarter
```
- Acceptance: `grep -c "^	alpha_k$" dynare/au_pac.mod` == 0.

### B2. Remove `gamma_ulc`/`gamma_uck` declarations (L495–496)

- Locate-by: `grep -n "	gamma_ulc$" dynare/au_pac.mod`
- OLD (4 lines, verbatim; leading TABs):
```
	b2_x
	gamma_ulc
	gamma_uck
	b3_c
```
- NEW (2 lines):
```
	b2_x
	b3_c
```
- Acceptance: `grep -c "^	gamma_ulc$\|^	gamma_uck$" dynare/au_pac.mod` == 0.

### B3. Replace `gamma_ulc`/`gamma_uck` calibrations with tombstone (L920–921)

- Locate-by: `grep -n "^gamma_ulc = 0.2848;" dynare/au_pac.mod`
- OLD (3 lines, verbatim):
```
// CES dual cost coeffs: pinned by CES calibration, NOT free params
gamma_ulc = 0.2848;   // (1-alpha_k)*sigma_ces: ULC passthrough into VA price  [denton-K re-pin 2026-07-10: was 0.2951]
gamma_uck = 0.2330;   // alpha_k*sigma_ces: user-cost passthrough into VA price  [denton-K re-pin 2026-07-10: was 0.2415]
```
- NEW (4 lines):
```
// CES dual cost coeffs: pinned by CES calibration, NOT free params
// [D25 Stage 2 tombstone, 2026-07-25] aggregate CES duals gamma_ulc=0.2848 ((1-alpha_k)*sigma_ces) and
// gamma_uck=0.2330 (alpha_k*sigma_ces) PRUNED: dead since the sector split -- the LIVE VA-price duals are
// gamma_ulc_nm/gamma_uck_nm (alpha_nm=0.35, sigma_nm=0.5366). alpha_k pruned with them (see tombstone at its old calibration site).
```
- Acceptance: `grep -c "^gamma_ulc = \|^gamma_uck = " dynare/au_pac.mod` == 0 (the `_nm` duals at ~L1063–1064 remain untouched).

### B4. Replace `alpha_k` calibration with tombstone (L1126)

- Locate-by: `grep -n "^alpha_k = 0.45;" dynare/au_pac.mod`
- OLD (one line, verbatim):
```
alpha_k = 0.45;   // gross BGP capital share; now used ONLY in the gamma_ulc/gamma_uck VA-price-passthrough comments (NO longer in g_prod/dln_prod after the 2026-06-25 Harrod-neutral unification). Differs from CES alpha_nm=0.35 (disclosed).
```
- NEW (6 lines):
```
// [D25 Stage 2 tombstone, 2026-07-25] alpha_k = 0.45 (gross aggregate BGP capital share, ABS 5204 T48) PRUNED:
// dead in every live equation since the 2026-06-25 Harrod-neutral unification (g_prod = g_lambdaN) and the
// sector-gamma takeover; its only readers were the dead aggregate gamma_ulc/gamma_uck (pruned, see their
// tombstone) and the OFFLINE levels_ss.m Jorgenson K/Y closure, which now carries a local alpha_k_legacy=0.45.
// Live CES share is alpha_nm = 0.35 (gross factor-payment concept, internally consistent). The Jorgenson-vs-
// accumulation K/Y wedge (17.65q vs 6.22q) is a disclosed risk-premium feature in levels_ss_report.txt, NOT an error.
```
- Acceptance: `grep -c "^alpha_k = " dynare/au_pac.mod` == 0.

### B5. Annotate the four comment-only alpha_k references as historical (L2341/2658/2660/2693)

All four lines start with a TAB. Each is a single-line Edit.

B5a — Locate-by: `grep -n "productivity backed out of OUTPUT" dynare/au_pac.mod`
- OLD: `	// -dln_lambdaN/(1-alpha_k) (productivity backed out of OUTPUT); feeding that into the potential CES made a lambdaN rise`
- NEW: `	// -dln_lambdaN/(1-alpha_k) (productivity backed out of OUTPUT; historical formula -- alpha_k=0.45, param pruned 2026-07-25 D25-S2); feeding that into the potential CES made a lambdaN rise`

B5b — Locate-by: `grep -n "Was dln_lambdaN/(1-alpha_k)" dynare/au_pac.mod`
- OLD: `	// technology lambdaN. Was dln_lambdaN/(1-alpha_k) -- the Cobb-Douglas-HICKS conversion, inconsistent with the`
- NEW: `	// technology lambdaN. Was dln_lambdaN/(1-alpha_k) (historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2) -- the Cobb-Douglas-HICKS conversion, inconsistent with the`

B5c — Locate-by: `grep -n "1/(1-alpha_k)~1.82x" dynare/au_pac.mod`
- OLD: `	// response to a lambdaN shock by 1/(1-alpha_k)~1.82x. dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL.`
- NEW: `	// response to a lambdaN shock by 1/(1-alpha_k)~1.82x (alpha_k=0.45, retired). dln_lambdaN==0 for non-lambdaN shocks => BIT-IDENTICAL.`

B5d — Locate-by: `grep -n "employment implied by output and productivity" dynare/au_pac.mod`
- OLD: `	// output-inverted "employment implied by output and productivity" (Delta yhat_nonfarm - dln_lambdaN/(1-alpha_k)).`
- NEW: `	// output-inverted "employment implied by output and productivity" (Delta yhat_nonfarm - dln_lambdaN/(1-alpha_k); historical -- alpha_k=0.45, param pruned 2026-07-25 D25-S2).`

- Acceptance (all of B5): `grep -c "alpha_k" dynare/au_pac.mod` returns ONLY comment/tombstone hits; `grep -n "alpha_k" dynare/au_pac.mod | grep -v "//"` is EMPTY.

### B6. `dynare/levels_ss.m` — local legacy constant + stale-comment fix

B6a — Locate-by: `grep -n "alpha_k=gp('alpha_k')" dynare/levels_ss.m` (L29)
- OLD (one line, verbatim):
```
alpha_k=gp('alpha_k'); delta_k=gp('delta_k');
```
- NEW (4 lines):
```
alpha_k_legacy = 0.45;   % D25 Stage 2 (2026-07-25): alpha_k pruned from au_pac.mod (dead in all live equations);
                         % kept here as the GROSS ABS 5204 T48 aggregate share -- used ONLY by the offline
                         % Jorgenson K/Y closure and the labour-share report line below.
alpha_k = alpha_k_legacy; delta_k=gp('delta_k');
```
(The alias keeps lines 79/80/96 and the report sprintf lines untouched.)

B6b — Locate-by: `grep -n "9.09q" dynare/levels_ss.m` (L16; stale expectation text)
- OLD: `% Writes dynare/levels_ss_report.txt. EXPECTED: all HARD asserts pass; the K/Y closure emits a`
  next line: `% WARN (accumulation 9.09q vs Jorgenson 17.65q) -- a genuine, surfaced calibration wedge, NOT a failure.`
- Edit ONLY the second line: replace `9.09q` with `6.22q` (the committed report's actual value; the
  9.09q figure predates the audit-L6 business-K-only closure).
- Acceptance: `grep -c "gp('alpha_k')" dynare/levels_ss.m` == 0; `grep -c "alpha_k_legacy" dynare/levels_ss.m` == 1; `grep -c "9.09q" dynare/levels_ss.m` == 0.

### B7. Regenerate `levels_ss_report.txt` (AFTER B1–B6)

Run from repo root:
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "levels_ss" 2>&1 | tee /tmp_dir_of_choice/levels_ss_run.log
```
(use the session scratchpad for the log). Acceptance — ALL of:
1. All HARD asserts pass (script errors loudly otherwise); the K/Y WARN appears (expected, surfaced).
2. `git diff dynare/levels_ss_report.txt` shows EXACTLY one changed line — line 9:
   OLD `   g_tfp=0.220  g_prod=g_tfp/(1-alpha_k)=0.400  g_pop=0.350  g_y=g_prod+g_pop=0.750`
   NEW `   g_lambdaN=0.400  g_prod=g_lambdaN=0.400  g_pop=0.350  g_y=g_prod+g_pop=0.750`
   All other report numbers (6.22q, 17.65q, 184%, 0.159, alpha_k=0.45 display) IDENTICAL.
3. The compile log's `WARNING: Parameter(s) ... not used in the model` line no longer contains
   `alpha_k`, `gamma_ulc`, `gamma_uck`, AND contains every OTHER name from the pre-edit list
   (reference: `dynare/gate_R0.log` line 29) — the set shrinks by exactly those three names, no new
   names appear.

---

## VERIFICATION BATTERY (run after A+B, before C) — expected values are EXACT

From repo root, generous timeouts (MATLAB runs are minutes):
1. `matlab -sd dynare -batch "check_bk_var"` → `dynare/check_bk_var_report.txt` line 3:
   `max|eig(T)| = 1.000000   [<= 1+1e-6: bounded, unit roots OK]`; final `VAR GATE ... => PASS`.
2. `matlab -sd dynare -batch "check_bk"` → `dynare/check_bk_report.txt` line 5:
   `max|eig| = 1.087599   [band <= 1.088043]`; `HYBRID GATE ... => PASS`.
3. `DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"` → `check_bk_report_regime1.txt`
   line 5: `max|eig| = 2.216785   [band <= 2.221267]`; `FULL-MCE GATE ... => PASS`.
   (Run ALL THREE — the REGIME=1 report is the one that historically went stale.)
4. `matlab -batch "addpath('dynare'); check_gn_residuals"` → GN identity PASS, max dev order 1e-16,
   SUMMARY rows unchanged from the committed table values.
5. `matlab -sd dynare -batch "repin_irf"` with `AUSPAC_PIN_VINTAGE` UNSET (script default stamp is
   '2026-07-25', matching the committed header) → then `git diff --exit-code -- dynare/CURRENT_IRF_PINS.txt`
   must exit 0 (bit-identical file, body AND header). Optionally run `derive_nominal_pins` and
   `derive_supply_pins` — they self-assert against the pin file and `error()` on divergence.
6. `matlab -sd dynare/aux -batch "check_belief_sync"` → PASS, FAIL=0 (Tier 1a pairs untouched;
   kappa_pi_belief still 5.1182; beta_u_belief is not a compared pair).
7. Report-file hygiene: gate report diffs must show IDENTICAL values (datestamp-only diffs, if any
   line carries one, are acceptable; value changes are not).
8. `check_tier3_sync.sh`: DO NOT run (aborts on dirty tree). Note for the human: run at commit time;
   expected PASS 7/7.

Failure protocol: any deviation at printed precision → the responsible edit is buggy. Revert that
single edit, re-verify, report. Do not re-tune any parameter, do not touch bands or pins.

---

## PART-C — DOCUMENTATION (implementer: Sonnet doc writer) — run after the battery PASSES

LaTeX notes: files use `---` for em dashes; `\secnm` is a defined macro; keep line-wrap style local
to each file. After all C-items: `bash documentation/rdp/build.sh` and grep the build log for
`undefined` — acceptance is ZERO undefined references and a clean exit.

### C1. `documentation/rdp/sections/S12_conclusion.tex` — limitation 3 rewrite (~L65–71)

- Locate-by: `grep -n "Third, the legacy gross-value-added capital share" documentation/rdp/sections/S12_conclusion.tex`
- OLD (verbatim, 6 lines starting mid-sentence context — replace exactly this span):
```
Third, the legacy gross-value-added capital share
($\alpha_k = 0.45$) is inconsistent with the net-accumulation share the two capital-stock
closures imply, and a coordinated supply-block recalibration to reconcile the two --- which
cascades into the TFP and growth drifts --- is outstanding; the live CES capital share
($\alpha_{\secnm} = 0.35$) and the Harrod-neutral specification ($k^{*} \to 0$) are internally
consistent, but the broader reconciliation awaits.
```
- NEW:
```
Third, the legacy gross-value-added capital share
($\alpha_k = 0.45$) is no longer part of the model: it has been dead in every live equation
since the Harrod-neutral unification closed the TFP and growth-drift cascade
($g_{prod} = g_{\lambda N}$, with the drift itself unchanged), and the parameter has now been
pruned, surviving only as a local constant in the offline steady-state diagnostic.  The live
CES capital share ($\alpha_{\secnm} = 0.35$) and the Harrod-neutral specification
($k^{*} \to 0$) are internally consistent --- the CES share is a gross factor-payment concept,
and recalibrating it toward the net-accumulation reconciler ($\approx 0.16$) was considered
and rejected as a concept error.  What remains is a disclosed calibration tension rather than
an outstanding fix: the offline levels diagnostic surfaces a Jorgenson-versus-accumulation
$K/Y$ wedge ($17.65$ against $6.22$ quarters), reflecting the risk premium in the Australian
cost of capital, not a model error.
```
- Acceptance: `grep -c "is outstanding" documentation/rdp/sections/S12_conclusion.tex` == 0 for this
  passage; `grep -c "Jorgenson-versus-accumulation" ...` == 1.

### C2. S12 "Development directions" clause (~L88–90)

- Locate-by: `grep -n "reconciling the capital-share wedge" documentation/rdp/sections/S12_conclusion.tex`
- OLD (3 lines, verbatim):
```
Around these sit supporting refinements: reconciling the capital-share wedge in
a coordinated supply pass; sharpening the deflator cointegrations through longer or instrumented
samples; pinning the commodity-income and debt-service loadings on microdata moments; and adding
```
- NEW (drop the resolved clause):
```
Around these sit supporting refinements: sharpening the deflator cointegrations through longer
or instrumented samples; pinning the commodity-income and debt-service loadings on microdata
moments; and adding
```
- Acceptance: `grep -c "reconciling the capital-share wedge" documentation/rdp/sections/S12_conclusion.tex` == 0.

### C3. `S10_fiscal_monetary.tex` — eq:taylor bridge (L335)

- Locate-by: `grep -n "beta_u\\\\,u^{gap}_{t-1}" documentation/rdp/sections/S10_fiscal_monetary.tex`
- OLD: `        - \beta_u\,u^{gap}_{t-1}\bigr)`
- NEW: `        - \beta_u\,(100\,u^{gap}_{t-1})\bigr)`

### C4. S10 — Taylor-rule text + footnote fn:betau_units rewrite (L358–368)

- Locate-by: `grep -n "fn:betau_units" documentation/rdp/sections/S10_fiscal_monetary.tex`
- OLD (verbatim span, from "loading $\beta_u = 64.4$ is imposed" through "enters no live equation.}"):
```
loading $\beta_u = 64.4$ is imposed as the Okun-equivalent of the historical output-gap
response: $\beta_u = 100 \times \beta_i / |\text{okun}|$, with the retained legacy
estimate $\beta_i = 0.0837$ and an Okun coefficient of $0.13$.\footnote{\label{fn:betau_units}%
```
  …(footnote body through `declared and retained for documentation but enters no live equation.}`;
  the doc writer must read the full current span before replacing).
- NEW (replace the whole span):
```
loading is the Okun-equivalent of the historical output-gap response,
$\beta_u = \beta_i / |\text{okun}| = 0.0837/0.13 = 0.644$\,\%/quarter per percentage point,
with the retained legacy estimate $\beta_i = 0.0837$; the fraction-class unemployment gap
enters through an explicit $\times 100$ bridge,
$\beta_u\,(100\,u^{gap}_{t-1})$.\footnote{\label{fn:betau_units}%
The visible factor of one hundred is the two-class units bridge.  The unemployment gap is
\emph{fraction-class} ($0.01 = 1$\,pp) while the inflation and rate gaps are
\emph{percent-class} (already in \%/quarter).  The bridge was first applied as an implicit
literal rescale ($\beta_u = 64.4 = 0.644 \times 100$, the 2026-07-03 units repair, after the
uncorrected value had ridden the percent/fraction seam at roughly $1/100$ effective strength
--- an output response of approximately nil); the model now carries the bridge explicitly in
the equation with the native value $\beta_u = 0.644$, a bit-identical re-expression.  The rule
delivers $0.644$\,\%/quarter per one-percentage-point rise in unemployment
($\approx 2.6$\,pp annual), the MARTIN-class response.  $\beta_i$ is declared and retained for
documentation but enters no live equation.}  Second, the rule
```
  (The trailing `Second, the rule` anchors the splice; keep the following sentence intact.)
- Acceptance: `grep -c "64.4" documentation/rdp/sections/S10_fiscal_monetary.tex` == 1 (the single
  historical mention inside the footnote); `grep -c "100\\\\,u^{gap}" ...` >= 1.

### C5. S10 — belief-rate equation bridge (L556)

- Locate-by: `grep -n "beta_u^{bel}\\\\,b^{u}_{gap,t}" documentation/rdp/sections/S10_fiscal_monetary.tex`
- OLD: `  \;-\; \beta_u^{bel}\,b^{u}_{gap,t}`
- NEW: `  \;-\; \beta_u^{bel}\,\bigl(100\,b^{u}_{gap,t}\bigr)`

### C6. `S03_expectations.tex` — eq:belief_policy + value (L128–131)

- Locate-by: `grep -n "beta\^{bel}_u\\\\,b\^{\\\\hat{u}}_t" documentation/rdp/sections/S03_expectations.tex`
- OLD: `    \;-\; \beta^{bel}_u\,b^{\hat{u}}_t \;+\; \varepsilon^{\hat{\imath}}_t,`
- NEW: `    \;-\; \beta^{bel}_u\,(100\,b^{\hat{u}}_t) \;+\; \varepsilon^{\hat{\imath}}_t,`
- AND, two lines below — OLD: `$\alpha_i^{bel} = 0.0441$ (estimated), and unemployment response $\beta^{bel}_u = 9.90$`
- NEW: `$\alpha_i^{bel} = 0.0441$ (estimated), and unemployment response $\beta^{bel}_u = 0.099$ (native units on the explicit $\times 100$ bridge; effective model-unit loading $9.90$)`

### C7. S03 — A0 discussion (L180)

- Locate-by: `grep -n "with .beta\^{bel}_u = 9.90.\." documentation/rdp/sections/S03_expectations.tex` (or plain `grep -n "9.90" `)
- OLD: `$-\beta^{bel}_u\,b^{\hat{u}}_t$ (equation~\ref{eq:belief_policy}) with $\beta^{bel}_u = 9.90$.`
- NEW: `$-\beta^{bel}_u\,(100\,b^{\hat{u}}_t)$ (equation~\ref{eq:belief_policy}), an effective model-unit loading of $9.90$ ($\beta^{bel}_u = 0.099$ native).`

### C8. S03 — admissibility paragraph (L514)

- OLD: `Second, the policy row's strong unemployment response ($\beta^{bel}_u = 9.90$) is admissible`
- NEW: `Second, the policy row's strong unemployment response (effective model-unit loading $9.90$; native $\beta^{bel}_u = 0.099$ on the explicit $\times 100$ bridge) is admissible`
  (The "explosive above $2.73$" threshold two lines later is in effective model units — leave it.)

### C9. `S01_intro.tex` (L158–160)

- OLD (3 lines, verbatim):
```
unemployment gap).  The Taylor rule is estimated on the unemployment gap with $\beta_u = 64.4$
on the fraction-class gap, consistent with the RBA's documented unemployment-gap
monetary-policy reaction \citep{cusbert2018martin}.
```
- NEW:
```
unemployment gap).  The Taylor rule is estimated on the unemployment gap with $\beta_u = 0.644$
(\%/quarter per percentage point, applied to the fraction-class gap through an explicit
$\times 100$ bridge), consistent with the RBA's documented unemployment-gap
monetary-policy reaction \citep{cusbert2018martin}.
```

### C10. `S11_properties.tex` (L249–251)

- OLD (3 lines, verbatim):
```
the $\times 100$ fraction rescale, with $\kappa_w = 34.32/0.0976$ after PV normalization
--- distinct from the Taylor rule's $\beta_u = 64.4$, i.e.\ $0.644$\,\%/q per 1\,pp,
which governs the policy rule's activity response).
```
- NEW:
```
the $\times 100$ fraction rescale, with $\kappa_w = 34.32/0.0976$ after PV normalization
--- distinct from the Taylor rule's $\beta_u = 0.644$\,\%/q per 1\,pp, which multiplies an
explicit $100\,u^{gap}$ bridge and governs the policy rule's activity response).
```

### C11. `appendix/F_solution.tex` (L229–235) — bridge update + FACTUAL FIX

C11a — kappa_w effective-slope error [inferred, cross-checked against S03 L518–521 and S07: the
effective wage-slack slope is 351.7×0.0976×0.01 ≈ 0.34 %/q per pp; the printed 0.644 is beta_u's
number, a copy-paste error]:
- Locate-by: `grep -n "giving .approx 0.644" documentation/rdp/appendix/F_solution.tex`
- OLD fragment: `giving $\approx 0.644$\,\%/q per 1\,pp of unemployment gap)`
- NEW fragment: `giving $\approx 0.34$\,\%/q per 1\,pp of unemployment gap)`

C11b — Taylor sentence:
- OLD (4 lines, verbatim):
```
Conversely, the live Taylor-rule response to the unemployment gap has $\beta_u = 64.4$:
the unemployment gap is fraction-class, the cash rate is percent-class, so the effective
response is $64.4\times 0.01 = 0.644$\,\%/q per pp, matching the belief-Taylor counterpart
after impact-scaling.
```
- NEW:
```
Conversely, the live Taylor rule now carries the bridge explicitly: the native
$\beta_u = 0.644$ (\%/q per pp) multiplies $100\,u^{gap}$, the same product as the
pre-bridge literal $64.4$ on the raw fraction-class gap, so the effective response is
$0.644$\,\%/q per pp, matching the belief-Taylor counterpart after impact-scaling.
```

### C12. `appendix/D_parameters.tex` (L149)

- OLD: `$\beta_u$ & Taylor rule unemployment coefficient (model units) & 64.4 & Est \\`
- NEW: `$\beta_u$ & Taylor rule unemployment coefficient (native \%/q per pp; explicit $\times 100$ bridge in the rule) & 0.644 & Est \\`

### C13. `tables/tab_taylor_rule.tex` (L15 + footnote L24–28)

- OLD row: `$\beta_u$              & Unemployment-gap response$^\dagger$  & 64.4   & Imposed (Okun conversion)     & B1 swap / M2 rescale \\`
- NEW row: `$\beta_u$              & Unemployment-gap response$^\dagger$  & 0.644  & Imposed (Okun conversion)     & B1 swap / B13 native bridge \\`
- OLD footnote (5 lines, verbatim):
```
\noindent\small $^\dagger$ $\beta_u = 64.4$ is in units consistent with the fraction-class
unemployment gap ($0.01 = 1\,\text{pp}$) and the percent-class rate gap: it delivers
$0.644$\,\%/quarter per 1\,pp rise in unemployment ($\approx 2.6$\,pp annual), the
MARTIN class response.  The implied output-gap weight is
$\beta_i = \beta_u \times |\text{okun}| / 100 = 0.0837$ (\emph{see} footnote~\ref{fn:betau_units}).
```
- NEW:
```
\noindent\small $^\dagger$ $\beta_u = 0.644$ is the native value in \%/quarter per percentage
point; the fraction-class unemployment gap ($0.01 = 1\,\text{pp}$) enters the rule through an
explicit $\times 100$ bridge, so the delivered response is $0.644$\,\%/quarter per 1\,pp rise
in unemployment ($\approx 2.6$\,pp annual), the MARTIN class response.  The implied
output-gap weight is $\beta_i = \beta_u \times |\text{okun}| = 0.0837$
(\emph{see} footnote~\ref{fn:betau_units}).
```

### C14. `tables/tab_belief_rate.tex` (L18)

- OLD: `$\beta_u^{bel}$        & Belief unemployment-gap response (contemp.) & 9.90 & Imposed/estimated (LR-matched) & ESAT-BVAR \\[6pt]`
- NEW: `$\beta_u^{bel}$        & Belief unemployment-gap response (contemp.; native, $\times 100$ bridge $\Rightarrow$ effective 9.90) & 0.099 & Imposed/estimated (LR-matched) & ESAT-BVAR \\[6pt]`

### C15. `tables/tab_belief_var_A.tex` — footnote only (L54); MATRIX ENTRY −9.90 STAYS

The A-matrix entry `{$-$9.90}$^\dagger$` (L39) is the companion's EFFECTIVE loading in b_u_gap
space and is unchanged by the re-expression — DO NOT edit the matrix. Also unchanged: all
`5.1182` entries (Phase 2 deferred, §0.2).
- OLD (footnote line, verbatim): `($-\beta_u \cdot b\_\hat{u}_t$, $\beta_u = 9.90$, triangular $A_0$ structure); the row shows the`
- NEW: `($-\beta^{bel}_u \cdot 100\,b\_\hat{u}_t$ with native $\beta^{bel}_u = 0.099$, effective loading $9.90$, triangular $A_0$ structure); the row shows the`

### C16. `tables/tab_s11_peer_comparison.tex` (L36)

- OLD: `\textbf{Unemployment gap} ($\beta_u = 64.4$) \\[3pt]`
- NEW: `\textbf{Unemployment gap} ($\beta_u = 0.644$) \\[3pt]`

### C17. `dynare/make_rdp_var_irfs.m` (L79) — comment only, VALUE STAYS 9.90

- OLD: `beta_u_belief  = 9.90;      % unemployment leg (contemporaneous, model units)`
- NEW: `beta_u_belief  = 9.90;      % unemployment leg (contemporaneous, EFFECTIVE model units = au_pac native 0.099 x the explicit 100* bridge, B13 Phase 1 2026-07-25; the companion A0 needs the effective loading -- keep 9.90)`

### C18. `research/NEXT_STEPS_2026-07-25.md` — register update (items 4.1/4.2)

- OLD 4.1 (2 lines, verbatim):
```
- **4.1 Fraction-class native re-estimation** (B13 scoping): needs IV/SVAR for sigma_q;
  bridges verified correctly placed; beta_u prototype evidence in the B13 report.
```
- NEW 4.1:
```
- **4.1 Fraction-class native re-estimation** (B13): Phase 1 LANDED 2026-07-25 — beta_u=0.644
  and beta_u_belief=0.099 with explicit 100* bridges (IEEE-exact identity; all gates at prior
  values; pins bit-identical). Phase 2 (kappa_pi_belief) ADJUDICATED-DEFERRED: the in-equation
  bridge is an identity forcing NO regen (B13's cascade claim was wrong), but the literal is
  guard-pinned to the frozen companion vintage (check_belief_sync Tier 1a vs aux_consumption.mod
  kappa_pi=5.1182); re-express only inside the next deliberate belief regen. Phase 3 (sigma_q)
  still needs IV/SVAR. See research/model_build/ll_production/long_horizon_2026-07-25/A3_master_plan.md §0.2.
```
- OLD 4.2 (2 lines, verbatim):
```
- **4.2 Capital-share reconciliation** (alpha_k=0.45 vs alpha_nm=0.35): staged plan in the
  D25 report; the one internal inconsistency in the RDP limitation list; own session.
```
- NEW 4.2:
```
- **4.2 Capital-share reconciliation**: CLOSED 2026-07-25 — D25 Stage 2 pruning landed
  (alpha_k/gamma_ulc/gamma_uck removed; "not used" list −3; levels_ss.m carries local
  alpha_k_legacy=0.45) and Stage 1 docs landed (S12 limitation 3 rewritten; levels_ss_report
  regenerated Harrod-neutral, line 9 only). Stage 3 (alpha_nm recalibration toward the ~0.16
  net reconciler) REJECTED — gross-share concept error (D25 §5.3); the 17.65q-vs-6.22q K/Y
  wedge is a disclosed risk-premium feature. Do not re-open without new ABS sector
  capital-income data.
```

### C19. Rebuild + final acceptance

- `bash documentation/rdp/build.sh` → clean exit; grep the newest `_build_logs/build_*.log` for
  `undefined` → zero undefined references/citations.
- Global sweeps (must all hold):
  - `grep -rn "64\.4" documentation/rdp/sections documentation/rdp/appendix documentation/rdp/tables` →
    only the single historical mention inside fn:betau_units (C4).
  - `grep -rn "9\.90" documentation/rdp/sections documentation/rdp/tables` → only effective-loading
    mentions that explicitly pair with native 0.099 (C6/C7/C8/C14/C15) — no bare "= 9.90" claims.
  - `_inventory/` files are frozen scan artifacts of an old vintage — DO NOT edit them.

---

## EXECUTION SUMMARY FOR THE ORCHESTRATOR

Order: A0 → A1–A6 → B1–B6 → B7 (levels_ss regen) → battery 1–7 → C1–C18 → C19 (PDF).
MATLAB budget: levels_ss (1 compile), 3 BK gates, GN check, repin_irf, check_belief_sync — ~6
MATLAB launches; use timeouts up to 600000 ms.
Nothing here requires network, estimation, belief regen, h-vector regen, or any change to
`dynare/aux/*`, `CURRENT_IRF_PINS.txt` content, or any pinned parameter outside beta_u/beta_u_belief
(both bit-identical re-expressions). Human runs Tier-3 at commit time.
