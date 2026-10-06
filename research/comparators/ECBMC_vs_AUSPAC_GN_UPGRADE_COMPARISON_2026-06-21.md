# ECB-MC vs AUSPAC — consumption PAC & growth-neutrality (post GN-upgrade)

**Purpose.** A precise, honest side-by-side of the consumption error-correction block and its
growth-neutrality treatment in **ECB-MC** (the ECB Macroeconomic Model, wp3119 / ECB-BASE family,
Appendices E–F) versus **AUSPAC** as of the 2026-06-21 *GN-upgrade*. Written for an ECB audience: it
states what is structurally identical, what is a deliberate Australian deviation, and *why* (data
identification / Blanchard-Kahn stability), with equation-level evidence on both sides.

**One-line summary.** AUSPAC and ECB-MC share the *same* FR-BDF PAC error-correction architecture and, after
the GN-upgrade, the *same* growth-neutrality device (a Dynare-minted correction on lagged potential-output
growth). The remaining differences are deliberate and documented: AUSPAC works in **de-drifted gap space**
(SS=0 deviations) where ECB-MC works in **trending levels**, and AUSPAC's consumption long-run target is a
**reduced-form / AU-calibrated** version of ECB-MC's structural wealth-plus-permanent-income cointegration.

---

## 0. TL;DR comparison table

| Dimension | ECB-MC | AUSPAC (GN-upgrade) | Status |
|---|---|---|---|
| PAC host form (EC + AR lags + forward term + GN term) | `Δlog(DE_HH_COR)` | `diff(ln_c_level)` | **Identical** |
| Error-correction to a long-run target | `OCOR` (levels cointegration) | `c_hat` (stationary gap) | **Same role, different space** |
| Growth-neutrality term | `gn_corr · DE_H_Q_YER400(-1)` (potential growth, level) | `kappa_c_gn · (dln_y_star(-1)−g_y)` (potential growth, deviation) | **Structurally matched** ★ |
| GN coefficient source | Dynare PAC `growth_neutrality_correction` | *Same* Dynare device, minted offline (`aux_consumption_dd.mod`) | **Same device** |
| Forward/expectation term | `DE_CONS_PAC_PE` backward companion-VAR, multivariate | `pac_expectation_pac_c` backward companion-VAR, 18-state multivariate | **Equivalent** |
| Expectation regime (live) | Backward-VAR PAC (App E = 0 leads) | REGIME=0/2 backward-VAR PAC | **Same** |
| LR consumption target content | net wealth `TWR` + permanent labour/transfer/property income | wealth + labour/transfer/property *gaps*, AU-calibrated small | **Partially aligned** |
| Modelling space | Trending levels | De-drifted deviations (SS=0) | **Deliberate AU choice** |
| Aggregation identity (nominal P·Q) | Live endogenous nominal shares | Fixed-weight report-only overlay (migration in progress) | **Open gap** |

★ = the change this document is about.

---

## 1. The shared architecture: FR-BDF Polynomial Adjustment Cost (PAC)

Both models implement the **same** FR-BDF / ECB-BASE PAC error-correction equation: a behavioural flow
adjusts toward a long-run target with (i) an error-correction term, (ii) own lagged differences, (iii) a
discounted forward-expectation term, and (iv) a growth-neutrality correction.

**ECB-MC consumption host** (`.scratch_refs/ecb_mc_equations.txt`, the `Δlog(DE_HH_COR)` equation):

```
Δlog(DE_HH_COR) = de_gamma_cons * (
      de_ecm_pac_cons * ( log(DE_HH_OCOR(-1)) − log(DE_HH_COR(-1)) )   // error-correction to target
    + de_hh_cor_pac_de_hh_cor_L1 * Δlog(DE_HH_COR(-1))                 // own AR lag
    + DE_CONS_PAC_PE                                                   // PAC forward expectation (companion-VAR)
    + pac_consumption_pac_growth_neutrality_correction * DE_H_Q_YER400(-1) )  // growth-neutrality
  + de_hh_cor_pac_de_hh_dsl_con_lt_10y * Δ(DE_HH_L_CON)                // lending-rate pass-through
  + (1 − de_gamma_cons) * de_dlyhlt * DE_DLYHLT                        // hand-to-mouth income growth
  + res_DE_HH_COR
```

**AUSPAC consumption host** (`dynare/au_pac.mod`, `name='ln_c_level'`, ~line 1793):

```
diff(ln_c_level) =  b0_c*(c_hat(-1) − ln_c_level(-1))          // error-correction to target c_hat
                  + b1_c*diff(ln_c_level(-1))                  // own AR lag
                  + pac_expectation_pac_c                      // PAC forward expectation (companion-VAR)
                  + kappa_c_gn*(dln_y_star(-1) − g_y)          // growth-neutrality  ★ GN-UPGRADE
                  + (i_gap(-1)/100)*b2_c + yhat_au*b3_c        // AU short-run gap regressors
                  + b_HtM*(wt_H_real_gap − yhat_au) + b_HtM_tr*(…) + b_HtM_pr*(…)  // split hand-to-mouth
                  + alpha_c_r*pv_r_lh_gap + alpha_c_w*wealth_gap + lambda_toti*tot_gap
                  + eps_c;
```

Line-by-line the two are the same object:

| Role | ECB-MC | AUSPAC |
|---|---|---|
| EC speed | `de_ecm_pac_cons` | `b0_c` (0.2307, AU OLS) |
| EC target | `log(DE_HH_OCOR)` | `c_hat` |
| Own AR lag | `de_hh_cor_pac_de_hh_cor_L1` | `b1_c` (0.0100) |
| Forward term | `DE_CONS_PAC_PE` | `pac_expectation_pac_c` |
| **Growth-neutrality** | `gn_corr · DE_H_Q_YER400(-1)` | `kappa_c_gn · (dln_y_star(-1)−g_y)` |
| Hand-to-mouth | `(1−γ)·DLYHLT` (combined) | `b_HtM·(…)+b_HtM_tr·(…)+b_HtM_pr·(…)` (split L/T/P) |
| Rate pass-through | `Δ(DE_HH_L_CON)` | `(i_gap/100)·b2_c` + financial gaps |

AUSPAC adds AU-identified short-run gap regressors and splits hand-to-mouth income into
labour/transfer/property (different MPCs estimated on AU data); otherwise the skeleton is identical.

---

## 2. ★ The growth-neutrality term — what the GN-upgrade changed

This is the substantive convergence. **Growth-neutrality** is the device that keeps a forward-looking PAC
equation from permanently drifting off its target when the economy grows at trend: the forward-looking host
must put a specific loading on the target's *trend growth*. In the FR-BDF/Dynare PAC machinery that loading
is a **minted scalar** — `..._pac_growth_neutrality_correction` — computed from the discount factor and the
host's AR structure alone (independent of the growth *rate*).

### ECB-MC
```
pac_consumption_pac_growth_neutrality_correction * DE_H_Q_YER400(-1)
```
- `DE_H_Q_YER400(-1)` = lagged annualised **potential-output growth** (a level object with a non-zero
  trend mean, because ECB-MC is a trending-levels model).
- The coefficient is the Dynare PAC growth-neutrality correction.

### AUSPAC — *before* the GN-upgrade (retired)
```
b_PAC_c * dy_bar_gap(-1)      // b_PAC_c = 0.8263 (estimated)
```
- `dy_bar_gap` was an **exogenous, degenerate random-walk observable** (a measured trend-GDP-growth gap,
  σ = 0.0005), and `b_PAC_c` was a free **estimated** loading. So the old term was an empirical proxy, not
  the structural growth-neutrality object: it loaded a near-inert measured series with a hand-estimated
  coefficient, and was disconnected from the model's own potential-growth dynamics.

### AUSPAC — *after* the GN-upgrade (live)
```
kappa_c_gn * (dln_y_star(-1) − g_y)     // kappa_c_gn = 0.0607862979381021 (minted)
```
- `dln_y_star` = the model's **structural potential-output growth** (VA-weighted sum of the five sector
  potentials); `(dln_y_star − g_y)` is its deviation from the balanced-growth rate `g_y` (SS = 0).
- `kappa_c_gn` is **minted by the identical Dynare PAC growth-neutrality device** — extracted from a
  standalone `trend_component_model` consumption mint (`dynare/aux/aux_consumption_dd.mod`,
  `pac_c_pac_growth_neutrality_correction = 0.0608`).

### Why this is the ECB-MC form
The two growth-neutrality terms are now the **same construction**:

> *(Dynare-minted growth-neutrality correction)* × *(lagged potential-output growth)*

The only difference is **centering**, which is forced by the modelling space, not by economics:
- ECB-MC loads the **level** `DE_H_Q_YER400(-1)` (non-zero trend mean) because it is a trending-levels model.
- AUSPAC loads the **deviation** `(dln_y_star(-1) − g_y)` (SS = 0) because it is de-drifted; the steady-state
  constant `kappa_c_gn·g_y` is absorbed in AUSPAC's steady-state block, so the *dynamics* are identical.

**Verification (this build).** All three expectation regimes pass the Blanchard-Kahn gate; steady-state
residual 4e-16 (unchanged). The 100bp monetary IRF is **identical** with and without the GN-upgrade
(−0.4368% hybrid peak both ways) — exactly as theory requires, because a *demand* shock moves the output
*gap*, not the potential-growth *trend*; the GN term is orthogonal to monetary policy. The term is **live**
on supply/potential shocks (e.g. `dln_c` responds to a mining-output shock −7e-4), where the retired
`dy_bar_gap` proxy was inert. So consumption now forward-anticipates *endogenous* potential growth — the
intended ECB-MC permanent-income content — with the structural (minted), not estimated, loading.

---

## 3. The forward / expectation term — both multivariate backward-VAR

A key point for the ECB: AUSPAC's PAC expectation is **as rich as ECB-MC's**, and deliberately so.

- **ECB-MC** `DE_CONS_PAC_PE` is a backward companion-VAR ("satellite") forecast over the common state
  vector — EA/DE inflation, output gap, the policy rate and its expectation, plus the income gaps — with no
  forward leads (App E carries 0 leads; both models run REGIME=0 *purely backward* PAC). It is a genuinely
  multi-channel forecast.
- **AUSPAC** `pac_expectation_pac_c` is the corresponding backward companion-VAR forecast, here a frozen
  **18-state** h-vector loading `yhat_nm, q_m_gap, i_gap, pi_au_gap, u_gap, ibar, pi_m, piQ, …` plus the
  target's own lag (`au_pac.mod` ~line 1785). It carries the same monetary-transmission content (policy rate,
  inflation, unemployment, output gaps).

**Implication for the GN-upgrade design.** Keeping this 18-state forecast (the chosen "Path 1") is what makes
the upgrade *maximally* ECB-MC-faithful: ECB-MC's `DE_CONS_PAC_PE` is multivariate, so a hypothetical
"fully native" 2-state forecast (target-trend only, gap-blind) would have moved *away* from ECB-MC, not
toward it. The GN-upgrade aligns the growth-neutrality term **while preserving** the ECB-MC-style
multivariate expectation.

---

## 4. The long-run consumption target — `OCOR` vs `c_hat`

### ECB-MC — structural wealth + permanent income (levels cointegration)
```
log(DE_HH_OCOR) = log(DE_HH_TWR)                                  // net total wealth (financial + housing)
                + de_beta_cons_l*(log(DE_HH_EDIRL) − log(DE_HH_TWR))   // permanent labour income
                + de_beta_cons_t*(log(DE_HH_DIRT)  − log(DE_HH_TWR))   // permanent transfer income
                + de_beta_cons_p*(log(DE_HH_EDIRP) − log(DE_HH_TWR))   // permanent property income
                + de_beta_cons_trend*DE_TTREND + const
```
An Ando-Modigliani life-cycle target: consumption is anchored on **net wealth** with small permanent-income
composition adjustments; the income legs are forward-discounted expectations (`EDIRL/EDIRP`).

### AUSPAC — reduced-form gap with the same legs, AU-calibrated (`c_hat`, ~line 1816)
```
c_hat = rho_c_aux*c_hat(-1)                                       // AR(1) persistence (stationary)
      + (ln_QN_cyc(-1) − ln_QN_g(-1))*a_c_y                       // permanent-income base (potential, net of own-prod G)
      + a_c_w*wealth_gap(-1)                                      // wealth anchor   (TWR analog)
      + beta_cl*wt_H_real_gap(-1)                                 // labour-income leg  (EDIRL analog)
      + beta_ct*tr_H_real_gap(-1)                                 // transfer-income leg (DIRT analog)
      + beta_cp*prop_H_real_gap(-1)                               // property-income leg (EDIRP analog)
      + (i_gap/100)*a_c_i + (pi_au_gap/100)*a_c_pi + u_gap*a_c_u + …
      + eps_var_c;
```

**The same economic content is present** — wealth + labour/transfer/property permanent-income legs — but in
AUSPAC it is a **stationary AR(1) gap** whose legs are *deviations from steady state*, not an I(1) levels
cointegration. Deliberate differences and their reasons:

| Item | ECB-MC | AUSPAC | Reason |
|---|---|---|---|
| Target space | I(1) levels cointegration | Stationary AR(1) gap (SS=0) | gap-space architecture (§5) requires stationary targets |
| Wealth | full net wealth `TWR` (I(1) stock), LR anchor | `wealth_gap` (bounded, housing-primary + bounded financial leg) | AU has no ABS-backed net-wealth stock; I(1) wealth breaks gap-reversion |
| Income legs | forward-discounted permanent income, ECB-magnitude (labour ~0.8) | AU-calibrated small (sweep-refuted ~0.8: BK-infeasible on the 55%-of-GDP block) | AU identification + Blanchard-Kahn stability |
| Property leg | present | present but signs checked; dropped where AU wrong-signed | AU data |

Honest caveat: AUSPAC's wealth→consumption is now a genuine cointegrating channel (a house-price boom raises
consumption ~+0.18% vs the old ~+0.077% short-run-only), but the loadings are AU-calibrated, the wealth
object is a bounded reverting composite (not ECB's I(1) `TWR`), and the external/NFA wealth leg remains gated.

---

## 5. The foundational difference: trending levels vs de-drifted gap space

This is the structural choice from which most remaining differences follow, and the ECB will likely ask about
it directly.

- **ECB-MC**: GDP is the **primitive** (the chained expenditure aggregate); the output gap is a *derived
  identity* `DE_G_YER = 100·(log DE_YER − log DE_T_YER)`. Gap stationarity is **inherited** for free from the
  error-correcting components.
- **AUSPAC**: the output **gap is the behavioural primitive** (`yhat_nm = rho_ynm·yhat_nm(-1) + yhat_dom`);
  GDP is derived (`ln_Q = ln_QN + yhat_au`). Everything is modelled as a **de-drifted deviation** (SS=0).

**Why AUSPAC chose this — and why it cannot simply adopt ECB-MC's levels form as a drop-in.** Because the
AUSPAC gap is a *cumulated* demand object with feedback, it is stationary only if de-drifted component growth
sums to zero in the long run, which AU data does not deliver. The gap-persistence parameter `rho_ynm` is
therefore load-bearing:

| `rho_ynm` | max|eig| | 100bp monetary gap | outcome |
|---|---|---|---|
| 0.30 (live) | 1.000 | −0.08% | PASS |
| 0.95 | 1.000 | −0.33% | FAIL (commodity shock out of band) |
| **1.00 (ECB-MC pure accumulator)** | **1.0146** | drifts | **EXPLOSIVE** |

At `rho_ynm = 1.0` — the literal ECB-MC "gap = level − potential" with feedback — AUSPAC has an explosive
root. So the gap-space + active-damping design is not a stylistic preference; it is what makes the Australian
model Blanchard-Kahn-stable. The acknowledged cost: damping discards part of the cumulative demand signal
into a statistical-discrepancy gap, muting the monetary response relative to an undamped accumulator — a
conscious trade-off, documented.

**For growth-neutrality specifically, the gap-space choice is exactly why** the AUSPAC GN term loads the
*deviation* `(dln_y_star − g_y)` rather than the *level* `DE_H_Q_YER400` — the only structural difference in
§2, and an SS-neutral one.

---

## 6. Implementation plumbing — inline native PAC vs offline-minted h-vectors

A point of honest disclosure the ECB may probe: AUSPAC does **not** instantiate Dynare's native
`pac_model` / `pac_expectation` operators *inside* the production model. It bakes the PAC expectation and
growth-neutrality coefficients as **frozen vectors**, minted **offline** by standalone generator files
(`dynare/aux/aux_*.mod`) that *do* use the native operators, then spliced in (`regen_hpac.m` →
`patch_hpac.py`). The GN-upgrade's `kappa_c_gn` was minted exactly this way (`aux_consumption_dd.mod`).

Why not inline native PAC (as ECB-MC does)? Two architectural constraints, both established this session:
1. **Contemporaneous potential growth.** AUSPAC's potential law `ln_QN = ln_QN(-1) + dln_y_star` uses a
   *contemporaneous* VA-weighted increment, which a Dynare `trend_component_model` target forbids ("may not
   have contemporaneous endogenous on RHS"). This is a clean, named preprocessor error — not the
   long-assumed `std::optional` crash, which a bisection (5 minimal rungs + the full monolith, Dynare 7.0 and
   6.5) showed **does not reproduce** and was a stale code comment.
2. **All-I(1) companion rule.** A `trend_component_model` companion must be entirely I(1); AUSPAC's ~18
   stationary belief-gap states cannot be members, so a native companion is confined to the small
   cointegrated {target, belief} subset and the rich gaps stay in the host (the "documented seam").

Net: offline minting reproduces the *identical* Dynare PAC coefficients while keeping the production model
free of the inline native machinery the AU architecture can't host. The numbers are the same; only the
plumbing differs.

---

## 7. Honest ledger — ECB-MC channels imposed but not AU-identified

For transparency with the ECB, the channels imported from ECB-MC that Australian data does **not** support
in-sample (kept live under the project's "impose theory targets" policy, but flagged):

| ECB channel | AU verdict | Evidence |
|---|---|---|
| House-price **level** cointegration to income/user-cost (`DE_OS_RPPD`) | **Rejected at cyclical frequency** — income wrong-signed/insignificant; rent/user-cost arbitrage is a *trend*, not a gap, relation. Cyclical imposition retired; price reverts to trend (λ≈0.22, t=−5.4) | `results_houseprice_ecm.txt`; `HOUSE_PRICE_RESPEC_SCOPING_2026-06-20.md` |
| Sovereign debt → 10y premium (`DE_CP_10Y`) | **Negligible** — Australia AAA; AGS tracks global rates (`kappa_sov`=−0.008, t=−0.87). Kept for fiscal-tail scenarios | `results_sovereign_premium.txt` |
| GDP-deflator activity Phillips | **Flat** (as expected) — slack enters via the *wage* Phillips (t=−2.96), not the price Phillips | `results_cpi_phillips.txt` |
| Deposit-rate spread (`DE_HH_L_DEP`) | **Not estimated** — no local AU deposit-rate series; calibrated by mortgage-anchor analogy | — |
| Trend hours / participation | **COVID-dominated** — calibrated | `estimate_lfp_hours.m` |

This is directly relevant to consumption: ECB-MC's wealth→consumption channel runs partly through the
house-price level target; since AU house prices cointegrate only to a *trend* (not to income at the cycle
frequency), AUSPAC's wealth→consumption channel is correspondingly identified at the trend, not the
business-cycle, frequency.

---

## 8. Talking points for the ECB presentation

1. **Same engine.** AUSPAC is an FR-BDF/ECB-BASE PAC model: identical error-correction host, identical
   backward-VAR PAC expectation, and — after the GN-upgrade — the identical Dynare-minted growth-neutrality
   device (`gn_corr × lagged potential growth`).
2. **The GN-upgrade is a convergence toward ECB-MC, not away.** It replaced an AU-estimated proxy
   (`b_PAC_c·dy_bar_gap`) with the structural minted correction on the model's own potential growth —
   exactly ECB-MC's `pac_consumption_pac_growth_neutrality_correction · DE_H_Q_YER400(-1)`, up to the SS-
   neutral level-vs-deviation centering that the de-drifted space requires.
3. **Differences are deliberate and data-driven.** Gap-space + `rho_ynm` damping is a Blanchard-Kahn
   necessity (the literal ECB-MC accumulator is explosive on AU data); the reduced-form consumption target is
   an AU-identification result (ECB-magnitude income elasticities are BK-infeasible on the 55%-of-GDP block).
4. **We are transparent about what AU data rejects** (house-price level cointegration, sovereign premium,
   activity Phillips) and about the one large remaining structural gap (live endogenous nominal P·Q shares,
   currently a report-only overlay; migration in progress).

---

### Source index
- ECB-MC: `.scratch_refs/ecb_mc_equations.txt` (consumption host + `OCOR` target); `research/comparators/ECBMC_APPENDIX_E_F_REFERENCE.md`;
  `research/comparators/ECBMC_AUSPAC_EQUATION_CROSSCHECK_2026-06-17.md` (§3.3 household consumption); `research/comparators/ECBMC_vs_AUSPAC_gap_architecture.md`.
- AUSPAC GN-upgrade: `dynare/au_pac.mod` (`ln_c_level`, `c_hat`, `kappa_c_gn`, `dln_y_star`);
  `dynare/aux/aux_consumption_dd.mod` (the dd mint); `research/model_build/expectations_pac/STEP1_NATIVE_PAC_CRASH_BISECTION_2026-06-20.md`.
- AU-data rejections: `research/comparators/ECBMC_W1_W5_EMPIRICAL_ISSUES_2026-06-20.md`.
