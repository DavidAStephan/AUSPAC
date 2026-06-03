## 6. Estimation

This section documents the production calibration of AU-PAC as it stands on the current `main` tree — a four-way industry split (mining / non-mining-market / non-market-public / dwellings) with the FR-BDF two-step pricing block ported in full. Every block is estimated on Australian data by equation-by-equation OLS following the wp1044 methodology (the standard FR-BDF approach), with the *use-OLS-unless-Dynare-fails* convention: AU point estimates are written back verbatim even where a channel is insignificant or wrong-signed, and a coefficient is reverted to its wp1044 reference only when its magnitude violates Blanchard–Kahn or when the channel requires an estimator (GMM on a forward recursion) that single-equation OLS cannot provide. All committed estimates live under `data/pac_blocks/results_*.txt`; the live model is `dynare/au_pac.mod`, which compiles with **220 endogenous variables, 61 exogenous shocks, and 447 parameters** (BK satisfied, `n_exp = 5` explosive eigenvalues, `max|eig| = 1.08726`).

The narrative below reports the *current* estimates. The long audit trail by which the calibration reached this state — the retired full-system Bayesian MCMC pipeline, the Phase L2 OLS audit, the architectural E-SAT-shadow fixes, and the trade-block oscillation diagnosis that turned out to be an ABS *Trend*-vs-*Seasonally-Adjusted* data error — is consolidated in **Appendix E1: Methodology evolution**, to which forward references are given where relevant.

### 6.1 Data

The estimation observables cover quarterly Australian and US macro series; the core PAC and Phillips blocks are estimated on the canonical estimation sample (`dynare/estimation_data.mat`, 1993Q3 onward, N = 122 after lags) while the FR-BDF pricing ECMs and several structural blocks are estimated on much longer level samples (back to 1970Q2 for the import-price and VA-price cointegrations; see §6.5). All series feeding the model are **Seasonally Adjusted** after the §6.6/Appendix E1 data audit; the single remaining benign exceptions (AWE, the low-frequency 5204 supply series, FRED CPI feeding a legacy proxy) are documented in Appendix E1.

#### Table 6.1: Observable variables (core estimation sample)

| # | Variable | Source | Transformation |
|---|----------|--------|---------------|
| 1 | yhat_au | ABS GDP, output gap (`au_ygap`) | Log deviation from trend |
| 2 | pi_au | ABS GDP deflator | Quarterly log difference |
| 3 | i_au | RBA cash rate | Quarterly % |
| 4 | yhat_us | US GDP gap (OECD "S" suffix, SA) | Log deviation from trend |
| 5 | pi_us | US GDP deflator | Quarterly log difference |
| 6 | pi_w | ABS 6345 Wage Price Index (Private+Public, SA) | Quarterly log difference × 100 |
| 7 | dln_c | ABS consumption (SA) | Quarterly log difference (demeaned) |
| 8 | dln_ib | ABS non-dwelling GFCF (SA) | Quarterly log difference (demeaned) |
| 9 | i_10y | AU 10Y govt bond rate | Annualised / 4 |
| 10 | dln_m | ABS 5206 imports SA (A2304115J) | Quarterly log difference (demeaned) |
| 11 | dln_x | ABS 5206 exports SA (A2304114F) | Quarterly log difference (demeaned) |

Rates and inflation are in natural units (matching model SS = 0 in gap form). Growth rates are demeaned. The trade observables (`dln_m`, `dln_x`) use the ABS 5206 *Seasonally Adjusted* chain-volume columns (A2304114F / A2304115J), **not** the Trend block — a data-selection error in an earlier draft injected spurious AR persistence into the trade ECM and is documented in Appendix E1 §E1.6.

The longer level samples used for the FR-BDF pricing ECMs draw on the ABS 5206 implicit-price-deflator levels (`abs_5206_ipd.xlsx`), the RBA F11 trade-weighted index (spliced across the pre-2009 archive), and the RBA I02 commodity-price index in AUD (`trade_price_data.mat`).

### 6.2 Estimation strategy

PAC structural parameters are estimated by iterative OLS on each block's own structural equation following the ECB-Base / wp1044 methodology: initialise at the calibrated values; compute the h-vectors from the block-specific auxiliary VAR companion; construct the PAC expectation term; OLS the structural equation; recompute the h-vectors; iterate to convergence. The auxiliary VARs are the **hybrid** dseries construction (Kalman-smoothed error-correction targets from `calib_smoother` with `diffuse_filter`, plus recursive `pv_aux` corrections), which avoids the over-identification pathology of a pure smoother while giving better target estimates than a purely recursive construction. Two COVID pulse dummies (`d_20Q2`, `d_20Q3`, with block-specific further pulses) absorb the 2020 outliers in every block.

Under the industry split, the five surviving belief-VARs carry both the non-mining gap `yhat_nm` and the mining utilisation gap `q_m_gap` in place of the single aggregate `yhat_au`; the three aggregate factor-demand PAC blocks were retired into sector composites (a non-mining clone keyed off `yhat_nm`, plus the mining leg), and the h-vectors were regenerated and written back. The architectural and split history is in Appendix E1 §§E1.3–E1.5; the structural composition identities are documented in §3 and §4 of the paper.

The headline finding from the OLS methodology (relative to the retired Bayesian pipeline, Appendix E1 §E1.1) is that the **household direct interest-rate channels are near zero under single-equation OLS**: the consumption SR rate coefficients and the orphan calibration `b_di_c` are not identified by AU data, and the structural rate sensitivity instead runs through the forward-NPV real-lending-rate term `pv_r_lh_gap` (eq. 24), which *is* sharply identified (α₁ = −126.7, t = −3.57; §6.3).

### 6.3 Core PAC blocks (factor demand and households)

The four PAC blocks that survive the industry split as estimated structural equations are reported below, with their AU iterative-OLS estimates and the wp1044 reference centre for comparison. Coefficients are written back verbatim; where the block as a whole rejects the PAC structure on AU data it falls back to the wp1044 Option-1 hybrid calibration (the business-investment case, §6.3.5 and Appendix G).

#### Table 6.3: PAC structural estimates (AU iterative OLS)

| Block (eq.) | Coefficients (estimate, t) | χ / ω / R² / N | wp1044 ref | Source |
|---|---|---|---|---|
| **VA price** (Eq 16) | b₀ = 0.2581 (4.55), b₁ = 0.3039 (3.30), b₂ = −0.076 (−0.71) | χ = 0.174, ω = 0.62, R² = 0.41, N = 108 | b₀ = 0.05, b₁ = 0.20 | `results_va_price.txt` |
| **Consumption** (Eq 35) | b₀ = 0.2307 (2.98), b₁ = −0.1822 (−2.14), α₁ (PV r_LH) = −126.7 (−3.57), β_PAC = 1.564 (2.33) | χ = 0.010, R² = 0.82, N = 103 | b₀ = 0.29, b₁ = 0.17 | `results_consumption.txt` |
| **Employment** (Eq 30) | b₀ = 0.4798 (12.84), b₁ = 0.2506 (4.41), b₂ = −0.005, b₃ = 0.020, b₄ = −0.023 | χ = 0.368, ω = 0.34, R² = 0.86, N = 124 | b₀ = 0.07, b₁ = 0.44 | `results_employment.txt` |
| **Housing inv** (Eq 37) | b₀ = 0.5996 (6.95), b₁ = 0.3539 (2.69), b₂ = −0.072 (−0.29), b₃ (price-spread) = −2.75 (−0.60) | χ = 0.329, R² = 0.50, N = 70 | b₀ = 0.12, b₁ = 0.18 | `results_housing_inv.txt` |
| **Business inv (agg.)** (Eq 46) | b₀ = 0.862 (2.03), b₁ = 1.029 (2.04), b₂ = 0.922 (1.83), b₃ = 0.883 (0.63) | χ = 0.592, R² = 0.09, N = 120 | **REJECTS PAC** → wp1044 | `results_business_inv.txt` |
| **Business inv (non-mining)** | b₀ = 1.640 (4.68), b₁ = 0.860 (2.33), b₂ = 0.580 (1.71), b₃ = −0.826 (−0.57) | χ = 0.592, R² = 0.18, N = 121 | **also REJECTS** → wp1044 | `results_business_inv_nm.txt` |

Three points stand out. **First**, the VA-price block reproduces a moderate error-correction speed (b₀ = 0.26) with the wp1044 growth-neutrality weight ω = 0.62 imposed; its derived chain coefficient is χ = 0.174 and the residual standard deviation (`eps_pQ` writeback) is 0.6975. **Second**, the consumption block's contemporaneous and impact rate terms (b₂ = 0.027, b₃ = −0.007) are economically zero under OLS, but the forward-NPV real-lending-rate term α₁ = −126.7 (t = −3.57) is sharply negative — this is the channel through which 100bp of policy tightening reaches AU households despite their high (~70%) variable-rate mortgage exposure. **Third**, the business-investment PAC structure is *robustly rejected on AU data*: even with a full demand-factor regressor and a WACC user-cost term, R² ≈ 0.09, the accelerator b₃ is insignificant, and there is no valid χ root. The rejection survives re-estimation on the ex-mining (non-mining-market) GFCF series (R² = 0.18, same verdict), confirming it is not a mining-contamination or missing-data artefact. The block therefore carries the wp1044 Option-1 hybrid calibration; the full investigation is in Appendix G.

### 6.4 Phillips curves and wage formation

The CPI Phillips curve and the wage Phillips curve are estimated as single-equation OLS on the core sample.

#### Table 6.4: Phillips and wage-block single-equation OLS

| Block | Coefficients (estimate, t) | R² / N | Source |
|---|---|---|---|
| **CPI Phillips** (Eq 80) | λ_π = 0.2571 (2.76), κ_π = −0.0150 (−0.27), α_pc = 0.0480 (0.71), β_pc,m = −0.0140 (−0.69), γ_oil = −0.0147 (−1.61) | R² = 0.08, N = 121 | `results_cpi_phillips.txt` |
| **Wage Phillips** (constrained) | λ_w = 0.0837, γ_w = 0.8663, κ_w = 0.5414 (sum = 0.95 binding) | R² = 0.32, N = 121 | `results_wage_phillips_constrained.txt` |
| | (live SA writeback: λ_w = 0.087, γ_w = 0.863, κ_w = 0.343 — `au_pac.mod`; see Appendix E1 §E1.6) | | |
| | (unconstrained: λ_w = 0.208, γ_w = 1.459, sum = 1.67 → BK-fails) | R² = 0.43 | |

The **CPI side reproduces the "AU flat Phillips" finding**: with N = 121 quarterly observations only the lag coefficient λ_π = 0.2571 is identified (t = 2.76); the output-gap (κ_π), VA-price (α_pc), import-price (β_pc,m) and oil (γ_oil) channels are all insignificant, and R² = 0.08. AU CPI inflation gaps are essentially noise around their lagged value at quarterly frequency — exactly the structure wp736 calibrated around. This single-equation identification is the standalone CPI Phillips; the slopes the *simulator* uses are the wave-L2 belief-VAR values written into the h-vectors (`lambda_pi = 0.2902`, `kappa_pi = 0.0374`), consistent with the same persistence-dominated reading.

The **wage side carries an over-indexation anomaly**. Unconstrained OLS gives γ_w = 1.459 (CPI passes through to wages at more than one-for-one), which closes a wage-price spiral that violates BK. The production calibration imposes the dynamic-stability constraint λ_w + γ_w ≤ 0.95 (non-negativity on all coefficients), solved as a quadratic program; the constraint binds at the sum, yielding γ_w = 0.8663 (near-full indexation) and a substantial, structurally identified Phillips slope κ_w = 0.5414 — far above the wp736 calibration centre of 0.05. The live model writes back the same constrained estimate re-run on the *seasonally-adjusted* unemployment rate (λ_w = 0.087, γ_w = 0.863, **κ_w = 0.343**; `au_pac.mod`), a negligible shift from the NSA-archive constrained values (the SA data audit is Appendix E1 §E1.6). This near-full CPI indexation is consistent with the large share of the AU wage bill anchored to Fair Work Commission CPI-indexed award decisions and their flow-on to enterprise bargaining.

### 6.5 The FR-BDF two-step price ECMs (new estimations)

The four price equations below are the headline new estimations relative to the prior single-sector draft. The earlier draft carried gap-model deflators in which the exchange rate entered only through the *stationary* gap `s_gap` — a contemporaneous flow OLS of import inflation on `s_gap` gave the perverse β = −8.59 (wrong sign, reverted), and the consumption-deflator ECM was inactive, so the model produced **FX → CPI ≈ 0**. The FR-BDF port replaces these with eight two-step Engle–Granger ECMs that error-correct toward FX-bearing price *levels* carried as random-walk accumulators off the gap manifold (`pcm_aud_level`, `e_level`, `p_oil_aud_level`), driven by shocks (`eps_pcm_f`, `eps_e_perm`) orthogonal to the monetary shock `eps_i`. This restores permanent exchange-rate pass-through, which a pure gap model cannot represent.

Four of the eight are AU-estimated two-step ECMs and are reported here (the energy P-B, government P-G, and the mechanical pieces are documented in §4 of the paper). For each, **Step 1** is the cointegrating level regression (Engle–Granger, HAC standard errors, ADF on the residual), and **Step 2** is the error-correction equation that delivers the *speed* and the *short-run* pass-through the model uses.

#### Table 6.5: The four AU-estimated FR-BDF two-step ECMs

| Block | Coefficient | Estimate | t-stat | Sample / T | Source |
|---|---|---|---|---|---|
| **Import price** (P-D) | b_ECM,pm (ECM speed) | −0.0255 | −2.27 | 1970Q2–2025Q4, T = 223 | `results_import_price_ecm.txt` |
| | b_sr,pm (SR FX pass-thru, Δlog TWI) | 0.5494 | −15.14 | | |
| | SR Δlog p_Q (SR VA-price pass-thru) | 0.5285 | 4.60 | | |
| | Step-1 β₀ (LR VA-price wt) | 0.4255 | 11.48 | | imposed β₀ = 0.44 |
| | Step-1 b_fx (LR FX pass-thru) | −0.9616 | −12.56 | | model uses (1−0.44) = 0.56 |
| | Step-1 EG-ADF on resid | −2.767 | (< −3.4 needed) | | |
| **Export price** (P-E) | b_ECM,px (ECM speed) | −0.0347 | −1.53 | 1982Q3–2025Q4, T = 174 | `results_export_price_ecm.txt` |
| | b_sr,px (SR commodity, Δlog pcom) | 0.5565 | 27.31 | | |
| | Step-1 w_va (VA weight) | 0.2521 | 5.02 | | w_px,va = 0.32 after renorm |
| | Step-1 w_com (commodity-in-AUD wt) | 0.5163 | 12.73 | | |
| | Step-1 EG-ADF on resid | −1.841 | (< −3.4 needed) | | |
| **VA-price ↔ RER** (P-F) | θ_rer (backward-ECM speed) | 0.0067 | 5.04 | 1970Q2–2025Q4, T = 223 | `results_va_price_rer_ecm.txt` |
| | Step-1 a (LR FX → VA price) | 2.3444 | 7.78 | | VA is domestic; speed is what is used |
| | Step-1 EG-ADF on resid | −1.496 | (< −3.4 needed) | | |
| **Consumption deflator** (P-A) | b_ECM,pc (ECM speed) | 0.0888 | 9.55 | 1980Q1–2025Q4, T = 184 | `results_consumption_deflator_ecm.txt` |
| | Step-1 a_vapq (VA-price wt) | 0.8575 | 59.68 | | ω_pc = 0.23 import wt imposed |
| | Step-1 a_m (free import wt) | 0.2038 | 4.61 | | AU 0.20 ≈ FR-BDF 0.23 |
| | Step-1 EG-ADF on resid | −1.542 | (< −3.4 needed) | | |

#### 6.5.1 Import price (P-D)

The cointegrating level is $\log p_M = c + \beta_0 \log p_Q + b_{fx}\log\text{TWI} + \text{resid}$, mapping to the FR-BDF target $p^*_M = \beta_0\,p_Q + (1-\beta_0)\,p_{cm}^{\text{aud}}$ with the foreign competitors' price approximated by a constant so that the exchange-rate level is carried by the TWI. The estimated long-run FX loading $b_{fx} = -0.9616$ (t = −12.56) is correctly signed (an AUD appreciation lowers the import price) and implies a long-run pass-through of 0.96; the VA-price weight is $\beta_0 = 0.4255$ (t = 11.48). The error-correction step delivers a significant correction speed $b_{\text{ECM},pm} = -0.0255$ (t = −2.27) and a short-run FX pass-through of 0.5494 (the coefficient on Δlog TWI, t = −15.14, entered into the model as $b_{sr,pm}$). The error-correction R² is 0.575. Because the 55-year residual fails the Engle–Granger cointegration test (ADF t = −2.767 vs the ≈ −3.4 threshold), the LR VA-price weight is set to the FR-BDF-conservative β₀ = 0.44 (import FX pass-through 0.56), while the AU-estimated ECM *speed* and *short-run* pass-through are retained.

#### 6.5.2 Export price (P-E)

The export deflator cointegrates on the VA-price level and the world commodity price in AUD: $\log p_X = c + w_{va}\log p_Q + w_{com}\log p_{com}^{\text{aud}}$. The commodity weight $w_{com} = 0.5163$ (t = 12.73) dominates the VA weight $w_{va} = 0.2521$ (t = 5.02), and the error-correction step gives a very strong short-run commodity pass-through $b_{sr,px} = 0.5565$ (t = 27.31, SR R² = 0.90) — confirming AU's commodity-cycle export-pricing structure. The correction speed $b_{\text{ECM},px} = -0.0347$ is correctly signed but only borderline significant (t = −1.53), and the residual is non-cointegrated by the EG test (ADF t = −1.841); the model uses the AU short-run pass-through with the LR commodity/VA weights renormalised to the FR-BDF-anchored (0.68, 0.32).

#### 6.5.3 VA-price ↔ real exchange rate (P-F)

This block implements the FR-BDF closure that the real exchange-rate level pins the domestic value-added price level in the long run. The cointegrating regression $\log p_Q = c + a\,p_{cm}^{\text{aud}}$ gives a large $a = 2.3444$ (t = 7.78), but the residual is non-cointegrated (ADF t = −1.496) and the level slope is contaminated by the long domestic-vs-foreign price trend; what the model uses is the backward error-correction *speed* $\theta_{rer} = 0.0067$ (t = 5.04, SR R² = 0.36), which enters the non-mining VA-price equation as $+\theta_{rer}\,(p_{cm}^{\text{aud}}(-1) - p_{Q,nm}(-1))$. Because this term bypasses the belief VAR, it triggers no h-vector regeneration. The estimated speed is small and significant, consistent with the VA price being predominantly domestic.

#### 6.5.4 Consumption deflator (P-A)

The diagnostic free cointegration $\log p_C = c + a_{vapq}\log p_Q + a_m\log p_M$ gives a VA-price weight $a_{vapq} = 0.8575$ (t = 59.68) and a free import weight $a_m = 0.2038$ (t = 4.61) — the latter validating the model-imposed import share ω_pc = 0.23 (FR-BDF Eq 79; AU 0.20 ≈ FR-BDF 0.23). The error-correction step toward the model target $p_C^* = (1-\omega_{pc})\,p_Q + \omega_{pc}\,p_M$ delivers a strongly significant, correctly signed speed $b_{\text{ECM},pc} = 0.0888$ (t = 9.55, SR R² = 0.76), which **activates the consumption-deflator ECM that was dead in the prior draft** (it had carried the wp1044 0.07 with the channel switched off). The residual is again non-cointegrated by the strict EG test (ADF t = −1.542).

#### 6.5.5 A note on the borderline cointegration tests

All four Step-1 Engle–Granger ADF statistics (−1.5 to −2.8) sit above the ≈ −3.4 cointegration threshold. This is the honest consequence of estimating long-run price relationships over a ~55-year sample dominated by a common foreign-price trend that AU data cannot statistically separate from the cointegrating weights. The methodological position adopted is explicit: the ECM **speeds** and **short-run pass-throughs** are AU-estimated and (except the borderline export speed) strongly significant, and are written back verbatim; the **long-run cointegrating weights** are FR-BDF-anchored where the data cannot identify them. This is a documented limitation, not a silent imposition.

#### 6.5.6 Permanent exchange-rate pass-through (model deliverable)

The payoff of the two-step port is a quantity the prior gap model could not produce: **permanent** exchange-rate pass-through. Under a +1-standard-deviation permanent depreciation (`eps_e_perm`, a random-walk move in `e_level`, normalised to 1.00001 at Q200), the price-level responses at Q200 give the following pass-through coefficients (`permanent_fx_irf_report.txt`):

#### Table 6.6: Permanent FX pass-through at Q200

| Price level | @Q40 | @Q200 | Pass-through @Q200 |
|---|---|---|---|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | **0.571** |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | **0.805** |
| Export `p_X_level` | +0.6627 | +0.6880 | **0.688** |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | **0.025** |
| Consumer `p_C_level` | +0.1647 | +0.1509 | **0.151** |

The shock is **real-neutral**: `ln_Q`, `s_gap`, and `yhat_au` all return to ≈ 0 at Q200 (only nominal levels move permanently). The economically interesting asymmetry is that *border* ERPT is fast and near-complete (import 0.57, energy 0.81, export 0.69) while *consumer* ERPT is genuinely low (0.15, via the ω_pc = 0.23 import weight in `pi_c`) and pass-through to domestic value added is small (0.025). This is the documented Australian fact — low consumer-price FX pass-through despite high border pass-through — now carried correctly by the model rather than collapsing to zero everywhere.

### 6.6 Trade quantities

Both trade-volume blocks share the FR-BDF one-step error-correction structure, in which the level is a running sum of growth, growth error-corrects to the gap, and the gap is equilibrium minus level. Substituting the identities collapses each block to a second-order difference equation in the level whose complex roots have modulus $\sqrt{b_1}$, where $b_1$ is the growth-persistence coefficient. A high $b_1$ therefore places the trade-ECM root near the unit circle and produces a barely-damped general-equilibrium cycle.

The production estimates use the **Seasonally Adjusted** ABS 5206 volume columns:

#### Table 6.7: Trade-quantity ECM (Seasonally Adjusted)

| Coefficient | Estimate | t | √b₁ | Source |
|---|---|---|---|---|
| b₀,x (export ECM speed) | 0.3632 | −4.38 | — | `results_exports.txt` |
| b₁,x (export Δ-persistence) | 0.0923 | 0.97 | 0.30 | |
| b₀,m_ne (non-energy import ECM speed) | 0.3090 | −4.56 | — | `results_imports.txt` |
| b₁,m_ne (import Δ-persistence) | 0.1845 | 1.87 | 0.43 | |

The low growth-persistence ($b_{1,x} = 0.09$, $b_{1,m\_ne} = 0.18$) places the trade-ECM roots well inside the unit circle, so the model's monetary IRFs are clean hump shapes with no oscillation. This resolves a long methodological detour in which earlier drafts read the ABS *Trend* (Henderson-smoothed) volume columns by hardcoded index, mechanically inducing $b_1 \approx 0.74$–0.87 and an 11-quarter IRF oscillation that was successively mis-diagnosed as a PAC-block artefact and a genuine high-persistence fact before being traced to the data-selection error. The full history — including the analytic $\sqrt{b_1}$ derivation and the eigenvalue tests that proved the mode invariant to every PAC lever — is in Appendix E1 §E1.6. The well-identified SA error-correction speeds ($b_{0,x} = 0.36$, $b_{0,m\_ne} = 0.31$) are stronger than the old Trend-data estimates and contribute to the headline monetary trough.

The long-run trade elasticities (β_x, γ_x, β_m, γ_m) are not separately identified on AU data — the relevant OLS estimates were insignificant or excessively large and were reverted to the wp1044 reference (Appendix E1 §E1.2).

### 6.7 Mining supply block (industry split)

The mining sector is a thin, no-PAC, **rate-insensitive** supply core, estimated on the 1982Q3–2025Q4 common sample.

#### Table 6.8: Mining supply block

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| ρ_qm (utilisation-gap AR) | 0.6274 | 10.52 | | `results_mining_supply.txt` |
| ψ_qm (utilisation ← commodity gap) | 0.0199 | 0.94 | insig.; verbatim (mining ≈ capacity) | |
| b₀,ibm (mining-inv ECM speed) | 0.1408 | −2.94 / −2.24 | re-est. model form (= −a₃) | `results_mining_investment_ecm.txt` |
| θ_ibm (inv loading on commodity gap) | 0.9444 | (b₀·θ = 0.133) | | |
| σ_ibm (rate sensitivity) | **0.0** | (t = 0.92, wrong sign) | DROPPED — mining capex rate-insensitive | |
| κ_qk,m (mining capital elasticity) | **0.51** | (k_K = 0.514, t = 18.6 levels) | was 1.0; decreasing returns the PEER-A way | `results_mining_capital_elasticity.txt` |
| δ_k,m (mining depreciation) | 0.0154 | PIM ≈ 6%/yr | | |

The supply chain runs: a commodity/terms-of-trade gap `pcom_gap` (AR ≈ 0.92) → a mining-investment ECM (speed b₀,ibm = 0.141; the rate-sensitivity term σ_ibm is dropped because OLS returns it wrong-signed and insignificant, t = 0.92, so AU mining capex is rate-insensitive) → mining capital by perpetual inventory (δ_k,m = 0.0154/q) → a capacity ratchet $\Delta\log y^*_m = \kappa_{qk,m}(\Delta\log k_m(-4) + \Delta\log\text{tfp})$ → mining potential `ln_QN_m`. The utilisation gap is $q_{m,\text{gap}} = 0.6274\,q_{m,\text{gap}}(-1) + 0.0199\,\text{pcom\_gap} + \varepsilon_{q,m}$ (ψ_qm insignificant, written back verbatim under the OLS-over-calibration rule).

The capital elasticity $\kappa_{qk,m} = 0.51$ implements decreasing returns the PEER-A way (CES capital share with capital-augmenting TFP), reduced from the prior 1.0 (the direct levels estimate is k_K = 0.514, t = 18.6). The mining deflator is a world-price-taker ($\pi_{Q,m} = \Delta\log\text{pcom}$). The four-way potential-output partition reconciles to the aggregate identity `ln_QN_recon ≡ ln_QN` to ~1e-13.

### 6.8 Commodity-currency, terms-of-trade, fiscal, and financial blocks

The remaining structural blocks are AU single-equation OLS estimates written back verbatim.

#### Table 6.9: Commodity-currency, ToT/fiscal, CES, and financial blocks

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| β_s,tot (RER ← world commodity) | 0.0624 | 3.10 | on `pcom_gap`; world US$ price | `results_rer_commodity.txt` |
| λ_toti (ToT income → consumption) | **0.0** | −0.50 (matched form) | household ToT channel **dead** in AU | `results_tot_fiscal_channels.txt` |
| σ_nm (non-mining CES, DFD-deflated) | **0.545** | 12.88 | was 0.118 (GDP-IPD artefact); → γ_ulc,nm = 0.354, γ_uck,nm = 0.191 | `results_ces_nm_deflator_retest.txt` |
| ρ_tp (term-premium AR) | 0.8807 | 22.0 | was 0.98 cal. | `results_financial.txt` |
| ρ_lh (mortgage-rate smoothing) | 0.9133 | 34.9 | was 0.97 cal. | |
| ρ_DSR / α_DSR | 0.8639 / −0.1006 | 21.0 / −0.4 | DSR block exists; credit channel weak/insig. | `results_credit_dsr.txt` |
| ρ_LB / ρ_BBB (spread AR) | 0.7997 / 0.7611 | 11.4 / 10.2 | | `results_nfc_accelerator.txt` |
| κ_lev,LB / κ_lev,BBB (leverage accel.) | 0.0115 / 0.0191 | 3.2 / 3.0 | leverage-based accelerator | `results_nfc_leverage.txt` |
| ρ_lev / α_lev,y | 0.9340 / 0.4971 | 31.1 / 2.1 | | |
| λ_q_us (foreign demand AR) | 0.8057 | (resid sd 1.11) | | `results_foreign_block.txt` |
| λ_pi_us (foreign infl. AR) | 0.6529 | (resid sd 0.26) | | |

Two estimates are load-bearing for the open-economy behaviour of the model. **First**, the commodity-currency elasticity β_s,tot = 0.0624 (t = 3.10): a positive world-commodity gap appreciates the real AUD (entered as `s_gap −= β_s,tot · pcom_gap`, since model `s_gap` up = depreciation). **Second**, and more consequentially, the **household terms-of-trade income channel is dead** on AU data — the matched-form coefficient λ_toti = −0.0053 (t = −0.50) rounds to zero, so a commodity windfall does *not* flow to consumption through a resource-owner income channel. This is the honest AU estimate (the prior gap coefficient 0.00957 was a mis-specified phantom inflating the commodity IRF), and it is the principal structural reason the model's commodity-boom response is muted relative to representative-agent AU DSGEs that assume a domestic resource owner; a reviewer-facing discussion is in §6 of the paper and the open-issues note below.

The non-mining CES substitution elasticity is σ_nm = 0.545 (t = 12.88) once the value-added is deflated by the *Domestic Final Demand* deflator rather than the aggregate GDP-IPD — the earlier σ_nm = 0.118 was a deflator artefact, because the aggregate IPD injects mining export prices into the non-mining price index. The corrected σ_nm gives γ_ulc,nm = 0.3543 and γ_uck,nm = 0.1908. On the financial side, the term-premium and mortgage-rate persistences are now AU-identified (ρ_tp = 0.88, ρ_lh = 0.91, both replacing near-unit-root calibrations); the NFC corporate-spread block is re-specified as a *leverage* accelerator (κ_lev = 0.011–0.019, t ≈ 3), because the AU output-gap spread relation is wrong-signed; and the household DSR credit channel exists and is AU-estimated but is empirically weak (α_DSR insignificant).

### 6.9 Pseudo-out-of-sample forecast evaluation

Over the last 24 one-step transitions (~2018Q1–2023Q4), with coefficients held fixed, each observable's 1-step RMSE is compared against three naive benchmarks — random walk (RW), recursively re-fit AR(1), and the unconditional mean (= 0 in gap form) — and, for the two observables whose model equation is a clean predetermined autoregression (CPI Phillips `pi_au` and the IS-curve gap `yhat_au`), the model's fixed-coefficient structural 1-step forecast. The evaluation is the reproducible 1-step recursive driver `forecast_eval.m` (the original multi-horizon Kalman-smoother exercise was lost with the retired MCMC pipeline; see Appendix E1 §E1.1).

#### Table 6.10: Reproducible 1-step recursive RMSE (24 origins, ~2018Q1–2023Q4)

| Observable | RW | AR(1) | mean = 0 | MODEL |
|---|---|---|---|---|
| pi_au (CPI) | 0.919 | 0.784 | 0.805 | **0.745** |
| pi_w (wages) | 2.958 | 2.286 | 2.120 | — |
| yhat_au (gap) | 1.944 | 1.720 | 2.016 | **1.802** |
| dln_c | 5.885 | 5.703 | 3.821 | — |
| dln_ib | 2.625 | 2.162 | 2.179 | — |
| i_au | 0.027 | 0.027 | 0.190 | — |
| i_10y | 0.096 | 0.097 | 0.709 | — |
| yhat_us | 2.367 | 2.322 | 2.201 | — |
| pi_us | 0.459 | 0.472 | 0.672 | — |

The headline is positive: the AU-estimated **CPI Phillips beats all three naive benchmarks at h = 1** (MODEL 0.745 < AR(1) 0.784 < mean 0.805 < RW 0.919) — so despite its flat *in-sample* R² (§6.4), the equation carries genuine, if modest, out-of-sample inflation-forecasting skill. The **IS curve** (`yhat_au`, 1.802) likewise beats the random walk and the unconditional mean and roughly matches a recursive AR(1). As expected, the highly persistent rates (`i_au`, `i_10y`) are best forecast by the random walk, and the noisy growth observables are best forecast by their unconditional mean — the window contains the 2020 COVID quarter (`dln_c` ≈ −16%), which no equation can forecast.

---

## Appendix E1: Methodology evolution (audit trail)

*This appendix records how the production calibration of §6 was reached. It is provenance, not current specification: where a number here differs from §6, §6 is authoritative. The trail runs in four arcs — (E1.1) the retired full-system Bayesian pipeline, (E1.2) the Phase L2 OLS audit, (E1.3–E1.5) the E-SAT-shadow architectural fixes and PAC policy-function regeneration, and (E1.6) the trade-block oscillation diagnosis and the ABS Trend/SA data error.*

### E1.1 The retired full-system Bayesian MCMC pipeline

Earlier versions of this paper used full-system Bayesian estimation (Metropolis–Hastings) as the authoritative calibration. Its driver `au_pac_bayesian.mod` was **removed in cleanup `7995ce7` and is not reproducible from the current tree**; the figures below are documented only for provenance.

The E-SAT core was estimated by Bayesian MCMC (50,000 draws, 2 chains), with a reported log marginal density (Modified Harmonic Mean) of −1095.38. A subsequent joint full-system estimation identified 19 PAC and wage-block parameters plus 9 shock standard deviations (csminwel mode search then 20,000 MH draws across two chains), reporting **Laplace LMD = −781.05** and **MHM = −781.39** (Brooks–Gelman PSRF passed for all 28 parameters). Three historical findings from that joint posterior: the wage Phillips slope identified cleanly negative (κ_w = −0.103 in the FR-BDF sign convention, i.e. a positive structural slope); CPI indexation γ_w = 0.354 was large and sharp; and the consumption rate channel b₂ᶜ = −0.328 was significantly negative.

The project then **pivoted to equation-by-equation OLS** (the wp1044 methodology) as the production calibration, deleting the MCMC pipeline. The motivating empirical finding from the switch is that the household direct interest-rate coefficients are near zero under OLS, whereas the Bayesian priors had pulled them toward economically significant values — the structural rate sensitivity instead loads onto the forward-NPV `pv_r_lh_gap` term (§6.3). The Cogley–Sbordone time-varying-anchor extension was tested at this stage and rejected (it worsened the Laplace LMD by 1.88 nats on AU data). The forecast-evaluation exercise (§6.9) was likewise reconstructed as a reproducible 1-step recursive driver after the multi-horizon Kalman-smoother version was lost with the pipeline; the reproduced `pi_au` and `yhat_au` h = 1 RMSEs (0.745, 1.802) cross-validate against the prior table's 0.782 and 1.819.

### E1.2 The Phase L2 OLS audit (2026-05-28)

A systematic OLS pass replaced remaining wp1044 (France) calibrations with AU point estimates wherever AU data existed (ABS 5206 IPD, RBA I02 commodity, RBA F11 TWI), under the *use-OLS-unless-Dynare-fails* convention. Of roughly 35 audited coefficients, ~25 were written back as AU point estimates and ~10 were reverted, for one of two reasons: (a) **Blanchard–Kahn failure** — the unconstrained wage Phillips γ_w = 1.59 > 1 closes a wage-price spiral (resolved by the dynamic-stability constraint, §6.4), and the long-run trade elasticities had insignificant or wrong-signed estimates whose magnitudes pushed eigenvalues outside the unit circle; (b) **wrong estimator** — the spread/UIP parameters require GMM on a forward recursion, not single-equation OLS. The audit also produced the perverse import-deflator flow coefficient β = −8.59 on `s_gap` (reverted), which motivated the eventual FR-BDF two-step ECM port (§6.5). Two orphan calibrations not part of any wp1044 specification (`b_di_c = −0.701`, `b_ph_ih = 0.0099`) were zeroed.

### E1.3 Architectural fix: E-SAT shadow → structural identities (2026-05-28)

A review found three simulator state variables (`yhat_au`, `pi_au`, `u_gap`) defined by E-SAT-style reduced-form equations rather than the FR-BDF structural identities. Per wp736 §§2.3, 4.3, the E-SAT IS/Phillips/Okun equations are the *forecasting* tools agents use, not the *defining* equations for the simulator's states. The fix replaced them with structural identities: `yhat_au` as the accumulation of demand-identity growth; `pi_au` as a structural deflator aggregator over food/energy/core; and `u_gap = −ln_n_level`. This enlarged real-activity transmission (the parallel E-SAT dampening channel was removed) and let the wage Phillips slope κ_w transmit on realistic horizons. The single-equation OLS estimates of §6.3–6.4 are unaffected because they regress on the *observed* output gap (`au_ygap`), not the simulator's internal `yhat_au`.

### E1.4 PAC policy-function regeneration (2026-05-28)

The five `h_pac_*` policy-function blocks were regenerated by re-running Dynare's `pac.print()` against the post-L2 calibration, with five auxiliary `.mod` files reconstructed under `dynare/aux/`. Agents are pure VAR-based: they believe the E-SAT reduced form (with the L2 OLS coefficients) while the simulator runs the structural identities of §E1.3. Under the industry split (commits `b22a479` redesign, `50de58d` Phase-4 regen) the three aggregate factor-demand PAC blocks were further retired into sector composites and the belief VARs rewritten to carry `yhat_nm + q_m_gap`; the h-vectors were regenerated and written back. The lesson recorded for the split was *additive narrowing*: when a sector narrowing breaks BK, subtract the mining-specific demand off the stable aggregate rather than renormalising by share (the ×1/share amplifies feedback and no stabiliser fixes it without gutting the IRF).

### E1.5 The PAC-oscillation false trail (2026-05-29 → 30)

An IRF oscillation (~11Q) was first (incorrectly) attributed to PAC-block ↔ demand-identity feedback, and a mixed wp1044/L2 hybrid was applied to the housing-inv and employment `b0`/`b1` to shrink the policy-function loadings. Direct eigenvalue testing then showed the dominant mode is invariant to every PAC lever (b₃ accelerators, b₀ speeds, policy inertia) and moves *only* with the trade growth-persistence `b1_x`. The hybrid was reverted; all five PAC blocks carry their L2 OLS `b0`/`b1`. The true source is in §E1.6.

### E1.6 The trade ECM: Trend-vs-SA data error (2026-05-30) — resolves §6.6

The trade-volume block collapses to a second-order difference equation in the level with complex roots of modulus $\sqrt{b_1}$. Eigenvalue decomposition of the state-transition matrix confirmed the dominant ~11Q mode loads almost entirely on the trade-level states (with `yhat_au` participation only 0.149), and is invariant to every PAC lever but moves only with `b1_x`:

| Experiment | Dominant mode after |
|---|---|
| b₃,ib = 0 (BI accelerator off) | 0.9314 — unchanged |
| all b₃ = 0 (no contemporaneous demand loop) | 0.9314 — unchanged |
| λ_i = 0.50 (less policy inertia) | 0.9329 — unchanged |
| all b₀ × 4 (faster PAC ECM) | 0.9316 — unchanged |
| b₁,x → 0.30 | **mode gone** (\|λ\| ≈ 0.55) |

A robustness check across seven specifications and five sub-samples found the high AU export persistence ($b_{1,x} \approx 0.78$) appeared "genuine," and a stability-constrained estimate ($b_{1,x} = b_{1,m\_ne} = 0.49$) was adopted as an interim fix. Pursuing the implied mining/non-mining export split then surfaced the **actual root cause**: the model's export and import volume series were the ABS *Trend* (Henderson-filter-smoothed) chain-volume columns, not Seasonally Adjusted. A Trend series is a centred moving average; its mechanical AR(1) ≈ 0.74 is smoothing, not economic momentum. `prepare_trade_price_data.m` had hardcoded the Trend column indices. Re-estimated on the **Seasonally Adjusted** columns, $b_{1,x} = 0.092$ and $b_{1,m\_ne} = 0.185$ (Table 6.7), so $\sqrt{b_1} = 0.30$/0.43 places the roots well inside the unit circle and the oscillation vanishes with no constraint. A follow-up full-model SA audit found one further instance of the same class (`prepare_supply_data.m` read the Original unemployment column via a position heuristic; corrected to read the Series-Type metadata row), with negligible impact (the constrained wage Phillips slope moved κ_w: 0.359 → 0.343). The durable lesson: when reading ABS time-series spreadsheets by hardcoded column index, always verify against the "Series Type" metadata row — Original / Seasonally Adjusted / Trend blocks sit in different columns and silently mis-selecting Trend injects spurious persistence.

### E1.7 Provenance (git, on `main`)

- **P3.6 industry split** — `00aa810` (merge), `b22a479` (redesign / additive narrowing), `50de58d` (Phase-4 h-regen): endo 238 → 226.
- **P3.7 audit** — `9561881`…`94496d0`: 12 issues fixed (commodity-sign, mining-import double-count, ex-mining inv, stock/flow, clone targets, mining-ECM re-estimation, σ_nm deflator, …) plus the structural-lever tests (rate-sensitive mining inv and resource-export RER rejected; decreasing returns done the PEER-A way) and the commodity-currency channel.
- **FR-BDF pricing port** — `b44c418` (P-C) … `b5ad392` (merge): FX-bearing price-level infrastructure, the eight two-step ECMs, and permanent pass-through: endo → 220, shocks → 61.
