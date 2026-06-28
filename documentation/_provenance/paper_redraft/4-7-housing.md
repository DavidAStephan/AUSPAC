### 4.7 Housing investment (FR-BDF Section 4.6.3, wp1044 §3.5.2 Eq 37) — Phase L2 AU-estimated PAC + FR-BDF housing-deflator ECM

**Reader's overview.** The housing-investment block keeps the wp1044 §3.5.2 Eq 37 PAC form, but three things have changed relative to the single-sector paper. First, the short-run coefficients are now the **AU-estimated values written verbatim into the production model** (no Bayesian/MCMC posterior layer — that estimation route was retired project-wide in the OLS pivot). Second, under the P3.6 industry split the housing-investment PAC expectation is keyed off the **two-sector gap pair** $\hat{y}^{nm}_t,\,\hat{q}^{m}_t$ rather than the single aggregate gap. Third, the FR-BDF pricing port adds a genuine **housing-investment deflator ECM** ($\pi^{IH}$): like the business-investment deflator $\pi^{IB}$, it inherits the permanent exchange-rate component through the import price *level* $p^{M,level}$, so a permanent depreciation passes into dwelling-investment prices without any re-pointing of the gap manifold.

#### 4.7.1 Target equation (FR-BDF eq 66)

The household-investment target depends on permanent household income, the mortgage-rate gap, and the housing-price (Tobin's Q) gap (eq. 31):

$$\Delta \ln I^{H*,bar}_t = \kappa_{ih,inc}\,(pv_{yh,t} - pv_{yh,t-1}) - \lambda_{hyst}\,\kappa_{mort}\,(i^{LH}_t - i^{LH}_{SS}) + \lambda_{hyst}\,\kappa_{ph}\,ph\_gap_{t-1}$$

The mortgage-rate and housing-price terms are gated by $\lambda_{hyst}$ (= 0 in the long-run-money-neutral production configuration), keeping the reported $\ln IH$ trend free of any permanent shift from a transitory nominal shock; this trend block is reporting-only ($\ln IH$ feeds no model dynamics). The interest-rate channel reaches actual housing investment through the short-run PAC expectation and the E-SAT auxiliary, not through this trend.

### Table 4.7.1: Household-investment target coefficients (`au_pac.mod`)

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Target persistence | rho_ih_star | 0.95 | Calibrated |
| Permanent-income loading | kappa_ih_inc | 0.03 | wp736 eq 66 |
| Mortgage-rate gap | kappa_mort | 0.048 | Calibrated |
| Housing Tobin's Q | kappa_ph | 0.03 | Calibrated |

#### 4.7.2 Short-run PAC equation (2nd-order, FR-BDF eq 67)

The live housing-investment level law (`au_pac.mod` `ln_ih_level` block) is

$$\Delta \ln I^{H,level}_t = b^{ih}_0\,(\widehat{ih}_{t-1} - \ln I^{H,level}_{t-1}) + b^{ih}_1\,\Delta \ln I^{H,level}_{t-1} + b^{ih}_2\,\Delta \ln I^{H,level}_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\,\hat{y}_t + b^{ih}_{ph}\,ph\_gap_{t-1} + \varepsilon^{ih}_t$$

The direct interest-rate term $b^{ih}_4\,\tilde{i}_{t-1}$ is set to zero ($b^{ih}_4 = 0$; Dynare lists `b4_ih` among the "not used in the model" parameters): the rate channel already enters twice — through the target's $\kappa_{mort}$ term inside $\mathrm{PAC}^{ih}$, and through the auxiliary $pv_{ih,aux}$ (loading $a_{ih,i} = -0.152$). A direct ad hoc term would triple-count it. The second Δlog lag $b^{ih}_2$ is likewise zeroed; the static price-spread (Tobin's-Q) channel $b^{ih}_{ph}$ is retained in the equation form but set to zero in production (orphan calibration removed in the Phase L2 audit; see below).

**Two-sector PAC expectation.** Under the split, the housing PAC expectation term $\mathrm{PAC}^{ih}_t$ (the projected forward sum delivered by the E-SAT belief VAR) loads on the **non-mining gap $\hat{y}^{nm}$ and the mining utilisation gap $\hat{q}^{m}$ separately** (live `pac_expectation_pac_ih` block), replacing the single $\hat{y}_t$ term of the single-sector model; the belief-VAR $h$-vector was regenerated and written back accordingly.

### Table 4.7.2: Housing-investment short-run PAC coefficients — wp1044 FR vs AU iterative OLS (production values)

| Parameter | Symbol | wp1044 FR Table 3.5.7 | AU iterative OLS (`results_housing_inv.txt`, N=70) | Production value |
|-----------|--------|-----------|-------------------|------------------|
| EC speed on `I*_H/I_H` | β₀ (b0_ih) | 0.12 | **0.5996** (SE 0.086, t=6.95) | **0.5996** |
| Δlog I_H lag 1 | β₁ (b1_ih) | 0.18 | **0.3539** (SE 0.131, t=2.69) | **0.3539** |
| Δlog I_H lag 2 | β₂ (b2_ih) | — | — (not estimated) | **0** |
| Output-gap accelerator (·ŷ) | β₃ (b3_ih) | 0.50 | −0.0723 (SE 0.252, t=−0.29) | **−0.0723** |
| Direct rate term (·ĩ₋₁) | β₄ (b4_ih) | — | — (F=insig, dropped) | **0** |
| Price spread (p_SH − p_IH)₋₁₋₅ | β_ph (b_ph_ih) | 0.05 | −2.7511 (SE 4.599, t=−0.60) | **0** |
| ω (PAC weight, calibrated) | ω | 0.05 | 0.05 | 0.05 |
| χ (depth-1 PAC root) | χ | ~0.18 | **0.3293** | — |
| **R²** | | **0.89** | **0.5016** | — |
| Significant COVID dummy | d_20Q2 | — | −7.187 (t=−3.30) | — |

The Phase L2 housing-investment block partially replicates wp1044 Eq 37 on AU data. Three findings:

- **The iterative-OLS EC speed $\beta_0 = 0.600$ is ~5× wp1044's 0.12**, consistent with the cross-block "AU-faster-ECM" pattern (§5.1). Under the OLS-over-calibration rule the AU OLS estimate is **written back verbatim as the production value** ($b^{ih}_0 = 0.5996$); this is safe here because the housing E-SAT belief-VAR $h$-vector is bit-identical before and after the SA-data-layer re-estimate (`au_pac.mod:790` — the regenerated $h_{pac,ih}$ is invariant to the $b^{ih}_0/b^{ih}_1$ change), so the projection stays self-consistent and Blanchard-Kahn remains satisfied ($n_{exp}=5$). $\beta_1 = 0.354$ is within 2× of wp1044's 0.18, correctly signed, and likewise written back verbatim (production $b^{ih}_1 = 0.3539$).
- **The output-gap accelerator $\beta_3$ (on the contemporaneous gap $\hat{y}_t$) is wrong-signed** (−0.0723, t = −0.29, insignificant), against wp1044's large $\beta_2 = 0.50$ on its analogous $(\Delta y - \tilde{y})$ term. AU housing investment responds more to the mortgage-rate / permanent-income / Tobin's-Q channels than to contemporaneous output; the value is small enough to be left at its (wrong-signed but insignificant) OLS estimate $b^{ih}_3 = -0.0723$ in production, while the second Δlog lag $b^{ih}_2$ (not separately identified) is zeroed.
- **The price-spread (Tobin's-Q) term $\beta_{ph}$ is wrong-signed and insignificant** (−2.75, t = −0.60). The earlier AUSPAC OLS lacked separate $p_{SH}$ and $p_{IH}$ observables; Phase L2 constructed them from ABS 6416 (Residential Property Price Index, $p_{SH}$ proxy) and ABS 5206 (dwelling-investment implicit price deflator, $p_{IH}$ proxy), shortening the sample to N = 70. The AU sample is too short and the housing-price spread too noisy to identify the wp1044 coefficient; the term is zeroed in production ($b^{ih}_{ph} = 0$, the Phase L2 orphan-calibration removal). The R² gap versus wp1044 (0.50 vs 0.89) is the largest of the four "fitting" blocks, the residual cause being the short price-spread sample plus the missing wp1044 EA-foreign block.

**E-SAT auxiliary** (wp736 Table 4.6.16, eq. 33). The housing-investment auxiliary is the interest-rate-bearing structural transmission, an AR(1) with the gap regressors of the production model (`pv_ih_aux` / `ih_hat` blocks):

$$\widehat{ih}_t = \rho_{ih,aux}\,\widehat{ih}_{t-1} + a_{ih,y}\,\hat{y}_{t-1} + a_{ih,i}\,\tilde{i}_{t-1} + a_{ih,\pi}\,\tilde{\pi}_{t-1} + a_{ih,u}\,\tilde{u}_{t-1}$$

with the Phase-W Bayesian-posterior values $\rho_{ih,aux} = 0.699$ (90% CI [0.600, 0.797]), $a_{ih,y} = 0.097$, $a_{ih,i} = -0.152$, $a_{ih,\pi} = 0.042$, $a_{ih,u} = 0.004$ (`au_pac.mod:2699-2703`, which override the Phase-S OLS placeholders at `:780-806`). The rate loading $a_{ih,i} = -0.152$ supplies the structural mortgage-rate transmission to housing investment that the direct $b^{ih}_4$ term (now zero) would otherwise have double-counted.

#### 4.7.3 Housing-investment deflator ECM and exchange-rate inheritance (FR-BDF pricing port)

The FR-BDF pricing port adds an explicit dwelling-investment deflator with a two-step error-correction structure, mirroring the business-investment deflator. The inflation rate $\pi^{IH}$ obeys (live `pi_ih` block):

$$\pi^{IH}_t = \rho_{pih}\,\pi^{IH}_{t-1} + \alpha_{pih}\,\pi^{Q}_t + \beta_{pih,m}\,\pi^{M}_t + (1 - \rho_{pih} - \alpha_{pih} - \beta_{pih,m})\,\bar{\pi}^{au}_t + b^{ECM}_{pih}\,(p^{IH*,level}_{t-1} - p^{IH,level}_{t-1}) + \varepsilon^{pih}_t$$

with the long-run target a fixed-weight composite of the domestic non-mining VA-price level and the (FX-bearing) import-price level (live `def_p_IH_star_level`):

$$p^{IH*,level}_t = \omega_{pih}\,pQ^{level}_{nm,t} + (1 - \omega_{pih})\,p^{M,level}_t$$

### Table 4.7.3: Housing-investment deflator coefficients (`au_pac.mod`)

| Parameter | Symbol | Value | Source / note |
|-----------|--------|-------|---------------|
| Inflation persistence | rho_pih | 0.3663 | AU OLS (R²=0.10; was 0.49) |
| VA-price pass-through | alpha_pih | −0.0554 | AU OLS, insignificant (was 0.40) |
| Import-price pass-through | beta_pih_m | −0.0194 | AU OLS, insignificant (was 0.08) |
| ECM speed | b_ECM_pih | 0.07 | wp1044-anchored |
| LR domestic-VA weight | omega_pih | 0.17 | wp1044-anchored |

**Permanent FX inheritance.** The import-price level $p^{M,level}_t = p^{M,level}_{t-1} + (\pi^{M}_t - \bar{\pi}^{au}_t)$ is a random-walk accumulator carried *off* the gap manifold and driven, through the import-price ECM, by the orthogonal permanent FX/commodity shocks ($\varepsilon^{e,perm}$, $\varepsilon^{pcm,f}$) rather than by the monetary shock $\varepsilon^{i}$. Because $p^{IH*,level}$ loads on $p^{M,level}$ with weight $(1 - \omega_{pih}) = 0.83$, a *permanent* depreciation passes permanently into the housing-investment deflator target through the import-price level — **the FX inheritance is automatic and free; no re-pointing of the housing block is required** (the same mechanism carries $\pi^{IB}$ via $p^{M,level}$). The direct VA-price and import-price pass-throughs ($\alpha_{pih}, \beta_{pih,m}$) are AU-estimated, small, and statistically insignificant; the ECM term toward the FX-bearing target is the operative permanent channel. The cointegrating EG-ADF on the foreign-price target is borderline over the ~55-year sample, so the long-run weight $\omega_{pih}$ is wp1044-anchored (see §4 / §7 on the four FR-BDF ECMs); the ECM *speed* and the short-run dynamics are model-form consistent.

#### 4.7.4 Housing investment in the model's IRFs

Under the headline **100bp monetary tightening** (`validate_wave1_report.txt`; scale ×2.26, H = 200), housing investment $\ln IH$ troughs at **−0.20124% @Q10**, with the growth rate $\Delta \ln ih$ peaking at **−0.052% @Q4**; both revert to ≈ 0 by Q200 ($\ln IH$ level −0.03338 @Q40 → −0.00005 @Q200), confirming full long-run neutrality. Housing investment is the second-most rate-sensitive expenditure component on impact-to-trough magnitude after business investment ($\ln IB$ trough −0.460% @Q14), reflecting the mortgage-rate transmission through the target and the E-SAT auxiliary. These figures are regenerated from the live model (Dynare 7.0-arm64 / MATLAB R2026a; 220 endogenous variables, 61 shocks, BK satisfied, $n_{exp} = 5$, max|eig| = 1.08726).

**Cross-references:**
- §3.6 (hybrid calibration: when local data doesn't identify) — rationale for the conservative written-back $b^{ih}_0$ and the wp1044-anchored $\omega_{pih}$.
- §4 (prices / FR-BDF two-step ECM system) — the import-price level $p^{M,level}$ that $\pi^{IH}$ and $\pi^{IB}$ inherit, and the permanent-FX pass-through table.
- §5.1 (cross-block findings: AU faster ECMs) — the $\beta_0 \approx 5\times$ wp1044 pattern.
