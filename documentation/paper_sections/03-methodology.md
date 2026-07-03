## 3. Expectations, PAC, and estimation methodology

This chapter sets out the machinery that the rest of the paper relies on: how agents
form expectations, how those expectations enter the behavioural equations through the
Polynomial-Adjustment-Cost (PAC) framework, and how the model is estimated. AU-PAC is a
direct port of the FR-BDF tradition (Lemoine et al. 2019; Dubois et al. 2026, the wp1044
update), with the production-regime expectation design mirroring ECB-BASE. The three
components are tightly linked, so we treat them together: §3.1 describes the insulated
belief VAR; §3.2 the five present-value (PV) objects and the present-value/$\chi$ discount
operator; §3.3 the three expectation regimes and the dual policy-rate persistence; §3.4 the
PAC microfoundation and the $+1$ coefficient restriction; §3.5 the estimation philosophy,
the two-class units doctrine, and the data-sourcing rule.

### 3.1 The insulated belief VAR (production regime)

Behavioural decisions in AU-PAC — consumption, the two investment blocks, employment, the
value-added price, the wage Phillips curve, the exchange rate and the long-rate term
structure — all depend on **forward-looking present values** of macro gaps. In the
production model those expectations are supplied by a small **belief VAR**: a structural
Expectation-SATellite (E-SAT) in the FR-BDF tradition, but with a deliberate AU departure.

The companion is **insulated**. Its forecasting states are a self-contained set of shadow
gaps $b_*$ (prefix `b_`) that evolve under their own laws of motion and are read by the
expectation objects *instead of* the live general-equilibrium gaps. The live GE never feeds
the companion — the coupling is **one-way**. This insulation is the single most important
design choice in the block, and it is a considered departure from the FR-BDF/ECB-MC
belief–live-consistency convention (in which the satellite's policy-rate row reproduces the
model's own rule). The reason is stability: a fully consistent belief re-ignites the
$i^{gap}\!\to\!pv_{i,uip}\!\to\!s^{gap}\!\to\!\text{trade}\to\hat y\to\text{Taylor}\to
i^{gap}$ resonance that blows up the un-insulated pure VAR. Reading the PVs off insulated
shadow states breaks that loop while leaving the agents' forecasts internally coherent (the
frozen PAC $h$-vectors, the $b_*$ laws and the companion are all minted from the same
vintage).

The companion carries ten shadow states (REGIME=0): the four cyclical **sector** gaps —
non-mining-market $b^{\hat y,nm}$, mining utilisation $b^{q,m}$, non-market (public)
$b^{\hat y,nmk}$, dwellings $b^{\hat y,dw}$ — plus the policy-rate gap $b^{i}$ (and its
inert second-lag slot $b^{i,lag}$), the AU inflation gap $b^{\pi}$, the unemployment gap
$b^{u}$, the US output gap $b^{\hat y,us}$, and — since the 2026-07-03 E4 extension — the
fiscal-demand gap $b^{g}$ (driven by the *shared* live fiscal shock $\varepsilon_g$, so fiscal
news updates beliefs). The five-way value-added partition is
completed by agriculture, which is near-acyclical and enters the *realised* GDP identity
directly rather than carrying its own belief state. The aggregate output gap re-enters as a
non-companion linear-combination alias,

$$\hat y^{au}_t = w^{m}_{qn}\,b^{q,m}_t + w^{nm}_{qn}\,b^{\hat y,nm}_t
   + w^{nmk}_{qn}\,b^{\hat y,nmk}_t + w^{dw}_{qn}\,b^{\hat y,dw}_t,
\tag{3.1}$$

with GVA weights $w^{m}_{qn}=0.118$, $w^{nm}_{qn}=0.583$, $w^{nmk}_{qn}=0.185$,
$w^{dw}_{qn}=0.093$ (the carved agriculture share $w^{ag}_{qn}=0.021$ closing the identity).
This combination-alias lets the aggregate gap appear contemporaneously on the right-hand
side of host PAC equations without becoming a companion-matrix self-reference. The policy,
Phillips and Okun belief rows load on the *lagged combination*, so monetary feedback is
preserved at the aggregate level, while the non-mining factor-demand and VA-price targets
load on the **non-mining gap** $b^{\hat y,nm}$ alone, because those blocks drive non-mining
sector levels.

The shadow laws of motion are, in compact form,

$$b^{\hat y,nm}_t = \lambda_q\,b^{\hat y,nm}_{t-1}
   - \sigma_q\big(b^{i}_{t-1}-b^{\pi}_{t-1}\big) + \delta\,b^{\hat y,us}_{t-1}
   + \phi^{bel}_g\,b^{g}_{t-1} + \varepsilon^q_t,
\qquad b^{g}_t = \rho^{bel}_g\,b^{g}_{t-1} + \varepsilon^g_t,
\tag{3.2}$$

$$b^{q,m}_t = \rho_{qm}\,b^{q,m}_{t-1} + \psi_{qm}\,\Delta\ln p^{com}_{t-1}
   + \psi^{wd}_{qm}\,b^{\hat y,us}_{t-1} + \varepsilon^{q,m}_t,
\tag{3.3}$$

$$b^{i}_t = a_{1,i}\,b^{i}_{t-1} + a_{2,i}\,b^{i,lag}_{t-1}
   + \alpha_i^{bel}\,b^{\pi}_{t-1} - \beta^{bel}_u\,b^{u}_{t} + \varepsilon^i_t,
\tag{3.4}$$

with the non-market and dwellings legs near-acyclical AR(1)s ($\rho_{nmk}=0.213$,
$\rho_{dw}=0.945$), the belief Phillips a frozen-vintage reduced form on the GVA-weighted
gap combination, and a belief Okun row mapping that combination into $b^{u}$
($\rho_{u}=0.912$, Okun slope $-0.114$, contemporaneous). Equation (3.2) is the old E-SAT IS curve: the
non-mining gap is rate-sensitive. Equation (3.3) makes the mining gap a near-acyclical real
AR with **no** direct commodity-price response ($\psi_{qm}=0$, the supply-constrained AU
finding) driven only by a world-demand leg ($\psi^{wd}_{qm}=0.199$ on the US gap). Note that
the live commodity *price* trend and cycle enter mining investment through a separate
forward-PAC block (Chapter on the supply side); the belief mining gap captures only quantity
utilisation.

Two features of the policy row (3.4) carry the recent re-design and are central to the
stability story. First, the belief rate is now a **monotone AR(1) at $a_{1,i}=0.85$**
(the "Fix-C" calibration), with the second-lag slot switched off ($a_{2,i}=0$). The earlier
draft's aggressive "$\lambda_i^{belief}=0.1$ detune" is **retired**; the legacy parameter
remains declared but unused. The point of Fix-C is that the long rate $i^{10y}$ is the
present value of expected short rates, and a belief rate that reverses (an AR(2) with
$a_{2,i}\neq0$) kills the long rate. A peer-consistent monotone AR at $\rho<1$ preserves a
working term structure while still being detuned below the live RBA persistence
($\lambda_i=0.9576$). Second, the belief Taylor rule responds to the **unemployment gap**
($-\beta^{bel}_u\,b^{u}_t$, with $\beta^{bel}_u=9.90$ on the contemporaneous state — the estimated,
LR-matched response, stable under the triangular $A_0$), matching MARTIN practice,
not the output gap of earlier drafts; the legacy output-gap coefficient $\beta_i^{belief}$ is
retired-but-declared. The same swap holds for the live policy rule ($\beta_u=64.4$).

The remaining companion rows complete the E-SAT system. The belief Phillips curve is an
estimated (NIW-SUR) reduced form on the GVA-weighted gap combination plus lagged realised-inflation
reads (the three "live-read" seams of Table 3.1b),

$$b^{\pi}_t = \lambda^{bel}_{\pi}\,b^{\pi}_{t-1} + \kappa^{bel}_{\pi}\,\hat y^{au,b}_{t-1}
   + \alpha^{bel}_{pc}\big(\pi Q_{t-1}-\bar\pi^{au}_{t-1}\big)
   + \beta^{bel}_{pc,m}\big(\pi^m_{t-1}-\bar\pi^{au}_{t-1}\big)
   + \gamma^{bel}_{oil}\,\Delta\ln p^{com}_{t-1} + \varepsilon^{\pi}_t,
\tag{3.5}$$

the belief Okun row maps the same combination into the unemployment state,

$$b^{u}_t = \rho_u\,b^{u}_{t-1} + \kappa_{okun}\,\hat y^{au,b}_{t},
\tag{3.6}$$

and the non-market, dwellings and US legs close the system,

$$b^{\hat y,nmk}_t = \rho_{nmk}\,b^{\hat y,nmk}_{t-1} + \beta_{nmk,xed}\,b^{\hat y,us}_{t-1}
   + \beta_{nmk,c}\,b^{\hat y,nm}_{t-1}, \qquad
  b^{\hat y,dw}_t = \rho_{dw}\,b^{\hat y,dw}_{t-1} + \varepsilon^{q,dw}_t, \qquad
  b^{\hat y,us}_t = \lambda_{q,us}\,b^{\hat y,us}_{t-1} + \varepsilon^{q,us}_t.
\tag{3.7}$$

**Table 3.1c: E-SAT companion coefficients (production vintage)**

| Row | Parameter | Value | Status / note |
|---|---|---|---|
| IS (3.2) | $\lambda_q$ | 0.6769 | ESTIMATED (NIW-SUR posterior, 2026-07-03, E4-joint run) |
| | $\sigma_q$ | 0.0042 | CALIBRATED live-consistent (100bp $\to$ belief gap $-0.33\%$ LR = live economy; the single-equation slope is unidentified -- gap-on-rate simultaneity, the $b^c_2$ doctrine) |
| | $\delta$ (US spillover) | 0.0033 | ESTIMATED (system posterior collapses the direct leg) |
| | $\phi^{bel}_g$ (fiscal spillover) | 0.0284 | ESTIMATED (E4; prior 0.084 from the I-O market share) |
| Fiscal (3.2) | $\rho^{bel}_g$ | 0.8823 | ESTIMATED (E4 state, shared $\varepsilon_g$) |
| Mining (3.3) | $\rho_{qm}$ | 0.6352 | estimated |
| | $\psi_{qm}$ | 0 | supply-constrained AU finding (no direct price leg) |
| | $\psi^{wd}_{qm}$ | 0.1987 | estimated ($t=2.21$, world-demand leg) |
| Policy (3.4) | $a_{1,i}$ | 0.85 | calibrated (Fix-C monotone AR) |
| | $a_{2,i}$ | 0 | retired reversal slot |
| | $\alpha_i^{bel}$ | 0.0441 | ESTIMATED (own parameter; the live $\alpha_i=0.3001$ no longer double-serves the belief row) |
| | $\beta^{bel}_u$ | 9.90 | ESTIMATED, on the CONTEMPORANEOUS $b^u$: $\approx$ the LR-matched live response, STABLE under the triangular $A_0$ (the old lag-1 feedback exploded above 2.73) |
| Phillips (3.5) | $\lambda^{bel}_{\pi}$ | 0.2531 | ESTIMATED (NIW-SUR posterior) |
| | $\kappa^{bel}_{\pi}$ | $+5.12$ | ESTIMATED (percent-native $+0.051$, posterior sd 0.010, sign-truncated $\ge 0$): the wrong-signed frozen $-0.0336$ is RETIRED -- belief inflation rises with the belief gap |
| | $\alpha^{bel}_{pc}$ / $\beta^{bel}_{pc,m}$ / $\gamma^{bel}_{oil}$ | 0.0010 / $-0.0003$ / 0.0239 | ESTIMATED (the wrong-signed import read is gone; live $\gamma_{oil}=0$ unchanged) |
| Okun (3.6) | $\rho_u$ / $\kappa_{okun}$ | 0.9123 / $-0.1143$ | ESTIMATED (slope now on the CONTEMPORANEOUS combination) |
| Closers (3.7) | $\rho_{nmk}$, $\beta_{nmk,xed}$, $\beta_{nmk,c}$ | 0.2134, 0.08, 0.12 | demand-driven belief (2026-06-24 sync) |
| | $\rho_{dw}$ / $\lambda_{q,us}$ | 0.945 / 0.8057 | estimated |
| Shock stds | $\sigma(\varepsilon^q)$, $\sigma(\varepsilon^i)$, $\sigma(\varepsilon^{\pi})$, $\sigma(\varepsilon^{q,us})$, $\sigma(\varepsilon^{q,m})$, $\sigma(\varepsilon^{q,dw})$ | 0.0054, 0.11, 0.49, 0.0111, 0.0180, 0.0024 | equation OLS residuals (fraction / percent per the two-class doctrine) |

**Companion impulse responses.** Because the companion is a self-contained VAR(1), its own IRFs can
be read directly off the transition matrix ($\max|\text{eig}(\Phi)|=0.985$; `dynare/aux/diag_esat_irf.m`):

**Table 3.1d: standalone E-SAT impulse responses (estimated vintage, 2026-07-03)**

| Impulse | Belief state | Peak | @Q | Q8 | Q20 |
|---|---|---|---|---|---|
| $\varepsilon^i$ +100bp | $b^{\hat y,nm}$ | $-0.19\%$ | 5 | $-0.15\%$ | $+0.02\%$ |
| | $b^{u}$ | $+0.07$pp | 11 | $+0.07$pp | $+0.04$pp |
| | $b^{\pi}$ | $-0.008$ %/q | 6 | $-0.008$ | — |
| $\varepsilon^q$ +1% gap | $b^{i}$ | $+0.051$ %/q | 11 | $+0.047$ | $+0.025$ |
| | $b^{u}$ | $-0.11$pp | 6 | $-0.10$pp | $-0.01$pp |
| | $b^{\pi}$ | $+0.031$ %/q | 2 | $+0.005$ | $-0.002$ |

Two properties are worth stating. First, the belief economy now **transmits like the live economy**:
a 100bp belief-rate shock moves the belief gap $-0.19\%$ at peak (live GE: $\approx-0.33\%$ trough),
belief inflation falls, and belief unemployment rises — the estimated companion has replaced both
pathologies of the frozen vintage (the $\sim$10$\times$ over-sensitive IS and the wrong-signed
Phillips slope), and the three expectation regimes' nominal monetary responses now nearly coincide
($\pi_{au}$ $-0.046/-0.044/-0.043$ %/q for VAR/HYBRID/MCE). Second, the policy row's strong
unemployment response ($\beta^{bel}_u$ at the live rule's long-run strength) is admissible only
because the Okun and policy rows are **contemporaneous** (triangular $A_0$, estimated as a recursive
system with unit Jacobian): under the old one-quarter-lag feedback the same loading is an explosive
oscillator. The wage-Phillips consumer is re-scaled against this vintage
($\kappa_w = 34.32/0.1298 = 264.4$, the slope-on-PV restatement under the estimated companion).
A documented **seam** of the insulated companion is worth stating plainly: it forecasts the
*gap* targets but is blind to the long-run I(1) *level* content that the live PAC hosts
error-correct toward — the potential-output term in the consumption target, the
wealth/permanent-income legs, and the WACC-spread/term-premium components of the
business-investment user cost. The realised hosts still error-correct to the full level
targets; only the forward forecast-of-the-change omits that content. Closing the seam would
require the ECB device-A construction (the trend held external to the PV sum), which is
Blanchard–Kahn-infeasible to retrofit on the stationary-gap manifold. ECB-MC itself omits
the house-price state from its residential-investment belief, so the simplification sits
within the reference family.

Steady-state anchors used throughout are reported in Table 3.1.

**Table 3.1: Steady-state anchors**

| Anchor | Quarterly | Annual | Description |
|---|---|---|---|
| $i_{ss}$ | 1.049 %/q | $\approx$4.3 % | RBA neutral cash rate |
| $\pi_{ss}^{au}$ | 0.625 %/q | 2.5 % | RBA inflation-target midpoint |
| $\pi_{ss}^{us}$ | 0.500 %/q | 2.0 % | Fed inflation target |
| $tp_{ss}$ | 0.30 % | — | term premium |
| $u^{*}_{ss}$ | 4.5 pp | — | report-only NAIRU level ($u^{*,gap}$ is the SS=0 deviation) |

**Which shocks update beliefs.** Insulation has an information-structure cost that should be read
before any non-monetary scenario is run in the production regime: the companion receives its own
copies of only six structural disturbances, plus three one-quarter-lagged reads of realised
inflation objects. Every other shock moves the live economy while leaving the belief block — and
hence every PV object ($pv_i$, $pv_{i,uip}$, $pv_{u,gap}$, …) — frozen at baseline.

**Table 3.1b: Belief-companion shock coverage (production regime)**

| Reaches beliefs | Route | Never reaches beliefs |
|---|---|---|
| Demand/activity ($\varepsilon_q$, $\varepsilon_{q,m}$, $\varepsilon_{q,dw}$) | own companion shock | Fiscal ex-$\varepsilon_g$ ($\varepsilon_{ig}$, tax-rate shocks) |
| US activity ($\varepsilon_{q,us}$) | own companion shock | FX ($\varepsilon_s$, $\varepsilon_{e,perm}$) |
| **Fiscal demand ($\varepsilon_g$) — E4, 2026-07-03** | own companion state $b^g$ (shared shock; $\rho_g^{bel}=0.882$, IS loading $\phi_g^{bel}=0.028$, both estimated) | |
| Monetary ($\varepsilon_i$) | own companion shock | Wages ($\varepsilon_w$) and all demand-component shocks ($\varepsilon_c$, $\varepsilon_{ih}$, $\varepsilon_{ib}$, …) |
| CPI ($\varepsilon_{\pi}$) | own companion shock | World demand ($\varepsilon_{wdr}$) |
| VA-price, import-price, commodity surprises | lagged live reads ($\pi Q_{t-1}$, $\pi^m_{t-1}$, $\Delta\ln pcom_{t-1}$) | Permanent ToT ($\varepsilon_{tot,perm}$, except its imprint on $\pi Q$) |

The practical consequences (largely CLOSED by the E4 fiscal state, 2026-07-03): the
government-demand shock now carries its own companion state, so under $\varepsilon_g$ the
ten-year yield reprices ($\approx+2$bp per 1pp-of-GDP shock — modest because the estimated
spillover is modest, but live where it was previously exactly zero) and the wage-slack PV
responds. The remaining belief-blind disturbances are government investment, the tax-rate
shocks, and the FX/wage/world-demand shocks listed above; the PAC h-vector expectations, by contrast, read *live* states and do
respond — a deliberate dual information structure. For fiscal and FX scenario work the HYBRID
regime (financial jumpers live) is therefore the recommended configuration, and cross-regime
differences for such shocks measure the belief-insulation wedge, not only "forwardness".

### 3.2 Present-value objects and the $\chi$ discount operator

Expectations enter the structural identity layer through **five PV objects**, each a
recursive constraint that the host behavioural equation reads:

- $pv_{yh}$ — forward PV of the disposable-income ratio gap → the consumption-target growth
  $\Delta\ln c^{\star}$ (and housing) via $\kappa_{inc}\,\Delta pv_{yh}$;
- $pv_{u,gap}$ — forward PV of the unemployment gap → the wage Phillips slack term;
- $pv_i$ — forward average short rate → the 10-year yield;
- $pv_{i,uip}$ — forward PV of the AU$-$US policy-rate **differential** → the exchange rate;
- $pv_{r,lh,gap}$ — forward PV of the real mortgage-rate gap → consumption / housing.

Each object has two branches selected at compile time (§3.3). In the production VAR branch it
is a **frozen closed-form expansion** in the lagged belief states (a literal projection on
the $b_*$ companion plus a few realised-price legs); in the forward branch it is a genuine
**model-consistent jumper**. The forward branches are simple geometric recursions, e.g.

$$pv_{i,t} = (1-\kappa_{10})\,i^{au}_t + \kappa_{10}\,pv_{i,t+1},
\qquad i^{10y}_t = pv_{i,t} + tp_t + cp^{gap}_t + \varepsilon^{10y}_t,
\tag{3.5}$$

$$pv_{i,uip,t} = (1-\beta_{uip})\big[(i^{au}_t-\bar\imath_t)-(i^{us}_t-\bar\imath^{us}_t)\big]
   + \beta_{uip}\,pv_{i,uip,t+1},
\tag{3.6}$$

$$pv_{yh,t} = (1-\beta_c)\,\widehat{yh}_t + \beta_c\,pv_{yh,t+1},
\qquad
pv_{u,gap,t} = (1-\beta_w)\,u^{gap}_t + \beta_w\,pv_{u,gap,t+1}.
\tag{3.7}$$

The discount factors are calibrated (subjective discounts that single-equation data cannot
identify): $\beta_c=0.95$ (consumption family, also $pv_{r,lh,gap}$), $\beta_w=0.98$
(wage Phillips), $\kappa_{10}=0.97$ ($\approx$10-year duration), $\beta_{uip}=0.92$ (forward UIP).
The term-structure object carries a 1:1 anchor pass-through on the VAR side so the level is
steady-state-exact ($pv_i\to i_{ss}$), and $pv_{i,uip}$ is the one object with explicit
foreign-rate content (a small contemporaneous US-rate leg). The realised $u_{gap}$ that
$pv_{u,gap}$ averages is itself the labour-supply construction
$u_{gap}=-\,\ln n^{level}+\phi_{lfp}\,lfp^{gap}$.

The **discount operator** is the heart of the PAC machinery. Under VAR-based expectations the
infinite forward sum that defines each object collapses to a finite linear combination of the
current state, computed once from the companion matrix. Writing $\Phi$ for the VAR companion
and $\chi$ for the relevant discount root, the PV operator on the state is

$$PV_z = (I-\chi\Phi)^{-1}\chi\Phi,
\tag{3.8}$$

so the row $e_X'\,PV_z$ delivers the closed-form linear combination of lagged states to
which the agent's discounted-sum expectation reduces. The exchange-rate object illustrates
why insulation and Fix-C matter quantitatively: at a near-unit-root belief rate the
forward-UIP cumulant in (3.6) becomes large, so the *coupling* of $pv_{i,uip}$ into the
exchange rate is governed by a small calibrated loading $\alpha_{s,uip}=0.0185$ (the Fix-C
normalised value, re-scaled down from the earlier 0.075). The UIP loading and the belief-rate
persistence are the two levers that set the depth of the FX response; both were re-pinned in
the term-structure rebuild and supersede every earlier FX magnitude.

### 3.3 Three regimes via `-DREGIME=N` and the dual $\lambda_i$

The *same* `au_pac.mod` solves under three expectation regimes, selected by a single
compile-time switch `-DREGIME=N`. Per-object modes $\texttt{PVMODE}_*$ are *derived* from
`REGIME`, not set independently:

- **REGIME=0 — VAR (production default).** All five PV objects are backward VAR expansions
  read off the insulated companion. The model is **purely backward**: there are no forward
  variables, $\max|\mathrm{eig}(T)|=1.000$ (unit roots in the I(1) levels are admissible).
  Gated by `check_bk_var.m` (a bounded-transition plus IRF-magnitude test).
- **REGIME=1 — full MCE.** All five PV objects *and* the PAC blocks become forward-looking
  jumpers. Blanchard–Kahn-satisfying with $n_{\exp}=11$ and $\max|\mathrm{eig}|=1.962$
  (band $\le3.0$). Gated by `check_bk.m`.
- **REGIME=2 — HYBRID (financial-markets-only forward).** Only the three financial jumpers
  $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ are forward; the real-side income/unemployment PVs and
  the PAC blocks stay VAR. $n_{\exp}=n_{\text{fwd}}=3$, $\max|\mathrm{eig}|=1.087$. Gated by
  `check_bk.m` (the default gate).

**Table 3.2: Three expectation regimes**

| Regime | $pv_{yh}$, $pv_{u,gap}$ | $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ | $n_{\exp}$ | $\max\lvert\mathrm{eig}\rvert$ | Gate | Status |
|---|---|---|---|---|---|---|
| **VAR** (R=0) | VAR | VAR | 0 | 1.000 | `check_bk_var.m` | **production** (ECB-BASE default) |
| **Full MCE** (R=1) | model-consistent | model-consistent | 11 | 1.962 | `check_bk.m` | bounded / gate-passing |
| **HYBRID** (R=2) | VAR | model-consistent | 3 | 1.087 | `check_bk.m` | usable financial-forward option |

All three gates **pass** (Dynare 7.0-arm64 / MATLAB R2026a). The production model is the VAR
regime — the documented ECB-BASE default — a *faithfulness* choice, not a necessity: both
forward configurations are bounded. The earlier four-regime taxonomy (VAR / selective-MCE /
full-MCE / MCE-PAC) and the "full-MCE is intrinsically catastrophic ($s^{gap}\approx-99\%$)"
framing are **retired**. That catastrophe was two divergences from the ECB-(RE)BASE design —
an un-normalised forward-UIP cumulant at a near-unit-root belief rate, and an explicit
real-rate Euler term in consumption ($\alpha_{c,r}$). The 2026 re-spec of $s^{gap}$
(normalised UIP loading) and the demotion $\alpha_{c,r}=0$ make full MCE bounded.

A consequence visible in the IRFs is the **regime ordering**: the financial forward jumpers
*amplify* monetary transmission. For a 100bp tightening the output-gap trough deepens from
VAR $-0.352\%$ to MCE $-0.386\%$ to HYBRID $-0.401\%$ (Chapter on monetary transmission). The
forward financial PVs make the long rate and exchange rate jump on impact rather than build
slowly, deepening the real-side response.

The **dual $\lambda_i$** is the cleanest way to see the insulation. The *live* RBA policy rule
carries persistence $\lambda_i=0.9576$ (estimated), while the *belief* companion carries the
detuned monotone AR $a_{1,i}=0.85$ (calibrated, Fix-C). Two distinct persistences coexist in
the same file because the belief states never touch the live GE. This is, again, a deliberate
departure from FR-BDF belief–live consistency: the agents' belief about rate persistence is
detuned from the live rule precisely to break the FX/rate present-value resonance a consistent
belief would re-ignite.

### 3.4 The PAC microfoundation and the $+1$ restriction

The five behavioural blocks — VA-price (non-mining), consumption, business investment
(non-mining), household investment, and employment (non-mining) — are PAC equations. The PAC
framework derives the short-run dynamics from agents minimising a cost that penalises
deviations from a target $y^{\star}_t$ and $m$ differences of the decision variable $y_t$:

$$C_t=\sum_{i=0}^{\infty}\beta^{i}\Big[(y_{t+i}-y^{\star}_{t+i})^2
   +\sum_{k=1}^{m}b_k\big((1-L)^k y_{t+i}\big)^2\Big].
\tag{3.9}$$

The first-order condition yields an error-correction equation,

$$\Delta y_t = a_0\,(y^{\star}_{t-1}-y_{t-1})
   + \sum_{k=1}^{m-1}a_k\,\Delta y_{t-k}
   + \sum_{i=0}^{\infty}d_i\,\Delta y^{\star}_{t+i},
\tag{3.10}$$

where $a_0$ is the error-correction speed, the $a_k$ are AR lag coefficients, and
$\omega=\sum_i d_i$ is the weight on nonstationary expectations. **Growth neutrality** on the
balanced-growth path requires $b_0+\sum_k a_k+\omega+\text{GN}=1$, so a permanent trend
passes through one-for-one; every additional gap regressor is a stationary deviation that
vanishes on the BGP.

The forward-sum coefficients have a closed form, $d_i=\tfrac{c_y}{c_y+c_\Delta}\chi^{\,i}$,
where $\chi$ is the smallest stable root of the depth-$m$ characteristic polynomial
$\lambda^{m+1}-(1+\sum a_k+\omega)\lambda^m+(\sum a_k)\lambda^{m-1}-\cdots=0$. Re-writing the
forward sum as a PV operator on the state via (3.8) normalises so that **the coefficient on
$\mathrm{PV}(\Delta y^{\star})$ in the estimated regression is structurally $+1$**
(Lemoine et al. 2019, §3; reproduced as wp1044 §3.2). This $+1$-coefficient restriction is the
testable structural restriction of the PAC framework: if the estimated coefficient diverges
from $+1$, or worse takes the wrong sign, the agent optimisation is rejected and the equation
becomes reduced-form. The restriction matters for an IRF/counterfactual model for three
reasons: (i) the IRFs through the expectation channel are mechanically wrong if the
coefficient $\neq+1$; (ii) the Lucas critique then applies (the relationship becomes
regime-dependent); (iii) there is no balanced-growth consistency at steady state.

Under VAR-based expectations the infinite sum in (3.10) collapses to a single linear
combination $h_0\,Z_{t-1}$, where $h_0$ is the **$h$-vector** computed from the companion. In
the production model these $h$-vectors are frozen, machine-generated policy-function literals
(Dynare's `pac.print` run per block, then cherry-picked into `au_pac.mod`); they are not
hand-set and not separately estimated. Under full MCE the same blocks are instead hand-rolled
$m=1$ forward recursions of the form
$\text{pac}^c_t=(1-b_{0c})\beta_{pac}\,\text{pac}^c_{t+1}+b_{0c}\Delta\hat c_t$ — hand-rolled,
not native, because a contemporaneous $\Delta\ln y^{\star}$ trend target is architecturally
disallowed as a native trend-component PAC target. Two clones (non-mining business investment
and household investment) use the FR-BDF growth-neutral $\kappa_{pac}(X-\text{target})$ gain
on the VAR side rather than a frozen literal, with the gain *computed* (not free) from the ECM
speed, the AR helper persistence and $\beta_{pac}=0.98$.

The $+1$ restriction was tested explicitly on AU data for all five blocks. **Four of five
pass** (VA-price, consumption, employment, household investment). **One block fails on every
variant tested — business investment.** The single-equation iterative OLS on the *non-mining*
(ex-mining GFCF) series rejects the strict-PAC restriction too: $R^2=0.185$, the accelerator
leg $\beta_3=-0.826$ ($t=-0.57$) is insignificant and wrong-signed, and there is no valid
$\chi$ root (`results_business_inv_nm.txt`); the aggregate series is worse ($R^2\approx0.09$).
The rejection therefore is not an aggregation artefact across the rate-insensitive mining
capex. For that block the production model adopts the **Option-1 hybrid calibration**: the six
deep parameters are imported from wp1044 (so the PAC structural form, coefficient $=+1$ on the
demand PV terms and $-\sigma$ on the user-cost PV terms, is preserved), while AU-specific
dynamics enter through the AU-driven belief VAR, the other four AU-estimated blocks via the
GDP identity, AU-sized shocks, and — post-split — the separately-estimated rate-insensitive
mining-investment ECM. The decision rule is the small-open-economy convention (BoC MUSE, BoE
LENS): when local data does not identify a single block and the model's purpose is
IRF/counterfactual analysis, import the deep parameters from a better-identified economy and
let country-specific dynamics enter through the rest of the model.

**Table 3.3: LIVE PAC blocks and the $+1$ restriction**

| Block | Order $m$ | AR lags | $\beta$ | Discounted gap | $+1$ test |
|---|---|---|---|---|---|
| VA price (`pac_pQ_nm`) | 1 | 1 | 0.98 | $\hat y^{nm}$ | **passes** |
| Consumption (`pac_c`) | 1 | 1 | 0.98 | $\hat y^{au}$ (combination) | **passes** |
| Business inv (`pac_ib_nm`) | 2 | 2 | 0.98 | $\hat y^{nm}$ | **rejects** → wp1044 Option-1 |
| Household inv (`pac_ih`) | 2 | 2 | 0.98 | $\hat y^{au}$ (combination) | **passes** |
| Employment (`pac_n_nm`) | 4 | 4 | 0.98 | $\hat y^{nm}$ | **passes** |

The three aggregate single-sector factor-demand blocks of earlier drafts are retired into
sector composites; the household consumption and housing-investment blocks stay aggregate
(households consume and build regardless of producing sector) and discount the combination
gap $\hat y^{au}$.

### 3.5 Estimation philosophy, units, and data

**Estimation is equation-by-equation OLS.** Every block is estimated on Australian data by
single-equation (iterative) OLS following the wp1044 methodology — the standard FR-BDF
approach. The full-system Bayesian MCMC pipeline of earlier drafts (Metropolis-Hastings,
50,000 draws) was **retired project-wide in the OLS pivot**; the production belief-VAR and
PAC coefficients are equation-by-equation OLS estimates (or, where unidentified, calibrated),
written back verbatim into `au_pac.mod`. There is no joint-posterior layer on top. The PAC
iterative loop is: build the block-specific auxiliary VAR(1); seed coefficients at the wp1044
reference; solve the exact depth-$m$ characteristic polynomial for $\chi$; form the PV
operator (3.8); subtract the structural PV terms (each at $+1$, or $-\sigma$ for user-cost
terms) from the LHS; OLS for the free $\beta$'s and COVID dummies; re-compute $\chi$ and
iterate to $\|\beta^{(k)}-\beta^{(k-1)}\|_\infty<10^{-4}$. All four fitting blocks converged
in 3–22 iterations; business investment converged onto its parameter clamps (the deeper
rejection signal). The committed per-block artefacts under `data/pac_blocks/results_*.txt`
are the source-of-truth for every coefficient quoted in the block chapters.

**The coefficient policy is three-tiered:** *impose* theory targets (the cointegrating
long-run weights and the $+1$ PAC restriction, which carry the model's economics); *estimate*
speeds and short-run dynamics on AU data; *calibrate* only where the parameter is
unidentified by AU data. The estimation convention is *use-OLS-unless-Dynare-fails*: AU point
estimates are written back verbatim even where a channel is insignificant or wrong-signed
(under the "never impose a stylised fact against a significant estimate" rule), and a
coefficient is reverted to its wp1044 reference only when its magnitude violates
Blanchard–Kahn or when the channel needs an estimator (GMM on a forward recursion) that
single-equation OLS cannot deliver. We disclose the estimated-vs-imposed-vs-calibrated status
of each parameter throughout.

The wage-Phillips slope illustrates the candour required. The contemporaneous-slack OLS
gives a constrained $\kappa_w\approx0.34$ ($t=-2.96$; unconstrained CPI-indexation
$\gamma_w=1.46$ over-indexes and fails BK, so a $\lambda_w+\gamma_w\le0.95$ constraint is
imposed; `results_wage_phillips_constrained.txt`). But the slope is *applied* to the present
value $pv_{u,gap}$, which is roughly $0.275\times$ the contemporaneous gap, so estimating the
slope on the contemporaneous gap and applying it to the PV muted the channel ~3.6×.
Re-estimating the slope *on* $pv_{u,gap}$ (as FR-BDF does) un-mutes it; the production value
is **$\kappa_w=34.32$** — the estimated OLS slope in fraction-class units, used directly after the 2026-07-03 units repair (earlier 125/24.5/17 vintages were rescales inside the mis-scaled economy).
The earlier "flattest-CPI-of-all-peers" property was therefore a slope-PV *muting artefact*,
not a property; with the corrected slope, production CPI is peer-mid, not the flat outlier.
(The CPI-direct slack channel is, separately and genuinely, flat: $\kappa_\pi$ is
insignificant on AU data.) An analogous re-pin holds in consumption: the permanent-income
loading is the unit-elasticity FR-BDF target ($\kappa_{inc}=1.0$, $a_{c,yh}=0.419$), not the
$0.10$ of earlier drafts, and the direct real-rate Euler term is demoted ($\alpha_{c,r}=0$),
consistent with ECB consumption having no direct real-rate channel.

**The two-class units doctrine** governs how OLS residual standard deviations and cross-class
couplings map into the model:

- **Fraction class** (display $\times100$): real quantities, gaps, growth rates, log-levels,
  shares (e.g. $\hat y^{au}$, $s^{gap}$, the $\Delta\ln$ growth deviations). Reported as
  percent.
- **Percent class** (display $\times1$): inflation rates $\pi_*$ and interest rates $i_*$ are
  already in percent/quarter; reported as %/q, or annualised explicitly ($\times4$, stated).

Estimation works in percent; estimated residual stds entering fraction-class equations are
converted $/100$ in the `shocks` block. The documented caveat is that cross-class couplings
estimated percent-on-percent ($\sigma_q$, the belief Phillips slope, the Okun coefficient)
are implicitly ~$100\times$ stronger than the literal OLS once they act on fraction-class
gaps — that *is* the published transmission. $\kappa_w$ is the mirror case (fraction input →
percent output), re-scaled to apply the empirical wage-slack slope. This is an AU bookkeeping
convention, not present in the ECB code, and we flag every cross-class re-scaling where it
occurs.

**Data sourcing follows a firm rule: ABS for all Australian data, FRED only for external /
foreign series.** Even where a FRED series numerically matches an ABS one, the model uses the
ABS source on principle. The core PAC and Phillips blocks are estimated on the canonical
sample (1993Q3 onward, $N\approx121$ after lags); the FR-BDF pricing cointegrations are
estimated on much longer level samples (back to 1970Q2 for import-price and VA-price). All
quantity series are **Seasonally Adjusted** after the data audit that traced an earlier
trade-ECM oscillation to an ABS *Trend*-vs-*Seasonally-Adjusted* column error — a reminder
that the ABS series-type row must be checked, not assumed. The household income/wealth arc
draws on the ABS 5206 Household Income Account and ABS 5232 Finance and Wealth; the trade and
commodity blocks on ABS 5206 chain volumes and the RBA F11/I02 indices for the FX and
commodity-price levels.

A few estimation outcomes from this block deserve disclosure here because they shape the
whole model. The household *direct* interest-rate channels are near-zero under single-equation
OLS (the consumption short-run rate coefficients are not identified by AU data), so monetary
transmission to households runs through the mortgage cash-flow / DSR channels and the income /
wealth gaps rather than a direct Euler term. The belief companion is, since the 2026-07-03
re-estimation, a **system-Bayesian satellite in the ECB-MC/FR-BDF convention**: the six
dynamics-bearing rows are estimated jointly as a Normal–inverse-Wishart SUR via two-block Gibbs,
with Minnesota-style priors centered on the prior production laws, the policy row's prior centered
on the live Taylor rule, a sign-truncated Phillips slope, and stationarity / Fix-C-monotonicity
acceptance filters on the retained draws (`data/pac_blocks/estimate_esat_bvar.m`; posterior means
transcribed, retention and prior-tightness sensitivity reported in the results file). The
near-acyclical non-market and dwellings rows keep their dedicated single-equation estimators, and
the belief-IS rate slope is a disclosed live-consistent calibration (the single-equation slope is
unidentified by the same gap-on-rate simultaneity as the consumption rate elasticity).

**Robustness of the estimation layer (2026-07-03 battery).** Three checks accompany the
single-equation OLS methodology, each with a committed artifact. (i) *Estimator algorithm*: the
three core PAC blocks were re-estimated with Dynare's native `pac.estimate.nls` — the routine the
Dynare manual (§4.27.4) recommends over iterative OLS — cast onto the same block auxiliary VARs and
data; NLS lands on the production values to three decimals ($|\Delta b_0|\le 0.006$), keeps the
error-correction speeds inside $(0,1)$ without the production clamps, and reproduces consumption's
negative raw $b^c_1$ (so the $b^c_1=0.01$ clamp is correctly labelled a calibration against a data
feature, not an algorithm artifact); `data/pac_blocks/nls/RESULTS_NLS_COMPARISON.md`. (ii)
*Inference*: Newey–West HAC $t$-statistics (Bartlett kernel, $L=\lfloor 4(N/100)^{2/9}\rfloor$) for
the headline coefficients change no significance classification — several EC speeds tighten, the
largest widening is the export speed ($t$: 4.6 to 3.6, still strongly significant);
`data/pac_blocks/results_hac_tstats.txt`. (iii) *Sample stability*: pre-COVID (to 2019Q4) re-runs
of the equations estimated without pandemic dummies show the wage-Phillips and import parameters
stable ($\le 0.4$ s.e.), with one disclosed instability — the export error-correction speed rises
from 0.37 to 0.56 (2.3 s.e.) when the border-closure quarters are excluded (see §10);
`data/pac_blocks/results_precovid_robustness.txt`.
