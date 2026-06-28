# AUSPAC Working-Paper Redraft — CHANGE MANIFEST (authoritative)

> Single reference doc for the working-paper redraft. Every number below was regenerated from the
> live `dynare/au_pac.mod` on **2026-06-03** (Dynare 7.0-arm64 / MATLAB R2026a), or harvested verbatim
> from the committed `data/pac_blocks/results_*.txt`. The **paper is still single-sector** and predates
> both the P3.6 industry split and the FR-BDF pricing port — this manifest is the delta to apply.
>
> Repo state when generated: `main` @ `b5ad392` (FR-BDF pricing port merged), local-only (~60 commits
> ahead of `origin`, not pushed). Source model: `/Users/davidstephan/Documents/AUSPAC/dynare/au_pac.mod`.

---

## 1. EXACT MODEL DIMENSIONS (pinned from a clean compile)

> **★ PHASE 0 RE-PIN (2026-06-06, paper-revision plan).** The 2026-06-03 numbers below are SUPERSEDED.
> The current model (post dwellings quasi-industry + non-market employment leg + NEMIN accelerator) was
> compiled fresh under Dynare 7.0 / MATLAB R2026a (`M_.endo_nbr` / `M_.exo_nbr` / `M_.param_nbr`):
>
> | Dimension | **Current (2026-06-06)** | was (2026-06-03) | Source |
> |---|---|---|---|
> | **Endogenous** (`M_.endo_nbr`) | **250** | 220 | live compile |
> | **Exogenous shocks** (`M_.exo_nbr`) | **64** | 61 | live compile |
> | **Parameters** (`M_.param_nbr`) | **472** | 447 | live compile |
> | Auxiliary vars (`M_.aux_vars`) | 18 | — | live compile |
>
> **Blanchard-Kahn (live):** Decision rule SOLVED → **BK SATISFIED**; `oo_.dr.edim = 5`;
> `n_exp(>1+1e-6) = 5`; **max|eig| = 1.08730**; `max|steady_state| = 0.000e+00`.
>
> **Belief VAR (h_pac) — VERIFIED SELF-CONSISTENT.** All 5 live PAC belief vectors were re-generated via
> `pac.print` on the current `aux/aux_{consumption,housing_inv,pQ_nm,business_inv_nm,employment_nm}.mod`
> and diffed against the committed `h_pac_*` literals: **bit-identical, max|diff| = 0.00e+00 each**. The
> chi/PV operator is machine-precision faithful (`verify_pac_chi_pv.m`, op-vs-geomsum ~1e-15, convergent).
> The prior "h_pac stale after the SA fix" concern is CLOSED — h_pac depends only on the belief-VAR
> companion + discount, not the ECM speeds, and the dwellings/non-market/NEMIN additions are backward
> leaves outside the belief VAR. (Note: `verify_pac_chi_pv.m`'s hardcoded "employment chi 0.21 vs 0.40"
> verdict paragraph is STALE — the live table shows employment chi = 0.3679, reproduced 0.3680.)
>
> §2's IRF numbers below are NOT yet re-pinned — that is Part B of the revision plan (regenerate all
> standard IRFs under the VAR-based baseline). The dims / BK / belief-VAR above ARE current.

The 2026-06-03 figures (now superseded — kept for the change trail):

| Dimension | Count | Source |
|---|---|---|
| **Endogenous variables** (`var`) | **220** | `au_pac.mod:4-224` |
| **Exogenous shocks** (`varexo`) | **61** | `au_pac.mod:1270-1330` |
| **Parameters** (`parameters`) | **447** | `au_pac.mod:228-675` |
| Equations solved (after aux) | 238 | Dynare: 220 declared + 15 `diff` aux + 3 lag(≥2) aux |

**Blanchard-Kahn / steady state (2026-06-03):** Decision rule SOLVED → **BK SATISFIED**; explosive
eigenvalues `n_exp = 5` (`oo_.dr.edim = 5`); **max|eig| = 1.08726**; `max|steady_state| = 0.000e+00`
(pure gap/deviation model). Long-run money-neutral (`lambda_hyst = 0`).

> NB the prior paper cites **180 endo / 53 shocks** and a single-sector **−0.144%** monetary trough.
> Both are STALE. Progression: endo 180→226→220 (2026-06-03)→**250** (2026-06-06); shocks
> 53→59→61→**64**; params →**472**. The P3.6 retirement of the 3 aggregate factor-demand PAC blocks
> net-reduced endo from the 226 peak; dwellings + the non-market employment leg (`ln_Q_nmk`, `dln_Q_nmk`,
> `ln_N_nmk` + carve-out) + NEMIN then took it to 250.

---

## 2. AUTHORITATIVE IRFs (regenerated from the live model)

> **★ dl-MIGRATION RE-PIN (2026-06-06).** The §2.1/§2.2 numbers below are SUPERSEDED by the dl-migration
> (imports/exports/housing unit-elasticity targets + Phase-4 investment-reconcile/employment/consumption
> structural targets). Regenerated fresh from the live `au_pac.mod` (`regen_all_artifacts.m` →
> `paper_irf_peaks.txt`; `extract_irf_numbers.m` → `irf_numbers_for_paper.txt`):
>
> | 100bp monetary `eps_i` (×2.26) | **current (2026-06-06)** | was (this table) |
> |---|---|---|
> | **ln_Q** trough | **−0.0601% @Q15** | −0.1148% @Q10 |
> | **yhat_au** trough | **−0.0370% @Q13** | −0.0791% @Q10 |
> | dln_c trough | −0.0406% @Q1 | — |
> | dln_ib trough | −0.0392% @Q9 | −0.0524% |
> | dln_ih trough | −0.0743% @Q5 | — |
> | pi_au trough | −0.0238% @Q8 | −0.0242% |
> | pi_c trough | −0.0299% @Q8 | −0.0304% |
> | s_gap trough | −0.9941% @Q8 | −0.9896% |
> | i_10y peak | +0.1046% @Q1 | — |
>
> The monetary real-activity response is now **shallower** (yhat_au trough −0.037% vs the pre-migration
> −0.079%): the dl structural targets (unit trade elasticities; ECB-Base consumption tracking permanent
> income − real user cost with current-income/u_gap proxies dropped; trend-labour-FOC employment) are
> firmer attractors that damp the transient. CPI (−0.024%) and long-run neutrality (all levels → ≈0 @Q200)
> are preserved. BK `edim=5`/`max|eig|=1.08708`. The §2.1/§2.2 tables below are the pre-migration record.

### 2.1 Headline monetary + Q200 neutrality (`validate_wave1.m` → `validate_wave1_report.txt`)

100bp `eps_i` tightening (scaled `0.25/σ_eps_i`, IRF horizon H=200):

| var | Q40-window peak | qtr | Q40 level | **Q200 level (neutrality)** |
|---|---|---|---|---|
| **ln_Q** | **−0.11484%** | **Q10** | +0.03992 | **+0.00118 ≈ 0** |
| yhat_au | −0.07905% | Q10 | +0.03503 | +0.00001 |
| ln_N | −0.16243% | Q12 | +0.04525 | +0.00001 |
| ln_IB | −0.46025% | Q14 | +0.21853 | +0.00009 |
| ln_IH | −0.20124% | Q10 | −0.03338 | −0.00005 |
| pi_au | −0.02422% | Q8 | +0.00125 | −0.00000 |
| pi_w | −0.03710% | Q8 | +0.00226 | −0.00000 |
| i_10y | +0.10439% | Q1 | +0.02043 | +0.00002 |
| s_gap | −0.98965% | Q8 | −0.31158 | −0.00037 |

**Headline result: 100bp monetary tightening → ln_Q trough −0.115% @Q10; CPI `pi_au` −0.024%; full
long-run neutrality (all levels revert to ≈0 @Q200).** The CPI response is now −0.024% (was a broken
−0.003% before the FR-BDF port restored consumer-level FX pass-through).

### 2.2 Per-shock IRF peaks (`regen_all_artifacts.m` → `paper_irf_peaks.txt`)

Policy-relevant shock sizes. Each cell = peak %-deviation @ quarter, within Q1–Q40.

| Shock (scale) | ln_Q | yhat_au | pi_au | dln_ib | s_gap | piQ | pi_c |
|---|---|---|---|---|---|---|---|
| **100bp monetary** (×2.26) | −0.1148 @Q10 | −0.0791 | −0.0242 | −0.0524 | −0.9896 | +0.0142 | −0.0304 |
| **1pp foreign demand** (×0.90) | +0.1361 @Q4 | +0.0968 | +0.0087 | +0.0870 | −0.1361 | +0.0132 | −0.0046 |
| **10% commodity** (×3.33) | +0.1413 @Q40 | +0.0768 @Q3 | +0.7995 @Q1 | +0.3710 | −2.8836 @Q8 | +1.2997 | −0.1453 |
| **1pp cost-push** (`eps_pQ_nm`, ×1.43) | −0.0370 @Q12 | −0.0261 | +0.0777 | +0.0257 | +0.0248 | +0.6875 | +0.1190 |
| **1pp govt** (×3.33) | +1.1874 @Q11 | +0.8021 | −0.0071 | +0.4810 | −0.1844 | −0.0055 | −0.0086 |
| **100bp term premium** (×5.00) | −0.1009 @Q8 | −0.0696 | +0.0038 | −0.0465 | +0.0092 | +0.0336 | +0.0056 |

**Commodity row is now coherent and the RIGHT sign** (cf. §4): a 10% commodity-price boom is
mildly expansionary (`ln_Q` slowly to +0.14% @Q40), strongly inflationary on impact (`pi_au` +0.80%,
`piQ` +1.30%), with the AUD appreciating (`s_gap` −2.88% @Q8). Compare to the PRE-AUDIT paper-era
value of **ln_Q −0.441% @Q13** (commodity boom contracted GDP — the #1 bug).

### 2.3 Permanent exchange-rate pass-through (`permanent_fx_irf.m` → `permanent_fx_irf_report.txt`)

NEW. +1-std permanent depreciation via `eps_e_perm` (random-walk `e_level`, normaliser @Q200 = 1.00001).
Pass-through = price-level @Q200 ÷ permanent FX move. This is the FR-BDF-port deliverable the gap model
previously lacked.

| Price LEVEL | @Q40 | @Q200 | **pass-through @Q200** |
|---|---|---|---|
| Import (non-energy) `p_M_ne_level` | +0.6107 | +0.5713 | **0.571** |
| Energy import `p_M_e_level` | +0.8049 | +0.8051 | **0.805** |
| Export `p_X_level` | +0.6627 | +0.6880 | **0.688** |
| VA price (non-mining) `pQ_level_nm` | +0.0275 | +0.0253 | **0.025** |
| Consumer `p_C_level` | +0.1647 | +0.1509 | **0.151** |

**Real-neutrality confirmed:** under the permanent FX shock `ln_Q @Q200 = +0.00001`,
`s_gap @Q200 = +0.00001`, `yhat_au @Q200 = +0.00000` (the real economy is untouched; only nominal
levels move permanently). This is the KEY refinement to the §0.P3.7 "FX→CPI ≈ 0" finding: AU border
ERPT is fast/near-complete (import 0.57, energy 0.81, export 0.69), and pass-through is low ONLY at
the **consumer** level (0.15, via the `omega_pc=0.23` import weight in `pi_c`) and on **domestic VA**
(0.025).

---

## 3. ESTIMATION COEFFICIENT TABLE (all committed `data/pac_blocks/results_*.txt`)

### 3.1 The FOUR new FR-BDF two-step ECMs (the headline new estimations)

| Block | Coefficient | Estimate | t-stat | Sample / N | Source `.txt` |
|---|---|---|---|---|---|
| **Import price** (P-D) | `b_ECM_pm_ne` (ECM speed) | −0.0255 | −2.27 | 1970Q2–2025Q4, T=223 | `results_import_price_ecm.txt` |
| | `b_sr_pm` (SR FX pass-thru, Δlog TWI) | 0.5494 | −15.14 | | |
| | Step-1 `beta0` (LR VA-price wt) | 0.4255 | 11.48 | | imposed `beta0_pm=0.44` |
| | Step-1 `b_fx` (LR FX pass-thru) | −0.9616 | −12.56 | | model uses conservative (1−0.44)=0.56 |
| | EG-ADF on resid | −2.767 | (borderline; <−3.4 needed) | | |
| **Export price** (P-E) | `b_ECM_px` (ECM speed) | −0.0347 | −1.53 | 1982Q3–2025Q4, T=174 | `results_export_price_ecm.txt` |
| | `b_sr_px` (SR commodity+FX, Δpcom) | 0.5565 | 27.31 | | |
| | Step-1 `w_va` (VA weight) | 0.2521 | 5.02 | | `w_px_va=0.32` after renorm |
| | Step-1 `w_com` (commodity-in-AUD wt) | 0.5163 | 12.73 | | |
| | EG-ADF on resid | −1.841 | (borderline) | | |
| **VA-price↔RER** (P-F) | `theta_rer` (backward-ECM speed) | 0.0067 | 5.04 | 1970Q2–2025Q4, T=223 | `results_va_price_rer_ecm.txt` |
| | Step-1 `a` (LR FX→VA price) | 2.3444 | 7.78 | | (large; VA is domestic — speed is what's used) |
| **Consumption deflator** (P-A) | `b_ECM_pc` (ECM speed) | 0.0888 | 9.55 | 1980Q1–2025Q4, T=184 | `results_consumption_deflator_ecm.txt` |
| | Step-1 `a_vapq` (VA-price wt) | 0.8575 | 59.68 | | `omega_pc=0.23` import wt validated |
| | Step-1 `a_m` (import wt) | 0.2038 | 4.61 | | (AU 0.20 ≈ FR-BDF 0.23) |

All four ECM *speeds* and *short-run* pass-throughs are AU-estimated and (except the borderline export
speed) strongly significant; the *LR cointegrating weights* are FR-BDF-anchored where the ~55-yr foreign-
price trend leaves EG-ADFs borderline (−1.5 to −2.8 vs the −3.4 threshold).

### 3.2 Core PAC blocks (factor demand / households)

| Block | Coeffs (estimate, t) | χ / R² / N | wp1044 / verdict | Source |
|---|---|---|---|---|
| **VA price** (Eq 16) | b0=0.2581 (4.55), b1=0.3039 (3.30), b2=−0.076 (−0.71) | χ=0.174, ω=0.62, R²=0.41, N=108 | b0=0.05,b1=0.20 | `results_va_price.txt` |
| **Consumption** (Eq 35) | b0=0.2307 (2.98), b1=−0.1822 (−2.14), α1(PV rLH)=−126.7 (−3.57), βPAC=1.564 (2.33) | χ=0.010, R²=0.82, N=103 | b0=0.29,b1=0.17 | `results_consumption.txt` |
| **Employment** (Eq 30) | b0=0.4798 (12.84), b1=0.2506 (4.41), b2=−0.0048, b3=0.0201, b4=−0.0231 | χ=0.368, ω=0.34, R²=0.86, N=124 | b0=0.07,b1=0.44 | `results_employment.txt` |
| **Housing inv** (Eq 37) | b0=0.5996 (6.95), b1=0.3539 (2.69), b2=−0.072, b3(price-spread)=−2.75 (−0.60) | χ=0.329, R²=0.50, N=70 | b0=0.12,b1=0.18 | `results_housing_inv.txt` |
| **Business inv (agg)** (Eq 46) | b0=0.862 (2.03), b1=1.029, b2=0.922, b3=0.883 (0.63) | χ=0.592, R²=0.09, N=120 | **REJECTS PAC** → wp1044 calibration | `results_business_inv.txt` |
| **Business inv (non-mining)** | b0=1.640 (4.68), b1=0.860 (2.33), b2=0.580, b3=−0.826 (−0.57) | χ=0.592, R²=0.18, N=121 | **also REJECTS** → wp1044 (validated on ex-mining series) | `results_business_inv_nm.txt` |

### 3.3 Phillips curves & deflators (single-equation OLS)

| Block | Coeffs (estimate, t) | R² / N | Source |
|---|---|---|---|
| **CPI Phillips** (Eq 80) | λ_pi=0.2571 (2.76), κ_pi=−0.0150 (−0.27), α_pc=0.0480 (0.71), β_pc_m=−0.0140 (−0.69), γ_oil=−0.0147 (−1.61) | R²=0.08, N=121 | `results_cpi_phillips.txt` |
| **Wage Phillips** (constrained) | λ_w=0.0837, γ_w=0.8663, κ_w=0.5414 (sum=0.95 binding) | R²=0.32, N=121 | `results_wage_phillips_constrained.txt` |
| | (unconstrained: λ=0.208, γ=1.459 → BK-fails) | R²=0.43 | |

> NB: the model writes `pi_au` Phillips slopes from the wave-L2 regen (`b0_pQ`, `lambda_pi=0.2902`,
> `kappa_pi=0.0374`, `alpha_pc=0.0006`, `beta_pc_m=−0.0042` in the h-vectors) — the CPI-Phillips
> single-equation OLS above is the standalone identification (persistence dominates, output-gap/VA/
> import channels insignificant; the "AU flat Phillips" finding).

### 3.4 Mining supply block (industry split)

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| `rho_qm` (utilisation-gap AR) | 0.6274 | 10.52 | | `results_mining_supply.txt` |
| `psi_qm` (utilisation←commodity gap) | 0.0199 | 0.94 | insig; verbatim (mining ~ capacity) | |
| `b0_ibm` (mining-inv ECM speed) | 0.1408 | −2.94/−2.24 | re-est. model form (=−a3) | `results_mining_investment_ecm.txt` |
| `theta_ibm` (inv loading on comm. gap) | 0.9444 | (b0·θ=0.133) | | |
| `sigma_ibm` (rate sensitivity) | **0.0** | (t=0.92, wrong-sign) | DROPPED — mining capex rate-insensitive | |
| `b1_ibm` / `b3_ibm` (growth persist / Δpcom) | 0.0289 / 0.1207 | 0.43 / 1.44 | | |
| `kappa_qk_m` (mining capital elasticity) | **0.51** | (kK=0.514, t=18.6 levels) | was 1.0; L3 PEER-A route (CES cap-share + K-aug TFP) | `results_mining_capital_elasticity.txt` |
| `delta_k_m` (mining deprec.) | 0.0154 | PIM ~6%/yr | | |

### 3.5 Commodity-currency, terms-of-trade, fiscal, financial blocks

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| `beta_s_tot` (RER←world commodity) | **0.0624** | 3.10 | on `pcom_gap`; uses WORLD US$ price (not A$ index) | `results_rer_commodity.txt` |
| `lambda_toti` (ToT income→consumption) | **0.0** | −0.50 (matched form) | household ToT channel DEAD in AU | `results_tot_fiscal_channels.txt`, `results_coupling1_toti.txt` |
| `sigma_nm` (non-mining CES, DFD-deflated) | **0.545** | 12.88 | was 0.118 (GDP-IPD artifact); → γ_ulc_nm=0.3543, γ_uck_nm=0.1908 | `results_ces_nm_deflator_retest.txt` |
| `rho_tp` (term-premium AR) | 0.8807 | 22.0 | was 0.98 cal | `results_financial.txt` |
| `rho_lh` (mortgage-rate smoothing) | 0.9133 | 34.9 | was 0.97 cal | |
| `rho_DSR` / `alpha_DSR` | 0.8639 / −0.1006 | 21.0 / −0.4 | DSR block exists; credit channel weak/insig | `results_credit_dsr.txt` |
| `rho_LB_firms` / `rho_BBB` (spread AR) | 0.7997 / 0.7611 | 11.4 / 10.2 | | `results_nfc_accelerator.txt` |
| `kappa_lev_LB` / `kappa_lev_BBB` (lev accel.) | 0.0115 / 0.0191 | 3.2 / 3.0 | leverage-based accelerator (replaces output-gap spread) | `results_nfc_leverage.txt` |
| `rho_lev` / `alpha_lev_y` | 0.9340 / 0.4971 | 31.1 / 2.1 | | |
| `lambda_q_us` (foreign demand AR) | 0.8057 | (resid_sd 1.11) | | `results_foreign_block.txt` |
| `lambda_pi_us` (foreign infl AR) | 0.6529 | (resid_sd 0.26) | | |

### 3.6 Trade quantities (SA-fix; the b1 oscillation bug)

| Coefficient | Estimate | t | Notes | Source |
|---|---|---|---|---|
| `b0_x` (export ECM speed) | 0.3632 | −4.4 | SA data | `results_exports.txt` |
| `b1_x` (export AR) | 0.0923 | 0.97 | was 0.8673 on **Trend** data (spurious AR→oscillation) | |
| `b0_m_ne` (non-energy import ECM speed) | 0.3090 | −4.6 | SA data | `results_imports.txt` |
| `b1_m_ne` (import AR) | 0.1845 | 1.87 | was 0.7427 on Trend data | |

---

## 4. PER-SECTION STRUCTURAL DELTA MAP (what the redraft must change vs the current paper)

The current paper is **single-sector, 180/53 dims, −0.144% monetary trough**, and contains a self-
contradicting "split no longer required" line. It predates THREE major bodies of work, in order:
**(A) the P3.6 industry split, (B) the P3.7 audit + commodity-transmission diagnosis, (C) the FR-BDF
pricing port.** Section-by-section:

### §1 Model overview / dimensions
- **WAS:** single-sector; 180 endo / 53 shocks; "industry split not required".
- **NOW:** four-way GVA potential partition (mining 0.118 / non-mining-market 0.604 / non-market-public
  0.185 / dwellings 0.093). **220 endo / 61 shocks / 447 params; BK n_exp=5, max|eig|=1.08726.**
- Aggregate gap identity (`:1342`): `yhat_au = 0.118·q_m_gap + 0.882·yhat_nm` (nmk/dw gaps = `yhat_nm`).
- Non-mining gap law = **additive narrowing** (LIVE `:1512`, VERIFIED): `yhat_nm = yhat_nm(-1) +
  yhat_dom − w_ib·w_ib_m·dln_ib_m + eps_q`. The audit #1 fix REMOVED the one-sided phantom
  `− w_x·w_x_res·dln_x_res` term (resource exports reach GDP via the SUPPLY side only); `dln_x_res`/
  `dln_x_nonres` are reporting-only now. The mining-capex term is KEPT (cancels the mining capex that
  `yhat_dom`'s `+w_ib·dln_ib` double-carries via the composite `dln_ib`). The next_session §0.P3.6
  prose still prints the OLD form WITH the export subtraction — write the paper from the live line.

### §2 Supply side / potential output → NEW SECTION (mining supply block)
- Add the thin, no-PAC, **rate-insensitive** mining supply core: commodity/ToT gap `pcom_gap` (AR 0.92)
  → mining-investment ECM (`b0_ibm=0.141`, `sigma_ibm=0` — rate-insensitive) → mining capital (PIM,
  `delta_k_m=0.0154`) → capacity ratchet `dln_y_star_m = kappa_qk_m·(dln_k_m(-4) + dln_lambdaN)`
  (`kappa_qk_m=0.51`, decreasing returns the PEER-A way) → mining potential `ln_QN_m`.
- Utilisation gap `q_m_gap = 0.6274·q_m_gap(-1) + 0.0199·pcom_gap + eps_q_m`.
- World-price-taker mining deflator `pi_Q_m = dln_pcom` (`alpha_pQm=1, rho_pQm=0`).
- Reconciliation identity `ln_QN_recon ≡ ln_QN` to ~1e-13 (report it).

### §3 CES / factor demands
- Non-mining CES re-slice: `alpha_nm=0.35`, **`sigma_nm=0.545`** (DFD-deflated — was a GDP-IPD artifact
  at 0.118) → `gamma_ulc_nm=0.3543`, `gamma_uck_nm=0.1908`.
- 3 aggregate factor-demand PAC blocks (`pac_pQ`/`pac_n`/`pac_ib`) **RETIRED** into composites of a
  non-mining clone + the mining leg: `ln_ib_level = 0.79·ln_ib_level_nm + 0.21·ln_ib_m_level`;
  `ln_n_level = 0.98·ln_n_level_nm + 0.02·ln_N_m`; `pQ_level = 0.6022·pQ_level_nm + 0.1166·p_Qm_level`.
- The 5 LIVE belief-VARs carry `yhat_nm + q_m_gap` (was single `yhat_au`); h-vectors regenerated and
  written back; survivors (`pac_c`/`pac_ih`) discount the combination, clones key off `yhat_nm`.

### §4 Prices / deflators → MAJOR REWRITE (FR-BDF two-step ECM system)
- **WAS:** gap-model deflators with a perverse contemporaneous flow `beta_pm_ne·s_gap` (the −8.59 OLS
  pathology) and a DEAD `pi_c` ECM ⇒ **FX→CPI ≈ 0** (the §0.P3.7 diagnosis).
- **NOW:** all 8 deflators are **FR-BDF two-step Engle-Granger ECMs** onto FX-bearing price LEVELS
  carried as random-walk accumulators OFF the gap manifold (`pcm_aud_level`, `e_level`,
  `p_oil_aud_level`), driven by `eps_pcm_f`/`eps_e_perm` **orthogonal to `eps_i`**:
  - Import (P-D): target `0.44·pQ_level_nm + 0.56·pcm_aud_level`; SR `b_sr_pm=0.55`, ECM `−0.026`.
  - Energy (P-B): onto `p_oil_aud_level`; SR 0.80, ECM 0.10.
  - Export (P-E): onto `0.32·pQ_level_nm + 0.68·p_oil_aud_level`; SR 0.56, ECM −0.035.
  - Consumption (P-A): activated `pi_c` ECM toward `(1−0.23)·pQ_level_nm + 0.23·p_M_ne_level`;
    `b_ECM_pc=0.089`.
  - Govt (P-G): mechanical FR-BDF Eq 92, `pi_g = 0.54·(pi_w−dln_prod) + 0.46·pibar_au`.
  - VA↔RER (P-F): backward ECM `+theta_rer·(pcm_aud_level(-1) − pQ_level_nm(-1))`, `theta_rer=0.0067`
    (bypasses the belief VAR ⇒ no h-regen).
- **NEW RESULT to report — permanent FX pass-through @Q200** (§2.3): import 0.57 / energy 0.81 /
  export 0.69 / VA 0.025 / **consumer 0.15** — all permanent, real-neutral. The asymmetry: border ERPT
  is fast/near-complete; consumer ERPT is genuinely low (the documented AU fact), now carried correctly.

### §5 Monetary transmission (the headline)
- **WAS:** single-sector ln_Q trough −0.144%.
- **NOW:** **−0.115% @Q10** (~21% dampening from the rate-insensitive mining sector + the P3.2 capital
  double-count fix + acyclical public/dwellings potential — the project's falsifiable headline). CPI
  `pi_au` −0.024% (FX-pass-through restored; was a broken −0.003%). Full Q200 neutrality.

### §6 Open-economy / commodity → NEW DIAGNOSIS SECTION
- **Commodity boom is now coherent and mildly expansionary** (ln_Q +0.14% @Q40; was the −0.441% #1
  bug). AUD appreciates (`s_gap` −2.88%); inflationary on impact (`pi_au` +0.80%, `piQ` +1.30%).
- **THE KEY DIAGNOSIS:** AU's commodity→household transmission is genuinely WEAK — low consumer ERPT
  (0.15) + ~80%-foreign-owned, import-heavy mining (windfall leaks abroad → `lambda_toti=0`, household
  ToT channel dead) + fiscal windfall not recycled (CIT-gap on commodity +0.24 t=3.8, but `dln_g`~
  commodity t=−1.1 wrong-signed). Representative-agent AU DSGEs (Gibbs-Hambur-Nodari RDP 2018-04;
  Rees-Smith-Hall RDP 2015-07) OVERSTATE it (they assume a domestic resource owner + meaningful ERPT).
- Commodity-currency channel added: `s_gap −= beta_s_tot·pcom_gap` (`beta_s_tot=0.0624`).
- Add the peer AU models reference comparison (the structural-lever tests: L1 rate-sensitive mining inv
  REJECTED; L2 resource-export RER not warranted; L3 decreasing returns DONE the PEER-A way).

### §7 Estimation appendix
- Replace the stale trade coefficients with the **SA-fix** values (`b1_x=0.092`, `b1_m_ne=0.185` — the
  Trend-vs-SA data bug that caused the 11Q IRF oscillation; old 0.74/0.87 were spurious AR from
  Henderson-smoothed Trend series).
- Reclassify the orphan calibrations zeroed in the L2 audit: `b_di_c=0`, `b_ph_ih=0`, `eta_xm=1.0`,
  `b4_x` retired, `n_q_m` relabelled CALIBRATED (not "AU OLS t=1.70").
- Add §3 tables above (4 new ECMs, mining block, commodity-currency, fiscal, financial accelerator).

### Provenance of the delta (git, on `main`)
- **P3.6 split** (`00aa810` merge, `b22a479` redesign, `50de58d` Phase-4 regen): additive narrowing,
  sector composites, belief rewrite. endo 238→226.
- **P3.7 audit** (`9561881`…`94496d0`): 12 issues fixed (commodity-sign #1, mining-import double-count
  #2, ex-mining inv #3, stock/flow #4, clone targets #5, mining-ECM #6, sd_gap #7, sigma_nm #10, …) +
  structural-lever tests + commodity-currency channel.
- **FR-BDF pricing port** (`b44c418` P-C … `b5ad392` merge): FX-bearing price-level infra + 8 two-step
  ECMs + permanent pass-through. endo →220, shocks →61.

---

## 5. OPEN ISSUES (carry into the redraft)

1. **The paper is still single-sector** AND now also needs BOTH the P3.6 two-sector rewrite AND the
   FR-BDF-pricing rewrite — these are the two biggest writing tasks. Stale numbers throughout
   (180/53 dims, −0.144%, the "split no longer required" line).
2. **Cointegration EG-ADFs are borderline** (−1.5 to −2.8 vs −3.4) for all four new ECMs — the ~55-yr
   foreign-price trend means the LR weights are FR-BDF-anchored where AU can't separate them. State this
   honestly: the ECM *speeds* and *short-run* pass-throughs ARE AU-estimated and significant; the LR
   cointegrating weights are imposed.
3. **Commodity boom remains MUTED, not strongly expansionary** (ln_Q +0.14% vs AU-DSGE +0.25–0.35%).
   This is the honest AU result (weak transmission), not a bug — but it is the one place the model
   diverges from both published AU DSGEs. Decision was "stop / document" (Option 2 of the §0.P3.7 open
   decision); the optional **symmetric CPI fix** (route `pi_au_food`/`pi_au_energy` + the `pi_c` VA term
   off the non-mining `pQ_level_nm` instead of the mining-export-inflated composite `piQ`, and add an
   `s_gap` offset to food/energy) would tame the hot `pi_au +0.80%` but will NOT make GDP expansionary.
4. **`lambda_toti=0`** (household ToT-income channel dead) is the load-bearing reason the boom is weak.
   It is an honest AU estimate (t=−0.50 matched form), but a reviewer will push on it; the robustness
   answer is re-estimation of the genuine channels, not calibrating it up.
5. **Doc-debt: stale gap law in next_session §0.P3.6.** RESOLVED here — the LIVE `yhat_nm` line
   (`au_pac.mod:1512`) is `yhat_nm = yhat_nm(-1) + yhat_dom − w_ib·w_ib_m·dln_ib_m + eps_q` (NO
   `dln_x_res` term; removed by audit #1). The next_session §0.P3.6 prose still prints the OLD form with
   the resource-export subtraction — do NOT copy that prose into the paper; use the live line above.
6. **Single-sector legacy params not used in the model** (Dynare's 19-warning "not used" list, e.g.
   `gamma_ulc`/`gamma_uck` aggregate, `w_k_m`, the retired `eps_pQ`/`eps_n`/`eps_ib` paths) — prune or
   annotate in the appendix so the 447-param count is explained.
7. **Not pushed:** `main` is ~60 commits ahead of `origin` (local-only). Push before circulating the
   redraft so co-authors can reproduce.
8. **`eps_q_m=0.03` is still a placeholder std** (minor); `psi_qm` insignificant (t=0.94) — both written
   verbatim under the OLS-over-calibration rule, flag as honest-but-weak.

---

## 6. ARTIFACTS REGENERATED THIS SESSION (all under `dynare/`)

- `check_bk_report.txt` — BK / dimensions.
- `validate_wave1_report.txt` — 100bp monetary + Q200 neutrality.
- `paper_irf_peaks.txt` + `saved_irfs_hybrid_writeback.mat` + `paper_artifacts/irf_*_v3.png` — per-shock peaks & charts.
- `permanent_fx_irf_report.txt` (NEW, via `permanent_fx_irf.m`, NEW) — permanent FX pass-through.

Source results harvested from `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_*.txt`.
