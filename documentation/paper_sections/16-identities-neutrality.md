## 16. Aggregation, identities, and neutrality

The preceding chapters specified the behavioural blocks one at a time: each sector's
potential, the factor demands, the deflators, consumption, housing, investment, trade, the
exchange rate, and the policy rule. This chapter is the closure. It is where the model stops
adding behaviour and starts *bookkeeping* — tying the real volumes and deflators into the
national-accounting identities, reconciling the two ways of measuring GDP, building the native
nominal $P\cdot Q$ overlay, and verifying the two properties on which the whole construction
rests: **growth-neutrality** (a permanent trend passes through one-for-one) and
**money-neutrality** (every nominal level reverts after a monetary shock). None of the objects
in this chapter — with the single exception of the bottom-up GDP build $\ln Q$ — feeds a
behavioural equation. They are report-only diagnostics and accounting overlays. But they are
the diagnostics that earn the model its credibility: it was the GDP-E$=$GDP-P discrepancy guard
that exposed an inverted commodity-boom sign in an earlier draft, and it is the machine-zero
reconciliation identity that proves the five-way disaggregation leaks nothing.

Notation reminder: gap and growth variables are zero at steady state; inflation and rate
variables sit at their anchors; sector superscripts are $m$ (mining), $nm$ (non-mining
market), $nmk$ (non-market public), $dw$ (dwellings), $ag$ (agriculture). Real-volume *levels*
are log-class (a fraction in log points, $\times 100$ for percentage-point display); deflator
*levels* accumulate percent-per-quarter inflation, so they are divided by 100 to bridge into
the log-class nominal sum. This two-class split is the source of the $/100$ factors that recur
throughout the chapter.

### 16.1 The GDP-expenditure identity and the bottom-up build

There are two ways to measure GDP, and AU-PAC carries both. The **production** side sums gross
value added across the five sectors; the **expenditure** side sums final demand net of
imports. In the national accounts they are equal up to a published statistical discrepancy; in
the model they are tied together by an error-correction anchor, and the residual gap between
them is carried as a diagnostic.

The single *live* identity — the one downstream blocks read — is the **bottom-up production
build** of real GDP:

$$\ln Q_t = w^{QN}_m \ln Q^m_t + \big(w^{QN}_{nm}\ln Q\!N^{nm}_t + \widetilde y^{nm,resid}_t\big) + w^{QN}_{nmk}\ln Q^{nmk}_t + w^{QN}_{dw}\ln Q^{dw}_t + iv\_gap_t + w^{QN}_{ag}\ln Q^{ag}_t \tag{16.1}$$

Headline real GDP is the GVA-weighted sum over the five value-added branches, plus the
non-mining-market residual gap $\widetilde y^{nm,resid}$ (already in GDP-share units, hence
added rather than weighted), plus the inventory flow $iv\_gap$. The five GVA weights are $w^{QN}_m=0.118$
(mining), $w^{QN}_{nm}=0.583$ (non-mining market ex-agriculture), $w^{QN}_{nmk}=0.185$ (non-market
public), $w^{QN}_{dw}=0.093$ (dwellings) and $w^{QN}_{ag}=0.021$ (agriculture), summing to one. The aggregate
output gap is then the F2 **gap-as-residual flip** of §4 — $\hat y^{au}_t = \ln Q_t - \ln Q^N_t$ — so the
realised gap is a production/demand hybrid, not its own random-walk accumulator. Equation
(16.1) is where the farm value added, the inventory contribution and the market residual all
enter GDP; everything else in this chapter is downstream of it.

The **expenditure** counterpart is the chain-weighted demand aggregate. The live demand-side
growth identity (the one feeding the IS bridge and the belief proxy) is

$$\hat y^{dom}_t = w_c(\Delta\ln C_t - g_c) + w_{ib}(\Delta\ln I^B_t - g_{ib}) + w_{ih}(\Delta\ln I^H_t - g_{ih}) + (1-w_{nm,g})\,w_{gc}(\Delta\ln G_t - g_g) + w_{gi}(\Delta\ln I^G_t - g_g) + w_x(\Delta\ln X_t - g_x) - w_m(\Delta\ln M_t - g_m) + \Delta iv\_gap_t \tag{16.2}$$

with the ABS-2023 expenditure weights of Table 16.1. Three features distinguish (16.2) from the
naïve textbook identity. First, every term is *de-drifted* (each component growth net of its
balanced-growth drift $g_i$), so the aggregate is a stationary deviation. Second, the
government term enters at its **market-input slice** $(1-w_{nm,g})\,w_{gc}$ for consumption plus
$w_{gi}$ for investment: because most public consumption is own-production (non-market value
added that already reaches GDP on the supply side), only its market-input content
$(1-w_{nm,g})$ may be counted on the demand side. Third, the inventory flow $\Delta iv\_gap$
enters explicitly. Imports carry a *minus* (the de-drifted leakage convention), not a
signed-negative weight.

##### Table 16.1: GDP expenditure weights (ABS 2023, calibrated)

| Component | Weight | Description |
|-----------|--------|-------------|
| Consumption $C$ | $w_c = 0.55$ | Household final consumption |
| Business investment $I^B$ | $w_{ib} = 0.13$ | Non-dwelling GFCF (mining + non-mining) |
| Housing investment $I^H$ | $w_{ih} = 0.06$ | Dwelling GFCF |
| Government consumption $G$ | $w_{gc} = 0.20$ | GFCE (market slice $(1-w_{nm,g})$ in $\hat y^{dom}$) |
| Government investment $I^G$ | $w_{gi} = 0.04$ | Public GFCF |
| Exports $X$ | $w_x = 0.25$ | Goods and services exports |
| Imports $M$ | $w_m = 0.23$ | Goods and services imports (enters $-$) |

All seven weights are calibrated from the ABS 2023 national accounts; the G$\to$non-market
routing share $w_{nm,g}=0.5817$ is calibrated to the input-output VA content of government
spending.

### 16.2 GDP-P $=$ GDP-E reconciliation and the statistical discrepancy

The disaggregation opens an identity between the bottom-up production GDP $\ln Q$ and an
expenditure-accumulated GDP. AU-PAC closes it with an explicit error-correction, and carries
the residual as the model analogue of the published ABS statistical discrepancy.

Two expenditure-side accumulators are carried. The **anchored** one, $\ln Q^E$, integrates the
de-drifted demand growth and error-corrects to the bottom-up production level:

$$\ln Q^E_t = \ln Q^E_{t-1} + \sum_i w_i\big(\Delta\ln X_{i,t} - g_i\big) + \Delta iv\_gap_t - \theta_E\big(\ln Q^E_{t-1} - \ln Q_{t-1}\big) + g_y \tag{16.3}$$

with $\theta_E = 0.10$. The error-correction term is what keeps the two GDP measures
co-integrated: without it the gross-expenditure accumulator drifts away from the value-added
production aggregate. The **free** Divisia primitive $\ln Q^{div}$ is the same integral with
$\theta_E$ removed; its gap $\hat y^{div} = \ln Q^{div} - \ln Q^N$ does *not* match the
production gap, and the discrepancy between the two is the intrinsic gross-versus-value-added
wedge. The headline diagnostic is the **statistical discrepancy**

$$sd\_gap_t = \hat y^E_t - \hat y^{au}_t, \qquad \hat y^E_t = \ln Q^E_t - \ln Q^N_t \tag{16.4}$$

Because $\ln Q^E$ error-corrects to $\ln Q$, $sd\_gap$ stays bounded and stationary (SS $=0$).
Under a pure monetary shock mining is inert and $sd\_gap \approx 0$; under a commodity shock
the two measures move together and stay close (GDP-E $+0.29\%$ versus GDP-P $+0.17\%$, same
sign), so the diagnostic makes any residual demand/supply leak observable and boundable against
the published ABS GDP-E/GDP-P discrepancy. This is the guard that exposed the inverted
commodity-boom sign of an earlier draft. The reconciliation speed $\theta_E$ is
calibrated-unidentified (it parameterises a diagnostic-only error-correction, not an estimated
behavioural relation).

The production side carries a complementary check. Each sector potential accumulates its own
growth, $\ln Q^N_{j,t} = \ln Q^N_{j,t-1} + \Delta\ln y^*_{j,t}$, and the five are re-summed at
the same GVA weights into a reconstructed aggregate potential $\ln Q^{N,recon}$. Because the
aggregate potential-growth law is *defined* as the same GVA-weighted sum of the sector growths,
the reconstruction matches the headline potential **by construction**:

$$\ln Q^{N,recon}_t \;\equiv\; \ln Q^N_t \tag{16.5}$$

We verify this numerically: the wedge $\max_t |\ln Q^{N,recon}_t - \ln Q^N_t|$ is at machine
zero ($\sim 10^{-13}$ across all shocks), confirming no leakage across the disaggregation.
(16.5) is not a behavioural equation; it is a no-leakage audit on the five-way split.

### 16.3 The native nominal $P\cdot Q$ overlay

The model carries a first-class set of **nominal** expenditure aggregates as trending I(1)
levels, in the ECB-MC `DE_YEN/…` idiom. Each is its real log volume plus its own deflator
level (with the $/100$ class bridge):

$$\ln Y^{EN}_t = \ln Q_t + \tfrac{pQ^{lvl}_t}{100}, \quad \ln C^N_t = \ln C_t + \tfrac{p^{C,lvl}_t}{100}, \quad \ln I^{BN}_t = \ln I^B_t + \tfrac{p^{IB,lvl}_t}{100}, \quad \ln I^{HN}_t = \ln I^H_t + \tfrac{p^{IH,lvl}_t}{100}, \tag{16.6}$$

$$\ln G^N_t = \ln G_t + \tfrac{p^{Qg,lvl}_t}{100}, \quad \ln X^N_t = \ln x^{lvl}_t + \tfrac{p^{X,lvl}_t}{100}, \quad \ln M^N_t = \ln m^{lvl}_t + \tfrac{p^{M,lvl}_t}{100}, \tag{16.7}$$

together with the stationary nominal trade-balance-to-GDP ratio (steady-state zero, so it is
*not* trended):

$$tbn\_gdp_t = w_x\big(\ln X^N_t - \ln Y^{EN}_t\big) - w_m\big(\ln M^N_t - \ln Y^{EN}_t\big) \tag{16.8}$$

Nominal GDP $\ln Y^{EN}$ trends at $g_y + \bar\pi_{au}/100$ and decomposes any IRF into its real
and price parts; nominal government uses the government-consumption deflator $p^{Qg,lvl}$.

The overlay goes further than the seven nominal levels. The model also carries **twelve
nominal share-deviation variables** that report, to first order, how the *nominal* composition
of GDP reweights when relative prices and volumes move. Each follows the two-class form

$$share^{nom}_{j,t} = 100\,w_j\,\big(\text{vol}_{j,t} - \ln Q_t\big) + w_j\,\big(\text{price}_{j,t} - pQ^{lvl}_t\big) \tag{16.9}$$

— the $100\times$ on the volume term and the $\times 1$ on the price term being exactly the
log-class versus percent-class bridge of §16.0. There are five **value-added** shares
($share^{nom}$ for $m, nm, nmk, dw, ag$; agriculture proxied by the non-mining VA deflator
$pQ^{lvl}_{nm}$), six **expenditure** shares ($c, ib, ih, g, ig, x$) plus imports, and two
**closure checks**: $share^{nom}_{VA,sum}\approx 0$ and $share^{nom}_{E,sum}\approx sd\_gap$.
The closures are not exactly zero — they net to the $\widetilde y^{nm,resid} + iv\_gap$ content
and a $w^{pq}$-versus-$w^{QN}$ weighting wedge on the VA side, and to the statistical
discrepancy on the expenditure side — and that is the point: the residual *is* the diagnostic.

The entire overlay — the seven nominal levels, the twelve share deviations, the two closure
sums, and $tbn\_gdp$ — is a **report-only overlay**. It is downstream of the real volumes and
the deflators and feeds no behavioural equation, so adding it is bit-identical to the headline
IRFs. It is the first stage of the broader nominal-$P\cdot Q$ migration (endogenous *nominal*
expenditure shares replacing the fixed real-volume weights of §16.1), which is scoped
separately and is not yet live. This matters for Australia specifically because a commodity
boom moves the export deflator far more than export volumes: the windfall shows up in nominal
GDP and the trade balance, but the real GDP response is muted and the income windfall is largely
not recycled to households (the terms-of-trade income channel is live but small, routed through
the property-income leg $\alpha_{prop,com}\cdot pcom^{level}$ of §7 with the bulk of mining
profits leaking to foreign owners). The nominal overlay is what makes that GDP-versus-GDI
distinction legible.

### 16.4 Agriculture and inventories — the two thin contributors to GDP

Two thin blocks contribute their own VA/flow into the bottom-up build (16.1) and so deserve a
note here, even though their behavioural detail lives in the supply chapter.

**Agriculture** is an PEER-A-style GAG $=$ GAGU $+$ GRAIN quasi-industry, carved from the
non-mining-market branch at VA weight $w^{QN}_{ag}=0.0213$. Farm potential (GAGU) trends at the
full effective-labour-supply rate, and realised farm VA adds an **acyclical** weather gap
(GRAIN) that is a pure AR(1) in a rainfall innovation:

$$\hat y^{ag,gap}_t = \rho_{ag}\,\hat y^{ag,gap}_{t-1} + \varepsilon^{ag}_t, \qquad \ln Q^{ag}_t = \ln Q\!N^{ag}_t + \hat y^{ag,gap}_t \tag{16.10}$$

The weather gap carries **no** output-, rate-, or commodity-price loading, so a drought or
bumper harvest moves farm VA without spuriously moving the cyclical (monetary) gap. Two
carve-outs keep the weather signal out of the rest of the model: a farm employment share
$share^{ag}_n=0.026$ for the headcount leaf, and the **non-farm pivot**
$\hat y^{nonfarm}_t = \hat y^{au}_t - w^{QN}_{ag}\,\hat y^{ag,gap}_t$, which (not $\hat y^{au}$)
is what the employment trend and non-mining potential read. The result is that monetary
transmission is bit-identical to the pre-agriculture model, and the stochastic moments confirm
the clean split — $\mathrm{std}(\hat y^{au})=2.220$ versus $\mathrm{std}(\hat y^{nonfarm})=2.211$,
the farm weather adding only $0.008$ to the aggregate gap volatility while the farm-gap itself is
some eight times as volatile as the aggregate.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\rho_{ag}$ (weather AR) | 0.6766 | 11.0 | 143 | ESTIMATED ($R^2=0.458$) | `results_farm_gap.txt` |
| $w^{QN}_{ag}$ (VA weight) | 0.0213 | — | — | CALIBRATED (I-O 0.0217) | `results_farm_gap.txt` |
| $\sigma_{ag}$ (weather shock) | 0.05854 | — | — | ESTIMATED residual std | `results_farm_gap.txt` |
| $n_{q,ag}$ (Leontief emp.) | 0.25 | — | — | CALIBRATED-unidentified | au_pac param block |

**Inventories** enter (16.1) through the changes-in-inventories flow $iv\_gap$. The live law is
the ECB DE_SIVR stock-error-correction form: a cyclical inventory-stock/GDP gap that builds
procyclically on the lagged output gap and reverts to trend,

$$iv\_stock_t = (1-\lambda_{iv})\,iv\_stock_{t-1} + \psi_{iv}\,\hat y^{au}_{t-1} + \varepsilon^{iv}_t, \qquad iv\_gap_t = iv\_stock_t - iv\_stock_{t-1} \tag{16.11}$$

Because the stock reverts ($\lambda_{iv}=0.2553$, half-life $\approx 2.4$ quarters), the
cumulated flow is zero, so inventories have **no permanent GDP-level effect** — they redistribute
output across quarters but add nothing to the trend.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\psi_{iv}$ (output-gap accelerator) | 0.1978 | 7.58 | 205 | ESTIMATED ($R^2=0.789$) | `results_inventories_stock_ec.txt` |
| $\lambda_{iv}$ (EC reversion, $=1-\phi$) | 0.2553 | 20.93 ($\phi$) | 205 | ESTIMATED | `results_inventories_stock_ec.txt` |
| $\sigma_{iv}$ (shock std) | 0.00432 | — | — | ESTIMATED residual | `results_inventories_stock_ec.txt` |

The stock accelerator ($t=7.58$) supersedes the older flow-AR estimate, whose output-gap
loading was weak/insignificant; the legacy flow-AR parameters $\rho_{iv}$ are
retained in the declaration but not used in the live equation.

### 16.5 Growth-neutrality (balanced-growth-path pass-through)

The model is a pure gap/deviation system: every endogenous variable is either a stationary
deviation that is zero at steady state, or a trending I(1) level whose detrended companion is
zero at steady state. The steady state is **analytic and mostly zero** — `steady_state_model`
writes it in closed form (gaps $=0$, anchors at their pins, growth-rate variables at their
balanced-growth drifts) with no numerical solve, and the safety net is the static residual at
the deterministic SS ($\max|\text{resid}| \approx 4.4\times 10^{-16}$).

**Growth-neutrality** is the property that a permanent shift in trend growth raises the level
one-for-one with no drift. It is delivered, for each of the five PAC behavioural blocks, by the
adding-up restriction

$$b_0 \;+\; \textstyle\sum_k \text{AR}_k \;+\; \omega \;+\; \text{GN} \;=\; 1 \tag{16.12}$$

where $b_0$ is the error-correction speed, $\sum_k\text{AR}_k$ the lagged-difference
coefficients, $\omega$ the expectation weight (the h-vector sum), and GN a minted
growth-neutrality residual. The residual is **computed, not free**: the growth-neutral PAC
gains ($\kappa^{pac}_{ib}=0.076, \kappa^{pac}_{ih}=0.179, \kappa_{c,gn}=0.061$) are functions of $b_0$, the
auxiliary AR persistences, and the belief discount. Table 16.2 reports the five-block accounting.

##### Table 16.2: Growth-neutrality of the five PAC blocks ($b_0 + \sum\mathrm{AR} + \omega + \mathrm{GN} = 1$)

| PAC block | $b_0$ (EC) | $\sum$ AR | $\omega$ (h-vector) | GN residual | Sum |
|---|---|---|---|---|---|
| VA price (non-mining) | 0.060 | 0.500 | 0.452 | −0.012 | 1.00 |
| Consumption | 0.060 | 0.149 | 0.678 | 0.113 | 1.00 |
| Business inv (non-mining) | 0.030 | 0.281 | 0.501 | 0.188 | 1.00 |
| Household inv | 0.049 | 0.290 | 0.569 | 0.092 | 1.00 |
| Employment (non-mining) | 0.040 | 0.470 | 0.446 | 0.044 | 1.00 |

The non-PAC blocks are neutral by inspection: the deflator ECMs sum their contemporaneous
inflation coefficients to 1 and their error-correction term vanishes on any common-trend path;
the constrained wage Phillips imposes $\lambda_w + \gamma_w + (1-\lambda_w-\gamma_w)=1$ on its
inflation-type coefficients (with the AENA re-estimation $\lambda_w=0.356$, $\gamma_w=0$, so the
own-lag plus the anchor term carry the unit sum); and the mining capacity ratchet inherits trend
growth one-for-one through $\Delta\ln k^m$. The general lemma covers everything added since the
wealth/income arc — OTC and stamp duty, the NAIRU/participation/hours labour-supply margins, the
Tobin-Q capital accelerator, the net-equity wealth composite, and the recursive vacancy/Beveridge
block of §16.6: **every added regressor is a stationary deviation pinned to zero at steady
state**, so it vanishes identically on the balanced-growth path and adds nothing to the GN
residual.

The pay-off is the long-run coherence catalogue. A permanent **+1% population** raises GDP
**+0.991%** with per-capita output unchanged; **−1pp NAIRU** raises GDP **+1.05%** (the NAIRU
enters effective labour supply through the $(1-u^*)$ employment-rate margin, not an additive
shifter); **+1% trend hours** raises GDP **+1.000%**; and a permanent **+1 s.d.
labour-augmenting TFP** raises GDP **+1.068%** (Harrod-neutral, so TFP$\to$GDP is 1:1 with the
desired capital ratio $k^*\to 0$). These are not calibrated targets — they are the
construction's pass-through verified on the model.

### 16.6 Money-neutrality and the reversion of the FX-bearing levels

**Money-neutrality** is the property that a monetary shock moves nothing permanently — every
nominal level reverts to its pre-shock value. It rests on a single switch and a single argument.

Before the argument, one bookkeeping identity feeds it. Unemployment is a linear accounting
identity off the cyclical headcount,

$$u\_gap_t = -\ln n^{level}_t + \phi_{lfp}\,lfp\_gap_t, \qquad \phi_{lfp}=0.50 \tag{16.13}$$

where $\ln n^{level}$ is the cyclical (deviation) employment level and $lfp\_gap$ the
discouraged-worker participation gap. As of the 2026 labour-market update this identity is
**paired with a downstream vacancy/Beveridge block**: an PEER-A-style buffer-stock in which
vacancies equal *unmet labour demand* $\kappa_{buf}(\hat n - \ln n^{level})$ around an
equilibrium rate $vstar\_gap=-b_{ev,slope}\,u^{*gap}$, with tightness, job-finding and
vacancy-filling gaps and a convex measured-$u$ level floored at zero. That block is **recursive at
its default activation knobs** ($\kappa_\theta = b_{fill,n} = 0$) — it feeds nothing back into the
core, so it is a set of diagnostic objects that leaves every headline IRF, and the neutrality
argument below, bit-identical. Vacancies are therefore a downstream buffer object, not a driver;
$u\_gap$ still enters wages and the belief VAR exactly as in (16.13).

The switch is the hysteresis parameter $\lambda_{hyst}=0$ (the mandate is "DO NOT restore").
This is the *only* channel through which a transitory gap could leak into trend (a
$-\lambda_{hyst}\,\sigma_{ces}\,rw^{gap}$ term on trend employment growth and two report-only
investment-trend bars); with it dead, no transient gap touches potential, and the model is
long-run neutral. We verify it directly: in the production VAR, $\ln Q^{N,cyc}$ moves off trend
during the transient but returns to zero over the long horizon, and trend employment $\ln N^*$ is
identically unmoved by any nominal shock.

The argument is the cumulated-RER-delta lemma for the FX-bearing nominal levels. The
nominal-exchange-rate accumulator is built as a random walk off the gap manifold,

$$\text{e\_level}_t = \text{e\_level}_{t-1} + \varepsilon^{e,perm}_t + \big(100\,(s^{gap}_t - s^{gap}_{t-1}) + (s^{bar}_t - s^{bar}_{t-1})\big) \tag{16.14}$$

so its permanent component enters **only** through the orthogonal innovation
$\varepsilon^{e,perm}$ and the RER *trend* $s^{bar}$; the cyclical contribution is the cumulated
stationary RER gap, $\sum_t \Delta s^{gap}_t = s^{gap}_\infty - s^{gap}_0$. Under a monetary shock
$\varepsilon^{e,perm}$ is absent and $s^{bar}$ (which is driven only by the permanent
commodity-price trend) is unmoved, so the only contribution is the cumulated gap. Since
$s^{gap}$ is a mean-reverting AR with $\rho_s = 0.775$, it returns to zero, the deltas net to
zero, and the FX level is left exactly at its pre-shock value. Consequently every FX-bearing
price level reverts; the native nominal aggregates (16.6)–(16.7), being sums of a real level —
which reverts by the same gap-reversion argument — and a price level — which reverts by this
lemma — carry no permanent monetary level shift either. The same cascade covers the six
household income/wealth gap states: each is a stationary AR driven only by other reverting
gaps, so the saving$\to$wealth$\to$consumption loop closes through a finite cascade of stable
maps and reverts after any transient. (The one potentially non-reverting driver, the
net-foreign-asset ratio, is held out of the wealth composite by $\kappa_{nfa}=0$, so no
permanent NFA level can leak into consumption.)

The simulated confirmation is the headline monetary IRF. A 100bp tightening (production VAR)
troughs at output-gap $\hat y^{au}$ **−0.339% @Q7** and real GDP $\ln Q$ **−0.367% @Q8**, with
$s^{gap}$ **−0.624% @Q6**, CPI $\pi_{au}$ **−0.058 %/q** and the wage $\pi_w$ **−0.106 %/q** (all
@Q4). All cyclical and inflation variables revert within the simulation window; the real-GDP
*level* completes reversion only over a multi-hundred-quarter horizon ($\ln Q$ is at $-0.062\%$
@Q40 and continues to zero) — neutrality holds in levels, just slowly. The cumulated-delta lemma
guarantees there is *no permanent* shift; only the depth and timing of the transient are model
properties. The forward regimes amplify the transient without disturbing the neutrality: the gap
trough deepens monotonically from VAR **−0.339%** through full-MCE **−0.378%** to HYBRID
**−0.386%**, because the financial forward jumpers deepen transmission but the FX and gap
accumulators still revert.

The complementary experiment isolates what *does* survive: a permanent FX move via
$\varepsilon^{e,perm}$ is permanent and **real-neutral**. At Q200, $\ln Q$ ($+0.00002$), $s^{gap}$
($-0.00000$) and $\hat y^{au}$ ($-0.00000$) are all $\approx 0$, while the price levels move
permanently in exactly the documented pass-through pattern of Table 16.3 — border ERPT fast and
near-complete, but consumer and domestic-VA pass-through genuinely low.

A separate permanent terms-of-trade shock (the Dutch-disease channel) is likewise real-neutral on
the GDP *level* — $\hat y^{au}$ peaks at only $+0.125\%$ and reverts to zero, $\ln Q$ ends at zero
— but its permanent relative-price consequence lives in the **RER trend $s^{bar}$**, not in the
stationary $s^{gap}$. The equilibrium RER $s^{bar}=-\theta_{rer,com}\,pcom^{bar}$ (with
$\theta_{rer,com}=0.107$, the cointegrating ln-TWI$\sim$ln-commodity elasticity) appreciates with
the permanent commodity-price trend and feeds **only** the I(1) export/import level targets and
$\text{e\_level}$; the transitory $s^{gap}$ reverts (it ends at $+0.03\%$ @Q400). This split is
deliberate: routing the I(1) commodity trend directly into $s^{gap}$ would make $s^{gap}$
non-stationary and blew the simulated variance up in an earlier draft, so the permanent
Dutch-disease appreciation was moved out of the gap and into the trend. The Dutch disease thus
shows as a permanent relative-price shift in the RER trend, not as a permanent output loss and not
as a permanent gap.

##### Table 16.3: Permanent exchange-rate pass-through (permanent FX move, @Q200; real-neutral)

| Price level | Pass-through @Q200 |
|---|---|
| Import (non-energy) | 0.571 |
| Energy import | 0.805 |
| Export | 0.688 |
| VA price (non-mining) | 0.025 |
| Consumer | 0.143 |

The consumer ERPT (0.143, via the $\omega_{pc}=0.2162$ import weight in the CPI) and the domestic
VA-price ERPT (0.025) are genuinely low — the documented AU consumer-price fact, now carried
correctly rather than washing out to zero as in the pre-port gap deflators.

### 16.7 Dimensions, census, and the units doctrine

The closure block also owns the bookkeeping the rest of the paper quotes. The live model
carries **405 declared endogenous variables** (the block-declared variables plus 46 Dynare
auxiliaries generated for the lag and difference operators), **92 exogenous shocks**, and
**668 parameters**. Of the 92 shocks, 85 carry an explicit standard error; the 7 silent ones are
the belief-VAR companion innovations, deliberately zero-variance in production simulation. The
three expectation regimes (VAR backward production, HYBRID financial-jumpers, full-MCE) all pass
the Blanchard–Kahn gate: VAR is purely backward with $\max|\mathrm{eig}(T)|=1.0$ (trend unit
roots only), HYBRID has $\max|\mathrm{eig}|=1.0875$ with $n_{\exp}=3$, and full-MCE
$\max|\mathrm{eig}|=2.058$ with $n_{\exp}=11$.

Estimation works in two unit classes, and the mapping into the model is governed by the
**two-class shock-std doctrine**. *Percent-per-quarter* objects (rates, inflation, price
growth) are displayed $\times 1$; *fraction* objects (real-quantity log-deviations, growth
deviations, gaps, log-levels, shares) are displayed $\times 100$. Estimation is done in percent;
estimated residual standard deviations entering fraction-class equations are converted $/100$ in
the shocks block. The documented consequence is that cross-class couplings estimated
percent-on-percent are implicitly $\sim 100\times$ stronger than the literal OLS coefficient —
that *is* the published transmission, and it is stated plainly rather than buried (the
wage-Phillips slope $\kappa_w=351.7$ is the mirror case, a fraction input mapped to a percent
output: the significant empirical wage-slack slope rescaled onto the present-value unemployment
gap so it applies at its intended $\approx0.64$ %/q per 1pp of slack rather than at $1/100$ of it).

The honest register applies here too. The reconciliation EC speed $\theta_E$ and the inventory
Leontief loading $n_{q,ag}$ are calibrated-unidentified (diagnostic-only and weakly-identified
respectively); the nominal-share overlay is report-only and explicitly *not yet* the endogenous
$P\cdot Q$ system it is scoping toward; and the closure sums (16.9) are deliberately non-zero,
their residual being the gross-versus-VA wedge that the diagnostic exists to expose. One
name-collision fix in the methodology-evolution record belongs here: the fiscal transfer-rule
speed was renamed $\kappa_{debt,fiscal}=0.05$ to break a silent last-wins override to $0.3$ by the
housing net-equity weight $\kappa_{debt}=0.3$; the fiscal block is report-only, so all headline
IRFs stayed bit-identical and the gate passed unchanged. The machine-zero reconciliation (16.5),
the bit-identical nominal overlay, and the verified $\lambda_{hyst}=0$ reversion are the three
pillars that make the aggregation trustworthy: the disaggregation leaks nothing, the overlay
disturbs nothing, and the model returns to where it started after any nominal shock.
