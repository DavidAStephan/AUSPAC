# Parameter and shock census, steady state, neutrality, dimensions

> Provenance spec for the ground-up paper rewrite. Every number is transcribed from
> `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt`, with `file:line`. This block is
> *cross-cutting infrastructure*: it covers the two `parameters` declaration blocks, the
> `varexo` census, the shock-std units doctrine, the `steady_state_model`, growth- and
> money-neutrality, and the model dimensions. It does not own a single behavioural equation;
> it owns the bookkeeping that the rest of the paper relies on.

## Purpose and role in the model

AU-PAC is a **pure gap / deviation system**: every endogenous variable is either a
stationary deviation that is zero at steady state, or a trending I(1) level whose *detrended*
companion is zero at steady state. Three structural properties follow and are the subject of
this block:

1. **Steady state = analytic, mostly zero.** `steady_state_model` (au_pac.mod:3171–3578)
   writes the SS in closed form: gaps = 0, anchors at their pins (`ibar = i_ss`,
   `pibar_au = pi_ss_au`, …), growth-rate variables at their balanced-growth drifts
   (`dln_c = g_c`, `dln_n = g_pop`, `dln_y_star = g_y`, …). There is no numerical SS solve.
2. **Growth-neutrality (BGP).** Every PAC block satisfies
   $b_0 + \sum\text{AR} + \omega + \text{GN} = 1$ so a permanent trend passes through
   one-for-one; every added gap regressor is a stationary deviation that vanishes on the BGP.
3. **Money-neutrality.** `lambda_hyst = 0` (au_pac.mod:1428) → no hysteresis; all nominal
   levels (incl. the FX-bearing price-level accumulators and native nominal aggregates) revert
   to their pre-shock value at H=200 under a monetary shock.

The block also fixes the **dimensions** the paper quotes and the **two-class shock-std units
doctrine** (au_pac.mod:3790–3800) that governs how OLS residual standard deviations are
mapped into the model.

## Variables (this block has no own behavioural variables)

This is a census/infrastructure block; the "variables" it governs are the *parameters* and
*shocks*. The only model objects it introduces directly are SS scalars and the
compile-time macro switches:

| Name | Meaning | Units class |
|------|---------|-------------|
| `REGIME` | compile-time macro: 0 = VAR (production default), 1 = full-MCE, 2 = HYBRID | macro (au_pac.mod:9–11) |
| `OPS` | 0 = production stoch_simul, 1 = Kalman smoother / shock decomposition | macro (au_pac.mod:18–20) |
| `STRONG_TAYLOR` | 0 = bit-identical, 1 = raises live `alpha_i_live` to 1.04 | macro (au_pac.mod:13–15) |
| `PVMODE_{yh,ugap,i,iuip,rlh}` | per-object expectation switch derived from `REGIME` | macro (au_pac.mod:21–42) |

## Equations (the SS, neutrality, and census "equations")

### S1 — Steady-state model (gap form), au_pac.mod:3171–3578

The SS is a list of 335 closed-form assignments (`grep -c "="` over 3172–3577). Representative
transcription (au_pac.mod:3177–3188, 3217, 3226, 3255–3257):

```
yhat_au = 0;  i_gap = 0;  pi_au_gap = 0;  u_gap = 0;  u_star_gap = 0;
ibar = i_ss;  pibar_au = pi_ss_au;  i_au = i_ss;  pi_au = pi_ss_au;
dln_y_star = g_y;            // BGP: potential grows at g_y in ALL regimes
dln_n = g_pop;               // BGP: employment grows at g_pop
dln_c = g_c;                 // BGP: consumption grows at g_c (= g_y)
s_gap = 0;  s_bar = 0;  pv_i_uip = 0;   // PPP + RER trend hold at SS
```

LaTeX (the generic gap-form SS):
$$\forall\,\text{gap } x:\ x^{ss}=0,\qquad \bar z^{ss}=z_{ss}\ \ (\text{anchors}),\qquad \Delta\ln X^{ss}=g_X\ \ (\text{drifts}).$$

Plain English: deviations are zero, the trend anchors sit at their calibrated pins, and the
growth-rate variables sit at their balanced-growth drift. The only non-trivial closed-form
SS values are the financial-rate composites built from `i_ss`, `tp_ss`, the spreads and the
WACC weights (au_pac.mod:3230, 3251–3254: `uc_k`, `wacc`, `i_COE`, `i_LB_firms`, `i_BBB`),
and the deposit rate `i_dep = i_ss + (1-omega_dep)*tp_ss + spread_dep` (au_pac.mod:3574). The
model is compiled with `model(balanced_growth_test_tol = 1e6)` (au_pac.mod:1741) to skip
Dynare's symbolic BGP test (false-positives on the scaled `yhat_nm_resid`); `ss_ok` /
`max|steady_state| = 0` is the real safety net.

### S2 — Growth-neutrality of the PAC blocks (Appendix C structure)

For each of the **5 PAC blocks** (VA-price non-mining, consumption, business-inv non-mining,
household-inv, employment non-mining):
$$b_0 + \sum_k \text{AR}_k + \omega_{\text{(h-vector sum)}} + \text{GN}_{\text{residual}} = 1.$$
Plain English: the error-correction speed `b0`, the lagged-difference AR coefficients, the
expectation weight `ω`, and a minted growth-neutrality residual sum to one, so a permanent
shift in trend growth raises the level one-for-one with no drift. The growth-neutral PAC
gains are *computed*, not free: `kappa_pac_ib`, `kappa_pac_ih` (au_pac.mod:3781–3782) and
`kappa_c_gn` (au_pac.mod:3773 region) are functions of `b0`, `rho_*_aux`, `beta_pac`. Every
gap regressor added since the prior draft (wealth/income arc, OTC/stamp-duty, NAIRU/
participation/hours, capital accelerator) is a stationary deviation pinned to 0 at SS, so it
vanishes on the BGP and adds nothing to the GN residual (Appendix C.5).

### S3 — Money-neutrality of the FX-bearing levels

The nominal-exchange-rate accumulator is built as a random walk off the gap manifold:
$$\text{e\_level}_t = \text{e\_level}_{t-1} + \varepsilon^{e,\text{perm}}_t + (s^{\text{gap}}_t - s^{\text{gap}}_{t-1}).$$
Under a monetary shock the only contribution is the cumulated stationary RER gap
$\sum_t \Delta s^{\text{gap}}_t = s^{\text{gap}}_\infty - s^{\text{gap}}_0$; since `s_gap` is a
mean-reverting AR with `rho_s = 0.775` (au_pac.mod:1203) it returns to zero, the deltas net to
zero, and every FX-bearing price level (and the native nominal aggregates that sum a real
level and a price level) reverts. Permanence enters *only* through the orthogonal permanent
innovations `eps_e_perm`, `eps_pcm_f`, `eps_tot_perm`.

### S4 — Shock-std units doctrine, au_pac.mod:3790–3800

Two classes:
- **PERCENT/q** (display ×1): rates, inflation, price growth (`i_*`, `pi_*`, `tp`, spreads,
  `dln_pcom`).
- **FRACTION** (display ×100): real-quantity log-deviations and growth deviations (`yhat_*`,
  `q_m_gap`, `dln_{c,ib,ih,x,m,g,n}` deviations, `s_gap`, `ph_gap`, `ln_*` levels).

Estimation works in PERCENT; estimated residual stds entering FRACTION-class equations are
converted `/100` in the `shocks;` block. Documented caveat: cross-class couplings estimated
percent-on-percent (`b2_c`, `kappa_pi`, `sigma_q`, `okun_coeff`, …) are implicitly ~100×
stronger than the literal OLS — that *is* the published transmission. `kappa_w` is the mirror
case (fraction input → percent output), re-scaled to apply the empirical wage-slack slope.

## Parameters — full census

### Count (LIVE re-pin, au_pac.mod + `au_pac/model/json/modfile.json`, dated 2026-06-28 10:36)

| Quantity | LIVE value | Source |
|----------|------------|--------|
| **Parameters declared (source)** | **631 unique** (632 tokens − 1 duplicate `kappa_debt`) | au_pac.mod parameters blocks 359–931 (610 toks) + 1698–1704 (22 toks) |
| **Parameters (Dynare JSON)** | **631** | `au_pac/model/json/modfile.json` |

`kappa_debt` is declared twice (au_pac.mod line 810 and line 900) — a benign duplicate flagged
by the preprocessor ("Symbol kappa_debt declared twice", au_pac.log:4). The second
`parameters` block (au_pac.mod:1698–1704) holds the 22 housing / deposit / trend-hours /
participation / sovereign-premium / user-cost-in-levels parameters added by the later blocks
(`beta_phy`, `beta_phuc`, `c_eg_h`, `rho_tau_prop`, `a_ih_uc`, `omega_dep`, `spread_dep`,
`rho_dep`, `lambda_h`, `rho_hstar`, `rho_lfpstar`, `phi_lfp`, `theta_yed`, `lambda_yed`,
`gamma_yed_w`, `phi_db`, `phi_df`, `rho_cp`, `theta_uc`, `rho_uc_tr`, `beta_rent_ph`,
`theta_stamp`).

### Status policy applied (project coeff policy)

Per the project policy ("IMPOSE theory targets, ESTIMATE speeds/SR, calibrate only if
unidentified"), parameters fall in three classes. Examples (each cited):

| Name | Value | Role | Status | Source |
|------|-------|------|--------|--------|
| `kappa_w` | 24.5 | wage-Phillips slack slope (applied to `pv_u_gap`) | ESTIMATED, re-scaled & slope-on-PV (OLS 0.3432, t=−2.96; routed via Fix-C) | au_pac.mod:1138; results_wage_phillips* |
| `sigma_nm` | 0.545 | non-mining CES substitution elasticity | ESTIMATED (t=12.9, DFD-deflated) | au_pac.mod:1074 |
| `sigma_ces` | 0.5366 | aggregate single-sector CES elasticity (legacy; reporting) | ESTIMATED (LR labour FOC) | au_pac.mod:1310 |
| `gamma_ulc_nm` | 0.3543 | (1−alpha_nm)·sigma_nm ULC passthrough | IMPOSED-from-CES (pinned, not free) | au_pac.mod:1072 |
| `gamma_uck_nm` | 0.1908 | alpha_nm·sigma_nm user-cost passthrough | IMPOSED-from-CES (pinned, not free) | au_pac.mod:1073 |
| `lambda_hyst` | 0 | potential-output hysteresis (OFF, mandate "DO NOT restore") | IMPOSED 0 (money-neutral) | au_pac.mod:1428 |
| `rho_s` | 0.775 | RER-gap persistence (delivers money-neutrality) | ESTIMATED | au_pac.mod:1203 |
| `alpha_s_uip` | 0.0185 | UIP / rate-differential FX strength (Fix-C normalised) | CALIBRATED (Fix-C) | au_pac.mod:1205 |
| `alpha_nm` | 0.35 | non-mining CES capital share | CALIBRATED | au_pac.mod:1353 |
| `theta_dem` | 0.05 | demand→potential trend-cointegration speed | CALIBRATED (BK-safe) | au_pac.mod (commodity/F2) |

### Steady-state anchors and balanced-growth drifts (the SS primitives)

| Name | Value | Meaning (units) | Source |
|------|-------|-----------------|--------|
| `i_ss` | 1.0491 | SS quarterly cash rate (percent/q ≈ 4.27% p.a.) | au_pac.mod:1108 |
| `pi_ss_au` | 0.625 | SS AU inflation (percent/q = 2.5% p.a., RBA midpoint) | au_pac.mod:1109 |
| `pi_ss_us` | 0.5 | SS US inflation (percent/q = 2% p.a.) | au_pac.mod:1110 |
| `tp_ss` | 0.3 | SS term premium (percent) | au_pac.mod:1186 |
| `u_star_ss` | 4.5 | report-only NAIRU level (pp); `u_star_gap` is the SS=0 deviation | au_pac.mod:1143 |
| `g_pop` | 0.35 | population/labour-force drift (percent/q ≈ 1.4% p.a.) | au_pac.mod:1119 |
| `g_prod` = `g_lambdaN` | 0.40 | labour-augmenting (Harrod-neutral) productivity drift | au_pac.mod:1118, 1120 |
| `g_y` | 0.75 | BGP potential-output drift (= g_prod + g_pop) | au_pac.mod:1121 |
| `g_c` = `g_ib` = `g_ih` = `g_x` = … | = g_y | per-component expenditure drifts (all = BGP) | au_pac.mod:1122–1123 |

### Unused / legacy parameters (Dynare "not used in the model" warning, au_pac.log:97)

The live compile flags **~115 declared-but-unused parameters** (one warning line). They split
into three groups:
- **Frozen-belief / h-vector vintages** carried for self-documentation: the entire
  `h_pac_ih_*` and `h_pac_ib_nm_*` literal sets appear in the unused list (these blocks now
  use the FR-BDF growth-neutral PAC gain instead of the frozen belief literal — see
  au_pac.mod:1837, 1895), plus belief-Phillips primitives (`beta_i_belief`, `lambda_i_belief`,
  `lambda_pi`, `kappa_pi`).
- **Single-sector legacy** superseded by the industry split: aggregate `gamma_ulc`,
  `gamma_uck`, `b0_m`, `b1_m`, `b2_m`, `b3_m`, `w_k_m`, `g_lambdaN`, `g_prod`, `alpha_k`,
  `b4_ib`, `b4_ih`.
- **COVID dummies and retired switches**: all ten `b_covid_crash_*` / `b_covid_bounce_*`,
  `kappa_spread_LB`, `kappa_spread_BBB`, `beta_pm_e_com`, `xriotc`, `kappa_d2y_ph`, `b_PAC_c`,
  `m_xnr`, `w_g`, the `w_iad_*` import weights, `omega_{c,ib,ih,pQ}`, `rho_{L,pc,wacc,stab_2}`,
  `spread_ss`, `theta_g_nmk`, `beta_s_perm`, `rho_pcomgap`, `rho_iv`, `alpha_pc{,_lag,om}`,
  `kappa_10`, `kappa_wacc`, `lambda_dom`, `gamma_oil`, `gamma_reval`, `rho_ibm_aux`,
  `a_ib_CIT`, `a_rKB_CIT`, `lambda_qn`, `beta_{c,i,pac,pc_m,pm_com,px,uip,w}`.

These are retained for backward compatibility with diagnostic scripts and for belief-aux
consistency; they are inert at runtime.

## Shocks — full census

### Count (au_pac.mod:1524–1615 `varexo`; `au_pac/model/json/modfile.json`)

| Quantity | LIVE value | Source |
|----------|------------|--------|
| **Exogenous shocks (`varexo`)** | **90** | au_pac.mod:1525–1614 |
| **With explicit `stderr` (active)** | **83** | au_pac.mod:3802–3884 |
| **Without `stderr` (silent, default 0)** | **7** | the belief-VAR companion innovations |

The 7 silent shocks are `eps_var_c`, `eps_var_ib`, `eps_var_ih`, `eps_var_n`, `eps_var_pQ`,
`eps_var_rKB`, `eps_var_yh` (au_pac.mod:1580–1586) — innovation slots for the insulated
belief-VAR shadow states; deliberately zero-variance in production simulation.

### Shock-std doctrine (au_pac.mod:3790–3800) — transcribed values (selected)

| Shock | std | Class | Note | Source |
|-------|-----|-------|------|--------|
| `eps_i` | 0.1105 | PERCENT | Taylor-rule OLS residual | au_pac.mod:3803 |
| `eps_pi` | 0.4867 | PERCENT | Phillips OLS residual | au_pac.mod:3804 |
| `eps_w` | 0.1397 | PERCENT | wage-Phillips OLS residual | au_pac.mod:3810 |
| `eps_c` | 0.018362 | FRACTION | consumption L2 residual | au_pac.mod:3814 |
| `eps_q` | 0.005356 | FRACTION | E-SAT IS residual | au_pac.mod:3802 |
| `eps_s` | 0.03 | FRACTION | FX/RER shock (~AUD-TWI 3%) | au_pac.mod:3826 |
| `eps_pcom` | 6.4933 | PERCENT | residual world-demand (A$ ICP residual std) | au_pac.mod:3842 |
| `eps_e_perm` | 0.01 | FRACTION | permanent nominal-FX level innovation | au_pac.mod:3883 |
| `eps_tot_perm` | 0.05 | (perm trend) | permanent commodity-price TREND innovation (was 0.50 placeholder; lowered so I(1) variance does not inflate simulated moments) | au_pac.mod:3884 |

New shocks since the prior draft (verify present in census): `eps_dep_inc`, `eps_hstar`,
`eps_lfpstar`, `eps_uc_tr`, `eps_stamp`, `eps_d2y`, `eps_to`, `eps_pcm_f`, `eps_e_perm`,
`eps_tot_perm`, `eps_ustar`, `eps_lfp`, `eps_h`, `eps_ag`, `eps_y_ag`, `eps_ib_m`,
`eps_pop_bar`, `eps_dy_bar` — all confirmed in `varexo` (au_pac.mod:1524–1615).

### Second `shocks` block (OPS=1 only, au_pac.mod:3904–3915)

Measurement-error stds on the 10 `varobs` observables for the Kalman smoother / shock
decomposition path (`yhat_au` 0.004, `pi_au` 0.08, `i_au` 0.02, `yhat_us` 0.005, `pi_us` 0.06,
`pi_w` 0.20, `dln_c` 0.005, `dln_ib` 0.008, `i_10y` 0.08, `dy_bar_gap` 0.0005). These live in
`M_.H`, so OPS=0 (production) stays byte-identical. Shock groups for the decomposition are
defined in `shock_groups(name=ops)` (au_pac.mod:3918–3926): Monetary, Commodity/mining,
Foreign/FX, Fiscal, Supply/prices, Private demand, Financial.

## Model dimensions (LIVE re-pin; TO-BE-CONFIRMED markers resolved here)

Authoritative LIVE counts from `au_pac/model/json/modfile.json` (dated 2026-06-28 10:36, the
production re-pin at default REGIME=0) and confirmed in `au_pac.log`:

| Quantity | LIVE | OLD paper | Status |
|----------|------|-----------|--------|
| **Endogenous variables** | **389** (343 declared + 46 Dynare aux) | 373 (418 with aux) | **STALE** |
| — Dynare auxiliaries | **46** (13 Diff + 33 lag≥2) | 45 | STALE |
| — belief shadow `b_*` (REGIME=0) | 9 present (`b_yhat_nm`, `b_q_m_gap`, `b_yhat_nmk_gap`, `b_yhat_dw_gap`, `b_i_gap`, `b_i_gap_lag`, `b_pi_au_gap`, `b_u_gap`, `b_yhat_us`) | — | new detail |
| **Exogenous shocks** | **90** | 80 | **STALE** |
| **Parameters** | **631** | 553 | **STALE** |
| **Equations** | **389** (Dynare: "Found 389 equation(s)") | 373 | **STALE** |
| PAC behavioural blocks | 5 | 5 | OK |
| Expectation regimes | 3 (`-DREGIME=0/1/2`) | 3 | OK |
| Stability (VAR prod) | max\|eig(T)\|=1.0; max\|steady_state\|=0; lambda_hyst=0 | same | OK |

Block decomposition (au_pac.log): static = 133 blocks (largest simultaneous 166 eqs / 166
feedback vars); dynamic = 3 blocks (largest simultaneous 66 eqs / 5 feedback vars). The
`stoch_simul` variable list (au_pac.mod:3895) requests ~210 IRF series at `order=1, irf=200`.

## Reference-model counterpart

- **FR-BDF (wp736, ref TBD for exact eq nos)**: the gap/deviation + PAC + growth-neutral
  ($\sum=1$) construction is the FR-BDF/FRB-US tradition. AU differs by (i) the *all-gaps*,
  analytic, mostly-zero `steady_state_model` (FR-BDF carries a levels SS), (ii) `lambda_hyst=0`
  enforced (no hysteresis), (iii) the trending-`dl` SS via Dynare `log_trend_var`/
  `log_deflator` (27 such declarations) so the detrended system is bit-identical to the old
  de-drifted one.
- **ECB-MC (wp3119) / ECB-BASE**: AU adopts the ECB-BASE alignment (trending `dl` targets,
  VAR-companion production expectations) — the project's stated north star. The two-class
  shock-std doctrine is an AU bookkeeping convention not present in the ECB code.
- **peer AU models**: comparators for the sectoral additions whose parameters/shocks swell the
  census (Tobin-Q accelerator, demand-determined non-market, agriculture); they do not share
  the explicit growth-/money-neutrality proof apparatus.

## Staleness vs old paper (Table 1.1, §4.12, Appendices B/C/E)

1. **Dimensions are wrong everywhere.** Table 1.1 (line 43–45), §4.12 (line 1806), Appendix C
   (line 3293), Appendix E (line 3423–3454), Appendix B (line 3110) all state **373 / 80 / 553**.
   LIVE is **389 / 90 / 631** (declared endo 343+46aux; 90 shocks; 631 params). Every
   occurrence of "373", "80 exogenous shocks", "553 parameters", "418 with auxiliaries",
   "45 aux" must be updated. The "$M_.exo\_nbr = 80$" claim (line 3110) is now 90.
2. **`kappa_w = 34.32` is stale.** Appendix E.2 (line 3478) and §4.12 (line 1816) state
   `kappa_w = 34.32`. LIVE is **24.5** (au_pac.mod:1138), the Fix-C value after the slope-on-PV
   history 34.32→125→24.5 (`pv_u_gap` slope-on-PV + normalised UIP). The prose narrative
   "$0.3432 \times 100$" no longer matches the literal; the slope is now applied to `pv_u_gap`,
   not contemporaneous `u_gap`.
3. **Census is missing ~10 shocks and ~78 parameters of new blocks.** Appendix B's "+11 to 80"
   story stops before OTC/stamp-duty (`eps_stamp`, `eps_to`, `theta_stamp`, `xriotc`,
   `rho_tau_stamp`), leverage/turnover (`eps_d2y`, `eps_dep_inc`), NAIRU/participation/hours
   (`eps_ustar`, `eps_lfp`, `eps_h`, `eps_lfpstar`, `eps_hstar`, `u_star_ss`, `rho_lfpstar`,
   `phi_lfp`), the capital accelerator (`lambda_kacc`), agriculture (`eps_ag`, `eps_y_ag`,
   `w_qn_ag`), the permanent-FX RER trend (`s_bar`, `beta_s_perm`, `theta_rer_com`,
   `eps_e_perm`, `eps_tot_perm`, `pcom_bar` trend), and the deposit-income channel. The
   shock-count derivation in Appendix B (line 3116) and the per-block table in Appendix E.1
   (line 3438–3454) both need a full re-derivation against the live census.
4. **Appendix D h-vector magnitudes are explicitly self-flagged stale** (line 3401) and the
   `h_pac_ih_*` / `h_pac_ib_nm_*` literals are now in the Dynare "not used" list (those blocks
   moved to FR-BDF growth-neutral PAC gains). The unused-parameter list itself (Appendix E
   line 3456–3464) lists only `gamma_ulc/gamma_uck/w_k_m`; the live list is ~115 params.
5. **Minor SS-narrative drift.** Appendix C still describes the wealth/income arc as the
   "largest addition" and the monetary trough as $-0.329\%$; since then OTC/stamp-duty,
   capital accelerator, NAIRU/participation/hours, and the permanent-FX trend have been added —
   the neutrality *property* is unchanged (still proven by reversion of stationary gaps) but
   the enumerated state lists and the IRF numbers in C.4 should be refreshed off the current
   re-pin.

## Reusable framing (old-paper prose worth keeping)

- The **two-class units doctrine** prose (Appendix B line 3120–3123) is accurate and worth
  lifting verbatim; pair it with the in-code doctrine comment (au_pac.mod:3790–3800).
- **Appendix C's neutrality architecture** is structurally correct and reusable: (C.1) PAC
  $\sum=1$; (C.2) deflator ECM neutrality (contemporaneous inflation coefs sum to 1 + EC
  vanishes on BGP); (C.3) the constrained wage Phillips $\lambda_w+\gamma_w+(1-\lambda_w-\gamma_w)=1$;
  (C.4) the cumulated-RER-delta argument for FX-level money-neutrality; (C.5) "every added
  regressor is a stationary deviation" → keep this as the general neutrality-by-construction
  lemma and just extend the enumerated state list. Update only the numbers, not the logic.
- **§4.12 "Trends specification"** (line 1808) — the gap-construction-is-transformation-not-
  smoothing framing — remains correct and is good scene-setting for the SS section.
- **Table 1.1's lineage sentence** (line 52: single-sector 180 → … → current) is a good
  device; extend the chain to the live 389/90/631 with the post-2026-06-19 additions.
