## 2. The model at a glance

This chapter orients the reader before the block-by-block detail of the chapters that
follow. It sets out four organising ideas: the **gap / de-drift architecture** that makes
AU-PAC a pure deviation system; the **five-way gross-value-added (GVA) partition** of supply
and the **gap-as-residual** closure that ties the production and expenditure sides together;
the **three expectation regimes** (VAR, HYBRID, full-MCE) and when each is used; and the
model's **dimensions and stability status**. It closes with one table summarising the
headline impulse responses and the key estimated elasticities, each of which is developed
and disclosed in its own chapter.

Throughout, hatted and `_gap`-suffixed variables are deviations that are zero at steady
state; `_bar`/`^N`/`*` objects are trends, anchors, or potentials; $\Delta\ln$ denotes
quarterly log growth; and $\pi$/$i$ symbols are rates already in percent per quarter. Sector
superscripts are $m$ (mining), $nm$ (non-mining market), $nmk$ (non-market public), $dw$
(ownership of dwellings) and $ag$ (agriculture).

### 2.1 A pure gap / de-drift system

AU-PAC is a **pure gap / deviation model**: every endogenous variable is either a stationary
deviation that is zero at steady state, or a trending $I(1)$ level whose *detrended* companion
is zero at steady state. There is no numerical steady-state solve. The
`steady_state_model` writes the steady state in closed form — gaps at zero, nominal anchors
at their pins ($\bar\imath = i_{ss} = 1.0491$ %/q, $\bar\pi_{au} = \pi_{ss}^{au} = 0.625$ %/q
$\approx 2.5\%$ p.a., $\pi_{ss}^{us} = 0.5$), and every growth-rate variable at its
balanced-growth-path (BGP) drift. The master real drift is

$$g_y = g_{prod} + g_{pop} = 0.40 + 0.35 = 0.75 \ \%/\text{q},\tag{2.1}$$

with $g_{prod} = g_{\lambda_N}$ the labour-augmenting (Harrod-neutral) productivity drift and
$g_{pop}$ the population/labour-force drift; all real expenditure aggregates ($\Delta\ln c$,
$\Delta\ln i^B$, $\Delta\ln i^H$, $\Delta\ln x$, $\Delta\ln g$, …) share this drift so the
system sits on a common BGP. The compiled steady state attains
$\max|\text{static residual}| = 4.4\times10^{-16}$.

Two structural neutralities follow from this construction and are proved by reversion rather
than by a separate restriction. **Growth-neutrality** holds because every error-correction
(PAC) block satisfies $b_0 + \sum_k \text{AR}_k + \omega + \text{GN} = 1$, so a permanent
shift in trend growth raises the corresponding level one-for-one with no residual drift; every
gap regressor added since the previous draft (the wealth/income arc, ownership-transfer-cost
and stamp-duty channels, the NAIRU/participation/hours labour-supply margins, the capital
accelerator) is a stationary deviation pinned to zero at steady state and so vanishes on the
BGP. **Money-neutrality** is enforced by the hysteresis switch $\lambda_{hyst}=0$ (set off and
mandated not to be restored): no transitory gap leaks permanently into trend. The
FX-bearing price-level accumulators that carry exchange-rate pass-through are built as random
walks *off* the gap manifold,
$e^{level}_t = e^{level}_{t-1} + \varepsilon^{e,perm}_t + (s^{gap}_t - s^{gap}_{t-1})$, so
under a monetary shock the only contribution is the cumulated stationary RER gap, which —
because $s^{gap}$ mean-reverts at $\rho_s = 0.775$ — nets to zero. Permanence enters *only*
through orthogonal permanent innovations ($\varepsilon^{e,perm}$, $\varepsilon^{tot,perm}$,
$\varepsilon^{pcm,f}$). Verified directly: under a 100 bp tightening, real GDP $\ln Q$ ends at
$-0.0145\%$ at $H=200$ and all nominal levels revert.

### 2.2 Five-way supply and the gap-as-residual closure

Australia is a net commodity exporter whose mining sector is structurally unlike the rest of
the economy — roughly 80% foreign-owned, import-heavy in its capital build-out,
near-insensitive to domestic interest rates, and a price-taker on a world commodity market.
Treating it as just another CES branch produced first-order sign errors in exactly the
commodity and terms-of-trade scenarios the model exists to run. AU-PAC therefore disaggregates
the single-sector FR-BDF production block into a **five-way GVA partition** whose chain-volume
shares sum to unity (Table 2.1). Only the non-mining-market branch carries the full FR-BDF CES
+ factor-FOC + PAC engine; the other four are thinner supply or statistical-trend blocks.

**Table 2.1: The five-way GVA partition**

| Branch | Share $w^{QN}$ | Treatment |
|---|---|---|
| Mining ($m$) | 0.1180 | Supply-determined capacity core; no PAC, rate-insensitive; world-price taker |
| Non-mining market, ex-agriculture ($nm$) | 0.5830 | Full FR-BDF nonlinear CES + factor FOCs + PAC; the cyclical workhorse |
| Non-market public services ($nmk$) | 0.1849 | **Demand-determined** own-production (PEER-A HUC route) |
| Ownership of dwellings ($dw$) | 0.0928 | Production-of-rent quasi-industry ($\kappa_{qh}\approx0.95$) |
| Agriculture ($ag$) | 0.0213 | Carved from $nm$; weather/world-price driven, acyclical |

The shares ($\Sigma = 1.0000$) are calibrated from an I-O bridge (ABS 5209.0 Input-Output
tables, cross-checked against ABS 5206 chain-volume industry GVA), not estimated; they are
load-bearing for the GDP-P $=$ GDP-E reconciliation. Aggregate potential growth is the
VA-weighted sum of the five sector potential growths,

$$\Delta\ln Q^{*}_t = \sum_{s\in\{m,nm,nmk,dw,ag\}} w^{QN}_s\,\Delta\ln Q^{*,s}_t,\tag{2.2}$$

and with $\Sigma w = 1$ and each sector on the BGP it is exactly $g_y$ in steady state.
Potential is the cumulant $\ln Q^N_t = \ln Q^N_{t-1} + \Delta\ln Q^{*}_t$, and an independent
reconciliation variable re-sums the *level* potentials at the same weights,
$\ln Q^{N,\text{recon}}_t \equiv \sum_s w^{QN}_s \ln Q^N_{s,t}$, which equals $\ln Q^N$ to
machine precision ($\approx 10^{-13}$ across all shocks) — a no-leakage check on the
disaggregation, not a behavioural equation.

The defining closure is the **F2 gap-as-residual flip**. Realised GDP is built *bottom-up*
from sector value-added contributions plus inventories, and the aggregate output gap is then
whatever is left over:

$$\hat y^{au}_t = \ln Q_t - \ln Q^N_t.\tag{2.3}$$

The gap is therefore a *production/demand hybrid residual* that reconciles the bottom-up
production aggregate with the expenditure side, rather than an independent random-walk
accumulator. The cyclical content is dominated by the non-mining-market residual gap
$\hat y^{nm,\text{resid}}$ plus $w^{QN}_m\,q^{m,gap}$, with the small agriculture weather gap
and inventories adding little and the non-market and dwellings branches contributing almost no
cycle. Mining value added reaches GDP through the **supply side only** — via the mining
capacity term $w^{QN}_m\,\ln Q^{N,m}_t$ — so resource exports do not enter the gap law a second
time on the demand side. This residual closure, together with $\lambda_{hyst}=0$, is what makes
$\hat y^{au}$ revert in all three regimes (a transitory gap never becomes trend).

### 2.3 The block diagram

Figure 2.1 sketches the model's blocks and their principal couplings. The supply block
(five-way potential, capital accumulation, employment and the TFP process) and the nominal
block (the FR-BDF two-step error-correction deflator system and the wage Phillips curve) feed
a demand block (consumption, business and household investment, employment) and a trade block,
which close back to the supply gap through the expenditure identity. Expectations enter most
behavioural equations through five present-value (PV) objects and the PAC belief expansions;
the financial block (term structure, exchange rate, lending rates, blended WACC) is the
principal carrier of forward content under the HYBRID and full-MCE regimes. The five live
belief states carry the four cyclical sector gaps — the non-mining gap $\hat y^{nm}$, the
mining utilisation gap $q^{m,gap}$, the non-market gap and the dwellings gap — together with
the policy-rate, inflation, unemployment and US-output gaps, in place of a single aggregate
gap.

*Figure 2.1 (schematic). Model block diagram. Supply and nominal blocks drive demand and trade, which close back to the supply gap through the expenditure identity. Expectations enter throughout via the five present-value objects and the PAC belief expansions; the financial block is the principal forward-content carrier under the HYBRID and full-MCE regimes.*

*Figure 2.1: Model block diagram (schematic). The expectations box is the insulated belief
VAR by default (production); the model-consistent regimes are a compile-time switch (§2.4).*

### 2.4 The three expectation regimes

Expectations are supplied by five PV objects — the permanent-income PV $pv_{yh}$ (consumption
target), the unemployment PV $pv_{u\,gap}$ (wage Phillips slack), the term-structure PV $pv_i$
(the 10-year yield), the forward-UIP PV $pv_{i,uip}$ (the exchange rate), and the real
mortgage-rate PV $pv_{r,lh,gap}$ — together with the PAC belief expansions $h_{pac}$ that feed
the five behavioural PAC blocks. Each PV object can be formed two ways: a **VAR branch** (a
frozen closed-form expansion in lagged states, read off an insulated belief companion) or a
**model-consistent jumper** (a genuine forward-looking recursion). A single compile-time switch
`-DREGIME=N`, with per-object overrides $\mathrm{PVMODE}_*$ derived from it, selects the
configuration, so the *same* model file solves under any of three named regimes (Table 2.2).

**Table 2.2: The three expectation regimes**

| Regime | $pv_{yh}$, $pv_{u\,gap}$ | $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ | $n_{\exp}$ | $\max\lvert\mathrm{eig}\rvert$ | Gate | Status |
|---|---|---|---|---|---|---|
| **VAR** (REGIME=0) | VAR | VAR | 0 (purely backward) | 1.000000 | `check_bk_var` | **production** (ECB-BASE default) |
| **HYBRID** (REGIME=2) | VAR | model-consistent | 3 | 1.086959 | `check_bk` | financial-forward option |
| **full-MCE** (REGIME=1) | model-consistent | model-consistent | 11 | 1.961569 | `check_bk` | bounded, gate-passing |

The **production model is the VAR regime** — the documented ECB-BASE default — in which every
PV object and every PAC block forms expectations from the frozen belief companion and the model
is purely backward. This is a faithfulness choice, not a necessity forced by an unusable
forward route: both forward configurations are now bounded and gate-passing. The earlier
draft's four-regime taxonomy and its "full-MCE is intrinsically catastrophic" framing are
retired; full MCE is bounded after the $s^{gap}$ re-specification (normalised UIP loading) and
the consumption restructure. **HYBRID** makes only the three financial-market PVs forward
jumpers while the real-side income/unemployment PVs and the PAC blocks stay VAR; it passes the
Blanchard-Kahn gate with $n_{\exp} = n_{\text{fwd}} = 3$.

Two features of the belief companion warrant disclosure here. First, it is **one-way coupled
(insulated)**: the live general-equilibrium states never feed the companion's shadow states
$b_*$. This deliberately departs from the FR-BDF/ECB-MC belief–live-consistency convention (in
which the satellite's policy-rate row reproduces the model's own rule) in order to break the
$i^{gap}\!\to\!pv_{i,uip}\!\to\!s^{gap}\!\to\!\text{trade}\!\to\!\hat y\!\to\!\text{Taylor}$
resonance that a fully consistent belief would re-ignite. The belief policy-rate row is a
**monotone AR(1) at $a_{1,i}=0.85$** (the "Fix-C" term-structure repair, replacing the retired
$\lambda_i^{belief}=0.1$ "detune"), with a normalised forward-UIP loading; both the live Taylor
rule ($\beta_u = 64.4$) and the belief Taylor rule ($\beta_u^{belief}=2.73$, impact-matched) respond to the
**unemployment gap**, not the output gap. Second, the belief companion forecasts the *gap*
targets but **omits the long-run level content the live PAC hosts error-correct toward** (the
$I(1)$ potential-output term in the consumption target, the wealth/permanent-income legs, and
the WACC-spread and term-premium components of the investment user costs); the hosts still
error-correct toward the *full realised* target levels, only the forecast-of-the-change is
blind to that content. Closing this seam would require the ECB "device-A" construction (the
trend held external to the PV sum), which is Blanchard-Kahn-infeasible to retrofit on the
stationary-gap manifold; ECB-MC itself omits the house-price state from its residential-
investment belief, so the simplification is within the reference family.

### 2.5 Dimensions and stability

The compiled model has **389 endogenous variables** (343 declared plus 46 Dynare auxiliaries,
13 differences and 33 lags of order $\ge 2$), **90 exogenous shocks** (83 with an explicit
standard error; 7 silent belief-VAR innovation slots), and **632 parameters**. The previous
draft's figures (373 / 80 / 553) are superseded throughout; the growth reflects the industry
split, the wealth/income consumption arc, the housing credit/transaction block, the
demand-determined non-market rebuild, the four-margin labour-supply objects, agriculture, the
permanent-FX RER trend, and the native nominal aggregates. (The parameter count moved 631
$\to$ 632 with the 2026-06-28 `kappa_debt` name-collision fix, which renamed the fiscal
transfer-rule speed to $\kappa_{debt,fiscal}=0.05$; the fiscal block is report-only, so all
headline IRFs are bit-identical.) Of the 632 declared parameters, roughly 115 are
declared-but-unused — frozen belief / h-vector vintages, single-sector legacy objects, and
retired COVID dummies — retained for diagnostic-script and belief-aux consistency and inert at
runtime.

The three regimes are gated separately and all pass on Dynare 7.0-arm64 / MATLAB R2026a. The
production VAR has no forward variables, so it is gated not by a Blanchard-Kahn rank count but
by a bounded linearised transition together with an IRF-magnitude bound; the two forward regimes
are gated by Blanchard-Kahn plus the magnitude bound (Table 2.2 above). In every regime
$\max|\text{steady state}| = 0$ (a pure gap model) and $\lambda_{hyst}=0$ (long-run neutral).

### 2.6 Headline responses and key elasticities

Table 2.3 collects the model's signature impulse responses, all from the production VAR regime
at the doctrine-honest shock scales (a 100 bp policy or term-premium shock is $0.25/\sigma$;
non-monetary shocks are quoted at policy size). Each is developed in the relevant block chapter;
they are reported here only to orient the reader to magnitudes and signs. The 100 bp monetary
tightening is the headline transmission case: the output gap troughs at **$-0.327\%$** (Q6),
real GDP at **$-0.349\%$** (Q7), the AUD in a damped $\pm0.7$--$0.8\%$ cycle, with CPI down a modest
$-0.035$ %/q — long-run neutral, all levels reverting to $\approx 0$. The forward regimes
*amplify* the gap trough (HYBRID $-0.402\%$, full-MCE $-0.387\%$, against VAR $-0.327\%$): the
financial forward jumpers deepen transmission rather than the real-side PVs.

**Table 2.3: Headline impulse-response peaks (production VAR)**

| Shock (scale) | $\ln Q$ | $\hat y^{au}$ | $s^{gap}$ (AUD) | Prices | Other |
|---|---|---|---|---|---|
| 100 bp tightening (0.25/σ) | $-0.349\%$ @Q8 | $-0.327\%$ @Q7 | $\pm0.8\%$ cycle@Q5 | $\pi_{au}\,-0.035$ %/q; $\pi_w\,-0.078$; $\pi^Q\,-0.187$ ann. | $i_{10y}\,-0.039$; $\Delta\ln c\,-0.236$ |
| 1 pp foreign demand (0.90) | $+0.059\%$ @Q40 | $+0.043\%$ @Q4 | $-0.528\%$ (depreciates) | $\pi_{au}\,+0.010$ | $\Delta\ln i^B\,+0.047$ |
| 10% commodity boom (1.54) | $+0.449\%$ @Q40 | $-0.132\%$ @Q8 (early dip) | $-4.131\%$ @Q12 (appreciates) | $\pi^Q\,+1.449$; $\pi_{au}\,+0.140$ | $\Delta\ln i^B\,+0.689$ |
| 1 pp govt spending (3.33) | $+0.397\%$ @Q4 | $+0.395\%$ @Q4 | $-0.112\%$ | $\pi_{au}\,+0.000$ | demand-determined non-market |
| 1 pp cost-push (1.43) | $+0.145\%$ @Q2 | — | $+5.262\%$ (depreciates) | $\pi_{au}\,+0.819$; $\pi_c\,+1.120$; $\pi^Q\,+1.045$ | $\Delta\ln i^B\,-2.391$ |
| 100 bp term premium (5.00) | $-0.254\%$ @Q9 | $-0.195\%$ @Q7 | $-1.315\%$ @Q6 | $\pi_{au}\,+0.029$ | $i_{10y}\,+0.250$ (1-for-1) |

Two scale revisions relative to the old paper are visible in Table 2.3. The 100 bp monetary
trough is **deeper** than the previously reported $-0.329\%$ — the consequence of the
consumption restructure, the un-muting of the wage-Phillips slope, and the re-pinned FX block.
The **government-spending multiplier is much smaller** than the old $+1.49\%$: with non-market
output now demand-determined and tax-financed own-production, public spending is a supply-side
provision rather than a large demand multiplier ($+0.397\%$ @Q4). The commodity boom is a slow
capacity-export cycle: $\ln Q$ climbs to $+0.45\%$ by Q40 while the gap dips negative early
(demand lags supply), and the AUD appreciates sharply ($-4.131\%$).

Permanent (long-run) coherence is the supply-side counterpart of these cyclical signatures. A
permanent $+1\%$ population shock raises GDP by $+0.991\%$ (per-capita $\approx 0$, a 1:1
response); a $-1$ pp NAIRU raises GDP $+1.05\%$ through effective labour supply; $+1\%$ trend
hours gives exactly $+1.00\%$; and a one-standard-deviation TFP shock gives $+1.07\%$
(Harrod-neutral, TFP $\to$ GDP exactly 1:1, $k^*\to 0$). Permanent exchange-rate pass-through
is fast and near-complete at the border but low at the consumer: at $H=200$ a permanent
depreciation passes through at **0.571** to non-energy import prices, **0.805** to energy
imports, **0.688** to export prices, but only **0.143** to consumer prices and **0.025** to
domestic value-added prices — and is real-neutral ($\ln Q$, $s^{gap}$, $\hat y^{au}$ all revert
to $\approx 0$).

Table 2.4 gathers the key behavioural elasticities and speeds quoted across the model, each
with its estimated / imposed / calibrated status; the full estimation tables live inside the
relevant chapters.

**Table 2.4: Key parameters at a glance (status: E estimated, I imposed-theory, C calibrated)**

| Parameter | Value | Role | Status |
|---|---|---|---|
| $\sigma_{nm}$ | 0.545 | Non-mining CES substitution elasticity ($t=12.9$) | E |
| $\sigma_{ces}$ | 0.5366 | Aggregate CES elasticity (trend-emp leg) | E |
| $\alpha_{nm}$ | 0.35 | Non-mining CES capital share | C |
| $\kappa_w$ | 34.32 | Wage-Phillips slack slope (on $pv_{u\,gap}$; OLS slope x100, units-correct) | E |
| $a_{c,yh}$ | 0.419 | Consumption permanent-income elasticity (ECB unit-elast) | I |
| $\kappa_{inc}$ | 1.0 | Unit MPC out of permanent-income PV | I |
| $\beta_u$ | 64.4 | Live Taylor response to unemployment gap, fraction-class (= 0.644 %/q per pp; belief 2.73 impact-matched) | C |
| $a_{1,i}$ | 0.85 | Belief policy-rate AR(1) persistence (Fix-C) | C |
| $\alpha_{s,uip}$ | 0.0185 | UIP / rate-differential FX strength (Fix-C) | C |
| $\rho_s$ | 0.775 | RER-gap persistence (delivers money-neutrality) | E |
| $b_{3,x}$ | $+0.10$ | Short-run export–FX elasticity (sign corrected) | I |
| $\lambda_{pcom}$ | 0.10 | Commodity level error-correction speed | C |
| $\theta_{rer,com}$ | 0.107 | Dutch-disease RER trend loading | C |
| $\kappa_{qk}^m$ | 0.51 | Mining capacity elasticity to reproducible capital | C |
| $\kappa_{qh}$ | 0.95 | Dwellings VA elasticity to dwelling capital (production-of-rent) | C |
| $\kappa_{debt}$ | 0.30 | Housing net-equity debt weight | C |
| $\lambda_{kacc}$ | 0.05 | Tobin-Q capital-stock accelerator | C |
| $\lambda_{hyst}$ | 0 | Hysteresis switch (off; long-run neutrality) | I |

The honesty register of the chapters that follow is set here: estimated speeds and short-run
slopes dominate the behavioural dynamics, theory targets are imposed where the data identify
them, and a coefficient is calibrated only where the long ${\sim}55$-year sample cannot
separately identify it — most visibly the long-run cointegrating weights of the deflator system,
where the foreign-price trend leaves the Engle-Granger residual statistics borderline. These
limitations are stated plainly at each point of use.
