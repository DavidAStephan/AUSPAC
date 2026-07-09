## 4. Potential output and the five-way industry split

The single-sector FR-BDF production block has been disaggregated into a **five-way
gross-value-added (GVA) potential-output partition**, in which only the non-mining market
sector carries the full FR-BDF CES + factor-demand-FOC + PAC machinery. The motivation is
that Australia is a commodity exporter whose mining sector is structurally unlike the rest
of the economy: it is roughly 80%-foreign-owned, import-heavy in its capital build-out,
near-insensitive to domestic interest rates, and price-takes on a world commodity market.
Treating it as just another market branch of an aggregate CES produced first-order *sign*
errors in exactly the commodity / terms-of-trade scenarios the model exists to run (§4.7).
The split confines mining to a thin, rate-insensitive **supply** chain and lets it reach
GDP through the supply side only. Three further branches are then carved off: a non-market
public-services branch (health/education/government), an ownership-of-dwellings quasi-industry
(production of imputed rent), and an agriculture (farm) quasi-industry carved out of the
non-mining-market slice.

This chapter is organised around that partition. §4.1 sets out the aggregation: the GVA
weights, the potential-growth law, the reconciliation identity, the bottom-up GDP build,
and the gap-as-residual closure. §4.2–§4.6 then take the five branches in turn — the
non-mining-market CES core (the FR-BDF engine; §4.2–§4.3), mining and the commodity price
(§4.4), dwellings (§4.5), agriculture (§4.6) and the demand-determined non-market sector
(§4.6). §4.7 closes with the commodity-transmission diagnosis and long-run neutrality.

Throughout, the output gap is the **gap-as-residual (F2) flip**,
$\hat y^{au}_t = \ln Q_t - \ln Q^N_t$: realised GDP is built bottom-up from branch VAs and
potential is the VA-weighted sum, so the gap is a *residual* of the two, not its own
random-walk accumulator. The block is long-run neutral ($\lambda_{hyst}=0$).

### 4.1 The five-way partition, aggregation and the gap-as-residual closure

Potential output is partitioned by chain-volume GVA shares into mining, non-mining market
(ex-agriculture), non-market public services, ownership of dwellings, and agriculture
(Table 4.1).

#### Table 4.1: Gross-value-added partition (five-way GVA weights, $\Sigma=1$)

| Sector | Weight $w^{QN}_j$ | Symbol | Treatment |
|--------|------|--------|-----------|
| Mining | **0.1180** | $w^{QN}_m$ | thin supply chain; capacity ratchet + utilisation; forward-PAC capex |
| Non-mining market (ex-ag) | **0.5830** | $w^{QN}_{nm}$ | genuinely nonlinear CES + factor FOC + the PAC core (the FR-BDF engine) |
| Non-market public | **0.1849** | $w^{QN}_{nmk}$ | **demand-determined** HUC industry; cost-anchored supply norm |
| Ownership of dwellings | **0.0928** | $w^{QN}_{dw}$ | Production-of-Rent ratchet ($\kappa_{qh}\approx1$) + effective-labour land leg |
| Agriculture (farm) | **0.0213** | $w^{QN}_{ag}$ | PEER-A GAG = GAGU + GRAIN; rainfall/weather gap, acyclical |

The five weights sum to 1.0 and are **calibrated** VA shares from the I-O bridge
(`data/build_io_bridge.py`, ABS 5209.0 Input-Output Tables, cross-checked against ABS 5206
chain-volume industry GVA). They are *not* estimated, and they are load-bearing: the
disaggregation must re-aggregate to the single-sector potential, which it does only if
$\Sigma_j w^{QN}_j\,m_j \approx w^{QN}_{nm}$ holds for the GDP-P = GDP-E reconciliation; the
non-mining-market weight is stated **ex-agriculture** at $w^{QN}_{nm}=0.5830$ (the agriculture
slice $w^{QN}_{ag}=0.0213$, I-O nominal cross-check 0.0217, was carved off the earlier
composite 0.6043).

**Aggregate potential growth** is the VA-weighted sum of the five sector potential growths:

$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t + w^{QN}_{ag}\,\Delta\ln Q^{*,ag}_t \tag{4.1}$$

accumulated into the headline I(1) potential level and its de-drifted (SS = 0) companion:

$$\ln Q^N_t = \ln Q^N_{t-1} + \Delta\ln Q^*_t, \qquad \ln Q^{N,cyc}_t = \ln Q^{N,cyc}_{t-1} + (\Delta\ln Q^*_t - g_y). \tag{4.2}$$

On the balanced-growth path each sector grows at the master drift $g_y$, so with $\Sigma w=1$
the aggregate trend is *exactly* $g_y$. The balanced-growth rate is itself decomposed into a
labour-productivity rate and a population rate (Table 4.2): $g_y = g_{prod} + g_{pop} =
0.40 + 0.35 = 0.75$ %/quarter. The construction trick that holds (4.1) at exactly $g_y$
regardless of the individual sector drifts is the non-mining drift *offset*,
$g_{qnm} = (g_y - w^{QN}_m\,g_{qm} - (w^{QN}_{nmk}+w^{QN}_{dw}+w^{QN}_{ag})\,g_y)/w^{QN}_{nm}$,
which with $g_{qm}=g_y$ resolves to $g_{qnm}=g_y$ but keeps the aggregate trend exact if any
sector drift is re-pinned.

#### Table 4.2: Balanced-growth trend rates (%/quarter)

| Parameter | Value | Role | Status |
|---|---|---|---|
| $g_{\lambda N}$ | 0.40 | Harrod-neutral (labour-augmenting) tech = labour-productivity growth | CALIBRATED |
| $g_{pop}$ | 0.35 | population / labour-force trend | CALIBRATED |
| $g_{prod}$ | 0.40 | labour-productivity growth ($=g_{\lambda N}$) | DERIVED |
| $g_y$ | 0.75 | master BGP real-aggregate drift ($=g_{prod}+g_{pop}$) | DERIVED |
| $g_{qm}=g_g=g_c=\dots$ | 0.75 | all real-aggregate LR drifts pinned to BGP | IMPOSED |

Note that $g_{\lambda N}$ was re-scaled in 2026-06-25 from the old Hicks-residual 0.22 to the
Harrod-neutral 0.40 (§4.3): productivity is now labour-augmenting, so labour-productivity
growth equals $g_{\lambda N}$ directly rather than the old $g_{\lambda N}/(1-\alpha_k)$
Cobb-Douglas conversion.

**The reconciliation identity.** A reconciliation variable re-sums the five sector *level*
potentials at the same GVA weights,

$$\ln Q^{N,\text{recon}}_t \equiv w^{QN}_m\ln Q^N_{m,t} + w^{QN}_{nm}\ln Q^N_{nm,t} + w^{QN}_{nmk}\ln Q^N_{nmk,t} + w^{QN}_{dw}\ln Q^N_{dw,t} + w^{QN}_{ag}\ln Q^N_{ag,t}, \tag{4.3}$$

so that $\ln Q^{N,\text{recon}}_t \equiv \ln Q^N_t$ holds by construction. Because each
$\ln Q^N_j$ is the cumulant of $\Delta\ln Q^{*,j}$ and (4.1) is the weighted sum of those same
growths, the live Dynare residual is machine zero
($\max_t|\ln Q^{N,\text{recon}}_t - \ln Q^N_t| \approx 1\times10^{-13}$ across all shocks),
confirming the disaggregation re-aggregates to the single-sector potential exactly. This is a
no-leakage check on the disaggregation, not a behavioural equation.

**The bottom-up GDP build.** Realised GDP is a genuine VA sum,

$$\ln Q_t = w^{QN}_m\ln Q^m_t + \big(w^{QN}_{nm}\ln Q^N_{nm,t} + \hat y^{nm,\text{resid}}_t\big) + w^{QN}_{nmk}\ln Q^{nmk}_t + w^{QN}_{dw}\ln Q^{dw}_t + iv^{\text{gap}}_t + w^{QN}_{ag}\ln Q^{ag}_t, \tag{4.4}$$

i.e. mining VA ($\ln Q^m = \ln Q^N_m + q^{m,gap}$), non-mining-market potential **plus its
residual gap** $\hat y^{nm,resid}$ (already in GDP-share units, hence added not weighted),
non-market VA, dwellings VA, the inventories contribution $iv^{gap}$, and agriculture VA
($\ln Q^{ag} = \ln Q^N_{ag} + \hat y^{ag,gap}$). The cyclical content is dominated by
$\hat y^{nm,resid}$ plus $w^{QN}_m\,q^{m,gap}$, with the small $w^{QN}_{ag}\,\hat y^{ag,gap}$
and $iv^{gap}$; non-market and dwellings contribute almost no cycle.

**The gap-as-residual (F2) flip.** The aggregate output gap is the *residual* of the
bottom-up build (4.4) and the weighted-sum potential (4.1)–(4.2):

$$\hat y^{au}_t = \ln Q_t - \ln Q^N_t. \tag{4.5}$$

This is the **F2 production/demand hybrid**: the realised gap reconciles the bottom-up
production aggregate with the expenditure side rather than being an independent random-walk
accumulator. It feeds consumption, the labour-hoarding/hours accelerator, the automatic
stabilisers and investment. A statistical-discrepancy diagnostic $sd\_gap = \hat y^E_t - \hat
y^{au}_t$ guards the expenditure-vs-production reconciliation (it exposed the inverted
commodity-boom sign of an earlier draft, §4.7); it is report-only.

### 4.2 The non-mining-market CES technology and factor demand

The non-mining market sector ($\approx$58% of GVA) is the supply-side core that retains the FR-BDF
CES production technology, now carried as a **genuinely nonlinear CES** in intensive
(capital-deepening) form rather than its log-linear approximation:

$$\ln Q^N_{nm,t} = (\ln N^{\text{eff}}_t + \ln\lambda^N_t) + \frac{\sigma_{nm}}{\sigma_{nm}-1}\log\!\Big[\alpha_{nm}\,e^{\frac{\sigma_{nm}-1}{\sigma_{nm}}\big(\ln K^{nm}_t - (\ln N^{\text{eff}}_t + \ln\lambda^N_t)\big)} + (1-\alpha_{nm})\Big] + \kappa_{xq}\,\ln WDR^{dd}_t. \tag{4.6}$$

The substitution elasticity $\sigma_{nm}=0.545$ now *bites in the aggregator* (the term inside
the log is the only place capital and effective labour combine), with $\alpha_{nm}=0.35$ the
capital share. The CES is **normalised at $k^*=\ln K^{nm}-\ln N^{\text{eff}}-\ln\lambda^N=0$**,
so the local capital share is exactly $\alpha_{nm}$ and the level pins to 0 with no extra
constant. To first order ($g'(0)=\alpha_{nm}$) it log-linearises exactly to the
share-weighted growth form,

$$\Delta\ln Q^{*,nm}_t = g_{qnm} + \alpha_{nm}\,\Delta\ln k^{nm}_t + (1-\alpha_{nm})\big(\Delta\ln\overline{pop}_t + \Delta\ln\lambda^N_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t\big) + \kappa_{xq}(\Delta\ln wdr_t - g_{world}), \tag{4.7}$$

which the linear gap machinery reads; the CES curvature is a pure second-order term confined
to the level, so the order-1 IRFs are unchanged. Crucially, $\lambda^N$ enters as
**labour-augmenting (Harrod-neutral)** technology, added *inside* effective labour — not as a
Hicks-additive term. A labour-augmenting productivity gain therefore raises output exactly
1:1 in the long run (versus the $1/(1-\alpha)=1.54$ overshoot a Hicks term plus capital
deepening would give). The four labour-supply margins (population, NAIRU via
$\Delta\text{emprate}=(1-u^*)$, participation, hours) all enter at the labour share
$(1-\alpha_{nm})$; the NAIRU-in-labour-supply construction (2026-06-24) **replaced** the old
additive $-\kappa_{unm}\,u^{*,gap}/100$ shifter, which is now retired.

The CES labour input and the de-drifted effective-labour-supply anchor are

$$\ln N^{\text{eff}}_t = \ln N^{\text{eff}}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t + g_y, \tag{4.8}$$
$$\ln L^{\text{eff,cyc}}_t = \ln L^{\text{eff,cyc}}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t + \Delta\ln\lambda^N_t. \tag{4.9}$$

**Sigma is sector-estimated.** Estimating the labour first-order condition with the aggregate
GDP implicit-price deflator gave a gate-failing $\sigma_{nm}=0.118$ — a *deflator artifact*,
because the production-side GDP IPD injects the mining/commodity export-price swing into the
slope-identifying regressor. Re-estimating on a domestic (export-free) deflator raises it to a
data-justified, gate-passing value (Table 4.3) that is statistically indistinguishable from
the aggregate single-sector estimate of 0.5366; the prior fallback *value* was right, only its
provenance was wrong.

#### Table 4.3: Non-mining CES substitution elasticity by deflator (`results_ces_nm_deflator_retest.txt`)

| VA-price deflator | $\sigma_{nm}$ (level) | t | R² | status |
|---|---|---|---|---|
| GDP IPD (baseline, contaminated) | 0.118 | 4.51 | 0.163 | rejected (deflator artifact) |
| **Domestic Final Demand (adopted)** | **0.545** | **12.88** | **0.615** | **ESTIMATED** |
| Gross National Expenditure | 0.558 | 12.91 | 0.616 | cross-check |

The CES-dual cost-push pass-throughs into the non-mining VA price (Chapter 5) are pinned by
this calibration: $\gamma^{nm}_{ULC} = (1-\alpha_{nm})\sigma_{nm} = 0.3543$ and
$\gamma^{nm}_{UCK} = \alpha_{nm}\sigma_{nm} = 0.1908$ — derived, not free parameters.

### 4.3 The investment FOC, user cost, and TFP → GDP exactly 1:1

The factor first-order condition gives a desired-capital target — the structural business
investment $\hat{ib}$ — anchored to the **exogenous** effective-labour trend, not to
capital-inclusive potential:

$$\hat{ib}_t = \rho^{ib}_{aux}\,\hat{ib}_{t-1} + (1-\rho^{ib}_{aux})\big(\ln L^{\text{eff,cyc}}_{t-1} - \sigma_{nm}\,\hat{rKB}_{t-1}\big) + \varepsilon^{var,ib}_t, \tag{4.10}$$

i.e. the FR-BDF intensive FOC "desired log capital = effective labour − $\sigma$ × real user
cost". Keying the income leg off exogenous $\ln L^{\text{eff,cyc}}$ rather than potential is the
needle that pins **TFP → GDP exactly 1:1** ($k^*\to0$): capital cannot chase its own output
contribution, so there is no capital-deepening over-accumulation loop. The rate channel runs
through the live user-cost gap,

$$\hat{rKB}_t = \rho^{rKB}_{aux}\,\hat{rKB}_{t-1} + a^{rKB}_{uc}\,\frac{uc\_k\_gap_{t-1}}{100} + \varepsilon^{var,rKB}_t, \tag{4.11}$$

where the Jorgenson real user cost is

$$uc\_k_t = (wacc_t - \overline\pi^{au}_t) + 100\,\delta_k - (\pi^{ib}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT,gap}_t. \tag{4.12}$$

This deflates the relative price of investment goods by the **ex-mining domestic** VA price
$\pi^{Q,dom}$ (not aggregate $\pi^Q$), so a terms-of-trade windfall does not spuriously spike
the user cost; $wacc$ is a fixed-weight blend of equity, A-rated-loan and BBB-bond costs.

The PAC investment law then error-corrects toward the CES target with a forward PAC term, the
output-gap accelerator, and the **PEER-A Tobin-Q capital-stock accelerator**:

$$\Delta\ln IB^{nm}_t = b^0_{ib}(\hat{ib}_{t-1}-\ln IB^{nm}_{t-1}) + b^1_{ib}\Delta\ln IB^{nm}_{t-1} + b^2_{ib}\Delta\ln IB^{nm}_{t-2} + \mathcal{P}^{ib}_t + b^3_{ib}\,\hat y^{nm}_t + \lambda_{kacc}\big((\ln N^{\text{eff}}_{t-1}+\ln\lambda^N_{t-1})-\ln K^{nm}_{t-1}\big) + \varepsilon^{ib}_t. \tag{4.13}$$

The accelerator $\lambda_{kacc}=0.05$ keys off the EXOGENOUS desired capital
$(\ln N^{\text{eff}}+\ln\lambda^N)$, so it stays SS-neutral and does not re-introduce the
capital→output→target self-reinforcement (keeping $\lambda^N$→GDP 1:1). AUSPAC's flow-target
investment is otherwise slow-converging — the FR-BDF/ECB-BASE property (FR-BDF documents a
~40-year BGP convergence); the Tobin-Q accelerator is the one PEER-A device that speeds it
(half-life ~7yr → ~5yr).

**Harrod-neutral technology.** Productivity is a labour-augmenting random walk filtered to a
persistent level:

$$\ln\lambda^{N,LR}_t = \ln\lambda^{N,LR}_{t-1} + \varepsilon^{\lambda N,LR}_t + \varepsilon^{gprod}_t, \quad \ln\lambda^N_t = \rho_{\lambda N}\ln\lambda^N_{t-1} + (1-\rho_{\lambda N})\ln\lambda^{N,LR}_t, \quad \Delta\ln prod_t = \Delta\ln\lambda^N_t. \tag{4.14}$$

The 2026-06-25 consistency fix replaced the old $\Delta\ln\lambda^N/(1-\alpha_k)$
Cobb-Douglas-Hicks conversion (which over-stated the wage/ULC/deflator response by ~1.82×)
with the clean Harrod-neutral form $\Delta\ln prod = \Delta\ln\lambda^N$. The payoff is the
long-run coherence, verified in the production VAR at $Q200$: a +1 s.d. permanent
labour-augmenting shock ($\varepsilon^{\lambda N,LR}$) raises GDP **+0.99% ($\approx$1:1)** with
$\ln\lambda^N\!\to\!1.00$ and employment supply-pinned ($\ln N\!\to\!0$, so measured labour
productivity $\ln Q-\ln N\!\to\!0.99$); a +1% population shock gives GDP **+1.0000%** (all five
sectors, employment and capital converge to +1.0000, with $u^{gap}$, the policy rate and
per-capita GDP all $\to0$); a +1% trend-hours shock **+1.00%** (employment flat, per-capita +1%);
a +1% participation shock **+1.00%** (employment +1%); and a −1pp NAIRU shock **+1.05%** (NAIRU
enters effective labour supply, $\Delta\text{emprate}\approx+0.0105$ — a 1pp cut raises the
employment rate +1.047%, the $1/(1-u^*_{ss})$ correction).

#### Table 4.4: Non-mining CES, factor-demand and investment parameters

| Parameter | Symbol | Value | Status | Source |
|---|---|---|---|---|
| CES substitution elasticity | $\sigma_{nm}$ | **0.545** | ESTIMATED (t=12.88, R²=0.61, DFD-deflated) | `results_ces_nm_deflator_retest.txt` |
| CES capital share | $\alpha_{nm}$ | 0.35 | CALIBRATED (prior; ≠ $\alpha_k=0.45$) | au_pac.mod |
| ULC pass-through | $\gamma^{nm}_{ULC}$ | 0.3543 | DERIVED $=(1-\alpha_{nm})\sigma_{nm}$ | au_pac.mod |
| UCK pass-through | $\gamma^{nm}_{UCK}$ | 0.1908 | DERIVED $=\alpha_{nm}\sigma_{nm}$ | au_pac.mod |
| export-capacity CES leg | $\kappa_{xq}$ | 0.1125 | CALIBRATED | au_pac.mod |
| Tobin-Q accelerator speed | $\lambda_{kacc}$ | 0.05 | CALIBRATED-unidentified (~5yr HL) | au_pac.mod |
| investment ECM speed | $b^0_{ib}$ | 0.096 | CALIBRATED (wp1044 Option-1; AU OLS rejects) | `results_business_inv_nm.txt` |
| inv growth persistence | $b^1_{ib},b^2_{ib}$ | 0.33, 0.11 | CALIBRATED (wp1044) | au_pac.mod |
| output-gap accelerator | $b^3_{ib}$ | 0.69 | CALIBRATED (AU est. insig, t=−0.57) | `results_business_inv_nm.txt` |
| user-cost-gap loading | $a^{rKB}_{uc}$ | 60.0 | CALIBRATED | au_pac.mod |
| non-mining depreciation | $\delta_k$ | 0.0134 | CALIBRATED (PIM) | au_pac.mod |
| NAIRU additive shifter | $\kappa_{unm}$ | **RETIRED** | NAIRU now in $\ln N^{\text{eff}}$ | au_pac.mod |

The AU non-mining investment PAC OLS gave a valid $\chi$ root but level coefficients that are
not reversion-feasible for the model (and the output-gap accelerator was insignificant,
t=−0.57); the .mod therefore uses the wp1044 Option-1 *calibration* as a disclosed fallback,
in keeping with the project's coefficient policy (impose theory targets, estimate speeds,
calibrate only where unidentified or data-rejected).

### 4.4 The mining sector and the commodity price (trend plus cycle)

Mining is a thin, rate-insensitive supply chain: a commodity-price cash-flow target drives
lumpy mining investment, which accumulates into mining capital and ratchets up mining capacity
through a distributed time-to-build lag with decreasing returns to reproducible capital. The
2026 P1–P3 refactor added a full **trend-plus-cycle commodity-price decomposition** and a
**forward-looking PAC** for capex (Route B1) — both absent from the single-sector antecedents.

**Commodity price — trend, level, gap.** The exogenous real commodity price is decomposed
into a permanent trend, an observed level that error-corrects to the trend, and a stationary
gap:

$$\bar P^{com}_t = \bar P^{com}_{t-1} + \varepsilon^{tot,perm}_t, \quad P^{com}_t = P^{com}_{t-1} + \Delta\ln P^{com}_t - \lambda_{pcom}\big(P^{com}_{t-1} - \bar P^{com}_{t-1}\big), \quad pcom^{gap}_t = P^{com}_t - \bar P^{com}_t. \tag{4.15}$$

The trend $\bar P^{com}$ is a driftless random walk moved only by the permanent terms-of-trade
shock $\varepsilon^{tot,perm}$; the observed level accumulates commodity-price growth and
error-corrects to the trend at the slow empirical speed $\lambda_{pcom}=0.10$ (half-life
~6.6q). Commodity-price growth itself is an AR(1) driven by a world-demand composite (a
weak/insignificant US-activity leg $b^{us}_{pcom}=0.29$ and a significant China
industrial-production leg $b^{cn}_{pcom}=1.00$, t=3.2). Crucially, mining capex, capacity,
fiscal and household-income channels all read the *observed level* (P2), so a *permanent*
commodity shift now has a real channel the old "fixed-zero accumulator" gap could not carry;
for transitory shocks ($\bar P^{com}=0$) the gap follows exactly the old accumulator law, so
transitory IRFs are bit-identical to the pre-refactor model.

**Dutch-disease RER trend.** A permanent commodity-price rise drives a permanent real
*appreciation* through the equilibrium-RER trend,

$$\bar s_t = -\theta_{rer,com}\,\bar P^{com}_t, \qquad \theta_{rer,com}=0.107, \tag{4.16}$$

(model sign: $s$ up = depreciation, so $\bar s<0$ is appreciation). This trend enters only the
I(1) export/import level targets and nominal FX — never the stationary $s^{gap}$ or any growth
equation (the reverted attempt to route it through $s^{gap}$ blew up the simulated variance ~49×,
because an I(1) trend inside a stationary gap makes the gap I(1)). The permanent appreciation
therefore lives in the *trend* $\bar s$, while the stationary gap reverts: in the production VAR a
permanent terms-of-trade shock (10% impulse) drives a large transitory appreciation
($s^{gap}$ **+1.890% @Q12**) that reverts to $\approx$0 by the long horizon (end +0.034%, well inside
the reversion band). The Dutch disease is thus a permanent *relative-price* (trend-RER)
phenomenon, not a permanent output loss and not a permanent gap.

**Mining investment — forward PAC.** Mining capex error-corrects to a quasi-rent cash-flow
target that nets the fixed-factor resource rent and reads the observed price level, plus the
balanced-growth labour-supply leg:

$$\widehat{ib}^m_t = \theta_{ibm,cf}\,\tfrac{(1-s_{rent,m})P^{com}_t}{100} - \sigma_{ibm}\,\tfrac{i^{gap}_t}{100} + \ln L^{\text{eff,cyc}}_t, \tag{4.17}$$
$$\Delta\ln I^B_{m,t} = b^0_{ibm}\big(\widehat{ib}^m_{t-1}-\ln I^{B,cyc}_{m,t-1}\big) + b^1_{ibm}\Delta\ln I^B_{m,t-1} + \mathcal{P}^{ib_m}_t + b^3_{ibm}\tfrac{\Delta\ln P^{com}_t}{100} + \varepsilon^{ib_m}_t. \tag{4.18}$$

The forward PAC term $\mathcal{P}^{ib_m}$ is a frozen belief-VAR in production/hybrid (it
correctly discounts the mean-reverting commodity cycle) and the analytic
discounted-future-growth form in full-MCE. The growth-neutrality fix loads the belief
target-lag on the *cyclical* part of $\widehat{ib}^m$ (the commodity-gap proxy the belief was
minted on), so the persistent legs ($\bar P^{com}$, $\ln L^{\text{eff,cyc}}$) get zero PAC and there is
no permanent overshoot. The **domestic-rate sensitivity is zero** ($\sigma_{ibm}=0$): the rate
gap was insignificant and wrong-signed, and a structural-lever re-test against the real long
rate was also insignificant (t=−0.76). Australian mining capex is genuinely rate-insensitive
— the principal reason the disaggregation *dampens* rather than amplifies monetary
transmission.

**Capital, capacity ratchet and utilisation.** Mining capital follows a perpetual-inventory
law at $\delta_{K,m}=0.0154$, and mining potential is a CRS-CES ratchet in lagged capital with
decreasing returns plus an effective-labour-supply leg at the complementary share:

$$\Delta\ln Q^{*,m}_t = g_{qm} + \kappa^{QK}_m\!\!\sum_{j=4}^{16}\! w^{ttb}_j\,\Delta\ln K^m_{t-j} + (1-\kappa^{QK}_m)\big(\Delta\ln\overline{pop}_t+\Delta\ln\lambda^N_t+\Delta\text{emprate}_t+\Delta\text{lfp}^*_t+\Delta h^*_t\big) - dep_m. \tag{4.19}$$

Capacity grows with lagged mining capital at $\kappa^{QK}_m=0.51$ (estimated reproducible-capital
elasticity $k_K=0.514$, t=18.6 in levels) through a distributed time-to-build profile (weights
sum to 1, peak 4q, mean lag ~7.8q), plus a labour-supply leg at $(1-\kappa^{QK}_m)=0.49$. Both
factors enter at proper CRS shares, so a permanent labour-supply rise gives output +1 with K/L
constant. Realised mining VA is capacity plus a persistent utilisation gap,
$\ln Q^m_t = \ln Q^N_{m,t} + q^{m,gap}_t$, where

$$q^{m,gap}_t = \rho_{qm}\,q^{m,gap}_{t-1} + \psi_{qm}\,pcom^{gap}_t + \psi_{qm,wd}\,\hat y^{us}_{t-1} + \varepsilon^{q_m}_t. \tag{4.20}$$

The commodity-*price* loading $\psi_{qm}=0$ (supply-constrained: a price rise cannot push
output above capacity short-run), but world *demand* rations utilisation
($\psi_{qm,wd}=0.1987$, t=2.21). The mining VA deflator is the AUD commodity-index
pass-through, the channel by which a boom moves nominal GDP far more than real GDP (the
GDP-vs-GDI wedge):

$$\pi^Q_{m,t} = \rho_{pQm}\pi^Q_{m,t-1} + \alpha_{pQm}\big(\Delta\ln P^{com}_t + \Delta e_t + \varepsilon^{tot,perm}_t\big) + \alpha_{pQm1}\big(\Delta\ln P^{com}_{t-1} + \Delta e_{t-1}\big), \tag{4.21}$$

with $\alpha_{pQm}=1.2194$ (t=20.9, ABS 6457 bulk export price index; long-run pass-through
~1.5) and a near-zero contract lag ($\alpha_{pQm1}=-0.0265$).

#### Table 4.5: Mining and commodity-price parameters

| Parameter | Symbol | Value | Status | Source |
|---|---|---|---|---|
| commodity-price AR | $\rho_{pcom}$ | 0.3839 | ESTIMATED (t=4.35) | `results_pcom_world_demand.txt` |
| China world-demand leg | $b^{cn}_{pcom}$ | 1.0014 | ESTIMATED (t=3.22) | `results_pcom_world_demand.txt` |
| US-activity leg | $b^{us}_{pcom}$ | 0.2895 | ESTIMATED (t=0.86, insig, kept) | `results_pcom_world_demand.txt` |
| level→trend EC speed | $\lambda_{pcom}$ | 0.10 | CALIBRATED (moment-consistent, HL ~1.6yr) | `estimate_pcom_meanrev.m` |
| Dutch-disease RER elasticity | $\theta_{rer,com}$ | 0.107 | ESTIMATED (cointegrating ln_TWI~ln_pcom) | `estimate_rer_commodity.m` |
| utilisation-gap AR | $\rho_{qm}$ | 0.6352 | ESTIMATED (t=9.25) | `results_qm_world_demand.txt` |
| utilisation ← world demand | $\psi_{qm,wd}$ | 0.1987 | ESTIMATED (t=2.21) | `results_qm_world_demand.txt` |
| utilisation ← commodity price | $\psi_{qm}$ | 0.0 | ESTIMATED→dropped (t<1, supply-constrained) | `results_mining_supply.txt` |
| resource-rent share | $s_{rent,m}$ | 0.50 | CALIBRATED-unidentified (ABS 5204) | au_pac.mod |
| cash-flow target loading | $\theta_{ibm,cf}$ | 1.9898 | ESTIMATED (comgap t=2.06) | `results_mining_investment_ecm.txt` |
| mining-inv rate sensitivity | $\sigma_{ibm}$ | 0.0 | ESTIMATED→dropped (wrong-sign; long-rate t=−0.76) | `results_mining_investment_ecm.txt` |
| mining-inv ECM speed | $b^0_{ibm}$ | 0.1269 | ESTIMATED (EC t=−2.51) | `results_mining_investment_ecm.txt` |
| mining depreciation | $\delta_{K,m}$ | 0.0154 | ESTIMATED (PIM ~6%/yr) | `results_mining_supply.txt` |
| mining capital elasticity | $\kappa^{QK}_m$ | 0.51 | ESTIMATED ($k_K=0.514$, t=18.6) | `results_mining_capital_elasticity.txt` |
| time-to-build profile | $w^{ttb}_{4..16}$ | gamma, mean 7.8q | ESTIMATED/CALIBRATED ($p=0.25,q=0.80$) | `results_mining_ttb.txt` |
| deflator pass-through | $\alpha_{pQm}$ | 1.2194 | ESTIMATED (t=20.9, ABS 6457) | `results_mining_deflator_lags.txt` |
| foreign-ownership share | $\phi_{fo}$ | 0.70 | CALIBRATED | au_pac.mod |
| transitory commodity→FX | $\beta_{s,tot}$ | 0.0003 | CALIBRATED (orig OLS t=3.10) | `results_rer_commodity.txt` |

### 4.5 The dwellings (Production-of-Rent) quasi-industry

Ownership of dwellings is a single quasi-industry producing imputed rent through an PEER-A
"Production-of-Rent" capacity ratchet. Dwelling-services capacity has a $\kappa_{qh}\approx1$
elasticity to the actual dwelling capital stock plus a $(1-\kappa_{qh})$ housing-LAND leg that
grows with effective labour SUPPLY:

$$\ln Q^N_{dw,t} = \kappa_{qh}\,\ln K^{dw}_{t-1} + (1-\kappa_{qh})\,(\ln pot\_trend_t + \ln L^{\text{eff,cyc}}_t) + \kappa_{qh}\,g_y, \tag{4.22}$$
$$\Delta\ln Q^{*,dw}_t = g_y + \Delta\ln Q^{*,dw,rep}_t + (1-\kappa_{qh})\big(\Delta\ln\overline{pop}_t + \Delta\ln\lambda^N_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t\big). \tag{4.23}$$

Here $\ln pot\_trend_t$ is the **shared balanced-growth-path trend intercept**, carried as a level:
it is the common $g_y$ drift accumulated once, $\ln pot\_trend_t = \ln pot\_trend_{t-1} + g_y$ (with
detrended steady state $=0$), and read by every sector's trending *level*-production function so they
all share a single BGP intercept rather than each re-declaring the drift. The calibrated $\kappa_{qh}=0.95$
validates PEER-A's Production-of-Rent capital elasticity $\approx$1;
the land leg follows PEER-B ("the supply of housing land grows with working-age population, the
efficiency $\lambda$ with labour efficiency"), so dwellings VA scales 1:1 under a uniform
productivity, population, or NAIRU gain. Realised dwelling VA adds a near-acyclical utilisation
gap, $\ln Q^{dw}_t = \ln Q^N_{dw,t} + \hat y^{dw,gap}_t$, with $\hat y^{dw,gap}_t = \rho_{dw}\,
\hat y^{dw,gap}_{t-1} + \psi_{dw}\,ph^{gap}_{t-1} + \beta^{dw}_c\,\hat y^{nm,resid}_{t-1} +
\varepsilon^{q_{dw}}_t$, where the price-to-gap loading $\psi_{dw}=0$ deliberately decouples
the realised gap from the house-price gap (it would otherwise build a near-unit-root chain).
The dwelling stock is a perpetual-inventory accumulator of housing investment; full house-price,
investment, wealth and credit dynamics belong to the housing chapter. As a supply branch,
dwellings feed $\ln Q^{N,\text{recon}}$, $\ln Q$ and the CPI rent leg, but contribute almost no
cyclical content to the monetary gap.

### 4.6 Agriculture and the demand-determined non-market sector

**Agriculture (farm) quasi-industry.** Agriculture is carved out of the non-mining-market
slice as a thin PEER-A-style quasi-industry, GAG = GAGU (underlying potential) + GRAIN (rainfall
/ weather), at VA weight $w^{QN}_{ag}=0.0213$. Farm potential trends at the full
effective-labour-supply rate, and realised farm VA adds an **acyclical** weather gap:

$$\Delta\ln Q^{*,ag}_t = g_y + \Delta\overline{pop}_t + \Delta\text{emprate}_t + \Delta\text{lfp}^*_t + \Delta h^*_t + \Delta\lambda^N_t + \varepsilon^{y,ag}_t, \tag{4.24}$$
$$\hat y^{ag,gap}_t = \rho_{ag}\,\hat y^{ag,gap}_{t-1} + \varepsilon^{ag}_t, \qquad \ln Q^{ag}_t = \ln Q^N_{ag,t} + \hat y^{ag,gap}_t, \tag{4.25}$$

with $\rho_{ag}=0.6766$ (t=11.0, the PEER-A GRAIN distributed-lag rainfall persistence). The
weather gap carries no output-, rate-, or commodity-price loading, so a drought or bumper
harvest moves farm VA (and thence GDP at the 0.0213 weight) without spuriously moving the
cyclical monetary gap. Two carve-outs keep the split clean: an employment carve
$share^n_{ag}=0.026$ (farm share of *total* employment; exceeds the VA share because
agriculture is labour-intensive, with a low Leontief loading $n_{q,ag}=0.25$ since a bumper
harvest raises yield not headcount), and the **non-farm pivot**
$\hat y^{nonfarm}_t = \hat y^{au}_t - w^{QN}_{ag}\,\hat y^{ag,gap}_t$, which is what the
employment trend and non-mining potential read — so the farm weather spike does not contaminate
the labour trend or the monetary IRF (monetary transmission is bit-identical to the
pre-agriculture model). In the stochastic simulation, std($\hat y^{au}$) = 1.835 $\approx$
std($\hat y^{nonfarm}$) = 1.831; the farm weather adds only 0.004.

**The demand-determined non-market sector.** Since the 2026-06-24 rebuild, the non-market
public-services branch (health/education/government) is a **demand-determined HUC industry**
(PEER-A-style), cloning the live market machinery. Its supply *norm* (potential) is a pure
cost-anchored capacity that reads public capital at the cost-share elasticity
$\kappa_{qk,g}=0.1079$ plus an aggregate-potential drag,

$$\Delta\ln Q^{*,nmk}_t = g_y + \kappa_{qk,g}\,\Delta\ln K^g_{t-1} + (1-\kappa_{qk,g})\,(\Delta\ln Q^*_{t-1}-g_y) + nmk\_trend_t + \varepsilon^{y,nmk}_t, \tag{4.26}$$

while realised output is set by an I-O **demand aggregate** that error-corrects to that norm:

$$\Delta\ln Q^{nmk,dem}_t = w_c n_c(\Delta\ln c_t-g_c) + w_{ib} n_{ib}(\dots) + w_{ih} n_{ih}(\dots) + \underbrace{w_{gc}\,w_{nm,g}(\Delta\ln g_t-g_g) + w_{gi}\,n_{ib}(\Delta\ln ig_t-g_g)}_{\text{govt own-production}} + w_x n_x(\dots) - \theta_{dem,nmk}\,\hat y^{nmk,resid}_{t-1} + w^{QN}_{nmk}\,g_y, \tag{4.27}$$

with the realised non-market gap $\hat y^{nmk,resid}_t = \ln Q^{nmk,dem}_t - w^{QN}_{nmk}\ln
Q^N_{nmk,t} + w^{QN}_{nmk}\,\varepsilon^{nmk}_t$. This is the **supply route** by which a
government-spending expansion is expansionary: the govt-funded slice of public-services output
($w_{gc}\,w_{nm,g}=w^{QN}_{nmk}\,\theta_{g,nmk}$ exactly, with $\theta_{g,nmk}=0.6292$) raises
non-market VA, while a separate income-netting object removes the same govt-funded production
from private (consumption) income so the demand loop closes balanced-budget. A tax-financed
provision expansion is thus **supply-side, not a demand boom** — which is why a 1pp government
spending shock now gives $\hat y^{au}$ **+0.394% @Q4** (the demand-determined rebuild; the old
paper's +1.49% reflected a pre-rebuild large demand multiplier). The non-market potential drag
coefficient was re-pinned $(1-\theta_{g,nmk}-\kappa_{qk,g}) \to (1-\kappa_{qk,g})$ when the
own-production driver moved from potential to the demand aggregate, preserving the $g_y$ trend
exactly.

#### Table 4.6: Agriculture, dwellings and non-market parameters

| Parameter | Symbol | Value | Status | Source |
|---|---|---|---|---|
| farm GVA weight | $w^{QN}_{ag}$ | 0.0213 | CALIBRATED (ABS 5206; I-O 0.0217) | `results_farm_gap.txt` |
| farm weather-gap AR | $\rho_{ag}$ | 0.6766 | ESTIMATED (t=11.0, R²=0.46) | `results_farm_gap.txt` |
| farm employment share | $share^n_{ag}$ | 0.026 | CALIBRATED (ABS Labour Account) | au_pac.mod |
| farm Leontief loading | $n_{q,ag}$ | 0.25 | CALIBRATED-unidentified | au_pac.mod |
| dwellings VA elasticity to capital | $\kappa_{qh}$ | 0.95 | CALIBRATED (validates PEER-A $\approx$1) | au_pac.mod |
| dwellings gap AR | $\rho_{dw}$ | 0.945 | ESTIMATED (slow) | au_pac.mod |
| dwellings gap ← house price | $\psi_{dw}$ | 0.0 | CALIBRATED (decouples; breaks unit-root chain) | au_pac.mod |
| public-capital output elasticity | $\kappa_{qk,g}$ | 0.1079 | IMPOSED (cost share CFC/(COE+CFC)) | au_pac.mod |
| non-market gap AR | $\rho_{nmk}$ | 0.2134 | ESTIMATED | au_pac.mod |
| non-market demand→norm EC speed | $\theta_{dem,nmk}$ | 0.05 | CALIBRATED (= market $\theta_{dem}$) | au_pac.mod |
| govt own-production loading | $\theta_{g,nmk}$ | 0.6292 | DERIVED ($w_{nm,g}\,w_{gc}/w^{QN}_{nmk}$) | au_pac.mod |
| G → non-market routing share | $w_{nm,g}$ | 0.5817 | CALIBRATED (I-O VA content of G) | au_pac.mod |

### 4.7 Signature dynamics: commodity transmission and long-run neutrality

**The commodity-transmission diagnosis.** The industry split was driven by a sign-level defect
in the single-sector treatment: under the pre-audit specification a +10% commodity boom
*contracted* GDP, while consumption, investment, employment and inflation all rose — internally
incoherent and the wrong sign for a commodity exporter. With mining VA reaching GDP through the
supply side only, the commodity IRF is now coherent. In the production VAR a **10% commodity
boom** gives a slow capacity-export cycle: the output gap builds only gradually and modestly,
peaking at **+0.234% @Q38** (near-flat over the first two years — demand lags the slow supply
ramp), with real GDP climbing to **+0.602% @Q42** (10% commodity impulse); the boom is inflationary on impact
($\pi_{au}$ +0.140 %/q @Q1, $\pi^Q$ **+1.449 ann.pp @Q1** [GT?] through the estimated bulk-EPI
pass-through) with the AUD appreciating sharply (**$s^{gap}$ −4.115% @Q13**); mining capex jumps
($\Delta\ln i^B$ +0.689 @Q2) [GT?]. Housing barely moves ($ph^{gap}$ **−0.253% @Q10** for the 10% commodity impulse, the small
ToT→property-income→consumption Option-A channel).

The honest finding is that **Australian commodity → domestic-demand transmission is genuinely
weak**, and three load-bearing AU facts deliver it: (i) the household terms-of-trade income
channel is small (the dividend response to commodities is weak/insignificant in ABS data,
$\phi_{fo}=0.70$ foreign-ownership mute); (ii) mining is rate-insensitive and import-heavy with
~80% foreign ownership, so the windfall leaks abroad rather than financing domestic capex; and
(iii) the fiscal windfall is real (the CIT gap responds at +0.24, t=3.8) but not recycled to
spending — it accumulates as debt reduction. The peak gap response is of the same order as
representative-agent AU DSGEs report, but arrives much later and through capacity rather than
demand. This muted-but-correct-sign result is the single place where AUSPAC diverges from
published AU DSGEs, and the divergence is a feature of Australian commodity transmission, not a
modelling error.

**peer AU models lever comparison.** Three peer AU models commodity levers were tested on AU data:
L1 rate-sensitive mining investment (PEER-B's Tobin's-q on a real long rate) — **rejected**
($\sigma_{ibm}=0$, long-rate t=−0.76); L2 resource-export relative-price / RER elasticity
(PEER-B's CET export supply) — **not warranted** (AU resource volumes are price-taker /
capacity-bound); L3 decreasing returns to mining capital — **adopted, the PEER-A way**
($\kappa^{QK}_m=0.51<1$ plus the labour-supply/efficiency leg, rather than PEER-B's explicit
fixed factor). The peer AU models structural commodity levers are largely not supported on AU
data, so the modest commodity IRF is the honest, data-grounded magnitude.

**Other supply-shock signatures.** A 1pp foreign-demand shock is mildly expansionary:
$\hat y^{au}$ **+0.036% @Q4**, $s^{gap}$ **−0.512% @Q17** (AUD depreciates), with $\ln Q$ **+0.082%
@Q46** (1pp foreign-demand impulse). A 1pp government-spending shock gives $\hat y^{au}$ **+0.394% @Q4** (the supply-side
own-production route, not a large demand multiplier). A non-market potential shock raises
$\hat y^{au}$ and $\ln Q$ by $\approx$+0.13% (1 s.d.) [GT?], and a +1 s.d. permanent
labour-augmenting shock raises $\ln Q$ permanently by **+0.99%** (Harrod-neutral 1:1).

**Long-run neutrality.** The block is long-run neutral. The hysteresis switch
$\lambda_{hyst}=0$ is the only channel by which a transitory real-wage gap could leak into
trend, via the trend-employment law

$$\Delta\ln\bar N^*_t = \Delta\ln\overline{pop}_t + \Delta\text{emprate}_t + \Delta\ln lfp^*_t + share^n_{nmk}\,nmk\_trend_t - \lambda_{hyst}\,\sigma_{ces}\,rw^{gap}_t; \tag{4.28}$$

with $\lambda_{hyst}=0$ that last term is dead. (It also gates two reporting-only
investment-trend bars, both inert at 0.) Trend (supply) employment growth is therefore
labour-supply *headcount* growth — population × participation × $(1-u^*)$ (the extensive margins;
trend hours, being intensive, are absent) plus the care-economy trend-headcount leg
$share^n_{nmk}\,nmk\_trend$ — with no $\Delta\hat y$ and no TFP inversion. This is the clean
replacement for the old output-inverted form $\Delta\ln N^* = \Delta\hat y -
\Delta\mathrm{TFP}/(1-\alpha) + \Delta\mathrm{pop}$. Verified: in the VAR regime $\ln Q^{N,cyc}$
runs −0.09% @Q40 → $\approx$0% @Q1000, the monetary gap reverts to $\approx$0 in all three regimes,
and a permanent TFP, population or NAIRU shock feeds trend employment only through the
labour-supply margins (not through output). The mandate ("DO NOT restore" the hysteresis term) is
recorded with the parameter; the model is built to be money-neutral and supply-driven in the long
run.
