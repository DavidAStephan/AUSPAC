## Appendix E: Complete parameter list

This appendix tabulates **every one of the model's 668 parameters** by name and value, grouped by
block, with the estimated / imposed / calibrated status marked wherever the block specifications
establish it. The single source of truth is the live `dynare/au_pac.mod` at HEAD (default
`-DREGIME=2`, HYBRID; `-DBEVERIDGE=2`, the PEER-A buffer-stock labour-market variant): the values below
are grepped from it by parameter name, and the headline dimensions are read directly off the
Dynare-generated `driver.m` (`M_.param_nbr`, `M_.endo_nbr`, `M_.exo_nbr`). The parameter *declaration*
is identical across the three expectation regimes (`-DREGIME=0` VAR-backward production, `1` full-MCE,
`2` HYBRID) and across the labour-market gate (`-DBEVERIDGE=1` DMP search-and-matching, `2`
buffer-stock); only the compile-time macro switches and a handful of activation knobs differ. A
machine-readable copy of the census ships alongside the model code.

The headline count is **668 parameters** (alongside **405 endogenous variables** and **92 exogenous
shocks**). The status taxonomy follows the project coefficient policy — **IMPOSE** theory targets
(cointegrating long-run weights, balanced-growth drifts), **ESTIMATE** error-correction speeds and
short-run dynamics, and **CALIBRATE** only where a parameter is unidentified by Australian data. Where
a value is a *computed function* of other parameters (the growth-neutral PAC gains, the CES
pass-through composites), it is marked IMPOSED-from. Detailed per-coefficient estimation tables
($t$-statistics, samples, `results_*.txt` source artifacts) live inside the relevant block chapters;
this appendix is the consolidated census.

### E.1 The count: 668, and how it grew from 632

The preprocessor reports **668 declared parameters** (`M_.param_nbr = 668` in `driver.m`). The count
moved from the 632 of the 2026-06-28 vintage in three tranches, all additive:

- the **labour-market vacancy / Beveridge block** (§E.4a) — nine new parameters across the two gated
  variants (`bev_slope`, `kappa_buf`, `b_fill_n`, `kappa_theta`, `xi_match` for the buffer-stock
  default; `rho_v`, `a_v_y`, `a_v_w`, `b_f_n` for the DMP variant);
- the **ECB-MC alignment workflow** — the labour-share level anchor `lambda_rw_lvl` and its employment
  cross-loading `a_n_rw`, the industry-decomposed Okun weights `w_okun_{m,nm,nmk}`, the trade
  expenditure-switching residual loadings `gamma_m_pne`/`gamma_m_pe`, the fuel-price pass-through
  `beta_fp`, and the agriculture export weight `w_x_ag`;
- the **belief-VAR companion expansion** — the FX/government belief states brought in
  `rho_s_belief`, `rho_g_belief`, `phi_g_belief`, `alpha_i_belief`, and eighteen new
  `h_pac_*_var_{g,s}_gap_*` present-value h-vector literals (the $s^{gap}$ and $g^{gap}$ columns added
  to the six PAC h-vector blocks).

The optimal-control forecast (mode 3) and the unemployment floor merged in the same window do **not**
add `.mod` parameters: they live entirely in the forecast harness `dynare/forecast_optcontrol.m` (the
loss weights and the ELB / u-floor bounds are configured there), so they leave the model's parameter
census untouched. They are documented in the forecasting chapter, not here.

The historical `kappa_debt` name-collision fix (2026-06-28) is folded into the above: two distinct
economic objects had collided on the single name `kappa_debt` in the `.mod` source — the **housing
net-equity weight** $\kappa_{debt}=0.3$ (the fraction of mortgage debt netted out of housing wealth in
the consumption-wealth composite) and the **fiscal transfer-rule speed** in the debt-stabilising
government block. Under the old declaration the housing weight, declared last, silently overrode the
fiscal speed to 0.3 (a last-wins assignment); the fix renamed the fiscal speed to
$\kappa_{debt,fiscal}=0.05$, restoring its intended value. Because the fiscal debt-rule block is
**report-only** (it does not feed the production real block), all headline IRFs are bit-identical
across that fix.

The Dynare auxiliary-variable count (**47**: 4 first-difference variables + 9 lag-of-difference
shifts + 34 lead/lag$\geq2$ shifts, from `M_.aux_vars`) is *not* part of the 668; auxiliaries are
minted by the preprocessor and counted among the 405 endogenous variables (which comprise 358 declared
plus 47 auxiliaries).

### E.2 Status taxonomy and how to read the tables

Each table below carries a **Status** column with one of:

| Code | Meaning |
|------|---------|
| EST | Estimated (single-equation OLS / constrained-OLS on ABS data; $t$-stat in the block chapter) |
| IMP | Imposed (theory target / cointegrating weight / FR-BDF-anchored LR coefficient) |
| IMP-f | Imposed-from: a computed function of other parameters (CES composites, growth-neutral PAC gains) |
| CAL | Calibrated (unidentified by AU data; set to a reference-model or steady-state value) |
| SS | Steady-state anchor or balanced-growth drift primitive |
| LEG | Legacy / unused — declared but does not enter any live equation (§E.11) |

Status is assigned where a block spec establishes it; entries left blank are short-run nuisance
coefficients whose status is documented in their block chapter. The two-class units doctrine applies
throughout: fraction-class couplings (display $\times100$) and percent-class couplings (display
$\times1$) are flagged in the relevant chapters and not repeated here.

### E.3 Steady-state anchors and balanced-growth drifts

These pin the analytic, mostly-zero steady state. Gaps are zero, anchors sit at these pins, and
growth-rate variables sit at the balanced-growth drifts.

| Name | Value | Status | Role |
|------|-------|--------|------|
| `i_ss` | 1.0491 | SS | SS quarterly cash rate ($\approx$4.27% p.a.) |
| `pi_ss_au` | 0.625 | SS | SS AU inflation (2.5% p.a., RBA midpoint) |
| `pi_ss_us` | 0.5 | SS | SS US inflation (2.0% p.a.) |
| `i_ss_us` | 0.625 | SS | SS US cash rate |
| `tp_ss` | 0.3 | SS | SS term premium (pp) |
| `u_star_ss` | 4.5 | SS | report-only NAIRU level (pp); `u_star_gap`=0 at SS |
| `g_pop` | 0.35 | SS | population / labour-force drift ($\approx$1.4% p.a.) |
| `g_prod` = `g_lambdaN` | 0.40 | SS | labour-augmenting (Harrod-neutral) productivity drift |
| `g_y` | 0.75 | SS | BGP potential-output drift (= `g_prod` + `g_pop`) |
| `g_c`,`g_ib`,`g_ih`,`g_x`,`g_m`,`g_g`,`g_qm`,`g_qnm`,`g_world` | 0.75 | SS | per-component drifts (all = `g_y`) |
| `delta_k` | 0.0134 | CAL | non-mining capital depreciation (PIM) |
| `delta_k_m` | 0.0154 | CAL | mining depreciation (PIM $\approx$6%/yr) |
| `delta_k_g` | 0.01229 | CAL | public capital depreciation |
| `delta_h` | 0.00718 | CAL | dwellings depreciation |
| `delta` | 0.1989 | CAL | inventory / generic depreciation primitive |
| `uc_k_ss` | 2.47391 | SS | SS real user cost of capital |
| `d2y_ss` | 5.9098 | SS | SS household debt-to-income |
| `dep2y_ss` | 3.1939 | SS | SS household deposit-to-income |
| `nfa_gdp_ss` | 0 | SS | SS net-foreign-assets/GDP (stationarised) |
| `spread_ss` | 0.5 | LEG | legacy generic spread |
| `s_BBB_ss`,`s_COE_ss`,`s_LB_firms_ss` | 0.05 / 0.8 / 0.25 | SS | SS corporate-finance spreads |
| `tau_F_ss`,`tau_G_ss`,`tau_N_ss` | 0.026 / 0.16 / 0.00026 | SS | SS sectoral tax rates |
| `w_F_ss`,`w_G_ss`,`w_N_ss` | −2.8 / −1.6 / 0.08 | SS | SS sectoral wealth/balance pins |

### E.4 CES supply, potential output, and the labour-supply margins

| Name | Value | Status | Role |
|------|-------|--------|------|
| `sigma_nm` | 0.5366 | EST | non-mining CES substitution elasticity (DFD-deflated, $t=12.9$) |
| `sigma_ces` | 0.5178 | EST | aggregate single-sector CES elasticity (legacy / reporting) |
| `alpha_nm` | 0.35 | CAL | non-mining CES capital share |
| `gamma_ulc_nm` | 0.3488 | IMP-f | $(1-\alpha_{nm})\sigma_{nm}$ ULC pass-through |
| `gamma_uck_nm` | 0.1878 | IMP-f | $\alpha_{nm}\sigma_{nm}$ user-cost pass-through |
| `lambda_hyst` | 0 | IMP | potential-output hysteresis OFF (money-neutral; mandate "do not restore") |
| `theta_dem` | 0.05 | CAL | demand→potential trend-cointegration speed (BK-safe) |
| `rho_ynm` | 0.30 | EST | non-mining output-gap AR(1) |
| `lambda_kacc` | 0.05 | CAL | Tobin-Q capital-stock accelerator (PEER-A route) |
| `okun_coeff` | −0.1143 | EST | belief-Okun slope (contemporaneous combination; ESAT-BVAR 2026-07-03) |
| `w_okun_nm`,`w_okun_nmk`,`w_okun_m` | 0.885216 / 0.108147 / 0.006637 | IMP-f | industry-decomposition weights for the aggregate Okun loading (Σ=1) |
| `rho_ustar` | 0.97 | CAL | NAIRU AR (ρ→1 for permanent NAIRU scenarios) |
| `rho_lfp` | 0.85 | EST | participation-gap AR(1) |
| `alpha_lfp_u` | −0.15 | EST | participation loading on unemployment gap |
| `rho_lfpstar` | 0.97 | CAL | trend-participation AR |
| `phi_lfp` | 0.5 | CAL | trend-participation loading |
| `rho_h` | 0.70 | EST | hours-gap AR(1) |
| `alpha_h_y` | 0.50 | EST | hours loading on output gap |
| `rho_hstar` | 0.90 | CAL | trend-hours AR |
| `lambda_h` | 0.10 | CAL | hours adjustment speed |
| `rho_pop` | 0.95 | CAL | population AR |
| `rho_nt` | 0.95 | CAL | net-migration / trend AR |
| `rho_lambdaN` | 0.95 | CAL | labour-augmenting-TFP AR |
| `alpha_k`, `g_lambdaN`, `g_prod` | 0.45 / 0.4 / 0.4 | LEG | single-sector legacy (superseded by Harrod-neutral $\lambda_N$) |

#### E.4a Labour-market vacancy / Beveridge block

The vacancy/matching block is new (merged 2026-07-08). Before it, unemployment was a pure linear
accounting identity — $u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$, with no floor and no way for
excess labour demand to spill into vacancies. A gated `@#if BEVERIDGE` block now supplies one. Two
variants share the same diagnostic objects: `BEVERIDGE=1` is DMP search-and-matching with
free-floating vacancies, and **`BEVERIDGE=2` (the default) is the PEER-A buffer-stock** structure, in
which vacancies are firms' *unmet* labour demand around an equilibrium vacancy rate $v^{*gap}$ tied to
the NAIRU. Both variants are **recursive at their activation knobs' default zero** ($\kappa_\theta =
b_{fill,n} = b_{f,n} = 0$): the block feeds nothing back into the core, so the production model is
**bit-identical** to the pre-block vintage in every regime, and the block adds only vacancy /
tightness / convex-$u$ *diagnostic* objects until a knob is turned on. The wage-curve tightness leg
$+\kappa_\theta\,\theta^{gap}$ and the employment-ECM filling legs $+b_{fill,n}\,q^{gap}_{-1}$ (v2) /
$+b_{f,n}\,f^{gap}_{-1}$ (v1) are the switches; a small positive $b_{fill,n}$ (e.g. 0.10) activates the
buffer and roughly halves the order-1 unemployment response to a 100bp tightening.

Estimated against ABS 6354 job vacancies (via OECD/FRED `LMJVTTUVAUQ647S`, the ABS SDMX endpoint being
unreachable), ABS 6202 unemployment/employment, HP(1600) trends, 1993Q1–2023Q4 (the 2008Q3–2009Q3
survey suspension dropped, COVID dummied; `estimate_beveridge.m`, `results_beveridge.txt`):

| Name | Value | Status | Role |
|------|-------|--------|------|
| `bev_slope` | 0.188 | EST | Beveridge slope: $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$ (equilibrium vacancy rate vs NAIRU; se 0.009, trend-$R^2$ 0.79; full-sample slope −0.194, $t=-18.4$) |
| `kappa_buf` | 4.13 | EST | buffer scale: $v^{gap}=vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})+\varepsilon_v$ ($t=3.3$; ex-COVID 6.44) |
| `rho_v` | 0.6745 | EST | vacancy-gap AR(1) (DMP variant-1 process; $t=10.2$) |
| `xi_match` | 0.50 | CAL | matching-function elasticity on unemployment (Petrongolo–Pissarides; job-finding $f^{gap}=(1-\xi_{match})\theta^{gap}$, filling $q^{gap}=-\xi_{match}\theta^{gap}$; hires-flow data unavailable) |
| `b_fill_n` | 0 | CAL | v2 activation knob: vacancy-filling friction $q^{gap}_{-1}\to$ employment-ECM speed. Default 0. The reduced-form $\Delta\ln E$-on-$q^{gap}_{-1}$ coefficient (−1.51, $t=-3.3$) is **procyclicality, not the structural filling friction** — not identified without matching-flow data, so it is **not** plugged in |
| `kappa_theta` | 0 | CAL | shared activation knob: tightness $\theta^{gap}\to$ wage curve (pp per unit). Default 0 $\Rightarrow$ wage curve unchanged (bit-identical) |
| `a_v_y`,`a_v_w` | 0.60 / 0.30 | CAL | DMP variant-1 labour-demand pull (output gap) / real-wage drag on vacancy posting (v1 deprecated) |
| `b_f_n` | 0 | CAL | v1 activation knob: job-finding rate $f^{gap}_{-1}\to$ employment-ECM speed. Default 0 $\Rightarrow$ bit-identical |

New endogenous variables: `v_gap, theta_gap, f_gap, u_hat_bev, u_meas_bev` (shared, `BEVERIDGE>=1`)
plus `vstar_gap, q_gap` (variant 2). New shock: `eps_v` (std 0.089). The convex measured-unemployment
level $u_{meas}^{bev}=nairu_{rep}\exp(100\,u^{gap}/nairu_{rep})$ is report-only and floored at zero;
it is how the block delivers the PEER-A / ZLB-style *convexity* — the linear $u^{gap}$ maps to a
strictly positive, asymmetric measured rate. PEER-A itself carries an equilibrium vacancy rate and
defines labour demand as employment plus net vacancies, with no explicit matching function (job-finding
is implicit via long-term-unemployed exit rates); AUSPAC ports that buffer-stock structure and adds the
Cobb–Douglas matching diagnostics on top.

### E.5 PAC reaction coefficients (factor-demand and household blocks)

The five live PAC blocks (VA-price non-mining, consumption, business-investment non-mining,
household-investment, employment non-mining) plus the demand-side `a_*` target loadings. Each
behavioural PAC satisfies the growth-neutrality identity $b_0+\sum\text{AR}+\omega+\text{GN}=1$.

| Name | Value | Status | Block / role |
|------|-------|--------|-------------|
| `a_c_y`,`a_c_yh` | 0.419 / 0.419 | IMP | consumption target: permanent-income / household-income-ratio (ECB unit elasticity) |
| `a_c_i`,`a_c_pi` | −0.48 / 0.48 | EST | consumption target: nominal-rate / inflation gap |
| `a_c_PAYG`,`a_c_u`,`a_c_w` | −0.1 / 0 / 0.05 | EST/CAL | PAYG-tax / unemployment / wealth target loadings |
| `b0_c`,`b1_c`,`b2_c`,`b3_c` | 0.2006 / 0.01 / −0.71 / 0.0265 | EST | consumption ECM speed / AR / rate / output-gap |
| `kappa_c_gn` | 0.0607863 | IMP-f | consumption growth-neutral PAC gain |
| `kappa_inc` | 1 | CAL | permanent-income smoothing |
| `b_PAC_c` | 0.8263 | LEG | retired consumption-PAC weight |
| `a_ib_y`,`a_ib_pi`,`a_ib_u`,`a_ib_CIT` | 0.05 / 0.023 / 0.004 / −0.011 | EST/LEG | business-inv target loadings (`a_ib_CIT` legacy) |
| `b0_ib`,`b1_ib`,`b2_ib`,`b3_ib`,`b4_ib` | 0.096 / 0.33 / 0.11 / 0.69 / −0.03 | EST | business-inv ECM (`b4_ib` legacy) |
| `kappa_pac_ib` | 0.0762673 | IMP-f | business-inv growth-neutral PAC gain |
| `a_ih_y`,`a_ih_i`,`a_ih_pi`,`a_ih_u`,`a_ih_uc` | 0.301 / −0.3132 / 0.3132 / 0 / 0 | EST | household-inv target loadings |
| `b0_ih`,`b1_ih`,`b2_ih`,`b3_ih`,`b4_ih` | 0.2974 / 0.0609 / 0 / 0.2179 / 0 | EST | household-inv ECM (`b4_ih` legacy) |
| `kappa_pac_ih` | 0.179143 | IMP-f | household-inv growth-neutral PAC gain |
| `a_n_y`,`a_n_pop`,`a_n_i`,`a_n_pi`,`a_n_u` | 0.257 / 1 / 0 / 0 / 0 | EST/IMP | employment target loadings (`a_n_pop`=1 unit) |
| `a_n_rw` | −0.0159 | EST | employment target: real-wage / labour-share level cross-loading (ECB-MC alignment) |
| `b0_n`,`b1_n`,`b2_n`,`b3_n`,`b4_n`,`b5_n` | 0.5034 / 0.2391 / −0.0048 / 0.0201 / 0 / −0.0231 | EST | employment ECM |
| `a_pQ_y`,`a_pQ_w`,`a_pQ_i`,`a_pQ_u`,`a_pQ_pi`,`a_pQ_GST` | 0.043 / 0.4367 / −0.021 / −0.021 / 0.007 / 0.05 | EST/IMP | VA-price target loadings |
| `b0_pQ`,`b1_pQ`,`b2_pQ` | 0.2577 / 0.3037 / −0.076 | EST | VA-price (deflator) ECM speed / AR / rate |
| `gamma_ulc`,`gamma_uck` | 0.2951 / 0.2415 | LEG | aggregate ULC / user-cost (superseded by `_nm`) |
| `a_yh_y`,`a_yh_u` | 0.12 / −0.07 | EST | household-income-ratio target |
| `b_PAC_c`,`beta_pac`,`beta_c` | 0.8263 / 0.98 / 0.95 | LEG | retired PAC discounting primitives |

### E.6 Wage- and price-Phillips, monetary policy, term structure

| Name | Value | Status | Role |
|------|-------|--------|------|
| `kappa_w` | 351.7 | EST | wage-Phillips slack slope on `pv_u_gap` (AENA re-land, ESAT-BVAR 2026-07-03; PV-scale rescale of the OLS slope, effective $\approx$0.644 %/q per 1pp u-gap; `results_wage_phillips`) |
| `lambda_w`,`gamma_w` | 0.356 / 0.0 | EST | wage-Phillips inertia / CPI-indexation (AENA per-employee constrained OLS 2026-06-30; indexation insignificant/wrong-signed → 0) |
| `kappa_pi` | −0.0336 | EST | CPI-direct slack slope (insignificant; flat) |
| `kappa_pi_us` | 0.0131 | EST | US Phillips slope |
| `beta_u` | 64.4 | CAL | Taylor rule on **unemployment** gap (live; fraction-class rescale = 0.644 %/q per 1pp u-gap; deep-review M2 units fix 2026-07-03) |
| `beta_u_belief` | 9.90 | CAL | Taylor rule on the unemployment gap (belief VAR; LR-matched to the rescaled live rule under the triangular-A0 contemporaneous specification, ESAT-BVAR 2026-07-03; superseded the 2.73 compromise) |
| `beta_i` | 0.0837 | EST | Taylor rule smoothing/level term (retained declared; live rule uses `beta_u`) |
| `lambda_i` | 0.9576 | EST | live Taylor-rule interest smoothing |
| `lambda_i_belief` | 0.1 | LEG | belief-rate smoothing (retired detune; superseded by Fix-C) |
| `alpha_i`,`alpha_i_live` | 0.3001 / 0.3001 | EST | Taylor response gains |
| `alpha_i_belief` | (belief) | CAL | belief-rate inflation-gap response (own gain, no longer borrowing the live `alpha_i`; ESAT-BVAR 2026-07-03) |
| `a1_i`,`a2_i` | 0.85 / 0 | CAL | belief-rate AR(1) (Fix-C; AR(2) leg off) |
| `lambda_ibar`,`lambda_ibar_us` | 0.985 / 0.985 | CAL | rate-anchor smoothing |
| `lambda_pibar`,`omega_pibar`,`lambda_pibar_us` | 0.93 / 0.3 / 0.93 | CAL | inflation-anchor smoothing |
| `lambda_pi`,`lambda_pi_us` | 0.2588 / 0.6529 | EST | inflation-gap AR |
| `rho_tp`,`rho_ustp` | 0.8807 / 0.9 | EST | term-premium / sovereign-premium AR |
| `beta1_tp`,`beta2_tp` | 1 / 0.3 | IMP/CAL | term-premium expectations / level loadings |
| `rho_u_gap` | 0.946 | EST | unemployment-gap AR |
| `alpha_i_us`,`beta_i_us` | 0.5 / 0.5 | CAL | US Taylor rule |
| `kappa_10` | 0.97 | LEG | retired 10-yr expectations weight |

### E.7 Open economy, FX, and financial accelerator

| Name | Value | Status | Role |
|------|-------|--------|------|
| `alpha_s_uip` | 0.0185 | CAL | UIP / rate-differential FX strength (Fix-C normalised) |
| `alpha_s_pi` | 0.01 | CAL | inflation-differential FX loading (0.05→0.01 2026-07-03: loop gain rose ~100× with the ERPT units repair) |
| `alpha_s_rlong`,`alpha_s_nfa` | 0.02 / 0.002 | CAL | long-rate / NFA-stabiliser FX loadings |
| `beta_s_tot` | 0.0003 | EST | commodity-currency RER channel (re-conditioned) |
| `beta_s_perm` | 0.024 | CAL | permanent-FX RER-trend loading |
| `theta_rer` | 0.0067 | EST | VA-price↔RER backward-ECM speed ($t=5.04$) |
| `theta_rer_com` | 0.107 | CAL | Dutch-disease commodity→RER trend loading |
| `rho_s` | 0.775 | EST | RER-gap AR(1) (delivers money-neutrality) |
| `beta_uip` | 0.92 | CAL | UIP smoothing |
| `nfa_reval`,`theta_nfa` | 0.45 / 0.05 | CAL | NFA revaluation / mean-reversion |
| `beta_m_ne`,`gamma_m_ne`,`b0_m_ne`,`b1_m_ne` | 1 / −0.4 / 0.0625 / 0.095 | IMP/EST | non-energy import LR elasticities / ECM |
| `beta_m_e`,`gamma_m_e`,`b0_m_e`,`b1_m_e` | 1 / −0.19 / 0.11 / 0.38 | IMP/EST | energy import LR / ECM |
| `gamma_m_pne`,`gamma_m_pe` | −0.40 / −0.19 | CAL | import expenditure-switching on the import-price EC residuals (non-energy / energy; S2 final 2026-07-04) |
| `rho_pm_ne`,`alpha_pm_ne`,`rho_pm_e`,`alpha_pm_e` | 0.223 / 0.0568 / 0.1 / 0.05 | EST | import-price AR / loadings |
| `beta0_pm`,`b_ECM_pm_ne`,`b_sr_pm` | 0.44 / 0.0255 | IMP/EST | non-energy import-price LR / ECM speed / SR pass-through (`b_sr_pm`=0.5494) |
| `beta0_pm_e`,`b_ECM_pm_e`,`b_sr_pm_e` | 0.8 / 0.1 / 0.8 | IMP | energy import-price LR / ECM / SR |
| `beta_fp` | 0.9253 | EST | fuel-import price pass-through of the commodity index (gate G4, $t=6.1$) |
| `b0_x`,`b1_x`,`b2_x`,`b3_x` | 0.3749 / 0.0979 / 0.022 / 0.10 | EST/IMP | export ECM (`b3_x`=+0.10, wp1044 theory) |
| `beta_x`,`gamma_x`,`kappa_xq`,`eta_xm` | 1 / 0.4 / 0.1125 / 1 | IMP | export LR elasticities / capacity / resource link |
| `w_x_ag` | 0.10 | CAL | agriculture share of total exports (F8; drought→exports) |
| `w_px_va`,`b_ECM_px`,`b_sr_px` | 0.32 / 0.0347 / 0.5565 | IMP/EST | export-price LR / ECM / SR pass-through |
| `kappa_lev_LB`,`kappa_lev_BBB` | 0.0115 / 0.0191 | EST | leverage-based spread accelerators |
| `rho_lev`,`alpha_lev_y` | 0.934 / 0.4971 | EST | NFC leverage-gap AR / output loading |
| `rho_BBB`,`rho_COE`,`rho_LB_firms` | 0.7611 / 0.92 / 0.7997 | EST | corporate-rate AR |
| `w_BBB`,`w_COE`,`w_LB_firms` | 0.2 / 0.5 / 0.3 | CAL | blended-WACC weights |
| `omega_coe`,`omega_lb`,`omega_bbb` | 0.15 / 0.5188 / 0.1 | CAL | WACC composition |
| `rho_lh`,`omega_lh`,`spread_lh` | 0.7996 / 0.8829 / 0.6851 | EST | mortgage-rate AR / expectations / spread |
| `i_F_prem`,`i_H_prem`,`i_N_prem` | −0.0037 / −0.0007 / −0.001 | EST | sectoral rate premia |
| `rho_wacc`,`kappa_wacc` | 0.9 / 0.038 | LEG | retired WACC smoothing |

### E.8 Sectors, industry split, mining, dwellings, agriculture, non-market, fiscal

| Name | Value | Status | Role |
|------|-------|--------|------|
| `w_qn_m`,`w_qn_nm`,`w_qn_nmk`,`w_qn_dw`,`w_qn_ag` | 0.118 / 0.583 / 0.1849 / 0.0928 / 0.0213 | CAL | GVA-potential shares (Σ=1) |
| `share_n_nm`,`share_n_m`,`share_n_nmk`,`share_n_ag` | 0.98 / 0.02 / 0.31 / 0.026 | CAL | sector employment shares |
| `n_q_m`,`n_q_nmk`,`n_q_ag`,`a3_nem` | 0.2414 / 0.2538 / 0.25 / 0.1762 | EST/CAL | sector employment elasticities / mining accelerator |
| `rho_qm`,`psi_qm`,`psi_qm_wd` | 0.6352 / 0 / 0.1987 | EST | mining utilisation AR / commodity / world-demand |
| `kappa_qk_m`,`kappa_qk_g`,`kappa_qh` | 0.51 / 0.1079 / 0.95 | CAL | mining / public / dwellings capital elasticities |
| `b0_ibm`,`b1_ibm`,`b3_ibm`,`theta_ibm_cf`,`sigma_ibm` | 0.1269 / 0.0742 / 0.0986 / 1.9898 / 0 | EST | mining-investment forward-PAC ECM |
| `w_ttb4`…`w_ttb16` | 0.155344…0.02027 | IMP | mining time-to-build weights |
| `alpha_pQm`,`alpha_pQm1`,`rho_pQm`,`kappa_spill` | 1.2194 / −0.0265 / 0.2226 / 0.3908 | EST | mining-deflator commodity loadings / spillover |
| `rho_pcom`,`rho_pcomgap`,`lambda_pcom` | 0.3839 / 0.745 / 0.10 | EST/CAL | commodity-price AR / gap / trend-cycle split |
| `b_us_pcom`,`b_cn_pcom`,`rho_cn` | 0.2895 / 1.0014 / 0.365 | EST | commodity world-demand (US/China) |
| `delta_food_*`,`delta_energy_*`,`delta_trad_*`,`delta_trim_*` | (see CPI) | EST | disaggregated CPI loadings |
| `rho_pdw`,`phi_w_pdw`,`rho_dw`,`beta_dw_c`,`psi_dw` | 0.6848 / 0.0967 / 0.945 / 0.053 / 0 | EST | dwellings price / output |
| `rho_hd`,`alpha_ph_hd`,`c_eg`,`c_eg_h` | 0.714 / 0.8547 / 0.5481 / 0.5481 | EST | housing demand / equilibrium-correction |
| `rho_ag`,`w_qn_ag` | 0.6766 / 0.0213 | EST | agriculture AR / share |
| `rho_nmk`,`beta_nmk_xed`,`beta_nmk_c` | 0.2134 / 0.08 / 0.12 | EST | non-market output / int'l-education / consumption |
| `theta_g_nmk`,`theta_dem_nmk`,`w_nm_g` | 0.629234 / 0.05 / 0.581727 | CAL | demand-determined non-market route |
| `phi_g`,`b0_g`,`rho_g`,`rho_ig`,`b_ig` | −0.1 / 0.05 / 0.85 / 0.85 / 0.05 | EST/CAL | government spending / investment rules |
| `w_g`,`w_gc`,`w_gi`,`prod_pub` | 0.24 / 0.2 / 0.04 / 0 | LEG/CAL | public-spending weights |
| `chi_cit_gdp`,`chi_roy_gdp`,`phi_fo` | 0.011 / 0.009 / 0.7 | CAL | resource-fiscal / foreign-ownership |
| `rho_tau_GST`,`rho_tau_PAYG`,`rho_tau_CIT`,`rho_tau_stamp`,`rho_tau_prop` | 0.9 / 0.92 / 0.94 / 0.95 / 0.9 | EST | tax-gap AR processes |
| `alpha_GST`,`alpha_PAYG`,`alpha_CIT`,`alpha_tau` | 0.05 / 0.1 / 0.02 / 0.05 | CAL | tax-rule feedback |
| `rho_tr`,`alpha_tr_u`,`alpha_tr_tau`,`b_HtM_tr` | 0.5 / 0.3 / −0.4 / 0.05 | EST | transfer-income process |
| `kappa_debt_fiscal`,`rho_stab_1`,`rho_stab_2` | 0.05 / 0.1 / 0.25 | CAL | fiscal debt-stabilising rule (report-only) |

### E.9 Consumption-wealth arc, housing credit / transactions, CPI, foreign

| Name | Value | Status | Role |
|------|-------|--------|------|
| `kappa_debt` | 0.3 | CAL | housing net-equity weight (debt netted from housing wealth) |
| `kappa_ph`,`kappa_fw`,`kappa_nfa` | 1 / 0.5 / 0 | CAL | wealth-composite loadings (NFA leg off) |
| `rho_w`,`rho_fw` | 0.9 / 0.802 | EST | wealth-gap / financial-stock AR |
| `alpha_fw_i`,`alpha_fw_y`,`omega_sav`,`kappa_fw` | −0.675 / 0.1 / 0.1 / 0.5 | EST/CAL | financial-wealth loadings / saving inflow |
| `alpha_c_w`,`alpha_c_r` | 0 / 0 | LEG | retired short-run Euler wealth / real-rate terms |
| `beta_cl`,`beta_ct`,`beta_cp` | 0.03 / 0.02 / 0 | EST | permanent-income legs (property leg dropped) |
| `b_HtM`,`b_HtM_pr` | 0.32 / 0.05 | EST | hand-to-mouth labour / property loadings |
| `lambda_rw_lvl` | 0.055 | EST | labour-share (real-wage) level anchor in the wage curve (ECB-MC alignment; DF-GLS 10%, half-life $\approx$11q) |
| `rho_wtH`,`alpha_wtH_y`,`alpha_wtH_u`,`alpha_wtH_tau` | 0.5 / 0.5 / 0.3 / −0.4 | EST | labour real-income gap process |
| `rho_prop`,`alpha_prop_y`,`alpha_prop_ph`,`alpha_prop_i`,`alpha_prop_com` | 0.644 / 0.377 / 0.256 / 0.5 / 0.01 | EST | property-income process (ToT-income leg `alpha_prop_com`) |
| `w_sav_L`,`w_sav_T`,`w_sav_P`,`c_share_sav` | 0.899 / 0.152 / 0.129 / 0.88 | CAL | saving-rate income shares / consumption share |
| `b_HtM`,`b_HtM_pr`,`omega_dep`,`spread_dep`,`rho_dep` | 0.32 / 0.05 / 0.7 / −0.15 / 0.8 | EST/CAL | deposit-rate block |
| `rho_dep_inc`,`alpha_dep`,`rho_BLR`,`rho_MAPI`,`rho_MAPU` | 0.2897 / 0.05 / 0.9 / 0.85 / 0.8 | CAL | deposit-income / macroprudential |
| `rho_DSR`,`alpha_DSR`,`rho_d2y`,`kappa_d2y_ph`,`kappa_dsr_d2y` | 0.2897 / −0.1006 / 0.68 / 0.09 / 0.05 | EST/CAL | DSR / leverage cash-flow channel |
| `rho_to`,`a_to_ph`,`a_to_stamp`,`a_to_r`,`a_d2y_to` | 0.75 / 0.5 / 1.5 / 0.5 / 0.1 | EST/CAL | turnover block |
| `xriotc`,`theta_stamp`,`beta_rent_ph`,`beta_phy`,`beta_phuc` | 0.32 / 2 / 0 / 0 / 0 | CAL/LEG | OTC / stamp-duty / house-price legs |
| `theta_uc`,`rho_uc_tr`,`a_ih_uc`,`kappa_mort`,`kappa_ph_hyst` | 4 / 0.95 / 0 / 0.048 / 0.03 | CAL | user-cost-of-ownership / mortgage |
| `kappa_ib_y`,`kappa_ih_inc`,`kappa_ih_pop` | 0.06 / 0.03 / 1 | CAL | investment scaling |
| `w_cpi_food`,`w_cpi_energy`,`w_cpi_trad`,`w_cpi_rent` | 0.17 / 0.07 / 0.35 / 0.065 | IMP | CPI component weights |
| `delta_food_piQ`,`delta_food_pcom` | 0.2831 / 0.0346 | EST | food CPI loadings |
| `delta_energy_pm`,`delta_energy_pcom` | 0.066 / 0.0989 | EST | energy CPI loadings |
| `delta_trad_pm`,`delta_trad_pcom`,`delta_trad_s` | 0.85 / 0.15 / 0.1 | EST | tradables CPI loadings |
| `rho_trim`,`delta_trim_piQ`,`rho_food`,`rho_pc` | 0.85 / 0.7 / 0.4 / 0.67 | EST | trimmed-mean / food / consumer-price AR |
| `omega_pc`,`omega_pib`,`omega_pih` | 0.2162 / 0.678 / 0.9626 | IMP/EST | deflator import / VA weights (`omega_pih`=0.96). `omega_pQ` was listed here at 0.46 and DELETED 2026-08-09 (XM-P6): it was never a deflator weight — it was FR-BDF's PAC omega, wired to nothing. |
| `b_ECM_pc`,`b_ECM_pib`,`b_ECM_pih` | 0.0888 / 0.07 / 0.008 | EST | deflator ECM speeds |
| `a_pQ_GST` and `lambda_q`,`lambda_q_us` | 0.05 / 0.6959 / 0.8057 | EST | GST pass-through / foreign-demand AR |
| `w_c`,`w_ib`,`w_ih`,`w_m`,`w_x`,`w_g` | 0.55 / 0.13 / 0.06 / 0.23 / 0.25 / 0.24 | CAL | GDP-E expenditure weights |
| `m_c`,`m_ib`,`m_ih`,`m_g`,`m_x` | 0.535742 / 0.670678 / 0.670678 / 0.299821 / 0.343808 | CAL | import content of demand |

### E.10 Belief-VAR h-vectors and other estimated companions

The belief-VAR companion carries six estimated PAC h-vector blocks — `h_pac_c_*` (consumption),
`h_pac_ih_*`, `h_pac_pQ_nm_*`, `h_pac_ib_nm_*`, `h_pac_ib_m_*` (mining), and `h_pac_n_nm_*`
(employment) — each ~16–23 coefficients regressing the present-value target on the lagged belief
states. The companion expanded when the **FX and government belief states** were added: each of the
six blocks now also carries $s^{gap}$ and $g^{gap}$ columns (the eighteen new
`h_pac_*_var_{g,s}_gap_*` literals of §E.1), and the companion picked up the belief-process primitives
`rho_s_belief`, `rho_g_belief`, `phi_g_belief`, `alpha_i_belief`, and the fiscal-block `beta_fp`. These
are individually estimated (constrained-OLS on the belief companion) and reproduce the PV recursion to
<1e-12. They are too numerous to table individually here; the live values are grepped from
`au_pac.mod` by name and the construction is described in the expectations chapter. Two of the six
blocks — `h_pac_ih_*` and `h_pac_ib_nm_*` — are carried only for self-documentation: those investment
laws now use the FR-BDF growth-neutral PAC gain (`kappa_pac_ih`, `kappa_pac_ib`) rather than the frozen
belief literal, so the entire `h_pac_ih_*` and `h_pac_ib_nm_*` literal sets appear in the Dynare "not
used" list (§E.11). The belief-Phillips primitives `lambda_pi_belief`=0.2588,
`kappa_pi_belief`=−0.0336, `alpha_pc_belief`=0.0006, `beta_pc_m_belief`=−0.0042,
`gamma_oil_belief`=0.03, `rho_*_aux` (consumption 0.581, business-inv 0.694, household-inv 0.699,
employment 0.743, VA-price 0.334, household-income 0.93, mining-inv 0.694) round out the companion.

### E.11 Unused / legacy parameters (the compile-warning list)

The live compile flags a large "Parameter(s) … not used in the model" warning (on the order of 110–130
tokens; a further handful are inert because they multiply a zeroed leg). They are retained for
backward compatibility with diagnostic scripts and for belief-aux consistency, and are entirely inert
at runtime — none enters a live equation, so dropping them would be bit-identical. They split into
three groups:

1. **Frozen-belief / h-vector vintages** (the largest group): the entire `h_pac_ih_*` and
   `h_pac_ib_nm_*` literal sets (those two investment blocks moved to the FR-BDF growth-neutral PAC
   gain), plus `rho_ibm_aux`, and the belief-Phillips primitives `beta_i_belief`, `lambda_i_belief`,
   `lambda_pi`, `kappa_pi`, `kappa_10`, `kappa_wacc`, `lambda_dom`.

2. **Single-sector legacy** superseded by the five-way industry split: the aggregate `gamma_ulc`,
   `gamma_uck`, `w_k_m`, `alpha_k`, `g_lambdaN`, `g_prod`, `lambda_qn`, the aggregate mining-block
   `b0_m`/`b1_m`/`b2_m`/`b3_m`, and `b4_ib`/`b4_ih`/`b_PAC_c`/`beta_c`/`beta_i`/`beta_pac`/`beta_w`/
   `beta_uip`/`beta_px`/`beta_pm_com`/`beta_pc_m`.

3. **Retired switches and dummies**: all ten `b_covid_crash_*` / `b_covid_bounce_*` COVID dummies;
   `kappa_spread_LB`/`kappa_spread_BBB` (replaced by the leverage accelerator); `beta_pm_e_com`,
   `xriotc`, `kappa_d2y_ph`, `m_xnr`, `w_g`, the `w_iad_{c,g,ib,ih,x}` import weights,
   `omega_{c,ib,ih,pQ}`, `rho_{L,pc,wacc,stab_2}`, `spread_ss`, `theta_g_nmk` (the old potential
   route), `beta_s_perm`, `rho_pcomgap`, `rho_iv`, `alpha_pc`/`alpha_pc_lag`/`alpha_pcom`,
   `gamma_oil`, `gamma_reval`, `a_ib_CIT`/`a_rKB_CIT`. The new Beveridge and DMP activation knobs
   (`kappa_theta`, `b_fill_n`, `b_f_n`, `a_v_y`, `a_v_w`) are *not* on this list: they are declared and
   referenced in the model, and merely evaluate to a null contribution at their default zero.

These legacy survivors are why the *declared* count (668) exceeds the count of parameters that
*actually move the model* ($\approx$540). The retention is deliberate: the diagnostic and
shock-decomposition scripts reference several of them, and the belief companion keeps the frozen
h-vector literals as a provenance trail of the pre-Fix-C and pre-industry-split vintages.

### E.12 Summary

| Quantity | Value |
|----------|-------|
| Total parameters declared | **668** (`M_.param_nbr`) |
| Endogenous variables | **405** (358 declared + 47 auxiliaries) |
| Exogenous shocks | **92** |
| Growth of the count since 06-28 | 632 → 668 (+36): Beveridge block, ECB-MC alignment, belief FX/govt states |
| Steady-state anchors / BGP drifts (§E.3) | $\approx$40 |
| CES supply / labour-supply margins incl. Beveridge (§E.4, E.4a) | $\approx$35 |
| Behavioural PAC + factor-demand `a_*`/`b*_*` (§E.5) | $\approx$70 |
| Wage/price-Phillips, policy, term structure (§E.6) | $\approx$30 |
| Open-economy / FX / financial accelerator (§E.7) | $\approx$50 |
| Sectoral / industry-split / fiscal (§E.8) | $\approx$90 |
| Consumption-wealth arc / housing credit / CPI (§E.9) | $\approx$90 |
| Belief-VAR h-vectors and companions (§E.10) | $\approx$130 |
| Unused / legacy (compile warning, §E.11) | $\approx$110–130 declared-but-unused |

Every value above is grepped from `dynare/au_pac.mod` at HEAD by parameter name (estimation
coefficients cross-checked against `data/pac_blocks/results_*.txt`, dimensions against
`+au_pac/driver.m`). The estimated-vs-imposed-vs-calibrated status is the project's published
transmission: long-run cointegrating weights are imposed to theory, error-correction speeds and
short-run dynamics are estimated on ABS data, and only the genuinely unidentified primitives (the CES
capital share, several AR-smoothing parameters, the UIP-calibrated FX loadings, the matching
elasticity `xi_match`, and the report-only fiscal block) are calibrated.
