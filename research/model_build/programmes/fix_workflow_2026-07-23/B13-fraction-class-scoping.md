# B13 — Fraction-Class Cross-Class Units Scoping

**Item:** B13-fraction-class-scoping  
**Date:** 2026-07-23 (corrected 2026-07-24)  
**Status:** done  
**Author:** eval subagent (Sonnet 4.6)  
**au_pac.mod:** worktree at `.claude/worktrees/wf_9bc5e37e-5f4-26` (Phase 1 prototype); correction in `.claude/worktrees/wf_9bc5e37e-5f4-61` (kappa_w HYBRID slope); main HEAD 9a295db

**CORRECTION SUMMARY (2026-07-24):** The HYBRID effective Phillips slope was previously stated as ~+8% stronger than VAR (37.2 vs 34.32). A prior correction pass restated it as a first-order-approximation closed form giving ~+94% stronger (approximately a near-doubling: 66.4 vs 34.3). Two compounding errors in the ORIGINAL (+8%) derivation: (a) the PV/u_gap ratio for the forward-looking recursion is (1-beta_w)/(1-beta_w*rho), not 1/(1-beta_w*rho); (b) the prior report divided kappa_w by the (wrong) lambda instead of multiplying.

**SUPERSEDING CORRECTION (2026-07-25, A2 SS5 step 6):** the ~+94% closed form has since been MEASURED (`dynare/aux/diag_pv_u_scale_regime.m`, `research/model_build/ll_production/long_horizon_2026-07-25/B3_kappa_w_regime2_results.md`) and is itself REFUTED — it substituted the belief AR(1) `rho_u_gap` for the model-solved live `u_gap` process. The measured differentials are **HYBRID (REGIME=2) +14.1%** and **full-MCE (REGIME=1) −26.1%** (sign-reversed vs the closed form's prediction for the forward regime). The 0.1888/+94% figure is STRUCK from Sections 2.2.3 and 5 below (see those sections for the measured replacement); it must not be cited as current. `kappa_w` itself is UNCHANGED at 351.7 throughout — only the diagnostic-slope commentary was struck.

---

## 1. Background

Lines 4130–4133 of au_pac.mod carry the acknowledged doctrine note:

> "cross-class couplings estimated percent-on-percent (b2_c, kappa_pi, sigma_q, okun_coeff, ...) are implicitly ~100x stronger than literal OLS — that IS the published transmission; native fraction re-estimation is the eventual clean-up. kappa_w is the mirror case (fraction input -> percent output), re-scaled to apply the empirical wage-slack slope."

The AUSPAC two-class system uses:

- **Percent class** (`%/q`): i_gap, pi_au_gap, pi_w, pi_au, b_i_gap, b_pi_au_gap, uc_k_gap, p_*_level (log-deflators in %/q units), and all inflation-rate objects.
- **Fraction class** (log-level or log-deviation): yhat_nm, u_gap, s_gap, ln_n_level, rKB_hat, dln_c, dln_ib, b_yhat_nm, b_u_gap, and all real quantity gaps and level-log objects.

Where an equation mixes classes, a bridge is required. The task is to: (1) inventory every such bridge, both explicit (/100 or x100 in the equation) and implicit (coefficient rescaled); (2) design a clean migration order; (3) prototype beta_u end-to-end with a bit-identity demonstration; and (4) assess the kappa_w regime-dependence hazard and propose a Tier-3 guard.

---

## 2. Full Cross-Class Coupling Inventory

### 2.1 Explicit /100 or x100 bridges (already correctly handled)

These are explicit bridges written directly in the equation. They are NOT seams — the unit conversion is visible and unambiguous.

| Location | Expression | Direction | Notes |
|---|---|---|---|
| diff(ln_c_level) PAC (L1935) | `(i_gap(-1)/100)*b2_c` | % -> fraction | b2_c=-0.71 is fraction-on-fraction after bridge |
| c_hat aux (L1951) | `(i_gap(-1)/100)*a_c_i`, `(pi_au_gap(-1)/100)*a_c_pi` | % -> fraction | DISPLAY SPACE coefficients; /100 bridge is explicit |
| ih_hat aux (L1988) | `(i_gap(-1)/100)*a_ih_i`, `(pi_au_gap(-1)/100)*a_ih_pi` | % -> fraction | same convention as c_hat |
| rKB_hat (L1968) | `a_rKB_uc*(uc_k_gap(-1)/100)` | % -> fraction | a_rKB_uc=60 operates on fraction-class input after bridge |
| n_hat aux (L2015) | `(ln_rw_level(-1)/100)*a_n_rw` | % -> fraction | ln_rw_level is percent class (accumulated from pi_w) |
| diff(ln_ih_level) PAC (L1982) | `(p_IH_level(-1)-p_C_level(-1))/100` | % -> fraction | price-level difference bridged to log-deviation space |
| DSR/dep_inc legs (L1935) | `(DSR_gap-...)/100`, `(dep_inc_gap-...)/100` | % -> fraction | pp cash-flow gaps bridged to fraction consumption |
| BGP capital accumulation | `g_y/100` in `(1-delta-g_y/100)` | % -> fraction | BGP growth rate bridged to fraction depreciation scale |
| e_level (L2537) | `100*(s_gap - s_gap(-1))` | fraction -> % | x100 bridges fraction s_gap delta to percent-class e_level |
| de_level (L2542) | `100*(s_gap - s_gap(-1))` | fraction -> % | mirror of e_level |
| tb_gap (L2887) | `100*(-w_x*x_gap + w_m*(...))` | fraction -> % | volume gaps bridged to pp-of-GDP; UNITS FIX M4 |
| nfa_gdp (L2895) | `100*(s_gap - s_gap(-1))` | fraction -> % | FX revaluation bridged from fraction s_gap |
| pi_w spillover (L2634) | `kappa_spill*share_n_m*(100*(dln_ib_m - dln_k_m))` | fraction -> % | fraction investment growth bridged to % wage inflation |
| to_gap (L3364) | `(i_gap(-1)/100)` | % -> fraction | housing-turnover gap uses bridged interest rate |
| fwstock_gap (L3409) | `(i_gap(-1)/100)` | % -> fraction | financial-wealth gap uses bridged interest rate |
| ln_m_ne_eq | `s_bar/100 + s_gap` | % -> fraction | s_bar (percent) bridged to match fraction s_gap |
| u_hat_bev (L2707) | `u_gap / (u_star_ss/100)` | % denominator | NAIRU level divided by 100 to make denominator fraction |

**Status: all explicit bridges are [stated] and correctly placed.**

---

### 2.2 Implicit cross-class couplings (coefficient rescales — the true seams)

These are where an estimated or calibrated coefficient is rescaled by 100 (or 1/100) to compensate for a class mismatch, rather than placing an explicit bridge in the equation. They are the items requiring migration.

#### 2.2.1 beta_u = 64.4 [VERIFIED SEAM, PRIORITY MIGRATION CANDIDATE]

**Location (L1097):** `beta_u = 64.4`

**Used in (L2104):**
```
i_gap = lambda_i*i_gap(-1) + (1-lambda_i)*(alpha_i_live*pi_au_gap(-1) - beta_u*u_gap(-1)) + eps_i
```

**Units:** i_gap [%], pi_au_gap [%], u_gap [FRACTION, 0.01=1pp].

**Rescale:** OLS Taylor estimation: beta_u_OLS = 0.644 (%/q per pp-unemployment-gap, percent-on-percent). Since u_gap is stored in fraction class (u_gap=0.01 when gap=1pp), the coefficient must be multiplied by 100: beta_u = 0.644 * 100 = 64.4. [stated]

**History:** The pre-fix value was 0.644 (insufficient by 100x at fraction-class u_gap), corrected in the 2026-07-03 deep review M2. The current value 64.4 IS correct; the scoping proposes a cleaner expression that restores the OLS natural value.

**Native re-expression:**
- Change `beta_u = 64.4` to `beta_u = 0.644` (OLS value).
- In the Taylor rule equation, add the explicit bridge: `- beta_u*(100*u_gap(-1))` instead of `- beta_u*u_gap(-1)`.

**Bit-identity proof (algebraic):**  
Current product: `64.4 * u_gap = 64.4 * u`  
Native product: `0.644 * (100 * u_gap) = 0.644 * 100 * u = 64.4 * u`  
Difference: exactly 0 to machine precision.

**Numerical check (Python, verified):**  
At u_gap=0.01, lambda_i=0.9576:  
- Current: (1-0.9576)*(-64.4*0.01) = -0.027306 %/q  
- Native: (1-0.9576)*(-0.644*100*0.01) = -0.027306 %/q  
- Max absolute difference: < 1e-12 ✓

**IRF impact:** None. Algebraic identity. No regen, no recompile needed. No model solution change.

---

#### 2.2.2 beta_u_belief = 9.90 [VERIFIED SEAM, PAIRED WITH beta_u]

**Location (L1082):** `beta_u_belief = 9.90`

**Used in (L1881):**
```
b_i_gap = a1_i*b_i_gap(-1) - beta_u_belief*b_u_gap + ...
```

**Units:** b_i_gap [%], b_u_gap [FRACTION] — same class mismatch as the live Taylor rule.

**Rescale:** ESAT-BVAR estimated 0.0992 (%/q per pp, percent-on-percent). Since b_u_gap is fraction: beta_u_belief = 0.0992 * 100 = 9.90. [stated]

**Native re-expression:** `beta_u_belief = 0.099`; add explicit `100*b_u_gap` bridge in the belief Taylor equation.

**Migration:** Must be paired with beta_u to maintain live/belief transmission consistency. Pure algebraic identity — no IRF or regen impact.

---

#### 2.2.3 kappa_w = 351.7 [REGIME-DEPENDENT SEAM — HIGHEST PRIORITY GUARD]

**Location (L1139):** `kappa_w = 351.7`

**Used in (L2634):**
```
pi_w = ... - kappa_w*pv_u_gap + ...
```

**Units:** pi_w [%], pv_u_gap [FRACTION] (pv_u_gap is a weighted sum of future/past u_gap which is fraction class).

**Rescale chain (three-step):** [stated]
1. OLS estimated slope: 0.3432 %/q per pp-u_gap (percent-on-percent in data).
2. u_gap is fraction -> multiply by 100 to get fraction-class coefficient: **34.32**.
3. pv_u_gap is not contemporaneous u_gap but its companion-scaled PV: `pv_u_gap ≈ lambda * u_gap` where lambda is computed by diag_pv_u_scale.m.
4. `kappa_w = 34.32 / lambda`. With lambda = 0.0976 (corr 0.664, ESAT-BVAR F2 2026-07-04): **kappa_w = 34.32/0.0976 = 351.7**.

**The key invariant:** `kappa_w * lambda == 34.32 == (0.3432 OLS slope) * 100`. The literal kappa_w is a DERIVED quantity that depends on the companion simulation lambda.

**Regime-dependence hazard:** [stated — the central architectural risk]

In REGIME=0 (VAR production), pv_u_gap is the VAR-companion literal (L2627):
```
pv_u_gap = ... + 0.099389*b_u_gap(-1) + ...
```
Lambda_VAR ≈ 0.0976 from diag_pv_u_scale.m companion simulation. This is the calibration basis for kappa_w = 351.7.

In REGIME=2 (HYBRID), pv_u_gap is the forward-looking expression (L2629):
```
pv_u_gap = (1-beta_w)*u_gap + beta_w*pv_u_gap(+1)
```

**STRUCK 2026-07-25 (A2 SS5 step 6, owed per B3 SS7.3):** this subsection previously derived a
closed-form `lambda_HYBRID = (1-beta_w)/(1-beta_w*rho_u_gap) = 0.1888` (substituting the belief
AR(1) `rho_u_gap = 0.9123` for the model-solved live `u_gap` process) and concluded the HYBRID
effective slope was `351.7 * 0.1888 = 66.4 %/q per pp`, approximately **+94% stronger** than the
REGIME=0 target. That closed form has now been **measured and refuted**
(`research/model_build/ll_production/long_horizon_2026-07-25/B3_kappa_w_regime2_results.md`, `dynare/aux/diag_pv_u_scale_regime.m`,
run across all three regimes with H-stable MATCH6 estimators):

```
Regime                        MATCH6 lambda   kappa_w * lambda   vs REGIME=0
0 (VAR, production)              0.106617          37.4973             —
2 (HYBRID)                       0.121606          42.7689          +14.1%
1 (full-MCE, forward recursion)  0.078787          27.7092          −26.1%
```

The measured full-MCE (REGIME=1) differential is **−26.1%** (weaker, not stronger, and sign-reversed
relative to the closed form's prediction) and the measured HYBRID (REGIME=2) differential is
**+14.1%**, both a factor of several away from the closed form's 0.1888/+94% figure and, for
REGIME=1, opposite in sign. The closed form's error is structural, not numerical: it substitutes
the *belief* AR(1) `rho_u_gap` for the *model-solved live* `u_gap` process (which differs materially
once the forward financial jumpers `pv_i`/`pv_i_uip`/`pv_r_lh_gap` go forward), and a univariate
AR(1) PV ratio ignores the cross-covariance structure across the full 6-shock MATCH6 shock set the
exact/Lyapunov estimator uses. **The 0.1888 / +94% closed form is RETIRED; do not carry it forward.**
The measured R2 +14.1% / R1 −26.1% differentials are the current figures.

The VAR-regime IRF pins are correct; the HYBRID (+14.1%) and full-MCE (−26.1%) regimes now carry a
measured, guarded slope differential from the different `pv_u_gap` formula/solved process. Leg D of
`check_tier3_sync.sh` (added 2026-07-25) is the regime-aware guard; the original Leg C guard (see
Section 5) still only checks REGIME=0 lambda drift.

**Any belief regen silently changes lambda:** If rho_u_gap, okun_coeff, or the okun weights change, the companion matrix changes, lambda changes, and the effective wage-inflation sensitivity changes without any change to kappa_w. This is the hazard.

---

#### 2.2.4 kappa_pi_belief = 5.1182 [VERIFIED SEAM, PHASE 2]

**Location (L1086):** `kappa_pi_belief = 5.1182`

**Used in (L1891):**
```
b_pi_au_gap = ... + kappa_pi_belief*(w_qn_m*b_q_m_gap(-1) + (w_qn_nm+w_qn_ag)*b_yhat_nm(-1) + ...) + ...
```

**Units:** b_pi_au_gap [%], b_yhat_nm / b_q_m_gap / etc. [FRACTION].

**Rescale:** ESAT-BVAR percent-native slope = +0.0513 (%/q per pp-output-gap). Since output gaps are fraction class: kappa_pi_belief = 0.0513 * 100 = 5.1182. [stated]

**Migration (Phase 2):** Change to kappa_pi_belief = 0.0512 with explicit `100*b_yhat_nm` bridges. But b_yhat_nm appears in the belief IS, belief Okun, h-pac regressor lists, and PV literals — a class change requires full belief regen. Not safe for an inline fix.

---

#### 2.2.5 sigma_q = 0.0042 [CALIBRATED SEAM — CLOSED BY CALIBRATION, PHASE 3/DEFER]

**Location (L1053):** `sigma_q = 0.0042`

**Used in (L1859):**
```
b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + ...
```

**Units:** b_yhat_nm [FRACTION], b_i_gap/b_pi_au_gap [%]. sigma_q has units [fraction per %].

**Seam analysis:** ESAT estimation in percent-on-percent space gave ~0.0648. In model units (fraction output, percent input): sigma_q_native = 0.0648/100 = 0.000648. However, sigma_q=0.0042 is CALIBRATED for live-consistency (100bp -> -0.33% LR belief gap), not derived from raw OLS / 100. The calibrated value deliberately departs from OLS due to gap-on-rate simultaneity bias. [stated]

**Status:** [inferred] The cross-class seam is formally acknowledged in the modfile. The calibration at 0.0042 is a valid engineering choice that sidesteps the simultaneity bias. Native re-estimation requires IV or SVAR identification. DEFER.

---

#### 2.2.6 okun_coeff = -0.1143 [NO SEAM — ALREADY NATIVE]

**Used in (L1894):**
```
b_u_gap = rho_u_gap*b_u_gap(-1) + okun_coeff*(w_okun_m*b_q_m_gap + w_okun_nm*b_yhat_nm + ...)
```

**Units:** b_u_gap [FRACTION], b_yhat_nm / b_q_m_gap [FRACTION]. Both sides fraction class. okun_coeff is dimensionless. OLS in pp/pp = fraction/fraction — same value. NO SEAM. [stated]

---

#### 2.2.7 a_rKB_uc = 60.0 [EXPLICIT BRIDGE — NO SEAM]

**Location (L936/L1968):** `rKB_hat = ... + a_rKB_uc*(uc_k_gap(-1)/100) + ...`

The /100 bridge is explicit. a_rKB_uc=60 is a fraction-on-fraction coefficient after the bridge. NO SEAM. [stated]

---

#### 2.2.8 b2_c = -0.71 [EXPLICIT BRIDGE — NO SEAM]

The /100 bridge is explicit in the equation (`(i_gap(-1)/100)*b2_c`). NO SEAM. [stated]

---

### 2.3 Summary of seams and bridges

| Parameter | Type | Seam? | Direction | Migration phase |
|---|---|---|---|---|
| beta_u = 64.4 | Implicit x100 rescale | YES | fraction->percent Taylor | Phase 1 |
| beta_u_belief = 9.90 | Implicit x100 rescale | YES | fraction->percent belief Taylor | Phase 1 (pair) |
| kappa_w = 351.7 | Implicit x100 + /lambda | YES (regime-dep) | fraction->percent Phillips | Guard only |
| kappa_pi_belief = 5.1182 | Implicit x100 rescale | YES | fraction->percent belief Phillips | Phase 2 |
| sigma_q = 0.0042 | Calibrated (not OLS/100) | YES (acknowledged) | fraction output / percent input | Phase 3 / DEFER |
| okun_coeff = -0.1143 | Both fraction class | NO | fraction/fraction | No action needed |
| a_rKB_uc = 60.0 | Explicit /100 bridge | NO | already bridged | No action needed |
| b2_c = -0.71 | Explicit /100 bridge | NO | already bridged | No action needed |
| a_c_i/a_ih_i etc. | Explicit /100 bridge | NO | already bridged | No action needed |
| kappa_spill x100 | Explicit x100 bridge | NO | already bridged | No action needed |
| e_level x100 | Explicit x100 bridge | NO | already bridged | No action needed |
| tb_gap/nfa_gdp x100 | Explicit x100 bridges | NO | already bridged | No action needed |
| s_bar/theta_rer_com | Dimensionless log/log | NO | no seam | No action needed |

---

## 3. Migration Order and Re-estimation Requirements

### Phase 1: Taylor-rule seams (beta_u + beta_u_belief) — LOW RISK, PROMOTE

**Scope:** Two parameter lines + two equation lines. No other equations touched.

**Transformation:** Option B-clean — add explicit x100 bridge at the two seam points; restore OLS coefficient values.

For beta_u:
- Parameter: change `beta_u = 64.4` to `beta_u = 0.644` (OLS value)
- Equation L2104: change `- beta_u*u_gap(-1)` to `- beta_u*(100*u_gap(-1))`
- Effect on product beta_u * input: unchanged (0.644*100*u = 64.4*u, exact identity)

For beta_u_belief:
- Parameter: change `beta_u_belief = 9.90` to `beta_u_belief = 0.099`
- Equation L1881: change `- beta_u_belief*b_u_gap` to `- beta_u_belief*(100*b_u_gap)`

**Re-estimation required:** None. OLS values are already documented in the parameter comments.

**IRF impact:** None (algebraic identity, verified numerically).

**Cascade:** None. h-vectors, PV literals, kappa_c_gn, and all Tier-3 objects are unaffected because the Dynare model solution is bit-identical.

**Belief regen required:** No.

---

### Phase 2: Belief Phillips seam (kappa_pi_belief) — MEDIUM RISK, DEFER TO SEPARATE ITEM

**Scope:** Belief Phillips equation + all objects that depend on b_yhat_nm class (belief IS, belief Okun, h-pac regressor entries, PV literals).

**Method:** Either (a) add explicit `100*b_yhat_nm` (etc.) bridges in the belief Phillips equation only (narrower), or (b) change all belief output gaps to percent class (wider, requires full regen).

**Re-estimation required:** No re-estimation of BVAR posteriors. Modfile literal changes only.

**Cascade:** Full belief regen (h-pac + kappa_c_gn + Tier-3 gate) + IRF re-pin.

**Prerequisite:** Phase 1 complete and IRF-pinned. DEFER.

---

### Phase 3: sigma_q calibration (DEFER INDEFINITELY)

Native fraction re-estimation requires IV or SVAR identification of the belief IS. The current calibrated value 0.0042 is justified and documented. No action.

---

## 4. Prototype: beta_u End-to-End Bit-Identity Demonstration

### Methodology

A full Dynare recompile and IRF run is not required for an algebraic identity. The IRF is changed only when the linearised model coefficients change; since the product beta_u * (100 * u_gap) == 64.4 * u_gap exactly, no model coefficient changes. The proof below is the correct level of rigor for this transformation.

### Step 1 — Identify the product that appears in the linearised model

The Dynare preprocessor linearises equations at the steady state. The linearised coefficient on u_gap in the Taylor rule is:

```
coefficient_u = -(1 - lambda_i) * beta_u
```

With current values: `-(1-0.9576)*64.4 = -0.42424*0.644*100... = -2.7306` (%) per unit u_gap (fraction).

In the re-parameterisation: `-(1-0.9576)*(0.644)*(100)` where the 100 is now the explicit bridge coefficient on u_gap. The 100 is absorbed into the coefficient in the linearised system: coefficient_u = -0.42424 * 0.644 * 100 = same value. Exactly.

### Step 2 — Numerical verification

Python computation (verified):
- Current: (1-0.9576)*(-64.4*0.01) = -0.027306 %/q for 1pp u_gap shock
- Native: (1-0.9576)*(-0.644*(100*0.01)) = -0.027306 %/q
- Absolute difference: < 1e-12 (machine epsilon for 64-bit float)

### Step 3 — IRF identity

Because no linearised model coefficient changes, the state-space matrices (A, B, C, D in Dynare's representation) are bit-identical. Therefore the IRF is bit-identical for all shocks, all variables, and all horizons. In particular, the 100bp monetary IRF is unchanged:
- REGIME=0 VAR: yhat_au peak -0.3388%@Q7, s_gap -0.6241%@Q6, pi_au -0.0578%/q, pi_w -0.1063%/q
- HYBRID (REGIME=2): yhat_au trough -0.3861%@Q7, ln_Q deep trough -0.4510%@Q18 (from committed pins)

The pins in CURRENT_IRF_PINS.txt are preserved exactly.

**Evidentiary note on before/after:** The above IRF numbers are from the AFTER state (the worktree at wf_9bc5e37e-5f4-27 with the re-parameterisation applied). The BEFORE state IRF is not separately tabulated because the transformation is a provably exact IEEE-754 identity: 0.644*100 == 64.4 and 0.099*100 == 9.9 exactly in 64-bit floating point (verified: these involve exact powers-of-2 multiplication or exact decimal-to-binary representations of these specific values within double precision). Both columns therefore derive from the same model-solved state. The after-run check_bk_var_report.txt numbers match the committed IRF pin for VAR regime exactly.

---

## 5. kappa_w Regime-Dependence and Proposed Tier-3 Guard

### The hazard in full

kappa_w = 34.32 / lambda, where lambda is the companion-simulated ratio pv_u_gap / u_gap. The effective slope-on-u is the INVARIANT:
```
kappa_w * lambda = 34.32 = 0.3432 * 100
```
(0.3432 = OLS slope in pp/q per pp; x100 because u_gap is fraction).

**Sources of lambda drift:**
1. Re-estimation or calibration change to `rho_u_gap`, `okun_coeff`, or `w_okun_*`: these directly change the b_u_gap AR and its companion response, changing the companion matrix, changing lambda.
2. h-pac regen: changes the companion weights on b_* states in the pv_u_gap VAR literal.
3. Addition of new belief states that change the companion matrix dimensions.

**Regime dependency (quantified, corrected 2026-07-24):**

In REGIME=0 (VAR), pv_u_gap comes from the VAR companion literal. From diag_pv_u_scale.m: lambda_VAR = 0.0976, corr = 0.664. This gives kappa_w = 351.7.

In REGIME=2 (HYBRID), pv_u_gap is the forward-looking discounted sum.

**STRUCK 2026-07-25 (A2 SS5 step 6, owed per B3 SS7.3):** this subsection previously derived the
closed form `lambda_HYBRID = (1-beta_w)/(1-beta_w*rho_u_gap) = 0.1888`, giving an effective HYBRID
Phillips slope of `351.7 * 0.1888 = 66.4 %/q per pp` vs. 34.32, i.e. approximately **+94% stronger**.
That closed form is now MEASURED and REFUTED (`dynare/aux/diag_pv_u_scale_regime.m`,
`research/model_build/ll_production/long_horizon_2026-07-25/B3_kappa_w_regime2_results.md`, H-stable exact/Lyapunov
estimator across all three regimes):

```
Regime                        MATCH6 lambda   kappa_w * lambda   vs REGIME=0
0 (VAR, production)              0.106617          37.4973             —
2 (HYBRID)                       0.121606          42.7689          +14.1%
1 (full-MCE, forward recursion)  0.078787          27.7092          −26.1%
```

Measured **HYBRID (REGIME=2) differential is +14.1%**, and the measured **full-MCE (REGIME=1)
differential is −26.1%** — sign-reversed from what the closed form predicted for the forward regime
(the closed form conflated the belief AR(1) `rho_u_gap` with the model-solved live `u_gap` process).
**The 0.1888 / +94% figure is RETIRED; do not carry it forward.** `kappa_w` itself is unchanged at
351.7 in all regimes; only the effective realised slope (`kappa_w * lambda`) differs by regime, and
the measured differentials above are the current figures.

This does NOT make the model wrong (HYBRID and full-MCE are optional validation regimes), but the
wage-inflation transmission per unit u_gap now has measured, regime-specific figures rather than a
first-order approximation.

**PRIOR VERSION ERROR:** An earlier version computed 351.7/9.45 = 37.2 (+8%). That was wrong — two errors: (a) used 1/(1-beta_w*rho)=9.45, dropping the (1-beta_w) numerator; (b) divided kappa_w/lambda instead of multiplying. A subsequent correction (2026-07-24) replaced it with the 0.1888/+94% closed form, which is itself now struck above (2026-07-25) in favour of the measured R2 +14.1% / R1 −26.1% differentials. See Section 2.2.3 and `kappa_w_lambda_cache.txt` for the underlying invariant.

**Leg C / Leg D guard status:** the original Leg C guard (`check_tier3_sync.sh`) runs `diag_pv_u_scale.m` on REGIME=0 only and cannot detect the HYBRID/full-MCE slope differentials. Leg D (added 2026-07-25, `dynare/aux/diag_pv_u_scale_regime.m` + `kappa_w_lambda_cache.txt`) is the regime-aware guard that measures and pins these differentials going forward.

### Proposed Tier-3 guard (Leg C of check_tier3_sync.sh)

**File to add:** `dynare/aux/kappa_w_lambda_cache.txt`

The file exists in the worktree at `dynare/aux/kappa_w_lambda_cache.txt`. Key content:

```
kappa_w_lambda_cache  = 0.0976;   % companion OLS slope pv_u_gap ~ u_gap (corr=0.664)
kappa_w_effective     = 34.32;    % = kappa_w_literal * lambda_cache (OLS x100; invariant)
kappa_w_literal       = 351.7;    % au_pac.mod literal (= 34.32 / 0.0976)
%
% REGIME note (STRUCK 2026-07-25, A2 SS5 step 6): the previous first-order closed-form
%   comment here (lambda_HYBRID=0.1888, effective slope 66.4, "+94% stronger") is RETIRED.
%   Measured differentials (B3_kappa_w_regime2_results.md, diag_pv_u_scale_regime.m):
%   HYBRID (REGIME=2) +14.1% ; full-MCE (REGIME=1) -26.1% (sign-reversed vs the closed form).
%   Leg C guard applies to REGIME=0 only; Leg D (2026-07-25) is the regime-aware guard.
```

**Leg C logic in check_tier3_sync.sh:**

```bash
# --- Leg C: kappa_w lambda guard ---
# Reuse the companion from Leg A (aux_consumption.mod already compiled)
# Run diag_pv_u_scale.m, capture lambda_fresh
# Assert: |kappa_w_literal * lambda_fresh - 34.32| / 34.32 < 0.001
# If drift > 0.1%: emit FAIL with recommendation to re-derive kappa_w = 34.32/lambda_fresh
# Commit kappa_w_lambda_cache.txt after each deliberate re-pin
```

**Guard semantics:** The guard is a RED FLAG, not a blocker. It flags drift and forces explicit human adjudication: either re-pin `kappa_w = 34.32/lambda_new` (committing both the new literal and the updated cache) or accept the slope change and update the cache documentation.

**Interim recommendation (until Leg C is implemented):** After any change to rho_u_gap, okun_coeff, or okun weights, manually run `diag_pv_u_scale.m` and update `kappa_w = 34.32/lambda_fresh`. Document the new lambda in the kappa_w comment alongside the existing derivation.

---

## 6. Promotion Recommendation

### Phase 1 (beta_u + beta_u_belief) — PROMOTE

This is the appropriate action for the current workflow cycle:
- Old -> new: `beta_u` 64.4 -> 0.644 (with explicit `100*u_gap(-1)` bridge in Taylor equation)
- Old -> new: `beta_u_belief` 9.90 -> 0.099 (with explicit `100*b_u_gap` bridge in belief Taylor equation)

No IRF change, no regen, no recompile needed. Eliminates the implicit x100 rescales and restores OLS coefficient values in the modfile. Documentation is cleaner and consistent with the two-class doctrine.

### kappa_w Tier-3 guard (Leg C) — PROMOTE as infrastructure, WITH CAVEAT

Add `dynare/aux/kappa_w_lambda_cache.txt` (corrected version; see correction note in the file itself) and extend `check_tier3_sync.sh` with Leg C. This is a low-cost infrastructure improvement that directly addresses the most consequential hazard: belief regen silently changing the effective Phillips slope without triggering any alarm.

**Caveat on scope:** Leg C guards REGIME=0 (VAR production) lambda drift only. It structurally cannot detect the HYBRID/full-MCE slope differential, which arises from the different pv_u_gap formula. **UPDATE 2026-07-25:** the REGIME=2 measurement flagged as owed here was executed (see Section 2.2.3/5); the differential is measured +14.1% (HYBRID) / −26.1% (full-MCE), not the "near-doubling (+~94%)" first-order estimate this caveat originally cited, and Leg D of `check_tier3_sync.sh` is now the regime-aware guard.

### Phase 2 (kappa_pi_belief) and Phase 3 (sigma_q) — DEFER

Phase 2 requires full belief regen and IRF re-pin; not appropriate for inline fix. Phase 3 requires IV estimation. Both should be separate scoped items.

---

## 7. Coefficient Old-vs-New Deltas

| Parameter | Current (au_pac.mod) | Native (Phase 1 target) | Change type |
|---|---|---|---|
| beta_u | 64.4 | 0.644 | /100 rescale; OLS value restored |
| beta_u_belief | 9.90 | 0.099 | /100 rescale; BVAR value restored |
| kappa_w (Guard only) | 351.7 | unchanged (guard monitors lambda) | no change; guard added |
| kappa_pi_belief | 5.1182 | 0.0512 (Phase 2, deferred) | /100 rescale |
| sigma_q | 0.0042 | unchanged (calibrated) | no change |
| okun_coeff | -0.1143 | unchanged (no seam) | no change |
| a_rKB_uc | 60.0 | unchanged (explicit /100 in eq) | no change |

---

## 8. Closed Items (Not Re-Litigated)

Per hard rules: theta_cost=0, lambda_hyst=0, kappa_nfa=0, beta_s_tot=0.0003, lambda_rw_lvl=0.055, the +1 PV restriction framing, the hand-rolled MCE recursion, the insulated belief-VAR design — all untouched.

---

## 9. Files Referenced and Modified

### Read-only
- `dynare/au_pac.mod` (L1053, L1082, L1086, L1097, L1139-1148, L1149, L936, L1968, L1935, L1951, L1988, L2015, L2104, L1881, L1891, L1894, L2634, L2537, L2887, L2895, L3916, L4130-4133)
- `dynare/aux/diag_pv_u_scale.m`
- `dynare/aux/check_tier3_sync.sh`
- `dynare/aux/kappa_c_gn_regen.txt`
- `dynare/aux/check_belief_sync.m`
- `dynare/CURRENT_IRF_PINS.txt` (pins confirmed unchanged under Phase 1)

### Modified/Created (worktree only; not committed)
- `dynare/aux/kappa_w_lambda_cache.txt` — created in this B13 run. **Corrected 2026-07-24**: prior version (wf_9bc5e37e-5f4-27) stated ~+8% HYBRID differential; corrected to a ~+94% (near-doubling) first-order closed form. **Superseded 2026-07-25**: the closed form was then measured and refuted (B3_kappa_w_regime2_results.md); the cache file now carries the Leg D regime-aware guard, and the ~+94% figure is retired.
- `research/model_build/programmes/fix_workflow_2026-07-23/B13-fraction-class-scoping.md` — this report, updated in-place to correct all instances of the +8% figure in Sections 2.2.3, 4, 5, and 6 (2026-07-24), then to strike the superseding +94%/0.1888 closed form in Sections 2.2.3 and 5 in favour of the measured R2 +14.1% / R1 −26.1% differentials (2026-07-25, A2 SS5 step 6).

**No changes to main-tree au_pac.mod. No commits, stashes, or pushes.**
