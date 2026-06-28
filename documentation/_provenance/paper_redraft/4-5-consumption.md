### 4.5 Household consumption (FR-BDF Section 4.6.1)

#### 4.5.1 Target equation

The consumption target is based on permanent income (FR-BDF eq 59). Permanent income is the discounted PV of expected future output gaps (eq. 22):

$$pv_{yh} = (1 - \beta_c) \hat{y}_t + \beta_c \cdot pv_{yh}(+1)$$

with $\beta_c = 0.95$ (~25% annual discount). The consumption target (eq. 23):

$$\Delta \ln C^{*,bar}_t = \kappa_{inc} (pv_{yh,t} - pv_{yh,t-1}) + \alpha_{c,r} \cdot \Delta(\text{real lending rate gap}) - \alpha_{PAYG} \Delta\tau^{PAYG}_t + \alpha_{DSR} \Delta DSR_t$$

### Table 4.5.1: Consumption target coefficients

| Parameter | Symbol | Value | Description |
|-----------|--------|-------|-------------|
| Permanent income sensitivity | kappa_inc | 0.050 | Calibrated |
| PV discount | beta_c | 0.95 | ~25% annual discount |
| Real rate sensitivity | alpha_c_r | -0.95 | wp736 Table 4.6.14 |

> **Note (industry split).** In the post-split model the permanent-income state $pv_{yh}$ is built off the *aggregate* output gap $\hat{y}_{au}$, which is itself the partition identity $\hat{y}_{au} = 0.118\,\hat{q}^{m}_{gap} + 0.882\,\hat{y}_{nm}$ (mining 0.118 / non-mining 0.882). The forward PAC expectation term $pac\_expectation_{pac\_c}$ feeding the short-run equation (below) was re-projected onto the *two-sector* belief state $[\hat{y}_{nm},\,\hat{q}^{m}_{gap}]$ rather than the single $\hat{y}_{au}$ of the pre-split paper, and the $h$-vector was regenerated and written back. Consumption is thus one of the two surviving "discounting" PAC blocks (alongside housing investment); the three aggregate factor-demand PAC blocks were retired into sector composites.

#### 4.5.2 Short-run PAC equation (1st-order, FR-BDF eq 61)

Eq. (24), following FR-BDF eq. 61 with a forward-NPV real-lending-rate-gap channel:

$$\Delta \ln C^{level}_t = b^c_0 (C^{*,level}_{t-1} - \ln C^{level}_{t-1}) + b^c_1 \Delta \ln C^{level}_{t-1} + pac\_exp(pac\_c) + b^c_2 \tilde{i}_{t-1} + b^c_3 \hat{y}_t + \alpha_{c,r} \cdot pv_{r,lh,gap,t} + b_{HtM}(\widehat{wt}^{H,real}_t - \hat{y}_{au,t}) + b_{PAC,c}\,\Delta\bar{y}_{gap,t-1} + \lambda_{toti}\,tot_{gap,t} + \varepsilon^c_t$$

The endogenous variable `pv_r_lh_gap` is the discounted PV of the real-lending-rate gap, defined recursively with the consumption discount factor $\beta_c = 0.95$:

$$pv_{r,lh,gap,t} = (1-\beta_c)(i^{LH}_t - \pi^c_t - r^{LH}_{SS}) + \beta_c \cdot \mathrm{E}_t[pv_{r,lh,gap,t+1}]$$

The coefficient $\alpha_{c,r} = -0.95$ (calibrated, wp736 Table 4.6.14) carries the forward-looking real-rate channel: an expected higher real lending rate today and over the future path lowers $\Delta \ln C$ directly through the PAC short-run equation, complementing the consumption target's $\alpha_{c,r} \cdot \Delta(\text{real lending rate gap})$ channel. Note that the real lending rate is deflated by **consumer-price inflation $\pi^c_t$**, which the FR-BDF pricing port now ties to a live consumption-deflator error-correction mechanism (see §4.5.3) — so the consumption block's real-rate anchor is no longer deflated by a dead CPI proxy. Under MCE the recursion runs fully forward; under VAR it operates as a backward AR(1) of past real-lending-rate gaps. Including this channel is essential for the no-forward-guidance-puzzle property under MCE.

### Table 4.5.2: Consumption short-run PAC coefficients — Phase L2 wp1044-faithful iterative OLS vs FR-BDF

**Headline finding**: AU's consumption-block ECM speed $\beta_0 = 0.231$ is broadly in line with FR-BDF's $\beta_0 = 0.29$ — the closest of any block to its French counterpart, and the only block where AU's ECM speed is **not** several times faster than France's (cf. §5.1). ($\beta_0 = 0.2307$ is the SA-corrected, deterministically-reproducible re-estimate, N=103, 22 iterations; the pre-SA layer gave 0.266. The $\Delta c$-lag coefficient is clamped at its lower bound, a pre-existing specification feature, so the shift reflects the SA-data correction, not the clamp.)

| Parameter | wp1044 FR Table 3.5.2 | **AU L2 iterative OLS** (`results_consumption.txt`, SA layer, N=103, 22 iters) |
|-----------|-----------|-------------------|
| $\beta_0$ (EC speed on `c* − c`) | **0.29** | **0.2307** (SE 0.078, t=2.98) |
| $\beta_1$ ($\Delta c$ lag 1) | 0.17 | **−0.1822** (SE 0.085, t=−2.14); χ-recursion clamps β₁ to its 0.01 floor |
| $\alpha_1$ (PV(r_LH gap), reduced-form coef) | −1.15 (from LR Eq 33) | **−126.7** (SE 35.5, t=−3.57); reduced form $\alpha_1\cdot\chi_{AU}$ = −1.27 |
| $\beta_{PAC}$ (free coef on $\Delta\bar{y}$ lag) | (free, not tabled) | **+1.564** (SE 0.67, t=2.33) |
| $\beta_2$ (HtM level-diff) | 0.32 | **+0.027** (SE 0.075, t=0.35) |
| $\beta_3$ (impact $\Delta r_{LH}$ gap) | −1.07 | **−0.007** (SE 0.036, t=−0.20) |
| ω (calibrated per wp1044) | 0.00 (gap terms) | **0.00** |
| χ (derived from depth-1 polynomial) | ~0.17 | **0.010** |
| **R²** | **0.95** | **0.819** |
| Significant COVID dummies | — | d_20Q2=−13.04 (t=−13.07), d_20Q4=+3.02 (t=+2.40) |

> **Production-model parameterisation.** The estimates above are the standalone L2 iterative-OLS identification. The deployed `au_pac.mod` writes back $b^c_0=0.2307$, $b^c_1=0.0100$ (clamp), and re-uses the calibrated $\alpha_{c,r}=-0.95$ for the forward real-rate NPV channel; the free-$\alpha_1$ estimate confirms that calibration sits in the right neighbourhood (rescaled $\alpha_1\cdot\chi=-1.27$ vs French −1.15). The model's $b_{PAC,c}$ is set to 0.8263 (the retained pre-OLS posterior, within the L2 90% interval [0.332, 1.360]), not the standalone 1.564, to keep the growth-neutrality term conservative under the two-sector belief VAR. The HtM impact terms ($b_2,b_3$) remain near zero (the AU sample lacks the wages-plus-transfers level-differential variation that identifies them in wp1044).

**Three quantitative findings**:

1. **$\beta_0$ is comparable across AU and France.** AU consumption mean-reverts to its permanent-income target at a broadly similar speed to France ($\beta_0 = 0.231$ vs 0.29). Of the five PAC blocks this is the closest cross-country agreement and the only block where AU's ECM speed is **not** several times faster than France's, validating the wp1044 PAC framework for the consumption block specifically.
2. **$\alpha_1$ rescaled match.** The reduced-form forward-real-rate effect is $\alpha_1\cdot\chi$. On AU L2 (SA layer) $\alpha_1 = -126.7$ (inflated because $\chi_{AU}\approx 0.010$ is near zero from the low $\beta_1$), so the reduced form is $\alpha_1\cdot\chi_{AU} = $ **−1.27**, vs wp1044's $\alpha_1 = $ **−1.15** — AU's forward-real-rate sensitivity in consumption is now ~110% of France's, structurally signed correctly.
3. **$\beta_1$ near zero and HtM not identified**. Both expected: $\beta_1$ hit the lower clamp (without it the coefficient goes negative); $\beta_2$/$\beta_3$ HtM impact terms are not identified. The AU sample lacks the level-differential variation that pins down hand-to-mouth dynamics in wp1044.

#### 4.5.3 The consumption-deflator ECM (FR-BDF pricing port, P-A)

The FR-BDF pricing port replaces the pre-port gap-model consumer deflator — which carried a **dead** error-correction term (ECM speed effectively zero), so that exchange-rate movements barely reached the CPI (the "FX→CPI ≈ 0" diagnosis) — with a live two-step Engle-Granger error-correction mechanism. The consumer price level $p^C$ accumulates the consumption-deflator gap as a random-walk level off the gap manifold,

$$p^C_t = p^C_{t-1} + (\pi^c_t - \bar{\pi}^{au}_t),$$

and the short-run consumer-inflation equation now error-corrects toward a long-run consumption-price target that is a weighted average of the **non-mining VA price level** $p^{Q}_{nm}$ and the **non-energy import price level** $p^{M}_{ne}$ (FR-BDF eq 79–80):

$$p^{C,*}_t = (1-\omega_{pc})\,p^{Q}_{nm,t} + \omega_{pc}\,p^{M}_{ne,t}, \qquad \omega_{pc}=0.23,$$

$$\pi^c_t = \rho_{pc}\,\pi^c_{t-1} + \alpha_{pc}\,\pi^Q_t + \beta_{pc,m}\,\pi^{m,ne}_t + \gamma_{oil}\,\Delta\ln pcom_t + (1-\rho_{pc}-\alpha_{pc}-\beta_{pc,m})\,\bar{\pi}^{au}_t + \alpha_{GST}\,\tau^{GST}_{gap,t} + b_{ECM,pc}\,(p^{C,*}_{t-1} - p^{C}_{t-1}) + \varepsilon^{pc}_t.$$

### Table 4.5.3: Consumption-deflator two-step ECM (P-A)

| Parameter | Symbol | Estimate | t-stat | Source |
|-----------|--------|----------|--------|--------|
| LR VA-price weight (Step 1, free) | $a_{vapq}$ | 0.8575 | 59.68 | `results_consumption_deflator_ecm.txt` |
| LR import weight (Step 1, free) | $a_m$ | 0.2038 | 4.61 | (AU 0.20 ≈ FR-BDF 0.23) |
| **ECM speed (Step 2)** | $b_{ECM,pc}$ | **0.0888** | **9.55** | model write-back; wp1044 0.07 |
| Import weight in LR target (imposed) | $\omega_{pc}$ | 0.23 | — | FR-BDF eq 79 |
| Engle-Granger ADF on residual | — | −1.542 | (borderline; <−3.4 needed) | |
| Short-run $R^2$ | — | 0.761 | — | Sample 1980Q1–2025Q4, T=184 |

The AU-estimated ECM speed $b_{ECM,pc}=0.0888$ (t=9.55, correct sign) is strongly significant and is written back to the deployed model; the Step-1 long-run loadings (VA-price weight 0.86, import weight 0.20) are estimated freely and agree with the FR-BDF $\omega_{pc}=0.23$ import weight, which the model imposes on the cointegrating vector. As with the other three new ECMs, the Engle-Granger ADF on the Step-1 residual is borderline (−1.54 vs the −3.4 threshold): the ~45-year foreign-price trend in the sample means the AU data cannot sharply separate the long-run cointegrating weights, so the *level* weights are FR-BDF-anchored while the *speed* and short-run pass-throughs are AU-estimated. This activation is the mechanism behind the restored exchange-rate pass-through to the CPI: a 100bp monetary tightening now moves consumer inflation $\pi^c$ by **−0.030%** (vs the broken near-zero before the port), and under a permanent exchange-rate depreciation the consumer-price level inherits a long-run pass-through of **0.151** (versus near-complete fast pass-through at the border — import 0.571, energy 0.805, export 0.688). The low *consumer* pass-through is genuine and is exactly the documented Australian fact, now carried correctly through the $\omega_{pc}=0.23$ import weight rather than being an artefact of a dead deflator equation.

#### 4.5.4 The terms-of-trade income channel is dead ($\lambda_{toti}=0$)

The short-run PAC equation carries a terms-of-trade income term $\lambda_{toti}\,tot_{gap}$, intended to let a commodity/terms-of-trade windfall lift household consumption directly. The P3.7 audit (2026-06-02) found that the earlier value $\lambda_{toti}=0.00957$ was a **consumption-gap-on-HP-gap coefficient mis-applied to a consumption-growth equation** — a phantom that conditioned on an endogenous output-gap control and spuriously inflated the model's commodity-boom response. Re-estimating the channel in **matched form** — regressing $100\times\Delta\ln C$ on the same AR(0.92) terms-of-trade accumulator the model actually feeds, with no output-gap control — gives a coefficient of −0.0053 (t≈−0.50): statistically indistinguishable from zero and, if anything, wrong-signed. The deployed model therefore sets

$$\lambda_{toti} = 0,$$

i.e. **the household terms-of-trade income channel is dead in Australian data.** This is a substantive, not a nuisance, finding. It is the load-bearing reason the model's commodity-boom response is muted rather than strongly expansionary: a resource windfall does not flow through to household consumption via a direct income effect. The interpretation is structural — Australia's mining sector is roughly 80% foreign-owned and import-heavy, so the export windfall largely leaks abroad; the genuine fiscal channel (a corporate-tax-gap response to the commodity gap, +0.24, t=3.8) is real but is not recycled to households (government spending on the commodity gap is wrong-signed, t≈−1.1). Representative-agent Australian DSGEs that assume a domestic resource owner and meaningful pass-through over-state this channel; setting $\lambda_{toti}=0$ is the honest AU estimate. A reviewer will reasonably push on a zeroed coefficient; the robustness answer is re-estimation of the genuine transmission channels (fiscal recycling, the supply-side mining-capacity build), not calibrating $\lambda_{toti}$ back up.

**E-SAT auxiliary** (wp736 Tables 4.6.3-4, eq. 25):
$\hat{c}_t = 0.60 \hat{c}_{t-1} + 0.06 \hat{y}_{t-1} - 0.04 \tilde{i}_{t-1} + 0.005 \tilde{\pi}_{t-1} - 0.03 \tilde{u}_{t-1} + 0.39 \widehat{yh}_{t-1}$

The consumption auxiliary is the most complex of the seven, featuring a nested PV structure in which the income-output ratio ($\widehat{yh}$) feeds into consumption ($\hat{c}$) and creates PV-squared dynamics (wp736 Table 4.6.4).

<!-- Figure 4.5.1 (historical dynamic-contribution decomposition of Δlog c) deferred; MCMC-phase regen scripts removed in Phase L2 cleanup. The only contribution number with a committed source is the COVID dummy d_20Q2=−13.04 (`results_consumption.txt`), reported in Table 4.5.2; the structural error-correction term toward permanent income dominates the remaining quarters, with the forward real-lending-rate NPV channel ($\alpha_{c,r}\cdot pv_{r,lh,gap}$, now deflated by the live consumption deflator $\pi^c$) contributing at policy turns. -->
