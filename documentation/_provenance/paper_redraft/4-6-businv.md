### 4.6 Business investment (FR-BDF Section 4.6.2, wp1044 §3.5.3 Eq 46) — industry split: mining-investment ECM + non-mining wp1044 fallback

**Reader's overview.** The P3.6 industry split replaces the single aggregate business-investment block with a **composite of two distinct legs**. (i) The **non-mining-market** leg keeps the wp1044 §3.5.3 Eq 46 PAC form, with its six deep parameters wp1044-imported (Option 1); the structural PAC restriction is *rejected on AU data* — and, after the audit, that rejection is now established on a genuine **ex-mining** GFCF series rather than on the mining-contaminated aggregate. (ii) The **mining** leg is a thin, no-PAC, **rate-insensitive** error-correction block driving mining investment off the commodity-price (terms-of-trade) gap, re-estimated on AU mining data. Aggregate business investment is the share-weighted composite of the two levels:

$$\ln IB^{level}_t = w^{ib}_{nm}\,\ln IB^{level,nm}_t + w^{ib}_{m}\,\ln IB^{level,m}_t,\qquad w^{ib}_{nm}=0.79,\ w^{ib}_{m}=0.21$$

where the mining flow share $w^{ib}_m=0.21$ is now data-grounded from ABS 5204 Table 64 (FY2019–23 mining share of non-dwelling GFCF, CVM; FY2022–23 avg 0.211), replacing the earlier unsourced 0.169.

#### 4.6.1 Non-mining-market leg

**Target equation (FR-BDF eq 63 / wp1044 Eq 45).** Desired non-mining investment derives from the CES capital-demand first-order condition (eq. 26):

$$\Delta \ln IB^{*,bar}_t = \kappa_{ib,y}\,\hat{y}^{nm}_t - \sigma_{CES}\,\Delta \ln UC^K_t$$

The user cost of capital (eq. 27):

$$UC^K_t = WACC_t + \delta_K - (\pi^{IB}_t - \pi^Q_t)$$

Note that under the split the short-run demand driver and the ECM target both load on the **non-mining gap** $\hat{y}^{nm}_t$ (audit #5), not the aggregate $\hat{y}_t$.

### Table 4.6.1: Non-mining business-investment target coefficients

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_ib_star | 0.95 | Calibrated |
| Output proportionality | kappa_ib_y | 0.06 | CES eq 63 |
| CES user-cost elasticity | sigma_ces | 0.5366 | AU labour-FOC ≈ wp1044's 0.50 |
| Depreciation | delta_k | 0.0134 | aggregate market capital |

**Short-run PAC equation (wp1044 §3.5.3 Eq 46) — structural rejection, now on the ex-mining series.** The non-mining clone `ln_ib_level_nm` obeys

$$\Delta \ln IB^{nm}_t = b_0\,(\widehat{ib}_{t-1} - \ln IB^{nm}_{t-1})
   + b_1\,\Delta \ln IB^{nm}_{t-1} + b_2\,\Delta \ln IB^{nm}_{t-2}
   + \mathrm{PAC}^{ib,nm}_t + b_3\,\hat{y}^{nm}_t + \varepsilon^{ib,nm}_t$$

with PAC expectation term keyed off the non-mining gap. Because the PAC restriction is rejected when the equation is iteratively OLS-estimated on AU data, the deep parameters $(b_0,b_1,b_2,b_3,\omega)$ are run in the **Option-1 fallback** — the calibrated, wp1044-anchored ECM speeds retained from the Phase-V write-back (live values listed under "Option 1 implementation" below), not the explosive iterative-OLS estimates of Table 4.6.2. The decisive change versus the single-sector paper is the **test series**: the wp1044 calibration had previously been validated/rejected only against *total* (mining-inclusive) non-dwelling GFCF. The P3.7 audit (#3) re-tests it on a genuine ex-mining series — `data/nonmining_investment_quarterly_cvm.csv` (ABS 5204 T64 non-mining-market industry GFCF, chain volume, plus the 5625 capex disaggregation), via `estimate_pac_business_inv_nm.m`. The result confirms the rejection on the *right* series.

### Table 4.6.2: Non-mining BI coefficients — wp1044 calibration (used in production) vs AU iterative-OLS estimate (rejected)

| Parameter | wp1044 FR Table 3.5.13 (USED IN PRODUCTION) | AU non-mining iterative OLS (`results_business_inv_nm.txt`, N=121) |
|-----------|-----------|-------------------|
| β₀ (EC speed on `I*_B/I_B`) | **0.096** | 1.640 (SE 0.350, t=4.68) — explosive |
| β₁ (Δlog I_B lag 1) | **0.33** | 0.860 (SE 0.370, t=2.33) — explosive |
| β₂ (Δlog I_B lag 2) | **0.11** | 0.580 (SE 0.339, t=1.71) |
| β₃ (Δdf gap) | **0.69** | −0.826 (SE 1.448, t=−0.57) — insignificant, wrong sign |
| ω (calibrated per wp1044) | 0.35 | 0.35 |
| σ_CES (AU labour-FOC) | (wp1044 uses 0.50) | 0.5366 |
| χ (PAC root) | — | 0.5921 |
| **R²** | **0.83 (wp1044 reported on FR data)** | **0.18** |

**Headline diagnostic.** On the ex-mining series the AU PAC fit is $R^2=0.18$, the demand accelerator $\beta_3$ is statistically insignificant and *wrong-signed* (t=−0.57), and the ECM-speed and AR coefficients hit their explosive bounds ($\beta_0=1.64$, $\beta_1=0.86$). No valid PAC restriction survives. The verdict in `results_business_inv_nm.txt` is explicit: "non-mining REJECTS too → wp1044 Option-1 calibration is the correct fallback for the _nm clone (now validated on the ex-mining series)." The aggregate (total GFCF) is even weaker ($R^2\approx0.09$, $\beta_3$ insignificant, no valid χ root; `results_business_inv.txt`). The economic interpretation — why the forward-looking weight on market-VA-growth expectations is rejected on AU data — is carried in §5.3 (heterogeneous mining-vs-non-mining capex objectives; sample-period regime breaks). The split itself resolves one of the three §5.3 hypotheses: separating the mining leg out is precisely what the audit did, and the non-mining residual *still* rejects the PAC.

**Option 1 implementation.** Because the PAC restriction is rejected on AU data (above), the non-mining clone `ln_ib_level_nm` is run as an Option-1 *fallback*: it retains the calibrated ECM speeds carried forward from the wp1044-anchored block (the Phase-V AU write-back, NOT a re-estimate) rather than the explosive iterative-OLS coefficients of Table 4.6.2. The live deep parameters in `dynare/au_pac.mod` (lines 757–760, 954) are:

```matlab
% Non-mining clone ln_ib_level_nm — Option-1 fallback ECM speeds
% (wp1044-anchored block retained; PAC restriction rejected on the ex-mining series)
b0_ib    = 0.018;    % EC speed on I*_B/I_B
b1_ib    = 0.0818;   % Δlog I_B lag 1
b2_ib    = 0;        % Δlog I_B lag 2
b3_ib    = 0.3144;   % Δ non-mining df gap (yhat_nm)
omega_ib = 0.35;
% sigma_ces = 0.5366 (AU labour-FOC) ≈ wp1044's 0.50
```

(The wp1044 Table 3.5.13 *reference* values — 0.096 / 0.33 / 0.11 / 0.69, R²=0.83 — are the calibration column of Table 4.6.2 above, harvested from `results_business_inv.txt`; they are the benchmark the AU block was anchored to, not the live coefficients the model integrates.)

#### 4.6.2 Mining-investment leg (P3.6/P3.7; thin, rate-insensitive ECM)

The mining leg is a deliberately thin, no-PAC supply core. Desired mining investment is a Tobin's-q-style target loading on the commodity-price (terms-of-trade) gap, with the domestic-rate channel **dropped**:

$$\widehat{ib}^{m}_t = \theta_{ibm}\,\widehat{pcom}_t - \sigma_{ibm}\,\widehat{i}_t,\qquad \theta_{ibm}=0.9444,\ \sigma_{ibm}=0$$

and the mining-investment growth equation is a single error-correction term plus a direct commodity-price-growth pass-through:

$$\Delta \ln IB^{m}_t = b^{ibm}_0\,(\widehat{ib}^{m}_{t-1} - \ln IB^{level,m}_{t-1})
   + b^{ibm}_1\,\Delta \ln IB^{m}_{t-1} + b^{ibm}_3\,\Delta \ln pcom_t + \varepsilon^{ib,m}_t$$

with $\ln IB^{level,m}_t = \ln IB^{level,m}_{t-1} + \Delta \ln IB^{m}_t$. The commodity-price (terms-of-trade) gap is a stationary accumulator $\widehat{pcom}_t = \rho_{pcom}\,\widehat{pcom}_{t-1} + \Delta \ln pcom_t$ ($\rho_{pcom}=0.92$, calibrated).

This block was re-estimated in the P3.7 audit (#6) in the model's own ECM form on a common 1993Q1–2024Q4 sample (N=125; `estimate_mining_investment_ecm.py` → `results_mining_investment_ecm.txt`). The level error-correction term is significant and right-signed (t=−2.24), while the rate term is insignificant and wrong-signed (t=+0.92, implied $\sigma_{ibm}=-27.8$), justifying the drop.

### Table 4.6.3: Mining-investment ECM coefficients (AU re-estimation; `results_mining_investment_ecm.txt`, N=125)

| Parameter | Symbol | Value | t | Notes |
|-----------|--------|-------|---|-------|
| ECM speed | b0_ibm | **0.1408** | −2.94 / −2.24 | =−a₃; level EC significant, right-signed (was calibrated 0.10) |
| Target loading on commodity gap | theta_ibm | 0.9444 | (b₀·θ = 0.133) | implied LR commodity loading |
| Rate sensitivity | sigma_ibm | **0.0** | (t=+0.92, wrong sign) | DROPPED — mining capex rate-insensitive (lever L1 rejected) |
| Growth persistence | b1_ibm | 0.0289 | 0.43 | verbatim AU OLS (insignificant) |
| Δlog pcom pass-through | b3_ibm | 0.1207 | 1.44 | direct commodity-price-growth channel |

The recovered short-run commodity loading $b^{ibm}_0\cdot\theta_{ibm}=0.133$ is about 29% below the old calibrated 0.187, which is one reason the post-audit commodity IRF is muted rather than strongly expansionary.

**Mining capital and capacity.** Mining investment feeds a perpetual-inventory mining capital stock (mining depreciation $\delta_{k,m}=0.0154$, PIM ≈ 6%/yr) and a capacity ratchet

$$\Delta \ln y^{*}_{m,t} = \kappa^{qk}_m\,(\Delta \ln k_{m,t-4} + \Delta \ln tfp_t),\qquad \kappa^{qk}_m=0.51$$

The capacity elasticity $\kappa^{qk}_m=0.51$ (was 1.0) is the **PEER-A decreasing-returns route**: PEER-A has no fixed factor (each industry is a CRS-CES with a capital-augmenting efficiency term), so the elasticity of capacity with respect to *reproducible* mining capital is the estimated capital share. The AU levels production-function elasticity is $k_K=0.514$ (t=18.6, with labour and commodity-cycle controls, cointegrating; `results_mining_capital_elasticity.txt`), squarely inside the 0.42–0.59 net-of-rent range. The $+\Delta \ln tfp$ term is the capital-augmenting (effminc-style) productivity channel, SS-invariant. Together these deliver an honest, muted mining-supply response.

#### 4.6.3 Investment in the model's IRFs

Aggregate business investment remains rate-sensitive through the non-mining leg and the user-cost channel, but the rate-insensitive mining leg dampens the aggregate. Under the headline **100bp monetary tightening** (`validate_wave1_report.txt`; scale ×2.26), aggregate `ln_IB` troughs at **−0.460% @Q14** (Q200 level +0.00009 ≈ 0; full long-run neutrality), with `dln_ib` peaking at **−0.052% @Q8**. Under a **10% commodity-price boom** (`paper_irf_peaks.txt`; scale ×3.33), `dln_ib` rises **+0.371% @Q2**, driven by the mining leg's direct commodity-price pass-through and ECM. Under a **1pp government-spending shock** `dln_ib` peaks **+0.481% @Q7**, and under **1pp foreign demand** **+0.087% @Q4**. These figures are regenerated from the live model (Dynare 7.0-arm64 / MATLAB R2026a; 220 endogenous variables, 61 shocks, BK satisfied, $n_{exp}=5$, max|eig| = 1.08726).

**E-SAT auxiliaries** (wp736 Tables 4.6.11–12; unchanged): the output-gap and user-cost auxiliaries continue to drive the non-mining leg's PAC expectation through the E-SAT VAR, now keyed off the non-mining gap:

Eq. (29): $\widehat{ib}_t = 0.59\,\widehat{ib}_{t-1} + 0.15\,\hat{y}^{nm}_{t-1} + 0.04\,\tilde{\pi}_{t-1} - 0.02\,\tilde{u}_{t-1}$

Eq. (30): $\widehat{rKB}_t = 0.55\,\widehat{rKB}_{t-1} + 0.24\,\tilde{i}_{t-1}$

**Cross-references**:
- §3.6 (hybrid calibration: when local data doesn't identify) — methodological rationale for the non-mining wp1044 fallback.
- §4.6.2 / §2 supply side — the mining capacity ratchet feeds mining potential `ln_QN_m` and the four-way GVA potential partition.
- §5.3 (cross-block findings: business investment structurally rejects wp1044) — economic interpretation; the split tests one of the three rejection hypotheses (heterogeneous mining vs non-mining capex).
- §5.5 (Australian commodity→domestic-demand transmission is weak — a cross-block diagnosis) — why the muted mining-investment loading contributes to the weak, mildly expansionary commodity IRF.
