# AUSPAC Paper Revision: Estimation & IRF Artifacts Inventory

**Generated:** 2026-07-19  
**Purpose:** Catalogue all raw material (estimation results, belief/VAR outputs, dynare reports, figures, tables) available for the paper rewrite.

---

## 1. PAC Block Estimation Results: `/data/pac_blocks/results_*.mat`

16 core PAC + supporting result files holding OLS/NLS parameter estimates and diagnostics:

| Filename | Block | Purpose |
|----------|-------|---------|
| `results_beveridge.mat` | Beveridge curve | Vacancy-filling friction & equilibrium Beveridge slope; ABS 6354 (vacancy flow via FRED LMJVTTUVAUQ647S) |
| `results_business_inv.mat` | Business investment | Market-sector business investment ECM; GFCF via ABS 5206 |
| `results_business_inv_nm.mat` | Business investment (non-market) | Non-market/public-sector capital formation ECM |
| `results_consumption.mat` | Consumption | Household real consumption demand; level & gap components |
| `results_cpi_phillips.mat` | CPI Phillips curve | Inflation (quarterly) gap vs output gap & commodity inflation (wp1044 Eq 51 / FR-BDF Eq 80) |
| `results_deflators.mat` | Deflators | AR(1)+drivers for all value-added price deflators (6 va-price branches + 1 CPI) |
| `results_employment.mat` | Employment | Labour demand (headcount equivalent); ECM + PAC blocks |
| `results_exports.mat` | Exports | Log-volume exports; ECM on trading-partner demand & RER (main sample) |
| `results_exports_precovid.mat` | Exports (pre-COVID) | Exports volume estimation (2000Q1–2019Q4, robustness check) |
| `results_housing_inv.mat` | Housing investment | Dwelling investment demand; ECM on user cost & demand pressure |
| `results_imports.mat` | Imports | Log-volume imports; ECM on AU income & RER (main sample) |
| `results_imports_dl_precovid.mat` | Imports (first-difference/pre-COVID) | Imports estimation in first-difference form (2000Q1–2019Q4, robustness) |
| `results_va_price.mat` | VA price index | Multi-block deflator system (mining/manufacturing/market/non-market/agriculture) |
| `results_wage_phillips.mat` | Wage Phillips curve | Nominal wage growth vs unemployment gap + expected inflation (free-coefficient form) |
| `results_wage_phillips_constrained.mat` | Wage Phillips curve (constrained) | Wage Phillips with imposed +1 PV sum constraint (policy restriction, generates regressor bias) |
| `results_wage_phillips_constrained_precovid.mat` | Wage Phillips (pre-COVID, constrained) | Wage Phillips (+1 constraint, 2000Q1–2019Q4) |
| `nls/results_consumption_nls.mat` | Consumption (nonlinear least squares) | Consumption CES/disaggregation exploration (NLS variant comparison) |
| `nls/results_employment_nls.mat` | Employment (nonlinear least squares) | Employment elasticity/CES estimates (NLS exploration) |
| `nls/results_housing_nls.mat` | Housing (nonlinear least squares) | Housing stock/demand elasticity estimates (NLS exploration) |

---

## 2. Estimation Scripts: `/data/pac_blocks/estimate_*.m`

98 MATLAB estimation routines (OLS/ECM/Bayesian shrinkage). Each reads `get_series.m` sourced from `extended_dataset.csv` and/or ABS direct-pull scripts. Organized by functional area:

### **Phillips Curves & Wage**
- `estimate_cpi_phillips.m` — CPI inflation gap (OLS, wp1044 Eq 51 / FR-BDF Eq 80)
- `estimate_wage_phillips.m` — Nominal wage growth vs unemployment gap + expected inflation (free-coeff; generates regressor bias on +1 PV)
- `estimate_wage_phillips_constrained.m` — Wage Phillips with +1 PV imposed (policy restriction)
- `estimate_wage_phillips_constrained_precovid.m` — Wage Phillips (+1 PV, pre-COVID sample)
- `estimate_wage_phillips_pv.m` — Variant: wage Phillips with persistent-value coefficients estimated
- `estimate_wage_spillover.m` — Wage growth spillover mechanisms across sectors

### **Consumption & Wealth**
- `estimate_pac_consumption.m` — Polynomial adjustment cost for consumption (primary)
- `estimate_wealth_consumption_level.m` — Permanent-income wealth effects on consumption (level channel)
- `estimate_fin_wealth_consumption.m` — Financial wealth (shares/deposits) elasticity vs consumption
- `estimate_fin_wealth_layerB.m` — Layer-B financial wealth variant (decomposed asset holdings)
- `estimate_dwelling_consumption.m` — Dwelling/housing wealth elasticity on consumption (level)
- `estimate_property_consumption.m` — Property income (capital gains, rents) channel to consumption
- `estimate_consumption_deflator_ecm.m` — Consumption deflator ECM (price index dynamics)

### **Investment & Capital**
- `estimate_pac_business_inv.m` — Polynomial adjustment cost for market business investment
- `estimate_pac_business_inv_nm.m` — PAC for non-market business investment (govt/NDIS)
- `estimate_pac_housing_inv.m` — PAC for dwelling investment
- `estimate_capital_accelerator.m` — Capital accelerator elasticity (Tobin's Q; convergence speed λ_kacc ≈ 0.05)
- `estimate_capital_accelerator_v2.m` — Capital accelerator variant v2
- `estimate_nfc_accelerator.m` — Non-financial corporate accelerator (alternative specification)
- `estimate_houseprice_usercost.m` — House price user-cost demand ECM
- `estimate_houseprice_ecm.m` — House price ECM (cointegration with cost of capital & rents)
- `estimate_housing_investment_structural.m` — Structural housing investment ECM (user cost + demand pressure)
- `estimate_housing_tobinq.m` — Housing Tobin's Q (dwelling stock adjustment speed)
- `estimate_housing_demand_pressure.m` — Housing demand pressure (gap between desired & actual stock)
- `estimate_housing_capgains.m` — Housing capital gains effects (wealth channel)
- `estimate_houseinv_deflator_ecm.m` — Dwelling investment deflator ECM
- `estimate_dwelling_supply.m` — Dwelling supply elasticity (construction response to price)
- `estimate_dwelling_consumption.m` — Dwelling consumption (housing services demand)

### **Employment & Labour**
- `estimate_pac_employment.m` — Polynomial adjustment cost for employment (primary)
- `estimate_beveridge.m` — Beveridge curve & vacancy-filling friction (ABS 6354 via FRED; buffer-stock model)
- `estimate_nmk_employment.m` — Non-market employment (government/NDIS demand-determined)
- `estimate_mining_employment.m` — Mining employment (commodity-responsive)
- `estimate_mining_employment_accelerator.m` — Mining employment accelerator elasticity
- `estimate_okun_nairu.m` — Okun's law + NAIRU trend (unemployment rate → employment via labour force)
- `estimate_lfp_hours.m` — Labour force participation & average hours (demographic trend + cyclical)

### **Trade (Exports & Imports)**
- `estimate_trade_exports.m` — Export volume ECM (trading-partner demand & RER)
- `estimate_trade_exports_dl.m` — Export volume in first-difference form (DD spec)
- `estimate_trade_exports_precovid.m` — Export volume (2000Q1–2019Q4, robustness)
- `estimate_trade_imports.m` — Import volume ECM (domestic income & RER)
- `estimate_trade_imports_dl.m` — Import volume in first-difference form
- `estimate_trade_imports_dl_precovid.m` — Import volume (2000Q1–2019Q4, first-diff, robustness)
- `estimate_export_price_ecm.m` — Export price ECM (PPI+ & unit labour cost tracking)
- `estimate_import_price_ecm.m` — Import price ECM (world prices & RER pass-through)
- `estimate_trade_ecm_refit.m` — Trade ECM re-fitting (diagnostics/robustness harness)
- `estimate_exports_fdgrowth.m` — Exports vs foreign demand growth (ABS series compatibility)
- `estimate_exports_samples.m` — Export sample diagnostics (break testing)
- `estimate_exports_tradingpartner.m` — Trading-partner demand construction (FRED external)
- `estimate_exports_trendbreaks.m` — Export trend-break testing (breaks in cointegration)

### **Deflators & Prices**
- `estimate_deflators.m` — AR(1) + drivers for all VA-price deflators (6 branches + CPI)
- `estimate_cpi_components.m` — CPI component decomposition (domestic ex-mining, traded, etc.)
- `estimate_pac_va_price.m` — Polynomial adjustment cost for value-added price levels
- `estimate_va_price_rer_ecm.m` — VA price ECM with RER/ULC feedback
- `estimate_rer_commodity.m` — Real exchange rate (RER) elasticity vs commodity prices
- `estimate_rent_cpi.m` — Rent/housing services component of CPI
- `estimate_mining_deflator_lags.m` — Mining deflator lag structure (commodity price pass-through)

### **Commodities & Terms of Trade**
- `estimate_pcom_meanrev.m` — Commodity price mean reversion (AR persistence ρ_pcomgap ≈ 0.745)
- `estimate_pcom_world_demand.m` — Commodity price elasticity to world demand (China growth proxy)
- `estimate_pcomgap_persistence.m` — Commodity price gap AR dynamics
- `estimate_coupling1_toti.m` — Coupling 1: Terms-of-trade fiscal/income channels
- `estimate_tot_fiscal_channels.m` — ToT income flow & fiscal paths

### **Mining Sector**
- `estimate_mining_investment_ecm.m` — Mining business investment ECM
- `estimate_mining_supply.m` — Mining output supply elasticity (capacity constraint)
- `estimate_mining_domestic_demand.m` — Mining domestic demand (input use within AU)
- `estimate_mining_structural_tests.m` — Mining structural break tests & regime diagnostics
- `estimate_mining_ttb.m` — Mining terms-of-trade elasticity (TTB variant)
- `estimate_mining_wage.m` — Mining wage premium/elasticity
- `estimate_mining_capital_elasticity.m` — Mining capital elasticity (production function parameter)

### **Non-Market Sector**
- `estimate_nmk_gap.m` — Non-market (government/NDIS) output gap (demand-determined; VAR process)
- `estimate_nmk_trend.m` — Non-market trend output (population/structural trend)
- `estimate_public_wage.m` — Public-sector wage dynamics
- `estimate_public_capital.m` — Public capital stock & investment (government fixed capital)

### **Financial & Monetary**
- `estimate_credit_dsr.m` — Debt service ratio (DSR) elasticity; household leverage feedback
- `estimate_dsr_endogenous.m` — Endogenous DSR (debt-to-income, mortgage rates)
- `estimate_leverage_d2y.m` — Household leverage (debt-to-income d2y_gap) dynamics
- `estimate_nfc_leverage.m` — Non-financial corporate leverage ECM
- `estimate_deposit_to_income.m` — Deposit-to-income ratio (household financial assets)
- `estimate_mortgage_anchor.m` — Mortgage rate anchoring (spread to policy rate)
- `estimate_corp_rate_anchor.m` — Corporate bond rate anchoring (spread to policy rate)
- `estimate_term_premium.m` — Term premium (long rate – expected short rate)
- `estimate_financial_persistence.m` — Financial variable AR dynamics (rates, spreads, leverage)
- `estimate_sovereign_premium.m` — Sovereign spread (AUD/USD, currency premium)

### **Expectations & Inflation Anchoring**
- `estimate_inflation_anchor.m` — Inflation expectations anchor (fixed vs VAR-driven)
- `estimate_esat_bvar.m` — E-SAT (survey & VAR-based) Bayesian VAR estimation (companion to belief system)

### **Agriculture & Supply-Side**
- `estimate_farm_gap.m` — Farm (agriculture) sector output gap (detrended)

### **Diagnostics & Alignment**
- `estimate_ecbmc_alignment_stage1.m` — ECB-MC alignment diagnostics (Tier-1 verification)

---

## 3. Paper Artifacts (Tables & Charts): `/documentation/paper_artifacts/`

### Tables (`.md`, `.tex`, `.txt` formats)
| File | Contents |
|------|----------|
| `table_1_trend_efficiency.{md,tex,txt}` | Trend efficiency assumptions (labour, capital, TFP); production function exponents & targets |
| `table_2_block_trend_regimes.{md,tex,txt}` | Block trend specifications: levels vs gaps, ECM targets, stationarity conditions across 6 VA branches |
| `table_3_va_price.{md,tex,txt}` | Value-added price deflators: AR/ECM specs, elasticities, inflation persistence (6 blocks) |
| `table_4_employment.{md,tex,txt}` | Labour demand PAC + wage Phillips: adjustment costs, kappa_w, wage growth drivers |
| `table_5_consumption.{md,tex,txt}` | Consumption demand: PAC, wealth elasticities (fin/housing/property), permanent-income parameters |
| `table_6_housing_inv.{md,tex,txt}` | Housing investment: PAC, user-cost elasticity, Tobin's Q speed, demand-pressure response |
| `table_7_business_inv_wp1044.{md,tex,txt}` | Business investment: PAC, capital accelerator, Tobin's Q (compares wp1044 FR-BDF benchmark) |
| `table_8_cross_block_summary.{md,tex,txt}` | Cross-block diagnostics: R², adj-R², SSR, residual stationarity, sample spans (all 19 PAC blocks) |
| `table_9_bi_exploration.{md,tex,txt}` | Business investment exploration: alternative elasticity & lag structure robustness |

### IRF Charts (PNG)
| File | Shock & Regime |
|------|---|
| `irf_overview_output_v3.png` | Output (yhat_au) responses: REGIME=0 (VAR), REGIME=2 (HYBRID), REGIME=1 (full-MCE) across major shocks |
| `irf_eps_i_v3.png` | Monetary policy (100bp i rate): output/inflation/s_gap/nfa responses |
| `irf_eps_pcom_v3.png` | Commodity price (+10%): output/Q/wealth/s_gap/inflation responses |
| `irf_eps_q_us_v3.png` | US risk premium (+1pp): output/Q/s_gap responses |
| `irf_eps_tfp_v3.png` | TFP (+0.5%): output/employment/inflation long-run neutrality |
| `irf_eps_tp_v3.png` | Terms-of-trade shock: output/wealth/income channels |
| `irf_eps_g_v3.png` | Government demand (fiscal): output multiplier, crowding-in/out |
| `irf_eps_pQ_nm_v3.png` | Non-market demand shock: employment/output/inflation (demand-determined sector) |

### Exploratory Charts (PNG)
| File | Analysis |
|------|----------|
| `chart_r2_cross_block.png` | Cross-block R² comparison (model fit quality ranking) |
| `chart_beta0_cross_block.png` | Cross-block constant term (drift/intercept diagnostics) |
| `chart_consumption_headline.png` | Consumption wealth elasticities (fit/residuals for level+gap decomposition) |
| `chart_bi_exploration.png` | Business investment alternative specs (elasticity/lag robustness surface) |

---

## 4. Dynare Belief/E-SAT & Solution Outputs: `/dynare/`

### IRF Pinning & Canonical Reference

| File | Contents |
|------|----------|
| `CURRENT_IRF_PINS.txt` | **MASTER IRF PINS (2026-07-09)** – canonical regime-specific peak responses & horizons for paper charts. Convention: 100bp eps_i = 0.25/σ; 10% eps_pcom; 1pp eps_q_us. **3 regimes:** REGIME=0 (VAR backward-only), REGIME=1 (full-MCE forward), REGIME=2 (HYBRID n_exp=3). **Monetary:** yhat peak HYBRID −0.3861%@Q7 / MCE −0.3783%@Q6; ln_Q deep trough −0.4510%@Q18 (HYBRID) vs −0.4333%@Q8 (MCE). **Commodity (+10%):** yhat +0.203%@Q36 (early dip −0.081%@Q9); ln_Q +0.552%@Q42; wealth/s_gap/inflation responses. **US shock:** yhat +0.042%@Q4. Label-fix note 2026-07-12 (pre-fix repin_irf swapped HYBRID↔MCE labels). |

### Blanchard-Kahn Stability & Solution Verification

| File | Contents |
|------|----------|
| `check_bk.m` | **Main BK solver & diagnostic:** Dynare model solve per regime; eigenvalue decomposition; BK condition test (nfwd == nexplosive); computes 100bp eps_i monetary IRF; nominal-block checks (pi_au < 0.15%/q, pi_w < 0.5%/q); reversion sanity (|yhat_end|<0.10×peak); tail-drift (nfa_gdp drift <0.05 over 8q). Used for regime gating before IRF publication. |
| `check_bk_report.txt` | **HYBRID REGIME (REGIME=2) PASS REPORT:** 3 explosive eigenvalues, 3 forward-looking nsfwrd (BK condition ✓). max|eig| = 1.087546 (within band ≤1.0880). 100bp eps_i: yhat_au −0.3861%@Q7 (revert), s_gap −0.6115%, nfa_gdp −0.3453%@peak / +0.0047%@end (tail drift SANE). pi_au −0.0512%/q [<0.15]; pi_w −0.1070%/q [<0.50]. GATE: all 8 checks PASS. |
| `check_bk_report_regime1.txt` | **FULL-MCE REGIME (REGIME=1) PASS REPORT:** nfwrd = 11 (signature: 11 forward-looking variables, distinguishes MCE from HYBRID). yhat_au trough −0.3783%@Q6. Gates sanity checks same as HYBRID. |
| `check_bk_report_regime2.txt` | **HYBRID REGIME identity anchor:** REGIME=2 signature verified by n_exp=3 in decision rule (vs MCE's n_exp=11). Used to label figure legends correctly. |
| `check_bk_var.m` | **VAR REGIME (REGIME=0) solution:** Purely backward (maximum_lead=0). Computes J0·dy + Jm1·dy(-1) + Jexo·eps = 0 ⇒ transition matrix T = −J0\Jm1. Tests cointegration rank, stationarity of residuals. No decision rule (Dynare stoch_simul produces none); IRFs computed via T·R formulation (FR-BDF "simul_backward" approach). |
| `check_bk_var_report.txt` | **VAR cointegration diagnostics:** rank tests, unit-root checks on VAR residuals, confirmation that backward system is stationary. |

### Belief-VAR Regeneration & E-SAT Consistency

| File | Contents |
|------|----------|
| `aux/check_belief_sync.m` | **Tier 2 belief-subsystem consistency gate:** Verifies 26-item checklist that belief-parameter regeneration from E-SAT Bayesian SUR (estimate_esat_bvar.m output) syncs correctly with Dynare model aux-variable declarations (lambda_i, kappa_pi, alpha_pc, gamma_oil, etc.). Detects parameter drift. Cross-checks: lambda_pi_belief vs aux lambda_pi; gamma_oil_belief (live=0, belief=0.0239 correct divergence logged); w_qn belief weights sum to unity; Okun weights reconcile (nm+nmk+m). Gate ENFORCED pre-paper-IRF-generation. |
| `aux/check_belief_sync_report.txt` | **PASS CERTIFICATION LOG:** 26-item output. Sample lines: ✓ lambda_pi_belief=0.2531 vs aux 0.2531; ✓ kappa_pi_belief=5.1182 vs aux 5.1182; ✓ alpha_pc=0.001; ✓ belief weight w_qn_m=0.118, w_qn_nmk=0.1849, w_qn_dw=0.0928, (folded nm+ag)=0.6043; ✓ okun weight w_okun_nm=0.885, w_okun_nmk=0.108, w_okun_m=0.007. |
| `aux/pv_var_hvectors.txt` | **Present-value h-vector polynomials (5 PV objects)** — frozen-h VAR expectation anchors for REGIME=0 (and optional use in HYBRID/MCE belief system). Compact form: pv_X_t = weight · e_gapflow' · (I−β·Φ)^{−1} · Φ · state_{t−1} [+ anchor_{t−1}]. Each object lists 14–15 state-dependence terms (gap variables, belief rows, piQ/pi_m deviations, pcomgap). Objects: pv_yh (β=0.95, w=0.05), pv_u_gap (β=0.98, w=0.02), pv_i (β=0.97, w=0.03, anchor=ibar), pv_i_uip (β=0.92, w=0.08), pv_r_lh_gap (β=0.95, w=0.05). Basis: esat_consumption companion (lambda_i=0.1 policy convention, production-PAC speeds). |
| `aux/diag_esat_irf.m` | **E-SAT IRF diagnostics harness:** Plots VAR-h vs belief-embedded IRF variants; validates belief dynamics don't distort monetary transmission. |
| `aux/build_pv_var.m` | **H-vector builder:** Constructs 5 PV objects from VAR Phi matrices & (I−β·Φ)^{−1} inverses; backwards-solution method. Output → pv_var_hvectors.txt literal transcription. |

### VAR IRF Generation & Extraction

| File | Contents |
|------|----------|
| `saved_irfs_var.mat` | **Precomputed VAR IRFs (REGIME=0):** 16 shocks × 40 quarters. Generated via gen_var_irfs.m; backbone for all REGIME=0 chart generation (~3.4 MB matrix). Convention: 1-std-dev shocks (Dynare oo_.irfs format). |
| `gen_var_irfs.m` | **VAR IRF regenerator:** Purely backward solution. Loads au_pac.mod via Dynare; extracts J0, Jm1, Jexo; computes T = −J0\Jm1, R = −J0\Jexo; iterates dy_t = T·dy_{t−1} + R·eps_t for 40q. Saves oo_.irfs-compatible struct → saved_irfs_var.mat. |
| `gen_var_irf_charts.m` | **Chart generation harness:** Reads saved_irfs_var.mat; produces PNG figures (irf_eps_*.png) per shock; plots overlay of REGIME=0 vs HYBRID vs MCE for comparative visualization. |
| `repin_log_bk_var.txt` | **VAR re-pin log (2026-07-05):** Documents when/why VAR IRFs regenerated (model/data updates). Tracks backward-solution numerical stability. |
| `repin_log_regime_var.txt` | **Regime-specific re-pin log (2026-07-05):** Tracks HYBRID/MCE/VAR IRF regeneration events; cross-regime comparison notes. |
| `extract_var_table72.m` | **Diagnostic: VAR Table 7.2 extraction.** Computes VAR variance decomposition (% shock contribution to each endogenous's forecast-error variance). Used for appendix tables. |
| `extract_var_neutrality.m` | **Long-run neutrality check:** Tests whether VAR has cointegration rank deficiency (I(1) trends); flags if money/velocity/TFP non-neutral in levels. |
| `diag_var_cpi_lobes.m` | **CPI IRF lobe diagnostics:** Analyzes inflation hump shape (peak lag, depth) across shocks & regimes; detects nominal-rigidity asymmetries. |

---

## 5. Top-Level Data & Infrastructure: `/data/*.mat`

| File | Contents |
|------|----------|
| `l2_data_layer.mat` | **Layer-2 processed data (PRIMARY):** All series used by `estimate_*.m` scripts. Contents: time indices (quarters 2000Q1–2026Q2), raw ABS/FRED series, HP-detrended/gapped versions, trend benchmarks, dummy variables (COVID d_20Q1:d_21Q1, structural breaks). Sourced by all 98 estimators. Vintage 2026-07-03 (snapshot point for all PAC results). |
| `l2_data_layer_v2.mat` | **Layer-2 v2 refresh (2026-07-10):** Updated vintage after latest RBA data pulls (current to 2026-07-10, interest rates/expectations). Accommodates ECM target cascades (NAIRU trend, potential output). Alternative for sensitivity checks. |
| `extended_data.mat` | **Extended sample snapshot (May 2026):** Older preprocessing baseline; retained for reproducibility of earlier audit phases. Not used in current paper pipeline. |
| `trend_efficiency.mat` | **Steady-state efficiency targets:** ln_n_level (employment potential), ln_Leff_cyc (effective labour supply trend), capital-stock efficiency ratios. Used to anchor potential output & NAIRU-level definitions. Loaded by all `estimate_*.m` for trend construction. |
| `trend_series.mat` | **Trend component library:** HP-filtered (λ=1600) trend extractions for all major series (ln_Y, ln_n, i_rate, pi, pcom, s_rate, etc.). Sourced by ECM cointegration specs (trend = I(1), gap = I(0)). Used by all trade/capital/labour estimators. |
| `trade_price_data.mat` | **Trade-specific preprocessed data (2026-07-10):** Export/import price deflators, RER construction (AUD/TWI), unit-value indices per commodity (coal, iron ore, LNG). Sourced by estimate_trade_exports/imports and estimate_rer_* estimators. |

---

## Summary & Cross-References

### Total Artifact Count
- **16 core PAC result matrices** + 3 NLS variants (`results_*.mat`)
- **98 estimation scripts** (`estimate_*.m` — all blocks, labour, trade, deflators, mining, non-market, financial, anchors)
- **9 published tables** (3 formats: `.md`, `.tex`, `.txt`)
- **11 IRF charts** (PNG: 8 shock types, 3 exploratory)
- **~18 Dynare solution & belief outputs** (`.m`, `.txt`, `.mat`)
- **6 data infrastructure files** (`.mat` preprocessed + csv master)

### Key Cross-References for Paper Rewrite

| Purpose | Primary File | Backup/Context |
|---------|--------------|-----------------|
| **IRF canonical values** | `CURRENT_IRF_PINS.txt` | check_bk_report*.txt (regime signatures: yhat HYBRID −0.3861% vs MCE −0.3783%) |
| **Solution stability** | `check_bk_report.txt` | check_bk_report_regime1.txt; max|eig|=1.0875 within band ≤1.0880 |
| **Belief-subsystem sync** | `aux/check_belief_sync_report.txt` | aux/pv_var_hvectors.txt (26-item gate + 5 PV h-vectors) |
| **VAR backbone** | `saved_irfs_var.mat` | gen_var_irfs.m (regen logic) + repin_log_*.txt (version history) |
| **Estimation fit quality** | `table_8_cross_block_summary.tex` | Individual table_N_*.tex (coefficients, R², diagnostics per block) |
| **Data vintage & lineage** | `l2_data_layer.mat` (2026-07-03) | l2_data_layer_v2.mat (2026-07-10 alt); trend_series.mat (HP trends) |
| **Regression coefficients** | `results_pac_*.mat` | estimate_pac_*.m scripts (estimation code, comment lines show equations) |

### Data Flow & Immutability Lock
```
extended_dataset.csv (vintage 2026-07-10: ABS/FRED sourcing frozen)
  ↓
get_series.m (wrapper)
  ↓
{estimate_*.m} × 98 scripts
  ↓
{results_*.mat} × 19 core output matrices (PAC coefficients, diagnostics)
  ↓
Paper tables (table_*.tex) & dynare au_pac.mod (param refs)
```
**Key invariant:** All estimation outputs pinned to **l2_data_layer.mat** vintage **2026-07-03**. IRF generation uses model output (au_pac.mod REGIME=0/1/2 via Dynare 7.0) pinned to **2026-07-09** (CURRENT_IRF_PINS.txt).

### Regime Identity & Forecast Selection
- **REGIME=0 (VAR):** Purely backward; production-VAR baseline; useful for historical decomposition & diagnostic checks.
- **REGIME=2 (HYBRID):** Forward-looking (n_exp=3); preferred for policy forecasting; bounded MCE approximation.
- **REGIME=1 (Full-MCE):** Fully forward (n_exp=11); economically equivalent to HYBRID; IRF differences ~2–3% (MCE @Q6 yhat −0.3783% vs HYBRID @Q7 −0.3861%).

### Paper Usage Roadmap
1. **Equations & theory:** Read estimate_pac_*.m first-line comments (wp1044 equation refs) + table_1/table_2 (trend logic, block regimes).
2. **Coefficients & fit:** Extract from results_*.mat via MATLAB load, or transcribe from table_3 through table_7 (.tex).
3. **IRF figures:** Use PNG files in paper_artifacts/ (irf_eps_*.png); cite horizons/peaks from CURRENT_IRF_PINS.txt.
4. **Appendix diagnostics:** Refer to table_8 (cross-block R² summary) + table_9 (sensitivity exploration).
5. **Validation:** Run check_bk.m & check_bk_var.m locally (Dynare 7.0 required) to verify regime stability.

