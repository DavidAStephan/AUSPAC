### 4.3 Value-added price (composite of market branches, FR-BDF Section 4.4)

The VA-price deflator is central because it enters every other price equation — the consumption, investment, import and export targets all anchor on it — so it is the channel through which expectations and factor costs propagate into economy-wide price setting. Two structural changes since the single-sector draft govern this section. First, the P3.6 industry split means the model no longer carries a single aggregate VA-price PAC: the aggregate $pQ^{level}_t$ is now a **composite** of a non-mining-market clone and a separately-specified mining leg. Second, the FR-BDF pricing port adds a **backward error-correction term that closes the VA-price↔real-exchange-rate gap** (the P-F closure, $\theta_{rer}=0.0067$) directly inside the non-mining VA-price equation, restoring a long-run nominal anchor to the real exchange rate without disturbing the gap manifold or the frozen PAC belief vectors.

#### 4.3.1 The composite VA-price level (P3.6 industry split)

The aggregate VA-price level is a fixed-weight combination of the non-mining-market deflator and the mining deflator (`au_pac.mod:1347`):

$$pQ^{level}_t = w^{pQ}_{nm}\, pQ^{level}_{nm,t} + w^{pQ}_{m}\, p^{level}_{Qm,t}$$

with $w^{pQ}_{nm} = 0.6022$ and $w^{pQ}_{m} = 0.1166$ (the I-O value-added bridge weights). The non-market-public and ownership-of-dwellings branches (combined share $\approx 0.281$) carry zero deviation from trend in the deflator block, so they enter the composite only through the trend and contribute no cyclical VA-price dynamics. The reported VA-price inflation rate is recovered as a first difference of the composite level plus the steady-state anchor (`au_pac.mod:1583`):

$$\pi^Q_t = (pQ^{level}_t - pQ^{level}_{t-1}) + \pi^{ss}_{au}.$$

The retirement of the aggregate VA-price PAC into this composite is one of the three factor-demand-block retirements of the split (the others being employment, §4.4, and business investment, §4.6); each replaces a single economy-wide PAC with a non-mining clone plus a sector-specific leg.

**The mining VA deflator (world-price taker).** The mining leg is a thin, no-PAC accumulator. Its inflation rate is governed by a world-price-taker rule (`au_pac.mod:1679`):

$$\pi^{Q}_{m,t} = \rho_{pQm}\, \pi^{Q}_{m,t-1} + \alpha_{pQm}\, \Delta \ln pcom_t + (1 - \rho_{pQm} - \alpha_{pQm})\, \bar\pi^{au}_t,$$

with $\alpha_{pQm}=1$ and $\rho_{pQm}=0$, so that $\pi^{Q}_{m,t} = \Delta \ln pcom_t$: the mining VA deflator passes the commodity price through one-for-one with no domestic anchor, consistent with Australia's status as a price-taker in resource exports. The mining VA-price level is the corresponding random-walk accumulator $p^{level}_{Qm,t} = p^{level}_{Qm,t-1} + \pi^{Q}_{m,t}$ (`au_pac.mod:1626`). This is why the composite $\pi^Q$ responds so strongly to a commodity-price shock — a 10% commodity-price boom lifts composite $\pi^Q$ to **+1.30% @Q1** (`paper_irf_peaks.txt`, manifest §2.2), traced in full in the open-economy/commodity diagnosis (§9): the $w^{pQ}_m = 0.1166$ weight on a full-pass-through mining leg dominates the muted non-mining response.

#### 4.3.2 Non-mining VA-price target (factor-price frontier, FR-BDF eq 38)

**Theoretical motivation** (FR-BDF wp736 §4.4.1 / Dubois et al. 2026 §3.5.15). The long-run non-mining VA price is anchored to the CES dual cost function; in log-deviation form the implied target inflation is

$$\pi^{Q*}_t \approx \rho^*_{pQ} \pi^{Q*}_{t-1} + \gamma_{ULC} \Delta \ln ULC_t + \gamma_{UCK} \Delta \ln UC^K_t + (1 - \rho^*_{pQ} - \gamma_{ULC}) \bar{\pi}_t$$

with $\gamma_{ULC} = (1-\alpha_{nm})\sigma_{nm}$ and $\gamma_{UCK} = \alpha_{nm}\sigma_{nm}$. After the industry split, the CES dual is re-estimated on the **non-mining sector alone using a domestic (DFD) deflator** rather than the aggregate GDP IPD, which had injected mining export prices and produced a spurious low elasticity. The sector-estimated factor-demand elasticity is $\sigma_{nm}=0.545$ (t=12.9, R²=0.61) on capital share $\alpha_{nm}=0.35$, giving the live cost-push pass-throughs $\gamma_{ULC,nm}=0.3543$ and $\gamma_{UCK,nm}=0.1908$ (`au_pac.mod:901-902`). These are close to both the FR-BDF 2026 estimate ($\sigma=0.50$) and the pre-split aggregate calibration ($\sigma=0.5366$), but now data-justified for the non-mining sector.

**Implementation note.** As in the single-sector draft, AU-PAC does not carry the analytical $\pi^{Q*}$ as a separately-coded structural equation. Following FR-BDF wp736 Table 4.4.4 and ECB-BASE WAPRO conventions, the canonical target is the var_model state $\widehat{\pi Q}_t$ (`piQ_hat`) described in §4.3.3, with the CES factor-price frontier serving as the theoretical reference for the long-run anchor. After the P3.7 audit, the `piQ_hat` belief target loads on the **non-mining gap** $\hat{y}_{nm,t-1}$ rather than the aggregate $\hat{y}_{au,t-1}$ (`au_pac.mod:1357`), so the realised target is consistent with the frozen clone belief vectors, which were generated from a belief VAR that already excluded the $0.118\,q^m_{gap}$ mining contamination; no h-vector regeneration was required.

#### 4.3.3 Non-mining short-run PAC equation, with the P-F real-RER closure (FR-BDF eqs 44 + Section 4.4 closure)

The live non-mining VA-price equation (`au_pac.mod:1427`) is the short-run PAC plus the FR-BDF CES cost-push terms plus the new backward RER error-correction term:

$$\Delta pQ^{level}_{nm,t} = b^{pQ}_0 (\widehat{\pi Q}_{t-1} - pQ^{level}_{nm,t-1}) + b^{pQ}_1 \Delta pQ^{level}_{nm,t-1} + pac\_exp(pac\_pQ\_nm) + b^{pQ}_2 \hat{y}_{nm,t}$$
$$+\; \gamma_{ULC,nm}(\Delta \ln ULC_t - \bar\pi^{au}_t) + \gamma_{UCK,nm}\Delta \ln UC^K_t \;+\; \theta_{rer}\big(pcm^{aud,level}_{t-1} - pQ^{level}_{nm,t-1}\big) + \varepsilon^{pQ}_{nm,t}$$

The first line is the standard PAC structure: the ECM term pulls $pQ^{level}_{nm}$ toward the var_model target $\widehat{\pi Q}_{t-1}$, $b^{pQ}_1$ adds intrinsic persistence, $pac\_exp(pac\_pQ\_nm)$ is the closed-form discounted-sum projection of future $\widehat{\pi Q}$ (the belief now keyed off $\hat{y}_{nm} + q^m_{gap}$), and $b^{pQ}_2$ is the contemporaneous output-gap term. The CES cost-push terms enter in **gap form** so that steady-state neutrality holds ($\Delta \ln ULC = \bar\pi^{au}$ and $\Delta \ln UC^K = 0$ at the SS); these are contemporaneous structural terms in $pQ^{level}_{nm}$ and sit outside the belief VAR, so they too required no h-regeneration.

**The P-F VA-price↔real-RER closure ($\theta_{rer}$).** The final structural term is the FR-BDF pricing-port deliverable for this section. It is a **backward** error-correction term on both lags, pulling the non-mining VA-price level toward the FX-bearing commodity-import price level $pcm^{aud,level}$ that is carried as a random-walk accumulator off the gap manifold (driven by the orthogonal $\varepsilon^{e}_{perm}/\varepsilon^{pcm}_{f}$ shocks, not by $\varepsilon^{i}$). Because it references only lagged levels — there is no contemporaneous feedback, and it bypasses $\widehat{\pi Q}$ and the belief VAR entirely — it leaves the PAC expectation policy function untouched and requires **no h-vector regeneration**. The speed is AU-estimated by two-step Engle-Granger (`data/estimate_va_price_rer_ecm.m`, 1970Q2–2025Q4, T=223, HAC lag=4):

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $a$ (long-run FX → VA price) | **2.3444** | 7.78 | EG-ADF on resid $=-1.496$ (borderline vs $-3.4$) |
| 2 (SR) | $\theta_{rer}$ (RER-ECM speed) | **0.0067** | 5.04 | $R^2_{SR}=0.3592$; the value used in the model |

Source: `data/pac_blocks/results_va_price_rer_ecm.txt`. As with the other three new FR-BDF ECMs (import, export, consumption deflators, §4.9), the cointegrating EG-ADF is borderline — the ~55-year foreign-price trend means AU data cannot sharply separate the long-run weight, so the level coefficient $a$ is large and the long-run anchor is FR-BDF-shaped. What is genuinely AU-estimated and strongly significant is the **adjustment speed** $\theta_{rer}=0.0067$ (t=5.04, positive as required for stability); this is the load-bearing object. The speed is deliberately small: VA is a domestic-content aggregate, so the real-RER gap closes very slowly, which is exactly why the permanent FX pass-through onto VA prices is near-zero (§4.3.4).

### Table 4.3.3: Non-mining VA-price short-run coefficients (Phase L2 iterative OLS vs wp1044)

| Parameter | wp1044 FR Table 3.3.3 | **AU L2 iterative OLS** (`results_va_price.txt`, N=108) |
|-----------|-----------------------|--------------------------------------------------------|
| $b^{pQ}_0$ (EC speed on $\widehat{\pi Q} - pQ$) | 0.05 | **0.2580** (t=4.55) |
| $b^{pQ}_1$ ($\pi Q$ lag) | 0.20 | **0.3039** (t=3.30) |
| $b^{pQ}_2$ (contemp $\hat{y}_{nm}$) | 0.09 | **−0.0760** (t=−0.71) |
| $\omega$ (calibrated per wp1044) | 0.62 | 0.62 |
| $\chi$ (derived, depth-1 polynomial) | ~0.03 | 0.174 |
| Derived growth-neutrality coef $(1-\beta_1-\omega)$ | 0.18 | 0.076 |
| $R^2$ | 0.61 | 0.41 |

Source: `data/pac_blocks/results_va_price.txt` (manifest §3.2). Three points carry over from the single-sector estimation and remain valid for the non-mining clone:

- **$b^{pQ}_0 = 0.258$ is roughly $5\times$ the wp1044 FR value of 0.05.** The Phase-L2 ECM regressor is the structural price-level gap $\widehat{\pi Q} - pQ$ (the var_model state), not the output-gap-lag proxy used pre-L2; this larger speed is the AU-vs-FR ECM-speed gap catalogued for every PAC block.
- **$b^{pQ}_2$ is wrong-signed on the output gap** ($-0.076$, t=$-0.71$), statistically indistinguishable from zero. The output-gap-to-VA-price channel runs primarily through the CES cost-push terms ($\gamma_{ULC,nm}+\gamma_{UCK,nm}=0.545$) rather than the ad-hoc short-run term, consistent with wp1044's design; under the OLS-over-calibration rule the wrong-signed estimate is written back verbatim.
- **$R^2 = 0.41$ vs wp1044's 0.61.** The remaining gap is that wp1044's auxiliary VAR includes the wage Phillips and Okun equations as explicit auxiliaries feeding the construction of the target, whereas AU-PAC enters that channel through the single effective-wage state in the block VAR (the $a_{pQ,w}=0.4367$ loading); see §4.3.3 residual-gap note.

#### 4.3.3a E-SAT auxiliary regression for the target (FR-BDF Table 4.4.4)

The var_model auxiliary equation that defines the canonical target $\widehat{\pi Q}$ projects it onto the augmented E-SAT state (`au_pac.mod:1357`):

$$\widehat{\pi Q}_t = \rho_{pQ,aux}\,\widehat{\pi Q}_{t-1} + a_{pQ,y}\,\hat{y}_{nm,t-1} + a_{pQ,i}\,\tilde{i}_{t-1} + a_{pQ,\pi}\,\tilde{\pi}^{au}_{t-1} + a_{pQ,u}\,\tilde{u}_{t-1} + a_{pQ,w}\,\tilde{\pi}^w_{t-1} + a_{pQ,GST}\,\tilde{\tau}^{GST}_{t-1} + \varepsilon^{aux,pQ}_t$$

with the production values $\rho_{pQ,aux}=0.334$ (90% CI $[0.191,0.476]$), $a_{pQ,y}=0.043$ on the **non-mining** gap, and $a_{pQ,w}=0.4367$ (Phase-U AU re-estimate). Compare FR-BDF wp736 Table 4.4.4, which reports a more persistent $\rho_{pQ,aux}=0.70$ and a contemporaneous wage coefficient of 0.59; AU-PAC applies its wage loading to the **lagged** wage-inflation gap because the var_model requires pure-VAR form. The defining change at the split is the regressor $a_{pQ,y}$ keying off $\hat{y}_{nm}$ rather than $\hat{y}_{au}$, so that the belief target excludes the mining utilisation gap — matching the frozen clone h-vectors.

#### 4.3.4 Dynamics: cost-push shock and permanent FX pass-through

Two diagnostics characterise the composite VA-price block in the current model (both regenerated from the live `au_pac.mod`, manifest §2.2–2.3).

**Cost-push shock ($\varepsilon^{pQ}_{nm}$, 1pp, scaled ×1.43).** A one-percentage-point non-mining cost-push shock raises VA-price inflation $\pi^Q$ by **+0.6875%** on impact and consumer inflation $\pi_c$ by +0.119%, and is mildly contractionary on output ($\ln Q$ trough $-0.0370\%$ @Q12; $\hat{y}_{au}\,-0.026\%$). The exchange-rate gap moves only $+0.025\%$. This is the canonical supply-shock signature: the deflator that anchors every other price moves, output contracts modestly, and the central bank leans against the inflation. Source: `paper_irf_peaks.txt` (manifest §2.2).

**Permanent FX pass-through onto VA prices.** Under a permanent +1-std depreciation (the random-walk $e\_level$ shock, $\varepsilon^{e}_{perm}$, orthogonal to $\varepsilon^i$; FX normaliser @Q200 = 1.00001), the non-mining VA-price level $pQ^{level}_{nm}$ rises to **+0.0253 @Q200**, i.e. a long-run pass-through of **0.025** (`permanent_fx_irf_report.txt`, manifest §2.3). This near-zero VA pass-through is the direct numerical consequence of the small RER-ECM speed $\theta_{rer}=0.0067$: domestic value added is overwhelmingly domestic-content, so a permanent currency move barely raises the domestic VA deflator. It contrasts sharply with the fast, near-complete **border** pass-through (import 0.571, energy 0.805, export 0.688) and the genuinely low **consumer** pass-through (0.151, via the $\omega_{pc}=0.23$ import weight in $\pi_c$). The asymmetry — fast border ERPT, slow VA and consumer ERPT — is the documented Australian pricing fact that the gap model previously could not represent, and is now carried correctly. Real neutrality is confirmed: under the same permanent FX shock $\ln Q$, $s_{gap}$ and $\hat{y}_{au}$ all return to $\approx 0$ @Q200.

<!-- Figure 4.3.1 (historical dynamic-contribution decomposition of Δlog pQ) deferred; MCMC-phase regen scripts removed in Phase L2 cleanup. -->
