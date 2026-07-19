## 2. The model at a glance

This chapter orients the reader before the block-by-block detail of the chapters that
follow. It sets out five organising ideas: the **gap / de-drift architecture** that makes
AU-PAC a pure deviation system; the **five-way gross-value-added (GVA) partition** of supply
and the **gap-as-residual** closure that ties the production and expenditure sides together;
the **three expectation regimes** (VAR, HYBRID, full-MCE) and when each is used; the model's
**dimensions and stability status**; and the two capabilities the operational model now adds
on top of the core — a **labour-market vacancy / Beveridge layer** and an **optimal-control
forecast mode**. It closes with one table summarising the headline impulse responses and the
key estimated elasticities, each of which is developed and disclosed in its own chapter.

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
accelerator, the labour-market vacancy layer) is a stationary deviation pinned to zero at
steady state and so vanishes on the BGP. **Money-neutrality** is enforced by the hysteresis
switch $\lambda_{hyst}=0$ (set off and mandated not to be restored): no transitory gap leaks
permanently into trend. The FX-bearing price-level accumulators that carry exchange-rate
pass-through are built as random walks *off* the gap manifold,
$e^{level}_t = e^{level}_{t-1} + \varepsilon^{e,perm}_t + (s^{gap}_t - s^{gap}_{t-1})$, so
under a monetary shock the only contribution is the cumulated stationary RER gap, which —
because $s^{gap}$ mean-reverts at $\rho_s = 0.775$ — nets to zero. Permanence enters *only*
through orthogonal permanent innovations ($\varepsilon^{e,perm}$, $\varepsilon^{tot,perm}$,
$\varepsilon^{pcm,f}$). Verified directly: under a 100 bp tightening, real GDP $\ln Q$ ends at
$-0.011\%$ at $H=200$ and all nominal levels revert.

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
gap. A recursive labour-market vacancy layer (§2.6) and an off-line optimal-control forecast
routine (§2.7) sit alongside this core; neither alters the block couplings by default.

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
| **HYBRID** (REGIME=2) | VAR | model-consistent | 3 | 1.087547 | `check_bk` | financial-forward option |
| **full-MCE** (REGIME=1) | model-consistent | model-consistent | 11 | 2.057690 | `check_bk` | bounded, gate-passing |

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
rule ($\beta_u = 64.4$, fraction-class) and the belief Taylor rule ($\beta_u^{belief}=9.90$,
impact-matched) respond to the **unemployment gap**, not the output gap. Second, the belief
companion forecasts the *gap* targets but **omits the long-run level content the live PAC hosts
error-correct toward** (the $I(1)$ potential-output term in the consumption target, the
wealth/permanent-income legs, and the WACC-spread and term-premium components of the investment
user costs); the hosts still error-correct toward the *full realised* target levels, only the
forecast-of-the-change is blind to that content. Closing this seam would require the ECB
"device-A" construction (the trend held external to the PV sum), which is
Blanchard-Kahn-infeasible to retrofit on the stationary-gap manifold; ECB-MC itself omits the
house-price state from its residential-investment belief, so the simplification is within the
reference family.

### 2.5 Dimensions and stability

The compiled model has **405 endogenous variables**, **92 exogenous shocks**, and **668
parameters**. The previous draft's figures (389 / 90 / 632) are superseded throughout; the
growth since then adds the labour-market vacancy / Beveridge layer (§2.6, six new gap variables
plus a vacancy shock and its calibrated matching parameters), the ECB-MC alignment additions
(the labour-share level anchor $\ln\bar{rw}$ and its EC speed $\lambda_{rw,lvl}=0.055$, the
dynamic-NFA FEER seam, the FX belief state), and the AENA wage-block re-parameterisation. It in
turn built on the earlier industry split, the wealth/income consumption arc, the housing
credit/transaction block, the demand-determined non-market rebuild, the four-margin
labour-supply objects, agriculture, the permanent-FX RER trend, and the native nominal
aggregates. A substantial minority of the declared parameters are declared-but-unused — frozen
belief / h-vector vintages, single-sector legacy objects, and retired COVID dummies — retained
for diagnostic-script and belief-aux consistency and inert at runtime.

The three regimes are gated separately and all pass on Dynare 7.0-arm64 / MATLAB R2026a. The
production VAR has no forward variables, so it is gated not by a Blanchard-Kahn rank count but
by a bounded linearised transition together with an IRF-magnitude bound; the two forward regimes
are gated by Blanchard-Kahn plus the magnitude bound (Table 2.2 above). In every regime
$\max|\text{steady state}| = 0$ (a pure gap model) and $\lambda_{hyst}=0$ (long-run neutral).

### 2.6 The labour-market vacancy / Beveridge layer

The core model treats unemployment as a linear accounting identity — the unemployment gap is
minus the cyclical employment gap plus a discouraged-worker participation term,
$u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$ — with no vacancies, no matching, and no floor.
On the PEER-A author's advice (unmet labour demand needs a proper adjustment margin, and measured
unemployment should not be free to go negative), AU-PAC adds a gated vacancy layer. A
compile-time switch selects one of two variants: `BEVERIDGE=1` is a Diamond–Mortensen–Pissarides
search-and-matching block with free-floating vacancies; **`BEVERIDGE=2` is the PEER-A buffer-stock
form and is the production default**.

The layer is **recursive at its two activation knobs' default of zero**
($\kappa_\theta = b_{fill,n} = 0$): with the knobs off it feeds nothing back into the core, so
the model is **bit-identical to the pre-layer version in every regime** (verified: the three
Blanchard-Kahn gates pass, the monetary IRF is unchanged, and the estimation vintage reproduces
exactly). Until a knob is turned on it adds only diagnostic objects — vacancies, tightness, a
job-finding rate, and a convex measured-unemployment level. In the buffer-stock variant these
are all mean-zero gaps (zero at steady state): the equilibrium vacancy rate moves down the
Beveridge curve with the NAIRU, $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$; vacancies are unmet
labour demand, desired minus filled employment, $v^{gap}=vstar^{gap}+\kappa_{buf}(\hat n -
\widehat{\ln n})+\varepsilon_v$; tightness is $\theta^{gap}=v^{gap}-\hat u$; and a Cobb-Douglas
matching function splits tightness into a job-finding gap $f^{gap}=(1-\xi_{match})\theta^{gap}$
and a vacancy-filling gap $q^{gap}=-\xi_{match}\theta^{gap}$. A separate report-only variable
carries the *convex* measured unemployment level, floored at zero, so that a boom compresses $u$
toward its frictional floor rather than through it.

The block is estimated against ABS 6354 job-vacancy data (sourced via the OECD/FRED series
`LMJVTTUVAUQ647S` because the ABS SDMX endpoint was unreachable) together with ABS 6202
unemployment and employment, on HP(1600)-detrended data over 1993Q1–2023Q4 (the 2008–09 survey
suspension dropped and COVID dummied): the Beveridge slope is $b_{ev,slope}=0.188$
(se 0.009) and the buffer scale is $\kappa_{buf}=4.13$ ($t=3.3$). The matching elasticity
$\xi_{match}=0.50$ is calibrated (Petrongolo–Pissarides; hires-flow data are unavailable). The
two feedback knobs are calibrated to zero by default. In particular the filling-friction knob
$b_{fill,n}$ is *not* set to its raw reduced-form estimate ($-1.51$): that coefficient is the
procyclicality of hiring with slack, not the structural filling friction, and is not identified
without matching-flow data. A small *positive* value activates the buffer instead (for example
$b_{fill,n}=0.10$ smoothly halves the impact unemployment response to a 100 bp tightening). The
layer is thus scaffolding for occasionally-binding, state-dependent labour-market behaviour;
turning a knob on is a deliberate, disclosed departure from the recursive default.

### 2.7 An optimal-control forecast mode

Alongside the three simulation regimes, the operational forecast harness offers an
**optimal-control policy mode** (`forecast_optcontrol.m`, forecast mode 3): rather than replaying
an estimated Taylor rule or an imposed rate path, it solves for the loss-minimising cash-rate
path from the current jump-off state — the FRB/US- and RBA-style "optimal control" projection.
The objective is a finite-horizon linear-quadratic loss over the projection,

$$L=\sum_{h=1}^{H}\beta^{h-1}\!\left[w_\pi\,(\pi^{gap}_h)^2 + w_y\,(act^{gap}_h)^2 + w_{\Delta i}\,(\Delta i_h)^2 + w_i\,(i^{gap}_h)^2\right],\tag{2.4}$$

with all terms in annualised percentage points; the FRB/US baseline weights are
$w_\pi=w_y=w_{\Delta i}=1$, $w_i=0$, the activity target is the **unemployment gap** by default
(the output gap is an option), and $\beta=0.99$. Each target is affine in the control $e$ (the
deviation of the policy shock from the estimated rule), $target = base + A\,e$, so the loss is a
convex quadratic in $e$ with interior optimum $e^*=-Q^{-1}c$ in closed form. Two inequality
constraints can be imposed and are solved jointly in a single bound-constrained quadratic
program: an **effective lower bound** on the cash rate (a bound on the *instrument*, always
feasible, binding in busts) and an **unemployment floor** (a bound on an *outcome* that policy
moves only with a lag, so it is enforced over a medium-term window and binds in booms — the
mirror image of the ELB). Both are off by default, in which case the path is bit-identical to
the unconstrained optimum. The mode inherits the three-regime toggle: under the backward VAR the
policy multipliers are a causal Toeplitz of the cash-rate IRF, while under the forward regimes
they are a dense anticipated-shock matrix from the exact stacked-time (Fair–Taylor / LBJ) solve
— i.e. the announced path is a credible commitment (forward guidance). This mode is a forecast
and policy-analysis tool layered on the estimated model, not a change to the model's equations.

### 2.8 Headline responses and key elasticities

Table 2.3 collects the model's signature impulse responses, all from the production VAR regime
at the doctrine-honest shock scales (a 100 bp policy or term-premium shock is $0.25/\sigma$;
non-monetary shocks are quoted at policy size). Each is developed in the relevant block chapter;
they are reported here only to orient the reader to magnitudes and signs. The 100 bp monetary
tightening is the headline transmission case: on a $0.25/\sigma$ policy-shock impulse the output
gap $\hat y^{au}$ troughs at **$-0.339\%$** (Q7) and real GDP $\ln Q$ at **$-0.366\%$** (Q8), the
AUD appreciates by $-0.624\%$ (Q6), and CPI eases a modest $-0.058$ %/q — long-run neutral, with
all levels reverting to $\approx 0$. The forward regimes *amplify* the gap trough (HYBRID
$-0.386\%$, full-MCE $-0.378\%$, against VAR $-0.339\%$): it is the financial forward jumpers,
not the real-side PVs, that deepen transmission.

**Table 2.3: Headline impulse-response peaks (production VAR)**

| Shock (scale) | $\ln Q$ | $\hat y^{au}$ | $s^{gap}$ (AUD) | Prices | Other |
|---|---|---|---|---|---|
| 100 bp tightening (0.25/σ) | $-0.366\%$ @Q8 | $-0.339\%$ @Q7 | $-0.624\%$ @Q6 (appreciates) | $\pi_{au}\,-0.058$ %/q; $\pi_w\,-0.106$; $\pi^Q\,-0.079$ | $i_{10y}\,+0.019$; $\Delta\ln c\,-0.188$; $\Delta\ln i^B\,-0.260$ |
| 1 pp foreign demand (0.90) | $+0.076\%$ @Q45 | $+0.042\%$ @Q4 | $-0.531\%$ @Q17 (appreciates) | $\pi_{au}\,-0.006$; $\pi^Q\,+0.059$ | $\Delta\ln i^B\,+0.031$ |
| 10% commodity boom (1.54) | $+0.552\%$ @Q42 | $+0.203\%$ @Q36 | $-4.146\%$ @Q13 (appreciates) | $\pi^Q\,+1.409$; $\pi_{au}\,+0.112$ | $\Delta\ln i^B\,+0.664$; $\Delta\ln c\,+0.024$ |
| 1 pp govt spending (3.33) | $+0.396\%$ @Q4 | $+0.394\%$ @Q4 | $-0.193\%$ @Q13 | $\pi_{au}\,+0.010$; $\pi^Q\,+0.013$ | demand-determined non-market |
| 1 pp cost-push (1.43) | $+0.045\%$ @Q2 | $+0.058\%$ @Q7 | $+2.279\%$ @Q2 (depreciates) | $\pi_{au}\,+0.624$; $\pi_c\,+0.853$; $\pi^Q\,+0.790$ | $\Delta\ln i^B\,-1.586$ |
| 100 bp term premium (5.00) | $-0.322\%$ @Q9 | $-0.252\%$ @Q7 | $-1.546\%$ @Q6 (appreciates) | $\pi_{au}\,-0.065$; $\pi^Q\,-0.094$ | $i_{10y}\,+0.250$ (1-for-1) |

Three scale features relative to the old paper are visible in Table 2.3. First, the 100 bp
monetary gap trough is **deeper** than the old paper's $-0.329\%$ (now $-0.339\%$) — the
consequence of the consumption restructure, the un-muting of the wage-Phillips slope, and the
re-pinned FX block. Second, the **government-spending multiplier is much smaller**: it was
$+1.49\%$ in the old paper and is now $+0.396\%$ (Q4), because non-market output is demand-
determined tax-financed own-production, so public spending is a supply-side provision rather than
a large demand multiplier. Third, the **commodity boom is now unambiguously expansionary for the
gap**: $\ln Q$ climbs to $+0.552\%$ by Q42 while the output gap peaks *positive* at $+0.203\%$
(Q36) with only a marginal early dip, and the AUD appreciates sharply ($-4.146\%$) — a slow
capacity-export cycle.

Permanent (long-run) coherence is the supply-side counterpart of these cyclical signatures. A
permanent $+1\%$ population shock raises GDP by $+0.998\%$ (per-capita $\approx 0$, a 1:1
response); a $-1$ pp NAIRU raises GDP $+1.05\%$ through effective labour supply; $+1\%$ trend
hours and $+1\%$ trend participation each give $+0.998\%$ (both essentially 1:1); and the supply
block is built so that a uniform productivity increase raises GDP one-for-one in the long run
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
| $\sigma_{nm}$ | 0.5366 | Non-mining CES substitution elasticity ($t=12.9$) | E |
| $\sigma_{ces}$ | 0.5178 | Aggregate CES elasticity (trend-emp leg) | E |
| $\alpha_{nm}$ | 0.35 | Non-mining CES capital share | C |
| $\lambda_w$ | 0.356 | Wage own-lag persistence (AENA per-employee) | E |
| $\gamma_w$ | 0 | CPI-indexation weight (AENA: insignificant $\to$ 0; anchored to $\bar\pi$ in LR) | E |
| $\kappa_w$ | 351.7 | Wage-Phillips slack slope on $pv_{u\,gap}$, fraction-class (effective $\approx 0.644$ %/q per 1 pp u-gap) | E |
| $a_{c,yh}$ | 0.419 | Consumption permanent-income elasticity (ECB unit-elast) | I |
| $\kappa_{inc}$ | 1.0 | Unit MPC out of permanent-income PV | I |
| $\beta_u$ | 64.4 | Live Taylor response to unemployment gap, fraction-class (= 0.644 %/q per pp; belief 9.90 impact-matched) | C |
| $a_{1,i}$ | 0.85 | Belief policy-rate AR(1) persistence (Fix-C) | C |
| $\alpha_{s,uip}$ | 0.0185 | UIP / rate-differential FX strength (Fix-C) | C |
| $\rho_s$ | 0.775 | RER-gap persistence (delivers money-neutrality) | E |
| $b_{3,x}$ | $+0.10$ | Short-run export–FX elasticity (sign corrected) | I |
| $\lambda_{pcom}$ | 0.10 | Commodity level error-correction speed | C |
| $\theta_{rer,com}$ | 0.107 | Dutch-disease RER trend loading | C |
| $\lambda_{rw,lvl}$ | 0.055 | Labour-share (real-wage level) error-correction speed | E |
| $\kappa_{qk}^m$ | 0.51 | Mining capacity elasticity to reproducible capital | C |
| $\kappa_{qh}$ | 0.95 | Dwellings VA elasticity to dwelling capital (production-of-rent) | C |
| $\kappa_{debt}$ | 0.30 | Housing net-equity debt weight | C |
| $\lambda_{kacc}$ | 0.05 | Tobin-Q capital-stock accelerator | C |
| $b_{ev,slope}$ | 0.188 | Beveridge slope (equilibrium $v^*$ vs NAIRU); layer default recursive | E |
| $\kappa_{buf}$ | 4.13 | Vacancy buffer scale (unmet labour demand); layer default recursive | E |
| $\xi_{match}$ | 0.50 | Matching-function elasticity (Petrongolo–Pissarides) | C |
| $\lambda_{hyst}$ | 0 | Hysteresis switch (off; long-run neutrality) | I |

The honesty register of the chapters that follow is set here: estimated speeds and short-run
slopes dominate the behavioural dynamics, theory targets are imposed where the data identify
them, and a coefficient is calibrated only where the long ${\sim}55$-year sample cannot
separately identify it — most visibly the long-run cointegrating weights of the deflator system,
where the foreign-price trend leaves the Engle-Granger residual statistics borderline. The two
newest layers keep to this register: the vacancy block is estimated where the vacancy data
identify it and left recursive (its feedback knobs calibrated off, with the mis-identified
filling-friction coefficient flagged and *not* used), and the optimal-control mode is a
policy-analysis tool built on the estimated model rather than a change to it. These limitations
are stated plainly at each point of use.
