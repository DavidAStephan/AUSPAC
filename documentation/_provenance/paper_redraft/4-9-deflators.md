### 4.9 Demand deflators (FR-BDF two-step ECM system)

The deflator block is the heaviest single change between this draft and the single-sector working paper. The earlier text described AU-PAC's eight demand deflators as **single-equation reduced forms** — own-lag persistence, a contemporaneous VA-price and import-price term, and a growth-neutrality anchor on $\bar\pi$ — and explicitly recorded that the model carried no long-run target levels and no error-correction structure, the deviation from FR-BDF being a deliberate "AU estimation-tractability" simplification. That simplification had a documented cost: it left the consumer-price exchange-rate channel dead (the §0.P3.7 "FX→CPI ≈ 0" diagnosis), and the non-energy import deflator carried a perverse contemporaneous flow term $\beta_{pm,ne}\,s^{gap}_t$ whose OLS coefficient came back at $-8.59$. The FR-BDF pricing port replaces the entire reduced-form block with the genuine **FR-BDF two-step Engle–Granger error-correction system**: each deflator now error-corrects toward an FX-bearing cointegrating *price level*, carried as a random-walk accumulator off the gap manifold, so that a permanent exchange-rate move passes through **permanently** to nominal prices while long-run monetary neutrality is preserved. This section documents the new architecture, the four AU-estimated ECMs (import, energy, export, consumption), the mechanical government deflator, and the permanent-pass-through ↔ monetary-neutrality reconciliation.

#### 4.9.0 The FX-bearing price-level infrastructure (the P-C foundation)

The conceptual obstacle to porting FR-BDF's deflator block was that FR-BDF's deflators error-correct toward *level cointegrating relationships*, whereas AU-PAC is a pure gap/deviation model in which $\max|\text{steady state}| = 0$. The port resolves this by introducing three FX-bearing price *levels* as backward random-walk accumulators that live **off the gap manifold** — the same idiom AU-PAC already used for the foreign price level $\ln P^*$ (`au_pac.mod:1738-1750`):

$$pcm^{f,level}_t = pcm^{f,level}_{t-1} + \varepsilon^{pcm}_{f,t}, \qquad e^{level}_t = e^{level}_{t-1} + \varepsilon^{e}_{perm,t} + (s^{gap}_t - s^{gap}_{t-1})$$
$$pcm^{aud,level}_t = pcm^{f,level}_t + e^{level}_t, \qquad p^{oil,aud,level}_t = p^{oil,usd,level}_t + e^{level}_t.$$

Each level carries a single unit root (BK-tolerated, exactly as $\ln P^*$ does), driven by the two new permanent shocks $\varepsilon^{pcm}_{f}$ (permanent foreign-commodity-price level) and $\varepsilon^{e}_{perm}$ (permanent FX level). Two design properties make this safe. First, the permanent shocks are **orthogonal to the monetary shock $\varepsilon^i$**: the $e^{level}$ law adds only the *transitory* exchange-rate gap change $(s^{gap}_t - s^{gap}_{t-1})$ on top of the permanent component, so a monetary shock — which moves $s^{gap}$ but reverts it — produces **zero permanent FX movement** and the Q200 neutrality result is untouched. Second, the levels enter the model **only through stationary ECM target *differences*** — never as a jumper, a gap, or a belief-VAR regressor — so the Blanchard–Kahn count is unchanged ($n_{exp}=5$, $\max|\text{eig}|=1.08726$; manifest §1). This is the FR-BDF level-cointegration architecture mapped onto a gap model, and it is the foundation on which the four ECMs below are built.

#### 4.9.1 General form

Each demand deflator now has the FR-BDF two-step structure: a **Step-1 cointegrating long-run target level** $p^{j,*}$ formed as a weight on the domestic non-mining VA-price level and one or more FX-bearing competitor levels, and a **Step-2 short-run equation** combining own-lag persistence, a contemporaneous VA-price term, a short-run pass-through on the *change* in the relevant FX-bearing level, and an error-correction term $b^j_{ECM}(p^{j,*}_{t-1} - p^{j,level}_{t-1})$ that pulls the realised price level back toward its target:

$$\pi^j_t = \rho_j\,\pi^j_{t-1} + \alpha_j\,\pi^Q_t + (1-\rho_j-\alpha_j-\beta_{j,m})\,\bar\pi_t + \beta_{j,m}\,\pi^M_t + b^j_{sr}\,\Delta(\text{FX-level})_t + b^j_{ECM}\big(p^{j,*}_{t-1} - p^{j,level}_{t-1}\big) + \varepsilon^j_t.$$

The growth-neutrality property of the old reduced forms is retained — at the steady state $\pi^j = \pi^Q = \bar\pi$, every FX level is constant so $\Delta(\text{FX-level})=0$, and the cointegrating gap $p^{j,*}-p^{j,level}=0$, so the ECM and short-run terms vanish and the deflator inherits the SS inflation rate — but the model now additionally pins the *cumulative* price trajectory to a genuine target level. The realised price levels are recovered as random-walk accumulators of each deflator's deviation from the anchor, e.g. $p^{C,level}_t = p^{C,level}_{t-1} + (\pi^c_t - \bar\pi^{au}_t)$ (`au_pac.mod:1544`), and similarly for $p^{M,ne,level}$, $p^{M,e,level}$, $p^{X,level}$, $p^{IB,level}$, $p^{IH,level}$.

**Estimation honesty: borderline cointegration.** A caveat carries through all four new ECMs and is stated once here. Australia's ~55-year foreign-price trend means the Step-1 Engle–Granger ADF statistics on the residuals are **borderline** (between $-1.5$ and $-2.8$, against the $\approx -3.4$ threshold for clean cointegration). Consequently the **long-run cointegrating weights are FR-BDF-anchored** where AU data cannot sharply separate them. What is genuinely AU-estimated, and (except the borderline export speed) strongly significant, is the **ECM adjustment speed** and the **short-run pass-through** in each block — these are the load-bearing dynamic objects. We flag the imposed weights explicitly in each table.

#### 4.9.2 Non-energy import deflator (P-D)

The non-energy import price error-corrects toward a target that mixes the domestic non-mining VA price and the FX-bearing foreign-competitor price in AUD (`au_pac.mod:2043-2047`):

$$p^{M,ne,*}_t = \beta^{pm}_0\,pQ^{level}_{nm,t} + (1-\beta^{pm}_0)\,pcm^{aud,level}_t$$
$$\pi^{M,ne}_t = \rho_{pm,ne}\,\pi^{M,ne}_{t-1} + \alpha_{pm,ne}\,\pi^Q_t + (1-\rho_{pm,ne}-\alpha_{pm,ne})\,\bar\pi^{au}_t + b^{pm}_{sr}\,\Delta pcm^{aud,level}_t + b^{ne}_{ECM}\big(p^{M,ne,*}_{t-1} - p^{M,ne,level}_{t-1}\big) + \varepsilon^{pm,ne}_t.$$

This **replaces the perverse contemporaneous flow** $\beta_{pm,ne}\,s^{gap}_t$ (the $-8.59$ OLS pathology) with a structurally disciplined short-run FX pass-through onto the *change* in the AUD competitor-price level, plus an error-correction term that delivers the long-run pass-through. The block is estimated by two-step Engle–Granger (`data/pac_blocks/estimate_import_price_ecm.m`, 1970Q2–2025Q4, T=223, HAC lag 4):

##### Table 4.9.1: Non-energy import deflator two-step ECM (P-D)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $\beta^{pm}_0$ (VA-price weight) | **0.4255** | 11.48 | EG-ADF on resid $=-2.767$ (borderline); imposed at $\beta_0=0.44$ |
| 1 (LR) | $b_{fx}$ (FX pass-through, free) | $-0.9616$ | $-12.56$ | unconstrained LR ERPT $0.96$; model uses conservative $(1-0.44)=0.56$ |
| 2 (SR) | $b^{pm}_{sr}$ (short-run FX, $\Delta\ln$ TWI) | **0.5494** | $-15.14$ | fast at-the-dock ERPT; $R^2_{SR}=0.5747$ |
| 2 (SR) | $b^{ne}_{ECM}$ (ECM speed) | **0.0255** | $-2.27$ | AUSPAC convention $+(p^*-p^{level})$; FR-BDF $\approx 0.07$ |

Source: `data/pac_blocks/results_import_price_ecm.txt`. The headline AU finding is that **border exchange-rate pass-through is fast and near-complete**: the unconstrained long-run FX coefficient is $0.96$, and the short-run pass-through onto the change in the AUD competitor price is $0.55$ (t=$-15.1$). We impose the conservative FR-BDF $(1-\beta_0)=0.56$ long-run weight on $pcm^{aud}$ rather than the unconstrained $0.96$, because the EG-ADF is borderline ($-2.77$); the AU-estimated $\beta_0=0.43$ on the VA price is itself extremely close to the FR-BDF split. The persistence and contemporaneous VA-price slopes are taken from the standalone OLS ($\rho_{pm,ne}=0.2230$, $\alpha_{pm,ne}=0.0568$, the latter insignificant).

#### 4.9.3 Energy import deflator (P-B)

Energy imports — overwhelmingly oil — error-correct toward the oil-in-AUD level $p^{oil,aud,level} = p^{oil,usd,level} + e^{level}$, so that a permanent FX or oil-price move raises energy import prices permanently (`au_pac.mod:2052-2059`):

$$p^{M,e,*}_t = \beta^{pm,e}_0\,p^{oil,aud,level}_t + (1-\beta^{pm,e}_0)\,pQ^{level}_{nm,t}$$
$$\pi^{M,e}_t = \rho_{pm,e}\,\pi^{M,e}_{t-1} + \alpha_{pm,e}\,\pi^Q_t + (1-\rho_{pm,e}-\alpha_{pm,e})\,\bar\pi^{au}_t + b^{pm,e}_{sr}\,\Delta p^{oil,aud,level}_t + b^{e}_{ECM}\big(p^{M,e,*}_{t-1} - p^{M,e,level}_{t-1}\big) + \varepsilon^{pm,e}_t.$$

The energy block is **calibrated** rather than AU-estimated, because there is no clean AU energy-import-price split: the long-run oil-in-AUD weight is $\beta^{pm,e}_0=0.80$, the short-run pass-through $b^{pm,e}_{sr}=0.80$ (the old `beta_pm_e_com`, now incorporating FX through $p^{oil,aud,level}$), and the ECM speed $b^{e}_{ECM}=0.10$ (energy prices adjust fast), with $\rho_{pm,e}=0.10$ and $\alpha_{pm,e}=0.05$ (`au_pac.mod:1225-1233`). This high oil-dominated pass-through is what produces the largest of the five permanent FX elasticities (0.81, §4.9.7). The composite import deflator used by the GDP-deflator identity is the energy/non-energy weighted average $\pi^M_t = w^{m}_{ne}\,\pi^{M,ne}_t + w^{m}_e\,\pi^{M,e}_t$ with $w^m_{ne}=0.95$, $w^m_e=0.05$ (`au_pac.mod:2062-2063`). Introducing the energy/non-energy split is itself an upgrade over the single-aggregate $\pi^M$ of the previous draft, which the old text flagged as a known gap relative to FR-BDF wp1044 §3.6.

#### 4.9.4 Export deflator (P-E)

Australia is a commodity price-taker, so the export deflator error-corrects toward a target dominated by the world commodity price in AUD (`au_pac.mod:2088-2095`):

$$p^{X,*}_t = w^{px}_{va}\,pQ^{level}_{nm,t} + (1-w^{px}_{va})\,p^{oil,aud,level}_t$$
$$\pi^X_t = \rho_{px}\,\pi^X_{t-1} + \alpha_{px}\,\pi^Q_t + (1-\rho_{px}-\alpha_{px})\,\bar\pi^{au}_t + b^{px}_{sr}\,\Delta p^{oil,aud,level}_t + b^{px}_{ECM}\big(p^{X,*}_{t-1} - p^{X,level}_{t-1}\big) + \varepsilon^{px}_t.$$

Estimated by two-step Engle–Granger (`data/pac_blocks/estimate_export_price_ecm.m`, 1982Q3–2025Q4, T=174, HAC lag 4):

##### Table 4.9.2: Export deflator two-step ECM (P-E)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR) | $w_{va}$ (VA-price weight) | **0.2521** | 5.02 | renormalised to $w^{px}_{va}=0.32$ in model |
| 1 (LR) | $w_{com}$ (commodity-in-AUD weight) | **0.5163** | 12.73 | EG-ADF on resid $=-1.841$ (borderline) |
| 2 (SR) | $b^{px}_{sr}$ (short-run commodity+FX) | **0.5565** | 27.31 | on $\Delta$ A\$-commodity, incl. FX; $R^2_{SR}=0.9003$ |
| 2 (SR) | $b^{px}_{ECM}$ (ECM speed) | **0.0347** | $-1.53$ | the one borderline speed (insignificant) |

Source: `data/pac_blocks/results_export_price_ecm.txt`. The short-run commodity-plus-FX pass-through is the strongest and best-identified coefficient in the entire deflator block ($0.5565$, t=27.3, $R^2_{SR}=0.90$): export prices track the world commodity price in AUD almost mechanically. The model's $w^{px}_{va}=0.32$ is the AU estimate renormalised to the two-way share $0.2521/(0.2521+0.5163)$. The export-ECM *speed* is the one block whose Step-2 adjustment coefficient is itself only borderline significant (t=$-1.53$); we retain it under the OLS-over-calibration convention but flag it as the weakest of the four ECM speeds. The residual persistence and contemporaneous VA slopes ($\rho_{px}=0.0430$, $\alpha_{px}=-0.0333$) are insignificant standalone-OLS estimates, written back verbatim; the legacy single-equation FX and commodity coefficients (`beta_px`, `alpha_pcom`) are retired but kept declared because FX and commodity now enter through the $p^{oil,aud,level}$ ECM target.

#### 4.9.5 Consumption deflator (P-A)

The previously dead consumption-deflator ECM is now **activated**. The consumer price error-corrects toward a target that is a weighted combination of the domestic non-mining VA price and the non-energy import price (`au_pac.mod:1549-1551, 2069-2075`):

$$p^{C,*}_t = (1-\omega_{pc})\,pQ^{level}_{nm,t} + \omega_{pc}\,p^{M,ne,level}_t$$
$$\pi^c_t = \rho_{pc}\,\pi^c_{t-1} + \alpha_{pc}\,\pi^Q_t + \beta_{pc,m}\,\pi^{M,ne}_t + \gamma_{oil}\,\Delta\ln pcom_t + (1-\rho_{pc}-\alpha_{pc}-\beta_{pc,m})\,\bar\pi^{au}_t + \alpha_{GST}\,\tau^{GST}_{gap,t} + b^{pc}_{ECM}\big(p^{C,*}_{t-1} - p^{C,level}_{t-1}\big) + \varepsilon^{pc}_t.$$

Following FR-BDF wp1044 §3.6.1 Eq 51, the CPI target uses the *non-energy* import price ($\pi^{M,ne}$), energy entering separately through $\gamma_{oil}\,\Delta\ln pcom$. The ECM speed is AU-estimated by two-step Engle–Granger (`data/pac_blocks/estimate_consumption_deflator_ecm.m`, HFCE deflator 1980Q1–2025Q4, T=184, HAC lag 4, $\omega_{pc}=0.23$):

##### Table 4.9.3: Consumption deflator two-step ECM (P-A)

| Step | Object | Estimate | t-stat | Note |
|------|--------|----------|--------|------|
| 1 (LR, diagnostic) | $a_{vapq}$ (VA-price weight) | **0.8575** | 59.68 | free Step-1; EG-ADF on resid $=-1.542$ (borderline) |
| 1 (LR, diagnostic) | $a_m$ (import weight) | **0.2038** | 4.61 | AU $0.20 \approx$ FR-BDF $\omega_{pc}=0.23$ |
| 2 (SR) | $b^{pc}_{ECM}$ (ECM speed) | **0.0888** | 9.55 | correct sign, strongly significant; wp1044 0.07; $R^2_{SR}=0.7606$ |

Source: `data/pac_blocks/results_consumption_deflator_ecm.txt`. Two results matter. First, the AU-estimated ECM speed $b^{pc}_{ECM}=0.0888$ (t=9.6) is the second-best-identified coefficient in the block and is written back to the model in place of the wp1044 calibration of 0.07. Second, the free Step-1 import weight comes back at $0.20$, **validating the imposed FR-BDF consumption-deflator import weight $\omega_{pc}=0.23$** on AU data — the structural source of the genuinely low *consumer*-level pass-through. The remaining single-equation contemporaneous slopes ($\rho_{pc}=0.67$, $\alpha_{pc}=0.0006$, $\beta_{pc,m}=-0.0042$, $\gamma_{oil}=-0.0147$) are the AU "flat Phillips" OLS estimates from `results_cpi_phillips.txt` and are insignificant — consistent with the §4.4 finding that only CPI persistence is separately identified on AU data; the cumulative CPI anchoring now runs through the activated ECM rather than the contemporaneous cost-push slopes.

#### 4.9.6 Investment and government deflators

**Business and housing investment deflators (P, wp1044 §3.6.2–3.6.3).** Both retain FR-BDF ECM terms toward import-weighted level targets (`au_pac.mod:1557-1565, 2077-2083`):

$$p^{IB,*}_t = \omega_{pib}\,pQ^{level}_{nm,t} + (1-\omega_{pib})\,p^{M,level}_t, \qquad p^{IH,*}_t = \omega_{pih}\,pQ^{level}_{nm,t} + (1-\omega_{pih})\,p^{M,level}_t,$$

with $\pi^{ib}$/$\pi^{ih}$ each adding a $b_{ECM}(p^{*}_{t-1}-p^{level}_{t-1})$ term. The short-run coefficients are AU OLS ($\rho_{pib}=0.4742$, $\beta_{pib,m}=0.0971$; $\rho_{pih}=0.3663$, $\beta_{pih,m}=-0.0194$), the VA-price slopes ($\alpha_{pib}=-0.0861$, $\alpha_{pih}=-0.0554$) insignificant and written back verbatim. The ECM speeds and target weights are FR-BDF-calibrated ($b_{ECM}=0.07$; $\omega_{pib}=0.72$, $\omega_{pih}=0.17$) since AU has no clean investment-deflator target series. These two blocks were not separately re-estimated as FX-bearing two-step ECMs in the port; their import linkage runs through the composite $p^{M,level}$ rather than a dedicated FX competitor level.

**Government deflator (P-G).** The government deflator is the one **mechanical** FR-BDF rule (Eq 92), replacing the old reduced form's growth-anchored AR (`au_pac.mod:2105-2106`):

$$\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\,(\pi^w_t - \Delta\ln prod_t) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t,$$

with $\rho_{pg}=0$ (no AR; the AU OLS estimate of $-0.4711$ was discarded) and $\alpha_{pg}=0.54$, so that $\pi^g_t = 0.54\,(\pi^w_t - \Delta\ln prod_t) + 0.46\,\bar\pi^{au}_t$: government output prices track public-sector unit labour costs (wage growth net of productivity) with weight 0.54, the residual 0.46 anchored on trend inflation. This is the FR-BDF public-services-as-wage-cost convention; the AU standalone-OLS wage-share estimate ($0.0355$, insignificant) was rejected in favour of the FR-BDF structural value.

#### 4.9.7 Permanent exchange-rate pass-through (the headline new result)

The deliverable of the entire pricing port is a **permanent exchange-rate pass-through** that the gap model previously could not represent — and the §0.P3.7 "FX→CPI ≈ 0" diagnosis was the symptom of its absence. Under a permanent +1-standard-deviation depreciation (the random-walk $\varepsilon^{e}_{perm}$ shock, orthogonal to $\varepsilon^i$; FX normaliser @Q200 $= 1.00001$), the long-run pass-through onto each price level — measured as the level @Q200 divided by the permanent FX move — is (`permanent_fx_irf_report.txt`, manifest §2.3):

##### Table 4.9.4: Permanent exchange-rate pass-through by price level (@Q200)

| Price level | @Q40 | @Q200 | **pass-through @Q200** |
|-------------|------|-------|------------------------|
| Import (non-energy) $p^{M,ne,level}$ | $+0.6107$ | $+0.5713$ | **0.571** |
| Energy import $p^{M,e,level}$ | $+0.8049$ | $+0.8051$ | **0.805** |
| Export $p^{X,level}$ | $+0.6627$ | $+0.6880$ | **0.688** |
| VA price (non-mining) $pQ^{level}_{nm}$ | $+0.0275$ | $+0.0253$ | **0.025** |
| Consumer $p^{C,level}$ | $+0.1647$ | $+0.1509$ | **0.151** |

The structure of this asymmetry is the central pricing finding. **Border ERPT is fast and near-complete** (import 0.571, energy 0.805, export 0.688): the at-the-dock prices track the FX-bearing competitor levels almost fully. Pass-through is genuinely low **only at the consumer level** (0.151), through the $\omega_{pc}=0.23$ import weight in $\pi^c$ that AU data validated (§4.9.5), and on **domestic value added** (0.025), through the very slow real-RER ECM speed $\theta_{rer}=0.0067$ (§4.3). The earlier diagnosis of "FX→CPI ≈ 0" was therefore a *downstream-of-the-border* phenomenon — the border pass-through was always near-complete; what is low is the domestic-content share that insulates the consumer basket — and the model now carries both pieces correctly.

**Reconciliation: permanent pass-through ↔ monetary neutrality.** The two results coexist by construction. Under the same permanent FX shock the real economy is untouched: $\ln Q\,@Q200 = +0.00001$, $s^{gap}\,@Q200 = +0.00001$, $\hat{y}_{au}\,@Q200 = +0.00000$ (`permanent_fx_irf_report.txt`) — only nominal price *levels* move permanently. This is real-neutral, as a permanent nominal shock must be. Symmetrically, under a 100bp **monetary** tightening the FX move is purely transitory — the $e^{level}$ law absorbs only the reverting gap change $(s^{gap}_t-s^{gap}_{t-1})$ and the permanent shocks $\varepsilon^{pcm}_f,\varepsilon^{e}_{perm}$ are zero — so every price level reverts to $\approx 0$ @Q200 and long-run monetary neutrality is preserved (manifest §2.1). The bridge from the restored FX channel to the headline result is the CPI response itself: with consumer-level pass-through restored to 0.15, a 100bp tightening now produces $\pi^{au}\,-0.024\%$ (manifest §2.1), whereas the broken reduced-form block had given a near-zero $-0.003\%$. The pass-through is permanent under permanent shocks, transitory and reverting under transitory shocks — the FR-BDF level-cointegration deflator system mapped onto a gap model that preserves both BK ($n_{exp}=5$) and Q200 neutrality.

#### 4.9.8 Summary of the eight deflators

##### Table 4.9.5: The eight FR-BDF demand deflators (FX competitor level, pass-through, ECM speed)

| Deflator | Block | FX competitor level | SR pass-through | ECM speed | Source |
|----------|-------|---------------------|-----------------|-----------|--------|
| Non-energy import | P-D | $pcm^{aud,level}$ | $b^{pm}_{sr}=0.55$ (AU, t=$-15$) | $b^{ne}_{ECM}=0.026$ (AU, t=$-2.3$) | `results_import_price_ecm.txt` |
| Energy import | P-B | $p^{oil,aud,level}$ | $0.80$ (cal) | $0.10$ (cal) | `au_pac.mod:1225-1233` |
| Export | P-E | $p^{oil,aud,level}$ | $b^{px}_{sr}=0.56$ (AU, t=27) | $b^{px}_{ECM}=0.035$ (AU, t=$-1.5$) | `results_export_price_ecm.txt` |
| Consumption | P-A | via $p^{M,ne,level}$ in $p^{C,*}$ | — | $b^{pc}_{ECM}=0.089$ (AU, t=9.6) | `results_consumption_deflator_ecm.txt` |
| Business inv. | P | via $p^{M,level}$ in $p^{IB,*}$ | — | $0.07$ (cal) | `au_pac.mod:1020-1024` |
| Housing inv. | P | via $p^{M,level}$ in $p^{IH,*}$ | — | $0.07$ (cal) | `au_pac.mod:1026-1030` |
| Government | P-G | none (wage-cost rule) | $\alpha_{pg}=0.54$ | — | `au_pac.mod:1067-1068` |
| VA price (non-mining) | P-F | $pcm^{aud,level}$ (backward) | — | $\theta_{rer}=0.0067$ (AU, t=5.0) | §4.3, `results_va_price_rer_ecm.txt` |

The VA-price↔real-RER closure (P-F) is documented in §4.3 because it lives inside the non-mining VA-price PAC equation rather than in this block; it is listed here for completeness as the eighth FR-BDF deflator-system relationship. Four of the eight blocks (import, export, consumption ECM speeds and the VA-price RER speed) are AU-estimated by two-step Engle–Granger; the energy, investment, and government blocks are FR-BDF-calibrated where AU lacks a clean target series or where the structural FR-BDF rule was preferred to an insignificant AU OLS estimate. The growth-neutrality property that anchored the old reduced-form block is preserved throughout, now supplemented by genuine long-run target levels.
