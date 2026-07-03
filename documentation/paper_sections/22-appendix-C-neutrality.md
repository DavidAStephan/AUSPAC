## Appendix C: Growth- and money-neutrality

AU-PAC is a pure gap/deviation system: every endogenous variable is either a stationary deviation that is zero at the steady state, or a trending I(1) level whose detrended companion is zero at the steady state. The closed-form `steady_state_model` carries no numerical solve and returns `max|steady_state| = 0` (residual $4.4\times10^{-16}$ at the reduced-form steady state). Two structural properties follow and are the subject of this appendix:

1. **Growth-neutrality.** Every behavioural block is built so that a permanent shift in trend growth passes through to the corresponding level one-for-one, with no drift, no permanent gap, and no residual cointegration error. The mechanism is uniform: error-correction speeds, lagged-difference autoregressions, expectation weights and a minted growth-neutrality residual sum to one, and every *added* regressor is a stationary deviation that vanishes on the balanced-growth path (BGP).

2. **Money-neutrality.** The hysteresis switch $\lambda_{hyst}=0$ (imposed; mandate "DO NOT restore") shuts the only channel through which a transitory gap could leak into trend, so all nominal levels — including the FX-bearing price-level accumulators added by the FR-BDF pricing port and the native nominal expenditure aggregates — revert to their pre-shock value under a monetary shock. Permanence enters *only* through orthogonal permanent innovations.

The model carries **389** declared endogenous variables (343 source-declared + 46 Dynare auxiliaries), **90** exogenous shocks and **631** declared parameters (632 tokens less one benign duplicate `kappa_debt`). The production solution ($-$`DREGIME=0`, backward VAR) has $\max|\mathrm{eig}(T)|=1.000000$ (unit roots but no explosive root); the two forward configurations are bounded — HYBRID ($-$`DREGIME=2`) $\max|\mathrm{eig}|=1.086959$ ($\le 1.088167$), full-MCE ($-$`DREGIME=1`) $\max|\mathrm{eig}|=1.961569$ ($\le 3.0$) — and all three Blanchard–Kahn gates PASS. We state the neutrality results as propositions with sketches; the full algebra is in the per-block chapters cited.

### C.1 The balanced-growth construction

All real aggregates share a single master drift. Labour-augmenting (Harrod-neutral) productivity grows at $g_{prod}=g_{\lambda N}=0.40$ %/quarter and population/labour-force at $g_{pop}=0.35$ %/quarter, so the BGP real-output drift is

$$g_y \;=\; g_{prod} + g_{pop} \;=\; 0.40 + 0.35 \;=\; 0.75 \quad\text{(\%/quarter)}. \tag{Appendix C.1}$$

Every real-aggregate long-run drift is pinned to this master value by construction: $g_c=g_{ib}=g_{ih}=g_x=g_m=g_g=g_{world}=g_{qm}=g_y=0.75$. The steady-state assignments place each gap at zero, each anchor at its calibrated pin ($\bar\imath=i_{ss}$, $\bar\pi_{au}=\pi^{ss}_{au}$, …), and each growth-rate variable at its drift ($\Delta\ln c=g_c$, $\Delta\ln n=g_{pop}$, $\Delta\ln Q^*=g_y$).

**Proposition C.1 (sector-drift offsets keep $\Delta\ln Q^*\equiv g_y$).** Aggregate potential growth is the GVA-weighted sum of the five sector potential growths,
$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t + w^{QN}_{ag}\,\Delta\ln Q^{*,ag}_t, \tag{Appendix C.2}$$
with weights $w^{QN}=(0.1180,\,0.5830,\,0.1849,\,0.0928,\,0.0213)$, $\sum w^{QN}=1$. The non-mining-market drift is not free but *offset-derived*,
$$g_{qnm} = \frac{g_y - w^{QN}_m\,g_{qm} - (w^{QN}_{nmk}+w^{QN}_{dw}+w^{QN}_{ag})\,g_y}{w^{QN}_{nm}},$$
which with $g_{qm}=g_y$ and $\sum w^{QN}=1$ resolves to $g_{qnm}=g_y$. The offset construction guarantees the VA-weighted aggregate trend (Appendix C.2) is *exactly* $g_y$ regardless of any individual sector drift, so re-pinning one sector's drift cannot break the aggregate BGP.

*Sketch.* Substitute the offset for $g_{qnm}$ into Appendix C.2 on the BGP (where each $\Delta\ln Q^{*,j}=g_{qj}$): the $w^{QN}_{nm}\,g_{qnm}$ term cancels the numerator algebraically, leaving $\Delta\ln Q^*=g_y$. The independent reconciliation variable $\ln Q^{N,\text{recon}}=\sum_j w^{QN}_j\ln Q^N_{j}$ re-sums the *level* potentials at the same weights and equals $\ln Q^N$ to floating point (live residual $\approx10^{-13}$ across all shocks) — a no-leakage check on the disaggregation. $\square$

### C.2 The de-drift / gap architecture

Two trends are removed so the working system is stationary. Each I(1) level $\ln X$ carries a de-drifted companion that downstream ECM targets read; for potential output,
$$\ln Q^{N,cyc}_t = \ln Q^{N,cyc}_{t-1} + (\Delta\ln Q^*_t - g_y), \qquad \ln Q^{N,cyc,ss}=0. \tag{Appendix C.3}$$
The aggregate gap is then a *residual*, not an accumulator (the "F2 flip"): realised GDP $\ln Q$ is built bottom-up from sector value-added contributions plus inventories, potential is the weighted-sum $\ln Q^N$, and $\hat y^{au}=\ln Q-\ln Q^N$. This makes the realised gap a production/demand-hybrid residual rather than its own random-walk state, and is the reason a permanent trend shift cannot lodge in the gap: under any permanent supply shock $\ln Q$ and $\ln Q^N$ move together and the residual returns to zero.

The de-drifting is a *transformation, not a smoothing*: it removes the deterministic BGP drift exactly, leaving the stochastic content intact, so the detrended system is bit-identical to the older hand-de-drifted formulation. Roughly 62% of the system is carried in levels (FX-bearing price levels, nominal aggregates, capital and debt stocks) and 38% in gaps; every level has a de-drifted or stationary-difference companion that is zero at the steady state.

### C.3 Growth-neutrality of the five PAC blocks

**Proposition C.2 (PAC $\sum=1$).** For each of the five PAC behavioural blocks — VA-price (non-mining), consumption, business investment (non-mining), household investment, employment (non-mining) — the error-correction speed $b_0$, the lagged-difference AR coefficients, the expectation weight $\omega$ (the h-vector sum) and a minted growth-neutrality residual $\mathrm{GN}$ sum to one:
$$b_0 \;+\; \sum_k \mathrm{AR}_k \;+\; \omega \;+\; \mathrm{GN} \;=\; 1. \tag{Appendix C.4}$$
Hence a permanent shift in target growth raises the level one-for-one with no permanent gap.

*Sketch.* On a path where the target $X^*$ and the realised level grow at the common trend, the error-correction argument $(X^*_{t-1}-X_{t-1})$ is constant and the difference terms equal the common drift; imposing that the steady-state growth rate equals the target drift forces (Appendix C.4). The growth-neutral gains are *computed*, not free. The two surviving discounting PAC blocks and the re-anchored investment blocks set the gain so the sum holds exactly:
$$\kappa^{pac}_{ib} = \frac{b_0(1-\rho_{ib})}{1-(1-b_0)\beta_{pac}\rho_{ib}} = 0.0763,\qquad \kappa^{pac}_{ih} = 0.179,$$
(from the live ECM speeds $b_{0,ib}=0.096$, $b_{0,ih}=0.317$, the aux persistences $\rho_{ib}=0.694$, $\rho_{ih}=0.699$, and $\beta_{pac}=0.98$), and the consumption block carries an explicit minted residual $\kappa_{c,gn}=0.0608$ on $(\Delta\ln Q^*_{t-1}-g_y)$. The VA-price block error-corrects at the estimated speed $b_{0,pQ}=0.258$; its activity term $b_{2,pQ}=-0.076$ is insignificant (the genuine activity→VA-price slope runs through the CES cost-push $\gamma_{ULC}+\gamma_{UCK}=0.545$, not an ad-hoc Phillips term). The thin mining-investment block is a backward error-correction equation, not a PAC block, and is neutral by inspection: its capacity ratchet inherits trend growth one-for-one through $\Delta\ln k^m$. $\square$

### C.4 Neutrality of the constrained wage Phillips curve and the deflator ECMs

**Wage Phillips.** The constrained wage equation imposes that its inflation-type coefficients sum to one,
$$\lambda_w + \gamma_w + (1-\lambda_w-\gamma_w) = 1,$$
with the slack slope $\kappa_w=34.32$ (estimated, units-rescaled and applied to the present value $pv_{u\,gap}$ — slope-on-PV) entering only through the *stationary* unemployment-gap term, which vanishes on the BGP. On the BGP, steady-state wage inflation is pinned at trend CPI inflation plus productivity growth via the $(1-\lambda_w)$ loading on $\Delta\ln\mathrm{prod}$, so the wage share is stable.

**Demand deflators.** Each of the eight border/domestic deflators is a two-step Engle–Granger ECM whose long-run target is a weight on FX-bearing price *levels* carried as random-walk accumulators off the gap manifold. Neutrality is two-fold: (i) the contemporaneous inflation-type coefficients in each equation sum to one, so a permanent inflation shift passes through one-for-one; and (ii) the error-correction term vanishes identically along any path on which the target level and the realised price level grow at the common trend.

| Deflator (block) | LR target level weights | ECM speed | $\Sigma$ infl. coef |
|---|---|---|---|
| Consumption (P-A) | $0.77\,p^Q_{nm} + 0.23\,p^M_{ne}$ ($\omega_{pc}=0.23$) | $b^{pc}_{ECM}=0.089$ | 1.00 |
| Import, non-energy (P-D) | $0.44\,p^Q_{nm} + 0.56\,\mathrm{pcm}_{aud}$ | $0.026$ | 1.00 |
| Energy import (P-B) | $0.80\,p^{oil}_{aud} + 0.20\,p^Q_{nm}$ | $0.10$ | 1.00 |
| Export (P-E) | $0.32\,p^Q_{nm} + 0.68\,p^{oil}_{aud}$ | $0.035$ | 1.00 |
| VA price ↔ real RER (P-F) | $+\theta_{rer}(\mathrm{pcm}_{aud}-p^Q_{nm})$, $\theta_{rer}=0.0067$ | — | 1.00 |

The cointegrating EG-ADF statistics for the new ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold): the $\approx$55-year foreign-price trend prevents AU data from sharply separating the long-run weights, so the LR weights are FR-BDF-anchored while the ECM *speeds* and short-run pass-throughs are AU-estimated and (except the export speed, $t=-1.53$) significant. This is disclosed candidly; the neutrality *property* is independent of the weight identification.

### C.5 Money-neutrality and the permanent-FX orthogonality

The FR-BDF port adds three permanent nominal accumulators off the gap manifold — the foreign-price level `pcm_f_level`, the nominal exchange-rate level `e_level`, and the world-oil level `p_oil_usd_level` — feeding the composite import-price levels and the five deflator-level accumulators. The exchange-rate level is built as a random walk off the gap manifold,
$$e^{level}_t = e^{level}_{t-1} + \varepsilon^{e,\text{perm}}_t + (s^{gap}_t - s^{gap}_{t-1}). \tag{Appendix C.5}$$

**Proposition C.3 (permanent-FX orthogonality reconciles ERPT with money neutrality).** The nominal-FX level carries a *permanent* component only through the orthogonal innovation $\varepsilon^{e,\text{perm}}$ (and its sibling accumulators their own through $\varepsilon^{pcm,f}$, $\Delta\ln pcom$), each orthogonal to the monetary shock $\varepsilon^i$. Under a monetary shock the only contribution to $e^{level}$ is the cumulated stationary RER gap $\sum_t\Delta s^{gap}_t = s^{gap}_\infty - s^{gap}_0$; since $s^{gap}$ is a mean-reverting AR process ($\rho_s=0.775$) it returns to zero, the cumulated deltas net to zero, and the FX level — hence every FX-bearing price level and every nominal aggregate (a sum of a real level and a price level) — reverts to its pre-shock value. A *permanent* FX move passes through permanently; a *transitory* (monetary) FX move washes out. The two channels are separated by construction, so permanent exchange-rate pass-through coexists with long-run money neutrality.

*Confirmation 1 — transitory (money neutrality).* A 100bp monetary tightening (production VAR, $\max|\mathrm{eig}(T)|=1.0$) drives the gap to its trough $\hat y^{au}=-0.371\%$ @Q7 and the real-GDP level to $\ln Q=-0.394\%$ @Q8, with the AUD $s^{gap}=-0.995\%$ @Q5; the cyclical and inflation variables revert within the window ($\pi_{au}\,-0.047$ %/q, $\pi_w\,-0.147$ %/q, $i_{10y}\,-0.037$, $s^{gap}\to0$) while the real-GDP *level* completes reversion only over a multi-hundred-quarter horizon ($\ln Q$ ends $-0.0145\%$ @Q200, still drifting to zero). The cumulated-delta argument guarantees no *permanent* level shift: money neutrality holds in levels, just slowly.

*Confirmation 2 — permanent (real-neutral pass-through).* A permanent depreciation via $\varepsilon^{e,\text{perm}}$ (normaliser $e^{level}@\mathrm{Q200}=0.01000$) is permanent and real-neutral. The surviving pass-through is asymmetric — fast and near-complete at the border, low at the consumer and on domestic VA:

| Price level @Q200 | level | pass-through |
|---|---|---|
| Import (non-energy) $p^M_{ne}$ | $+0.00571$ | **0.571** |
| Energy import $p^M_e$ | $+0.00805$ | **0.805** |
| Export $p^X$ | $+0.00688$ | **0.688** |
| Consumer $p^C$ | $+0.00143$ | **0.143** |
| VA price (non-mining) $p^Q_{nm}$ | $+0.00025$ | **0.025** |

with $\ln Q$, $s^{gap}$, $\hat y^{au}$ all $\approx 0$ @Q200: the real economy is untouched and only nominal levels move permanently. The low consumer ERPT (0.143, via the $\omega_{pc}=0.23$ import weight in $\pi^c$) is the documented AU consumer-price fact, now carried correctly rather than washing out to zero as in the pre-port gap deflators. A *permanent* terms-of-trade shock ($\varepsilon^{tot,\text{perm}}$, the Dutch-disease RER trend with $\theta_{rer,com}=0.107$) is likewise real-neutral on the GDP level ($\ln Q@\mathrm{Q200}\approx0$) but leaves a permanent real-exchange-rate trend ($s^{gap}@\mathrm{Q200}=+0.0725$, appreciation): Dutch disease appears as a permanent relative-price/RER shift, not a permanent output loss.

### C.6 Long-run neutrality of every added gap state ($\lambda_{hyst}=0$)

The blocks added since the prior draft — the wealth/income→consumption arc, OTC/stamp-duty, leverage/turnover, NAIRU/participation/hours effective labour supply, and the Tobin-Q capital accelerator — are each built so that neutrality is preserved by construction. Two arguments cover them.

**Proposition C.4 (every added regressor is a stationary deviation).** Every new gap state ($wt^{gap}_H$, $tr^{gap}_H$, $prop^{gap}_H$, $fwstock^{gap}$, $wealth^{gap}$, $s^{gap}_H$, $d2y^{gap}$, $to^{gap}$, $\tau^{gap}_{stamp}$, the participation/hours/NAIRU margins) is a mean-reverting AR map driven only by *other* stationary gaps, with steady-state value zero. The wealth/income arc forms a finite cascade of stable AR maps — a labour-income boom raises saving, lifts the financial-wealth stock, and unwinds completely — and the only potentially non-reverting driver, the net-foreign-asset ratio `nfa_gdp`, is held out of the wealth composite ($\kappa_{nfa}=0$) so no permanent NFA level can leak into consumption. Because every leg the arc adds to the consumption target $\hat c$ and short-run law is *additive in gap space*, each vanishes on the BGP and contributes nothing to the Appendix C.4 growth-neutrality residual.

**Proposition C.5 (the only trend-leakage channel is gated off).** The single equation through which a transitory gap could enter trend is the supply-employment law,
$$\Delta\ln\bar N^*_t = \Delta\ln\overline{pop}_t + \Delta emprate_t + \Delta\ln lfp^*_t - \lambda_{hyst}\,\sigma_{ces}\,rw^{gap}_t, \tag{Appendix C.6}$$
whose $-\lambda_{hyst}\,\sigma_{ces}\,rw^{gap}$ term is the *only* path by which a transitory real-wage gap could leak into trend employment. With $\lambda_{hyst}=0$ it is dead (and the same switch gates two reporting-only investment-trend bars). Trend employment is therefore pure labour-supply headcount growth = population $\times$ participation $\times(1-u^*)$, and the model is long-run neutral.

*Verification.* In the production VAR, de-drifted potential reverts after a transitory shock — $\ln Q^{N,cyc}=-0.09\%$ @Q40 $\to -0.000\%$ @Q1000 — and trend potential $\ln N^*\equiv 0$. The monetary "hump" in potential under the forward regimes ($\approx-0.31\%$ @Q40) reverts likewise; it is a genuine slow-reverting capacity channel (investment $\to$ capital $\to$ potential, $\delta_k\approx0.0134$, $\sim$150-quarter half-life), *not* permanent hysteresis. The permanent supply experiments confirm the construction works in the intended direction: $+1\%$ population $\to$ GDP $+0.991\%$ (1:1, per-capita $\approx0$); $-1$pp NAIRU $\to$ GDP $+1.05\%$ (via the effective-labour-supply $(1-u^*)$ margin); $+1\%$ trend hours $\to$ GDP $+1.000\%$; $+1$ s.d. Harrod-neutral TFP $\to$ GDP $+1.068\%$ (1:1, $k^*\to0$). Each permanent shock lands one-for-one on the level and leaves the per-capita gap, the rate gap and $s^{gap}$ at zero — the operational definition of growth-neutrality holding jointly with money-neutrality.
