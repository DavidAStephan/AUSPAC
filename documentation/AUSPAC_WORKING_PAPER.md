<!-- AUSPAC_WORKING_PAPER.md — assembled from paper_sections/ by assemble_paper.py on 2026-07-17. Do NOT hand-edit; edit the section files. -->

# The AU-PAC Model: A Semi-Structural Macroeconomic Model for Australia

## David Stephan

## Abstract

AU-PAC is a semi-structural macroeconomic model for Australia in the FR-BDF tradition
(Lemoine et al. 2019; Dubois et al. 2026), combining theory-imposed long-run targets with
Polynomial-Adjustment-Cost (PAC) short-run dynamics and an explicit expectations satellite.
It is built as a pure gap / de-drift system — every variable is either a stationary deviation
that is zero at steady state or a trending $I(1)$ level with a de-trended companion — so
growth- and money-neutrality follow by construction ($\lambda_{hyst}=0$). The model contains
**405 endogenous variables, 92 exogenous shocks and 668 parameters**, and is estimated
equation-by-equation on Australian quarterly data, with long-run coefficients imposed from
theory and adjustment speeds and short-run dynamics estimated; parameters are calibrated only
where the data cannot identify them, and each case is disclosed. Three expectation regimes are
selected at compile time: a purely backward **VAR** belief companion — the production default,
denoted VAR (REGIME=0, production), with $\max|\mathrm{eig}|=1.0$ — a **full model-consistent
expectations** regime (REGIME=1), and a **HYBRID** regime (REGIME=2) in which only the
financial-market jumpers are forward; all three pass the Blanchard-Kahn gate. The
model's defining departure from its single-sector antecedent is a five-way gross-value-added
partition — mining, non-mining market, demand-determined non-market, dwellings and agriculture
— that lets a commodity boom expand the foreign-owned, import-intensive, rate-insensitive
mining sector differently from the domestic economy, with the output gap closed as a
production/demand residual. Around this supply core the model carries a four-margin effective
labour supply (population, NAIRU, participation, hours) with TFP feeding GDP one-for-one; a
labour-market **vacancy / Beveridge buffer-stock block** in which vacancies measure unmet
labour demand and vacancy-filling frictions can hold that excess demand off the unemployment
rate, giving the model a genuine matching margin and a mechanism to keep unemployment above
its floor.

Around this supply and matching core sit the model's transmission blocks: an ECB-MC
wealth-and-income consumption arc; a housing credit and transaction block
(leverage, turnover, debt-service, stamp-duty and ownership-transfer costs, net-equity wealth);
commodity trend/cycle decomposition with a permanent Dutch-disease real-exchange-rate trend;
and an FR-BDF two-step error-correction deflator system. The wage-Phillips block is estimated
using average earnings per employee (AENA): CPI-indexation is insignificant and drops out
($\gamma_w=0$), and slack enters only through the present value of the unemployment gap at an
effective slope of about $0.644$ %/q per one-point gap ($\kappa_w=351.7$ on the PV scale). A
100bp cash-rate tightening produces, in the production regime VAR (REGIME=0), an output-gap
trough of **$-0.339\%$ @Q7** (real GDP $-0.366\%$ @Q8, AUD a damped $-0.624\%$ @Q6), with the
forward regimes amplifying transmission; long-run money-neutrality holds. Permanent exchange-rate pass-through is fast at
the border but low at the consumer (**$0.143$**), locating Australia's weak FX-to-CPI
transmission downstream of the dock, and the commodity-to-domestic-demand channel remains
genuinely muted. The model ships with an FRB/US-style optimal-control forecast mode that solves
for the loss-minimising cash-rate path subject to the effective lower bound and an unemployment
floor.


`\clearpage`{=latex}

------

**Part I — Framework**

------

## 1. Introduction

Australia is the textbook small open commodity-exporting economy. Roughly a quarter of its
exports are bulk resources sold at world prices into a demand swing dominated by China; the
real Australian dollar is one of the cleanest "commodity currencies" in the floating-rate
world; mortgage debt is large and predominantly variable-rate, so the policy rate reaches
household cash flow almost immediately; and the mining sector that drives the terms of trade
is roughly 80% foreign-owned, import-heavy in its capital build-out, and near-insensitive to
domestic interest rates. These features are not decoration. They reshape the *signs* and not
merely the *magnitudes* of the responses a macro model is asked to produce: a commodity boom
appreciates the currency and can crowd out tradeables before it lifts domestic demand; a
tightening bites through the mortgage channel faster than through investment; and a single
aggregate supply block, treating mining as just one more competitive industry, gets the
terms-of-trade scenarios first-order wrong. A model built for Australian policy work has to
carry that structure explicitly.

This paper documents **AU-PAC**, a semi-structural macroeconomic model for Australia in the
FR-BDF / ECB-BASE tradition. The design is a system of long-run **targets** — cointegrating
relationships imposed from economic theory — and short-run **Polynomial-Adjustment-Cost
(PAC)** error-correction equations that govern the speed and shape of adjustment toward those
targets, closed by an explicit expectations layer whose present values feed each forward-
looking behavioural equation. AU-PAC is a direct port of FR-BDF (Lemoine et al., 2019, Banque
de France WP 736) and its update wp1044 (Dubois et al., 2026), with the production-regime
expectation design mirroring ECB-BASE and the wealth/income consumption architecture drawn
from ECB-MC (Angelini et al., 2025). The methodological commitment, inherited from wp1044, is
unambiguous and is disclosed at every point of use: **every behavioural coefficient the data
can identify is estimated; theory targets are imposed where the data identify them; and a
parameter is calibrated only where the ${\sim}55$-year Australian sample cannot separately
identify it.** The phrase "nothing is calibrated" — present in an early draft — is retired:
the honesty of the model rests on naming, equation by equation, what is estimated, what is
imposed, and what is calibrated, together with where cointegration is borderline and where a
channel is empirically weak.

The result is a fully gated three-regime model: a pure gap/deviation system with no numerical
steady-state solve, carrying **405 endogenous variables, 92 exogenous shocks and 668
parameters**. The production regime is purely backward ($\max|\mathrm{eig}(T)|=1.0$, trend unit
roots only); the two forward regimes are Blanchard–Kahn determinate and gate-passing (HYBRID,
the default, $n_{\exp}=3$, $\max|\mathrm{eig}|=1.0875$; full-MCE $n_{\exp}=11$,
$\max|\mathrm{eig}|=2.058$) on Dynare 7.0-arm64 / MATLAB R2026a. The remainder of this
introduction sets out what is new in this draft (§1.1), the headline results (§1.2), the
structure of the paper (§1.3), and a brief note on how the present numbers supersede earlier
drafts (§1.4).

### 1.1 Contributions

This draft documents the model after several structural generations beyond the single-sector
replication. Nine contributions stand out; each is developed, with its estimation table and
signature impulse response, in the chapter cited.

**(i) A five-way gross-value-added supply partition.** The single-sector FR-BDF production
block is disaggregated into five chain-volume GVA branches whose weights sum to unity:
non-mining market ex-agriculture ($w^{QN}_{nm}=0.583$), mining ($0.118$), non-market public
services ($0.185$), ownership of dwellings ($0.093$) and agriculture ($0.021$). Only the
non-mining-market branch carries the full FR-BDF nonlinear CES aggregator plus factor first-
order conditions plus the PAC engine (the substitution elasticity $\sigma_{nm}=0.5366$,
$t=12.9$, genuinely bites). Mining is confined to a thin, rate-insensitive supply chain that
reaches GDP through the supply side only; the non-market sector is **demand-determined**
own-production (the PEER-A HUC route); dwellings is a Production-of-Rent quasi-industry
($\kappa_{qh}=0.95$); and agriculture is a weather-driven, near-acyclical carve-out. The
aggregate output gap is then the **gap-as-residual (F2) flip** $\hat y^{au}=\ln Q-\ln Q^N$:
realised GDP is built bottom-up from branch value-added, potential is the VA-weighted sum, and
the gap reconciles the two rather than accumulating freely (§4, §16).

**(ii) FX-bearing deflator error-correction with permanent pass-through.** The earlier model
encoded Australia's weak exchange-rate pass-through to consumer prices as an *absence* of
structure — the consumption deflator had no error-correction term and the import deflator's
only FX term came back wrong-signed. This draft ports the FR-BDF two-step Engle–Granger
deflator system: a handful of exchange-rate-bearing price *levels* are carried as backward
random-walk accumulators living off the gap manifold, and the eight demand deflators error-
correct toward FX-bearing cointegrating targets, all anchored on the non-mining value-added
price (the GDP-deflator keystone, itself a forward-PAC equation). The result reconciles two
properties that look contradictory: **permanent exchange-rate pass-through** and **long-run
monetary neutrality**. They coexist because the permanent FX channel rides only on shocks
orthogonal to the monetary shock, so a transitory monetary-induced currency move leaves no
permanent price-level mark (§9).

**(iii) A housing credit and transaction block.** Australia's housing structure diverges from
the FR-BDF template more sharply than any other block: variable-rate mortgages, a large
imputed-rent owner-occupier sector, net overseas migration pressing on a slow dwelling stock,
and state stamp duties large enough to move both prices and turnover. AU-PAC ties together a
dwellings quasi-industry, a house-price law, a housing-investment PAC, a housing-wealth channel
into consumption, and a credit/transaction block carrying leverage, turnover, the debt-service
ratio, stamp duty and ownership-transfer costs — into one coherent housing/credit cycle, with
net-equity wealth ($\kappa_{debt}=0.3$) feeding consumption. No reference model carries
mortgage turnover or a stamp-duty wealth channel; the AU-PAC debt-service cash-flow channel is
best-in-class among the comparators (§7).

**(iv) A permanent Dutch-disease real-exchange-rate trend.** Beyond the stationary cyclical
RER gap $s^{gap}$ (a modified UIP process with a commodity-currency leg and a net-foreign-asset
stabiliser), AU-PAC carries a *permanent* RER trend $s^{bar}$ ($\theta_{rer,com}=0.107$) that
the I(1) trade targets read. A permanent terms-of-trade gain is real-neutral on the GDP level
but leaves a durable relative-price/RER shift — the Dutch disease shows up as a permanent real
appreciation, not a permanent output loss. The commodity-price block is correspondingly rebuilt
into a full trend/cycle decomposition with forward-PAC mining investment
($\lambda_{pcom}=0.10$), retiring the old single dampened price gap (§11, §12).

**(v) Labour-supply coherence with a Beveridge-curve buffer-stock.** Effective labour supply is
built on four margins — population, participation, hours and the NAIRU — multiplied through a
single effective-labour object that all five sector potentials read. The NAIRU enters via the
effective employment rate $(1-u^*)$ rather than an additive wage-Phillips shifter (both the old
$\kappa_{unm}$ shifter and the redundant $\kappa_w\!\cdot\!u^*$ leg are removed), and trend
employment is written in labour-supply form rather than inverted off output. The payoff is exact
long-run accounting: a permanent $+1\%$ population shock raises GDP $+0.99\%$ (per-capita
$\approx0$), a $-1$pp NAIRU raises GDP $+1.05\%$, $+1\%$ trend hours gives exactly $+1.00\%$, and
TFP maps to GDP exactly 1:1 (Harrod-neutral labour-augmenting productivity, $k^*\to0$), with a
Tobin-Q capital accelerator ($\lambda_{kacc}=0.05$) speeding convergence (§4, §5). New in this
draft, and on the advice of the PEER-A author, the labour market gains an explicit
**vacancy/matching layer** so that unemployment is no longer a bare linear accounting identity
with no floor. A gated block adds an PEER-A **buffer-stock** structure (the default): equilibrium
vacancies move with the NAIRU (Beveridge slope $b_{ev}=0.188$, s.e. $0.009$, estimated on ABS
6354/6202); vacancies proper are firms' *unmet* labour demand — desired minus filled employment
($\kappa_{buf}=4.13$, $t=3.3$) — and feed a Cobb-Douglas matching function (matching elasticity
$\xi_{match}=0.50$, calibrated). The block is **recursive at its default activation knobs**
($\kappa_\theta=b_{fill,n}=0$): it contributes only vacancy, tightness and convex-unemployment
*diagnostics*, leaving the core model **bit-identical** in every regime until a knob is turned on.
We deliberately do **not** plug in the reduced-form employment-on-filling coefficient ($-1.51$),
which is procyclicality rather than the structural matching friction and is not identified
without hires-flow data (§5).

**(vi) A wealth- and income-driven consumption arc.** The consumption block, the dominant
private-demand channel, is rebuilt onto the ECB-MC `DE_HH_OCOR` form: wealth and three household
income sources (labour, transfers, property) now sit in the I(1) cointegrating target, so wealth
carries a genuine long-run marginal propensity to consume for the first time, while the short-run
PAC carries three hand-to-mouth income legs and a stock-flow-consistent saving→wealth loop. The
permanent-income elasticity is imposed at the FR-BDF/ECB unit value $a_{c,yh}=0.419$ (the old
$0.10$ "unit breaks Blanchard–Kahn" calibration is retired), and the terms-of-trade income
channel is now *live* — present but, on the AU data, empirically tiny, reflecting the foreign
ownership of the mining windfall (§6).

**(vii) A demand-determined public sector and four fiscal instruments.** The non-market sector
is rebuilt from a cost-anchored statistical trend into demand-determined own-production
($\theta_{g,nmk}=0.6292$ via the demand route), and the fiscal block carries four tax
instruments and a debt-stabilising transfer rule. The consequence is a much smaller government
multiplier than the old draft reported (§14).

**(viii) An AENA-based wage Phillips curve.** The wage equation is re-anchored on **average
earnings per employee** (compensation of employees divided by employment, ABS 5206) rather than
the synthetic unit-labour-cost series of earlier drafts. Re-estimated on this measure, the wage
own-lag is $\lambda_w=0.356$ (constrained OLS), CPI indexation is insignificant and set to zero
($\gamma_w=0$, with the wage anchored to the inflation trend $\bar\pi_{au}$ in the long run), and
the slack slope on the present-value unemployment gap is $\kappa_w=351.7$ (a fraction-class
rescale delivering an effective ${\approx}0.64$ %/q per pp of unemployment gap). The switch makes
the real wage flat/anchored and removes the "steep wage→CPI" artifact that the synthetic-ULC
series had produced (§5).

**(ix) An optimal-control policy harness.** Alongside the operational forecast modes
(unconditional, conditional, stochastic), the model now carries a **finite-horizon
linear-quadratic optimal-control** mode: the loss-minimising cash-rate path from the jump-off
state, in the FRB/US / RBA convention. The intertemporal loss
$L=\sum_h\beta^{h-1}\!\big[w_\pi(\pi^{gap}_h)^2+w_y(u^{gap}_h)^2+w_{\Delta i}(\Delta i_h)^2
+w_i(i^{gap}_h)^2\big]$ (annualised pp, FRB/US baseline weights $1,1,1,0$ on the inflation gap,
the **unemployment** gap and the rate change) is minimised in closed form — each target is affine
in the policy deviation, $target=base+A\,e$, giving the interior optimum $e^*=-Q^{-1}c$ — with an
effective lower bound *and* an unemployment floor imposed together as two linear inequalities in a
single bound-constrained quadratic program. The floor is the boom-side mirror of the ELB. The same
three-regime toggle applies: backward (VAR) uses causal Toeplitz IRF multipliers, while the forward
regimes use dense anticipated-shock (Fair–Taylor/LBJ stacked-time) multipliers — i.e. genuine
forward guidance / commitment. Turning more of the model forward leaves progressively less for the
policy to gain, and both new inequalities are off by default, keeping the harness bit-identical to
the estimated-rule baseline (§13).

Supporting these are the open-economy closure against a single US foreign bloc with a separate
Chinese world-demand signal in the commodity block (§11), the financial block — term structure,
a "Fix-C" monotone-AR(1) belief rate ($a_{1,i}=0.85$) that repairs a previously near-dead long
yield, a blended-WACC and an NFC leverage accelerator (§15) — a Taylor rule that leans on the
**unemployment gap** ($\beta_u=64.4$ on the fraction-class gap $=0.644$ %/q per pp) rather than
the output gap, and a native nominal-$P\cdot Q$ overlay reconciling the production and expenditure
measures of GDP (§16).

### 1.2 Headline results

The headline transmission case is a 100 bp monetary tightening (the doctrine-honest scale
$0.25/\sigma$). In the production VAR regime the output gap troughs at **$-0.339\%$** (Q7) and the
AUD at $-0.624\%$ (Q6, an appreciation; the estimated companion damps the old rebound cycle), with
CPI inflation down a modest $-0.058$ %/q and the wage $-0.106$ %/q — and the long run is
money-neutral, with the gap and all nominal levels reverting to $\approx0$. The forward regimes
*amplify* the gap trough rather than damp it: the $\hat y^{au}$ trough deepens from $-0.339\%$
under VAR (REGIME=0, production) to $-0.378\%$ under full-MCE (REGIME=1) and $-0.386\%$ under
HYBRID (REGIME=2, the default). It is the financial forward jumpers — the term structure and UIP —
not the real-side present values, that deepen transmission. The earlier "full-MCE is intrinsically catastrophic"
diagnosis is overturned — after the $s^{gap}$ re-specification (normalised UIP loading) and the
consumption restructure, full MCE is bounded and gate-passing.

Two results are genuinely Australia-specific. The first is an **exchange-rate-pass-through
asymmetry that lives downstream of the border, not at the dock.** Measured at horizon $H=200$
from a permanent $+1\sigma$ depreciation, pass-through is fast and near-complete at the border —
**0.571** to non-energy import prices, **0.805** to energy imports, **0.688** to export prices —
but collapses to **0.143** at the consumer and **0.025** on domestic value-added prices, all
real-neutral. Weak FX→CPI transmission is therefore a property of the distribution-and-retail
margin, not of an absent border channel. The second is **muted commodity transmission to
domestic demand.** A 10% real commodity-price boom lifts the output gap only **+0.203% by Q36**, and
reaches it slowly through a capacity–export cycle rather than a demand surge: the AUD appreciates
sharply ($s^{gap}\,-4.146\%$ at Q13) and the impact is inflationary before supply builds. Four
estimated facts deliver the muting — foreign-owned, import-heavy mining; low consumer-level
pass-through; a live but tiny household terms-of-trade income channel; and a saved (not recycled)
fiscal windfall — and the model defends it as a feature of the Australian economy, not a defect,
against the AU comparators peer AU models (§12, §18).

The remaining conditional responses round out the picture: a 1 pp foreign-demand shock is mildly
expansionary ($\hat y^{au}\,+0.042\%$ at Q4), with the AUD appreciating on the improved external
demand ($s^{gap}\,-0.531\%$ at Q17); a 1 pp government-spending shock now moves $\hat y^{au}$ only
$+0.394\%$ at Q4 — far below the old draft's $+1.49\%$, the direct consequence of the
demand-determined, tax-financed non-market rebuild; a permanent $+10\%$ terms-of-trade gain lifts
$\hat y^{au}$ $+0.125\%$ at Q12 while appreciating the RER; and a domestic-demand shock lifts
$\hat y^{au}$ $+0.547\%$ on impact. These signatures, the permanent-shock coherence, and the
unconditional second moments are assembled in §17.

### 1.3 Structure of the paper

The paper is organised in thematic parts; estimation tables and each block's signature dynamics
live *inside* the relevant chapter rather than in a separate empirical section.

- **Part I — Orientation (§2–§3).** §2 gives the model at a glance — the gap/de-drift
  architecture, the five-way partition, the three expectation regimes, and the dimensions. §3
  sets out the machinery the rest of the paper relies on: the insulated belief VAR, the five
  present-value objects, the PAC microfoundation and the $+1$ growth-neutrality restriction, and
  the estimation philosophy and two-class units doctrine.
- **Part II — Supply and the labour market (§4–§5).** The five-way potential-output partition
  and the non-mining CES core (§4); effective labour supply across population, participation,
  hours and the NAIRU, the AENA wage Phillips curve and the Beveridge-curve buffer-stock (§5).
- **Part III — Domestic demand (§6–§8).** The wealth/income consumption arc (§6); the housing,
  dwellings and credit/transaction block (§7); business investment and the capital stock (§8).
- **Part IV — Prices and the open economy (§9–§12).** The value-added price core and the
  FX-bearing deflator system (§9); external trade and the balance of payments (§10); the
  exchange rate, commodity currency and Dutch-disease RER trend (§11); and the commodity-
  transmission diagnosis (§12).
- **Part V — Policy, finance and closure (§13–§16).** Monetary policy, the term structure and the
  optimal-control harness (§13); government, fiscal rules and taxes (§14); financial markets, the
  WACC and the accelerator (§15); and aggregation, identities and neutrality (§16).
- **Part VI — Properties and comparison (§17–§18).** The systematic impulse-response properties
  and second moments (§17); and the Australia-specific features benchmarked against the FR-BDF/
  ECB lineage and the RBA model suite — RBA-DSGE, MARTIN, peer AU models (§18).

Appendices give the complete variable, shock and parameter catalogues; the growth- and
money-neutrality proofs; the PAC $h$-vector and identification analyses; the business-investment
PAC-rejection study; and a methodology-evolution appendix consolidating the patch history.

### 1.4 A note on lineage and superseded numbers

This is a ground-up rewrite, and several headline numbers from earlier drafts are now stale and
should not be cited from those sources. The Taylor rule leans on the unemployment gap, not the
output gap ($\beta_u=64.4$ on the fraction-class gap $=0.644$ %/q per pp; belief rule
$\beta_u^{belief}=9.90$). The wage curve is now built on average earnings per employee (AENA),
with $\lambda_w=0.356$, $\gamma_w=0$ and the units-rescaled slack slope $\kappa_w=351.7$; the
earlier synthetic-ULC "steep wage, flattest CPI of all peers, deliberate" reading was a
measurement/units artifact, now corrected. The $\lambda_i^{belief}=0.1$ belief "detune" is retired
in favour of the Fix-C monotone AR(1) ($a_{1,i}=0.85$); the FX UIP loading is
$\alpha_{s,uip}=0.0185$; the consumption permanent-income elasticity is the unit $0.419$, not
$0.10$; and the government multiplier is $\approx+0.39\%$, not $+1.49\%$. The dimensions are
**405/92/668**, superseding the earlier 389/90/632 and the older 373/80/553. Where an earlier
draft's claim conflicts with the live model, the live value governs and the supersession is stated
in the methodology-evolution appendix.

> **Revision note.** Successive pre-release audits repaired a set of percent-vs-fraction units
> seams and inert wirings — most consequentially, the nominal-FX level $e$ now carries the
> fraction-class $s^{gap}$ with its $\times100$ bridge (consumer exchange-rate pass-through had
> been running at ${\sim}1/100$ of its estimated at-the-dock value), the permanent Dutch-disease
> trend $\bar s$ enters the fraction-class trade targets as $\bar s/100$ (so a $+10\%$ permanent
> ToT shock is a permanent real appreciation and a small real-GDP gain, not the pre-fix spurious
> recession), the Taylor unemployment leg is rescaled to its intended per-pp strength
> ($\beta_u=64.4$), the external block ($tb$, NIIP) is on one pp-of-GDP class, and the DSR/deposit
> cash-flow legs moved into the live, growth-neutral consumption PAC. The subsequent ECB-MC
> alignment workflow added a labour-share level anchor ($\lambda_{rw,lvl}=0.055$), the AENA wage
> switch, and the commodity/trade re-pointing; the labour-market vacancy/Beveridge block and the
> optimal-control mode were added last. The full ground-truth re-pin has been re-run on the
> post-fix model and the headline prose figures carry the re-pinned values; a complete numeric IRF
> re-pin across all satellite figures is a scheduled follow-up. All three regime gates pass.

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

The companion carries ten dynamics-bearing shadow states (REGIME=0), plus two inert lag
slots: the four cyclical **sector** gaps — non-mining-market $b^{\hat y,nm}$, mining
utilisation $b^{q,m}$, non-market (public) $b^{\hat y,nmk}$, dwellings $b^{\hat y,dw}$ — plus
the policy-rate gap $b^{i}$ (with its inert second-lag slot $b^{i,lag}$), the AU inflation
gap $b^{\pi}$, the unemployment gap $b^{u}$, the US output gap $b^{\hat y,us}$, and two
*news-carrying* states added in the 2026-07 extensions: the fiscal-demand gap $b^{g}$ (E4;
driven by the *shared* live fiscal shock $\varepsilon_g$, so fiscal news updates beliefs) and
the exchange-rate gap $b^{s}$ (F5; driven by the shared live FX shock $\varepsilon_s$, with a
mirror lag slot $b^{s,lag}$, so FX news updates beliefs too). Both shared-shock states follow
the same pattern: a live shock is fed a second copy into an AR(1) belief state whose
persistence matches its live counterpart ($\rho^{bel}_g=0.882$, $\rho^{bel}_s=0.775=\rho_s$,
`check_belief_sync`-guarded), so the companion's PVs reprice under those disturbances where
previously they were frozen. The five-way value-added partition is completed by agriculture,
which is near-acyclical and enters the *realised* GDP identity directly rather than carrying
its own belief state. The aggregate output gap re-enters as a non-companion
linear-combination alias,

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
finding) driven only by a modest world-demand leg ($\psi^{wd}_{qm}=0.1987$ on the lagged US gap,
OLS $t=2.2$; the belief companion uses the smaller NIW-SUR posterior $\psi^{wd,bel}_{qm}=0.0467$). Note that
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

**Table 3.1c: E-SAT companion coefficients (production vintage).** For the six dynamics-bearing
rows the *Value* column reports the **NIW-SUR posterior mean** from the 2026-07-03 joint run
(`data/pac_blocks/results_esat_bvar.matport.txt`), *not* the Minnesota prior mean; where the prior
differs materially it is given in the note. The mining $\rho_{qm}$, $\psi^{wd}_{qm}$ and the US-gap
$\lambda_{q,us}$ enter the belief companion as **dedicated belief-companion parameters**
($\rho_{qm}^{bel}=0.6301$, $\psi^{wd,bel}_{qm}=0.0467$, $\lambda^{bel}_{q,us}=0.8954$; wired 2026-07-09),
distinct from the structural coefficients (0.6352 / 0.1987 / 0.8057) that the realised $q_m$-gap and
US-gap laws (3.3) retain — so the shadow companion the $pv_\bullet$/$h^{pac}$ literals are minted from is
self-consistent with the estimated posteriors (guarded by `check_belief_sync`). The near-acyclical
non-market/dwellings closers and the shared-shock fiscal/FX states keep their dedicated single-equation
estimators, and $\sigma_q$/$a_{1,i}$ are calibrated (flagged as such). All values are in the model's
native units for the row (§3.5).

| Row | Parameter | Value (posterior mean) | Status / note (prior mean in italics where it differs) |
|---|---|---|---|
| IS (3.2) | $\lambda_q$ | 0.6769 | ESTIMATED (NIW-SUR posterior, 2026-07-03, E4-joint run; *prior 0.6959*) |
| | $\sigma_q$ | 0.0042 | CALIBRATED live-consistent (100bp $\to$ belief gap $-0.33\%$ LR = live economy; the single-equation slope is unidentified -- gap-on-rate simultaneity, the $b^c_2$ doctrine) |
| | $\delta$ (US spillover) | 0.0033 | ESTIMATED (system posterior collapses the direct leg) |
| | $\phi^{bel}_g$ (fiscal spillover) | 0.0284 | ESTIMATED (E4; prior 0.084 from the I-O market share) |
| Fiscal (3.2) | $\rho^{bel}_g$ | 0.8823 | ESTIMATED (E4 state, shared $\varepsilon_g$) |
| FX | $\rho^{bel}_s$ | 0.775 | shared $\varepsilon_s$ FX belief state ($=\rho_s$, F5 2026-07-04) |
| Mining (3.3) | $\rho^{bel}_{qm}$ | 0.6301 | ESTIMATED (NIW-SUR belief posterior, wired 2026-07-09; structural $\rho_{qm}=0.6352$, OLS $t=9.3$) |
| | $\psi_{qm}$ | 0 | supply-constrained AU finding (no direct price leg) |
| | $\psi^{wd,bel}_{qm}$ | 0.0467 | ESTIMATED (NIW-SUR belief posterior, wired 2026-07-09; the system pulls the US-gap loading to under a quarter of the structural $\psi^{wd}_{qm}=0.1987$, OLS $t=2.2$) |
| Policy (3.4) | $a_{1,i}$ | 0.85 | calibrated (Fix-C monotone AR) |
| | $a_{2,i}$ | 0 | retired reversal slot |
| | $\alpha_i^{bel}$ | 0.0441 | ESTIMATED (own parameter; the live $\alpha_i=0.3001$ no longer double-serves the belief row) |
| | $\beta^{bel}_u$ | 9.90 | ESTIMATED, on the CONTEMPORANEOUS $b^u$: $\approx$ the LR-matched live response, STABLE under the triangular $A_0$ (the old lag-1 feedback exploded above 2.73) |
| Phillips (3.5) | $\lambda^{bel}_{\pi}$ | 0.2531 | ESTIMATED (NIW-SUR posterior) |
| | $\kappa^{bel}_{\pi}$ | $+5.12$ | ESTIMATED (percent-native $+0.051$, posterior sd 0.010, sign-truncated $\ge 0$): the wrong-signed frozen $-0.0336$ is RETIRED -- belief inflation rises with the belief gap |
| | $\alpha^{bel}_{pc}$ / $\beta^{bel}_{pc,m}$ / $\gamma^{bel}_{oil}$ | 0.0010 / $-0.0003$ / 0.0239 | ESTIMATED (the wrong-signed import read is gone; live $\gamma_{oil}=0$ unchanged) |
| Okun (3.6) | $\rho_u$ / $\kappa_{okun}$ | 0.9123 / $-0.1143$ | ESTIMATED (slope now on the CONTEMPORANEOUS combination) |
| Closers (3.7) | $\rho_{nmk}$, $\beta_{nmk,xed}$, $\beta_{nmk,c}$ | 0.2134, 0.08, 0.12 | demand-driven belief (2026-06-24 sync) |
| | $\rho_{dw}$ / $\lambda^{bel}_{q,us}$ | 0.945 / 0.8954 | $\rho_{dw}$ single-equation estimate; $\lambda^{bel}_{q,us}$ NIW-SUR belief posterior, wired 2026-07-09 (structural $\lambda_{q,us}=0.8057$) |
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
a 100bp belief-rate shock moves the belief non-mining gap $b^{\hat y,nm}$ to a peak of $-0.19\%$,
comparable in sign and order of magnitude to the live general-equilibrium output-gap trough of
$-0.339\%$ (100bp policy shock, $\hat y^{au}$ @Q7, VAR (REGIME=0, production);
`check_bk_var_report.txt`); belief inflation falls, and belief unemployment rises — the estimated companion has replaced both
pathologies of the frozen vintage (the $\sim$10$\times$ over-sensitive IS and the wrong-signed
Phillips slope), and the three expectation regimes' nominal monetary responses stay close
($\pi_{au}$ trough $-0.058/-0.052/-0.047$ %/q for VAR/HYBRID/MCE). Second, the policy row's strong
unemployment response ($\beta^{bel}_u$ at the live rule's long-run strength) is admissible only
because the Okun and policy rows are **contemporaneous** (triangular $A_0$, estimated as a recursive
system with unit Jacobian): under the old one-quarter-lag feedback the same loading is an explosive
oscillator. The wage-Phillips consumer is re-scaled against this vintage: the raw
fraction-class slope $34.32$ is applied to the present value $pv_{u,gap}$, which the companion
carries at $\lambda\approx0.0976$ of the contemporaneous unemployment gap, so the slope-on-PV
value is $\kappa_w = 34.32/0.0976 = 351.7$ (§3.5). The underlying $0.3432$ %/q-per-pp slope and the
$34.32$ fraction-class object are unchanged by the 2026-07-04 industry-PAC audit; that audit only
moved the PV normalisation (employment-weighted belief-Okun, $\lambda: 0.1298\!\to\!0.0976$), which
lifted $\kappa_w$ from its earlier $264.4$ to the current $351.7$.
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
copies of only seven structural disturbances (six own-shock states plus the shared-FX state),
plus three one-quarter-lagged reads of realised inflation objects. Every other shock moves the
live economy while leaving the belief block — and hence every PV object ($pv_i$, $pv_{i,uip}$,
$pv_{u,gap}$, …) — frozen at baseline.

**Table 3.1b: Belief-companion shock coverage (production regime)**

| Reaches beliefs | Route | Never reaches beliefs |
|---|---|---|
| Demand/activity ($\varepsilon_q$, $\varepsilon_{q,m}$, $\varepsilon_{q,dw}$) | own companion shock | Fiscal ex-$\varepsilon_g$ ($\varepsilon_{ig}$, tax-rate shocks) |
| US activity ($\varepsilon_{q,us}$) | own companion shock | Permanent FX ($\varepsilon_{e,perm}$, except via $\pi Q$/import-price reads) |
| **Fiscal demand ($\varepsilon_g$) — E4, 2026-07-03** | own companion state $b^g$ (shared shock; $\rho_g^{bel}=0.882$, IS loading $\phi_g^{bel}=0.028$, both estimated) | Wages ($\varepsilon_w$) and all demand-component shocks ($\varepsilon_c$, $\varepsilon_{ih}$, $\varepsilon_{ib}$, …) |
| **FX ($\varepsilon_s$) — F5, 2026-07-04** | own companion state $b^s$ (shared shock; $\rho_s^{bel}=0.775=\rho_s$; PAC $h$-vectors carry $s^{gap}$ loadings) | World demand ($\varepsilon_{wdr}$) |
| Monetary ($\varepsilon_i$) | own companion shock | Permanent ToT ($\varepsilon_{tot,perm}$, except its imprint on $\pi Q$) |
| CPI ($\varepsilon_{\pi}$) | own companion shock | |
| VA-price, import-price, commodity surprises | lagged live reads ($\pi Q_{t-1}$, $\pi^m_{t-1}$, $\Delta\ln pcom_{t-1}$) | |

The practical consequences (largely CLOSED by the E4 fiscal and F5 FX states): the
government-demand shock now carries its own companion state, so under $\varepsilon_g$ the
ten-year yield reprices ($\approx+2$bp per 1pp-of-GDP shock — modest because the estimated
spillover is modest, but live where it was previously exactly zero) and the wage-slack PV
responds; the F5 close-out did the same for the FX shock, so the PAC $h$-vectors now anticipate
its persistence rather than treating an FX surprise as belief-neutral. The remaining
belief-blind disturbances are government investment, the tax-rate shocks, wages, world demand,
the demand-component shocks, and the permanent-FX/permanent-ToT shocks (which reach beliefs only
through their imprint on the lagged $\pi Q$/import-price reads); the PAC $h$-vector expectations,
by contrast, read *live* states and do respond — a deliberate dual information structure. For
tax and wage scenario work the HYBRID regime (financial jumpers live) remains the recommended
configuration, and cross-regime differences for such shocks measure the belief-insulation wedge,
not only "forwardness".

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
\tag{3.8}$$

$$pv_{i,uip,t} = (1-\beta_{uip})\big[(i^{au}_t-\bar\imath_t)-(i^{us}_t-\bar\imath^{us}_t)\big]
   + \beta_{uip}\,pv_{i,uip,t+1},
\tag{3.9}$$

$$pv_{yh,t} = (1-\beta_c)\,\widehat{yh}_t + \beta_c\,pv_{yh,t+1},
\qquad
pv_{u,gap,t} = (1-\beta_w)\,u^{gap}_t + \beta_w\,pv_{u,gap,t+1}.
\tag{3.10}$$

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
\tag{3.11}$$

so the row $e_X'\,PV_z$ delivers the closed-form linear combination of lagged states to
which the agent's discounted-sum expectation reduces. The exchange-rate object illustrates
why insulation and Fix-C matter quantitatively: at a near-unit-root belief rate the
forward-UIP cumulant in (3.9) becomes large, so the *coupling* of $pv_{i,uip}$ into the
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
  jumpers. Blanchard–Kahn-satisfying with $n_{\exp}=11$ and $\max|\mathrm{eig}|=2.058$
  (against a derived band $\le2.059$). Gated by `check_bk.m`.
- **REGIME=2 — HYBRID (financial-markets-only forward).** Only the three financial jumpers
  $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ are forward; the real-side income/unemployment PVs and
  the PAC blocks stay VAR. $n_{\exp}=n_{\text{fwd}}=3$, $\max|\mathrm{eig}|=1.0875$. Gated by
  `check_bk.m` (the default gate).

**Table 3.2: Three expectation regimes**

| Regime | $pv_{yh}$, $pv_{u,gap}$ | $pv_i$, $pv_{i,uip}$, $pv_{r,lh,gap}$ | $n_{\exp}$ | $\max\lvert\mathrm{eig}\rvert$ | Gate | Status |
|---|---|---|---|---|---|---|
| **VAR** (R=0) | VAR | VAR | 0 | 1.000 | `check_bk_var.m` | **production** (ECB-BASE default) |
| **Full MCE** (R=1) | model-consistent | model-consistent | 11 | 2.058 | `check_bk.m` | bounded / gate-passing |
| **HYBRID** (R=2) | VAR | model-consistent | 3 | 1.0875 | `check_bk.m` | usable financial-forward option |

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
VAR $-0.339\%$ to MCE $-0.378\%$ to HYBRID $-0.386\%$ (Chapter on monetary transmission). The
forward financial PVs make the long rate and exchange rate jump on impact rather than build
slowly, deepening the real-side response.

The **dual $\lambda_i$** is the cleanest way to see the insulation. The *live* RBA policy rule
carries persistence $\lambda_i=0.9576$ (estimated), while the *belief* companion carries the
detuned monotone AR $a_{1,i}=0.85$ (calibrated, Fix-C). Two distinct persistences coexist in
the same file because the belief states never touch the live GE. This is, again, a deliberate
departure from FR-BDF belief–live consistency: the agents' belief about rate persistence is
detuned from the live rule precisely to break the FX/rate present-value resonance a consistent
belief would re-ignite.

#### 3.3.1 The recursive-gating design pattern

The `-DREGIME=N` switch is one instance of a design discipline used throughout `au_pac.mod`
whenever a new block is added: **gate it behind a Dynare preprocessor `@#if`, and make it
recursive at an activation knob of zero, so that the default configuration is bit-identical to
the model without the block.** A gated block adds its variables and equations, but every path
by which it could feed back into the core is multiplied by a loading parameter that defaults to
$0$; at that default the new equations form a purely recursive appendage — they read core
variables but write nothing back — so the decision rule, the Blanchard–Kahn eigenvalues, and
every IRF of the pre-existing model are reproduced exactly. Turning a knob positive activates
the feedback smoothly from that verified baseline.

Two recent extensions, documented in their own chapters, follow this pattern and are worth
flagging here as methodology because they are what let the paper's core results be stated
without qualification. (i) The **labour-market vacancy / Beveridge block** (`@#if BEVERIDGE`,
default the PEER-A buffer-stock variant) adds vacancies, tightness, and a convex measured-$u$
object; its two feedbacks — tightness into the wage Phillips curve ($\kappa_\theta\,\theta^{gap}$)
and vacancy-filling into the employment ECM ($b_{fill,n}$) — both default to $0$, so the core is
bit-identical (verified: all three Blanchard–Kahn gates pass, the monetary IRF is unchanged, and
the estimation vintage reproduces exactly) and the block contributes only diagnostic objects
until a knob is turned on. (ii) The **optimal-control forecast mode** and its **unemployment
floor** (a bound-constrained quadratic program mirroring the effective-lower-bound constraint)
are likewise off by default. The convention is deliberate: it keeps the production model a fixed
reference point while new structure is built and estimated against it, and it makes the
counterfactual claim behind every gated block — "this addition does not disturb the baseline" —
a checkable identity rather than an assertion.

### 3.4 The PAC microfoundation and the $+1$ restriction

The five behavioural blocks — VA-price (non-mining), consumption, business investment
(non-mining), household investment, and employment (non-mining) — are PAC equations. The PAC
framework derives the short-run dynamics from agents minimising a cost that penalises
deviations from a target $y^{\star}_t$ and $m$ differences of the decision variable $y_t$:

$$C_t=\sum_{i=0}^{\infty}\beta^{i}\Big[(y_{t+i}-y^{\star}_{t+i})^2
   +\sum_{k=1}^{m}b_k\big((1-L)^k y_{t+i}\big)^2\Big].
\tag{3.12}$$

The first-order condition yields an error-correction equation,

$$\Delta y_t = a_0\,(y^{\star}_{t-1}-y_{t-1})
   + \sum_{k=1}^{m-1}a_k\,\Delta y_{t-k}
   + \sum_{i=0}^{\infty}d_i\,\Delta y^{\star}_{t+i},
\tag{3.13}$$

where $a_0$ is the error-correction speed, the $a_k$ are AR lag coefficients, and
$\omega=\sum_i d_i$ is the weight on nonstationary expectations. **Growth neutrality** on the
balanced-growth path requires $b_0+\sum_k a_k+\omega+\text{GN}=1$, so a permanent trend
passes through one-for-one; every additional gap regressor is a stationary deviation that
vanishes on the BGP.

The forward-sum coefficients have a closed form, $d_i=\tfrac{c_y}{c_y+c_\Delta}\chi^{\,i}$,
where $\chi$ is the smallest stable root of the depth-$m$ characteristic polynomial
$\lambda^{m+1}-(1+\sum a_k+\omega)\lambda^m+(\sum a_k)\lambda^{m-1}-\cdots=0$. Re-writing the
forward sum as a PV operator on the state via (3.11) normalises so that **the coefficient on
$\mathrm{PV}(\Delta y^{\star})$ is structurally $+1$**
(Lemoine et al. 2019, §3; reproduced as wp1044 §3.2). We **impose** this $+1$ coefficient as a
maintained structural restriction rather than free-estimating and testing it — in line with
FR-BDF and the ECB models, in which the present-value forcing term carries no free scalar to
estimate at all: its lead-weights $d_i$ are algebraic functions of the estimated
adjustment-cost polynomial and the calibrated discount $\beta$, and the unit long-run
pass-through is enforced through the growth-neutrality restriction $b_0+\sum a_k+\omega+\text{GN}=1$
(FR-BDF: Lemoine et al. 2019, §3.2.2, which imposes $\sum a_k+\sum d_i=1$ "when the model is
estimated"; ECB-(RE)BASE and ECB-MC: the equilibrium-correction first-order condition plus the
$[1-\sum a_k-\sum d_i]\,g$ growth-neutrality correction, with targets calibrated and only the
adjustment coefficients estimated — Adjemian et al. 2024, §2.3–2.4; Angelini et al. 2025, p.14).
Imposing rather than inferring the restriction is precisely what keeps the block structural for
IRF/counterfactual use: (i) the expectation-channel IRFs are the object of interest and are
mechanically wrong at a coefficient $\neq+1$; (ii) a freely-fitted forward weight is not
invariant to the policy regime (the Lucas critique); and (iii) only the unit restriction is
consistent with balanced growth at steady state.

Under VAR-based expectations the infinite sum in (3.13) collapses to a single linear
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

Because the $+1$ coefficient is imposed, not estimated, it is maintained across all five blocks;
the block-level question is instead whether *single-equation* estimation can identify the PAC
form under that restriction, or whether the imposed structure has to be carried by an imported
calibration. Four of the five blocks estimate cleanly under the imposed restriction; **business
investment does not.** The single-equation iterative OLS on the *non-mining* (ex-mining GFCF)
series fails to support the strict-PAC form: $R^2=0.183$, the accelerator
leg $\beta_3=-0.828$ ($t=-0.58$, $N=121$) is insignificant and wrong-signed, and there is no
valid $\chi$ root (`results_business_inv_nm.txt`); the aggregate series is worse ($R^2\approx0.09$).
This is not an aggregation artefact across the rate-insensitive mining
capex. For that block the production model adopts the **Option-1 hybrid calibration**: the six
deep parameters are imported from wp1044 (so the PAC structural form, coefficient $=+1$ on the
demand PV terms and $-\sigma$ on the user-cost PV terms, is preserved), while AU-specific
dynamics enter through the AU-driven belief VAR, the other four AU-estimated blocks via the
GDP identity, AU-sized shocks, and — post-split — the separately-estimated rate-insensitive
mining-investment ECM. The decision rule is the small-open-economy convention (BoC MUSE, BoE
LENS): when local data does not identify a single block and the model's purpose is
IRF/counterfactual analysis, import the deep parameters from a better-identified economy and
let country-specific dynamics enter through the rest of the model.

As a robustness diagnostic — going beyond what the reference models report — each block is also
re-estimated with the PV coefficient *freed* and $H_0:\text{coef}=1$ tested by a Wald/HAC/nested-F
battery (`data/pac_blocks/results_pv_restriction_test.txt`). This sets no coefficient: the $+1$
restriction is maintained regardless, as in FR-BDF and the ECB models. The freed estimates do not
uniformly land on unity — the well-identified VA-price and employment blocks estimate a forward
weight above one, consumption and business investment are weakly identified (near-collinear PV
term, very wide intervals), and household investment is consistent with unity — and they are in
any case subject to generated-regressor bias, since the PV term is itself a first-stage VAR
construct entered as data. We therefore impose the restriction on structural grounds, following
the reference models, rather than inferring it from these single-equation estimates.

**Table 3.3: LIVE PAC blocks and the imposed $+1$ restriction**

| Block | Order $m$ | AR lags | $\beta$ | Discounted gap | $+1$ coefficient |
|---|---|---|---|---|---|
| VA price (`pac_pQ_nm`) | 1 | 1 | 0.98 | $\hat y^{nm}$ | imposed |
| Consumption (`pac_c`) | 1 | 1 | 0.98 | $\hat y^{au}$ (combination) | imposed |
| Business inv (`pac_ib_nm`) | 2 | 2 | 0.98 | $\hat y^{nm}$ | imposed (via wp1044 Option-1 — single-eq. unidentified) |
| Household inv (`pac_ih`) | 2 | 2 | 0.98 | $\hat y^{au}$ (combination) | imposed |
| Employment (`pac_n_nm`) | 4 | 4 | 0.98 | $\hat y^{nm}$ | imposed |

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
operator (3.11); subtract the structural PV terms (each at $+1$, or $-\sigma$ for user-cost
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

The wage-Phillips block illustrates both the candour required and the discipline of estimating
against real data. The wage observable $\pi_w$ is **AENA per employee** — the national-accounts
average earnings concept (ABS 5206 compensation of employees per employed person), taken over
the full 1993–2024 sample. An earlier vintage of the model estimated the wage Phillips curve on
a *synthetic* unit-labour-cost proxy (log CPI $\times$ employment) that mechanically contained
CPI; that construction produced a spurious near-unit CPI-indexation coefficient and the
"steepest wage / flattest-CPI-of-all-peers" property the old paper advertised. On the real
AENA series that property disappears: CPI-indexation is insignificant and wrong-signed, so it
is set to zero ($\gamma_w=0$; the LR anchor to $\bar\pi_{au}$ carries the trend), the own-lag
persistence is $\lambda_w=0.356$ (the constrained-OLS value; the raw AENA AR(1) is only $\approx
0.06$, i.e. a jumpy wage), and the slack response is weak but correctly signed (raw slope
$-0.34$ %/q per pp of unemployment slack, $t\approx-2$; `results_wage_phillips_constrained.txt`,
$N=126$). The cost of using a genuine national-accounts wage rather than the CPI-laden proxy is
a noisier in-sample Phillips fit and a wider honest residual density — an accepted trade for not
estimating against a variable that embeds the very inflation it is meant to explain.

Two bookkeeping points make the live slope value legible. First, the raw contemporaneous slope
$0.3432$ %/q per pp is a percent-per-percentage-point object; expressed in fraction-class units
(so it multiplies the $\times100$ display gap) it is $34.32$. Second, the slope is *applied* to
the present value $pv_{u,gap}$, which the insulated companion carries at $\lambda\approx0.0976$
of the contemporaneous unemployment gap. Estimating the slope on the contemporaneous gap and
applying it to the PV would mute the channel by $1/\lambda$, so — following the FR-BDF
convention of estimating the slope *on* the object it multiplies — the production coefficient is
$\kappa_w = 34.32/0.0976 = \mathbf{351.7}$. The 2026-07-04 industry-PAC audit re-derived the PV
normalisation with an employment-weighted (rather than value-added-weighted) belief-Okun row, which
shrank the scale from $\lambda\approx0.1298$ to $0.0976$ and thereby raised $\kappa_w$ from $264.4$
to $351.7$; the underlying slope-on-the-gap of $34.32$ (i.e. $0.3432$ %/q per pp) is untouched. The
economically meaningful magnitude is therefore unchanged ($\approx0.34$ %/q per pp of slack); $351.7$
is that same slope carried through the fraction-class rescale and the PV normalisation, not a large
wage response. (The CPI-*direct*
slack channel is, separately and genuinely, flat: $\kappa_\pi$ is insignificant on AU data.) An
analogous re-pin holds in consumption: the permanent-income loading is the unit-elasticity
FR-BDF target ($\kappa_{inc}=1.0$, $a_{c,yh}=0.419$), not the $0.10$ of earlier drafts, and the
direct real-rate Euler term is demoted ($\alpha_{c,r}=0$), consistent with ECB consumption
having no direct real-rate channel.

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


`\clearpage`{=latex}

------

**Part II — The real economy: supply**

------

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

The substitution elasticity $\sigma_{nm}=0.5366$ now *bites in the aggregator* (the term inside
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
| **Domestic Final Demand (adopted)** | **0.5366** | **12.88** | **0.615** | **ESTIMATED** |
| Gross National Expenditure | 0.558 | 12.91 | 0.616 | cross-check |

The CES-dual cost-push pass-throughs into the non-mining VA price (Chapter 5) are pinned by
this calibration: $\gamma^{nm}_{ULC} = (1-\alpha_{nm})\sigma_{nm} = 0.3488$ and
$\gamma^{nm}_{UCK} = \alpha_{nm}\sigma_{nm} = 0.1878$ — derived, not free parameters.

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
| CES substitution elasticity | $\sigma_{nm}$ | **0.5366** | ESTIMATED (t=12.88, R²=0.61, DFD-deflated) | `results_ces_nm_deflator_retest.txt` |
| CES capital share | $\alpha_{nm}$ | 0.35 | CALIBRATED (prior; ≠ $\alpha_k=0.45$) | au_pac.mod |
| ULC pass-through | $\gamma^{nm}_{ULC}$ | 0.3488 | DERIVED $=(1-\alpha_{nm})\sigma_{nm}$ | au_pac.mod |
| UCK pass-through | $\gamma^{nm}_{UCK}$ | 0.1878 | DERIVED $=\alpha_{nm}\sigma_{nm}$ | au_pac.mod |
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
peaking at **+0.203% @Q36** (near-flat over the first two years — demand lags the slow supply
ramp), with real GDP climbing to **+0.552% @Q42** (10% commodity impulse); the boom is inflationary on impact
($\pi_{au}$ +0.112 %/q @Q1, $\pi^Q$ **+1.4091% @Q1** [GT?] through the estimated bulk-EPI
pass-through) with the AUD appreciating sharply (**$s^{gap}$ −4.146% @Q13**); mining capex jumps
($\Delta\ln i^B$ +0.664 @Q2). Housing barely moves ($ph^{gap}$ **−0.265% @Q10** for the 10% commodity impulse, the small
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
$\hat y^{au}$ **+0.042% @Q4**, $s^{gap}$ **−0.531% @Q17** (AUD depreciates), with $\ln Q$ **+0.076%
@Q45** (1pp foreign-demand impulse). A 1pp government-spending shock gives $\hat y^{au}$ **+0.394% @Q4** (the supply-side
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

## 5. Labour supply: employment, NAIRU, participation, hours, population

This chapter sets out the model's labour market: the four-margin **effective labour supply** that
pins the trend/supply side of potential output, the short-run **employment PAC** that delivers
cyclical slack, and the **wage Phillips curve** that turns that slack into nominal wage growth.
These three pieces are tied together by a single labour-accounting identity — the unemployment gap
is the negative of cyclical employment — so the same object that drives wages and the policy rule is
also the cyclical residual of the supply block. The architecture here is substantially newer than the
rest of the model: it embeds the **population-coherence** fix (a permanent +1% population raises GDP
exactly 1:1 with no employment double-count), **NAIRU-in-labour-supply** (the NAIRU enters effective
supply through the employment-rate factor $(1-u^*)$ rather than as an additive potential shifter or a
separate wage-Phillips leg), and the **participation/hours** intensive-and-extensive margins. We flag
estimated-versus-imposed-versus-calibrated status throughout, and we are candid that several of the
slow-moving trend states are calibrated against RBA/Treasury anchors rather than freshly estimated.

Notation (defined on first use): $\hat y^{au}$ is the aggregate output gap; $\ln n^{level}$ is
cyclical aggregate employment (a mean-zero deviation, SS$=0$); $\ln N^{star}$ is trend (natural)
employment, an I(1) level trending at $g_{pop}$; $\tilde u$ (the model object $u^{gap}$) is the
unemployment gap; $u^*$ the NAIRU; $u^{*,gap}$ its (pp-class) deviation from steady state;
$nairu^{rep}=u^*_{ss}+u^{*,gap}$ the report-only NAIRU level; $\ln N^{eff}$ the CES labour-input level.
The Beveridge block (§5.8) adds the vacancy gap $v^{gap}$, its equilibrium counterpart $vstar^{gap}$,
labour-market tightness $\theta^{gap}$, the job-finding and vacancy-filling gaps $f^{gap}$/$q^{gap}$,
the log-unemployment count $\hat u^{bev}$ and the convex measured level $u^{bev}_{meas}$. Bars denote
slow-moving trends ($\Delta\ln\overline{pop}$ is trend population growth). Sector superscripts are $m$
mining, $nm$ non-mining market, $nmk$ non-market (public), $ag$ agriculture. All gap and growth
variables are zero at steady state; the population BGP rate is $g_{pop}=0.35\%/\text{q}$ and the output
BGP rate $g_y=0.75\%/\text{q}=g_{prod}+g_{pop}$ (with $g_{prod}=g_{\lambda^N}$ labour-augmenting).

### 5.1 The four-margin effective labour supply

In the long run the labour supply curve is vertical: a transitory shock leaves no permanent imprint on
employment, and the supply side is pinned by structural trends. AU-PAC builds that supply side from
**four margins**, following PEER-B's industry-labour-with-population logic and PEER-A's demographic /
stochastic participation decomposition, but threading them through a single CES labour-input level so
that any permanent margin shift moves potential output, capital and sector employment coherently.

The labour-augmenting input level $\ln N^{eff}$ — population $\times$ participation $\times$ hours
$\times$ the employment rate $(1-u^*)$ — accumulates the four margin growth rates plus the output BGP
drift:

$$\ln N^{eff}_t = \ln N^{eff}_{t-1} + \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t + \Delta\ln h^*_t + g_y. \tag{5.1}$$

A de-drifted version with labour-augmenting technology $\lambda^N$ in place of $g_y$ — the
effective-labour-supply anchor $\ln L^{eff,cyc}$ — drives the investment target and the
mining/dwellings potential (the capital block of §7). Because all four margins are zero absent a
supply shock, the entire labour-supply apparatus is **bit-identical** to the pre-existing model on any
non-supply shock; it is live only when one of the structural trends moves.

The four margins split cleanly into **extensive** (changes the head-count labour force) and
**intensive** (changes input per worker):

- **Population** $\Delta\ln\overline{pop}$ — an exogenous AR(1) working-age-population trend
  (deviation from $g_{pop}$), $\Delta\ln\overline{pop}_t=\rho_{pop}\,\Delta\ln\overline{pop}_{t-1}+\varepsilon^{pop}_t$ with $\rho_{pop}=0.95$.
- **Participation** $\Delta\ln lfp^*$ — the growth of an exogenous trend participation rate, the
  *extensive* labour-force margin.
- **Hours** $\Delta\ln h^*$ — the growth of trend hours-per-worker, the *intensive* margin (it moves
  input but not head-count).
- **NAIRU / employment rate** $\Delta\ln(1-u^*)$ — the log-growth of the employment-rate factor,
  derived from the trend-NAIRU state (5.6 below).

The extensive margins (population, participation, NAIRU) move BOTH the labour input AND head-count
employment; the intensive margin (hours) moves only the input. This distinction is enforced by which
trend-growth aggregate each margin feeds (5.5 below). The trend states are exogenous slow-moving AR(1)
processes mirroring the NAIRU:
$h^{*,gap}_t=\rho_{hstar}h^{*,gap}_{t-1}+\varepsilon^{hstar}_t$ and
$lfp^{*,gap}_t=\rho_{lfpstar}lfp^{*,gap}_{t-1}+\varepsilon^{lfpstar}_t$, with $\Delta\ln h^*_t=h^{*,gap}_t-h^{*,gap}_{t-1}$ and $\Delta\ln lfp^*_t=lfp^{*,gap}_t-lfp^{*,gap}_{t-1}$.

**Estimation / calibration status.** The two persistences and the NAIRU persistence are CALIBRATED
($\rho_{lfpstar}=0.97$, $\rho_{hstar}=0.90$, $\rho_{pop}=0.95$); the trend-state innovations
($\varepsilon^{lfpstar}$ std 0.0008, $\varepsilon^{hstar}$ 0.002, $\varepsilon^{pop\_bar}$ 0.0005) are
calibrated and flagged for a data-backed refresh against ABS 6202 — the in-repo series labels remain
unverified (see `estimate_lfp_hours.m`). This is the most lightly-identified part of the supply block,
and we state it plainly: the *architecture* (four margins, the extensive/intensive split, the 1:1
long-run coherence) is the contribution; the trend variances are placeholders.

### 5.2 Cyclical employment and the unemployment gap

Observable employment is the clean sum of supply trend and cycle,

$$\ln N_t = \ln N^{star}_t + \ln n^{level}_t,\qquad \ln N^{star}_t=\ln N^{star}_{t-1}+\Delta\ln N^{*,bar}_t+g_{pop}, \tag{5.2}$$

where $\ln N^{star}$ is the trend (supply-pinned, I(1)) level and $\ln n^{level}$ is the mean-zero
cycle. This split is what the population-coherence fix relies on: the trend carries the labour-force
level, so the cycle must NOT also carry it (the double-count described in §5.7).

Cyclical aggregate employment is itself a four-way, additive-carve-out composite of the
non-mining-market clone (which carries the PAC) and three thin output-derived legs:

$$\ln n^{level}_t = (s^n_{nm}-s^n_{nmk}-s^n_{ag})\,\ln n^{nm}_t + s^n_{nmk}\,\ln N^{nmk}_t + s^n_m\,\ln N^{m}_t + s^n_{ag}\,\ln N^{ag}_t, \tag{5.3}$$

with carve-out weights $s^n_{nm}=0.98$, $s^n_{nmk}=0.31$, $s^n_m=0.02$, $s^n_{ag}=0.026$ (all
ABS Labour Account persons shares; calibrated). Because the three thin legs enter at small additive
weights and the larger non-market leg is acyclical (care-economy / NDIS-driven, §4 of the supply
write-up), the cyclical dynamics of the composite — and hence of the unemployment gap — are dominated
by the non-mining clone. The non-market persons share is the latest Labour Account figure (0.31),
deliberately the *persons* share not the VA share (0.185): non-market services are labour-intensive,
so the persons share is what enters the unemployment gap.

The unemployment gap follows the FR-BDF labour-market-accounting identity (§4.5.1) — no Okun
short-cut — as the negative of cyclical employment plus a small discouraged-worker re-activation:

$$\tilde u_t = -\ln n^{level}_t + \phi_{lfp}\,lfp^{gap}_t,\qquad \phi_{lfp}=0.50. \tag{5.4}$$

This linear identity has one weakness the PEER-A authors flagged: nothing stops $\tilde u$ (and hence
the measured rate) going negative in a strong boom, because unmet labour demand has nowhere to go. The
model now closes that gap with a gated labour-market **vacancy / Beveridge buffer-stock block** (§5.8),
which absorbs excess demand into vacancies and gives the reported unemployment rate a convex floor at
zero. The block is recursive — bit-identical to (5.4) at its default knobs — so the identity above
remains the model's operative $\tilde u$ throughout the IRF and estimation results reported here.

The cyclical participation gap is itself a discouraged-worker feedback,
$lfp^{gap}_t=\rho_{lfp}\,lfp^{gap}_{t-1}+\alpha_{lfp,u}\,\tilde u_{t-1}+\varepsilon^{lfp}_t$ with
$\alpha_{lfp,u}=-0.15$ (a higher unemployment gap pulls participation down). Both $\phi_{lfp}$ and
$\alpha_{lfp,u}$ are CALIBRATED against RBA/Treasury priors (W3.2): the Australian participation
response is weak and COVID-dominated in the sample, so we do not over-identify it. Crucially, because
the NAIRU now lives in $\ln N^{star}$ (§5.6), this $\tilde u$ **already is** the $(u-u^*)$ slack — there
is no separate NAIRU subtraction in the wage equation.

This structural identity replaces the earlier Okun short-cut
$\tilde u_t=\rho_u\tilde u_{t-1}+okun\cdot\hat y_t$ (with $\rho_u=0.946$, $okun=-0.13$), which implied
an implausible long-run Okun multiplier of $\approx-2.4$. Per wp736 §4.4 eq (47) the Okun relation
survives ONLY as an E-SAT auxiliary used to forecast the VA price (now carried inside the belief-VAR
companion `b_u_gap`), not as the defining gap.

### 5.3 The employment short-run PAC

The non-mining-market employment clone carries the model's only employment PAC, in the wp1044 form
(Eq 30): an error-correction toward a target $\hat n$, momentum lags, the forward present-value term,
and a contemporaneous demand accelerator on the **non-mining** output gap:

$$\Delta n^{nm}_t = b^n_0\big(\hat n_{t-1}-n^{nm}_{t-1}\big) + \sum_{k=1}^{4} b^n_k\,\Delta n^{nm}_{t-k} + \mathrm{PV}(\Delta\hat n)_{t} + b^n_5\,\hat y^{nm}_t + \varepsilon^{n,nm}_t. \tag{5.5}$$

The target $\hat n$ is the E-SAT auxiliary (companion) projection. Following the population-double-count
fix, $\hat n$ is now a **purely cyclical** deviation — the prior population-LEVEL term
$(\ln L^{eff,cyc}-\ln\lambda^N)$ was dropped — so it reverts to zero in the long run:

$$\hat n_t = \rho^n_{aux}\,\hat n_{t-1} + a^n_i\,\tilde i_{t-1} + a^n_\pi\,\tilde\pi^{au}_{t-1} + a^n_u\,\tilde u_{t-1} + a^n_{pop}\,\Delta\ln\overline{pop}_{t-1} + \varepsilon^n_t. \tag{5.6}$$

With $a^n_i=a^n_\pi=a^n_u=0$ (calibrated to zero — the rate/inflation/$u$-gap loadings are unidentified
or tautological with $\tilde u=-\ln n$), the only live loadings are own-persistence $\rho^n_{aux}=0.743$
and the unit population-growth loading $a^n_{pop}=1$. In production (the backward VAR / HYBRID regimes)
the PV term $\mathrm{PV}(\Delta\hat n)$ is a frozen belief-VAR h-vector over 19 companion states — the
dominant loadings are on lagged population growth ($0.6764$) and on the lagged target $\hat n$
($0.3032$); under full MCE it is the recursive forward present value
$\mathrm{PV}(\Delta\hat n)_t=(1-b^n_0)\beta_{pac}\,\mathrm{PV}(\Delta\hat n)_{t+1}+b^n_0(\hat n_t-\hat n_{t-1})$, with $\beta_{pac}=0.98$.

The fitted PAC is the best in-sample fit of the surviving PAC blocks ($R^2=0.86$, $N=124$; against
consumption 0.82, housing investment 0.50, VA-price 0.41).

**Table 5.1 — Employment short-run PAC (iterative OLS, `results_employment.txt`, $N=124$, $R^2=0.86$)**

| Parameter | Symbol | Estimate | t | Status | wp1044 FR |
|---|---|---|---|---|---|
| ECM speed on $\hat n-n^{nm}$ | $b^n_0$ | **0.5034** | 13.80 | ESTIMATED (re-transcribed 2026-07-03, current data chain) | 0.07 |
| $\Delta n$ lag 1 | $b^n_1$ | 0.2391 | 4.31 | ESTIMATED (re-transcribed 2026-07-03) | 0.44 |
| $\Delta n$ lag 2 | $b^n_2$ | 0.0025 | 0.07 | ESTIMATED (insig) | 0.12 |
| $\Delta n$ lag 3 | $b^n_3$ | 0.0234 | 0.65 | ESTIMATED (insig) | 0.12 |
| $\Delta n$ lag 4 | $b^n_4$ | 0 | — | IMPOSED 0 (depth-3) | 0.13 |
| contemp $\hat y^{nm}$ accelerator | $b^n_5$ | −0.0236 | −1.04 | ESTIMATED (insig) | 0.13 |
| $\hat n$ aux persistence | $\rho^n_{aux}$ | 0.743 | — | ESTIMATED (aux VAR) | — |
| population loading in $\hat n$ | $a^n_{pop}$ | 1 | — | IMPOSED unit | 1 |
| COVID dummies | — | $d_{20Q2}=-4.44$ (t=−16.1), $d_{20Q3}=+1.87$ (t=+4.0) | | in estimation only | — |

Two findings stand out and are robust to the supply-block rebuild. First, the ECM speed
$b^n_0=0.50$ is roughly **7$\times$ faster** than France's wp1044 value of 0.07 — Australian
employment error-corrects to its target far more rapidly. Second, the deep $\Delta n$ lags
($b^n_2,b^n_3$) and the contemporaneous accelerator ($b^n_5$) are all small and insignificant
($t\in[-1.04,+0.65]$): the forward PV term absorbs most of the dynamic signal, leaving little on the
free lags. The COVID quarters are handled with dummies in estimation but excluded from the live model.

### 5.4 The wage Phillips curve

Wage inflation is set by a hybrid Phillips curve anchored to trend inflation. It is the nominal pivot
of the labour market: aggregate wage inflation $\pi^w$ feeds unit labour cost
$\Delta\ln ulc=\pi^w-\Delta\ln Prod$ into the VA-price Phillips and the public-wage / rent followers,
and feeds the real-wage-growth gap $rw\_gap=\pi^w-\pi^Q-\Delta\ln Prod$ back into its own
error-correction. On the national-accounts wage measure the estimated CPI-indexation weight is zero
(see below), so the slack term $-\kappa_w\,pv_{u,gap}$ — not indexation — is the route by which labour
market conditions move nominal wages, and through them the whole domestic price block:

$$\pi^w_t = \lambda_w\,\pi^w_{t-1} + \gamma_w\,\pi^c_t - \kappa_w\,pv_{u,gap,t} + (1-\lambda_w-\gamma_w)\,\bar\pi^{au}_t + (1-\lambda_w)\,\Delta\ln Prod_t + \kappa_{spill}\,s^n_m\big[100(\Delta\ln ib^m_t-\Delta\ln k^m_t)\big] - \lambda_{rw}\,rw\_gap_{t-1} - \lambda_{rw,lvl}\,\ln rw^{level}_{t-1} + \varepsilon^w_t. \tag{5.7}$$

The three indexation weights $\lambda_w+\gamma_w+(1-\lambda_w-\gamma_w)$ sum to one by construction,
so the equation is steady-state-consistent ($\pi^w=\bar\pi^{au}=\pi^{ss}_{au}$ once slack and the two
error-correction terms are zero). Slack enters with a leading minus on $\kappa_w$ applied to the
**present value** of the unemployment gap, $pv_{u,gap}=(1-\beta_w)\,\tilde u_t+\beta_w\,pv_{u,gap,t+1}$
— the discounted expected sum of current and future gaps (forward jumper under MCE; read off the belief
VAR in production, where its dominant loading on $b_{u,gap}(-1)$, $\approx 0.099$, makes the PV a
discounted fraction of the contemporaneous gap). Trend productivity passes through at weight
$(1-\lambda_w)$, where $\Delta\ln Prod=\Delta\ln\lambda^N$ grows 1:1 with labour-augmenting technology
(Harrod-neutral). Two wage-norm error-corrections disinflate when real wages outran productivity: the
FR-BDF **flow** term $-\lambda_{rw}\,rw\_gap_{t-1}$ (last quarter's real-wage-growth gap) and a **level**
term $-\lambda_{rw,lvl}\,\ln rw^{level}_{t-1}$ that anchors the labour-share level itself (the H1 fix of
§13: without it the labour share is an un-error-corrected I(1) flow). The mining build-phase spillover
is included for completeness but is empirically nil at the 2% mining employment share.

**Table 5.2 — Wage Phillips curve coefficients**

| Parameter | Symbol | Value | t / note | Status | Source |
|---|---|---|---|---|---|
| Own-lag persistence | $\lambda_w$ | 0.356 | live value; constrained-OLS solve returns 0.3858 (plain-OLS unconstrained is negative) | ESTIMATED (constrained; live 0.356) | live model spec (constrained solve `results_wage_phillips_constrained.txt`) |
| CPI-indexation weight | $\gamma_w$ | 0.0 | insignificant / wrong-signed on AENA → dropped | ESTIMATED (zero) | as above |
| Slack slope on $pv_{u,gap}$ | $\kappa_w$ | **351.7** | slope-on-PV normalisation of the ×100 units-correct OLS slope $34.32$ (see below) | ESTIMATED (rescaled) | `results_wage_phillips.txt` |
| Wage-norm EC speed (flow) | $\lambda_{rw}$ | 0.03 | FR-BDF wage norm ($rw\_gap$) | CALIBRATED | — |
| Wage-norm EC speed (level) | $\lambda_{rw,lvl}$ | 0.055 | labour-share LEVEL anchor $\ln rw^{level}$ (§13) | CALIBRATED | — |
| PV discount | $\beta_w$ | 0.98 | — | CALIBRATED | — |
| Inflation-anchor weight | $1-\lambda_w-\gamma_w$ | 0.644 | anchored to $\bar\pi^{au}$ | IMPLIED | — |
| Trend-productivity passthrough | $1-\lambda_w$ | 0.644 | — | IMPLIED | — |
| Mining wage spillover | $\kappa_{spill}$ | 0.3908 | $t=0.64$, nil at $s^n_m=0.02$ | ESTIMATED (insig) | `results_wage_spillover.txt` |
| Shock std | $\sigma(\varepsilon_w)$ | 0.72 | AENA residual | ESTIMATED | as above |

**Data (re-pointed 2026-06-30).** The wage concept is **AENA per employee** — average earnings on the
national-accounts basis, compensation of employees (ABS 5206 A2302915V) divided by employment — a wage
*rate* consistent with the model's ULC and income identities ($N=126$, 1993–2024, constrained OLS).
Two alternatives were tried and rejected: total COE (a wage *bill* — conflates rates with heads) and
the Wage Price Index (produced negative out-of-sample forecasts through the 2022–24 episode; the WPI's
fixed-weight construction also sits outside the national accounts, so a WPI-based $\pi^w$ breaks the
$ulc$ identity the VA-price block consumes). On AENA the plain-OLS unconstrained own-lag is negative
($\lambda_w=-0.11$; `results_wage_phillips.txt`) and the CPI term is insignificant and wrong-signed
($\gamma_w=-0.20$), so the production equation imposes non-negativity (`quadprog`): $\gamma_w=0$ binds at
its lower bound and the constrained solve returns $\lambda_w=0.3858$
(`results_wage_phillips_constrained.txt`), which the live model rounds down to the operative
$\lambda_w=0.356$ (a slightly less persistent, less jumpy wage — raw AENA is near-white at AR(1)
$\approx0.06$). **The earlier draft's
"near-fully CPI-indexed Australian wages" narrative — estimated on the retired WPI construction — is
retracted**: on the national-accounts wage rate there is no estimable CPI indexation, and nominal wages
are anchored to trend inflation $\bar\pi^{au}$ plus productivity, with slack carrying the cyclical
response. That reading is consistent with the flat-WPI/anchored-expectations era after 2013 and with
the RBA evidence of a positive but modest structural slope (Cassidy and Doyle 2018; Bishop and Cassidy
2017); the Fair Work indexation story applies to award floors, a minority of the AENA aggregate.

**The $\kappa_w$ provenance (estimation-anchored, two rescales).** The underlying empirical object is
the OLS slack slope on the *contemporaneous* unemployment gap, $\approx 0.3432$ per percentage point
(significant, $t=-2.09$ on $u^{hat}$; `results_wage_phillips.txt`). Two mechanical steps carry it to the
live coefficient, which multiplies the *fraction-class* **present value** $pv_{u,gap}$. First, the
units-correct fraction-class rescale ($0.01=1$pp): $0.3432\times 100 = 34.32$ — the value the older
drafts stopped at, appropriate only if $\kappa_w$ multiplied the contemporaneous gap. Second, because
the live equation applies the slope to $pv_{u,gap}$, and under the belief companion
$pv_{u,gap}\approx 0.0976\times$ the contemporaneous gap (the companion-simulated PV normalisation, with
the F2 employment-weighted belief-Okun of §9), the slope-on-PV value is
$34.32/0.0976 = \mathbf{351.7}$. This is the same slope-on-PV arithmetic as the FR-BDF convention; the
*economic* slope (34.32 %/q per unit gap, $\approx 0.34$ %/q per pp) is unchanged — only the PV
normalisation moves the printed coefficient. The number appeared to drift across earlier drafts
(34.32 → 125 → 24.5 → 17 → 351.7), but each apparent move was a rescale (contemporaneous-vs-PV,
fraction-vs-percent) or an IRF-target calibration made *inside* an economy that carried two units
defects elsewhere — consumer exchange-rate pass-through running at $\sim$1/100 of its estimate via the
$e$-level seam, and a policy-rule activity leg $\sim$1/100 of its intent (§13, §9.5). With those seams
repaired (2026-07-03) and the belief-Okun re-derived on employment weights (2026-07-04), the estimated
slope is used directly through the transparent PV normalisation: no target-chasing multiplier remains,
and the equation's status is honestly ESTIMATED. Under the repaired economy this delivers a year-ended
CPI trough of about $-0.11$ pp per 100bp tightening in the production regime [GT?] — inside the
empirical RBA band ($-0.1$ to $-0.25$), in the lower half of it, which we regard as the genuine
data-driven answer rather than a stylised "flat Phillips" imposition.

### 5.5 The trend-employment growth aggregate

The extensive margins assemble into trend HEAD-COUNT employment growth, which cumulates into the
natural employment level $\ln N^{star}$:

$$\Delta\ln N^{*,bar}_t = \Delta\ln\overline{pop}_t + \Delta\ln(1-u^*)_t + \Delta\ln lfp^*_t - \lambda_{hyst}\,\sigma_{CES}\,rw\_gap_t. \tag{5.8}$$

Trend head-count = labour force $\times(1-u^*)$ = population $\times$ participation $\times$ employment
rate — all **extensive** margins. Trend hours $\Delta\ln h^*$ is deliberately **excluded** here (it is
intensive — it raises input per worker but no head-count), entering only the CES input level (5.1) and
the sector potentials. The CES real-wage-gap leg is gated OFF by the long-run-neutrality switch
$\lambda_{hyst}=0$ (a mandate, not a default — it is not to be restored), so a transitory nominal shock
leaves no permanent shift in trend employment. This is the labour-supply form of the equation; it
replaces the old output-inverted target
$\Delta\ln N^{*,bar}=\Delta\hat y-\Delta\mathrm{TFP}/(1-\alpha_K)+\Delta\ln\overline{pop}$, which made
trend employment a function of output and TFP rather than of labour supply.

The sector employment legs (mining, public, farm) are thin output-derived cyclical leaves with no PAC.
Each nets out the **full** labour-supply trend so the leaf reverts to zero for any trend shock (the
trend sector head-count lives in $\ln N^{star}$); for the public leg, for example,

$$\ln N^{nmk}_t = \ln N^{nmk}_{t-1} + n_{q,nmk}\big(\Delta\ln Q^{nmk}_t - g_y - \Delta\ln\lambda^N_t - \Delta\ln\overline{pop}_t - \Delta\ln(1-u^*)_t - \Delta\ln lfp^*_t - \Delta\ln h^*_t\big) + (1-n_{q,nmk})\,nmk\_trend_t. \tag{5.9}$$

The leg elasticities are estimated against ABS Labour Account persons and sector GVA:
$n_{q,m}=0.2414$ (mining; $t=2.07$ — low, reflecting capital intensity, with the NEMIN build-phase
accelerator $a^{nem}_3=0.176$ on top), $n_{q,nmk}=0.2538$ ($t=2.93$ — well below the PEER-A unit-elastic
Leontief prior, which is *tested* here not asserted), and the farm Leontief loading $n_{q,ag}=0.25$
(calibrated; a bumper harvest raises yield not head-count). We note a minor vintage discrepancy: the
checked-in `results_mining_employment.txt` reports a re-run slope of $0.2241$ ($t=1.70$) for the
with-constant specification; the live model writes back $0.2414$ ($t=2.07$). The difference has
negligible IRF impact (the mining leg enters the composite at the 2% weight and carries no PAC).

### 5.6 NAIRU in effective labour supply

The trend NAIRU is an exogenous, near-permanent AR(1) deviation,
$u^{*,gap}_t=\rho_{ustar}\,u^{*,gap}_{t-1}+\varepsilon^{ustar}_t$, calibrated $\rho_{ustar}=0.97$
(the HP-trend of the unemployment rate has AR(1) $\approx 0.973$; near-I(1) but $<1$ keeps the state
stationary). For permanent-scenario use the project routes $\rho_{ustar}\to 1$. The single threading
object that puts the NAIRU into labour supply is the log-linearised growth of the employment-rate
factor $(1-u^*)$:

$$\Delta\ln(1-u^*)_t = -\frac{u^{*,gap}_t - u^{*,gap}_{t-1}}{100 - u^*_{ss}},\qquad 100-u^*_{ss}=95.5. \tag{5.10}$$

The $95.5$ denominator is the steady-state employment-rate base ($1/(1-u^*_{ss})$ correction), so a
1pp NAIRU cut is a $+1.047\%$ employment-rate rise that flows into trend head-count (5.8), the CES
input level (5.1) and the sector potentials. The reported NAIRU level is $u^*_{ss}+u^{*,gap}$ with
$u^*_{ss}=4.5$ (RBA $\approx 4.5$; report-only — note the older `results_okun_nairu.txt` writeback of
$6.0$ is stale, inherited from the wage-Phillips-NAIRU framing).

This $(1-u^*)$ device is the key architectural correction. **Two redundant NAIRU channels were
removed** in the same commit. (i) The additive potential shifter $\kappa_{unm}=1-\alpha_{nm}=0.65$ —
deleted, because the NAIRU now moves potential through the CES labour input, not through an additive
term. (ii) The wage-Phillips leg $+\kappa_w\,(u^{*,gap}/100)$ — deleted, because with the NAIRU carried
in $\ln N^{star}$ the gap $\tilde u=-\ln n^{level}$ is *already* NAIRU-relative, so the separate leg was
double-counting. That redundant leg had injected a permanent inflation wedge
($\pi^{au}_{gap}\approx-0.0069$) that fed the real WACC and over-deepened capital; removing it is
bit-identical for every shock other than $\varepsilon^{ustar}$ (where $u^{*,gap}=0$). The $(1-u^*)$
threading is a bespoke AU device: ECB-BASE/ECB-MC carry trend labour and the NAIRU but do not separate
it into an employment-rate growth term — AU does so to keep the NAIRU effect a CES labour-input move.

### 5.7 Long-run coherence: the 1:1 results

The payoff of the four-margin architecture is a set of clean long-run coherence properties: each
permanent supply margin moves GDP by exactly the amount labour-economic accounting predicts, with no
double-counts and no spurious nominal artifacts. These are the model's headline supply numbers.

**Table 5.3 — Permanent supply-shock long-run coherence (production VAR; from the ground-truth manifest)**

| Permanent shock | Long-run real GDP ($\ln Q$) | Coherence verdict |
|---|---|---|
| +1% population ($\varepsilon^{pop\_bar}$) | **+0.991%** (ratio 0.991), per-capita $\approx 0$ | 1:1 $\checkmark$ |
| −1pp NAIRU ($\varepsilon^{ustar}$, $\rho\to 1$) | **+1.05%** (employment-rate +0.0105) | NAIRU → effective supply $\checkmark$ |
| +1% trend hours ($\varepsilon^{hstar}$, $\rho\to 1$) | **+1.000%** | intensive margin 1:1 $\checkmark$ |
| +1% participation ($\varepsilon^{lfpstar}$) | scales to potential | extensive margin $\checkmark$ |
| +1 s.d. TFP ($\varepsilon^{gprod}$) | **+1.068%** ($\approx$1:1, Harrod-neutral) | TFP → GDP 1:1 $\checkmark$ |

The **population** result fixes a genuine prior defect. Before the coherence fix, a permanent +1%
population delivered GDP +0.81%, employment +2.11% (a double-count: the labour-force level appeared in
both the trend $\ln N^{star}$ AND the cyclical $\ln n^{level}$ through the $\hat n$ target) and a
spurious policy rate of +0.48 (the Taylor rule misread the double-counted employment as slack). The fix
was two-fold: drop the population LEVEL from the cyclical target $\hat n$ (so the cycle carries only
deviations, the trend carries the level), and make the sector potentials scale with population. The
result is GDP/all-sectors/employment all $+1.0000$ and per-capita / $u$-gap / rate all $0$ — exactly
balanced growth.

The **NAIRU** result follows mechanically from (5.10): a 1pp NAIRU cut is a $1/0.955=1.047\%$
employment-rate rise, which (with capital following labour 1:1) gives GDP $+1.05\%$, nominal-neutral
and stable out to $t=200$. The **hours** and **participation** results are the intensive and extensive
margins delivering their textbook 1:1 (hours) and labour-force-scaled (participation) effects.

The **TFP** row belongs here too because it is a labour-supply-block property: with labour-augmenting
(Harrod-neutral) technology and the desired-capital-to-output ratio held fixed ($k^*\to 0$), a
permanent TFP rise raises GDP one-for-one with no capital over-accumulation. Figure 5.1 shows the TFP
IRF: GDP climbs to its new $\approx+1\%$ level as capital and employment follow, while the gap and the
policy rate revert to zero — the signature of a supply shock that the system absorbs without permanent
nominal consequences.

![Permanent TFP shock: GDP, capital and employment converge 1:1; gap and rate revert (production VAR).](paper_artifacts/irf_eps_tfp_v3.png)

**Figure 5.1.** Permanent +1 s.d. labour-augmenting TFP shock (production VAR). Real GDP converges to
$\approx+1.07\%$ (Harrod-neutral 1:1); the output gap and policy rate revert to zero, confirming
long-run neutrality of the nominal block and the absence of capital over-accumulation.

All five coherence checks pass the model's three Blanchard–Kahn gates (VAR, HYBRID, full-MCE) and are
verified bit-identical on the *non*-supply dimension of every shock (to $O(10^{-13})$), so the
labour-supply rebuild adds these properties without disturbing the monetary/financial dynamics
documented elsewhere.

### 5.8 The labour-market vacancy / Beveridge buffer-stock block

The linear unemployment identity (5.4) has a structural blind spot that the PEER-A authors flagged in
correspondence: it treats employment as instantly meeting labour demand, so it has no notion of *unmet*
labour demand and nothing prevents the measured unemployment rate from falling through zero in a strong
boom. AU-PAC closes this with a gated **vacancy / Beveridge block**, ported from PEER-A's buffer-stock
labour market. The block layers vacancies, tightness, a matching function and a convex unemployment
floor onto the existing all-gaps core; economically, it lets excess labour demand be absorbed into
*vacancies* rather than negative unemployment, and it gives the reported rate the convex asymmetry the
data show near full employment.

The block is compiled behind a preprocessor switch `BEVERIDGE` with two variants: `1` is a
Diamond–Mortensen–Pissarides search-and-matching layer with free-floating vacancies, and **`2` is the
PEER-A buffer-stock layer, which is the DEFAULT and the recommended production setting**. We document
variant 2. Its central design property is that it is **recursive at its two activation knobs' default of
zero** ($\kappa_\theta=b_{fill,n}=0$): none of its objects feed back into the core, so with the knobs
off the model is **bit-identical** to the pre-block AU-PAC in every regime. This is verified directly —
the three Blanchard–Kahn gates (VAR, HYBRID, full-MCE) all PASS with the block on, the 100bp monetary
IRF is unchanged, and the estimation vintage reproduces exactly. The block therefore adds only
diagnostic vacancy/tightness/convex-$u$ objects until a knob is deliberately turned on, which is why the
IRF and coherence results of the preceding sections are unaffected by it.

**Target then dynamics.** The block's long-run object is the equilibrium vacancy rate. Its gap moves
down the Beveridge curve with the NAIRU: a higher structural unemployment rate is a slacker matching
environment, hence fewer equilibrium vacancies,

$$vstar^{gap}_t = -b_{ev,slope}\,u^{*,gap}_t. \tag{5.11}$$

Cyclical (non-NAIRU) shocks leave $u^{*,gap}=0$ and hence $vstar^{gap}=0$. Around that equilibrium,
actual vacancies are **unmet labour demand** — the shortfall of filled employment $\ln n^{level}$ below
the notional demand $\hat n$ (the employment-ECM target of §5.3), scaled by a buffer coefficient:

$$v^{gap}_t = vstar^{gap}_t + \kappa_{buf}\,\big(\hat n_t - \ln n^{level}_t\big) + \varepsilon^v_t. \tag{5.12}$$

This is PEER-A's "labour demand = employment + net vacancies" accounting, in gap form: a contraction
pulls desired employment $\hat n$ below actual, so $v^{gap}$ falls — the correct cyclical (pro-cyclical
vacancy) sign, obtained structurally rather than through a free vacancy AR (which in variant 1 can flip
sign through its real-wage job-creation term). Because $\hat n$ and $\ln n^{level}$ are lag-determined,
(5.12) is Blanchard–Kahn-safe in the backward regimes.

Tightness is the (log) vacancy-to-unemployment ratio, and unemployment is measured as a log count
scaled off the rate gap (the labour force is approximately fixed at cyclical frequency):

$$\theta^{gap}_t = v^{gap}_t - \hat u^{bev}_t,\qquad \hat u^{bev}_t = \frac{\tilde u_t}{u^*_{ss}/100}. \tag{5.13}$$

A Cobb–Douglas matching function $m\,U^{\xi}V^{1-\xi}$ then splits tightness into the two matching-rate
gaps — the worker job-finding rate rises with tightness, the firm vacancy-filling rate falls with it:

$$f^{gap}_t = (1-\xi_{match})\,\theta^{gap}_t,\qquad q^{gap}_t = -\xi_{match}\,\theta^{gap}_t. \tag{5.14}$$

Finally, the report-only measured unemployment **level** is the convex, floored-at-zero transform of the
gap around the reported NAIRU level $nairu^{rep}_t=u^*_{ss}+u^{*,gap}_t$ (introduced in the notation
block and §5.6). Writing $nairu^{rep}_t$ for that base, the measured level is

$$u^{bev}_{meas,t} = nairu^{rep}_t\,\exp\!\big(100\,\tilde u_t/nairu^{rep}_t\big), \tag{5.15}$$

which is what delivers the near-full-employment asymmetry.

Near the steady state $u^{bev}_{meas}\approx nairu^{rep}+\text{gap}$, so it coincides with the linear
rate; the convexity (and the zero floor) bind only away from steady state, and only at solution order
$\ge 2$ or under an occasionally-binding treatment — at the first-order solve used for the IRFs it
linearises, which is another reason the reported dynamics are unchanged.

**The two feedback knobs.** The block touches the core only through two channels, both OFF by default.
The first adds labour-market tightness to the wage curve, $+\kappa_\theta\,\theta^{gap}_t$ in (5.7): a
tight market raises wages beyond the pure $u$-gap slack. The second adds the vacancy-filling gap to the
employment ECM, $+b_{fill,n}\,q^{gap}_{t-1}$: when filling is hard (a tight market, $q^{gap}<0$) hiring
slows, excess demand is held as vacancies, and unemployment volatility is **buffered** — the PEER-A
near-full-employment mechanism. Both enter with a lag or contemporaneously with a zero default, so at
$\kappa_\theta=b_{fill,n}=0$ there is no loop and no IRF change; a small positive $b_{fill,n}$ activates
the buffer smoothly (e.g. $b_{fill,n}=0.10$ roughly halves the +100bp monetary unemployment response at
order one).

**Estimation.** The block is estimated on ABS 6354 Job Vacancies (sourced via the OECD/FRED mirror
`LMJVTTUVAUQ647S`, the ABS SDMX API being unreachable at build time), with ABS 6202 unemployment and
employment, HP(1600)-detrended over 1993Q1–2023Q4 (the 2008Q3–2009Q3 survey-suspension window dropped
and COVID dummied; `estimate_beveridge.m`, `results_beveridge.txt`).

**Table 5.4 — Beveridge / vacancy block (variant 2, buffer-stock; `results_beveridge.txt`)**

| Parameter | Symbol | Value | t / note | Status | Source |
|---|---|---|---|---|---|
| Beveridge slope ($vstar$ vs NAIRU) | $b_{ev,slope}$ | 0.188 | se 0.009 (trend-$R^2$ 0.79; full-sample slope $-0.194$, $t=-18.4$) | ESTIMATED | ABS 6354 / 6202 HP-trend |
| Buffer scale (unmet demand) | $\kappa_{buf}$ | 4.13 | $t=3.3$ (ex-COVID 6.44, $t=4.8$) | ESTIMATED | cyclical ln-vacancy gap |
| Vacancy-gap persistence (v1 ref) | $\rho_v$ | 0.674 | AR(1) of HP-vacancy gap | ESTIMATED (v1) | as above |
| Vacancy innovation std | $\sigma(\varepsilon^v)$ | 0.089 | — | ESTIMATED | as above |
| Matching elasticity on $U$ | $\xi_{match}$ | 0.50 | Petrongolo–Pissarides prior | CALIBRATED | hires-flow data unavailable |
| Filling-friction knob | $b_{fill,n}$ | 0 | reduced-form $-1.51$ is *not* the structural friction | CALIBRATED (off) | see below |
| Tightness→wage knob | $\kappa_\theta$ | 0 | activation knob | CALIBRATED (off) | — |

**Why $b_{fill,n}$ is not identified by the reduced form.** The natural regression — quarterly
employment growth on the lagged filling gap $q^{gap}_{t-1}$ — returns a large negative coefficient
($-1.51$, se 0.45, $t=-3.3$). It is tempting to plug this in, but it is the **wrong object**: it
measures *procyclicality*, not the structural filling friction. Vacancy-filling is hard precisely when
the market is tight, which coincides with strong hiring and employment *growth*, so the reduced-form
covariance conflates the friction with the cycle. Cleanly identifying the structural coefficient needs
matching-flow (gross-hires) data that Australia does not publish, so we set $b_{fill,n}=0$ (leaving the
block recursive) and treat any positive value as a scenario knob rather than an estimate. The
$-1.51$ is emphatically **not** to be used. Likewise $\xi_{match}=0.50$ is the standard
Petrongolo–Pissarides calibration, not an AU estimate, because the same hires-flow data are missing.

**PEER-A placement.** PEER-A itself carries an equilibrium vacancy rate $v^*$ (a logistic trend evaluated
at $u=u^*$) and defines labour demand as employment plus net vacancies, but it has **no explicit
matching function** — job-finding is implicit through long-term-unemployment exit rates. AU-PAC ports
the buffer-stock structure and its $v^*$-plus-vacancy-in-labour-demand identity (5.11)–(5.12) faithfully,
and adds the explicit Cobb–Douglas matching layer (5.14) that PEER-A leaves implicit. The new block
introduces the variables $v^{gap},\theta^{gap},f^{gap},\hat u^{bev},u^{bev}_{meas}$ (plus
$vstar^{gap},q^{gap}$ in variant 2), the shock $\varepsilon^v$, and the parameters above; none disturbs
the 405/92/668 core dimensions' pre-block dynamics because the block is recursive.

The block also anchors the model's **optimal-control unemployment floor** (discussed with the forecast
tooling, §17): the same convex-$u$ / buffer logic is what lets a boom's excess demand be absorbed into
vacancies rather than a negative rate, and the order-1 solve's linearity is why the floor is enforced
there as an occasionally-binding constraint in the policy optimisation rather than through the model's
expectations.

### 5.9 Reference-model placement and limitations

The employment PAC (5.5) is the wp1044 form; AU differs in a $\approx 7\times$ faster ECM speed
($b^n_0=0.50$ vs 0.07) and in finding the deep lags and contemporaneous accelerator insignificant. The unemployment-accounting
identity (5.4) is FR-BDF §4.5.1. The four-margin effective-supply architecture takes its
extensive/intensive logic from PEER-B (industry labour with population; housing land with population;
efficiency with labour efficiency) and its demographic / stochastic participation decomposition from
PEER-A, whose U−NAIRU wage Phillips AU reaches via $\tilde u$ already being NAIRU-relative rather than
through a separate term. FR-BDF itself has an exogenous labour-force trend with no cyclical
participation; AU adds the cyclical $lfp^{gap}$ / $h^{gap}$ leaves on top.

We close with the honest limitations. The PAC, the wage-Phillips indexation weights, and the sector
employment elasticities are estimated and significant. The slack slope $\kappa_w=351.7$ is an estimated
(twice-rescaled) transform of a significant estimate ($\approx 0.34$ %/q per pp), defensible but
regime-dependent through its PV normalisation. The four slow-moving trend states — NAIRU, participation,
hours persistences and their innovation variances — are calibrated against RBA/Treasury and HP-trend
anchors and flagged for a data-backed ABS-6202 refresh; they are the least-identified part of the block.
The cyclical participation feedback ($\phi_{lfp}=0.50$, $\alpha_{lfp,u}=-0.15$) is calibrated small
because the Australian participation cycle is weak and COVID-dominated in-sample. The Beveridge block's
two activation knobs ($\kappa_\theta$, $b_{fill,n}$) are held at zero by default and its identified
buffer-filling coefficient is not the structural friction (§5.8). None of this undermines the block's
contribution — the coherent four-margin supply side, its 1:1 long-run properties, and the convex
unemployment floor — but the trend variances should be read as architecture placeholders rather than
estimates.


`\clearpage`{=latex}

------

**Part III — Domestic demand**

------

## 6. Household consumption, income, and wealth

Real private consumption is the dominant private-demand channel feeding the AU-PAC output
gap, and the block that this draft has restructured most heavily. The pre-2026 specification
anchored consumption to a single permanent-income state and routed any wealth effect through
a short-run term; the rebuild instead places **wealth and the three household income sources
in the I(1) cointegrating *target***, the ECB-MC `DE_HH_OCOR` form, so that wealth now
carries a genuine long-run marginal propensity to consume (MPC) for the first time, while the
short-run polynomial-adjustment-cost (PAC) equation carries three hand-to-mouth income legs.
Consumption is one of the two surviving "discounting" PAC blocks (the other is housing
investment, §8): the level $\ln C$ error-corrects toward an I(1) OCOR target, with a forward
PAC expectation term and a growth-neutrality correction.

This chapter follows the block's own logic. §6.1 gives the wealth-anchored OCOR target
$\hat c$; §6.2 the short-run PAC level equation and its three hand-to-mouth legs (and the two
demoted/retired short-run terms); §6.3 the permanent-income block; §6.4 the three estimated
income-source gap processes; §6.5 the composite net-equity wealth gap and the
stock-flow-consistent (SFC) saving$\to$wealth loop; §6.6 the terms-of-trade income channel;
§6.7 the signature wealth$\to$consumption impulse responses. Throughout, the model objects
are named, not numbered to source lines, and every coefficient is flagged
**E**stimated / **I**mposed-theory / **C**alibrated.

### 6.1 The wealth-anchored OCOR cointegrating target

Desired consumption $\hat c_t$ is the I(1) cointegrating object the level $\ln C$
error-corrects toward. It is an AR(1) in permanent income (the aggregate potential-output
cycle gap, net of the own-production-G slice), the user-cost real-rate pair, the
disposable-income ratio and the PAYG tax wedge, **plus the new wealth and income-source
legs**:

$$\hat c_t = \rho^{c}_{aux}\hat c_{t-1} + a_{c,y}\big(\ln Q^{N}_{cyc,t-1}-\ln Q^{N}_{g,t-1}-\phi_{fo}w^{QN}_{m}\ln Q^{N}_{m,cyc,t-1}\big) + a_{c,i}\tfrac{\tilde\imath_{t-1}}{100} + a_{c,\pi}\tfrac{\tilde\pi^{au}_{t-1}}{100} + a_{c,u}\tilde u_{t-1} + a_{c,yh}\widehat{yh}_{t-1} + a_{c,PAYG}\tau^{PAYG}_{gap,t-1} \tag{6.1}$$
$$\qquad + \underbrace{a_{c,w}\,wealth^{gap}_{t-1} + \beta_{cl}\widehat{wt}^{H}_{t-1} + \beta_{ct}\widehat{tr}^{H}_{t-1} + \beta_{cp}\widehat{prop}^{H}_{t-1}}_{\text{ECB-MC OCOR wealth + income legs}} + \varepsilon^{var\_c}_t.$$

Here $\tilde\imath$ and $\tilde\pi^{au}$ are the policy-rate and inflation gaps (in percent,
deflated to fractions by $/100$); they enter as the user-cost real-rate pair
$a_{c,i}=-a_{c,\pi}=-0.48$. The income base is the aggregate potential-output cycle gap of the
five-way GVA partition, net of two slices: the own-production government slice
$\ln Q^{N}_{g}$ (a balanced-budget stand-in) and the **foreign-owned mining slice**
$\phi_{fo}w^{QN}_{m}\ln Q^{N}_{m,cyc}$, with $\phi_{fo}=0.70$ the foreign-ownership share of
mining equity and $w^{QN}_{m}=0.118$ mining's GVA weight. The mining netting is a GDP$\ne$GNI
correction: a mining cycle that accrues to foreign owners is not domestic permanent income, so
it is stripped from the consumption anchor (the same foreign-ownership mute that makes the
terms-of-trade channel of §6.6 tiny). $\widehat{yh}$ is the disposable-income ratio gap of
§6.3; $wealth^{gap}$ the composite net-worth gap of §6.5; and
$\widehat{wt}^{H},\widehat{tr}^{H},\widehat{prop}^{H}$ the labour/transfer/property income
gaps of §6.4.

**Additive gap form (not the ECB normalisation).** The wealth and income legs are entered in
*additive gap-space form*, not the ECB-MC degree-1 $(\text{income}-\text{wealth})$
normalisation. In AU-PAC every term is already a detrended, steady-state-zero deviation, so
the ECB subtraction is unnecessary and would entangle the wealth sign: a net loading
$a_{c,w}-\sum\beta<0$ would flip the wealth$\to$target response negative. The additive form
gives wealth a clean positive loading with an **effective long-run cointegrating MPC of
$a_{c,w}/(1-\rho^{c}_{aux})=0.05/0.419\approx 0.12$** — the first time wealth carries a
genuine LR cointegrating MPC in AU-PAC.

The permanent-income elasticity $a_{c,y}$ and the disposable-income leg $a_{c,yh}$ are both
set to the **unit value $1-\rho^{c}_{aux}=0.419$**, imposing the FR-BDF/ECB unit
permanent-income elasticity. The disposable-income leg is the one substantive correction in
this revision relative to the old paper: it was previously calibrated to $0.10$ on the belief
that the unit value broke Blanchard–Kahn; the unit value is now deployed (the BK objection
was an artefact of a prior break, since resolved). The wealth anchor $a_{c,w}=0.05$ is
calibrated to the RBA's housing-wealth MPC and is weakly identified; the labour and transfer
permanent-income legs $\beta_{cl}=0.03,\;\beta_{ct}=0.02$ are small and calibrated (large
betas sign-flip the monetary IRF), and the property leg $\beta_{cp}$ is dropped to zero
(wrong-signed and insignificant on AU data). Table 6.1 collects the target coefficients.

**Table 6.1: OCOR target $\hat c$ coefficients (eq. 6.1)**

| Symbol | Value | Role | Status |
|---|---|---|---|
| $\rho^{c}_{aux}$ | 0.581 | target AR(1) persistence | C (E-SAT-anchored) |
| $a_{c,y}$ | 0.419 | permanent-income elasticity ($=1-\rho^{c}_{aux}$) | I (theory unit) |
| $a_{c,i}$ | $-0.48$ | user-cost rate leg ($=-a_{c,\pi}$) | I (FR-BDF/wp1044 $\alpha_1=-1.15$) |
| $a_{c,\pi}$ | $+0.48$ | user-cost inflation leg | I |
| $a_{c,u}$ | 0.0 | $u$-gap leg (off, tautological) | C |
| $a_{c,yh}$ | **0.419** | disposable-income leg (unit $=1-\rho^{c}_{aux}$) | I (theory unit) |
| $a_{c,PAYG}$ | $-0.1$ | PAYG tax wedge | C |
| $a_{c,w}$ | **0.05** | wealth anchor (eff. LR MPC $\approx 0.12$) | C (RBA MPC; weakly id.) |
| $\beta_{cl}$ | 0.03 | labour permanent-income leg | C (small; large $\beta$ flips IRF) |
| $\beta_{ct}$ | 0.02 | transfer leg | C (small) |
| $\beta_{cp}$ | 0.0 | property leg DROPPED | data-rejected (wrong-signed/insig) |

A belief-seam caveat is worth stating once. The *realised* target law (6.1) loads the new
wealth/income gaps, but the belief companion `var_c` that supplies the forward PAC expectation
does **not** — only the labour-income gap is promoted to a belief-companion state (see §3),
while the wealth composite and the transfer/property gaps enter the realised laws only. This
is the documented realised-vs-belief seam: it mirrors the pre-existing asymmetry whereby
$\hat c$ already loads the I(1) potential-output cycle that the belief omits, and it means the
frozen PAC $h$-vectors required no regeneration when the arc was added.

### 6.2 The short-run PAC level equation with three hand-to-mouth legs

The cyclical consumption level $\ln C^{lev}$ (the PAC level object;
$\ln C=\ln C^{*}+\ln C^{lev}$) error-corrects toward the OCOR target and carries three
hand-to-mouth (liquidity-constrained) income legs — one for each ECB-MC household income
source — plus a growth-neutrality correction:

$$\Delta\ln C^{lev}_t = b^c_0\big(\hat c_{t-1}-\ln C^{lev}_{t-1}\big) + b^c_1\Delta\ln C^{lev}_{t-1} + pac\_exp_c + b^c_2\tfrac{\tilde\imath_{t-1}}{100} + b^c_3\hat y^{au}_t + \alpha_{c,r}\,pv^{rlh}_t \tag{6.2}$$
$$\quad + \underbrace{b_{HtM}\big(\widehat{wt}^{H}_t-\hat y^{au}_t\big) + b_{HtM,tr}\big(\widehat{tr}^{H}_t-\hat y^{au}_t\big) + b_{HtM,pr}\big(\widehat{prop}^{H}_t-\hat y^{au}_t\big)}_{\text{three HtM income-source legs}} + \alpha_{c,w}\,wealth^{gap}_t + \kappa_{c,gn}\big(\Delta\ln y^{*}_{t-1}-g_y\big) + \varepsilon^c_t.$$

Consumption growth error-corrects at speed $b^c_0$, plus a $\Delta c$ lag, the PAC forward
term $pac\_exp_c$, a short-run rate term, an output-gap accelerator $b^c_3\hat y^{au}$, and
three hand-to-mouth income legs each entered *net of the output gap* so they vanish when the
income source merely tracks output. The closing term $\kappa_{c,gn}(\Delta\ln y^{*}-g_y)$ is
a growth-neutrality correction on deviations of potential-output growth from the balanced
path $g_y$; it replaces the retired $b_{PAC,c}\Delta\bar y_{gap}$ term of the old paper.

**Two short-run terms are economically dead.** The forward-summed real-lending-rate channel
$\alpha_{c,r}\,pv^{rlh}$ is **demoted to $\alpha_{c,r}=0$** (it was the dominant amplifier
that made full-MCE consumption explode; ECB-(RE)BASE diagnose that their consumption block
carries *no* direct real-rate term, which is precisely why their full/hybrid MCE dampens
rather than amplifies). With $\alpha_{c,r}=0$ the real rate reaches consumption only through
the user-cost legs of the OCOR target and through the wealth/income arc — the ECB-MC routing.
The short-run wealth term $\alpha_{c,w}\,wealth^{gap}$ is **retired to zero**: wealth was
moved entirely into the OCOR target (§6.1), and keeping a short-run leg *and* the target leg
would double-count the channel. Both symbols survive in the code for staging continuity but
multiply their arguments by zero. The $pv^{rlh}$ object — the discounted PV of the
real-lending-rate gap, defined with the consumption discount factor $\beta_c=0.95$ — remains
one of the financial forward jumpers that *are* active under the HYBRID and full-MCE regimes
(§3, §7), where it is kept on the VAR belief in HYBRID.

The forward PAC expectation $pac\_exp_c$ is the frozen belief-VAR literal under the production
and HYBRID regimes; under full-MCE it is the hand-rolled $m=1$ MCE-PAC recursion
$pac\_exp_{c,t}=-(b^c_0-1)\beta_{pac}\,pac\_exp_{c,t+1}+b^c_0(\hat c_t-\hat c_{t-1})$ (a native
trend-component PAC on the I(1) target is architecturally blocked; see §3).

**Table 6.2: Short-run PAC coefficients (eq. 6.2), AU deployed vs FR-BDF wp1044**

| Symbol | AU value | wp1044 FR | t / N | Status |
|---|---|---|---|---|
| $b^c_0$ (ECM speed on $\hat c-\ln C$) | **0.2006** | 0.29 | t = 2.92, N = 108 (re-transcribed 2026-07-03, current data chain) | E (SE 0.069) |
| $b^c_1$ ($\Delta c$ lag) | 0.0100 | 0.17 | raw $-0.120$, t $=-1.40$ | E$\to$clamped (floor) |
| $b^c_2$ (SR rate semi-elast.) | $-0.71$ | — | — | C |
| $b^c_3$ (output-gap accelerator) | 0.0265 | $-1.07$ | raw 0.0098, t = 0.13 | E (AU not identified) |
| $\alpha_{c,r}$ (real-rate Euler, fwd PV) | **0** | $-1.15$ | (was $-0.95$ calibrated) | demoted — MCE amplifier |
| $\alpha_{c,w}$ (SR wealth) | **0** | — | — | retired (moved to $\hat c$) |
| $b_{HtM}$ (labour HtM MPC) | 0.32 | 0.32 | AU $b_3$ t = 0.35 (insig) | I (wp1044 anchor) |
| $b_{HtM,tr}$ (transfer HtM MPC) | 0.05 | — | — | C |
| $b_{HtM,pr}$ (property HtM MPC) | 0.05 | — | — | C (single-eq insig) |
| $\kappa_{c,gn}$ (growth-neutrality) | 0.0608 | — | — | C/minted |
| $R^2$ (AU L2 iterative OLS, N=103) | 0.819 | 0.95 | — | — |

Three findings stand out. First, **$b^c_0$ is the closest-to-France ECM speed of any AU
block** (0.20 deployed; 0.23 in the standalone L2 OLS layer, against FR-BDF's 0.29) — the one
block where AU's adjustment speed is *not* several times faster than France's, which validates
the wp1044 PAC framework for consumption specifically. Second, the hand-to-mouth impact terms
are **not identified** on AU data ($b^c_3$: raw 0.0098, t = 0.13; the standalone $b_2$ HtM
level-differential coefficient came back 0.026, t = 0.35), because the AU sample lacks the
wages-plus-transfers level-differential variation that pins down hand-to-mouth dynamics; the
labour MPC is therefore *imposed* at the wp1044 anchor $b_{HtM}=0.32$, with the transfer and
property legs small calibrated refinements on top. Third, the forward real-rate sensitivity
was historically identified in the right neighbourhood — the free standalone estimate gives a
reduced-form $\alpha_1\cdot\chi=-1.27$ against France's $-1.15$ — but the deployed model
nonetheless *demotes* this short-run channel to zero to match ECB-MC and de-amplify the
forward regimes.

### 6.3 The permanent-income block

The disposable-income-to-output ratio gap $\widehat{yh}$ is a belief-companion AR(1) driven
by the output and unemployment gaps,

$$\widehat{yh}_t = \rho^{yh}_{aux}\widehat{yh}_{t-1} + a_{yh,y}\hat y^{au}_{t-1} + a_{yh,u}\tilde u_{t-1} + \varepsilon^{var\_yh}_t, \tag{6.3}$$

with $\rho^{yh}_{aux}=0.93$, $a_{yh,y}=0.12$, $a_{yh,u}=-0.07$ (all calibrated, E-SAT). It
feeds the OCOR target directly (via $a_{c,yh}$) and a forward present value

$$pv^{yh}_t = (1-\beta_c)\widehat{yh}_t + \beta_c\,\mathrm{E}_t\big[pv^{yh}_{t+1}\big], \tag{6.4}$$

the discounted PV of the disposable-income ratio gap (the permanent-income object, discount
$\beta_c=0.95$). The PV in turn drives the *reporting-only* consumption trend
$\Delta\bar c^{*}=\kappa_{inc}\Delta pv^{yh}+\ldots$ with a **unit MPC on permanent income**,
$\kappa_{inc}=1.0$ (the FR-BDF unit-MPC theory target), plus a PAYG drag. This trend accumulates into
$\ln C^{*}$ and so reaches the *reported* level $\ln C=\ln C^{*}+\ln C^{lev}$; it does not enter the
gap dynamics, which run entirely through $\ln C^{lev}$. **The debt-service ($\alpha_{DSR}$) and
deposit-income ($\alpha_{dep}$) cash-flow legs were moved out of this reporting trend and into the
live short-run PAC $\Delta\ln C^{lev}$ on 2026-07-03** (deep-review M1), so the mortgage cash-flow
channel now genuinely reaches GDP. The debt-service drag is right-signed but insignificant
($\alpha_{DSR}=-0.1006$, t $=-0.38$) and is written back verbatim; the $\alpha_{dep}=0.05$
deposit-interest-income leg (savers' MPC below borrowers') caps the borrower drain.

### 6.4 The three household income sources

The OCOR target and the hand-to-mouth legs both read three real income-source gaps — the
AU-PAC counterparts of the ECB-MC household-income decomposition (labour `DINL`, transfer
`DINT`, property `DINP`). Each is a stationary, steady-state-zero AR(1) with cyclical and
policy forcing:

$$\widehat{wt}^{H}_t = \rho_{wtH}\widehat{wt}^{H}_{t-1} + \alpha_{wtH,y}\hat y^{au}_{t-1} + \alpha_{wtH,u}\tilde u_{t-1} + \alpha_{wtH,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{wtH}_t \quad\text{(labour)}, \tag{6.5}$$
$$\widehat{tr}^{H}_t = \rho_{tr}\widehat{tr}^{H}_{t-1} + \alpha_{tr,u}\tilde u_{t-1} + \alpha_{tr,\tau}\tau^{PAYG}_{t-1} + \varepsilon^{tr}_t \quad\text{(transfers)}, \tag{6.6}$$
$$\widehat{prop}^{H}_t = \rho_{prop}\widehat{prop}^{H}_{t-1} + \alpha_{prop,y}\hat y^{au}_{t-1} + \alpha_{prop,ph}ph^{gap}_{t-1} + \alpha_{prop,i}\tfrac{\tilde\imath_{t-1}}{100} + \alpha_{prop,com}\tfrac{pcom^{lev}_{t-1}}{100} + \varepsilon^{prop}_t \quad\text{(property)}. \tag{6.7}$$

Labour income is procyclical and reduced by the PAYG wedge; transfers are *counter*cyclical
(unemployment up $\to$ benefits up); property income (dividends + imputed rent + net interest)
rises with output, the house-price gap, the rate (net interest), and now the observed
commodity price level (the ToT channel of §6.6). The **property-income process is
estimated** on the ABS 5206 Household Income Account: persistence $\rho_{prop}=0.644$
(t = 7.2) and the housing/rent-valuation loading $\alpha_{prop,ph}=0.256$ (t = 3.0,
significant) are AU-estimated; the cyclical loading $\alpha_{prop,y}=0.377$ is weak (t = 1.1)
and the interest-income loading $\alpha_{prop,i}=0.50$ is held conservative. The labour and
transfer processes are calibrated.

**Table 6.3: Household income-source gap processes (eqs. 6.5–6.7)**

| Source | Persistence | Forcing coefficients | Status |
|---|---|---|---|
| Labour ($\widehat{wt}^{H}$) | $\rho_{wtH}=0.50$ | $\alpha_{wtH,y}=0.50$, $\alpha_{wtH,u}=0.30$, $\alpha_{wtH,\tau}=-0.40$ | C (W8a) |
| Transfers ($\widehat{tr}^{H}$) | $\rho_{tr}=0.50$ | $\alpha_{tr,u}=0.30$, $\alpha_{tr,\tau}=-0.40$ | C |
| Property ($\widehat{prop}^{H}$) | $\rho_{prop}=0.644$ (t = 7.2) | $\alpha_{prop,y}=0.377$ (t = 1.1); $\alpha_{prop,ph}=0.256$ (t = 3.0, **sig**); $\alpha_{prop,i}=0.50$; $\alpha_{prop,com}=0.01$ | E (property) + C |

### 6.5 The composite net-equity wealth gap and the SFC loop

The OCOR wealth leg reads a stationary, $\rho_w$-smoothed composite of the in-model wealth
gaps (the ECB-MC total net worth $\text{TWR}=\text{FWN}+\text{HWN}$), now **net of mortgage
debt**:

$$wealth^{gap}_t = \rho_w\,wealth^{gap}_{t-1} + (1-\rho_w)\big(\kappa_{ph}ph^{gap}_{t-1} - \kappa_{debt}\,d2y^{gap}_{t-1} + \kappa_{fw}fwstock^{gap}_{t-1} + \kappa_{nfa}nfa^{gdp}_{t-1}\big). \tag{6.8}$$

The net worth is housing ($\kappa_{ph}=1.00$) **minus mortgage debt**
($-\kappa_{debt}\,d2y^{gap}$, $\kappa_{debt}=0.3\approx$ 30% of housing value) plus financial
wealth ($\kappa_{fw}=0.50$) plus external NFA ($\kappa_{nfa}=0$, off). The
$-\kappa_{debt}\,d2y^{gap}$ term is **new to this revision** (the 2026 mortgage-debt/leverage
block, §8): a debt-financed housing boom now raises *net* wealth less than it raises gross
house values, so consumption responds to the equity, not the asset. The external NFA leg is
permanently off — a direct NFA$\to$consumption leg is reversion-unsafe (the NFA accumulator
shifts permanently under shocks, breaking the gap-reversion gate) and AU-data-rejected; the
faithful ECB external channel is *indirect*, via net-interest income through $\alpha_{prop,i}$
in the property-income process (6.7).

The arc is closed by a stock-flow-consistent saving$\to$wealth loop. The household saving-rate
gap is disposable-income gaps minus the consumption gap (ECB-MC $\text{GSN}=\text{DIN}-\text{CON}$),

$$s^{H}_{gap,t} = w^{sav}_{L}\widehat{wt}^{H}_t + w^{sav}_{T}\widehat{tr}^{H}_t + w^{sav}_{P}\widehat{prop}^{H}_t - c^{share}_{sav}\ln C^{lev}_t, \tag{6.9}$$

and the financial-wealth *stock* gap is its revalued lag plus the saving inflow,

$$fwstock^{gap}_t = \rho_{fw}fwstock^{gap}_{t-1} + \alpha_{fw,y}\hat y^{au}_{t-1} + \alpha_{fw,i}\tfrac{\tilde\imath_{t-1}}{100} + \omega_{sav}\,s^{H}_{gap,t-1} + \varepsilon^{fw}_t. \tag{6.10}$$

The financial-wealth stock dynamics are **estimated** on the ABS 5232 household financial-asset
stock (series A83722657A, HP(1600) real gap; `estimate_fin_wealth_layerB`, Reg 2): persistence
$\rho_{fw}=0.802$ (t = 13.7) and the rate loading $\alpha_{fw,i}=-0.675$ (t $=-2.56$,
significant) — financial wealth *falls* with the policy rate via equity/bond revaluation,
which is the **wealth channel of monetary policy**. The saving inflow $\omega_{sav}=0.10$ is
deliberately small: per-quarter valuation moves dwarf saving flows, so saving is the slow
secular accumulation and the stock reverts at the valuation root $\rho_{fw}=0.802$
(reversion-safe in both regimes). A root-0.95 saving-dominated accumulator was tested and
*rejected* (saving rises in downturns, so a saving-dominated stock would rise under
tightening — wrong sign, plus a slow tail that broke HYBRID reversion).

**Table 6.4: Composite wealth gap and SFC stock (eqs. 6.8–6.10)**

| Symbol | Value | Role | Status |
|---|---|---|---|
| $\rho_w$ | 0.90 | wealth-stock smoothing | C |
| $\kappa_{ph}$ | 1.00 | housing weight (HWN) | C |
| $\kappa_{debt}$ | **0.3** | mortgage-debt subtraction (NET equity) | C ($\approx$30% of housing) |
| $\kappa_{fw}$ | 0.50 | financial weight (FWN) | C |
| $\kappa_{nfa}$ | 0.00 | external NFA weight (OFF) | data-rejected, reversion-unsafe |
| $\rho_{fw}$ | 0.802 (t = 13.7) | fin-wealth persistence | E (ABS 5232 A83722657A; `estimate_fin_wealth_layerB` Reg 2) |
| $\alpha_{fw,i}$ | $-0.675$ (t $=-2.56$) | wealth falls with rates | E (sig; same Reg 2) |
| $\alpha_{fw,y}$ | 0.10 | procyclical fin-wealth | C |
| $\omega_{sav}$ | 0.10 | saving inflow into stock | C (small) |
| $w^{sav}_{L}/w^{sav}_{T}/w^{sav}_{P}$ | 0.899 / 0.152 / 0.129 | GDI income shares | C (ABS 5206) |
| $c^{share}_{sav}$ | 0.88 | consumption share of GDI | C ($=1-$ saving ratio) |

A name-collision caveat is documented in the methodology-evolution appendix: the symbol
`kappa_debt` was historically assigned both the housing net-equity weight (0.3, eq. 6.8) and
the fiscal debt-stabilising transfer-rule speed (0.05), with Dynare's last-wins rule silently
forcing both to 0.3. The fix renames the fiscal speed `kappa_debt_fiscal=0.05`, restoring the
distinct debt-stabilising leg; because the fiscal block is report-only, all headline IRFs are
bit-identical across the fix. (The current model carries 405 endogenous variables, 92
structural shocks and 668 parameters.)

### 6.6 The terms-of-trade income channel: live, but tiny

The old paper concluded that the household terms-of-trade income channel was *dead*
($\lambda_{toti}=0$): a re-estimation in matched form found a coefficient statistically
indistinguishable from zero and, if anything, wrong-signed. That finding stands, but the
channel was *rebuilt* in a more faithful place. Rather than a direct
$\lambda_{toti}\,tot_{gap}$ term in the consumption-growth equation (an output-gap-conditioned
phantom), the windfall now routes through the **property-income gap** (6.7) via the observed
commodity price level: $\alpha_{prop,com}\,pcom^{lev}/100$, with $\alpha_{prop,com}=0.01$
(estimated small/weak). A commodity windfall lifts domestic dividends $\to$ property income
$\to$ consumption. The channel is therefore **present and economically tiny**, not dead — a
structural fact, not a nuisance: Australia's mining sector is roughly 70–80% foreign-owned and
import-heavy, so the export windfall largely leaks abroad rather than recycling to households
(consistent with PEER-A's foreign-ownership mute). This is why the property OCOR leg is dropped
($\beta_{cp}=0$) and the property hand-to-mouth MPC held to $b_{HtM,pr}=0.05$: the property
*income process* is live, but its consumption pass-through is minimal. Representative-agent
Australian DSGEs that assume a domestic resource owner over-state this channel; the honest AU
estimate is a small positive $\alpha_{prop,com}$, not a calibrated-up $\lambda_{toti}$.

### 6.7 Signature dynamics: the wealth$\to$consumption arc

The block's signature is the **house-price$\to$wealth$\to$consumption$\to$output** arc, the
load-bearing reason consumption now carries a long-run wealth channel. Figure 6.1 traces a
one-standard-deviation house-price shock ($\varepsilon^{ph}$, 1 s.d. $=0.0162$; VAR, REGIME=0,
production): the house-price gap jumps to $+2.16\%$ @Q2, lifting the composite wealth gap to
$+0.659\%$ @Q6 and property income to $+1.12\%$ @Q5; consumption rises $\ln C\;+0.208\%$
@Q9 and the output level $\ln Q\;+0.0713\%$ @Q4, all reverting (housing investment also lifts).
This is the documented $+0.659\%\to+0.208\%\to+0.071\%$ signature (house-price gap $\to$ wealth
gap $\to$ output) through to GDP. A pure financial-wealth shock ($\varepsilon^{fw}$, 1 s.d.
$=0.02$) is smaller: $wealth^{gap}\;+0.271\%$ @Q7, $\ln C\;+0.0355\%$ @Q19, $\ln Q\;+0.00739\%$
@Q12. By contrast, the new net-equity construction means a leverage shock *subtracts* from
wealth: a 1 s.d. debt shock ($\varepsilon^{d2y}$, 1 s.d. $=0.5$) pulls the wealth gap to
$-3.03\%$ @Q6 and consumption to $\ln C\;-0.351\%$ @Q17, and a $+1$pp stamp duty (capitalising
into house prices) gives house $-1.72\%$ @Q8, wealth $-0.736\%$ @Q15 and $\ln C\;-0.372\%$ @Q24
(the housing-transaction block, §8).

*Figure 6.1. The house-price $\to$ wealth $\to$ consumption $\to$ output arc. A one-standard-deviation house-price shock lifts the composite (net-equity) wealth gap by $+0.659\%$ and property income, raising consumption ($\ln C\ +0.208\%$) and output ($\ln Q\ +0.0713\%$), all reverting to the gap manifold (impulse responses in §17).*

*Figure 6.1: The wealth$\to$consumption arc under a house-price shock (VAR, REGIME=0,
production). Peaks: $wealth^{gap}\,+0.659\%$ @Q6, $\ln C\,+0.208\%$ @Q9, $\ln Q\,+0.0713\%$ @Q4;
the finer $ph^{gap}\,+2.16\%$ @Q2 and $prop^{H}\,+1.12\%$ @Q5 sub-peaks are the current
production-VAR values from the supplementary re-pin gate.*

The arc also runs in reverse under monetary policy and supplies part of the block's
contribution to transmission. A 100bp tightening (VAR, REGIME=0, production; shock $=0.25$ %/q
$\times 4$) moves house prices $ph^{gap}\;-1.25\%$ @Q7, the wealth gap $-0.809\%$ @Q15 and
property income $-0.864\%$ @Q10, with consumption growth troughing at
$\Delta\ln c\;-0.188\%$/q @Q2 — the wealth channel of monetary policy operating through both the
equity revaluation ($\alpha_{fw,i}<0$) and the house-price$\to$net-equity$\to$OCOR route,
contributing to the headline output-gap trough of $\hat y^{au}\;-0.339\%$ @Q7
($\ln Q\;-0.367\%$ @Q8). The commodity-boom signature is, by design, muted on the household
side: a 10% commodity boom (shock $=10$) lifts property income only $+0.408\%$ @Q5 and the
wealth gap $+0.177\%$ @Q35 (the tiny $\alpha_{prop,com}$ ToT$\to$property$\to$consumption route
of §6.6) and turns consumption growth slightly negative ($\Delta\ln c\;-0.024\%$/q at its most
negative, the real-rate/exchange-rate drag dominating the small windfall), even as it drives a large
$\ln Q\;+0.552\%$ @Q42 through the supply/investment side. The contrast — a strong house-price
channel and a weak commodity channel — is the empirical fingerprint of the AU household balance
sheet: housing-wealth-rich and resource-windfall-poor. (All IRF peaks in this paragraph are
current production-VAR values from the supplementary re-pin gate; the shock sizes are the
0.25 %/q ($\times 4$ = 100bp annualised) policy impulse and the 10% commodity impulse.)

## 7. Housing: dwellings, prices, investment, and the credit block

Housing is the most heavily reworked block of AU-PAC since the previous draft. It is also the block
where Australia's structure diverges most sharply from the FR-BDF/ECB-BASE template: predominantly
variable-rate mortgages, a large owner-occupier sector valued at imputed rents, record net overseas
migration pressing against a slow-adjusting dwelling stock, and state stamp duties large enough to
matter for both prices and transaction volumes. The block ties together five distinct mechanisms — a
dwellings quasi-industry, a house-price law, a housing-investment PAC with its own deflator, a
housing-wealth channel into consumption, and a credit/transaction block (leverage, turnover,
debt-service, stamp duty, and ownership-transfer costs) — into one coherent housing/credit cycle.
Most of the machinery is wired **report-only / near-bit-identical** for the headline monetary IRF; the
load-bearing live channels are (a) housing investment into the GDP-E identity, (b) wealth and
debt-service into consumption, and (c) the CPI rent leg. The block is built for housing- and
debt-cycle scenarios and for policy levers (stamp duty, leverage) that no headline-only model can run.

Throughout, gap variables ($ph^{gap}$, $hd^{gap}$, $to^{gap}$, $d2y^{gap}$, $DSR^{gap}$,
$wealth^{gap}$) are zero at steady state; level accumulators ($\ln K^{dw}$, $\ln I^H$, $p^{IH,level}$)
trend on the balanced-growth path; and inflation/rate variables ($\pi^{Q}_{dw}$, $\pi^{IH}$, $i^{LH}$)
sit at their anchors. Coefficients are flagged estimated / imposed / calibrated throughout.

### 7.1 The dwellings quasi-industry (Production of Rent)

Ownership-of-dwellings value added is one of the five gross-value-added branches of potential output
(weight $w^{QN}_{dw}=0.0928$; see the supply block of §4). Its capacity is the PEER-A "Production of
Rent": dwelling-services capacity ratchets one-for-one off the dwelling **capital** stock plus a small
housing-**land** leg that grows with effective labour supply,

$$\ln QN^{dw}_t = \kappa_{qh}\,\ln K^{dw}_{t-1} + (1-\kappa_{qh})\,\big(\ln pot\_trend_t + \ln Leff^{cyc}_t\big) + \kappa_{qh}\,g_y \tag{7.1}$$

where $\ln pot\_trend_t$ is the shared balanced-growth-path trend intercept (the common $g_y$ drift
carried as a level, $\ln pot\_trend_t=\ln pot\_trend_{t-1}+g_y$; defined once for all sector production
functions in §4, eq. 4.22), and $\ln Leff^{cyc}_t$ is effective labour supply (below). With
the capital elasticity $\kappa_{qh}=0.95$ **estimated** (growth specification 0.950, $t=6.7$,
$R^2=0.578$; the levels specification 0.895, $t=16.1$; `results_dwelling_supply.txt`) — close enough to
unity to validate the PEER-A $cre=\xi_{cre}\,k_{dw}$ form. The $(1-\kappa_{qh})\ln Leff^{cyc}$ land leg
follows PEER-B's land-efficiency architecture ($Leff^{cyc}$ = population × participation × hours ×
$(1{-}u^*)$ × $\lambda_N$), so dwellings VA scales 1:1 under a uniform productivity, population, or NAIRU
gain and the block is bit-identical for non-housing supply shocks. The dwelling stock is a standard
perpetual inventory,

$$\Delta k^{dw}_t = (1-\delta_h-\tfrac{g_y}{100})\,\Delta k^{dw}_{t-1} + (\delta_h+\tfrac{g_y}{100})\,(\Delta\ln I^H_t - g_{ih}); \qquad \ln K^{dw}_t = \ln K^{dw}_{t-1} + \Delta k^{dw}_t + g_y \tag{7.2}$$

with quarterly depreciation $\delta_h=0.00718$ (annual 2.84%, **calibrated** by PIM inversion). Residential
construction $\Delta\ln I^H$ accumulates into the stock that rent capacity reads, closing the only
structural feedback loop in the housing block: prices → construction → stock → demand pressure. The
demand side of that loop is the dwellings-per-capita pressure gap,

$$hd^{gap}_t = \rho_{hd}\,hd^{gap}_{t-1} + (\Delta\ln\overline{pop}_t - \Delta k^{dw}_t), \tag{7.3}$$

a mean-reverting state ($\approx$ the inverse of the *dwelling* vacancy rate — distinct from the
labour-market vacancy $v^{gap}$ of the labour-supply chapter's Beveridge block) in which population
growth outrunning the dwelling stock raises pressure; it feeds house prices through $\alpha_{ph,hd}$
(§7.2). The model-form regression of
(7.3) is mechanically near-unit-root (it cannot separate trend reversion from the flow), so the
persistence is written back at the plain AR(1) value $\rho_{hd}=0.714$ — the total observed reversion,
and stability-conservative. Finally, dwelling-services (rent) inflation is cost-plus pass-through of
the wage gap,

$$\pi^{Q}_{dw,t} = \rho_{pdw}\,\pi^{Q}_{dw,t-1} + \phi_{w,pdw}\,\widetilde{\pi^w}_t + \varepsilon^{pdw}_t, \tag{7.4}$$

and enters headline CPI with the basket weight $w_{cpi,rent}=0.065$. This is one of the few **live**
dwelling channels (rent → CPI → policy).

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Capital elasticity (Production of Rent) | $\kappa_{qh}$ | 0.95 | 6.7 | 206 | estimated | `results_dwelling_supply.txt` |
| Dwelling depreciation (q) | $\delta_h$ | 0.00718 | — | — | calibrated (PIM inversion) | `results_dwelling_supply.txt` |
| Demand-pressure persistence | $\rho_{hd}$ | 0.714 | 23.4 | 142 | estimated (AR(1) writeback) | `results_housing_demand_pressure.txt` |
| Rent-deflator persistence | $\rho_{pdw}$ | 0.685 | 11.22 | 121 | estimated | `results_rent_cpi.txt` |
| Wage → rent pass-through | $\phi_{w,pdw}$ | 0.097 | 3.32 | 121 | estimated | `results_rent_cpi.txt` |
| CPI rent basket weight | $w_{cpi,rent}$ | 0.065 | — | — | calibrated (ABS 6401) | `results_rent_cpi.txt` |
| Realised dwelling-gap ← price | $\psi_{dw}$ | 0.0 | 1.8 | — | calibrated-OFF (decouples unit-root chain; est 0.012) | `results_dwelling_supply.txt` |

Table 7.1: Dwellings quasi-industry parameters.

The realised-dwelling-gap pass-through $\psi_{dw}$ is set to zero deliberately: its estimate (0.012,
$t=1.8$) is borderline, and switching it on couples a near-unit-root chain; the live dwelling block is
recursive/report-only and feeds $\ln QN_{recon}/\ln Q$ and the CPI rent leg, not the gap dynamics.

### 7.2 House prices: error correction with population pressure and stamp-duty capitalisation

Real house-price growth is an **estimated** error-correcting law: momentum, real-rate forcing, and
population pressure, reverting to a fundamentals trend $ph^{eq}$,

$$\Delta\ln P^H_t = \rho_{ph}\,\Delta\ln P^H_{t-1} + \alpha_{ph,y}\,\hat y^{au}_{t-1} + \alpha_{ph,r}\,\frac{\tilde\imath_{t-1}-\tilde\pi^{au}_{t-1}}{100} - \lambda_{ph}\,(ph^{gap}_{t-1}-ph^{eq}_{t-1}) + \alpha_{ph,hd}\,hd^{gap}_{t-1} + \varepsilon^{ph}_t, \tag{7.5}$$

with the gap accumulating as a random walk, $ph^{gap}_t = ph^{gap}_{t-1} + \Delta\ln P^H_t$. Of three
candidate forcing legs only the **price** leg survives joint estimation: the rents leg came back
wrong-signed ($t=-0.27$ — HFCE rents are roughly two-thirds imputed owner-occupier, which smooths the
vacancy signal away) and the utilisation leg wrong-signed ($t=-5.4$ — occupancy is near-full, so a
shortage cannot raise measured rent *volumes*). Dwelling-vacancy pressure therefore operates through
prices → construction ($b^{ih}_{ph}$, §7.3) → stock, the single negative-feedback loop. The output-gap forcing
$\alpha_{ph,y}=0$ is a standing **imposed** Blanchard–Kahn exception (it closes a
$ph^{gap}\!\to\!ih\!\to\!\hat y\!\to\!\Delta\ln P^H$ loop); the explicit $/100$ on the rate forcing is the
dimensional seam fix (the rate gap is percent-class, $\Delta\ln P^H$ fraction-class), so the rate leg
now contributes a sane sub-percent house-price response per 100bp rather than the absurd magnitudes that
the missing $/100$ once produced (the full general-equilibrium $ph^{gap}$ trough, accumulating through
the random-walk gap and the wealth/DSR feedbacks, is −1.25% @Q7; see §7.6). The EC *speed* $\lambda_{ph}$ is significant ($t=-4.29$): prices do mean-revert to the
fundamental trend, even where the Engle–Granger long-run income/rate loadings were not separately
identified on the 113-quarter sample.

The reverting target capitalises two slow forces:

$$ph^{eq}_t = \beta_{phy}\big(\widehat{wt}^H+\widehat{tr}^H+\widehat{prop}^H\big)_{t-1} + \beta_{phuc}\,uc^h_{gap,t-1} + \beta_{rent,ph}\,p^{Qdw}_{t-1} - \theta_{uc}\,uc^{trend}_{t-1} - \theta_{stamp}\,\tau^{stamp}_{gap,t-1}. \tag{7.6}$$

Here the three income terms are the household real-income gaps that also drive consumption:
$\widehat{wt}^H$ (wage income), $\widehat{tr}^H$ (transfer income), and $\widehat{prop}^H$ (property
income). The cyclical income and user-cost legs and rent capitalisation are **retired** ($\beta_{phy}=\beta_{phuc}=\beta_{rent,ph}=0$; not AU-identified / BK-unsafe). Two levels loadings are live: the
slow real-user-cost trend ($-\theta_{uc}\,uc^{trend}$ — a falling trend real rate raises the price-rent
ratio), and the **stamp-duty capitalisation** $-\theta_{stamp}\,\tau^{stamp}_{gap}$, an
ECB user-cost-of-ownership route by which a higher transaction tax lowers the equilibrium price. The
capitalisation strength $\theta_{stamp}=2.0$ is **calibrated** to roughly a 2% lower price target per
1pp of duty. The composite user cost that drives $uc^{trend}$ is the standard real cost of ownership,

$$uc^h_{gap}=\frac{i^{LH}-i^{LH}_{ss}}{100}-\frac{\tilde\pi^{au}}{100}+\tau^{prop}_{gap}-c^{eg}_h\,\Delta\ln P^H_{-1}, \tag{7.7}$$

mortgage-rate gap minus expected inflation plus property tax minus expected capital gain ($c^{eg}_h=0.548$, $t=2.53$, estimated), with $uc^{trend}$ its slow ($\rho_{uc,tr}=0.95$) accumulator.

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Price momentum | $\rho_{ph}$ | 0.5114 | 6.18 | 113 | estimated | `results_housing_demand_pressure.txt` |
| Real-rate forcing | $\alpha_{ph,r}$ | −0.8253 | −2.85 | 113 | estimated | `results_housing_capgains.txt` |
| EC speed to trend | $\lambda_{ph}$ | 0.1840 | −4.29 | 113 | estimated | `results_houseprice_ecm.txt` |
| Demand-pressure loading | $\alpha_{ph,hd}$ | 0.8547 | 2.21 | 113 | estimated | `results_housing_demand_pressure.txt` |
| Output-gap forcing | $\alpha_{ph,y}$ | 0.0 | — | — | imposed-0 (BK exception) | spec |
| Expected capital gain (user cost) | $c^{eg}_h$ | 0.5481 | 2.53 | 113 | estimated | `results_housing_capgains.txt` |
| User-cost-trend capitalisation | $\theta_{uc}$ | 4.0 | — | — | calibrated | spec |
| Stamp-duty capitalisation | $\theta_{stamp}$ | 2.0 | — | — | calibrated | spec |
| Trend user-cost persistence | $\rho_{uc,tr}$ | 0.95 | — | — | calibrated | spec |
| Cyclical / rent $ph^{eq}$ legs | $\beta_{phy},\beta_{phuc},\beta_{rent,ph}$ | 0.0 | — | — | retired (not AU-identified) | spec |

Table 7.2: House-price law and fundamentals target.

A switch of the rate forcing from the policy rate to the mortgage rate $i^{LH}$ was tested and
**rejected** (the policy rate fits better on every statistic, $R^2$ 0.361 vs 0.347; house prices respond
to rate *news* faster than the mortgage stock reprices, and the $i^{LH}$ cash-flow channel already runs
through DSR → consumption, §7.5).

### 7.3 Housing investment: target, PAC level law, and deflator ECM

The realised housing-investment target keeps the FR-BDF/wp1044 E-SAT form but is re-anchored to fix the
dwelling-capital-chasing overshoot of earlier drafts:

$$\widehat{ih}_t = \rho_{ih,aux}\,\widehat{ih}_{t-1} + a_{ih,y}\,\ln Leff^{cyc}_{t-1} + a_{ih,i}\,\frac{\tilde\imath_{t-1}}{100} + a_{ih,\pi}\,\frac{\tilde\pi^{au}_{t-1}}{100} + a_{ih,u}\,\tilde u_{t-1} + a_{ih,uc}\,uc^h_{gap,t-1} + \varepsilon^{var,ih}_t. \tag{7.8}$$

The income leg reads the **exogenous** effective-labour trend $\ln Leff^{cyc}$ with a unit elasticity
($a_{ih,y}=1-\rho_{ih,aux}=0.301$, **imposed** as the theory target), *not* the capital-inclusive
aggregate potential — so housing investment no longer chases its own dwelling capital (the source of the
old $+1.43$ overshoot). The rate pair is the real-rate restriction $a_{ih,i}=-a_{ih,\pi}=-0.3132$
(estimated), carried with an explicit $/100$ class seam; the unemployment and user-cost-LEVEL legs are
retired ($a_{ih,u}=a_{ih,uc}=0$, not identified).

The short-run level law is a second-order PAC error-correcting toward (7.8):

$$\begin{aligned}
\Delta\ln I^{H}_t = {}& b^{ih}_0\,(\widehat{ih}_{t-1}-\ln I^H_{t-1}) + b^{ih}_1\,\Delta\ln I^H_{t-1} + b^{ih}_2\,\Delta\ln I^H_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\,\hat y^{au}_t \\
& + b^{ih}_{ph}\Big(ph^{gap}_{t-1}-\tfrac{p^{IH}_{t-1}-p^C_{t-1}}{100}\Big) + c_{eg}\,\Delta\ln P^H_{t-1} + \kappa_{ih,pop}\,\Delta\ln\overline{pop}_t + \varepsilon^{ih}_t,
\end{aligned} \tag{7.9}$$

where the production (REGIME ≠ 1) PAC is the FR-BDF growth-neutral form
$\mathrm{PAC}^{ih}=\kappa_{pac,ih}\,(\ln Leff^{cyc}_{t-1}-\widehat{ih}_{t-1})\to 0$ in the long run, with
$\kappa_{pac,ih}\approx0.179$ derived from $b^{ih}_0$, $\rho$ and $\beta_{pac}$; the full-MCE regime
(REGIME=1) instead carries the forward MCE-PAC
$\mathrm{PAC}^{ih}=(1-b^{ih}_0)\beta_{pac}\,\mathrm{PAC}^{ih}_{t+1}+b^{ih}_0(\widehat{ih}-\widehat{ih}_{-1})$.
Three behavioural additions sit on top of the bare PAC: a **Tobin-Q price-to-construction-cost** term
$b^{ih}_{ph}$ on the RPPI-versus-dwelling-IPD margin (the CPI deflators cancel in the ratio, so the
regressor isolates price relative to building cost — it identifies better than the price-only variant,
$R^2$ 0.144 vs 0.134, and resolves the 2021–24 episode where prices rose but costs rose faster);
**adaptive expected capital gains** $c_{eg}$ on lagged real price growth; and a **unit population
pass-through** $\kappa_{ih,pop}\,\Delta\ln\overline{pop}$, the demand-side counterpart to $hd^{gap}$.

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Target persistence | $\rho_{ih,aux}$ | 0.699 | — | — | estimated (90% CI [0.60,0.80]) | spec |
| Income leg (unit elastic) | $a_{ih,y}$ | 0.3010 | — | — | imposed-theory ($=1-\rho$) | spec |
| Real-rate pair | $a_{ih,i}=-a_{ih,\pi}$ | −0.3132 | — | — | estimated | spec |
| ECM speed | $b^{ih}_0$ | 0.2974 | 3.88 | 70 | estimated (SA-data; re-transcribed 2026-07-03) | `results_housing_inv.txt` |
| $\Delta\ln I^H$ lag | $b^{ih}_1$ | 0.0609 | 0.49 | 70 | estimated (insig.; re-transcribed 2026-07-03) | `results_housing_inv.txt` |
| $\Delta\ln I^H$ lag-2 | $b^{ih}_2$ | 0 | — | — | imposed-0 (not identified) | spec |
| Output-gap accelerator | $b^{ih}_3$ | 0.2179 | [GT?] | 70 | imposed (right-signed; near the OLS $\beta_2$) | `au_pac.mod` (b3_ih); est. $\beta_2$ 0.6066/$t$ 1.21, `results_housing_inv.txt` |
| Tobin-Q price-to-cost | $b^{ih}_{ph}$ | 0.0778 | 0.62 | 113 | estimated (joint w/ $c_{eg}$) | `results_housing_capgains.txt` |
| Adaptive capital gains | $c_{eg}$ | 0.5481 | 2.53 | 113 | estimated | `results_housing_capgains.txt` |
| Population pass-through | $\kappa_{ih,pop}$ | 1.0 | — | — | imposed-theory (unit) | spec |
| Growth-neutral PAC gain | $\kappa_{pac,ih}$ | $\approx$0.179 | — | — | derived | spec |

Table 7.3: Housing-investment target and short-run PAC coefficients.

The 2026-06-22 re-estimation onto seasonally adjusted ABS dwelling-investment volumes lowered the ECM
speed from $b^{ih}_0=0.60$ to **0.2974** ($t=3.88$; 0.3165 pre the 2026-07-03 re-transcription) and
re-signed the contemporaneous output-gap accelerator from the old draft's $-0.07$ to right-signed and
positive: the free OLS coefficient on the $\Delta y-\tilde y$ regressor is $\beta_2=0.6066$ ($t=1.21$,
insignificant, $N=70$; `results_housing_inv.txt`), and the live model carries the more
conservative imposed $b^{ih}_3=0.2179$ (right-signed, still small). The faster-ECM pattern relative to
wp1044 ($b^{ih}_0=0.12$) is common across AU blocks;
the AU OLS values are written back verbatim under the model's OLS-over-calibration rule, safely here
because the housing E-SAT belief-vector is invariant to the $b^{ih}_0/b^{ih}_1$ change so the projection
stays self-consistent and Blanchard–Kahn holds. The previous draft's Table reporting
$b^{ih}_0=0.5996$, $b^{ih}_1=0.3539$, $b^{ih}_3=-0.0723$, $\chi=0.3293$, $R^2=0.5016$ is **stale**.

**The housing-investment deflator** error-corrects toward a composite of the domestic VA price and the
FX-bearing import-price level (mirroring the business-investment deflator port):

$$\pi^{IH}_t=\rho_{pih}\pi^{IH}_{t-1}+\alpha_{pih}\pi^Q_t+\beta_{pih,m}\pi^M_t+(1-\rho_{pih}-\alpha_{pih}-\beta_{pih,m})\bar\pi^{au}_t+b^{ECM}_{pih}(p^{IH*}_{t-1}-p^{IH}_{t-1})+\varepsilon^{pih}_t, \tag{7.10}$$

$$p^{IH*}_t=\omega_{pih}\,pQ^{nm}_t+(1-\omega_{pih})\,p^M_t. \tag{7.11}$$

Because Australian dwellings are domestically produced, the estimated VA-price share is
$\omega_{pih}=0.9626$ ($t=107$, $N=184$) — far above the wp1044-anchored 0.17 of earlier drafts —
leaving only $(1-\omega_{pih})=0.037$ on the import-price level. The import-price level $p^{M,level}$ is
a random-walk accumulator carried **off** the gap manifold and driven by the orthogonal permanent
FX/commodity shocks, so a *permanent* depreciation still passes into dwelling-investment prices with no
re-pointing of the housing block — the same automatic inheritance carries $\pi^{IB}$ via $p^{M,level}$ —
but the dwelling-specific FX channel is now small. The direct pass-throughs $\alpha_{pih}=-0.055$,
$\beta_{pih,m}=-0.019$ and the EC speed $b^{ECM}_{pih}=0.008$ ($t=1.38$, weak) are AU-estimated, small,
and insignificant. Since $\pi^{IH}$/$\ln I^H$ feed no model dynamics, (7.10)–(7.11) are report-only and
bit-identical for the gap manifold.

### 7.4 Stamp duty, ownership-transfer costs, and housing turnover

Stamp duty is a pure exogenous **policy lever** with no automatic-stabiliser term (unlike the
GST/PAYG/CIT instruments of §14),

$$\tau^{stamp}_{gap,t}=\rho_{\tau stamp}\,\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t,\qquad \rho_{\tau stamp}=0.95. \tag{7.12}$$

It reaches the economy two ways: capitalisation into the price target ($-\theta_{stamp}$ in (7.6)) and
the **lock-in** into turnover. Real ownership-transfer costs (OTC) — about 1.8% of GDP, roughly a third
of dwelling investment, and previously omitted — ride on dwelling investment via the PEER-A template
$iotc=\xi_{iotc}\,\ln I^H$ with $\xi_{iotc}=0.32$ (calibrated, ABS 5206 A2304099V/A2304098T). PEER-A is
the only reference model that carves OTC out as a separate line.

Housing turnover is the single hinge of the transaction block:

$$to^{gap}_t=\rho_{to}\,to^{gap}_{t-1}+a_{to,ph}\,\Delta\ln P^H_{t-1}-a_{to,stamp}\,\tau^{stamp}_{gap,t-1}-a_{to,r}\,\frac{\tilde\imath_{t-1}}{100}+\varepsilon^{to}_t. \tag{7.13}$$

Transactions rise with price momentum and fall with both stamp duty (the lock-in effect) and the policy
rate (affordability). Turnover is the SINGLE driver of both new mortgage lending (→ leverage, §7.5) and
ownership-transfer costs, so a stamp-duty rise produces one coherent contraction in {transactions, new
debt, OTC}. The turnover loadings are all **calibrated** — there is no AU housing-transactions series in
the repository (the estimation script flags ABS 5601 "Lending Indicators" as the data gap), and
$a_{to,stamp}=1.5$ rests on a stamp-duty lock-in elasticity rather than a time series.[^stampcal]

[^stampcal]: The lock-in loading $a_{to,stamp}=1.5$ is a conservative calibration anchor, set to a
    Treasury-style stamp-duty transactions elasticity, not read from a fitted regression: the model
    lacks the state stamp-duty collections and property-transfer volumes (ABS 5601 new-loan
    commitments / CoreLogic turnover) needed to estimate it, which the turnover/leverage estimation
    scripts flag explicitly as the outstanding data gap. It is therefore reported as calibrated and
    treated in §7.7 as one of the least-anchored parameters of the block.

| Coef. | Symbol | Value | Status | Source |
|---|---|---|---|---|
| Stamp-duty gap persistence | $\rho_{\tau stamp}$ | 0.95 | calibrated (policy-durable) | spec |
| OTC / dwelling-investment ratio | $\xi_{iotc}$ | 0.32 | calibrated (ABS 5206; PEER-A) | spec |
| Turnover-gap persistence | $\rho_{to}$ | 0.75 | calibrated (no ABS 5601 data) | spec |
| Turnover ← price momentum | $a_{to,ph}$ | 0.50 | calibrated | spec |
| Turnover ← stamp duty (lock-in) | $a_{to,stamp}$ | 1.50 | calibrated (Treasury micro) | spec |
| Turnover ← policy rate | $a_{to,r}$ | 0.50 | calibrated | spec |

Table 7.4: Stamp duty, OTC, and turnover.

### 7.5 The credit block: leverage, debt service, and net-equity wealth

New lending equals turnover times loan-to-value, so endogenous mortgage **leverage** builds primarily
through turnover:

$$d2y^{gap}_t=\rho_{d2y}\,d2y^{gap}_{t-1}+a_{d2y,to}\,to^{gap}_{t-1}+\varepsilon^{d2y}_t. \tag{7.14}$$

The persistence $\rho_{d2y}=0.68$ is estimated (Hamilton-filtered RBA E2 debt-to-income, $t=10.1$). The
direct price→leverage shortcut $\kappa_{d2y,ph}\,ph^{gap}$ is **retired-but-declared**: its estimate is
weak and detrend-fragile (long-run loading 0.28, insignificant under HP filtering), and routing leverage
through turnover keeps the block mean-reverting and BK-safe. Leverage feeds the household
**debt-service-ratio**, the AU-specific variable-rate cash-flow channel:

$$DSR^{gap}_t=\rho_{DSR}\,DSR^{gap}_{t-1}+(1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t-i^{LH}_{ss})+\kappa_{dsr,d2y}\,d2y^{gap}_t+\varepsilon^{DSR}_t. \tag{7.15}$$

The long-run slope $d2y_{ss}=5.91$ pp per %/q ($\gamma=4.20$, $t=8.48$, estimated) implies an annual
debt-to-income of **1.48** — exactly the raw-series mean, and inside the RBA E2 range of 1.4–1.9 — so a
sustained 100bp rise lifts the DSR by 1.48pp of income. The previous draft's persistence of 0.864 was
the mortgage *rate's* persistence; once the rate regressor enters, the genuine DSR-gap persistence is
$\rho_{DSR}=0.29$ ($t=3.79$). The new $\kappa_{dsr,d2y}\,d2y^{gap}$ term — the endogenous-leverage
LEVEL effect, absent from the old DSR equation — adds a debt-stock channel on top of the rate channel.
The asset side is netted by a deposit-interest-income gap $dep\_inc\_gap$ (saver gain) with a saver MPC
$\alpha_{dep}=0.05$ below the borrower drain $\alpha_{DSR}=-0.10$.

Net household wealth is housing equity **net of mortgage debt**, plus financial wealth:

$$wealth^{gap}_t=\rho_w\,wealth^{gap}_{t-1}+(1-\rho_w)\big(\kappa_{ph}\,ph^{gap}_{t-1}-\kappa_{debt}\,d2y^{gap}_{t-1}+\kappa_{fw}\,fwstock^{gap}_{t-1}+\kappa_{nfa}\,nfa^{gdp}_{t-1}\big). \tag{7.16}$$

The net-equity term $-\kappa_{debt}\,d2y^{gap}$ with $\kappa_{debt}=0.3$ (calibrated; debt $\approx$ 30% of
housing value) is new: debt-financed booms raise net wealth less, and a debt overhang reduces it. The
external NFA leg stays off ($\kappa_{nfa}=0$, reversion-unsafe and AU-rejected; the faithful ECB-MC
external channel is the indirect property-income route). The two live routes by which the housing/credit
block reaches GDP are then through consumption: the DSR/deposit cash-flow **into the live short-run
consumption PAC** (moved from the reporting trend on 2026-07-03, deep-review M1),
$\Delta\ln C^{lev}\supset\alpha_{DSR}\,\Delta DSR^{gap}/100+\alpha_{dep}\,\Delta dep\_inc^{gap}/100$,
and the net-wealth gap into the long-run consumption target $c\_hat$ via the housing-wealth MPC
$a_{c,w}=0.05$ (effective long-run $\approx$ 0.12; weakly identified, RBA wealth-MPC anchor).

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Leverage persistence | $\rho_{d2y}$ | 0.68 | 10.1 | — | estimated (Hamilton, RBA E2) | spec |
| Leverage ← turnover | $a_{d2y,to}$ | 0.10 | — | — | calibrated (no turnover data) | spec |
| Direct price→leverage | $\kappa_{d2y,ph}$ | 0.09 | 2.0 | — | retired-but-declared | spec |
| DSR persistence | $\rho_{DSR}$ | 0.2897 | 3.79 | 128 | estimated | `results_dsr_endogenous.txt` |
| DSR long-run slope | $d2y_{ss}$ | 5.910 | 8.48 | 128 | estimated ($\gamma=4.20$) | `results_dsr_endogenous.txt` |
| DSR ← leverage LEVEL | $\kappa_{dsr,d2y}$ | 0.05 | — | — | calibrated | spec |
| $\Delta DSR$ → consumption | $\alpha_{DSR}$ | −0.1006 | −0.38 | 122 | estimated (insig., right-signed) | `results_dsr_endogenous.txt` |
| $\Delta$deposit-income → C | $\alpha_{dep}$ | 0.05 | — | — | calibrated (saver MPC < borrower) | spec |
| Wealth-stock smoothing | $\rho_w$ | 0.90 | — | — | calibrated | spec |
| Housing weight | $\kappa_{ph}$ | 1.00 | — | — | calibrated | spec |
| **Net-equity (debt) weight** | $\kappa_{debt}$ | **0.3** | — | — | calibrated | spec |
| Financial-wealth weight | $\kappa_{fw}$ | 0.50 | — | — | calibrated | spec |
| External (NFA) weight | $\kappa_{nfa}$ | 0.00 | — | — | retired-OFF | spec |
| Housing-wealth MPC | $a_{c,w}$ | 0.05 | — | — | calibrated (weakly identified) | spec |

Table 7.5: Credit/transaction block and net-wealth composite.

**The mortgage rate** that closes the cash-flow chain is re-anchored on the cash rate rather than the
long rate. It smooths toward a blended anchor of the cash rate $i^{au}$ and the 10-year rate $i^{10Y}$,
plus a fixed margin,

$$i^{LH}_t=\rho_{LH}\,i^{LH}_{t-1}+(1-\rho_{LH})\big(\omega_{LH}\,i^{au}_t+(1-\omega_{LH})\,i^{10Y}_t+spread_{LH}\big)+\varepsilon^{LH}_t, \tag{7.17}$$

with the cash-rate share $\omega_{LH}=0.883$ ($t=3.21$, against the 10-year leg's $t=0.50$),
smoothing $\rho_{LH}=0.800$ ($t=20.65$), and a margin $spread_{LH}=0.685$ %/q ($\approx2.7\%$ annual),
all **estimated** ($R^2=0.949$, $N=127$; `results_mortgage_anchor.txt`). Australian mortgages are
predominantly variable-rate and reprice off the cash rate; the earlier 10-year-only anchor left the
cash-flow channel structurally broken (a 100bp tightening moved $i^{LH}$ by $\approx0.001$), whereas the
re-anchored estimate moves it by about $+0.15$ — the first link of the DSR chain.

> **Provenance note ($\kappa_{debt}$ collision).** The net-equity weight reuses the name
> $\kappa_{debt}$ that the fiscal debt-stabilising transfer rule (§14) also carried. Both were assigned,
> and the later assignment silently won, so the live value was **0.3 for both** the wealth composite and
> the (report-only) fiscal transfer rule — the earlier statement of 0.05 is stale. The 2026-06-28
> re-pin resolved this by renaming the fiscal speed $\kappa_{debt,fiscal}=0.05$ (a distinct parameter,
> adding one to the parameter count); because the fiscal block is report-only, all headline IRFs are
> bit-identical. The housing
> net-equity weight remains $\kappa_{debt}=0.3$.

### 7.6 Signature dynamics

The block's load-bearing live arc is house price → net wealth → consumption → GDP, with the credit
sub-block carrying the policy levers. All figures below are peaks (over Q1–Q40) from the production-VAR
regime — VAR (REGIME=0), the backward-looking production configuration — as re-pinned in the
supplementary IRF batch (`repin_supp_report.txt`); quantities and gaps are in percent (×100), rates in
%/q, and each shock's size is stated with it.

**House-price shock** (1 s.d. $\varepsilon^{ph}=0.01624$): $ph^{gap}$ +2.16% @Q2 → $wealth^{gap}$
+0.659% @Q6 → $\ln C$ +0.208% @Q9 → $\ln Q$ +0.0713% @Q4, with housing investment growth
$\Delta\ln i^H$ +1.03% @Q2. This is the +0.659% → +0.208% → +0.0713% (net wealth → consumption → GDP)
wealth-effect signature: a sizeable price gap, a modest net-wealth response (damped by smoothing and the
debt subtraction), and a small but coherent GDP gain through the consumption MPC.

**+1pp stamp duty** (target $\varepsilon^{stamp}=0.01$): $ph^{gap}$ **−1.72% @Q8**, $wealth^{gap}$
−0.736% @Q15, $\ln C$ **−0.372% @Q24**, turnover $to^{gap}$ −4.69% @Q8, leverage $d2y^{gap}$
−1.33% @Q11, $\ln I^H$ −0.797% @Q7, $\Delta\ln i^H$ −0.273% @Q5. The capitalisation route (7.6) lowers
the price target by about 1.7%, which feeds net wealth and then consumption; the lock-in route (7.13)
drives the larger transaction and new-lending contractions. This is the headline policy signature:
**+1pp duty → house −1.7%, C −0.37%**.

**Financial-wealth shock** (1 s.d. $\varepsilon^{fw}=0.02$): $wealth^{gap}$ +0.271% @Q7, $\ln C$
+0.0355% @Q19, $\ln Q$ +0.00739% @Q12 — small, the financial leg carrying half the housing weight.
**Leverage shock** (1 s.d. $\varepsilon^{d2y}=0.5$): $wealth^{gap}$ −3.03% @Q6 (the net-equity channel),
$\ln C$ −0.351% @Q17, $\ln Q$ −0.0805% @Q11. **Turnover shock** (1 s.d. $\varepsilon^{to}=0.5$):
$wealth^{gap}$ −0.991% @Q10, $\ln C$ −0.132% @Q21 — order-1 and modest.

**Under the headline 100bp monetary tightening** (policy shock $\varepsilon^{i}=0.25$) the housing block
moves early and large in its own units while contributing modestly to the aggregate (VAR (REGIME=0,
production) output-gap trough −0.339% @Q7): house prices $ph^{gap}$ trough at −1.25% @Q7, net wealth
$wealth^{gap}$ −0.809% @Q15, turnover $to^{gap}$ −0.699% @Q7, leverage $d2y^{gap}$ −0.181% @Q9, and
housing-investment growth $\Delta\ln i^H$ −0.229% @Q4. All revert toward zero over the long horizon,
consistent with long-run money neutrality; housing remains the early-moving, rate-sensitive expenditure
component, leading business investment.

### 7.7 Limitations

The honest reading of this block is that it is structurally rich but thinly identified on the
transaction side. The turnover and leverage-routing loadings ($\rho_{to}$, $a_{to,*}$, $a_{d2y,to}$,
$\kappa_{dsr,d2y}$) are calibrated for want of an AU housing-transactions series; the stamp-duty
capitalisation $\theta_{stamp}$ and the net-equity weight $\kappa_{debt}$ are calibrated to plausible
shares rather than estimated; and the two consumption-facing channels — the DSR cash-flow loading
$\alpha_{DSR}$ ($t=-0.38$) and the housing-wealth MPC $a_{c,w}$ — are weak/weakly identified, so the
GDP feedbacks are deliberately small. What is firmly estimated is the dwelling capacity elasticity, the
house-price error-correction (speed and population pressure), the housing-investment ECM, the rent
pass-through, the DSR long-run slope, and the mortgage-rate cash-rate anchor. Among the reference
models, PEER-A is the closest comparator (Production of Rent, OTC carve-out, stamp-duty lock-in); no
reference carries mortgage turnover/MEW or a stamp-duty wealth-liquidity channel, so the
turnover-unified OTC↔leverage and DSR cash-flow block is best-in-class but correspondingly the
least-anchored part of AU-PAC.

## 8. Business investment and the capital stock

### 8.1 Role in the model

Business investment is the rate-sensitive leg of aggregate demand and the flow that
accumulates the non-mining capital stock. In AU-PAC it is a **composite of two structurally
distinct legs**. The **non-mining-market** leg, the subject of this chapter, is a flexible
accelerator that error-corrects toward a CES user-cost target and reads a real, blended
weighted-average cost of capital (WACC); it is the only investment margin through which
monetary policy transmits to the desired capital stock. The **mining** leg is a thin,
no-PAC, rate-*insensitive* error-correction block driven by the commodity-price gap, covered
in the mining and commodity chapter (§4). Aggregate business investment is the share-weighted
sum of the two levels,

$$\ln IB^{lev}_t = w^{ib}_{nm}\,\ln IB^{nm}_t + w^{ib}_m\,\ln IB^{m}_t, \qquad w^{ib}_{nm}=0.79,\; w^{ib}_m=0.21 \tag{8.1}$$

where the mining flow share $w^{ib}_m=0.21$ is data-grounded (ABS 5204 Table 64, FY2022–23
mining share of non-dwelling GFCF, chain volume). Because the mining leg is rate-insensitive
($\sigma_{ibm}=0$: the estimated rate term is insignificant, t = 0.90, and its implied
elasticity is absurd and wrong-signed, so the term is dropped — see §4), the rate-insensitive
21% mining capex *damps* the aggregate investment response to monetary policy. This matches
the muted business-investment transmission found in AU DSGE models (RBA-DSGE, RDP 2015-07).

Two project-policy headlines define this block and are developed below: (i) the wp1044 PAC
restriction is **rejected on AU data**, even on a clean ex-mining series, so the deep
short-run parameters are the wp1044 calibration imported verbatim (the Option-1 fallback,
detailed in §8.3 and Appendix G); and (ii) the desired-investment target was re-anchored to
the **exogenous** effective-labour trend so that capital does not chase its own output
($k^*\!\to\!0$, so labour/TFP $\to$ GDP is exactly 1:1), and a Tobin's-Q **capital-stock
accelerator** was added to speed the otherwise very slow convergence the FR-BDF flow-target
structurally lacks.

### 8.2 The desired-investment target and the user cost

**Long-run target.** Desired non-mining investment is the CES capital-demand first-order
condition: the desired stock error-corrects to the **exogenous** effective-labour-supply
trend $\ell^{eff,cyc}$ minus the elasticity-weighted user cost. As a persistent state,

$$\widehat{ib}_t = \rho_{ib}\,\widehat{ib}_{t-1} + (1-\rho_{ib})\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\,\widehat{rKB}_{t-1}\bigr) + \varepsilon^{var,ib}_t \tag{8.2}$$

with target persistence $\rho_{ib}=0.694$ (estimated, E-SAT auxiliary) and the non-mining CES
substitution elasticity $\sigma_{nm}=0.5366$ (estimated on the AU labour FOC). Keying the
target off the *exogenous* labour trend — rather than the capital-inclusive potential
$\ln Q^N_{nm}$ used in pre-2026-06 drafts — pins $k^*=0$ and breaks the
capital$\to$output$\to$target loop, so a permanent labour-supply or TFP shock raises GDP
one-for-one (chapter §2). The belief-VAR aux shock $\varepsilon^{var,ib}$ is declared for the
companion but deliberately **not** shocked in production (to avoid double-counting; see §8.6).

**Live user cost.** The user cost entering the target is itself a persistent state driven by
the real-WACC user-cost *gap*, not the policy rate alone:

$$\widehat{rKB}_t = \rho_{rKB}\,\widehat{rKB}_{t-1} + a^{rKB}_{uc}\,\frac{uc^k_{gap,t-1}}{100} + \varepsilon^{var,rKB}_t \tag{8.3}$$

with $\rho_{rKB}=0.162$ (estimated) and the user-cost-gap loading $a^{rKB}_{uc}=60$
(calibrated). The $/100$ is the explicit percent$\to$fraction class seam: $uc^k$ is a
percent-class object (%/q) while $\widehat{rKB}$ is fraction-class.

The user cost itself is a Jorgenson real cost of capital in %/q,

$$uc^k_t = (wacc_t - \bar\pi^{au}_t) + 100\,\delta_K - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t} \tag{8.4}$$

— the real (Fisher-deflated) WACC plus depreciation ($\delta_K=0.0134$/q, PIM $\approx$
5.4%/yr, fraction$\to$%/q via $\times100$), minus a relative-price term (the
business-investment deflator $\pi^{IB}$ against the **ex-mining** domestic VA price
$\pi^{Q,dom}$, so a terms-of-trade windfall does not spuriously spike the user cost), plus
the corporate-income-tax wedge $\alpha_{CIT}\,\tau^{CIT}_{gap}$ ($\alpha_{CIT}=0.02$). The
user-cost gap $uc^k_{gap}=uc^k - uc^k_{ss}$ feeds $\widehat{rKB}$ in (8.3) and its change
$\Delta uc^k$ feeds the VA-price passthrough (§19). Equations (8.4) and the CIT wedge,
$\pi^{Q,dom}$ relative-price seam, and indirect routing through $\widehat{rKB}$ are all new
relative to the old paper's eq-27 form ($UC^K=WACC+\delta_K-(\pi^{IB}-\pi^Q)$ read directly
into the flow law against the *aggregate* VA price), which is now stale.

**Blended WACC.** The WACC is an explicit weighted average of the cost of equity, A-rated
firm loans, and BBB corporate bonds,

$$wacc_t = w_{COE}\,i^{COE}_t + w_{LB}\,i^{LB}_t + w_{BBB}\,i^{BBB}_t, \qquad w_{COE}=0.5,\, w_{LB}=0.3,\, w_{BBB}=0.2 \tag{8.5}$$

each leg a cash/long-rate blend plus a leverage-driven credit spread carrying the NFC
financial accelerator (chapter §14). This replaces the old paper's single reduced-form WACC:
the spreads now respond to corporate leverage, so an expansion that raises leverage widens
spreads, raises the WACC, and damps investment with a one-quarter lag.

### 8.3 Short-run dynamics: the PAC/ECM flow law

The non-mining business-investment level obeys an error-correction law with two own-lags, a
forward PAC expectation term, a contemporaneous non-mining output-gap accelerator, and the
capital-stock accelerator (§8.4):

$$\begin{aligned}
\Delta\ln IB^{nm}_t = {} & b_0\bigl(\widehat{ib}_{t-1}-\ln IB^{nm}_{t-1}\bigr) + b_1\,\Delta\ln IB^{nm}_{t-1} + b_2\,\Delta\ln IB^{nm}_{t-2} \\
 & + \mathrm{PAC}^{ib,nm}_t + b_3\,\hat y^{nm}_t + \lambda_{kacc}\bigl[(\ell^{eff}_{t-1}+\lambda^N_{t-1}) - k^{nm}_{t-1}\bigr] + \varepsilon^{ib,nm}_t
\end{aligned} \tag{8.6}$$

The PAC expectation is the FR-BDF growth-neutral form — a discounted expected target-growth
term that vanishes in the long run as $\widehat{ib}$ converges to its persistent driver
$X=(\ell^{eff,cyc}-\sigma_{nm}\widehat{rKB})$, so investment converges and $k^*=0$:

$$\mathrm{PAC}^{ib,nm}_t = \kappa^{pac}_{ib}\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\widehat{rKB}_{t-1} - \widehat{ib}_{t-1}\bigr), \qquad \kappa^{pac}_{ib}=0.0763 \tag{8.7}$$

This term is backward-looking (no forward jumper), so it is compatible with the production
VAR (REGIME 0) and HYBRID (REGIME 2) regimes; the full-MCE (REGIME 1) branch replaces it with
a hand-rolled $m{=}1$ forward recursion. The chain coefficient
$\kappa^{pac}_{ib}=b_0(1-\rho_{ib})/[1-(1-b_0)\beta_{pac}\rho_{ib}]=0.0763$ is *derived* from
$b_0,\rho_{ib},\beta_{pac}$.

**Estimation and the AU PAC rejection.** The deep parameters $(b_0,b_1,b_2,b_3,\omega)$ are
the wp1044 calibration imported verbatim, because the strict-PAC restriction is *rejected* on
AU data. Table 8.1 contrasts the wp1044 calibration used in production against the AU
iterative-OLS estimate on a genuine **ex-mining** GFCF series.

**Table 8.1 — Non-mining business-investment short-run coefficients: wp1044 calibration (used in production) vs AU iterative-OLS (rejected)**

| Coefficient | wp1044 (USED IN PRODUCTION) | AU ex-mining OLS | t | Status / source |
|---|---|---|---|---|
| $b_0$ — ECM speed on $(\widehat{ib}-\ln IB^{nm})$ | **0.096** | 1.606 (SE 0.346) — explosive | 4.64 | wp1044-CALIBRATED; `results_business_inv_nm.txt` |
| $b_1$ — $\Delta\ln IB^{nm}$ lag 1 | **0.33** | 0.830 (SE 0.365) — explosive | 2.27 | wp1044-CALIBRATED |
| $b_2$ — $\Delta\ln IB^{nm}$ lag 2 | **0.11** | 0.561 (SE 0.335) | 1.68 | wp1044-CALIBRATED |
| $b_3$ — non-mining gap accelerator (on $\hat y^{nm}$) | **0.69** | −0.828 (SE 1.431) — wrong-signed, insig. | −0.58 | wp1044-CALIBRATED |
| $\omega_{ib}$ — PAC weight | **0.35** | 0.35 | — | wp1044-CALIBRATED |
| $\chi$ — PAC root | — | 0.5921 | — | (no valid restriction) |
| $\sigma$ — CES elasticity | $\sigma_{nm}=0.5366$ | 0.5366 | — | ESTIMATED (AU labour-FOC) |
| **$R^2$** | **0.83 (wp1044, FR data)** | **0.18** ($N=121$) | — | — |

On the ex-mining series the AU fit is $R^2=0.18$; the demand accelerator $b_3$ is statistically
insignificant *and wrong-signed* (t = −0.58); and the ECM-speed and AR coefficients hit their
explosive bounds ($b_0=1.61$, $b_1=0.83$). No valid PAC restriction survives. The aggregate
total-GFCF series is weaker still ($R^2\approx0.09$, $b_3$ insignificant, no valid $\chi$ root;
`results_business_inv.txt`, $N=120$). The verdict in the results file is explicit: "non-mining
REJECTS too $\to$ wp1044 Option-1 calibration is the correct fallback." The decisive point —
sharper than the single-sector draft could state — is that the rejection is **not** an
artefact of bolting rate-insensitive mining capex onto a services FOC: the rejection survives
re-estimation on the clean ex-mining series. The full diagnostic (the eleven specification
variants, the killer free-OLS lead-coefficient $\mathrm{PV}(\Delta\hat q)=-5.03$ against the
imposed +1, and the rejection of the terms-of-trade-augmented Option-2 target) is in
Appendix G. The interpretation is the standard small-open-economy response when local data
identify a block poorly: import the deep parameters from a larger, better-identified economy
(France) and let the country-specific dynamics enter through the surrounding model, the AU
shock variances, the AU-estimated E-SAT belief VAR, and the GDP/demand identity.

### 8.4 The Tobin's-Q capital-stock accelerator

The pure FR-BDF flow-target structure converges to the balanced-growth-path capital stock
very slowly: with depreciation-plus-growth $\delta_K+g_y/100\approx 0.021$/q and a weak
output-gap accelerator, the empirical non-mining-capital half-life is about **7 years**
(FR-BDF documents $\sim$40-year convergence as a consequence of its flow-target). Among the
reference models, only **PEER-A** converges materially faster, through a Tobin's-Q
capital-stock-gap term $a_4(q-1)$. AU-PAC adopts that mechanism (2026-06-25) as the final
term in (8.6),

$$\lambda_{kacc}\bigl[(\ell^{eff}_{t-1}+\lambda^N_{t-1}) - k^{nm}_{t-1}\bigr], \qquad \lambda_{kacc}=0.05 \tag{8.8}$$

— investment is pushed up when the **desired** capital stock (the exogenous
$\ell^{eff}+\lambda^N$, labour input plus labour-augmenting efficiency) exceeds the actual
non-mining capital stock $k^{nm}$. The accelerator is keyed off *exogenous* desired capital,
so the gap is zero at steady state, it adds **no** self-reinforcement, and it preserves the
1:1 TFP/labour$\to$GDP property of §8.2. It speeds convergence: the non-mining-capital
half-life falls from $\sim$7.2 years to $\sim$5.2 years. The coefficient is
**calibrated small** ($\lambda_{kacc}=0.05$): in the nesting estimation the capital-gap term
is right-signed but imprecise/insignificant, so the data weakly identify it and it is set
small rather than written back. This is the single biggest addition relative to the old
paper, whose investment ECM had no such term.

**Capital stock.** The accelerator's actual stock is the non-mining slice of the aggregate
capital stock built by the perpetual-inventory law,

$$k^{nm}_t = k^{nm}_{t-1} + \Delta k^{nm}_t + g_y \tag{8.9}$$

with $k^{nm}$ trending at $g_y$ (the K/Y ratio constant on the BGP), $\Delta k^{nm}$ the
non-mining slice of aggregate capital growth, and the aggregate growth following the exact
log-linear perpetual-inventory recursion with $\delta_K=0.0134$/q. The non-mining CES capital
share is $\alpha_{nm}=0.35$.

> **Three structural assumptions (recap).** The block's behaviour rests on three choices made in
> §8.2–§8.4: **(i)** the desired-investment target keys off the *exogenous* effective-labour
> trend $\ell^{eff,cyc}$, not capital-inclusive potential; **(ii)** the Tobin's-Q accelerator is
> keyed off *exogenous* desired capital, so its gap is zero at steady state and it adds **no**
> self-reinforcement; and **(iii)** together these pin $k^*=0$, so a permanent labour-supply or
> TFP shock raises GDP one-for-one and capital never chases its own output. Every result below
> inherits these three properties.

### 8.5 Selected parameters

**Table 8.2 — Key business-investment parameters**

| Parameter | Value | Role | Status |
|---|---|---|---|
| $b_0,b_1,b_2,b_3$ | 0.096 / 0.33 / 0.11 / 0.69 | ECM speed, two own-lags, gap accelerator | wp1044-CALIBRATED (PAC rejected on AU) |
| $\omega_{ib}$ | 0.35 | PAC growth-neutrality weight | wp1044-CALIBRATED |
| $\kappa^{pac}_{ib}$ | 0.0763 | growth-neutral PAC gain | DERIVED |
| $\lambda_{kacc}$ | 0.05 | Tobin's-Q capital-stock accelerator speed | CALIBRATED (cap-gap right-signed but insig.) |
| $\sigma_{nm}$ | 0.5366 | non-mining CES elasticity (loads $\widehat{rKB}$) | ESTIMATED (CES) |
| $\rho_{ib}$ | 0.694 | $\widehat{ib}$ target persistence | ESTIMATED (E-SAT aux) |
| $\rho_{rKB}$ | 0.162 | $\widehat{rKB}$ persistence | ESTIMATED (E-SAT aux) |
| $a^{rKB}_{uc}$ | 60.0 | user-cost-gap loading on $\widehat{rKB}$ | CALIBRATED |
| $\delta_K$ | 0.0134 | non-mining capital depreciation (/q) | CALIBRATED (PIM $\approx$ 5.4%/yr) |
| $\alpha_{CIT}$ | 0.02 | CIT-wedge loading in $uc^k$ | CALIBRATED |
| $w_{COE}/w_{LB}/w_{BBB}$ | 0.5 / 0.3 / 0.2 | WACC funding-mix weights | CALIBRATED |
| $w^{ib}_{nm}/w^{ib}_m$ | 0.79 / 0.21 | non-mining / mining flow shares | CALIBRATED (ABS 5204 T64) |

In the Status column, **ESTIMATED (CES)** marks a parameter identified from the non-mining
capital-demand first-order condition on AU factor-share data ($\sigma_{nm}$), while
**ESTIMATED (E-SAT aux)** marks a persistence parameter estimated inside the auxiliary
belief-VAR (E-SAT) companion that supplies the model's expectation objects — the persistent
target and user-cost states $\widehat{ib}$ and $\widehat{rKB}$ in (8.2)–(8.3). **wp1044-CALIBRATED**
means the value is the wp1044 (FR-BDF) short-run coefficient imported verbatim after the strict
PAC restriction was rejected on AU data (§8.3).

The business-investment deflator $\pi^{IB}$ enters $uc^k$ through a small ECM whose own
error-correction term $\alpha_{pib}=-0.086$ is insignificant and wrong-signed; we retain it
for the relative-price term and disclose its weakness. The reporting-only object
$\Delta\ln IB^{*,bar}$ (the classic FR-BDF $\kappa_{ib,y}\hat y - \sigma\Delta\widehat{rKB}$
accelerator target) feeds no model dynamics and is gated off by $\lambda_{hyst}=0$, retaining
only the neutral user-cost term so the reported $\ln IB$ trend reverts; it is a vestige of the
old-paper target form, not the live target.

### 8.6 Shocks

The short-run ECM residual $\varepsilon^{ib,nm}$ has AU-estimated std 0.0272 (fraction class).
The belief-VAR aux shocks $\varepsilon^{var,ib}$ (target) and $\varepsilon^{var,rKB}$ (user
cost) are declared for the companion but deliberately **left out of the production shocks
block** to avoid double-counting the realized laws. The user-cost/WACC channel also responds
to the monetary, corporate-spread, term-premium and leverage shocks documented in the
monetary (§13) and financial-accelerator (§14) chapters.

### 8.7 Signature dynamics: the monetary investment IRF

All IRF magnitudes in this section are the **production-VAR** responses — REGIME = 0, the
purely backward-looking regime used to generate the model's headline dynamics — read from the
canonical peak pack `dynare/paper_irf_peaks.txt` (cross-checked against `check_bk_var_report.txt`
and `audit_monetary_report.txt`). Each is quoted with its shock size. Fraction-class variables
(growth rates, gaps, log-levels) are reported as a percent; percent-class variables (inflation,
rates) as "%/q".

Under the headline **100bp monetary tightening** (production VAR; policy-size impulse
$0.25/\sigma$, scale $\approx$ 2.26), business-investment *growth* $\Delta\ln i^B$ reaches its
most negative value of **−0.261% @Q4** — the rate-sensitive non-mining leg reading the
persistent real WACC while error-correcting toward a falling capital target, damped by the
rate-insensitive mining leg. This investment-growth trough sits close to (and slightly ahead
of) the aggregate output-gap trough of **−0.339% @Q7** ($\hat y^{au}$) and the real-GDP trough
of **−0.366% @Q8** ($\ln Q$; chapter §13). The AUD appreciates, with $s^{gap}$ peaking at
**−0.624% @Q6**. The user cost moves up on impact ($uc^k$ +0.073 %/q @Q1). All levels revert
to $\approx 0$ over the long horizon (the model is long-run money-neutral), so the investment
level reverts likewise — the accelerator simply gets it there faster.

Business investment is also the loudest single channel in the **commodity**, **cost-push** and
**term-premium** shocks. A **10% commodity boom** (production VAR, scale 1.54) lifts
$\Delta\ln i^B$ to **+0.669% @Q2** — the mining-capex impulse, now honestly muted after the
2026-06 coupling rescale removed the former $\times$100 units leak (the old "+35%" surge). A
**1pp cost-push shock** (the non-mining VA-price shock $\varepsilon^{pQ}_{nm}$; scale 1.43)
gives $\Delta\ln i^B$ **−1.586% @Q3** — the largest investment response in the battery, driven
by the jump in the real user cost and a depreciated AUD. A **100bp term-premium shock**
($\varepsilon^{tp}$; scale 5.00) gives $\Delta\ln i^B$ **−0.672% @Q5**, working through the
long-rate legs of the blended WACC (§8.2). A **1pp foreign-demand shock** (scale 0.90) lifts
$\Delta\ln i^B$ only **+0.031% @Q3** — mildly expansionary.

In stochastic moments (production VAR, $N=20{,}000$; `check_moments_report.txt`), the simulated
standard deviation of $\Delta\ln i^B$ is **1.09$\times$** the data (sim 4.56 vs data 4.19,
fraction class $\times$100) — squarely within the O(1) target band and reasonable for an
investment-growth series whose data variance is inflated by COVID and the mining-capex cycle.

The qualitative reading carries forward from the old paper: a *moderate*, rate-sensitive
non-mining leg plus a *damping* rate-insensitive mining leg, now with a faster (accelerator-
assisted) capital convergence. Only the magnitudes are refreshed, and the rejection of the
strict wp1044 PAC restriction — at both the aggregate and the clean non-mining level — remains
the block's defining empirical result.


`\clearpage`{=latex}

------

**Part IV — Prices, wages, and the nominal block**

------

## 9. The value-added price core and the deflator system

### 9.1 Role in the model: a nominal anchor and a level-cointegration deflator block on a gap manifold

This chapter covers the model's entire price system: the non-mining value-added (VA)
price equation that is the GDP-deflator keystone, the composite GDP deflator, the
exchange-rate-bearing price *levels* that carry permanent nominal shocks, the eight
two-step Engle–Granger demand deflators, and the structural CPI aggregator. Two ideas
organise it.

First, the **nominal anchor**. The non-mining-market VA price $pQ^{lvl}_{nm}$ is the one
deflator that is itself driven by a forward expectations PAC and the FR-BDF CES
factor-price frontier; *every* other deflator — consumption, both investment legs, the
import/export blends, the government deflator — error-corrects *toward it*. Headline CPI
$\pi_{au}$ reads its first difference. So the VA price is the channel through which
expectations, factor costs (unit labour cost and the user cost of capital), and the real
exchange rate propagate into economy-wide price setting. It is treated first (§9.2–9.4),
then the deflators that anchor on it (§9.5–9.8), then the CPI aggregator (§9.9).

Second, **level cointegration on a gap manifold**. FR-BDF's deflators error-correct toward
*level* cointegrating relationships, but AU-PAC is a pure gap/deviation model
($\max|\text{steady state}| = 0$). The port resolves this by carrying a handful of
exchange-rate-bearing price *levels* as backward random-walk accumulators that live **off
the gap manifold**: $e^{lvl}$ (the nominal AUD price of USD), $pcm^{f,lvl}$ (foreign
commodity in USD), $pcm^{aud,lvl}=pcm^{f,lvl}+e^{lvl}$, the export-side oil pair
$p^{oil,usd,lvl}$/$p^{oil,aud,lvl}$, and the import-side fuel pair
$p^{fuel,usd,lvl}$/$p^{fuel,aud,lvl}$. Each carries a single unit root (Blanchard–Kahn
tolerated) and enters the model **only through stationary ECM target differences** — never
as a jumper, a gap, or a belief-VAR regressor — so the BK count is unchanged in every
regime (VAR purely backward, $\max|\mathrm{eig}(T)|=1.0$; HYBRID $n_{\exp}=3$,
$\max|\mathrm{eig}|=1.0875$; full-MCE $n_{\exp}=11$, $\max|\mathrm{eig}|=2.058$; all three
gates pass). This is the FR-BDF level-cointegration architecture mapped onto a gap model,
and it is what delivers the chapter's headline empirical result: a **permanent
exchange-rate pass-through** (§9.10) that coexists by construction with long-run monetary
neutrality.

A note on units (the two-class doctrine of §3 applies throughout). Inflation rates
$\pi_*$ and the deflator-trend anchor $\pi^{ss}_{au}$ are percent-class (%/q, reported
$\times 1$); price *levels* and gaps are fraction-class. The single steady-state quarterly
inflation anchor is $\pi^{ss}_{au}=0.625$ %/q ($\approx 2.5\%$ p.a., the RBA target),
calibrated; the foreign anchor is $\pi^{ss}_{us}=0.5$ %/q.

### 9.2 The VA-price keystone $pQ_{nm}$: target, dynamics, and the de-drift device

**Long-run target — the factor-price frontier.** The long-run non-mining VA price is the
CES dual cost function (FR-BDF eq 38): in the long run the VA deflator is a cost-share
average of unit labour cost and the user cost of capital. The implied target inflation is

$$\pi^{Q*}_t \approx \rho^{*}_{pQ}\,\pi^{Q*}_{t-1} + \gamma_{ULC}\,\Delta\ln ULC_t + \gamma_{UCK}\,\Delta\ln UC^K_t + (1-\rho^{*}_{pQ}-\gamma_{ULC})\,\bar\pi^{au}_t \tag{9.1}$$

with $\gamma_{ULC}=(1-\alpha_{nm})\,\sigma_{nm}$ and $\gamma_{UCK}=\alpha_{nm}\,\sigma_{nm}$.
AU-PAC does not code $\pi^{Q*}$ as a separate equation; instead the structural cost-push
enters the realised VA-price equation directly (the $\gamma_{ULC}$ / $\gamma_{UCK}$ terms in
(9.2)), and the canonical *belief* target is the var_model state $\widehat{\pi Q}$ of §9.3.

The CES dual was re-estimated **on the non-mining sector alone, using a domestic
(DFD/GNE) deflator** rather than aggregate GDP-IPD, which had injected mining export
prices and produced a spuriously low elasticity. The sector estimate is the substitution
elasticity $\sigma_{nm}=0.5366$ (t = 12.9, $R^2=0.61$) on a capital share
$\alpha_{nm}=0.35$, giving the live cost-push pass-throughs $\gamma_{ULC,nm}=0.3488$ and
$\gamma_{UCK,nm}=0.1878$ (jointly $\sigma_{nm}=0.5366$). These are close to FR-BDF's 2026
estimate ($\sigma\approx0.50$) and the retired pre-split aggregate calibration
($\sigma_{ces}=0.5178$), but are now data-justified for the non-mining sector. The
domestic-deflator gate passes; the baseline GDP-IPD gate does not.

**Short-run dynamics — the PAC plus three structural augmentations.** The live keystone is

$$\begin{aligned}
\Delta pQ^{lvl}_{nm,t} = {} & b^{pQ}_0\big(\widehat{\pi Q}_{t-1}-pQ^{cyc}_{nm,t-1}\big) + b^{pQ}_1\,\Delta pQ^{cyc}_{nm,t-1} + \mathrm{pac\_exp}_t + b^{pQ}_2\,\hat y_{nm,t} \\
& + \gamma_{ULC,nm}\big(\Delta\ln ULC_t-\bar\pi^{au}_t\big) + \gamma_{UCK,nm}\,\Delta\ln UC^K_t \\
& + \theta_{rer}\big(pcm^{aud,lvl}_{t-1}-pQ^{cyc}_{nm,t-1}\big) + \varepsilon^{pQ}_{nm,t} + \pi^{ss}_{au}
\end{aligned} \tag{9.2}$$

The first line is a standard PAC: an error-correction term pulling the price level toward
the belief target $\widehat{\pi Q}$ at speed $b^{pQ}_0$, intrinsic persistence on lagged
de-drifted VA-inflation ($b^{pQ}_1$), the closed-form discounted-sum projection of future
targets $\mathrm{pac\_exp}_t$ (§9.3), and a contemporaneous output-gap term $b^{pQ}_2$ that
is empirically zero. Three augmentations distinguish this block from a plain PAC:

1. **The CES factor-price frontier cost-push** ($\gamma_{ULC,nm}$, $\gamma_{UCK,nm}$),
   entered in gap form so it is steady-state-neutral ($\Delta\ln ULC=\bar\pi^{au}$ and
   $\Delta\ln UC^K=0$ at the steady state). This is the *empirically load-bearing activity
   channel*: the VA price responds to slack through marginal cost, not through a Phillips
   slope.
2. **The P-F real-RER backward error-correction** ($\theta_{rer}$): a slow pull of the VA
   price toward the exchange-rate-bearing AUD commodity-import level $pcm^{aud,lvl}$. It
   references only lagged levels, bypasses $\widehat{\pi Q}$ and the belief VAR, and so
   requires no h-vector regeneration. This is why permanent FX pass-through to *domestic
   VA* is near-zero (§9.10) even though *border* pass-through is fast.
3. **The de-drift device.** $pQ^{lvl}_{nm}$ trends at $\pi^{ss}_{au}$, but a trending level
   cannot sit inside a stationary gap model. Every self-referencing term in (9.2) reads a
   de-drifted companion $pQ^{cyc}_{nm}$ (steady state $=0$) instead of the trending level:

$$pQ^{cyc}_{nm,t} = pQ^{cyc}_{nm,t-1} + \big(pQ^{lvl}_{nm,t}-pQ^{lvl}_{nm,t-1}-\pi^{ss}_{au}\big) \tag{9.3}$$

   which strips the $\pi^{ss}_{au}$ drift each period. The detrended dynamics are
   bit-identical to a driftless specification; the device lets a trending nominal anchor
   live inside the gap manifold. This is the single most consequential structural feature
   of the block, and the one the earlier draft did not document.

### 9.3 The belief target $\widehat{\pi Q}$ and the PAC expectation term

The canonical cointegrating *belief* target is a pure-VAR E-SAT proxy for the CES dual
cost function. It projects $\widehat{\pi Q}$ onto the augmented E-SAT state (one-period
lags, var_model form):

$$\widehat{\pi Q}_t = \rho_{pQ,aux}\,\widehat{\pi Q}_{t-1} + a_{pQ,y}\hat y_{nm,t-1} + a_{pQ,i}\tilde\imath_{t-1} + a_{pQ,\pi}\tilde\pi^{au}_{t-1} + a_{pQ,u}\tilde u_{t-1} + a_{pQ,w}\tilde\pi^{w}_{t-1} + a_{pQ,GST}\tilde\tau^{GST}_{t-1} + \varepsilon^{aux,pQ}_t \tag{9.4}$$

After the industry split the target loads the **non-mining** gap $\hat y_{nm}$ (not the
aggregate $\hat y_{au}$), so it is consistent with the frozen clone belief h-vectors that
were generated from a VAR already excluding the mining-utilisation contamination — no
h-regeneration was required. Production values are $\rho_{pQ,aux}=0.334$ (90% CI
$[0.191,0.476]$), $a_{pQ,y}=0.043$ on the non-mining gap, and the wage loading
$a_{pQ,w}=0.4367$ (the AU Phase-U re-estimate). Compared with FR-BDF wp736 Table 4.4.4
($\rho_{pQ,aux}\approx0.70$, contemporaneous wage coefficient $\approx0.59$), AU-PAC is
less persistent and applies the wage loading to the *lagged* wage-inflation gap because
the var_model requires pure-VAR form.

The forward expectation term $\mathrm{pac\_exp}_t$ has two equivalent representations. The
full-MCE recursion is the forward discounted sum
$\mathrm{pac\_exp}_t=(1-b^{pQ}_0)\,\beta_{pac}\,\mathrm{pac\_exp}_{t+1}+b^{pQ}_0\,\Delta\widehat{\pi Q}_t$
with $\beta_{pac}=0.98$; the production-VAR representation is the frozen
discounted-sum **h-vector** projection onto lagged states. The largest h-vector loadings
are the non-mining gap (0.0734), the unemployment gap ($+0.0689$), the wage gap (0.0534),
the target lag (0.0332), the headline-inflation gap (0.0208), the non-market gap (0.0152),
the GST gap (0.0145), the dwelling gap (0.0139), the mining gap (0.0134), and the rate gap
($-0.0059$); all remaining legs are $O(10^{-3})$ or exactly zero. The belief is therefore a
*forward activity-and-wage* projection — dominated by the real-side gaps (non-mining
output and unemployment) and the wage gap, consistent with the CES cost-push reading of the
keystone, in which the VA price responds to slack through marginal cost.

**Estimation table — the VA-price short-run coefficients.** Phase-L2 iterative OLS,
ex-mining domestic series, $N=108$; the CES elasticity from the non-mining labour FOC; the
P-F RER speed from a two-step Engle–Granger ($T=223$, 1970Q2–2025Q4):

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $b^{pQ}_0$ (EC speed on $\widehat{\pi Q}-pQ$) | 0.2577 | 4.55 | 108 | estimated (re-transcribed 2026-07-03) | `results_va_price.txt` |
| $b^{pQ}_1$ ($\pi Q$ lag, persistence) | 0.3037 | 3.30 | 108 | estimated (re-transcribed 2026-07-03) | `results_va_price.txt` |
| $b^{pQ}_2$ (contemp $\hat y_{nm}$) | −0.0760 | −0.77 | 108 | estimated (wrong-signed, insig.) | `results_va_price.txt` |
| $\gamma_{ULC,nm}=(1-\alpha_{nm})\sigma_{nm}$ | 0.3488 | — | — | estimated ($\sigma_{nm}=0.5366$, t = 12.9) | `results_ces_nm_deflator_retest.txt` |
| $\gamma_{UCK,nm}=\alpha_{nm}\sigma_{nm}$ | 0.1878 | — | — | estimated (same CES) | `results_ces_nm_deflator_retest.txt` |
| $\theta_{rer}$ (P-F real-RER EC speed) | 0.0067 | 5.04 | 223 | estimated ($R^2_{SR}=0.359$) | `results_va_price_rer_ecm.txt` |
| $a$ (LR FX→VA-price weight, P-F) | 2.3444 | 7.78 | 223 | imposed-shaped (EG-ADF −1.496, borderline) | `results_va_price_rer_ecm.txt` |
| $\rho_{pQ,aux}$ ($\widehat{\pi Q}$ persistence) | 0.334 | — | — | estimated (90% CI [0.191,0.476]) | E-SAT aux |
| $a_{pQ,y}$ / $a_{pQ,w}$ (gap / wage loadings) | 0.043 / 0.4367 | — | — | estimated | E-SAT aux |
| $a_{pQ,GST}$ (GST-gap loading) | 0.05 | — | — | calibrated | — |
| $\beta_{pac}$ (PAC discount) | 0.98 | — | — | calibrated (shared) | — |

Three points carry the honesty register. (i) $b^{pQ}_0=0.258$ is roughly $5\times$ the
FR-BDF wp1044 value of 0.05 — the AU ECM regressor is the structural price-level gap
$\widehat{\pi Q}-pQ$ (the var_model state), not the FR-BDF output-gap-lag proxy; the larger
speed is the AU-vs-FR ECM-speed gap catalogued for every PAC block. (ii) $b^{pQ}_2$ is
wrong-signed and insignificant ($-0.076$, t = −0.77): the activity→VA-price channel runs
through the CES cost-push ($\gamma_{ULC,nm}+\gamma_{UCK,nm}=0.5366$), **not** a Phillips
slope, which is $\approx0$ here. Under the OLS-over-calibration rule the wrong-signed
estimate is written back verbatim. (iii) For P-F, the long-run FX weight $a=2.3444$ is
strongly significant in level but the EG-ADF residual statistic is borderline ($-1.496$ vs
the $\approx-3.4$ clean-cointegration threshold); the ~55-year foreign-price trend means AU
data cannot sharply separate the long-run weight, so $a$ is FR-BDF-shaped while the
load-bearing object is the strongly significant **speed** $\theta_{rer}=0.0067$. The
genuine VA-price slope to slack is therefore the cost-push, not a Phillips term — and the
old "flattest CPI of all peers, a deliberate property" framing has been retired (it was a
wage-slope-on-PV muting artifact, since corrected in the wage block). The wage inflation
that feeds this block — through the belief loading $a_{pQ,w}$, the government deflator, and
the rent leg — is now the AENA compensation-per-employee series (§8): the wage Phillips is
re-estimated with intrinsic persistence $\lambda_w=0.356$, **no** backward $\gamma_w$
consumer-price indexation ($\gamma_w=0$), and the slack slope $\kappa_w=351.7$ on the
present-value unemployment-gap scale (a fraction-class rescale that delivers an effective
$\approx0.644$ %/q per 1pp of unemployment gap).

### 9.4 The composite GDP deflator, the Divisia $\pi^Q$, and the domestic concept $\pi^{Q,dom}$

The aggregate GDP-deflator level is a fixed-weight (I-O VA-bridge) blend of four slices:

$$pQ^{lvl}_t = w^{pQ}_{nm}\,pQ^{lvl}_{nm} + w^{pQ}_m\big(p^{Qm}_{lvl}+\tau_t\big) + w^{pQ}_{nmk}\,p^{Qg}_{lvl} + w^{pQ}_{dw}\big(p^{Qdw}_{lvl}+\tau_t\big), \quad \tau_t\equiv pQ^{lvl}_{nm}-pQ^{cyc}_{nm} \tag{9.5}$$

with weights $w^{pQ}_{nm}=0.6057$, $w^{pQ}_m=0.1166$, $w^{pQ}_{nmk}=0.1849$,
$w^{pQ}_{dw}=0.0928$ (all imposed I-O VA shares; the four now sum to exactly $1.0000$ after
the non-mining weight absorbed the small agriculture price slice, which rides
$pQ^{lvl}_{nm}$). The driftless mining and dwellings slices are lifted by the trend
$\tau_t=pQ^{lvl}_{nm}-pQ^{cyc}_{nm}$ so the composite trends coherently. This is a
**four-slice** blend: the earlier draft wrote only two slices and treated the non-market and
dwellings branches as inert; both now carry live weights and the dwellings slice carries the
structuralised rent deflator (§9.9). The mining VA deflator itself is a thin
world-price-taker accumulator that reads the AUD commodity-price change plus a permanent-ToT
innovation, $\pi^{Qm}_t=\rho_{pQm}\pi^{Qm}_{t-1}+\alpha_{pQm}\big(\Delta\ln pcom_t+\Delta
e^{lvl}_t+\varepsilon^{tot}_{perm,t}\big)+\alpha^{(1)}_{pQm}(\cdot)_{t-1}$, with an estimated
contemporaneous pass-through $\alpha_{pQm}=1.2194$ (an overshoot above one — bulk contract
prices vs the broad index), a near-zero one-quarter contract lag
$\alpha^{(1)}_{pQm}=-0.0265$, and persistence $\rho_{pQm}=0.2226$; it feeds $pQ^{lvl}$ via
$p^{Qm}_{lvl}$ and is documented in the mining and commodity chapter (§4).

Reported aggregate VA-price inflation $\pi^Q$ is a **Divisia** index: the fixed-weight
first difference plus a second-order current-nominal-share reweighting correction that is
identically zero at order 1 (so the production solution is bit-identical) and live at
order $\geq2$. For the household price system the model also defines a *domestic*
VA-inflation concept that strips the mining slice (export prices households never pay) and
renormalises to the domestic basket:

$$\pi^{Q,dom}_t = \frac{\big(\Delta pQ^{lvl}_t - \pi^{ss}_{au}\big) - w^{pQ}_m\,\Delta p^{Qm}_{lvl,t}}{1-w^{pQ}_m} + \pi^{ss}_{au} \tag{9.6}$$

$\pi^{Q,dom}$ is consumed by the food and trimmed-mean CPI legs and by the user-cost real
deflator; producer-side consumers (export price, real wage) deliberately stay on the
aggregate $\pi^Q$. This ex-mining concept and the Divisia treatment are both new relative
to the earlier draft.

### 9.5 The exchange-rate-bearing price levels and the permanent Dutch-disease RER trend

The off-manifold price levels are backward random-walk accumulators. The foreign commodity
USD level and the nominal FX level are

$$pcm^{f,lvl}_t = pcm^{f,lvl}_{t-1} + \varepsilon^{pcm_f}_t \tag{9.7}$$

$$e^{lvl}_t = e^{lvl}_{t-1} + \varepsilon^{e}_{perm,t} + \big[(\bar s_t + s^{gap}_t)-(\bar s_{t-1}+s^{gap}_{t-1})\big] \tag{9.8}$$

with the sign convention $e^{lvl}$ / $s^{gap}$ / $\bar s$ UP = AUD **depreciation**. The
nominal FX level carries the **full** real-RER change: the permanent trend $\bar s$ plus
the transitory gap $s^{gap}$, plus a permanent FX innovation $\varepsilon^{e}_{perm}$. This
is the central design property. A *monetary* shock moves $s^{gap}$ but reverts it, so it
produces **zero permanent FX move** and Q200 neutrality is preserved by construction. A
*permanent* shock (commodity trend or $\varepsilon^{e}_{perm}$) re-levels $e^{lvl}$
durably. The commodity-in-AUD and oil-in-AUD competitor levels follow mechanically,
$pcm^{aud,lvl}_t = pcm^{f,lvl}_t + e^{lvl}_t$ and
$p^{oil,aud,lvl}_t = p^{oil,usd,lvl}_t + e^{lvl}_t$, with the oil USD level accumulating the
transitory commodity-price change plus a **permanent ToT** innovation,
$p^{oil,usd,lvl}_t = p^{oil,usd,lvl}_{t-1} + \Delta\ln pcom_t + \varepsilon^{tot}_{perm,t}$.
The oil pair serves the *export* target. A parallel **fuel** pair serves the *energy-import*
target (§9.7): $p^{fuel,usd,lvl}_t = p^{fuel,usd,lvl}_{t-1} + \beta_{fp}\big(\Delta\ln pcom_t
+ \varepsilon^{tot}_{perm,t}\big) + \varepsilon^{fuel}_t$ with an estimated commodity
pass-through $\beta_{fp}=0.9253$ (t = 6.1) and an idiosyncratic import-fuel shock
$\varepsilon^{fuel}$ (refinery-margin/composition residual, std 11.42 %/q, reaching only the
5%-weighted energy-import leg), and $p^{fuel,aud,lvl}_t=p^{fuel,usd,lvl}_t+e^{lvl}_t$. This
import-side split (new since the earlier draft) separates the at-the-dock **fuel** price
Australia pays from the broad **oil/bulk** index its exports realise.

The permanent **Dutch-disease RER trend** is new (merged efb17bf, 2026-06-25) and is the
substantive change from the earlier draft, which carried only the transitory gap in
$e^{lvl}$:

$$\bar s_t = -\,\theta^{rer}_{com}\,\overline{pcom}_t, \qquad \theta^{rer}_{com}=0.107 \tag{9.9}$$

The equilibrium real exchange rate appreciates with the permanent commodity-price trend
($\bar s<0$ = appreciation). The elasticity $\theta^{rer}_{com}=0.107$ is estimated as the
cointegrating levels elasticity of the trade-weighted index on the commodity price
($\ln\mathrm{TWI}\sim\ln pcom$). Crucially, $\bar s$ enters **only** the I(1) export/import
level targets and $e^{lvl}$ — never the stationary $s^{gap}$ or any growth equation; an
earlier attempt to route it through growth blew up the model's moments and was reverted.
The permanent leg then flows on to $pcm^{aud,lvl}$, $p^{oil,aud,lvl}$, the mining VA
deflator, $pQ^{lvl}_{nm}$, and the tradeable CPI leg through $e^{lvl}$ (they read
$e^{lvl}$, not $s^{gap}$) — nominal consistency.

There are now **three** permanent nominal shocks, not the earlier draft's two:
$\varepsilon^{e}_{perm}$ (permanent FX level, std 1.0 in the percent class — i.e. a $\approx1\%$
permanent depreciation, after the 2026-07-03 units fix that put $e^{lvl}$ in the percent
class alongside its consumers), $\varepsilon^{tot}_{perm}$ (permanent ToT/commodity trend,
std 0.05, the live permanent channel — deliberately small, since a permanent terms-of-trade
shift is rare and the high commodity persistence is carried by the slow *transitory*
reversion, not a large permanent shock), and $\varepsilon^{pcm}_f$ (permanent
foreign-commodity USD level, std 1.0 but inert — secondary to $\varepsilon^{tot}_{perm}$).

### 9.6 The eight two-step Engle–Granger demand deflators: general form

Each demand component's deflator error-corrects toward an FX-bearing cointegrating *price
level*. The general short-run form is

$$\pi^j_t = \rho_j\,\pi^j_{t-1} + \alpha_j\,\pi^Q_t + (1-\rho_j-\alpha_j)\,\bar\pi^{au}_t + b^j_{sr}\,\Delta(\text{FX-lvl})_t + b^j_{ECM}\big(p^{j,*}_{t-1}-p^{j,lvl}_{t-1}\big) + \varepsilon^j_t \tag{9.10}$$

The realised level accumulates the deflator's deviation from the anchor plus the SS trend,
e.g. $p^{M,ne,lvl}_t = p^{M,ne,lvl}_{t-1} + (\pi^{M,ne}_t-\bar\pi^{au}_t) + \pi^{ss}_{au}$.
**Growth-neutrality**, the property the old reduced forms had and this block keeps: at the
steady state every FX level is constant ($\Delta(\text{FX-lvl})=0$), the cointegrating gap
is zero, so the ECM and short-run terms vanish and the deflator inherits $\pi^{ss}_{au}$ —
bit-identical to the old reduced forms in detrended dynamics — but now the *cumulative*
price trajectory is pinned to a genuine target level.

**Estimation honesty — borderline cointegration.** One caveat carries through every new
ECM. Australia's ~55-year foreign-price trend means the Step-1 Engle–Granger ADF residual
statistics are borderline (between $-1.5$ and $-2.8$, against the $\approx-3.4$ clean
threshold). Consequently the **long-run cointegrating weights are FR-BDF-anchored** where
AU data cannot sharply separate them, and what is genuinely AU-estimated and (with one
exception) strongly significant is the **ECM adjustment speed** and the **short-run
pass-through** in each block. We flag the imposed weights explicitly below.

### 9.7 The border deflators: imports, energy, and exports

**P-D — Non-energy imports.** The target mixes the domestic VA price and the AUD
foreign-competitor level; the short run passes the *change* in the competitor level through
fast (at-the-dock ERPT):

$$p^{M,ne,*}_t = \beta^{pm}_0\,pQ^{lvl}_{nm,t} + (1-\beta^{pm}_0)\,pcm^{aud,lvl}_t \tag{9.11}$$

This replaces the perverse contemporaneous flow $\beta_{pm,ne}\,s^{gap}_t$ of the earlier
reduced form (whose OLS coefficient came back at $-8.59$). The headline AU finding is that
**border pass-through is fast and near-complete**: the unconstrained long-run FX coefficient
is 0.96, and the short-run pass-through from exchange-rate (trade-weighted-index)
depreciation is 0.55 (t = −15.1; the estimated $\Delta\ln\mathrm{TWI}$ coefficient, distinct
from the separate short-run VA-price leg $\Delta\ln pQ_{nm}$ in the same regression). We
impose the conservative FR-BDF $(1-\beta^{pm}_0)=0.56$ long-run weight rather than the
unconstrained 0.96 because the EG-ADF is borderline ($-2.77$); the AU-estimated
$\beta^{pm}_0=0.43$ on the VA price is itself extremely close to the FR-BDF split.

**P-B — Energy imports.** Overwhelmingly fuel; error-corrects to fuel-in-AUD,
$p^{M,e,*}_t=\beta^{pm,e}_0\,p^{fuel,aud,lvl}_t+(1-\beta^{pm,e}_0)\,pQ^{lvl}_{nm,t}$, and the
short run passes the change in the fuel level through (fast at-the-dock ERPT). The block is
**calibrated** (no clean AU energy-import-price split): fuel-in-AUD weight 0.80, short-run
pass-through 0.80, ECM speed 0.10 (energy adjusts fast). Both legs were re-pointed from the
broad oil/bulk level to the dedicated import-side **fuel** level $p^{fuel,aud,lvl}$ (§9.5),
which passes $\beta_{fp}=0.93$ of the commodity index plus an idiosyncratic fuel shock — so
household energy prices track the fuel Australia actually imports, not export-side iron ore.
This fuel-dominated near-complete pass-through produces the largest of the permanent FX
elasticities (§9.10). The composite import deflator is
$\pi^M=w^m_{ne}\pi^{M,ne}+w^m_e\pi^{M,e}$ with $w^m_{ne}=0.95$, $w^m_e=0.05$.

**P-E — Exports.** Australia is a commodity price-taker, so the export price tracks
world-commodity-in-AUD almost mechanically,
$p^{X,*}_t=w^{px}_{va}\,pQ^{lvl}_{nm,t}+(1-w^{px}_{va})\,p^{oil,aud,lvl}_t$. The short-run
commodity-plus-FX pass-through $b^{px}_{sr}=0.5565$ (t = 27.3, $R^2_{SR}=0.90$) is the
strongest and best-identified coefficient in the entire deflator block. The model's
$w^{px}_{va}=0.32$ is the AU estimate renormalised to the two-way share
$0.2521/(0.2521+0.5163)$; the ECM speed $b^{px}_{ECM}=0.0347$ is the one block whose
adjustment coefficient is itself borderline (t = −1.53), retained under the
OLS-over-calibration convention. The legacy single-equation FX/commodity coefficients
($\beta_{px}$, $\alpha_{pcom}$) are retired but kept declared, FX now entering through the
$p^{oil,aud,lvl}$ target.

**Estimation table — the four AU-estimated border/consumption ECMs.** Two-step
Engle–Granger, HAC lag 4:

| Block | Object | Value | t | N | Status | Source |
|---|---|---|---|---|---|---|
| P-D import | $\beta^{pm}_0$ (VA-price LR weight) | 0.44 (free 0.4255, t = 11.5) | — | 223 | imposed-theory (EG-ADF −2.77) | `results_import_price_ecm.txt` |
| P-D import | $b^{pm}_{sr}$ (SR FX pass-through) | 0.5494 | −15.14 | 223 | estimated ($R^2=0.575$) | `results_import_price_ecm.txt` |
| P-D import | $b^{ne}_{ECM}$ (ECM speed) | 0.0255 | −2.27 | 223 | estimated | `results_import_price_ecm.txt` |
| P-E export | $w^{px}_{va}$ (VA-price LR weight) | 0.32 (free 0.2521, t = 5.02) | — | 174 | estimated-renormalised (EG-ADF −1.84) | `results_export_price_ecm.txt` |
| P-E export | $b^{px}_{sr}$ (SR commodity+FX) | 0.5565 | 27.31 | 174 | estimated ($R^2=0.90$) | `results_export_price_ecm.txt` |
| P-E export | $b^{px}_{ECM}$ (ECM speed) | 0.0347 | −1.53 | 174 | estimated (borderline) | `results_export_price_ecm.txt` |
| P-A cons. | $\omega_{pc}$ (import content of HFCE) | 0.2162 (free 0.20, t = 4.6) | — | 184 | imposed (ABS 5209 I-O, direct+indirect) | `results_consumption_deflator_ecm.txt` |
| P-A cons. | $b^{pc}_{ECM}$ (ECM speed) | 0.0888 | 9.55 | 184 | estimated ($R^2=0.76$) | `results_consumption_deflator_ecm.txt` |

### 9.8 Consumption, investment, and government deflators

**P-A — Consumption.** The previously dead consumption-deflator ECM is active. The price
error-corrects toward a VA-plus-non-energy-import target and the short run is a fast
pass-through composite plus a GST-rate-gap leg:

$$p^{C,*}_t = (1-\omega_{pc})\,pQ^{lvl}_{nm,t} + \omega_{pc}\,p^{M,ne,lvl}_t \tag{9.12}$$

$$\pi^c_t = (1-\omega_{pc})\big[w^{c}_{nm}\,\Delta pQ^{lvl}_{nm,t} + w^{c}_{nmk}\,\pi^g_t\big] + \omega_{pc}\,\pi^{M,ne}_t + b^{pc}_{ECM}\big(p^{C,*}_{t-1}-p^{C,lvl}_{t-1}\big) + \alpha_{GST}\,\tau^{GST}_{gap,t} + \varepsilon^{pc}_t \tag{9.13}$$

This is a re-specification relative to the earlier draft. Core consumer inflation is now a
fast-pass-through composite of contemporaneous non-mining-**market** VA inflation and the
non-market-**public** price $\pi^g$, split between the two by ABS 5209 input–output
core-HFCE composition shares: $w^{c}_{nm}=0.8484$ on the market VA leg and
$w^{c}_{nmk}=0.1516=1-w^{c}_{nm}$ on the public leg. (These composition weights sit *inside*
the domestic basket and are distinct from the total domestic elasticity that the Step-1
diagnostic regression returns, $a_{vapq}=0.8575$, t = 59.7 — the latter measures the
combined VA-price loading in the cointegrating level, not the market-vs-public split.) The
composite is then augmented by the non-energy import leg at $\omega_{pc}$, plus the lagged
level error-correction, plus a GST-rate-gap pass-through $\alpha_{GST}=0.05$. The earlier
draft's own-lag $\rho_{pc}\,\pi^c_{t-1}$ and its $\gamma_{oil}\,\Delta\ln pcom$ oil leg are
**both gone**: $\gamma_{oil}$ is retired ($\gamma_{oil}=0$, discarded as insignificant and
wrong-signed in AU OLS; it survives only in the frozen belief Phillips as
$\gamma_{oil,belief}=0.0239$). Following FR-BDF wp1044 §3.6.1, the CPI target uses the
*non-energy* import price. Two estimation results matter: the AU-estimated ECM speed
$b^{pc}_{ECM}=0.0888$ (t = 9.6) is the second-best-identified coefficient in the block and
replaces the wp1044 calibration of 0.07; and the imposed import weight $\omega_{pc}=0.2162$
is now taken from the ABS 5209 input–output tables (direct-plus-indirect import content of
household final consumption), corroborated by the free Step-1 diagnostic weight of 0.20.
This structurally low import content is the source of the genuinely low consumer-level FX
pass-through documented in §9.10.

**Investment deflators.** Business and housing investment deflators error-correct toward
import-weighted level targets,
$p^{IB,*}_t=\omega_{pib}\,pQ^{lvl}_{nm}+(1-\omega_{pib})\,p^{M,lvl}$ and
$p^{IH,*}_t=\omega_{pih}\,pQ^{lvl}_{nm}+(1-\omega_{pih})\,p^{M,lvl}$, with import linkage
running through the composite $p^{M,lvl}$ rather than a dedicated FX competitor level. The
business weight $\omega_{pib}=0.678$ (= 1 − import content 0.322) and ECM speed
$b^{pib}_{ECM}=0.07$ are FR-BDF-calibrated. The housing weight is now **estimated** at
$\omega_{pih}=0.9626$ — a substantive correction from the earlier draft's FR-BDF 0.17. The
value is the convex renormalisation of the Step-1a free cointegrating coefficients
($a_{vapq}=1.2129$, t = 125.1; $a_m=0.0472$, t = 1.87), i.e.
$0.9626 = a_{vapq}/(a_{vapq}+a_m)$; the Step-1b directly-constrained estimate was $1.2802$
(t = 106.9), which falls outside the convex $[0,1]$ interval and is therefore replaced by the
renormalised weight written back to the model. Dwellings are domestically produced, so the
housing-investment deflator tracks the GDP deflator nearly one-for-one and the block is
effectively reporting-only (ECM speed 0.0080, t = 1.38).

**P-G — Government.** The one **mechanical** FR-BDF rule (Eq 92): government output prices
track public-sector unit labour costs,

$$\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\big(\pi^{w,nmk}_t - \Delta\ln prod^{pub}_t\big) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t \tag{9.14}$$

with $\rho_{pg}=0$ (the AU OLS estimate of $-0.4711$ was discarded), public productivity
growth $prod^{pub}\approx0$ (Baumol), and $\alpha_{pg}=0.54$ — so
$\pi^g=0.54\,(\pi^{w,nmk}-prod^{pub})+0.46\,\bar\pi^{au}$. The AU standalone-OLS wage-share
estimate (0.0355, insignificant) was rejected in favour of the FR-BDF structural value.

### 9.9 CPI composition: $\pi^{Q,dom}$, estimated component legs, GST, and rents

Headline CPI is a structural aggregate of estimated component legs, built so that iron-ore
export prices never enter household prices:

$$\pi^{au}_t = w^{cpi}_{food}\,\pi^{food}_t + w^{cpi}_{energy}\,\pi^{energy}_t + w^{cpi}_{rent}\big(\bar\pi^{au}_t + \pi^{Q,dw}_t\big) + \big(1-w^{cpi}_{food}-w^{cpi}_{energy}-w^{cpi}_{rent}\big)\,\pi^{core}_t \tag{9.15}$$

with basket weights $w^{cpi}_{food}=0.17$, $w^{cpi}_{energy}=0.07$, $w^{cpi}_{rent}=0.065$
(ABS 6401). Three features define the composition.

**(i) A domestic VA concept.** Food and the trimmed mean read $\pi^{Q,dom}$ (eq 9.6, the
ex-mining domestic VA inflation) plus a world-commodity-in-AUD leg
($\Delta\ln pcom + \Delta e^{lvl}$); energy reads import inflation plus the commodity-in-AUD
leg; core *is* the consumption deflator, $\pi^{core}=\pi^c+\varepsilon^{pi}$ (a CPI-specific
residual). The food own-lag is $\rho_{food}=0.40$.

**(ii) The component pass-throughs are estimated, not calibrated.** On ABS 6401 component
series the food/energy legs are 3–6× cooler than the old calibrations once $\varepsilon^{pcom}$
carries its honest standard deviation. The CPI moment ratio falls from 1.51 to 1.10 against
data.

**(iii) Rents reach the CPI.** The dwelling rent deflator — previously a dead-end AR(1) — is
structuralised, $\pi^{Q,dw}_t=\rho_{pdw}\,\pi^{Q,dw}_{t-1}+\phi^w_{pdw}\,\pi^{w,gap}_t+\varepsilon^{pdw}_t$,
with a contemporaneous (downstream, no simultaneity loop) wage pass-through; headline CPI
gains the convex rent leg $w^{cpi}_{rent}(\bar\pi^{au}+\pi^{Q,dw})$, making the 2022–25 rents
story visible to the policy rule. The un-zeroed dwelling slice
($w^{pQ}_{dw}=0.0928$) lets structuralised rents reach $\pi^Q\to\pi^c\to\pi^w$.

**Estimation table — CPI component legs.** ABS 6401 components and RBA wage series:

| Leg | Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|---|
| Food ← $\pi^{Q,dom}$ | $\delta_{food,piQ}$ | 0.2831 | 3.25 | 142 | estimated | `results_cpi_components.txt` |
| Food ← world commodity | $\delta_{food,pcom}$ | 0.0346 | 2.51 | 142 | estimated | `results_cpi_components.txt` |
| Energy ← imported fuel | $\delta_{energy,pm}$ | 0.0660 | 0.51 | 142 | estimated (insig., right-signed) | `results_cpi_components.txt` |
| Energy ← commodity | $\delta_{energy,pcom}$ | 0.0989 | 1.85 | 142 | estimated | `results_cpi_components.txt` |
| Rent persistence | $\rho_{pdw}$ | 0.6848 | 11.22 | 121 | estimated ($R^2=0.57$) | `results_rent_cpi.txt` |
| Rent ← wage gap | $\phi^w_{pdw}$ | 0.0967 | 3.32 | 121 | estimated | `results_rent_cpi.txt` |
| GST pass-through | $\alpha_{GST}$ | 0.05 | — | — | calibrated | — |
| Trimmed mean ← $\pi^{Q,dom}$ | $\delta_{trim,piQ}$ | 0.70 | — | — | calibrated (report-only) | — |

### 9.10 Signature dynamics: cost-push, and permanent exchange-rate pass-through

**Cost-push shock ($\varepsilon^{pQ}_{nm}$).** The keystone's own shock is the model's
canonical supply shock. At a 1pp non-mining cost-push (scale 1.43): VA-price inflation
$\pi^Q$ rises **+1.045 ann.pp** and headline CPI $\pi_{au}$ **+0.819 %/q @Q1** on impact,
the consumption deflator $\pi_c$ **+1.120 %/q @Q1** and wage inflation $\pi_w$ +0.966; the
AUD depreciates sharply ($s^{gap}$ +5.262 @Q2), business investment growth contracts
($\Delta\ln i^B$ −2.391 @Q3), and output rises modestly early ($\ln Q$ +0.145 @Q2) before
the central bank leans against the inflation. This is the canonical signature: the deflator
that anchors every other price moves, the currency adjusts, and policy responds. (At 1
standard deviation the same shock gives $\pi_{au}$ +0.571, $s^{gap}$ +3.670, $\pi_w$ +0.674,
$\ln Q$ +0.101.) These cost-push magnitudes are carried from the pre-AENA-wage-switch IRF
vintage; the qualitative signature is unchanged, but the wage-side numbers in particular are
pending a full re-pin under the current wage Phillips ($\gamma_w=0$, so the cost-push no
longer feeds wages through consumer-price indexation).

**Permanent exchange-rate pass-through — the headline pricing result.** Under a permanent
$+1\sigma$ depreciation (the random-walk $\varepsilon^{e}_{perm}$, orthogonal to the monetary
shock; the shock re-levels the nominal FX $e^{lvl}$ @Q200 $=0.99959\approx1\%$, the
normaliser), the long-run pass-through onto each price level — level @Q200 divided by the
permanent FX move — is:

**Table 9.1 — Permanent exchange-rate pass-through by price level (@Q200)**

| Price level | @Q40 | @Q200 | pass-through @Q200 |
|---|---|---|---|
| Import (non-energy) $p^{M,ne,lvl}$ | +0.538 | +0.571 | **0.571** |
| Energy import $p^{M,e,lvl}$ | +0.721 | +0.805 | **0.805** |
| Export $p^{X,lvl}$ | +0.606 | +0.688 | **0.688** |
| VA price (non-mining) $pQ^{lvl}_{nm}$ | +0.021 | +0.025 | **0.025** |
| Consumer $p^{C,lvl}$ | +0.130 | +0.143 | **0.143** |

Source: `permanent_fx_irf_report.txt` (price-level responses in percent to a $+1\sigma$,
$\approx1\%$ permanent FX depreciation, so the level @Q200 equals the pass-through column;
$e^{lvl}$ is now percent-class after the 2026-07-03 units fix). The structure of this asymmetry is the central
pricing finding. **Border ERPT is fast and near-complete** (import 0.571, energy 0.805,
export 0.688): at-the-dock prices track the FX-bearing competitor levels almost fully.
Pass-through is genuinely low **only at the consumer level** (0.143, through the low
$\omega_{pc}=0.2162$ import weight in $\pi^c$) and on **domestic value
added** (0.025, through the very slow real-RER ECM speed $\theta_{rer}=0.0067$). The earlier
"FX→CPI $\approx$ 0" diagnosis was therefore a *downstream-of-the-border* phenomenon: the border
pass-through was always near-complete; what is low is the domestic-content share that
insulates the consumer basket. The consumer figure is now **0.143** (the earlier draft
quoted 0.151).

**Reconciliation: permanent pass-through ↔ monetary neutrality.** The two results coexist
by construction. Under the same permanent FX shock the real economy is untouched — $\ln Q$,
$s^{gap}$, and $\hat y_{au}$ all revert to $\approx0$ @Q200 — so only nominal price *levels*
move permanently, as a permanent nominal shock requires. Symmetrically, under a 100bp
monetary tightening the FX move is purely transitory: the $e^{lvl}$ law (9.8) absorbs only
the reverting gap change $(s^{gap}_t-s^{gap}_{t-1})$ and the permanent shocks are zero, so
every price level reverts to $\approx0$ @Q200 and long-run monetary neutrality holds (the
monetary IRF gives $\pi^Q$ −0.246 ann.pp @Q4 and CPI −0.047 %/q, both reverting). The
permanent-ToT shock $\varepsilon^{tot}_{perm}$ closes the loop on the Dutch-disease story:
it is real-neutral on the GDP *level* and output gap (@Q200 $\ln Q\approx0$,
$\hat y_{au}\to0$) but produces a **permanent real-exchange-rate appreciation** carried by
the *trend* $\bar s$, not the stationary gap. A unit permanent commodity-price innovation
(REGIME=0) leaves $\bar s\to-0.107$ permanently (a real appreciation, $\bar s<0$) and
re-levels the nominal FX $e^{lvl}\to-0.0925$ consistently, while the stationary $s^{gap}$
stays bounded (it settles at $\approx+0.014$, a small NFA-composition offset, and does *not*
inherit the permanent shift). The resource boom therefore shows up as a durable
relative-price/RER trend, not a permanent output loss. The pass-through is permanent under
permanent shocks and transitory under
transitory shocks: the FR-BDF level-cointegration deflator system mapped onto a gap model
that preserves both the production VAR's bounded backward transition
($\max|\mathrm{eig}(T)|=1.0$) and long-run neutrality.

### 9.11 Reference-model placement and limitations

The deflator block is a faithful port of the FR-BDF (wp736 / wp1044) two-step Engle–Granger
system: each demand deflator error-corrects toward an FX-bearing cointegrating level; the
CPI target uses the non-energy import price (wp1044 §3.6.1); the government deflator is the
mechanical public-services-as-wage-cost rule (Eq 92). The AU innovation is mapping FR-BDF's
*level* cointegration onto a pure gap model via the off-manifold random-walk price levels
(§9.5). ECB-MC (wp3119) carries comparable two-step ECM deflators; AU-PAC's $\pi^{Q,dom}$
ex-mining concept and the explicit four-leg CPI aggregator (food, energy, convex rent, and
core) are AU-specific, as is the permanent Dutch-disease RER trend $\bar s$. PEER-A runs ECM-everywhere deflators with
adaptive expectations ($\approx$ the AU-PAC VAR regime); the energy/non-energy import split and the
rent→CPI structuralisation are AU adaptations to the ABS basket.

The candid limitations, stated once: (i) the Step-1 cointegrating EG-ADF statistics are
borderline throughout ($-1.5$ to $-2.8$ vs $-3.4$), so the long-run weights ($\beta^{pm}_0$,
the P-F level weight $a$, $\alpha_{pg}$) are FR-BDF-shaped and only the ECM speeds and SR
pass-throughs are load-bearing AU estimates (the consumer import weight $\omega_{pc}=0.2162$
is the one long-run weight taken instead from the ABS 5209 input–output tables, corroborated
by the free Step-1 value); (ii) the export-ECM speed is
itself borderline (t = −1.53), retained under the OLS-over-calibration convention; (iii) the
energy-import block is fully calibrated for want of a clean AU energy-import-price split;
(iv) the VA-price activity slope $b^{pQ}_2$ is wrong-signed and insignificant, with the
genuine activity channel running through the CES cost-push; and (v) the housing-investment
deflator is effectively reporting-only ($\omega_{pih}=0.96$, weak ECM). These are disclosed
rather than papered over, in keeping with the model's estimated-vs-imposed-vs-calibrated
discipline.


`\clearpage`{=latex}

------

**Part V — The open economy and commodities**

------

## 10. External trade and the balance of payments

This chapter carries the open-economy real flows: export volume, import volume (split into
energy and non-energy sub-components), and the net-foreign-asset position. It is a proper
FR-BDF-style error-correction system. Each volume has an I(1) cointegrating **level target**
and a deviation-form short-run equation that error-corrects toward it; the targets are driven
by an income/demand trend and by the real exchange rate. The real exchange rate that enters
the targets is the sum of a **permanent Dutch-disease RER trend** $\bar s_t$ — driven by the
commodity-price trend $\overline{pcom}_t$ — and the **stationary RER gap** $s^{gap}_t$, where
the model sign convention is that a rise in $s$ is a **depreciation** of the AUD. (The RER
trend and gap are themselves objects of the exchange-rate block; see §12 "The exchange rate
and UIP".)

Three jobs frame the block. First, **exports** keep the FR-BDF foreign-demand/RER ECM on
total volume, then decompose by construction into a resource (mining) stream and a non-resource
stream — a reporting split, because mining value added reaches GDP through the supply block
(§4 "Mining and the commodity sector"), not as an independent export demand impulse. Second,
**imports** are the import-weighted absorption of domestic demand, carrying the mining-capex
import nexus that strips mining investment out of the generic investment leg and re-injects it
at its own higher import content. Third, the **external position** ($nfa\_gdp$, $tb\_gap$,
$ca\_gap$) is a stationary accounting satellite: its NFA-to-consumption leg is switched off
($\kappa_{nfa}=0$), but — unlike earlier drafts — it is **not** fully inert, because the RER
gap reads a small FEER stabiliser off the NIIP deviation ($\alpha_{s,nfa}=0.002$; §12). The
whole satellite is constructed to mean-revert and stays Blanchard–Kahn safe in all three
regimes.

The block adopts the FR-BDF export/import income-and-RER ECM and the energy/non-energy import
split of Lemoine et al. (2019) and the Dubois et al. (2026) update wholesale. Where it departs
from the references — unit long-run income elasticities, a commodity-price-driven RER trend,
the resource/non-resource split, the agriculture export slice and the mining-capex nexus —
those departures are documented below and disclosed as imposed-theory, calibrated, or
AU-specific.

### 10.1 Exports — aggregate ECM and the resource/non-resource split

**Long-run target.** Total exports cointegrate to a weighted I(1) target: the non-resource
share to the world-demand trend $\ln WDR_t$ at unit elasticity, the resource share to mining
nominal capacity $\ln Q\!N^m_t$, a rural share to agriculture value added $\ln Q^{ag}_t$, with
the real exchange rate (trend plus gap) entering:

$$\ln X^{eq}_t = (1-w^{res}_x-w^{ag}_x)\,\beta_x\,\ln WDR_t \;+\; w^{res}_x\,\ln Q\!N^m_t \;+\; w^{ag}_x\,\ln Q^{ag}_t \;+\; \gamma_x\Big(\tfrac{\bar s_t}{100} + s^{gap}_t\Big),
\qquad x\_gap_t = \ln X^{eq}_t - \ln X^{lvl}_t. \tag{10.1}$$

Three features distinguish (10.1) from the single-sector antecedent. The income anchor is now
the **I(1) world-demand level** $\ln WDR_t$, not a US output gap; the **resource share
tracks mining capacity inside the target itself**, so the bulk of AU exports — mining value
added shipped abroad — is anchored to the mining supply block rather than to foreign cyclical
demand; and a small **agriculture slice** $w^{ag}_x\,\ln Q^{ag}_t$ ($w^{ag}_x=0.10$, the rural
share of gross exports) lets drought/harvest shocks reach export volumes directly rather than
being absorbed by the farm-output gap (§6 "Agriculture"). All legs trend at the balanced-growth
rate $g_y$, so the convex weights leave the target's drift at $g_y$. The permanent appreciation
that a commodity boom produces ($\bar s_t<0$ in a boom, since $\bar s = -\theta^{com}_{rer}\,\overline{pcom}$)
enters here as an I(1) **level** shift that permanently lowers non-resource competitiveness —
the Dutch-disease channel — while leaving the stationary gap and the growth rates untouched.
The factor $\bar s_t/100$ is the percent-to-fraction bridge on the trend leg; the gap $s^{gap}_t$
is already fraction-class.

The RER — rather than an own-deflator relative price — is the competitiveness object for
exports **by design**. A same-day 2026-07 probe re-pointed $\gamma_x$ at the model's own
relative-price level (the ECB-MC own-deflator form the import targets use) and was rejected:
under a purely nominal permanent depreciation the belief-anchored VA-price self-correction fights
the RER pull at roughly 38:1, so the export level would shift permanently on a nominal shock
(money non-neutrality in trade volumes). A genuine own-deflator export leg would need the
trending-target re-architecture; under the current architecture the RER $(\bar s + s^{gap})$ is
the real-competitiveness object. Imports do not have this defect (their deflator targets are
commodity/oil-in-AUD anchored, so they pass FX through by construction — see §10.2).

**Short-run ECM.** Total export growth is a deviation-form AR(1) error-correcting to the
trending target, with a drift equal to the balanced-growth rate $g_x = g_y$:

$$\Delta\ln X_t = g_x + b^x_0\,x\_gap_{t-1} + b^x_1(\Delta\ln X_{t-1}-g_x) + b^x_2\,\hat y^{US}_t + b^x_3\,s^{gap}_t + \varepsilon^x_t. \tag{10.2}$$

The short-run competitiveness coefficient $b^x_3$ is the **headline 2026-06 trade sign-fix**.
Free AU OLS returned $b^x_3 = -7.56$ (recovered structural value; $t=-1.14$, insignificant) —
wrong-signed, since it implied a depreciation *lowering* exports. That error propagated into
two pathologies: a depreciation made exports fall, and a commodity boom (which appreciates the
AUD) made GDP contract. We **impose the wp1044 theory value $b^x_3 = +0.10$** (a depreciation
raises exports), matching the competitiveness loadings elsewhere in the trade and FX blocks.
The correction de-mutes monetary transmission — the export channel now transmits a
policy-induced AUD appreciation into a correctly-signed demand drag — and removes the
commodity-boom-contracts-GDP sign pathology.

**The decomposition (reporting-only).** Total export growth is split into a resource and a
non-resource stream that sum to it by construction (with $w^{res}_x$ the mining share of gross
exports):

$$\Delta\ln X^{res}_t = \eta_{xm}(\Delta\ln Q^m_t - g_{qm}) + b_{xres}\,s^{gap}_t,
\qquad \Delta\ln X^{nonres}_t = \frac{\Delta\ln X_t - w^{res}_x\,\Delta\ln X^{res}_t}{1-w^{res}_x}. \tag{10.3}$$

Resource exports follow mining value-added growth one-for-one ($\eta_{xm}=1$); non-resource is
the residual. Two coherence points are load-bearing. (i) $\Delta\ln X^{res}$ and
$\Delta\ln X^{nonres}$ are reporting-only — they feed no other equation and have no IRF or
real-economy footprint. (ii) The commodity-to-export effect is **not** added back into the
non-mining demand gap; mining VA reaches GDP only through the mining supply side. An earlier
industry-split draft subtracted $w_x\,w^{res}_x\,\Delta\ln X^{res}$ from the non-mining gap;
that was a one-sided phantom drag (it removed demand that was never added) and produced the
commodity-boom-contracts-GDP pathology. The subtraction has been removed, so resource exports
carry no demand-side footprint.

**Estimation.** The export equation is estimated by OLS on the ABS 5206 Seasonally-Adjusted
chain-volume series (the SA-vs-Trend identification asymmetry is the subject of §10.4). The
error-correction *speed* is strongly significant and AU-estimated; the long-run elasticities
and the short-run foreign-demand/RER loadings are not identified on the AU sample and are
imposed at their FR-BDF wp1044 theory values or calibrated.

**Table 10.1. Export equation — coefficients**

| Coef. | Value | t-stat | N | Status | Source |
|---|---|---|---|---|---|
| $b^x_0$ (ECM speed) | 0.3749 | −4.62 | 126 | **Estimated** ($R^2=0.20$, SA OLS; re-transcribed 2026-07-03) | `results_exports.txt` |
| $b^x_1$ (persistence, AR1) | 0.0979 | 1.07 (insig) | 126 | **Estimated** (SA-fix from 0.8673 on Trend; re-transcribed 2026-07-03) | `results_exports.txt` |
| $b^x_2$ (SR world demand) | 0.0220 | insig | 126 | **Estimated** (AU OLS $+0.33$ insig) | model |
| $b^x_3$ (SR competitiveness) | **+0.10** | — | — | **Imposed-theory** (wp1044; AU OLS −7.56 wrong-signed/insig — the sign fix) | model |
| $\beta_x$ (LR demand elast.) | 1.00 | — | — | **Imposed-theory** (unit; AU OLS $-0.30$ wrong-signed/insig) | model |
| $\gamma_x$ (LR RER elast.) | 0.40 | — | — | **Calibrated** (unidentified; AU OLS $\approx$+10.8 excessive) | model |
| $w^{ag}_x$ (agriculture export share) | 0.10 | — | — | **Calibrated** (ABS 5368 rural share) | model |
| $\eta_{xm}$ (resource / mining-VA) | 1.00 | — | — | **Calibrated** (accounting; report-only) | model |
| $w^{res}_x$ (mining export share) | 0.513 | — | — | **Calibrated** (I-O / gross-trade) | model |
| $b_{xres}$ (resource RER elast.) | 0.0 | — | — | **Calibrated** (unidentified; insig) | model |

The gross-value weights partition total exports as resource $w^{res}_x=0.513$, agriculture
$w^{ag}_x=0.10$, and non-resource (the remainder, $\approx0.387$), so the effective non-resource
RER elasticity implied by the total-basis $\gamma_x=0.40$ is $\gamma_x/(1-w^{res}_x)\approx0.82$,
inside the literature band under the maintained doctrine that resource volumes are RER-inelastic
(price-taker capacity exports, $b_{xres}=0$).

### 10.2 Imports — the ECM and the mining-capex import nexus

**Composite imports** are the volume-share weighted sum of an energy and a non-energy
sub-component, with drift $g_m=g_y$:

$$\Delta\ln M_t = w^{ne}_m\,\Delta\ln M^{ne}_t + w^{e}_m\,\Delta\ln M^{e}_t + g_m,
\qquad (w^{ne}_m,\,w^{e}_m) = (0.95,\,0.05). \tag{10.4}$$

**Import-weighted absorption of demand (the IAD index).** Each demand component enters imports
at its own import content. The non-energy index is

$$iad_t = w^{iad,ne}_c\,\widehat{\Delta\ln C}_t
+ w^{iad,ne}_{ib}\big(\widehat{\Delta\ln I^B}_t - w^m_{ib}\,\Delta\ln I^B_{m,t}\big)
+ w^{iad,ne}_{ih}\,\widehat{\Delta\ln I^H}_t
+ w^{iad,ne}_{g}\,\widehat{\Delta\ln G}_t
+ w^{iad,ne}_{x}\,\widehat{\Delta\ln X}_t
+ \omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t}, \tag{10.5}$$

where the hatted growth terms are deviations from each component's drift. This is the
**mining-capex import nexus**. Once business investment became a mining/non-mining composite
(§9 "Business investment"), the generic investment term $w^{iad,ne}_{ib}\,\Delta\ln I^B$
already carried mining capex. The nexus (i) strips mining capex out of the generic investment
flow — the $-w^m_{ib}\,\Delta\ln I^B_m$ inside the investment leg — and (ii) re-injects it at
its own, higher import content $\omega^{imp}_m=0.174$ (the final term). Mining capex is capital
equipment with no energy-good import content, so the energy index $iad^e_t$ uses the same
mining-stripped investment flow but carries no $\omega^{imp}_m$ term.

The arithmetic is exact and worth stating. With $w^m_{ib}=0.21$, the sole mining-capex import
channel is $\omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_m = 0.174\times 0.21\times\Delta\ln I^B_m
\approx 0.037\,\Delta\ln I^B_m$. Without the strip-and-reinject correction, mining capex would
leak into imports at $w^{iad,ne}_{ib}+\omega^{imp}_m = 0.276+0.174 = 0.450$, i.e. $2.59\times$
its intended import content; the additive subtraction restores the leakage to exactly
$\omega^{imp}_m=0.174$.

**The non-energy block** accumulates the IAD demand index into a cointegrating level, sets a
unit-elasticity target with the real exchange rate and the deflator's own error-correction
residual, and error-corrects:

$$\ln M^{ne,eq}_t = \beta^{ne}_m\,\ln D^{iad,ne}_t + \gamma^{ne}_m\Big(\tfrac{\bar s_t}{100}+s^{gap}_t\Big) + \gamma^{ne}_{pm}\,\frac{p^{M,ne}_{lvl,t}-p^{M,ne,\star}_{lvl,t}}{100},
\qquad
\Delta\ln M^{ne}_t = b^{ne}_0\,m^{ne}\_gap_{t-1} + b^{ne}_1\,\Delta\ln M^{ne}_{t-1} + iad_t + \varepsilon^{ne}_t. \tag{10.6}$$

Non-energy imports cointegrate at **unit** income elasticity ($\beta^{ne}_m=1$) to the
accumulated IAD index, error-correct at speed $b^{ne}_0$, and track the contemporaneous IAD
flow. The target carries two competitiveness legs, which is the **S2 resolution** of 2026-07.
The first is the RER $(\bar s+s^{gap})$: the negative elasticity ($\gamma^{ne}_m=-0.40$) means
a permanent appreciation ($\bar s<0$) raises the import-demand target — Dutch disease again, via
the I(1) level only. The second, $\gamma^{ne}_{pm}=-0.40$, loads on the import deflator's **own
EC residual** $(p^{M,ne}_{lvl}-p^{M,ne,\star}_{lvl})$, a stationary object that is zero at steady
state under all shocks by construction. This split is the correction of an intermediate draft
that used the *raw* relative-price level $(p^{M,ne}_{lvl}-p^{C}_{lvl})$: because the import
deflator passes a nominal FX shock through fully while the consumer deflator is largely anchored
to the belief-driven domestic VA price (which passes only $\approx2.5\%$ of it), the raw wedge —
and hence import volumes — would shift permanently on a purely nominal depreciation. Loading on
the *EC residual* instead keeps the transitory, un-passed-through import-price component (genuine
expenditure switching survives) while restoring neutrality to a permanent nominal FX shock. The
energy block is structurally identical with $\_e$ parameters ($\gamma^e_m=-0.19$,
$\gamma^e_{pm}=-0.19$; fuel-price switching via the oil-in-AUD chain residual).

This is also a substantive correction of the *income* elasticity in the antecedent specification,
which set $\beta_m=1.50$ ("$>1$ captures rising import openness") on an HP-detrended target. That
target destroyed the cointegration (the free income elasticity collapsed to $\approx0$), so the
live model imposes the **unit** theory elasticity and instead estimates the dynamics off the
genuine I(1) demand index.

**Table 10.2. Import block — coefficients and IAD weights**

| Coef. | Value | t-stat | N | Status | Source |
|---|---|---|---|---|---|
| $b^{ne}_0$ (non-energy ECM speed) | 0.0618 | −2.24 | 103 | **Estimated** (re-transcribed 2026-07-03; was 0.0625) | `results_imports_dl.txt` |
| $b^{ne}_1$ (non-energy AR1) | 0.2320 | +2.54 | — | **Estimated** (re-transcribed 2026-07-03; the earlier 0.0950 was a silent-drift orphan) | `results_imports_dl.txt` |
| $\beta^{ne}_m$ (LR income elast.) | 1.00 | — | — | **Imposed-theory** (unit; AU OLS dead) | model |
| $\gamma^{ne}_m$ (LR RER elast.) | −0.40 | — | — | **Calibrated** (unidentified; AU OLS +55.9 wrong-signed) | `results_imports_dl.txt` |
| $\gamma^{ne}_{pm}$ (deflator EC-residual switching) | −0.40 | — | — | **Calibrated** (S2 final; same scale as $\gamma^{ne}_m$) | model |
| $b^e_0,\,b^e_1$ (energy ECM, AR1) | 0.11, 0.38 | — | — | **Calibrated** | model |
| $\gamma^e_m,\,\gamma^e_{pm}$ (energy RER / deflator-residual elast.) | −0.19, −0.19 | — | — | **Calibrated** | model |
| $\omega^{imp}_m$ (mining-capex import content) | 0.174 | — | — | **Calibrated** (I-O $\approx$0.16–0.18; LNG/equipment) | model |
| $w^{iad,ne}_{c,ib,ih,g,x}$ | 0.193, 0.276, 0.161, 0.106, 0.337 | — | — | **Calibrated** (wp1044 / AU I-O) | model |

The non-energy ECM speed $b^{ne}_0=0.0618$ replaces the antecedent's $0.3090$: the latter was
estimated against an HP-detrended target and is not comparable. The AR(1) term $b^{ne}_1=0.2320$
is the genuine estimate ($t=+2.54$) recovered after the import-series column/seasonal-type bug
was corrected in the 2026-06 data audit and re-transcribed against the current data chain; the
antecedent's "$\beta_m>1\Rightarrow$ openness" prose is therefore retired.

### 10.3 The external position — NFA, the trade balance, and the income outflow

The balance-of-payments satellite has its NFA-to-consumption leg switched off ($\kappa_{nfa}=0$),
but is otherwise live: the RER gap reads a small FEER stabiliser off the NIIP deviation (§12).
The nominal-on-nominal trade balance, the bounded trade-balance gap, the foreign-owner income
outflow, the NIIP stock and the current-account gap are

$$tbn\_gdp_t = w_x(\ln X\!N_t - \ln Y\!E\!N_t) - w_m(\ln M\!N_t - \ln Y\!E\!N_t), \tag{10.7}$$

$$tb\_gap_t = 100\big(-w_x\,x\_gap_t + w_m(w^{ne}_m\,m^{ne}\_gap_t + w^{e}_m\,m^{e}\_gap_t)\big) + w^{res}_x\,w_x\,pcom\_gap_t, \tag{10.8}$$

$$nfa\_gdp_t = nfa\_gdp_{t-1} - \theta_{nfa}\big(nfa\_gdp_{t-1}-\overline{nfa}^{ss}\big) + tb\_gap_t - inc\_out\_gap_t + nfa^{reval}\cdot 100\,(s^{gap}_t - s^{gap}_{t-1}), \tag{10.9}$$

with $ca\_gap_t = tb\_gap_t - inc\_out\_gap_t$ and the foreign-owner dividend leg
$inc\_out\_gap_t = \phi_{fo}\,w^{m}_{qn}\,(pcom^{lvl}_t + 100\,q^m\_gap_t)$, where $\phi_{fo}=0.70$
is the foreign-ownership share of mining equity (the channel by which a commodity boom remits
profit to foreign owners; see §4). The $100\times$ factors in (10.8)–(10.9) are fraction-to-pp
bridges that put the volume gaps and the FX-revaluation term into the same pp-of-GDP class as the
percent-class $pcom\_gap$ terms-of-trade and $inc\_out\_gap$ legs.

The form of (10.8) is deliberate. $tb\_gap$ is the **bounded stationary EC-residual** trade
balance — the only form that keeps $nfa\_gdp$ Blanchard–Kahn safe in the forward HYBRID/MCE
regimes, where an actual nominal current account would drift under the financial jumpers. The
NIIP/GDP stock mean-reverts through the $-\theta_{nfa}$ stock-EC toward $\overline{nfa}^{ss}=0$
(calibrated; half-life $\approx$14 quarters), receives the trade-balance flow net of the income
outflow, and is revalued by the FX move at the calibrated net-exposure share $nfa^{reval}=0.45$
(a 1% depreciation lifts the NIIP by $\approx0.45$pp of GDP).

Two things make the satellite live rather than pure decoration. First, the RER gap $s^{gap}$
reads a **FEER competitiveness stabiliser** $-\alpha_{s,nfa}(nfa\_gdp_{t-1}-nfa\_bar_{t-1})$ with
$\alpha_{s,nfa}=0.002$ (§12): an above-equilibrium NIIP nudges the AUD to appreciate. Second, the
FEER anchor $nfa\_bar$ is not a static constant but a **model-consistent, commodity-trend-implied
NIIP level**,

$$nfa\_bar_t = (1-\theta_{nfa})\,nfa\_bar_{t-1} - \phi_{fo}\,w^{m}_{qn}\,\overline{pcom}_t, \tag{10.10}$$

which carries the same recursion the NIIP law follows under the *permanent* foreign-dividend
outflow. Because the stabiliser reads the deviation $(nfa\_gdp-nfa\_bar)$ net of this level, a
permanent terms-of-trade shift no longer drags a spurious permanent wedge into the stationary
$s^{gap}$ — this is the FEER-seam fix (2026-07), and it is why a permanent commodity/ToT shock now
leaves the RER *gap* reverting to zero (the permanent appreciation is carried entirely by the
trend $\bar s$; see §10.5). What remains switched off is only the wealth channel: $\kappa_{nfa}=0$
means the NFA-to-consumption link is dead (rejected on AU data and reversion-unsafe), so $nfa\_gdp$
transmits to the real economy solely through the small FEER stabiliser, not through household
wealth.

**Table 10.3. External-position parameters**

| Coef. | Value | Role | Status | Source |
|---|---|---|---|---|
| $\theta_{nfa}$ | 0.05 | NIIP stock-EC speed (half-life $\approx$14q) | **Calibrated** | model |
| $nfa^{reval}$ | 0.45 | FX-revaluation loading on NIIP | **Calibrated** ($\approx$ net FX-exposure share) | model |
| $\overline{nfa}^{ss}$ | 0.0 | NIIP/GDP gap stock-EC target | **Imposed** (gap form) | model |
| $\alpha_{s,nfa}$ | 0.002 | FEER stabiliser: $s^{gap}$ loading on $(nfa\_gdp-nfa\_bar)$ | **Calibrated** (small; live) | model |
| $\kappa_{nfa}$ | 0.0 | NFA → consumption loading (leg OFF) | **Calibrated** (data-gated) | model |
| $\phi_{fo}$ | 0.70 | Foreign-ownership share of mining equity (dividend outflow) | **Calibrated** (ABS/BoP) | model |
| $\theta^{com}_{rer}$ | 0.107 | RER-trend Dutch-disease elast. ($\bar s=-\theta^{com}_{rer}\,\overline{pcom}$) | **Estimated** (ln TWI ~ ln pcom levels coint.) | model |
| $w_x,\,w_m$ | 0.25, 0.23 | Export / import GDP expenditure shares | **Calibrated** (ABS) | model |

### 10.4 Identification: the seasonally-adjusted-vs-Trend asymmetry

The trade block is the canonical illustration of the identification asymmetry that runs through
the whole model: AU data pin the adjustment *speeds* and short-run *persistence*, but cannot
separate the long-run cointegrating weights against Australia's ~55-year secular openness trend.

The persistence terms have a clean diagnostic history. An earlier draft estimated the short-run
dynamics on ABS *Trend* (Henderson-smoothed) chain-volume series, which induced spurious
persistence: the AR(1) coefficients came back at $b^x_1\approx0.87$ and $b^{ne}_1\approx0.74$.
A Trend series is a centred moving average, so its mechanical AR(1) is smoothing, not economic
momentum. The trade-volume block collapses to a second-order difference equation in the level
with complex roots of modulus $\sqrt{b_1}$, and an eigenvalue decomposition confirmed a
dominant ~11-quarter mode loading almost entirely on the trade-level states, invariant to every
PAC lever and moving only with $b_1$. Re-estimating on the **Seasonally-Adjusted** columns
collapses the AR terms to $b^x_1=0.0979$ ($t=1.07$) and $b^{ne}_1=0.232$ ($t=2.54$), so
$\sqrt{b_1}$ places the roots well inside the unit circle and the oscillation vanishes with no
stability constraint. The durable lesson — recorded in the methodology appendix — is to read ABS
spreadsheets by the "Series Type" metadata row, never by hardcoded column index, since Original /
Seasonally Adjusted / Trend blocks sit in different columns and silently selecting Trend injects
spurious persistence.

The error-correction speeds, by contrast, are strongly significant on the SA sample
(with one disclosed sample-stability caveat: excluding the 2020--21 border-closure quarters
raises the export speed from 0.37 to 0.56, a 2.3-s.e. move — COVID trade disruptions
materially slow the estimated reversion; `results_precovid_robustness.txt`)
($b^x_0$: $t=-4.62$, $N=126$; $b^{ne}_0$: $t=-2.24$, $N=103$). The long-run elasticities
($\beta_x,\,\gamma_x,\,\beta^{ne}_m,\,\gamma^{ne}_m$) and the short-run foreign-demand/RER
loadings are not identified: free OLS returns insignificant or wrong-signed income elasticities
and excessive RER magnitudes for both volumes (e.g. $\gamma_x\approx+10.8$,
$\gamma^{ne}_m\approx+55.9$, both wrong-signed relative to theory). These weights are therefore
imposed at the wp1044 theory values or calibrated, and flagged as such in Tables 10.1–10.2. The
resource/non-resource split ($\eta_{xm},\,w^{res}_x$), the agriculture slice ($w^{ag}_x$) and the
mining-capex import content ($\omega^{imp}_m$) are calibrated from ABS input–output and
gross-trade shares — they are accounting de-double-counting devices, not behavioural elasticities.

Relative to the references: MARTIN capture rising import openness with a deterministic
short-run trend $+\alpha t$, which violates balanced growth. AU instead relies on unit-elasticity
cointegration to the demand index, with no ad-hoc trend in the deviation-form model. The
permanent Dutch-disease RER trend $\bar s$ is an AU-specific addition with no direct ECB
counterpart.

### 10.5 Signature dynamics

The trade block's signatures are best read across four shocks (all from the production VAR,
REGIME=0, `check_bk_var_report.txt`; quote the shock size with each number).

*Monetary tightening (100bp).* The AUD appreciates sharply — the RER gap $s^{gap}$ troughs at
**−0.624% @Q6** — and the export channel, with $b^x_3$ now correctly signed, transmits that
appreciation into a demand drag rather than a perverse offset; this is part of why the de-muted
production output-gap trough is **−0.339% @Q7**. The NFA satellite, under the forward MCE
jumpers, registers $nfa\_gdp$ at about **−0.32%** (and reverts to $\approx$0).

*1pp foreign-demand shock (eps_q_us).* Mildly expansionary, with a slow capacity-export cycle:
the output gap climbs to **+0.042% @Q4** while the AUD **appreciates** ($s^{gap}$ **−0.531% @Q17**;
model sign: $s$ up $=$ depreciation) on the improved external demand — the trade channel outweighing
the foreign-UIP differential, operating as in the single-sector block.

*10% commodity boom (eps_pcom).* The signature open-economy response. The AUD **appreciates**
strongly ($s^{gap}$ **−4.146% @Q13**) and, on the slow mining capacity-export cycle, the output
gap climbs to **+0.203% @Q36**. With $b^x_3$ corrected this is expansionary overall, not the
commodity-boom-contracts-GDP pathology of the antecedent, and every gap-target reverts to
$\approx$0 by the long horizon.

*Permanent exchange-rate pass-through (eps_e_perm, +1σ, @Q200; `permanent_fx_irf`).* The
trade-price levels show fast, near-complete border pass-through: import (non-energy) **0.571**,
energy import **0.805**, and export **0.688**, against only **0.143** at the consumer and **0.025**
on domestic VA; real GDP, the gap and $s^{gap}$ all return to $\approx$0 (real-neutral). [GT?] —
the border pass-through figures (0.571/0.805/0.688/0.025) are carried from the `permanent_fx_irf`
manifest of an earlier vintage and flagged for a fresh Q200 re-run; the consumer value 0.143 is
current.

*Permanent terms-of-trade shock (eps_tot_perm).* This is where the FEER-seam fix (§10.3) shows.
The shock leaves the GDP level neutral and produces a **permanent Dutch-disease appreciation
carried by the RER trend $\bar s$**, not by the stationary gap: the RER *gap* $s^{gap}$ now peaks
at **+1.890% @Q12 and reverts** (end +0.034%), whereas the earlier draft — before $nfa\_bar$ was
made model-consistent — left a spurious permanent $s^{gap}$ wedge. The permanent relative-price
shift lives entirely in $\bar s$ and the I(1) trade targets it drives; the boom shows as a
permanent relative-price shift, not a permanent output loss and not a permanent RER *gap*.

## 11. The exchange rate, commodity currency, and Dutch disease

Australia is the textbook commodity currency: the real Australian dollar co-moves with world
resource prices, and the long swings in the terms of trade leave a durable mark on the relative
price of traded goods. This chapter sets out how AU-PAC represents the real AUD. It is the open-
economy heart of the model — the object the monetary, commodity, and trade impulse responses all
ride on. The exposition runs from the foreign bloc that supplies the rest-of-world drivers, through
the *stationary* cyclical RER gap $s^{gap}$ (a modified uncovered-interest-parity process with a
commodity-currency leg and a net-foreign-asset stabiliser), to the *permanent* Dutch-disease RER
trend $s^{bar}$ that the I(1) trade targets read, and finally to the FX **belief state** that lets
forward-looking expectations internalise exchange-rate persistence. Throughout we keep the model's
sign convention front and centre: **$s^{gap}>0$ is an AUD depreciation, $s^{gap}<0$ an
appreciation**; higher AU policy rates and higher commodity prices both appreciate the currency.

### 11.1 The foreign / rest-of-world bloc

AU-PAC closes as a small open economy against a **single foreign bloc: the United States**. This is
a deliberate minimalism. The FR-BDF lineage (and ECB-MC, ECB-BASE) takes the external environment as
a trade-weighted aggregate of partner import volumes, competitor export/import prices, energy prices,
and exogenous foreign rates; AU-PAC instead carries four exogenous US processes plus one world-demand
trend, and lets the *price* world-demand signal be carried separately by China inside the commodity-
price block (§4, mining). The US stands in for "world" because Australia has no direct observable for
the wp1044 euro-area-foreign components, and because the AU-relevant demand signal for resource prices
is Chinese, not American — the US-activity leg in the commodity-price equation ($b_{us,pcom}=0.2895$)
is in fact insignificant once China is controlled for, while the world-demand *quantity* signal does
enter the real blocks through the US gap.

The four US drivers are exogenous AR(1)/anchor processes. The foreign output gap $\hat y^{US}$ is the
global-demand proxy,

$$\hat y^{US}_t = \lambda^{US}_q\,\hat y^{US}_{t-1} + \varepsilon^{q,US}_t,\qquad (11.1)$$

with $\lambda^{US}_q=0.8057$; a one-standard-deviation $\varepsilon^{q,US}$ is the "1pp foreign-demand"
shock. US inflation is an AR(1) gap with a (insignificant, sign-fixed) foreign-Phillips slope on the
US gap, summed onto a slow-reverting anchor,

$$\pi^{US,gap}_t = \lambda^{US}_\pi\,\pi^{US,gap}_{t-1} + \kappa^{US}_\pi\,\hat y^{US}_{t-1} + \varepsilon^{\pi,US}_t,\qquad
\pi^{US}_t = \pi^{US,gap}_t + \bar\pi^{US}_t,\qquad (11.2)$$

with $\lambda^{US}_\pi=0.6529$, $\kappa^{US}_\pi=0.0131$ and a US inflation steady state
$\pi^{ss}_{US}=0.5$ %/q. Foreign monetary policy is a stylised two-parameter Taylor rule around a very
persistent neutral-rate anchor,

$$\bar\imath^{US}_t = \lambda^{US}_{\bar\imath}\,\bar\imath^{US}_{t-1} + (1-\lambda^{US}_{\bar\imath})\,i^{ss}_{US} + \varepsilon^{\bar\imath,US}_t,\qquad
i^{US}_t = \bar\imath^{US}_t + \alpha^{US}_i\,\pi^{US,gap}_{t-1} + \beta^{US}_i\,\hat y^{US}_{t-1} + \varepsilon^{i,US}_t,\qquad (11.3)$$

with $\lambda^{US}_{\bar\imath}=0.985$, $i^{ss}_{US}=0.625$ %/q and $\alpha^{US}_i=\beta^{US}_i=0.5$.
Finally, world demand for AU exports is a single I(1) trend growing at the balanced-growth rate, with
a de-drifted companion feeding non-mining-market potential through an export-capacity CES leg,

$$\Delta\ln wdr_t = g_{world} + \varepsilon^{wdr}_t + \varepsilon^{gprod}_t,\qquad
\ln wdr_t = \ln wdr_{t-1} + \Delta\ln wdr_t,\qquad \ln wdr^{dd}_t = \ln wdr^{dd}_{t-1} + (\Delta\ln wdr_t - g_{world}),\qquad (11.4)$$

with $g_{world}=g_y=0.75$ %/q. Crucially the entire bloc is **monetary-policy-exogenous**: all four
US processes and $\ln wdr$ are zero under $\varepsilon^i$, so the domestic monetary IRF is bit-identical
with or without the foreign bloc.

The bloc plugs into the domestic model through five clean seams: the UIP rate differential and PPP leg
into $s^{gap}$ (§11.2); world-demand cointegration into non-resource exports; world-demand rationing
into mining quantity ($\psi_{qm,wd}=0.1987$ on $\hat y^{US}_{t-1}$); the intl-education demand leg into
non-market; and the activity proxy into commodity prices. Its parameter estimates are in Table 11.1.

**Table 11.1 — Foreign / rest-of-world bloc (US single foreign country)**

| Parameter | Value | t / fit | N | Status | Source |
|---|---|---|---|---|---|
| $\lambda^{US}_q$ (US gap AR) | 0.8057 | free-OLS 0.8273, $R^2=0.680$ | 127 | estimated (constrained OLS) | `results_foreign_block.txt` |
| $\lambda^{US}_\pi$ (US infl-gap AR) | 0.6529 | free-OLS 0.3640, $R^2=0.155$ | 127 | estimated (constrained OLS) | `results_foreign_block.txt` |
| $\kappa^{US}_\pi$ (foreign Phillips) | 0.0131 | free-OLS $+0.0187$, insig. | 127 | imposed (sign-fixed +) | `results_foreign_block.txt` |
| $\lambda^{US}_{\bar\imath}$ (neutral-rate AR) | 0.985 | — | — | calibrated | spec |
| $\alpha^{US}_i,\ \beta^{US}_i$ (US Taylor) | 0.5, 0.5 | — | — | calibrated (stylised) | spec |
| $g_{world}$ (world-demand drift) | 0.75 %/q | $=g_y$ | — | imposed (BGP) | spec |
| $\psi_{qm,wd}$ (mining world-demand) | 0.1987 | — | — | estimated | spec |
| $b_{us,pcom}$ (US leg in $\Delta\ln pcom$) | 0.2895 | insig. (China dominant) | — | estimated | spec |
| $\sigma(\varepsilon^{q,US})$ | 0.011118 | US-gap AR residual std (fraction) | 127 | calibrated | spec |
| $\sigma(\varepsilon^{\pi,US})$ | 0.2625 | US infl-gap OLS residual std (%/q) | 127 | calibrated | spec |

The two US-shock standard deviations in the live model are $\sigma(\varepsilon^{q,US})=0.011118$
(fraction class, $\approx 1.11$ %) and $\sigma(\varepsilon^{\pi,US})=0.2625$ %/q. A residual re-
estimation on the canonical AU sample (`results_foreign_block.txt`, $N=127$) recommends a small
revision to residual-based values ($\approx 1.05$ % and $0.53$ %/q respectively), not yet written back;
the qualitative FX and inflation transmission is insensitive to the difference.

### 11.2 The cyclical real-AUD gap $s^{gap}$

The stationary real-AUD gap is a modified UIP process. It is the analogue of FR-BDF's modified-UIP
exchange rate (eq. 105 in wp736), augmented with two AU-specific legs that a closed-ish euro-area
design does not carry: a **commodity-currency** term and a **net-foreign-asset competitiveness**
stabiliser. In the production VAR regime it reads

$$s^{gap}_t = \rho_s\,s^{gap}_{t-1}
- \alpha^{uip}_s\,pv^{uip}_t
+ \alpha^{\pi}_s(\tilde\pi^{au}_t-\tilde\pi^{us}_t)
- \beta_{s,tot}\,\widetilde{pcom}_t
- \alpha^{rl}_s\,\Delta r^{long}_t
- \alpha^{nfa}_s\,(nfa\_gdp_{t-1}-\overline{nfa}_{t-1})
+ \varepsilon^s_t,\qquad (11.5)$$

with $\rho_s=0.775$ and the loadings of Table 11.2. Every term is a gap (zero at steady state), so
$s^{gap}$ is steady-state-preserving and reverts to $\approx 0$ in the long run (PPP holds). The
economics of the signs: higher AU rates relative to the US (a positive $pv^{uip}$) **appreciate** the
AUD (the coefficient is $-\alpha^{uip}_s$); a positive AU$-$US inflation gap depreciates it (PPP); a
positive commodity gap appreciates it (the $-\beta_{s,tot}$ minus); a higher real-long-rate
differential and a stronger-than-equilibrium NFA position both appreciate it.

The forward leg carries the policy-rate differential. In the HYBRID and full-MCE regimes $pv^{uip}$ is
a financial-market jumper — the discounted-average AU$-$US rate gap —

$$pv^{uip}_t = (1-\beta_{uip})\bigl[(i^{au}_t-\bar\imath_t)-(i^{us}_t-\bar\imath^{us}_t)\bigr] + \beta_{uip}\,\mathrm{E}_t\,pv^{uip}_{t+1},\qquad (11.6)$$

with $\beta_{uip}=0.92$. The $(1-\beta_{uip})$ prefactor **normalises** the present value to a
discounted-*average* rate gap. This is the Fix-C / ECB-(RE)BASE re-discipline of the forward UIP leg:
the standard NPV form (unit coefficient on the contemporaneous gap, $\beta_{uip}$ on the continuation)
left $pv^{uip}$ undamped on impact, so that under the model's Taylor-rule persistence the spot AUD
internalised a cumulant of roughly $1/(1-\beta_{uip}\lambda_i)\approx 8.4$ times the contemporaneous
policy-rate gap — the un-normalised loading that drove the old full-MCE blow-up. Normalising it
removes that over-power. In the production VAR regime $pv^{uip}$ is not a forward object at all but a
frozen belief-companion expansion in lagged belief states $b_{*}$, consistent with the backward-VAR
design AU-PAC's production regime mirrors.

**Sign convention and steady state.** $s^{gap}>0$ is an AUD depreciation; higher AU rates appreciate
the AUD; the commodity leg enters with a minus so a boom appreciates, cheapens imports, lifts real
income and disinflates. Steady state $pv^{uip}_{SS}=0$, $s^{gap}_{SS}=0$. The companion NFA$\to$
consumption leg is **retired permanently** ($\kappa_{nfa}=0$): a direct loading of the NFA gap onto
consumption is AU-data-rejected and, because $nfa\_gdp$ shifts persistently under shocks, would break
gap reversion. The NFA position therefore enters the model only through the (stationary, lagged)
competitiveness term $-\alpha^{nfa}_s\,(nfa\_gdp_{t-1}-\overline{nfa}_{t-1})$ — the ECB-MC `DE_NFAN`
net-foreign-asset $\to$ FX $\to$ exports $\to$ NFA loop: a low NFA position (below its dynamic anchor
$\overline{nfa}$) weakens the AUD, which lifts net exports and lets NFA recover.

**Table 11.2 — Cyclical real-AUD gap $s^{gap}$ (eq. 11.5–11.6)**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\rho_s$ | 0.775 | $s^{gap}$ AR(1) persistence | calibrated | spec |
| $\alpha^{uip}_s$ | **0.0185** | UIP / rate-differential FX strength | calibrated (Fix-C re-tune; was 0.15) | spec |
| $\alpha^{\pi}_s$ | **0.01** | relative-inflation (PPP) loading | calibrated (re-tuned $0.05\to0.01$) | spec |
| $\beta_{uip}$ | 0.92 | UIP forward-PV discount | calibrated | spec |
| $\beta_{s,tot}$ | **0.0003** | transitory commodity$\to$FX on $\widetilde{pcom}$ | calibrated (est. $+0.0624$, $t=3.10$) | `results_rer_commodity.txt` |
| $\alpha^{rl}_s$ | 0.02 | real long-rate UIP leg | calibrated (small, SS-neutral) | spec |
| $\alpha^{nfa}_s$ | 0.002 | NFA competitiveness stabiliser | calibrated-unidentified (short AU NFA sample) | spec |

The single biggest correction relative to the old draft is the **UIP strength**. The old paper carried
$\alpha^{uip}_s=0.15$. The live value is $\alpha^{uip}_s=\mathbf{0.0185}$, re-tuned in the Fix-C term-
structure repair (the belief-rate "detune" was retired in favour of a $\rho=0.85$ backward belief plus
the normalised $pv^{uip}$ weight above, with $\alpha^{uip}_s$ falling $0.075\to0.0185$). The
relative-inflation (PPP) loading was likewise re-tuned down, $\alpha^{\pi}_s\,0.05\to0.01$: this leg's
loop gain is $\alpha^{\pi}_s$ times the consumer exchange-rate pass-through, and after the units repair
that raised effective ERPT roughly a hundredfold the FX$\to$CPI loop was underdamped at $0.05$ (the
VAR-regime $s^{gap}$ swung $-0.79$ to $+1.36$ and the depreciation lobe pushed peak $|\pi_{au}|$
positive after a hike). At $0.01$ the loop is near-symmetric while still delivering meaningful PPP
anchoring. Any FX magnitude built on the old $0.15$/$0.05$ pair is stale; the IRFs below are re-pinned
to the live calibration.

### 11.3 The commodity-currency leg

The pure-UIP exchange rate of the predecessor missed the well-documented appreciation of the AUD with
world commodity prices. The commodity-currency term $-\beta_{s,tot}\,\widetilde{pcom}_t$ closes that
gap, where $\widetilde{pcom}$ is the *transitory* commodity gap from the trend/cycle decomposition of
the commodity-price block (§4),

$$\overline{pcom}_t = \overline{pcom}_{t-1} + \varepsilon^{tot,perm}_t,\qquad
pcom\_level_t = pcom\_level_{t-1} + \Delta\ln pcom_t - \lambda_{pcom}\,(pcom\_level_{t-1}-\overline{pcom}_{t-1}),\qquad
\widetilde{pcom}_t = pcom\_level_t - \overline{pcom}_t,\qquad (11.7)$$

with the error-correction speed $\lambda_{pcom}=0.10$ (half-life $\approx 1.6$ years). The observed
real commodity price $pcom\_level$ error-corrects to a driftless permanent trend $\overline{pcom}$; the
*gap* $\widetilde{pcom}$ is the transitory deviation that $s^{gap}$ reads. This replaces the old single-
dampened accumulator $pcom^{gap}=\rho\cdot\text{lag}+\Delta\ln pcom$, which was algebraically an error-
correction to a *fixed* zero and could not represent a permanent terms-of-trade level.

**Identification.** The loading was identified as the elasticity of the real AUD — the log trade-
weighted-index gap, in percentage points — to the model's commodity gap. The regression must use the
**world** US-dollar commodity price (GRCPAIUSD), *not* the A\$ index, because the latter embeds the
exchange rate and yields a spurious negative loading. On the world price the contemporaneous estimate
is $\beta_{s,tot}=+0.0624$ ($t=3.10$, $R^2=0.053$, $N=175$), robust to the one-quarter lag ($+0.050$,
$t=2.45$), the consistent-filter HP gap ($+0.221$, $t=5.9$, $R^2=0.166$), and the cointegrating-levels
specification ($+0.107$, $t=6.7$, $R^2=0.207$, $N=176$). The term enters $s^{gap}$ with a *minus* (a
rise in $s^{gap}$ is a depreciation), so a commodity boom raises $\widetilde{pcom}$, pushes $s^{gap}$
down, and appreciates the AUD — cheapening imports, lifting real income, and disinflating, consistent
with the resource-exporter benchmark.

**Calibration down to $\mathbf{0.0003}$.** The in-model transitory loading is calibrated far below the
$+0.0624$ estimate, to $\beta_{s,tot}=0.0003$. This is not a contradiction: it lets the UIP / monetary-
reaction channel carry most of the *transitory* commodity appreciation (a commodity boom raises CPI,
the RBA tightens, and the rate differential appreciates the AUD), rather than double-counting it
through a direct loading. The estimation provenance ($+0.0624$ on the world price) remains the
empirical warrant for the *sign and existence* of the channel; the $0.0003$ is the conditioning that
holds the ratified total appreciation under the now-estimated CPI legs.

### 11.4 The permanent Dutch-disease RER trend $s^{bar}$

A commodity *cycle* is transitory; a sustained terms-of-trade improvement is not. The famous 2003–13
mining boom was a trend/level phenomenon, and a stationary-gap exchange rate cannot represent its
durable real-appreciation footprint. The commodity-trend feature work adds a *permanent* I(1) RER
trend that cointegrates with the permanent commodity-price trend $\overline{pcom}$ — the Dutch-disease
channel,

$$\bar s_t = -\,\theta_{rer,com}\,\overline{pcom}_t,\qquad (11.8)$$

with $\theta_{rer,com}=\mathbf{0.107}$. The sign is the Dutch disease: a permanent ToT rise
($\overline{pcom}$ up) gives $\bar s<0$ = permanent **appreciation**. The elasticity is **estimated** —
it is the cointegrating-levels elasticity $\ln TWI \sim \ln pcom$ ($+0.107$, $t=6.7$, $R^2=0.207$,
$N=176$; `estimate_rer_commodity.m`), the same regression that produced the levels figure cited above
for the commodity-currency channel. Because it is a level (equilibrium) relationship the trend uses
$0.107$ *directly*, with no $1/(1-\rho_s)$ amplification.

The trend feeds **only** the I(1) export/import level targets and the nominal FX level — never the
stationary $s^{gap}$ or any growth equation. The observed real RER read by the trade-level targets is
the sum $\bar s + s^{gap}$:

$$\ln x^{eq}_t = (1-w_{x,res})\,\beta_x\,\ln wdr_t + w_{x,res}\,\ln Q^N_{m,t} + \gamma_x(\bar s_t + s^{gap}_t),\qquad
\ln m^{eq}_{\bullet,t} = \beta_{m,\bullet}\,\ln d^{iad}_{\bullet,t} + \gamma_{m,\bullet}(\bar s_t + s^{gap}_t),\qquad (11.9)$$

for non-resource exports and (energy / non-energy) imports. The permanent appreciation ($\bar s<0$)
permanently lowers non-resource export competitiveness and raises import demand — but only through
these I(1) level *targets*, so the stationary $x^{gap}/m^{gap}$ and the growth rates stay stationary.
Resource exports ($w_{x,res}\ln Q^N_m$) rise with mining capacity and are *not* hit by $\bar s$. The
nominal FX level inherits the full real RER change,

$$e^{level}_t = e^{level}_{t-1} + \varepsilon^{e,perm}_t + \bigl[100\,(s^{gap}_t-s^{gap}_{t-1}) + (\bar s_t-\bar s_{t-1})\bigr],\qquad (11.10)$$

where the $\times 100$ factor bridges the fraction-class $s^{gap}$ change into the percent-class
$e^{level}$ (the trend $\bar s$ is already percent-class, inheriting $\overline{pcom}$, and enters raw).
A permanent ToT appreciation thus durably lowers $e^{level}$ (the AUD price of USD-priced imports and
commodities) and flows on to the FX-bearing price levels and the traded-CPI component for nominal
consistency. The trend is I(1), cointegrated with $\overline{pcom}$, with steady state zero.

**The revert lesson (a central design point).** The *first* attempt routed the permanent appreciation
into the **stationary** $s^{gap}$ directly, with a $-\beta_{s,perm}\,\overline{pcom}_t$ leg
($\beta_{s,perm}=0.024$). It **blew up** the simulated $s^{gap}$ variance roughly 49-fold in the
moment check, because loading an I(1) trend onto a stationary state injects a unit root into what must
be a mean-reverting gap. That attempt was reverted: the permanent appreciation now lives entirely in
$\bar s$ (which the *level* targets read), $s^{gap}$ reads only the transitory $\widetilde{pcom}$,
$\beta_{s,perm}=0.024$ is parked and unused, and the EC speed was moderated ($\lambda_{pcom}$
$0.05\to0.10$, $\sigma(\varepsilon^{tot,perm})$ $0.50\to0.05$). The lesson — *route a permanent trend
into I(1) level targets, never into a stationary gap* — is the BK-safety principle that made the
Dutch-disease channel feasible at all.

**Table 11.3 — Permanent Dutch-disease RER trend and decomposition**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\theta_{rer,com}$ | **0.107** | permanent RER-trend elasticity $\bar s=-\theta\,\overline{pcom}$ | estimated (coint. levels, $t=6.7$, $R^2=0.207$, $N=176$) | `estimate_rer_commodity.m` |
| $\lambda_{pcom}$ | 0.10 | EC speed $pcom\_level\to\overline{pcom}$ | calibrated (empirical range + moment-consistent) | `estimate_pcom_meanrev.m` |
| $\beta_{s,perm}$ | 0.024 | permanent commodity$\to$FX *via $s^{gap}$* | **retired / unused** (parked; blew up moments) | spec |
| $\sigma(\varepsilon^{tot,perm})$ | 0.05 | permanent ToT-trend shock std (was 0.50) | calibrated | spec |
| $\sigma(\varepsilon^{e,perm})$ | 1.0 | permanent nominal-FX shock std (%; was labelled 0.01 fraction) | calibrated | spec |

### 11.5 The FX belief state

A forward-looking regime needs the exchange rate in its information set: if agents' expectation
companion did not carry the AUD, an FX shock would leave real and nominal expectations unmoved and the
persistence of a currency swing would go un-anticipated. The FX belief state $b^{s}$ closes that gap.
It follows the same **E4 pattern** used for the fiscal belief state: a shadow AR(1) companion driven by
the *live* FX shock,

$$b^{s}_t = \rho^{belief}_s\,b^{s}_{t-1} + \varepsilon^{s}_t,\qquad b^{s,lag}_t = b^{s}_{t-1},\qquad (11.11)$$

with $\rho^{belief}_s=\rho_s=0.775$ (companion-shared and synchronisation-guarded), and the **same**
innovation $\varepsilon^{s}$ that hits the live $s^{gap}$. Sharing the shock is what makes the belief
respond: an FX shock now *updates beliefs*. The PAC expectation h-vectors for the forward blocks
(consumption, housing investment, non-mining employment and business investment, and the VA-price core)
carry loadings on $s^{gap}(-1)$ and $s^{gap}(-2)$, so those forward objects internalise the anticipated
persistence of an exchange-rate move; the estimated loadings are tiny (order $10^{-4}$ or smaller), so
the state's marginal influence on the real blocks is deliberately small — its role is *coherence*, not
amplification. A companion shadow lag $b^{s,lag}$ mirrors the belief-rate lag construction.

Two design points preserve the model's regime discipline. First, the belief state and its shadows live
in the **insulated belief-VAR** that compiles only when a present-value object reads its VAR branch
(the production regime, and the real-side present values in HYBRID); under pure VAR the $pv$ objects
read these self-contained shadows rather than the live gaps, breaking the
$i^{gap}\!\to\!pv\!\to\!s^{gap}\!\to$ trade $\to$ Taylor $\to i^{gap}$ resonance that would otherwise
destabilise the un-insulated backward system. Second, the FX belief transmits to the price side through
the **import-price ERPT** channel: the belief-Phillips companion and the forward blocks read import-
price inflation $\pi_m$, whose fast at-the-dock exchange-rate pass-through ($b_{sr,pm}=0.5494$ on the
change in the AUD import-price level) carries the currency move into the deflator system. The FX belief
therefore reaches expectations both directly (the $s^{gap}$ h-vector loadings) and indirectly (via
anticipated import-price inflation).

### 11.6 Signature dynamics

All IRF magnitudes below are read from the model's Blanchard–Kahn gate output at the current vintage.
Unless a regime is named explicitly, the numbers are from the **VAR (REGIME=0, production)** gate
(`check_bk_var_report.txt` and the REGIME=0 supplementary re-pin), which is the model's *production*
regime — a purely backward, belief-companion expectation system. Quantities and gaps are reported as
percent deviations (fraction class $\times 100$); inflation and interest rates in %/q (percent class),
annualised where stated. Every response is quoted with its shock size.

**Monetary tightening.** Under a 100bp tightening ($\varepsilon^i$; shock size $0.25 = 2.26$ residual
s.d.) the AUD appreciates: in the VAR (REGIME=0, production) regime $s^{gap}$ troughs at
**$-0.624\%$ @Q6**. The forward-financial HYBRID (REGIME=2) regime is comparable on FX (trough
**$-0.611\%$**, re-disciplined by the normalised $pv^{uip}$), a milder ordering than the *gap* trough
where the forward jumpers *amplify* the real response (VAR $-0.339\%$ < HYBRID $-0.386\%$); here the FX
channel is a *minor* contributor to the monetary response. The moderate aggregate response comes from
the rate-sensitive domestic-demand and household-wealth blocks, not from FX — a distinctive feature
relative to MARTIN-style models. The corrected export-vs-FX coefficient ($b_{3,x}=+0.10$, imposed at
the wp1044 theory value from a wrong-signed AU estimate) means the appreciation now correctly *reduces*
exports.

**Commodity boom.** A 10% commodity-price boom ($\varepsilon^{pcom}$; shock size $10.0 = 1.54$
residual s.d.) appreciates the AUD strongly: in the VAR (REGIME=0, production) regime $s^{gap}$ troughs
at **$-4.11\%$ @Q13** — the bulk of the appreciation arriving through the UIP / monetary-reaction
channel (the boom lifts CPI inflation $\pi_{au}$ by **$+0.112$ %/q @Q1** and VA-price inflation $\pi^Q$
by **$+1.41$ annualised pp @Q1**, the RBA tightens, and the rate differential appreciates the currency)
rather than the small direct $\beta_{s,tot}$ leg. The boom is a slow, modest, correctly-signed
capacity–export cycle: real GDP $\ln Q$ climbs to **$+0.552\%$ @Q42** and the aggregate output gap
$\hat y^{au}$ turns positive (**$+0.203\%$ @Q36**), after a small early dip while demand lags the
supply build-out — the *non-mining* gap $\hat y^{nm}$, which bears the appreciation and the
crowding-out, dips **$-0.133\%$ @Q6**. The ToT$\to$property-income$\to$consumption channel is present
but small (real property-income gap **$+0.359\%$ @Q36**). These peaks are read from the REGIME=0
supplementary re-pin at the 10% impulse; the aggregate response is on the high side of external
AU-DSGE comparators ($\sim 1.4\%$ FX), disclosed as a deliberate commodity-exporter feature downstream
of strong commodity$\to$inflation$\to$RBA pass-through.

**Foreign demand.** A 1pp foreign-demand shock ($\varepsilon^{q,US}$; shock size $0.01 = 0.90$
residual s.d.) is mildly expansionary and **depreciates** the AUD: in the VAR (REGIME=0, production)
regime $s^{gap}$ peaks at **$-0.531\%$ @Q17** and the output gap $\hat y^{au}$ at **$+0.042\%$ @Q4**
(real GDP $\ln Q$ **$+0.082\%$ @Q46** at the 1pp impulse). The depreciation reflects the world-demand quantity channel working through net
exports and NFA rather than a rate differential.

**Permanent terms of trade (the Dutch-disease signature).** A permanent ToT trend shock
($\varepsilon^{tot,perm}$, 1 s.d. $=0.05$) is **real-neutral on the GDP level** (real GDP @Q200
$\approx 0$) and the *stationary* $s^{gap}$ correctly reverts ($s^{gap}$ peaks $+0.0095$ @Q12 and
returns to $\approx 0$, $+0.0002$ @Q200), while the durable appreciation is carried entirely by $\bar s$
into the trade-level targets and $e^{level}$. The Dutch disease thus shows up exactly as the theory
predicts — a permanent relative-price / RER shift that reallocates activity away from non-resource
tradables, *not* a permanent output loss, and *not* an I(1)-contaminated exchange-rate gap.

**Permanent exchange-rate pass-through.** A permanent FX move ($\varepsilon^{e,perm}$, +1 s.d.,
normalised to $e^{level}$ @Q200 $=1.0$) is real-neutral (GDP, $s^{gap}$, $\hat y$ all revert to
$\approx 0$ @Q200) but transmits to the price level with the pass-through profile of Table 11.4 — fast
and near-complete at the border, low only at the consumer and on domestic value added.

**Table 11.4 — Permanent FX pass-through (@Q200, normalised to $e^{level}=1.0$)**

| Price level | @Q200 | Pass-through |
|---|---|---|
| Import (non-energy) | +0.571 | 0.571 |
| Energy import | +0.805 | 0.805 |
| Export | +0.688 | 0.688 |
| VA price (non-mining) | +0.025 | 0.025 |
| Consumer | +0.143 | **0.143** |

The consumer pass-through of $0.143$ is the headline: only a small fraction of an exchange-rate move
reaches the household price level, reflecting the wedge of distribution margins, domestic value added
in the consumption basket, and the muted traded-CPI component. This is the open-economy counterpart
of the model's broader conclusion that AU commodity transmission to households is weak — a feature of
Australian transmission (low consumer ERPT, foreign mining ownership, a near-dead ToT-income channel),
not a modelling error.

### 11.7 Reference-model placement and limitations

The $s^{gap}$ UIP process is the AU analogue of FR-BDF's modified-UIP exchange rate (wp736 eq. 105),
and the forward present-value device follows the FR-BDF / FRB-US PAC expectation pattern. The
$(1-\beta_{uip})$ normalisation of $pv^{uip}$ and the $\alpha^{nfa}_s$ competitiveness stabiliser are
the ECB-(RE)BASE re-discipline and the ECB-MC `DE_NFAN` loop respectively. The **commodity-currency**
and **NFA** legs, and especially the **permanent Dutch-disease RER trend $s^{bar}$**, are the AU-
specific resource-exporter content — closest in spirit to the PEER-A / RBA terms-of-trade–RER work
(Chen–Rogoff), with the BK-safe twist that AU routes the *permanent* trend into the I(1) level targets
only. The single-US foreign bloc is a deliberate simplification relative to the trade-weighted multi-
partner aggregates of ECB-MC / ECB-BASE.

The honest limitations are stated plainly. The UIP loading $\alpha^{uip}_s=0.0185$ and $\rho_s=0.775$
are **calibrated**, not estimated — UIP is notoriously hard to identify, and the FX gap variance is
deliberately calibrated (the simulated $s^{gap}$ std/data ratio is $\approx 4$, a known UIP-calibrated
feature, not a fit failure). The commodity-currency loading sits two orders below its point estimate
by construction. The NFA stabiliser $\alpha^{nfa}_s=0.002$ is calibrated-unidentified on the short AU
NFA sample. The FX belief state carries only order-$10^{-4}$ loadings — a coherence device, not a
transmission channel in its own right. And the absolute magnitude of the ratified commodity-boom
appreciation, while correctly signed and downstream of a coherent inflation/policy chain, remains on
the high side of external AU-DSGE comparators — an open calibration question we disclose rather than a
defect.

## 12. The commodity-transmission diagnosis

### 12.1 The headline finding and why it matters

Australia is a net commodity exporter, so a commodity-price boom is the canonical
"good news" shock the model exists to evaluate. The textbook terms-of-trade story is large
and demand-led: a windfall lifts national income, the exchange rate appreciates, households
spend, and GDP rises sharply. AU-PAC reports something quite different and substantially
weaker. A 10% real commodity-price boom (`eps_pcom`) raises real GDP only **+0.552% by Q42** —
and gets there slowly, through a *capacity–export cycle* rather than a demand surge. The
cyclical output gap dips only marginally early ($-0.081\%$ at Q9 on the 10% boom; the dip was
halved by the 2026-07-11 mining-capex domestic-content spillover, which routes the onshore share
of the capex surge to non-mining suppliers) before the supply
response builds, then turns mildly positive as new mining capacity comes on line
(**+0.203% at Q36**); the AUD appreciates strongly ($s^{gap}\,-4.146\%$ at Q13), and the
impact is inflationary (CPI inflation $\pi_{au}\,+0.112\%/q$ at Q1; the value-added-price
deflator $\pi^Q\,+1.409$ annualised pp at Q1). These are the production-VAR response —
"production VAR" denotes the REGIME=0 backward-looking regime, the model's default expectations
setting — at the doctrine-honest 10%-boom scale ($10.0/6.4933\approx 1.54\sigma$, where 6.4933
is the honest A\$-ICP residual standard deviation). The long run is real-neutral (both the output
gap and $s^{gap}$ revert to $\approx 0$).

This chapter is a **diagnosis**, not a new block: it synthesises mechanisms developed across
the mining/commodity block (§4), the household consumption block (§6), the exchange-rate
block, and the fiscal block to answer one question — *why is the simulated
commodity$\to$domestic-GDP channel genuinely muted, and is that a model defect or a feature
of the Australian economy?* The answer, defended below against the two closest Australian
structural models (peer AU models) and against representative-agent AU DSGEs, is that the
muting is real and data-grounded. Four estimated facts deliver it: (i) the mining sector is
roughly 70–80%-foreign-owned and import-heavy, so the windfall leaks abroad; (ii) consumer-level
exchange-rate pass-through is low (0.143), so the appreciation barely lifts household real
income; (iii) the household terms-of-trade income channel, though now *live*, is empirically
tiny; and (iv) the fiscal windfall is real but is saved (debt reduction), not recycled into
spending. We take each in turn, then contrast with the comparator models.

### 12.2 The shape of the commodity IRF

The commodity boom propagates through *supply*, not demand, which is why its time profile is
unlike any other shock in the model. Table 12.1 collects the production-VAR (REGIME=0) peaks for
a 10% real commodity-price boom (`eps_pcom`, scale $\approx 1.54\sigma$), sourced from the live
IRF peak table (`paper_irf_peaks.txt`), which agrees exactly with the `check_bk_var` gate on the
two rows the gate reports ($\hat y^{au}$ and $s^{gap}$).

**Table 12.1 — 10% commodity-price boom, production VAR (REGIME=0)**

| Variable | Peak | Quarter | Reading |
|---|---|---|---|
| Real GDP $\ln Q$ | **+0.552%** | Q42 | slow capacity-driven climb |
| Output gap $\hat y^{au}$ (late) | **+0.203%** | Q36 | capacity comes on line |
| AUD $s^{gap}$ | **$-$4.146%** | Q13 | strong appreciation |
| CPI $\pi_{au}$ | +0.112 %/q | Q1 | inflationary on impact |
| VA-price $\pi^Q$ | +1.409 ann pp | Q1 | mining-deflator pass-through |
| Wage $\pi_w$ | +0.059 %/q | Q3 | mild |
| Consumer $\pi_c$ | $-$0.085 %/q | Q5 | weak (small appreciation-driven fall) |
| Mining inv. $\Delta\ln i^B$ | +0.664% | Q2 | the live channel |
| Output gap $\hat y^{au}$ (early) | **$-$0.081%** | Q9 | early dip (halved by the C4 capex domestic-content spillover) |
| Property income $\widehat{prop}^H$ | **+0.408%** | Q5 | ToT-via-property (small, front-loaded) |
| House price $ph^{gap}$ | **$-$0.265%** | Q10 | appreciation-driven |
| Wealth $wealth^{gap}$ | **$-$0.308%** | Q71 | order-1 |

*(All quantity, exchange-rate and inflation rows are from the live VAR IRF peak table
(`paper_irf_peaks.txt`, corroborated by the `check_bk_var` gate). Percent-class inflation rows are
quoted as %/q except $\pi^Q$, which is annualised (×4) to match the deflator-block convention.
The consumption-block gaps ($\widehat{prop}^H\,+0.408\%$ @Q5, $ph^{gap}\,-0.265\%$ @Q10,
$wealth^{gap}\,-0.308\%$ @Q71) and the early $\hat y^{au}$ dip ($-0.081\%$ @Q9) are the
2026-07-09 re-pin from the live model at the production convention; the house-price and wealth
gaps peak *negative* (the AUD appreciation lowers imported-input and asset valuations before the
property-income leg feeds through), and the wealth gap peaks only at a very long Q71 horizon,
consistent with its order-1, slow-building character. The output-gap row records the two
distinct extrema — the transitory early trade-exposed dip ($-0.081\%$ @Q9) and the late
capacity-led peak ($+0.203\%$ @Q36).)*

The economically central rows are the first three. Real GDP climbs to +0.552% only at a
42-quarter horizon while the *gap* is negative early and turns positive late: the
commodity-price rise lifts desired mining capacity, but the lumpy time-to-build investment
process (a distributed lag over quarters 4–16, peaking at four quarters, mean lag $\approx$
7.8q; §4) means realised capacity — and hence output — arrives years later. In the interim the
AUD appreciation is contractionary on the trade-exposed domestic sector, which is the early
negative gap ($-0.081\%$ @Q9); once the capacity is built, output runs slightly above trend
(the $+0.203\%$ @Q36 peak) before reverting. This is the honest "slow capacity–export cycle".
The *shape* — an early appreciation-driven contraction ($-0.081\%$ @Q9), then a slow
capacity-led climb to $+0.203\%$ @Q36 — is a robust production-VAR property (the same profile
scales down proportionately at a one-standard-deviation impulse).

The inflation response is large *because the mining VA deflator is a world-price taker*. The
mining deflator $\pi^Q_m$ passes the AUD commodity index through more than fully on impact
(estimated contemporaneous pass-through $\alpha_{pQm}=1.219$, $t=20.9$, ABS 6457 bulk EPI;
long-run pass-through $(\alpha_{pQm}+\alpha_{pQm1})/(1-\rho_{pQm})\approx 1.53$; §4), so a boom
moves *nominal* GDP far more than *real* GDP. This is the **GDP-versus-GDI wedge**: the income
windfall the boom generates shows up in gross domestic income and in the VA deflator, not in
real GDP — and, as the rest of this chapter documents, that windfall is genuinely *not*
recycled into Australian domestic demand, so the muted real-GDP response is the economically
relevant one for transmission.

### 12.3 Mechanism 1 — foreign-owned, import-heavy, rate-insensitive mining

The mining sector is treated as a thin, rate-insensitive, supply-constrained block (the full
mechanics are in §4). Three features mute the domestic windfall at source.

**Foreign ownership.** Roughly 70–80% of Australian mining equity is foreign-held (the model
carries the IIP equity share $\phi_{fo}=0.70$, calibrated). The profit windfall from a boom
therefore accrues largely to foreign owners and leaves the country as primary-income outflow
rather than financing domestic consumption or capex. In the model this is explicit: the
primary-income outflow gap reads $\phi_{fo}\,w^{QN}_m\,pcom^{lev}$, and the same slice is netted
out of the consumption target's income base (GDP $\neq$ GNI for a $\approx$ 70%-foreign-owned
mining sector). This is the single largest reason the household channel is weak: the windfall
is, in accounting terms, not Australians' income.

**Import-heavy capex.** The mining build-out is import-intensive in its capital goods, so even
the investment that *does* respond domestically leaks a large fraction abroad in import demand.
The import block routes mining capex through a dedicated high-import-content term
($\omega_{m,imp}\,w_{ib,m}\,\Delta\ln i^B_m$) rather than the generic investment-import weight.

**Rate-insensitivity.** Mining capex error-corrects to a quasi-rent cash-flow target and
carries **no** domestic-rate term: the rate-sensitivity coefficient $\sigma_{ibm}$ was
estimated wrong-signed and insignificant in the diagnostic ECM (the implied
$\sigma_{ibm}=a_2/a_3=-31.4$ is absurd) and, in the real-long-rate variant, gave $t=-0.76$; it
is set to **0** (`results_mining_investment_ecm.txt`, `results_mining_structural_tests.txt`; §4).
The marginal Australian mining investor reacts to the commodity-price cash-flow signal, not to
a user cost. The corollary for *monetary* transmission is that the rate-insensitive
$\approx$ 21% mining share of business investment *damps* the aggregate investment response to
policy (§8) — but for the *commodity* shock the relevant point is that mining capex is the one
live domestic channel ($\Delta\ln i^B\,+0.669\%$ at Q2), and it builds capacity slowly
rather than spending fast.

### 12.4 Mechanism 2 — low consumer ERPT mutes the real-income gain

A commodity boom appreciates the AUD ($s^{gap}\,-4.146\%$ at Q13). In the textbook story the
appreciation cheapens imports, lowers consumer prices, and lifts household *real* income. In
AU-PAC that real-income gain is small because **consumer-level pass-through is low**. The
deflator system (§11) generates a staggered pass-through structure that is fast and near-
complete at the border but slow at the till. The permanent-FX experiment (a +1% permanent
exchange-rate move, `eps_e_perm`, measured at Q200) gives the long-run pass-throughs in
Table 12.2.

**Table 12.2 — permanent exchange-rate pass-through (@Q200)**

| Price level | Pass-through |
|---|---|
| Import (non-energy) | **0.571** |
| Energy import | **0.805** |
| Export | **0.688** |
| VA price (non-mining) | **0.025** |
| **Consumer** | **0.143** |

Border ERPT is fast and near-complete; pass-through is low only at the *consumer* (0.143) and
on *domestic VA* (0.025), and the system is real-neutral in the long run ($\ln Q$, $s^{gap}$,
$\hat y^{au}\approx 0$ at Q200). The low 0.143 consumer figure means the AUD appreciation does
little to lower the cost of the household basket, so the appreciation produces little real-
income gain to spend. This is a genuine Australian feature — distribution, non-traded retail
margins, and the small traded share of the consumer basket — and it is one of the two reasons
the household response is weaker than a representative-agent calibration with full ERPT would
imply.

The same near-zero domestic-VA pass-through has an architectural consequence for how the
commodity appreciation reaches *trade competitiveness*. The export and import long-run targets
switch on the **real exchange rate** $(s^{bar}+s^{gap})$, **not** on a raw own-deflator
relative price such as $(p^M-p^C)$ or $(p^M-p^Q)$. The reason is the **S2 nominal-contamination
finding**: because the border price passes a nominal move through fully while the belief-anchored
domestic VA price passes only $\theta_{rer}/(b_{0,pQ}+\theta_{rer})\approx 2.5\%$ of it, a
raw own-deflator relative-price leg would leave trade *volumes* permanently shifted after a purely
nominal FX shock (`eps_e_perm`) — money non-neutrality in trade. The final trade form therefore
uses the real RER (the genuine competitiveness object) plus each deflator's **own stationary
error-correction residual** (SS $=0$ under every shock), which carries the transitory
un-passed-through import-price component while restoring nominal neutrality (§13). For the
commodity boom this means the AUD appreciation acts on non-resource competitiveness through the
real RER, exactly as intended.

### 12.5 Mechanism 3 — the household ToT income channel is live but tiny

The earlier vintage of the model carried the household terms-of-trade income channel as
*dead* ($\lambda_{toti}=0$, a single short-run consumption term estimated at $t=-0.50$). That
framing is now stale. The channel was rebuilt structurally as Option A: the commodity windfall
reaches households through **property income**. The property-income gap reads the observed
commodity-price level,

$$\widehat{prop}^{H}_t = \rho_{prop}\,\widehat{prop}^{H}_{t-1} + \alpha_{prop,y}\,\hat y^{au}_{t-1} + \alpha_{prop,ph}\,ph^{gap}_{t-1} + \alpha_{prop,i}\,\tfrac{\tilde\imath_{t-1}}{100} + \alpha_{prop,com}\,\tfrac{pcom^{lev}_{t-1}}{100} + \varepsilon^{prop}_t \tag{12.1}$$

where $\widehat{prop}^H$ is the household property-income gap (percent), $\tilde\imath$ the rate
gap, and $pcom^{lev}$ the observed real commodity-price level. A commodity windfall lifts domestic
dividends, raising property income and feeding consumption through the household block's
hand-to-mouth property leg and the OCOR target (§6). The structural change is honest but the
*magnitude* is small: the commodity loading is estimated at $\alpha_{prop,com}=0.01$ (small/weak;
`estimate_prop_income_commodity.m`, ABS 5206 household dividend income vs ABS 6457 commodity
export price), and it is estimated on the *household* series so the foreign leakage is already
netted. Table 12.3 records the estimated property-income process; the commodity row is the live
ToT-via-property channel.

**Table 12.3 — household property-income gap (estimation)**

| Coef | Value | t | Status | Source |
|---|---|---|---|---|
| $\rho_{prop}$ | 0.644 | 7.2 | estimated | ABS 5206 A2302916W (n=116, 1993–2021) |
| $\alpha_{prop,y}$ | 0.377 | 1.1 | estimated (weak) | property-income est. |
| $\alpha_{prop,ph}$ | 0.256 | 3.0 | estimated (sig) | property-income est. |
| $\alpha_{prop,i}$ | 0.50 | — | calibrated | conservative (reduced-form 1.68 cycle-confounded) |
| $\alpha_{prop,com}$ | **0.01** | — | estimated (small/weak) | `estimate_prop_income_commodity.m` |

In the IRF the channel shows up as $\widehat{prop}^H\,+0.408\%$ (@Q5) on a 10% boom —
the property-income response is front-loaded, arriving with the commodity price jump itself and
then fading — moving house prices ($ph^{gap}\,-0.265\%$ @Q10) and wealth ($wealth^{gap}\,-0.308\%$ @Q71) and
consumption modestly — order-1, not a multiplier. The house-price and wealth gaps in fact turn
transitorily *negative*: the AUD appreciation and the early trade-exposed output dip dominate
the small property-income lift, so the net asset-price impulse is weak rather than a
demand multiplier. The reason the channel stays tiny is the same foreign-ownership mute of
§12.3: most mining dividends do not accrue to Australian households. The faithful framing is therefore "present and
empirically tiny", not "dead" — the channel exists and is correctly signed, but Australia's
foreign-ownership structure keeps it small. (Consistent with this, the direct property
permanent-income leg in the consumption target, $\beta_{cp}$, was **data-rejected** to 0 — it
was wrong-signed/insignificant on AU data.)

### 12.6 Mechanism 4 — the fiscal windfall is saved, not recycled

The commodity windfall is real on the *revenue* side: the corporate-tax-revenue gap loads on
the commodity price at +0.24 ($t=3.8$), now wired as the resource-fiscal satellite

$$rev^{res}_t = \chi_{CIT}\,pcom^{lev}_t + \chi_{roy}\,pcom^{lev}_{t-1}, \qquad gov\_debt^{res}_t = gov\_debt^{res}_{t-1} - rev^{res}_t \tag{12.2}$$

with $\chi_{CIT}=0.011$ pp-of-GDP per pp of commodity price (the estimated +0.24 CIT-windfall
elasticity times the $\approx$ 4.5% CIT/GDP share) and a royalty leg $\chi_{roy}=0.009$
(calibrated to Treasury/PBO commodity-revenue sensitivities in the PEER-A form; an ABS 5512 GFS
estimation is left for future work). The satellite reads the commodity **level** `pcom_level`
(since the 2026-06-25 trend/cycle migration), so a *permanent* terms-of-trade shift durably
lifts the flow (sovereign-fund accumulation). It is no longer report-only: $rev^{res}$ feeds the
government financing block $b_G$ (sovereign premium plus debt-rule transfers), while
$gov\_debt^{res}$ remains the sovereign-fund reporting satellite.

But the windfall is **not recycled into spending**. Discretionary government consumption does
not respond procyclically to commodities (the spending-on-commodity loading was estimated
wrong-signed, $t=-1.1$), so the fiscal rule's level error-correction and countercyclical
$\phi_g\,\hat y^{au}$ term (§15) let the revenue accumulate as **debt reduction**, not
stimulus. The satellite is deliberately *not* routed through the CIT *rate* instrument
$\tau^{CIT}_{gap}$ (which feeds the user cost of capital — routing it there would make a boom
contractionary). The result is fiscal honesty without a demand impulse: the windfall lands as
a public saving flow.

This closes the windfall-accounting triangle. Of the commodity windfall, households get
$\approx 0$ (the foreign-ownership mute plus tiny $\alpha_{prop,com}$), the government gets
$\chi$ but saves it, and foreigners get the $\phi_{fo}=0.70$ dividend share. There is no large
recycled domestic demand impulse in any of the three legs — which is exactly why the simulated
GDP response ($+0.60\%$, slow, capacity-driven) is muted relative to the textbook story.

### 12.7 The permanent terms-of-trade shock and the Dutch-disease RER trend

The trend/cycle decomposition of the commodity price (§4) gives the model a genuinely
*permanent* commodity channel the old single-accumulator specification could not carry. The
observed real price `pcom_level` error-corrects at the estimated slow speed $\lambda_{pcom}=0.10$
(half-life $\approx$ 6.6q) toward a driftless permanent trend `pcom_bar`, and the transitory
`pcom_gap` is their difference. A permanent terms-of-trade shock (`eps_tot_perm`, perturbing the
trend `pcom_bar`) is **real-neutral on the GDP level** ($\ln Q\approx 0$ at Q200) but produces a
**permanent real-exchange-rate trend**. The equilibrium RER trend is

$$s^{bar} = -\,\theta_{rer,com}\,pcom^{bar}, \qquad \theta_{rer,com}=0.107, \tag{12.3}$$

so a permanent commodity-price rise ($pcom^{bar}>0$) delivers a permanent *appreciation*
($s^{bar}<0$; model sign: $s$ up $=$ depreciation). The coefficient $\theta_{rer,com}=0.107$ is
the cointegrating $\ln\mathrm{TWI}\sim\ln P^{com}$ levels elasticity (`estimate_rer_commodity.m`).
Crucially, this permanent appreciation lives entirely in the **trend** $s^{bar}$, which enters
*only* the I(1) export/import level targets ($\ln x_{eq}$, $\ln m^{ne}_{eq}$, $\ln m^{e}_{eq}$)
and the nominal FX accumulator `e_level`; the **stationary** $s^{gap}$ and every growth equation
are untouched. Routing the I(1) trend into the stationary $s^{gap}$ was tested and **reverted** —
it made $s^{gap}$ an I(1) accumulator and blew the simulated variance up 49-fold
(`check_moments`). During the transition to the new trend, $s^{gap}$ *overshoots* transitorily
(the VAR gate reports $s^{gap}$ up to $+1.89\%$ at Q12 for a 10$\times$ `eps_tot_perm` impulse)
and then reverts to $\approx 0$ — it is the trend $s^{bar}$, not the gap, that carries the
permanent Dutch-disease appreciation. The Dutch-disease mechanism therefore shows up in AU-PAC as
a permanent relative-price / real-exchange-rate shift, **not** as a permanent output loss. It is
an AUSPAC-specific addition with no FR-BDF counterpart.

The transitory commodity$\to$FX leg is a small calibrated $\beta_{s,tot}=0.0003$ on `pcom_gap`
(the larger appreciation in the transitory IRF comes through the monetary-reaction UIP channel
after the boom raises inflation and the policy rate); the earlier permanent FX loading
$\beta_{s,perm}=0.024$ has been **retired**: routing the permanent commodity trend through the
*stationary* $s^{gap}$ turned $s^{gap}$ into an I(1) accumulator (the 49-fold variance blow-up
above), so the permanent leg is now carried entirely by the $s^{bar}$ trend, which feeds only the
I(1) level targets and thereby keeps $s^{gap}$ stationary. The trend uses the levels elasticity
0.107 directly, with no $1/(1-\rho_s)$ AR-adjustment (the old 0.024 was $0.107\,(1-\rho_s)$, the
amplitude that route had required).

### 12.8 Contrast with representative-agent AU DSGEs

The peak gap response (a $\approx$ 0.2% swing, slow and capacity-led) is of the same order as
the +0.25–0.35% that representative-agent Australian DSGEs report (e.g. RBA-DSGE, RDP 2015-07),
but it arrives **much later** and through **capacity** rather than demand. Those models tend to
overstate the household leg of commodity transmission for two structural reasons AU-PAC rejects
on data. First, they typically assume a *domestic* resource owner, so the entire windfall is
national income — whereas $\phi_{fo}=0.70$ of Australian mining profit leaves the country.
Second, they typically assume *meaningful consumer exchange-rate pass-through*, so the
appreciation generates a sizeable real-income gain — whereas the estimated consumer ERPT is only
0.143. AU-PAC's deeper point is that terms-of-trade *cycles* have modest real effects: the famous
2003–13 boom was substantially a trend/level phenomenon, and it is precisely the new permanent
channel (§12.7) — not the cyclical gap — that carries it, as a permanent RER appreciation rather
than a permanent output gain. This is the one place where AU-PAC diverges from both published AU
DSGEs, and the divergence is a feature of Australian commodity transmission (foreign ownership,
low consumer ERPT, unrecycled fiscal windfall), not a modelling error.

### 12.9 The peer AU models structural-lever comparison

The mining block was benchmarked against the two closest Australian structural models — PEER-B
(Murphy/Treasury) and PEER-A (Treasury / Outlook Economics) — and three of their commodity
structural levers were tested on AU data (`results_mining_structural_tests.txt`) rather than
imposed.

- **L1 — rate-sensitive mining investment** (PEER-B's Tobin's-q on a real long rate / WACC):
  **rejected.** Mining capex is insensitive to both the policy rate and the real long rate
  ($t=-0.76$); $\sigma_{ibm}=0$ stands (§12.3, §4).
- **L2 — resource-export relative-price / RER elasticity** (PEER-B's constant-elasticity-of-
  transformation export supply): **not warranted.** Australian resource *volumes* are price-
  taker / capacity-bound; there was insufficient TWI history to identify the leg, so the
  resource-export decomposition is retained as reporting only ($b_{xres}=0$).
- **L3 — decreasing returns to mining capital:** **adopted, the PEER-A way.** PEER-B imposes
  decreasing returns via a separate mineral-resource fixed factor; PEER-A (which has *no* fixed
  factor) does it with a CES capital share below one plus a capital-augmenting efficiency.
  PEER-A is the chosen template: the mining capacity capital elasticity is
  $\kappa^{QK}_m=0.51$ (bracketed by the PEER-B reproducible-capital anchor 0.42–0.59 and by the
  levels regression $k_K=0.514$, $t=18.6$, though that direct slope is cycle/small-sample
  contaminated), with the resource rent represented through the quasi-rent cash-flow accounting
  ($s_{rent,m}=0.50$) rather than an explicit fixed-factor state, plus an effective-labour-supply
  leg at the complementary CRS share $(1-\kappa^{QK}_m)=0.49$ (§4).

The verdict is that the peer AU models *structural commodity levers are largely not supported on
Australian data* — mining is commodity/supply-driven and both rate- and RER-insensitive — so
the modest commodity IRF is the honest, data-grounded magnitude rather than a tuning choice.
AU-PAC keeps a PAC + forward-looking-expectations core (the mining-investment equation is
itself now a forward-looking PAC; §4), which is better suited than PEER-A's backward ECMs to an
identified monetary-transmission tool; the one item flagged for future work is re-estimating
the L3 decreasing-returns elasticity on a structured production function with the resource fixed
factor (the naive fixed-factor levels regression returns a fragile, wrong-signed
$\kappa\approx 0.16$ with a spurious $DW\approx 0.3$–0.6, so identification currently leans on
the capital-share anchor and a single boom episode).

### 12.10 Summary of the diagnosis

The simulated commodity$\to$domestic-GDP transmission in AU-PAC is genuinely muted: a 10%
boom raises real GDP only +0.552% by Q42, with a modest early gap dip ($-0.081\%$ at
Q9) that turns mildly positive as capacity arrives (+0.203% at Q36), a strong AUD
appreciation ($-$4.146% at Q13), and an on-impact inflation pulse (CPI $\pi_{au}\,+0.112\%/q$,
value-added-price $\pi^Q\,+1.409$ annualised pp) driven by the world-price-taker mining
deflator. The muting
is not a defect; it is the joint product of four estimated Australian facts — $\phi_{fo}=0.70$
foreign-owned import-heavy rate-insensitive mining, 0.143 consumer ERPT, a live-but-tiny
($\alpha_{prop,com}=0.01$) household ToT income channel, and a fiscal windfall that is saved
rather than recycled — each of which is an estimate or a data-rejection rather than a
calibration knob. The terms-of-trade *cycle* has modest real effects; the permanent component
shows up as a Dutch-disease real-exchange-rate trend ($s^{bar}=-\theta_{rer,com}\,pcom^{bar}$,
$\theta_{rer,com}=0.107$) rather than as a permanent output change. This is the paper's signature
Australian finding, and the one place the model deliberately diverges from representative-agent
AU DSGEs.


`\clearpage`{=latex}

------

**Part VI — Policy and financial markets**

------

## 13. Monetary policy and the term structure

This chapter documents the model's monetary core: the RBA policy rule, the term structure that
prices the long yield off expected future short rates, and the bank-rate complex that carries the
cash rate out into the household mortgage and deposit rates. It is the block that closes the
stabilisation loop — a demand shock opens an activity gap, the rule moves the cash rate, and the rate
propagates back through demand — so it sets the depth and timing of every conditional response in the
paper. Three features distinguish the current specification from the model's earlier drafts and from
the FR-BDF template it ports: the rule now leans against the **unemployment gap** rather than the
output gap (the MARTIN convention for Australia); the *belief* (companion-VAR) rate has been
re-specified as a monotone AR(1) under "Fix-C", partially repairing a previously near-dead long rate;
and the mortgage rate has been re-anchored on the cash rate, restoring the variable-rate cash-flow
channel that is central to Australian monetary transmission. The chapter closes with the two policy
extensions the harness now supports beyond the estimated rule: a finite-horizon **optimal-control**
(loss-minimising) cash-rate path, and an **unemployment floor** that mirrors the effective lower bound
inside the same policy programme.

### 13.1 The endogenous policy rule

AU-PAC's short rate is the RBA cash rate, set endogenously by an inertial Taylor rule. The rule is
written in deviation form: the cash-rate *gap* $i^{gap}_t = i^{au}_t - \bar\iota_t$ smooths its own
lag and leans against the lagged inflation and activity gaps,

$$
i^{gap}_t = \lambda_i\, i^{gap}_{t-1}
          + (1-\lambda_i)\bigl(\alpha_i^{live}\, \tilde\pi^{au}_{t-1} - \beta_u\, u^{gap}_{t-1}\bigr)
          + \varepsilon^i_t,
\tag{13.1}
$$

where $\tilde\pi^{au}_t = \pi^{au}_t - \bar\pi^{au}_t$ is the CPI-inflation gap and
$u^{gap}_t = u_t - u^*_t$ is the unemployment gap (the deviation of unemployment from the NAIRU of
§5). The realised level cash rate adds the slow-moving neutral-rate anchor,

$$
i^{au}_t = i^{gap}_t + \bar\iota_t, \qquad
\bar\iota_t = \lambda_{\bar\iota}\,\bar\iota_{t-1} + (1-\lambda_{\bar\iota})\, i_{ss} + \varepsilon^{\bar\iota}_t,
\tag{13.2}
$$

with $i_{ss} = 1.0491$ %/quarter ($\approx 4.2\%$ annual) and a near-unit-root anchor
($\lambda_{\bar\iota}=0.985$): nominal anchoring of the rule is carried by $\bar\iota$, not by the gap.

Two design choices in (13.1) are worth stating plainly. First, **the activity argument is the
unemployment gap, not the output gap.** The earlier drafts of this paper wrote the rule with an
output-gap weight $\beta_i$; the live rule replaces that leg with $-\beta_u\,u^{gap}$, so a higher
unemployment rate (relative to the NAIRU) cuts the cash rate. This is the MARTIN convention,
matching the RBA's dual-mandate framing in which the labour-market (Okun) gap is the operational
target. The loading $\beta_u = 64.4$ is **imposed** as the Okun-equivalent of the historical
output-gap response, $\beta_u = 100\times\beta_i/|\text{okun}|$ with the retained legacy estimate
$\beta_i = 0.0837$ and an Okun coefficient of $-0.13$. The $\times 100$ factor is a units repair (the
2026-07-03 deep review): the unemployment gap is fraction-class ($0.01 = 1$pp) whereas the inflation
and rate gaps are percent-class, so the pre-repair value $\beta_u = 0.644$ was riding the
percent/fraction seam at roughly $1/100$ effective strength (an output response of "$\approx$nil"). The
$\times 100$ rescale restores the intended $0.644$ %/q per 1pp unemployment gap ($\approx 2.6$pp
annual, MARTIN-class). $\beta_i$ itself is now a retained-but-unused legacy parameter. Second, the
rule is **heavily inertial**: $\lambda_i = 0.9576$ is a half-life of roughly sixteen quarters, so the
rule moves the rate slowly and a transitory shock to demand is met by a gradual, persistent rate path
rather than a sharp one. The inflation loading is $\alpha_i^{live} = \alpha_i = 0.3001$ (an optional
`STRONG_TAYLOR` robustness flag raises the live loading to $1.04$ to verify the Taylor principle, but
the production rule uses the estimate, and the flag defaults off so the rule is bit-identical).

Table 13.1 collects the rule's parameters and their status. The two persistence/loading legs that
matter most — $\lambda_i$ and $\alpha_i$ — are AU single-equation OLS write-backs (the historical
Metropolis–Hastings posteriors were $\lambda_i \approx 0.828$ and $\alpha_i \approx 0.279$,
reconciled in the methodology chapter); $\beta_u$ is imposed by the Okun conversion, not freely
estimated, and is disclosed as such.

**Table 13.1 — Policy-rule parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\lambda_i$ | 0.9576 | Live-rule rate persistence (smoothing) | Estimated (AU OLS; MH 0.828) | rule reconciliation |
| $\alpha_i$ | 0.3001 | Inflation-gap response | Estimated ($\approx$ MH 0.279) | rule reconciliation |
| $\beta_u$ | 64.4 | Unemployment-gap response (fraction-class; $=0.644$ %/q per 1pp $\approx 2.6$pp annual, MARTIN-class) | Imposed ($=100\times\beta_i/\lvert\text{okun}\rvert$; the $\times100$ is the 2026-07-03 units repair — the pre-repair $0.644$ rode the percent/fraction seam at $\sim 1/100$ effective strength) | B1 swap + M2 rescale |
| $\beta_i$ | 0.0837 | Legacy output-gap loading (declared, unused) | Estimated (legacy; MH 0.135) | — |
| $|\text{okun}|$ | 0.13 | Okun coefficient in the $\beta_i\!\to\!\beta_u$ conversion | Calibrated (round-number; cf. the belief-companion $okun_{coeff}=-0.1143$) | — |
| $\lambda_{\bar\iota}$ | 0.985 | Cash-rate anchor AR(1) | Calibrated | — |
| $i_{ss}$ | 1.0491 | Cash-rate steady state (%/q) | Calibrated (sample mean) | — |

### 13.2 The belief rate and the dual persistence (Fix-C)

The model's expectations are formed by a frozen companion VAR (the belief block of §1) whose own
policy-rate row supplies the discounting state inside the term-structure and UIP present values. The
companion's cash rate is

$$
b^{i,gap}_t = a_{1,i}\, b^{i,gap}_{t-1} + a_{2,i}\, b^{i,gap}_{lag,t-1}
            + \alpha_i^{bel}\, b^{\pi}_{t-1} - \beta_u^{bel}\, b^{u}_{t} + \varepsilon^i_t,
\tag{13.3}
$$

with $a_{2,i}=0$ so that the second lag is off and the belief rate is a *monotone AR(1)* at
$a_{1,i}=0.85$. Two details of (13.3) reflect the 2026-07-03 ESAT-BVAR re-estimation of the companion.
First, the belief now carries its **own** inflation loading $\alpha_i^{bel}=0.0441$ rather than
borrowing the live $\alpha_i$. Second, the belief unemployment gap $b^u_t$ enters
**contemporaneously**, not lagged: the companion is identified with a triangular contemporaneous
matrix $A_0$, under which the same-quarter Okun combination is admissible. On that triangular $A_0$ the
belief unemployment loading is $\beta_u^{bel}=9.90$ (model units — the percent-native $0.0992$ rescaled
$\times 100$ to match the live fraction-class convention), which is the long-run-matched analogue of
the live response and is *stable* under the triangular $A_0$. This supersedes the earlier
impact-matched compromise value $2.73$: under the old lag-1 feedback the LR-matched loading destabilised
the backward companion (max$|$eig$|$ up to $1.36$), whereas the contemporaneous triangular form carries
the full LR response without exploding.

The belief rate's persistence is deliberately **distinct from the live rule's**. The live rule
persists at $\lambda_i = 0.9576$; the belief is the separate $a_{1,i}=0.85$. This dual persistence is
load-bearing and is disclosed as a departure from the FR-BDF/ECB-MC belief–live-consistency
convention, under which the satellite's policy-rate row reproduces the model's own rule. The reason is
a resonance: a consistent (near-unit-root) belief rate would feed a large forward present value of the
rate gap into the UIP cumulant, blowing up the exchange rate and re-igniting the
$i^{gap}\!\to\! pv^{uip}\!\to\! s^{gap}\!\to\!$ trade $\to\hat y\to$ Taylor loop. Detuning the belief
breaks that loop while leaving the live rule at its estimated persistence.

The *form* of the detuning is the substance of "Fix-C". The earlier drafts achieved bounding by a
crude device — a "fast" belief rate $\lambda_i^{belief}=0.1$ (half-life $0.30$q) that collapsed the
$pv^{uip}$ loading from roughly $+8$ to $+0.1$. That tamed the FX response but it also broke the term
structure: a belief rate that mean-reverts in a single quarter cannot reverse, and an AR(1) belief
that can only decay leaves the long rate effectively dead. Fix-C retired the $0.1$ detune in favour of
a peer-consistent $a_{1,i}=0.85$ AR(1) and normalised the UIP present-value weight (§13.4), which
partially restores the 10-year yield's response without re-opening the FX resonance. A natural
question is whether an AR(2) reversal in the belief rate (an $a_{2,i}<0$ leg, letting the believed rate
path overshoot and return) would repair the long rate further; the answer found in development is no —
the reversal *kills* the long rate rather than restoring it, so $a_{2,i}$ is held at zero. The legacy
$\lambda_i^{belief}=0.1$ parameter is retained inert for compatibility but no longer governs the
belief rate.

**Table 13.2 — Belief-rate (companion-VAR) parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $a_{1,i}$ | 0.85 | Belief-rate persistence (Fix-C, monotone AR(1)) | Calibrated (peer-consistent; was 0.1 detune) | Fix-C |
| $a_{2,i}$ | 0.0 | Belief AR(2) reversal (off) | Calibrated-off (reversal kills the long rate) | Fix-C |
| $\alpha_i^{bel}$ | 0.0441 | Belief inflation-gap loading (own, not the live $\alpha_i$) | Estimated (ESAT-BVAR 2026-07-03) | ESAT-BVAR |
| $\beta_u^{bel}$ | 9.90 | Belief unemployment-gap response (contemporaneous, triangular $A_0$) | Imposed/estimated (LR-matched; the impact-matched $2.73$ under lag-1 feedback was explosive) | ESAT-BVAR / M2 rescale |
| $okun_{coeff}$ | $-0.1143$ | Belief-Okun slope (contemporaneous gap combination) | Estimated (ESAT-BVAR 2026-07-03) | ESAT-BVAR |

### 13.3 The term structure

The 10-year government yield is built on the expectations hypothesis: it is the present value of
expected future short rates plus a term premium and a sovereign risk premium. The present value of the
short-rate path is a geometric discounting,

$$
pv_{i,t} = (1-\kappa_{10})\, i^{au}_t + \kappa_{10}\, \mathrm{E}_t[pv_{i,t+1}],
\qquad \kappa_{10}=0.97,
\tag{13.4}
$$

whose discount factor $\kappa_{10}=0.97$ gives an effective duration of about ten years. The long yield
adds the term premium and a (zero-at-steady-state) country risk premium $cp\_gap$,

$$
i^{10Y}_t = pv_{i,t} + tp_t + cp\_gap_t + \varepsilon^{10Y}_t.
\tag{13.5}
$$

The term premium itself is an estimated AR(1) reverting to its steady state, now carrying a
domestic-cyclical leg and a US spillover,

$$
tp_t = \rho_{tp}\, tp_{t-1} + (1-\rho_{tp})\, tp_{ss}
     + \beta_{1,tp}\,\hat y^{au}_{t-1} + \beta_{2,tp}\, ustp^{gap}_t + \varepsilon^{tp}_t,
\tag{13.6}
$$

where both forcing legs are zero at steady state so that $tp_{ss}$ is preserved. The persistence
$\rho_{tp}=0.8807$ is AU OLS on the proxy $tp_t = i^{10Y}_t/4 - i_t$ (t = 20.6, $R^2 = 0.77$, N = 131,
1993Q1–2025Q4); the implied sample-mean spread is $0.18$ %/q, but $tp_{ss}$ is left calibrated at
$0.30$ %/q because the premium is latent relative to the observable yield-curve spread. The
domestic-cyclical loading $\beta_{1,tp}=1.0$ on the lagged output gap and the US pass-through
$\beta_{2,tp}=0.30$ (on a calibrated $\rho_{ustp}=0.90$ AR(1) US-term-premium gap) are both calibrated
— the results file shipped $\beta_{1,tp}=0.00$ first and the domestic leg was turned on in a later
sign-checked commit; there is no clean AU latent-term-premium series to estimate $\beta_{2,tp}$ against.

The arithmetic of the steady state is clean and unchanged: the long yield rests at
$i^{10Y}_{ss} = i_{ss} + tp_{ss} = 1.0491 + 0.30 = 1.349$ %/quarter ($\approx 5.4\%$ annual). The
block is **regime-aware**: in the production VAR regime $pv_i$ is a frozen companion-VAR present-value
literal (deviation form, made steady-state-exact by a unit pass-through of the lagged anchor), so the
yield internalises the expected mean-reverting cash-rate path through the companion; in the HYBRID and
full-MCE regimes (13.4) is the genuine forward recursion. The Fix-C re-specification of the belief rate
enters the production yield through the literal's belief states.

**Table 13.3 — Term-structure and risk-premium parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\kappa_{10}$ | 0.97 | Long-rate PV discount ($\approx$ 10-yr duration) | Calibrated | — |
| $\rho_{tp}$ | 0.8807 | Term-premium AR(1) | Estimated (t = 20.6, $R^2$ = 0.77, N = 131) | `results_term_premium.txt` |
| $tp_{ss}$ | 0.30 | Term-premium steady state (%/q) | Calibrated (implied 0.18; left at 0.30) | `results_term_premium.txt` |
| $\beta_{1,tp}$ | 1.0 | TP loading on lagged output gap | Calibrated (shipped 0.00 first; live 1.0) | `results_term_premium.txt` |
| $\beta_{2,tp}$ | 0.30 | US$\to$AU term-premium pass-through | Calibrated (no clean AU latent-TP series) | `results_term_premium.txt` |
| $\rho_{ustp}$ | 0.90 | US 10Y TP-gap AR(1) | Calibrated (FRED ACMTP10 unreachable) | `results_term_premium.txt` |

### 13.4 The forward UIP present value

The same belief rate also drives the exchange rate through a forward present value of the AU–US
policy-rate differential,

$$
pv^{uip}_t = (1-\beta_{uip})\bigl[(i^{au}_t-\bar\iota_t) - (i^{us}_t-\bar\iota^{us}_t)\bigr]
           + \beta_{uip}\,\mathrm{E}_t[pv^{uip}_{t+1}], \qquad \beta_{uip}=0.92.
\tag{13.7}
$$

This object is the UIP driver consumed by the exchange-rate gap of §12. The detail that makes (13.7)
behave is the **normalisation** introduced by Fix-C: the $(1-\beta_{uip})$ prefactor makes $pv^{uip}$ a
discounted *average* rate gap rather than the un-normalised cumulant of the earlier drafts, in which
the present value evaluated to roughly $8\times$ the contemporaneous rate gap at a near-unit-root belief
rate and blew up the FX response. With the normalised weight and the monotone belief rate, the spot
AUD internalises a bounded multiple of the policy-rate differential. As with $pv_i$, this is a frozen
literal in the production VAR regime and the genuine forward recursion under HYBRID/MCE; its steady
state is zero. The exchange-rate gap that reads it loads it at $\alpha_{s,uip}=0.0185$ (the FX-strength
coefficient of §12), so the FX resonance is contained by the *product* of the small normalised
present value and the small loading.

### 13.5 The bank-rate complex: mortgage and deposit rates

The long yield and the cash rate anchor the household bank-rate complex. The decisive equation for
Australian transmission is the **mortgage (bank lending) rate**, which reprices toward a blended
cash/long anchor,

$$
i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1}
         + (1-\rho_{LH})\bigl(\omega_{LH}\, i^{au}_t + (1-\omega_{LH})\, i^{10Y}_t + spread_{LH}\bigr)
         + \varepsilon^{LH}_t.
\tag{13.8}
$$

The economics of this block turn on $\omega_{LH}$. Australian mortgages are predominantly
variable-rate and reprice off the cash rate, so the anchor is roughly **88% the cash rate and only 12%
the 10-year**: the re-estimation on RBA/ABS mortgage-rate data gives $\omega_{LH}=0.8829$ (the cash-rate
leg significant at t = 3.21; the 10-year leg insignificant at t = 0.50), $\rho_{LH}=0.7996$ (t = 20.65,
$R^2 = 0.949$, N = 127) and a spread of $spread_{LH}=0.6851$ %/q ($\approx 2.7\%$ annual). This
re-anchoring is the single most consequential fix in the block. The earlier specification anchored the
mortgage rate on the 10-year rate only ($\omega_{LH}=0$): because a transitory cash-rate shock barely
moves the 10-year under the expectations hypothesis, that left the household cash-flow channel
**structurally dead** — a 100bp tightening moved the mortgage rate by only about $0.001$. Under the
re-anchored estimate, the same 100bp tightening moves $i^{LH}$ by about **+0.15 @Q9**, restoring the
first link of the cash-flow chain (the second being the endogenous debt-service ratio of the housing
block, §8). The mortgage rate then drives the DSR, housing investment, and house prices.

The deposit/savings rate $i^{dep}$ takes the same blended-anchor form with a *below-cash* margin
($\omega_{dep}=0.70$, $spread_{dep}=-0.15$, $\rho_{dep}=0.80$, all calibrated); it feeds the
deposit-interest-income offset that partially nets the borrower's DSR drain. The further rate objects
that route the long yield onward — the WACC funding rates ($i^{COE}$, $i^{LB,firms}$, $i^{BBB}$) and the
sectoral asset returns ($i^F$, $i^G$, $i^H$, $i^N$) — belong to the financial-accelerator/WACC block
(§14) and the household cash-flow block and are documented there.

**Table 13.4 — Bank-rate-complex parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\rho_{LH}$ | 0.7996 | Mortgage-rate smoothing | Estimated (t = 20.65, $R^2$ = 0.949, N = 127) | `results_mortgage_anchor.txt` |
| $\omega_{LH}$ | 0.8829 | Cash-rate share of mortgage anchor | Estimated (cash t = 3.21; 10y t = 0.50) | `results_mortgage_anchor.txt` |
| $spread_{LH}$ | 0.6851 | Mortgage spread over anchor (%/q) | Estimated (sample-mean margin) | `results_mortgage_anchor.txt` |
| $\beta_{uip}$ | 0.92 | Forward-UIP PV continuation weight | Calibrated | — |
| $\omega_{dep}$ | 0.70 | Cash-rate share of deposit anchor | Calibrated | — |
| $spread_{dep}$ | $-0.15$ | Deposit margin below anchor (%/q) | Calibrated | — |
| $\rho_{dep}$ | 0.80 | Deposit-rate smoothing | Calibrated | — |

### 13.6 Signature dynamics: the 100bp monetary tightening

The block's signature is the conditional response to a 100bp cash-rate tightening — a positive
$\varepsilon^i$ impulse scaled to a $+0.25$ %/q (i.e. $+25$bp quarterly $=$ 100bp annual) impact on the
cash rate. Table 13.5 reports the headline peaks in the production VAR regime; the impulse moves the
realised cash rate $i^{au}$ to its $+0.250$ %/q impact and the rule then unwinds it gradually under the
$\lambda_i=0.9576$ smoothing.

**Table 13.5 — 100bp tightening, production VAR (REGIME=0, scale $\approx 2.26$)**

| Variable | Peak | Quarter |
|---|---|---|
| Cash rate $i^{au}$ | $+0.250$ %/q (impact) | Q1 |
| Output gap $\hat y^{au}$ | $-0.339\%$ | Q7 |
| Real GDP $\ln Q$ | $-0.367\%$ | Q8 |
| Exchange rate $s^{gap}$ | $-0.624\%$ | Q6 |
| 10-year yield $i^{10Y}$ | $+0.019$ %/q | Q2 |
| CPI inflation $\pi_{au}$ | $-0.058$ %/q | Q4 |
| Wage inflation $\pi_w$ | $-0.106$ %/q | Q4 |
| VA-price inflation $\pi^Q$ (ann. pp) | $-0.318$ | Q4 |
| Consumption growth $\Delta\ln c$ | $-0.188\%$ | Q2 |
| Business-inv. growth $\Delta\ln i^B$ | $-0.261\%$ | Q4 |
| Housing-inv. growth $\Delta\ln i^H$ | $-0.229\%$ | Q4 |

Several features are worth drawing out. **The long rate now moves the right way, but barely.** The
10-year yield rises just $+0.019$ %/q at its Q2 peak against the $+0.250$ %/q cash-rate impulse — a
tightening pushes the long yield up a touch, then it fades, so the response is muted but no longer
perverse. A transitory short shock barely shifts the long rate under the expectations hypothesis,
exactly as the $\kappa_{10}=0.97$ duration implies. This is the intended signature, and the candid
reading is that the repair is partial: Fix-C lifted the response off the pre-fix near-zero (the long
rate was effectively dead under the old $0.1$-detune belief), but the production yield's reaction
remains small because the belief rate at $a_{1,i}=0.85$ is less persistent than the live rule. A fully
consistent belief would move the long rate more but would re-open the FX resonance; the production
model accepts the partial-repair trade-off and documents it.

**The transmission is endogenously stabilising and long-run neutral.** The rule closes the loop
(demand shock $\to$ activity gap $\to$ rule $\to$ rate $\to$ demand), and all real and nominal levels
revert to $\approx 0$ at long horizons (real GDP is at $-0.011\%$ by Q200), confirming monetary
neutrality. The deepest real effect is the early, rate-sensitive expenditure: housing and consumption
growth trough first (Q2–Q4), business investment shortly after, and the output gap bottoms at
$-0.339\%$ in Q7. The household cash-flow chain is live: through the re-anchored mortgage rate, the
100bp tightening troughs house prices $ph^{gap}$ at $-1.25\%$ (Q7), housing wealth
$prop^{gap}_{H,real}$ at $-0.86\%$ (Q10), net housing wealth $wealth^{gap}$ at $-0.81\%$ (Q15), and
turnover $to^{gap}$ at $-0.70\%$ (Q7) — the variable-rate channel that the old 10-year-only anchor had
severed.

**The forward regimes amplify.** Table 13.6 reports the output-gap, GDP, exchange-rate and
unemployment responses across the three expectation regimes. The financial forward jumpers deepen transmission: full-MCE (all five present-value
objects forward) reaches $-0.378\%$ and HYBRID (only $pv_i$, $pv^{uip}$, $pv_{r,lh}$ forward) reaches
$-0.386\%$, both deeper than the VAR's $-0.339\%$, because the forward-looking long rate and exchange
rate carry more of the policy news on impact. The exchange-rate response is broadly the same size
across regimes ($s^{gap}$ peaks $-0.624\%$ VAR, $-0.586\%$ MCE, $-0.611\%$ HYBRID): the shared UIP
coefficients were calibrated for the production VAR, so the forward regimes do not deliver a
systematically larger FX jump — a disclosed cost of the regime-shared calibration rather than a
structural property.

**Table 13.6 — Monetary IRF by expectation regime (100bp tightening)**

| Regime | $\hat y^{au}$ trough | $\ln Q$ trough | $s^{gap}$ peak | $u^{gap}$ peak |
|---|---|---|---|---|
| VAR (REGIME = 0, production) | $-0.339\%$ @Q7 | $-0.366\%$ @Q8 | $-0.624\%$ @Q6 | $+0.105$ pp @Q7 |
| full-MCE (REGIME = 1) | $-0.378\%$ @Q6 | $-0.433\%$ @Q8 | $-0.586\%$ | $+0.052$ pp @Q5 |
| HYBRID (REGIME = 2) | $-0.386\%$ @Q7 | $-0.451\%$ @Q18 | $-0.611\%$ | $+0.115$ pp @Q7 |

The unemployment-gap column breaks the output-gap ordering: full MCE's $u^{gap}$ is the *smallest*
(+0.052 pp, and earliest at Q5) despite its deeper output-gap trough, because employment is a
forward-looking PAC block under REGIME=1 and looks through the transitory shock, whereas the two
backward-labour regimes (VAR, HYBRID) error-correct employment mechanically to ~+0.11 pp @Q7.

For completeness, the term premium is itself a shockable lever. A 100bp term-premium shock
($\varepsilon^{tp}$, scale $\approx 5.0$) raises the 10-year yield one-for-one on impact
($i^{10Y}=+0.250$ @Q1), and because it bypasses the cash rate and bites directly on the WACC and the
long-rate leg of the mortgage anchor, it transmits to activity comparably to a policy shock: real GDP
troughs at $-0.322\%$ (Q9), the output gap at $-0.252\%$ (Q7), and the AUD at $s^{gap}=-1.546\%$ (Q6).
This is the channel through which financial-conditions news — distinct from the policy rate — reaches
the real economy.

### 13.7 Policy analysis: optimal control and the unemployment floor

Beyond simulating the estimated rule, the harness supports two policy extensions that treat the
cash-rate path as an object of *choice*: a finite-horizon optimal-control projection (forecast mode 3),
and an unemployment floor that constrains that projection symmetrically with the effective lower bound.
Both are implemented in the forecasting driver `forecast_optcontrol.m`, share the model's three
expectation regimes, and default to *off* (the ELB and the floor are $-\infty$), so the baseline harness
is unchanged.

**Optimal control (the FRB/US / RBA loss-minimising path).** Mode 3 computes the cash-rate path that
minimises a finite-horizon linear-quadratic loss from the current jump-off state, the projection the
Fed's FRB/US exercise and the RBA report as "optimal control". The per-quarter loss penalises the
inflation gap, the activity gap, and the *change* in the cash rate (with an optional level penalty),

$$
L = \sum_{h=1}^{H}\beta^{h-1}\Bigl[\, w_\pi\,(\pi^{gap}_h)^2 + w_y\,(act^{gap}_h)^2
      + w_{\Delta i}\,(\Delta i_h)^2 + w_i\,(i^{gap}_h)^2\,\Bigr],
\tag{13.9}
$$

all terms in annualised percentage points, with discount $\beta=0.99$ and horizon $H=120$ quarters
(long enough that end-of-horizon truncation is negligible on the reported paths). The FRB/US baseline
weights are $w_\pi=w_y=w_{\Delta i}=1$ and $w_i=0$, and — following the RBA/MARTIN convention of the
policy rule itself — the activity target $act^{gap}$ is the **unemployment gap** by default (an
output-gap variant is available). The control variable is $e_h$, the deviation of the policy shock
$\varepsilon^i$ from the estimated Taylor rule; choosing the path $\{e_h\}$ spans every achievable
cash-rate path (any target rate is hit by inverting the rule for $\varepsilon^i$), so optimising over
$\{e\}$ is equivalent to optimising over the instrument path, and the estimated rule is the $e=0$
baseline. Each target is affine in the control,

$$
target_v = base_v + A_v\, e,
\tag{13.10}
$$

so the loss is convex-quadratic in $e$ with a **closed-form interior optimum**

$$
e^\star = -Q^{-1} c, \qquad
Q = \sum_v w_v\, A_v^\top W A_v, \quad
c = \sum_v w_v\, A_v^\top W\, base_v,
\tag{13.11}
$$

where $W=\mathrm{diag}(\beta^{h-1})$ is the discount weighting — no forward-solver iteration is needed.

The multiplier matrices $A_v$ are where the **three-regime toggle** enters, and they make precise what
"expectations regime" means for policy design. Under the backward VAR regime ($CFG.regime=0$), a policy
shock at date $k$ can only move outcomes at $t\ge k$, so $A_v$ is a lower-triangular Toeplitz matrix of
the $\varepsilon^i$ impulse-response multipliers — agents do not pre-respond, and the
commitment-versus-discretion distinction collapses. Under the forward regimes ($CFG.regime=1$ full-MCE,
$CFG.regime=2$ HYBRID, the FRB/US-faithful default), $A_v$ is **dense**: an announced *future* cash-rate
change moves the economy *today* through model-consistent expectations, i.e. forward guidance. Those
columns come from the exact stacked-time (Fair–Taylor / LBJ) solve of the model to a unit *anticipated*
$\varepsilon^i$ at each horizon — the impulse-based counterfactual method, closed-form for a linear
model. In the forward regimes the projection is therefore optimal policy under **commitment** (the
announced path is credible and agents' expectations are consistent with it); a discretionary,
time-consistent variant that re-optimises each period is noted as an extension. Because more expectations
run forward as one moves from VAR to HYBRID to full-MCE, the anticipation channel does more of the work
and the loss reduction available from re-optimising *falls* along that bracket — the forward-guidance
term $\max|\mathrm{triu}(A_{act})|$ is exactly zero under the backward regime and strictly positive
under the forward ones, a diagnostic the driver reports.

**The unemployment floor (mirror of the ELB).** The optimal path can be constrained by two
occasionally-binding inequalities, both of which are *linear in the policy path $e$* and are therefore
stacked into the **same** bound-constrained quadratic program (`quadprog`, with a hand-rolled active-set
fallback) that already delivers $e^\star$. The first is the conventional **effective lower bound** on
the cash rate — a bound on the *instrument*,

$$
A_I\, e \ \ge\ (elb - 4 i_{ss}) - i^{L}_0,
\tag{13.12}
$$

enforced over a near-term window (24 quarters) and always feasible because the policymaker controls the
instrument directly; it binds in *busts* (e.g. an RBA COVID floor near $0.10\%$). The second is a new
**unemployment floor** — a bound on an *outcome*,

$$
A_U\, e \ \ge\ (u_{floor} - u_{ss}) - g^U_0,
\tag{13.13}
$$

which holds projected unemployment at or above a frictional minimum (an AU floor of order $2.0\%$). It
is the exact **mirror of the ELB**: where the ELB binds when the economy is weak and the rule wants to
cut below zero, the u-floor binds in *booms* — the optimal path is held back so that projected
unemployment does not fall below the frictional floor, because on the buffer-stock reading (the
Beveridge block of §5) the excess demand would spill into vacancies rather than into ever-lower
unemployment. The two constraints differ in one operational respect. The ELB bounds the instrument and
is feasible on impact; the u-floor bounds an outcome that policy moves only with a lag, so it is
enforced only over a *medium-term* window ($u_{floor,start}=4$ quarters out, for 20 quarters) — the
near-term quarters are jump-off-determined and cannot be reached by policy within a quarter, and
excluding them keeps the QP feasible (with a graceful infeasible fallback to the unconstrained optimum).
With both bounds off (the default) the QP is inactive and the projection is bit-identical to the
closed-form $e^\star$.

**What state-dependence the mode can and cannot show.** The optimal-control solve is built on the
model's first-order (linearised) multipliers, so within a single run the mapping from the shock to the
unemployment response is linear and cannot itself display the convexity the floor is meant to capture.
That convexity is genuinely occasionally-binding / piecewise, not a smooth curvature in expectations: a
companion OccBin prototype shows that the *same* demand shock produces a different unemployment response
depending on distance from the NAIRU — near full employment the floor binds and excess demand is
absorbed into vacancies, whereas from a slack start the response is linear — which is how the PAC family
delivers asymmetry (the same mechanism as the ZLB). The optimal-control programme imposes that floor as
a hard constraint on the projected path; the prototype rationalises why the floor is the economically
right object rather than a smooth penalty.

### 13.8 Reference models and limitations

The term structure (13.4)–(13.5), the forward UIP present value (13.7) and the blended-anchor lending
rate (13.8) are direct ports of FR-BDF's financial block (Lemoine et al., 2019, §4.8). The deliberate
**AU departure** is the dual persistence of §13.2: detuning the belief rate from the live rule breaks
the FR-BDF belief–live-consistency convention to bound the FX/rate resonance, a trade-off the FR-BDF
single-regime design never has to make. The bounded-MCE family of ECB-(RE)BASE (Adjemian et al., 2024)
motivated the Fix-C re-specification — the normalised UIP cumulant and the monotone belief rate are
that paper's prescription for keeping hybrid/MCE bounded. The **Taylor rule on the unemployment gap**
follows MARTIN, the RBA/Treasury Australian convention; the heavy variable-rate mortgage
pass-through ($\omega_{LH}\approx 0.88$) is the distinctively Australian cash-flow channel that PEER-A
also emphasises. The optimal-control mode 3 of §13.7 ports the FRB/US / FR-BDF optimal-control exercise
(and its impulse-based commitment method) into AU-PAC's regime taxonomy; the joint ELB/unemployment-floor
QP is the AU addition that pairs the buffer-stock Beveridge floor with the conventional lower bound.

Three limitations are disclosed honestly. First, the long-rate repair is partial: the production
10-year yield still moves little (about $+0.019$ %/q per 100bp, and in the right direction) because the
production-belief rate is less persistent than the live rule — the cost of bounding the FX loop.
Second, several of the term-premium legs ($tp_{ss}$, $\beta_{1,tp}$, $\beta_{2,tp}$, $\rho_{ustp}$) are
calibrated or adopted rather than estimated, for want of a clean AU latent-term-premium series; only
the AR(1) persistence $\rho_{tp}$ is AU-identified. Third, the forward-regime FX responses are
shared-coefficient artefacts: the UIP loadings were calibrated for the production VAR, so the HYBRID/MCE
exchange-rate responses are close to the VAR's rather than the larger jump a regime-specific re-tune
would deliver. A fourth, methodological, caveat attaches to §13.7: the optimal-control programme is
first-order, so it delivers the loss-minimising path and the joint constraint set but not the
state-dependent convexity itself, which lives in the occasionally-binding constraints and is verified
only in the OccBin prototype. None of these compromises the headline property that the block is built
to deliver — endogenous, inertial, long-run-neutral stabilisation with a live Australian cash-flow
channel, extensible to explicit optimal-control policy design.

## 14. Government, fiscal rules, and taxes

This chapter sets out the public sector. It is organised around five behavioural objects and one
accounting block: (i) the **fiscal-demand rule** — government consumption $G$ and investment $I^G$ as
level-error-correcting flows anchored to potential; (ii) the **public-capital** accumulator
$\ln K^g$ that feeds non-market capacity; (iii) the route by which a spending expansion is
*supply-side* — the demand-determined non-market own-production loading $\theta_{g,nmk}$; (iv) the
**government deflator** $\pi^g$ as a Baumol wage-cost rule; (v) the **four tax-rate instruments**
(GST, PAYG, CIT, stamp duty) and where they act; and (vi) the **resource-fiscal satellite** and the
**financing block** (the debt-stabilising transfer rule and the stock-flow-consistent sector
balances). Three design facts dominate and recur below: the fiscal rule is *calibrated-structural*
because the Australian data reject the level-EC form behaviourally; a government-spending rise is
*expansionary through own-production*, not through a large demand multiplier; and the financing block
is *largely report-only but no longer inert* — a single live seam runs from the resource windfall and
the budget balances into the sovereign risk premium, on imposed (AU-negligible) elasticities.

Conventions follow the units doctrine of §3: log-levels, gaps, growth rates and shares are
fraction-class (×100 for display as percent); inflation and interest rates ($\pi_*$, $i_*$) are
percent-class (already in pp). All gap and growth variables are zero at steady state.

### 14.1 The fiscal-demand rule

**Role.** Government final consumption and general-government investment are the policy demand
components. We model each as a behavioural flow that error-corrects in levels toward aggregate
potential, in the FR-BDF (Lemoine et al., 2019, eq. 42) / ECB-MC house style — "$G$ a constant share
of potential, error-correcting like every other component." The key honesty point is that this *form*
is, for Australia, **not** an estimated behavioural law: government's share of output trended up over
the sample and the level-EC fails to cointegrate (Engle–Granger ADF $t=0.45$ against a $<-2.9$
threshold; `results_govt_ec.txt`). We therefore keep the FR-BDF form but **calibrate** its
coefficients to two structural jobs — making the spending shock steady-state-neutral, and delivering
mild countercyclical automatic stabilisation.

**Target.** The error-correction anchor is a de-drifted copy of aggregate potential. Writing $\hat g$
for the reporting copy and $\ln Q\!N^{g,\text{tgt}}$ for the level the spending flows correct to,

$$\hat g_t = \ln Q\!N_t, \qquad \ln Q\!N^{g,\text{tgt}}_t = \ln Q\!N^{g,\text{tgt}}_{t-1} + \big(\Delta\ln y^{\star}_t + (g_g - g_y)\big). \tag{14.1}$$

The target tracks potential growth $\Delta\ln y^{\star}$ offset by the government-vs-output drift wedge
$(g_g-g_y)$, which is exactly zero because government demand is imposed to grow on the balanced-growth
path, $g_g = g_y = 0.75$ (= $g_{\lambda N}\,0.40 + g_{pop}\,0.35$, with $g_{\lambda N}$ the
labour-augmenting productivity rate).

**Short-run dynamics.** Government-consumption growth is a persistent flow with a level-EC pull and a
countercyclical gap term:

$$\Delta\ln G_t = g_g + \rho_g(\Delta\ln G_{t-1}-g_g) + b_{0,g}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln G_{t-1}\big) + \phi_g\,\hat y^{au}_t + \varepsilon^g_t. \tag{14.2}$$

The level-EC term $b_{0,g}\,(\text{target}-\ln G_{t-1})$ kills the permanent demand drift an $\varepsilon^g$
impulse would otherwise inject — making the long run steady-state-neutral — and $\phi_g<0$ shaves
spending when the gap is positive (the automatic stabiliser). Government investment is split out as
its own mirror flow, anchored to the same potential target and driving the public-capital PIM, but
with no stabiliser term:

$$\Delta\ln I^G_t = g_g + \rho_{ig}(\Delta\ln I^G_{t-1}-g_g) + b_{ig}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln I^G_{t-1}\big) + \varepsilon^{ig}_t, \qquad \ln I^G_t = \ln I^G_{t-1}+\Delta\ln I^G_t. \tag{14.3}$$

Total government demand $w_g=0.24$ decomposes into a consumption weight $w_{gc}=0.20$ and an
investment weight $w_{gi}=0.04$ (ABS expenditure shares).

The candour of the calibration is worth stating plainly: OLS on the AU sample gives a *negative*
consumption-growth AR ($\rho_g=-0.19$, $t=-2.3$), a level-EC speed indistinguishable from zero
($b_{0,g}=0.0017$, $t=0.1$), and a *wrong-signed, insignificant* gap term ($\phi_g=+0.0056$, $t=1.6$).
None of these is usable as behaviour, so we impose the FR-BDF structure and disclose. This is the
cleanest example of the project's coefficient policy: where OLS rejects the behavioural form, we
calibrate a structural device and say so.

Table 14.1: Fiscal-demand rule — calibration vs OLS

| Coef | Value | OLS (t) | Status | Source |
|---|---|---|---|---|
| $\rho_g$ | 0.85 | $-0.19$ ($-2.3$) | Calibrated (structural) | `results_govt_ec.txt` |
| $\phi_g$ | $-0.10$ | $+0.0056$ (1.6) | Calibrated (small countercyclical, disclosed) | `results_govt_ec.txt` |
| $b_{0,g}$ | 0.05 | $0.0017$ (0.1) | Calibrated (SS-neutrality device; G/Y not cointegrated) | `results_govt_ec.txt` |
| $\rho_{ig}$ | 0.85 | — | Calibrated (mirror of $\rho_g$) | spec |
| $b_{ig}$ | 0.05 | — | Calibrated (mirror of $b_{0,g}$) | spec |
| $w_g,\,w_{gc},\,w_{gi}$ | 0.24 / 0.20 / 0.04 | — | Calibrated (ABS shares) | spec |
| $g_g$ | $=g_y=0.75$ | — | Imposed (balanced growth) | spec |

$N=142$, $R^2=0.054$ for the consumption-growth regression; cointegrating elasticity $\ln G\!\sim\!\ln Y
= 1.106$ (theory $1.0$, near unity but the residual fails to cointegrate).

### 14.2 Public capital and the supply-side spending channel

**Public-capital PIM.** Government investment drives a perpetual-inventory public-capital stock:

$$\Delta\ln K^g_t = (1-\delta_{k,g}-g_y/100)\,\Delta\ln K^g_{t-1} + (\delta_{k,g}+g_y/100)\,(\Delta\ln I^G_t-g_g), \qquad \ln K^g_t = \ln K^g_{t-1}+\Delta\ln K^g_t+g_y, \tag{14.4}$$

with public-services depreciation $\delta_{k,g}=0.01229$ (= CFC/K from the national accounts). The
stock $\ln K^g$ is a trending I(1) reporting leaf: it feeds **only** the non-market capacity, nothing
else reads it.

**Public capital into potential.** Public capital enters non-market (public-services) potential at the
capital *cost* share — output is measured at cost (compensation of employees plus consumption of
fixed capital), so there is no public user-cost first-order condition:

$$\Delta y^{\star,nmk}_t = g_y + \kappa^g_{qk}\,\Delta\ln K^g_{t-1} + (1-\kappa^g_{qk})(\Delta y^{\star}_{t-1}-g_y)+\text{nmk\_trend}_t + \varepsilon^{y,nmk}_t, \tag{14.5}$$

with $\kappa^g_{qk}=0.1079$ (= CFC/(COE+CFC), the cost-share elasticity, imposed as a theory target,
following PEER-B) and $\text{nmk\_trend}$ an AR(1) care-economy trend leaf. This is the channel by which
*permanent* public investment lifts potential.

**The own-production demand route.** A spending expansion is expansionary not through a large Keynesian
demand multiplier but through the own-production of public-services output. After the 2026-06-24
demand-determined non-market rebuild (PEER-A's single demand-determined HUC industry, §4.6),
the government-funded slice of public-services production enters the **non-market demand aggregate**
$\Delta\ln Q^{nmk}_{dem}$ as

$$\text{govt own-production leg} = w_{gc}\,w_{nm,g}\,(\Delta\ln G_t - g_g) + w_{gi}\,n_{ib}\,(\Delta\ln I^G_t - g_g), \tag{14.6}$$

with $n_{ib}=0.013219$ the general-government-investment VA content, while an income-netting identity
$\ln Q\!N^g$ removes the same government-funded production from private (consumption) income, so the
demand loop closes balanced-budget. The consumption leg's own-production loading is the derived share

$$\theta_{g,nmk} = \frac{w_{nm,g}\,w_{gc}}{w^{QN}_{nmk}} = \frac{0.581727\times 0.20}{0.1849} = 0.629234, \tag{14.7}$$

with $w_{nm,g}=0.581727$ the non-market VA content of government spending (from the I-O bridge, under
the hard constraint $w_{nm,g}\,w_g\le w^{QN}_{nmk}$). Two points correct the earlier paper. First,
$\theta_{g,nmk}=0.6292$, **not** the pre-rebuild $0.7551$. Second, it now acts through the **demand
aggregate** route (eq. 14.6), **not** through potential: the demand-determined rebuild dropped the
$\theta_{g,nmk}\!\cdot\!\ln G$ own-production driver from non-market potential (eq. 14.5), and the
residual drag coefficient went $(1-\theta_{g,nmk}-\kappa^g_{qk})\to(1-\kappa^g_{qk})$, preserving the
$g_y$ trend exactly. Identically, $w_{gc}\,w_{nm,g}=w^{QN}_{nmk}\,\theta_{g,nmk}$, so the two framings
agree at the weight. The non-market demand aggregate itself error-corrects back to the supply norm at
speed $\theta^{nmk}_{dem}=0.05$.

### 14.3 The government deflator

The public-services deflator is a cost-plus (Baumol) rule — public-sector wage inflation net of
(essentially zero) public productivity, blended with the inflation anchor:

$$\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\,(\pi^w_{nmk,t}-\text{prod}_{pub}) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t, \qquad p^{Qg,\text{lvl}}_t = p^{Qg,\text{lvl}}_{t-1} + (\pi^g_t-\bar\pi^{au}_t) + \pi^{ss}_{au}. \tag{14.8}$$

with $\rho_{pg}=0$ (no AR), the public-sector wage share $\alpha_{pg}=0.54$ (national-accounts COE
share), and $\text{prod}_{pub}=0$ (imposed; no measured public productivity growth — the Baumol
assumption shared with PEER-B and FR-BDF eq. 92). The wage driver $\pi^w_{nmk}$ is the *public-sector*
wage inflation, not aggregate $\pi^w$ — a correction relative to the old header comment. The rule is
steady-state-invariant.

### 14.4 Tax-rate instruments

The model carries four tax-rate gaps. GST, PAYG and CIT are persistent rate gaps with a *revenue-side*
automatic stabiliser (rates rise in booms); stamp duty is a pure policy lever with no stabiliser:

$$\tau^j_{gap,t} = \rho_{\tau,j}\,\tau^j_{gap,t-1} + \alpha_\tau\,\hat y^{au}_{t-1} + \varepsilon^{\tau,j}_t,\quad j\in\{GST,PAYG,CIT\}; \qquad \tau^{stamp}_{gap,t}=\rho_{\tau,stamp}\,\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t. \tag{14.9}$$

Each instrument acts at one place in the model (all loadings calibrated):

- **GST** $\to$ CPI directly, $\pi_c = \dots + \alpha_{GST}\,\tau^{GST}_{gap}+\dots$ with
  $\alpha_{GST}=0.05$, and into the non-mining VA-price belief proxy via $a_{pQ,GST}=0.05$.
- **PAYG** $\to$ consumption, a drag $-\alpha_{PAYG}\,\Delta\tau^{PAYG}_{gap}$ in the consumption
  trend ($\alpha_{PAYG}=0.10$), plus terms in the household wage/transfer real-income gaps.
- **CIT** $\to$ the non-mining user cost of capital, $uc_k=\dots+\alpha_{CIT}\,\tau^{CIT}_{gap}$
  ($\alpha_{CIT}=0.02$) — so a CIT rate rise is contractionary for investment.
- **Stamp duty** $\to$ the house-price target (capitalisation $-\theta_{stamp}\,\tau^{stamp}_{gap,t-1}$,
  $\theta_{stamp}=2.0$) and housing-turnover lock-in ($-a_{to,stamp}\,\tau^{stamp}_{gap,t-1}$,
  $a_{to,stamp}=1.50$, the AU transaction lock-in). Real ownership-transfer costs ride
  $iotc=x_{riotc}\,\ln I^H$ with $x_{riotc}=0.32$ (the PEER-A $iotc=x_{riotc}\,i^{dw}$ form). The
  stamp-duty signature is documented with the housing block: a +1pp duty gives house price $-1.72\%$
  @Q8, wealth $-0.74\%$, and consumption $-0.41\%$ @Q24.

Table 14.2: Tax-instrument parameters (all calibrated)

| Param | Value | Role |
|---|---|---|
| $\rho_{\tau,GST}$ / $\rho_{\tau,PAYG}$ / $\rho_{\tau,CIT}$ / $\rho_{\tau,stamp}$ | 0.90 / 0.92 / 0.94 / 0.95 | Rate-gap persistence (most durable = stamp) |
| $\alpha_\tau$ | 0.05 | Revenue-side automatic stabiliser (on lagged $\hat y^{au}$) |
| $\alpha_{GST}$ / $\alpha_{PAYG}$ / $\alpha_{CIT}$ | 0.05 / 0.10 / 0.02 | $\to$ CPI / consumption / user-cost |
| $\theta_{stamp}$ / $a_{to,stamp}$ / $x_{riotc}$ | 2.0 / 1.50 / 0.32 | Stamp capitalisation / turnover lock-in / OTC–dwelling-investment ratio |

These instruments and the OTC/stamp-duty additions are all post-2026-06-19 and absent from the old
paper; the four-instrument layer is new first-class material.

### 14.5 The resource-fiscal satellite

The commodity windfall reaches the fiscal block as a revenue flow — company-tax plus royalty revenue
(in pp of GDP), cumulating into a resource-debt tracker:

$$rev^{res}_t = \chi_{CIT}\,pcom^{lvl}_t + \chi_{roy}\,pcom^{lvl}_{t-1}, \qquad gov\_debt^{res}_t = gov\_debt^{res}_{t-1}-rev^{res}_t, \tag{14.10}$$

with $\chi_{CIT}=0.011$ and $\chi_{roy}=0.009$ pp-of-GDP per pp of commodity price. The CIT leg is the
estimated fact that the CIT-rate gap co-moves significantly with the commodity gap
(`results_tot_fiscal_channels.txt` reports the sign as a "significant fiscal fact"; the underlying
elasticity of $+0.24$, $t=3.8$ is [GT?] — not stated numerically in the visible results file);
$\chi_{CIT}$ is calibrated to that fact times the ${\sim}4.5\%$ CIT/GDP share, and the royalty leg
$\chi_{roy}$ is calibrated in the PEER-A form (estimation on ABS 5512 GFS is left for future work).
Three design choices matter. First, the channel is deliberately **not** routed through the CIT *rate*
instrument $\tau^{CIT}_{gap}$ — which feeds the user cost of capital, so a boom would turn
contractionary. Second, as of the 2026-06-25 nominal-overlay migration the flow reads the commodity
price **LEVEL** $pcom^{lvl}$ (not the gap), so a *permanent* terms-of-trade improvement durably lifts
it (sovereign-fund accumulation); for transitory shocks the behaviour is bit-identical to the gap
form. Third — and this is a change from the earlier paper — as of the 2026-07-04 industry-PAC audit
the resource flow $rev^{res}$ is **no longer report-only**: it enters the live government budget
balance $b_G$ (eq. 14.12), so a commodity boom improves $b_G$, lifts net government wealth $w_G$, and
thereby (i) narrows the sovereign risk premium and (ii) loosens the debt-stabilising transfer rule.
Only the cumulative $gov\_debt^{res}$ accumulator stays a reporting-only sovereign-fund satellite.

The windfall is real but **not recycled to discretionary spending** — the government-spending response
to commodities is wrong-signed and insignificant (accumulated-price leg $t=-1.1$, commodity-gap leg
$t=-1.3$; `results_tot_fiscal_channels.txt`) — so it accrues as debt reduction, fiscal honesty without
a discretionary demand impulse. Consistent with the terms-of-trade accounting (§6.6, §12),
households get $\approx 0$, the government gets $\chi$, and the foreign-owned share ($\phi_{fo}=0.70$)
of the mining profit is debited from the current account (the counterparty to $b_G$ is the rest-of-world
balance $b_{ROW}$, since royalties are paid out of the largely foreign-owned mining surplus).

### 14.6 The financing block and debt-stabilising transfer rule

The financing side closes stock-flow-consistently as a system of sector transfers ($\tau_*$), balances
($b_*$) and net-wealth stocks ($w_*$). The load-bearing behavioural element is the **debt-stabilising
transfer rule**: government transfers error-correct toward a net-government-wealth target $w^G_{ss}=-1.6$,
plus an automatic stabiliser,

$$\tau^G_t = (1-\rho_{s1})\,\tau^G_{t-1}+\rho_{s1}\,\tau^G_{ss} - 0.05\,\hat y^{au}_t + \kappa_{debt,fiscal}\,(w_{G,t-1}-w^G_{ss}), \tag{14.11}$$

at speed $\kappa_{debt,fiscal}=0.05$ (debt rising $\to$ lower transfers $\to$ balance recovers; the
$-0.05\,\hat y^{au}$ term is the stabiliser). The government balance closes as

$$b_G = -w_{gc}(\Delta\ln G - g_g) - w_{gi}(\Delta\ln I^G - g_g) + 0.30\,\hat y^{au} - (\tau_G-\tau_G^{ss}) + \tfrac{1}{100}(i_G-(i_{ss}+tp_{ss}))\,w_G^{ss} + \tfrac{1}{100}rev^{res}, \tag{14.12}$$

the wealth stock updates $w_G = 0.98\,w_{G,t-1}+0.02\,w_G^{ss}+b_G$, and the rest-of-world balance is
the residual $b_{ROW}=-(b_F+b_G+b_H+b_N)$. The $\tfrac{1}{100}$ factors on the debt-service and
resource legs are a 2026-07-04 percent-to-fraction units fix (the four $(i_X-ss)\,w^{ss}_X$ service
legs were previously ~100× overweight, which had let the service cost swamp the real/fiscal drivers).

**The financing block is now *mostly* report-only, with one live seam.** The transfer/balance/wealth
system was historically inert — none of $\tau_*/b_*/w_*$ or $b_{ROW}$ fed a live behavioural equation,
and government transfers reach only the report-only household-income identity $yf_H$. That inertness is
now *broken in one place*: net government wealth $w_G$ and the balance $b_G$ drive the **sovereign risk
premium**

$$cp^{gap}_t = \rho_{cp}\,cp^{gap}_{t-1} - \phi_{db}\,(w_{G,t-1}-w^G_{ss}) - \phi_{df}\,b_{G,t-1}, \tag{14.13}$$

which enters the 10-year yield ($i_{10y}=pv_i+tp+cp^{gap}$) and hence the whole term structure. So the
loop from spending / cyclical revenue / the resource windfall through $b_G$, $w_G$, $cp^{gap}$ and
$i_{10y}$ **is live**. The honest qualifier is that its elasticities are *imposed, not estimated, and
AU-negligible*: $\phi_{db}=0.30$ and $\phi_{df}=0.15$ are the ECB-MC values (DE\_CP\_10Y form), and the
direct AU estimation rejects the channel — $\kappa_{sov}=-0.008$ ($t=-0.87$), wrong-signed and
insignificant, with the AU 2-year rate explaining 92\% of the 10-year (Australia is AAA and AGS yields
track global rates, not domestic debt; `results_sovereign_premium.txt`). The premium is therefore
present for structural completeness but economically tiny in AU. The remaining live fiscal-debt
channels one might want — a genuine debt accumulator and an NFA$\to$consumption link — stay data-gated.

Table 14.3: Financing block — calibrated targets and the live-premium loadings

| Param | Value | Role |
|---|---|---|
| $\rho_{s1}$ | 0.1 | Transfer-rule reversion speed |
| $\kappa_{debt,fiscal}$ | 0.05 | Debt-stabilising transfer speed ($\tau^G\!\to\!w^G_{ss}$) |
| $w^F_{ss}$ / $w^G_{ss}$ / $w^N_{ss}$ | $-2.8$ / $-1.6$ / $0.08$ | Sector net-wealth targets |
| $\tau^F_{ss}$ / $\tau^G_{ss}$ / $\tau^N_{ss}$ | 0.026 / 0.16 / 0.00026 | Transfer steady states |
| $\phi_{db}$ / $\phi_{df}$ | 0.30 / 0.15 | Sovereign premium on net-wealth / balance (imposed ECB; AU-negligible) |
| $\rho_{cp}$ | 0.85 | Sovereign-premium smoothing |

**Name-collision fix (cross-ref Appendix H, methodology-evolution).** The symbol $\kappa_{debt}$ was
historically assigned both the housing net-equity weight ($0.3$) and this fiscal transfer-rule speed
($0.05$), with Dynare's last-wins rule silently overriding the fiscal speed to $0.3$. The 2026-06-28
fix renames the fiscal speed $\kappa_{debt,fiscal}=0.05$, restoring the intended value; because the
premium loop's AU elasticities are negligible, the headline IRFs are effectively unchanged across the
fix (the 100bp production-VAR (REGIME=0) monetary trough $\hat y^{au}\,-0.339\%$ @Q7 / $s^{gap}\,-0.624\%$
@Q6 verified essentially unmoved).

### 14.7 Signature dynamics: the government-spending IRF

The block's signature is the response to a 1pp-of-GDP government-spending impulse ($\varepsilon^g$,
production VAR regime). From the current VAR gate (`check_bk_var_report.txt`), the output gap peaks at
$\hat y^{au}\,+0.394\%$ @Q4 and the real exchange rate moves only slightly, $s^{gap}\,-0.193\%$ @Q13,
with CPI essentially flat ($\pi_{au}\,+0.00005$ %/q @Q4). Consumption *falls* modestly on impact and
housing investment ticks up. This is the demand-determined own-production picture: a tax-financed
provision expansion lifts public-services value-added (the supply route of eq. 14.6) while the
balanced-budget income-netting offsets private demand — so the multiplier is modest and the price and
currency responses negligible. A government-spending expansion is supply-side, not a demand boom.

This peak is at a *near horizon* (Q4) and is materially smaller than the old paper's $\ln Q\,+1.49\%$
@Q40. The earlier figure routed the own-production share through *potential* and used the pre-rebuild
$\theta_{g,nmk}=0.7551$; the 2026-06-24 demand-determined non-market rebuild, together with the
TFP$\to$GDP 1:1 supply re-anchoring, brings the response to $\hat y^{au}\,+0.394\%$ @Q4.

Table 14.4: Government-spending impulse (1pp of GDP, production VAR)

| Variable | Response | Horizon | Source |
|---|---|---|---|
| $\hat y^{au}$ (output gap) | $+0.394\%$ | Q4 | `check_bk_var_report.txt` |
| $s^{gap}$ (real AUD) | $-0.193\%$ | Q13 | `check_bk_var_report.txt` |
| $\pi_{au}$ (CPI) | $+0.00005$ %/q | Q4 | `o2_table75_VAR.txt` |
| $\ln Q$ (real GDP) | $+0.39\%$ [GT?] | Q4 | — |
| $\Delta\ln c$ (consumption growth) | falls on impact [GT?] | impact | — |
| $\Delta\ln i^H$ (housing inv. growth) | rises on impact [GT?] | impact | — |

(The three [GT?] rows carried headline figures $\ln Q\,+0.3915\%$, $\Delta\ln c\,-0.0797\%$,
$\Delta\ln i^H\,+0.0554\%$ in the 2026-06-28 manifest; they are consistent with the $\hat y^{au}$ peak
but could not be re-verified against the current gate artifacts, so a numeric re-pin is a follow-up.)

### 14.8 Limitations and reference-model contrast

The block keeps the FR-BDF/ECB-MC fiscal-rule *form* but, candidly, calibrates its coefficients
because the AU data reject the level-EC behaviourally; AU adds the explicit consumption/investment
split ($w_{gc}$/$w_{gi}$) and a public-capital PIM not separately modelled in single-sector FR-BDF.
The non-market provision is demand-determined, PEER-A-style (a single demand-determined HUC industry
with cost-plus public ULC), as are the OTC and stamp-duty capitalisation/turnover templates. PEER-A
differs in carrying an explicit *live* government financing/debt block; AU-PAC's financing block is
mostly report-only, with the single live seam running from the budget balances and the resource
windfall into the sovereign premium on imposed (AU-negligible) elasticities, and the genuine debt
accumulator and NFA$\to$consumption links left data-gated. On the deflator, AU follows PEER-B's Baumol
form ($\text{prod}_{pub}=0$) and the cost-share elasticity $\kappa^g_{qk}$. The main honest caveats
are three: the royalty elasticity $\chi_{roy}$ is calibrated pending an ABS 5512 GFS estimation; the
CIT-windfall elasticity underlying $\chi_{CIT}$ is a "significant fiscal fact" whose exact magnitude
is not re-sourced here; and the sovereign-premium loop, though live, rests on imposed ECB elasticities
that the AU data do not support (kept for structural completeness, economically trivial for Australia).

## 15. Financial markets: term premium, WACC, and the accelerator

### 15.1 Role in the model

This chapter is the **price-of-finance chain** — the block that converts the RBA cash rate
$i^{au}$ into the cost of capital faced by firms and households, and that supplies the credit-cycle
amplification around it. It has four sub-blocks, each of which feeds a behavioural equation
documented elsewhere:

1. **The term structure.** A 10-year government yield $i^{10Y}$ is built as the present value of
   expected short rates plus a term premium $tp$. $i^{10Y}$ is the long-duration anchor for *every*
   other rate in the model — corporate, mortgage, deposit, and sectoral asset returns.
2. **The WACC decomposition.** Three funding sources (equity, A-rated bank loans, BBB bonds), each a
   blend of cash $i^{au}$ and long $i^{10Y}$ plus a spread, value-weighted into a weighted-average
   cost of capital $wacc$, then deflated to a real Jorgenson user cost $uc^k$. This is the principal
   monetary $\to$ business-investment transmission price (the user cost feeds the desired-capital FOC
   of §8).
3. **The NFC financial accelerator, re-specified as a *leverage* accelerator.** The corporate spreads
   no longer load on the (acyclical, wrong-signed) AU output gap; they load on a business-credit
   leverage gap that itself rises with the cycle. An expansion raises leverage, leverage widens
   spreads, spreads raise the WACC, and the WACC damps investment with a lag.
4. **The household debt-service ratio (DSR), endogenised**, with a matching asset-side deposit-income
   offset. The cash rate moves household debt service through the variable-rate mortgage; a symmetric
   deposit-income leg nets the borrower drain. Both feed the consumption growth target.

Three project-policy headlines define the block. First, the term structure runs the **Fix-C** design:
the belief present value $pv_i$ that anchors the long rate is a *monotone* AR(1) at persistence
$a_{1,i}=0.85$, and the UIP forward object $pv_{i,uip}$ is written in *normalised* discounted-average
form. This retired an earlier "detune" ($\lambda_{i,belief}=0.1$, kept defined only for compatibility)
and a second-lag ($a_{2,i}>0$) belief-rate law whose AR(2) reversal collapsed the long rate; §15.2
sets out the fix. Second, the NFC accelerator was **re-keyed off leverage** after AU corporate spreads
were found acyclical (indeed wrong-signed) on the output gap. Third, the household DSR was **made
endogenous** to the mortgage rate — closing the variable-rate cash-flow channel that AU monetary
policy runs through and that earlier drafts left structurally dead. We follow FR-BDF (Lemoine et al.
2019, eqs 95–100) for the term-structure/WACC architecture and the wp1044 update (Dubois et al. 2026,
§3.5.3, §3.7.3) for the leverage accelerator and household-credit block, implementing both on AU data.

Throughout, interest-rate and premium variables are **percent class** (×1, already in %/q); gaps and
the leverage/DSR objects are reported in percentage *points* (pp). All gap and premium variables are
zero at steady state; rates sit at their anchors.

### 15.2 The term structure and the term premium

**Long-rate core.** The 10-year yield is the expectations-hypothesis present value of expected future
short rates plus a term premium and a sovereign premium:

$$pv_{i,t} = (1-\kappa_{10})\,i^{au}_t + \kappa_{10}\,\mathrm{E}_t[pv_{i,t+1}] \tag{15.1}$$

$$i^{10Y}_t = pv_{i,t} + tp_t + cp^{gap}_t + \varepsilon^{10Y}_t \tag{15.2}$$

with the duration parameter $\kappa_{10}=0.97$ (calibrated, effective duration $\approx 10$ years). In
the production VAR regime (REGIME=0, the backward-looking default used for the headline IRFs) $pv_i$ is
the frozen belief-companion literal — the backward-VAR present value of the policy-rate path; in the
HYBRID (REGIME=2) and full-MCE (REGIME=1) regimes it is the forward recursion (15.1).
The sovereign/country premium $cp^{gap}$ (steady state zero, set in the fiscal block) is a *live*
addition relative to earlier drafts of this block, which omitted it.

**Fix-C: the belief rate and the UIP forward object.** The present value in (15.1) is only as
well-behaved as the *belief* path of the policy rate that feeds the backward regime. That belief rate
is a monotone AR(1),

$$b^{i}_{gap,t} = a_{1,i}\,b^{i}_{gap,t-1} + \alpha_{i}^{belief}\,b^{\pi}_{gap,t-1} - \beta_u^{belief}\,b^{u}_{gap,t} + \varepsilon^{i}_t, \qquad a_{1,i}=0.85 \tag{15.3}$$

with the second lag switched off ($a_{2,i}=0$, so the retained $b^{i}_{gap,lag}$ term is inert). An
earlier AR(2) specification put a reversal in the belief path, which — compounded through the present
value — collapsed the 10-year yield; Fix-C replaced it with the single, monotone $a_{1,i}=0.85$ decay.
The companion belief rate here responds to the **unemployment** gap contemporaneously (the triangular
$A_0$ of the ESAT belief-VAR) with $\beta_u^{belief}$, consistent with the Taylor-on-unemployment rule
of §12. In parallel, the forward UIP object used by the FX block is written in normalised form,

$$pv_{i,uip,t} = (1-\beta_{uip})\,\big[(i^{au}_t-\bar\imath)-(i^{us}_t-\bar\imath^{us})\big] + \beta_{uip}\,\mathrm{E}_t[pv_{i,uip,t+1}], \tag{15.4}$$

so that the $(1-\beta_{uip})$ prefactor makes $pv_{i,uip}$ a discounted-*average* rate differential
rather than an unscaled sum. The old $\lambda_{i,belief}=0.1$ detune and the claim that "$pv_{i,uip}$
collapsed" are retired: the parameter is kept defined only for backward compatibility and enters no
live equation.

**Term premium.** The premium mean-reverts to its steady state but now carries two additional legs — a
domestic cyclical leg and a US spillover:

$$tp_t = \rho_{tp}\,tp_{t-1} + (1-\rho_{tp})\,tp_{SS} + \beta_1^{tp}\,\hat y^{au}_{t-1} + \beta_2^{tp}\,ustp^{gap}_t + \varepsilon^{tp}_t \tag{15.5}$$

$$ustp^{gap}_t = \rho_{ustp}\,ustp^{gap}_{t-1} + \varepsilon^{ustp}_t \tag{15.6}$$

The premium persistence $\rho_{tp}=0.8807$ is **AU OLS** on the yield-curve proxy
$tp_t = i^{10Y}_t/4 - i^{au}_t$ (re-confirmed at $\hat\rho_{tp}=0.8662$, t = 20.6, $R^2=0.767$,
N = 131, 1993Q1–2025Q4; the calibrated 0.8807 was left unchanged), replacing the earlier near-unit-root
value of 0.98. The implied sample-mean spread is 0.177 %/q, but $tp_{SS}$ is left **calibrated at
0.30 %/q**: the term premium is latent relative to the observable yield-curve spread, and the sample
mean is recorded for a future steady-state recalibration rather than imposed. Both new legs vanish at
steady state, so $tp_{SS}$ — and the steady-state long rate
$i^{10Y}_{SS} = i_{SS} + tp_{SS} = 1.0491 + 0.30 = 1.349\%$ quarterly ($\approx 5.4\%$ annual) — are
preserved.

The two new legs are **calibrated/adopted**, not estimated: the cyclical loading $\beta_1^{tp}=1.0$ is
a D1 prior (the result file shipped 0.00; the leg was activated as a sign-checked follow-up), and the
US$\to$AU pass-through $\beta_2^{tp}=0.30$ with $\rho_{ustp}=0.90$ is adopted from the ACM 10-year
term-premium literature because there is no clean AU latent-TP series and FRED's ACMTP10 was
unreachable at estimation. We disclose these as calibration choices; a regression of $\Delta i^{10Y,AU}$
on $\Delta i^{10Y,US}$, and a direct estimate of $\rho_{ustp}$, are left for a future data refresh.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $a_{1,i}$ (belief-rate AR) | 0.85 | — | — | calibrated (Fix-C monotone; $a_{2,i}=0$) | spec |
| $\rho_{tp}$ | 0.8807 | 20.6 | 131 | estimated ($R^2=0.767$; re-confirm 0.8662) | `results_term_premium.txt` |
| $tp_{SS}$ | 0.30 %/q | — | — | calibrated (sample-mean 0.177 recorded) | `results_term_premium.txt` |
| $\beta_1^{tp}$ | 1.0 | — | — | calibrated (D1 prior; shipped 0.00, then activated) | spec |
| $\beta_2^{tp}$ | 0.30 | — | — | adopted (US$\to$AU TP pass-through) | `results_term_premium.txt` |
| $\rho_{ustp}$ | 0.90 | — | — | calibrated (ACM 10Y TP $\approx 0.85$–0.95) | `results_term_premium.txt` |
| $\kappa_{10}$ | 0.97 | — | — | calibrated (~10yr duration) | spec |

Table 15.1: Term-structure parameters.

### 15.3 The WACC decomposition and the real user cost

The cost of capital entering the business-investment FOC decomposes into three funding sources. The
AU-specific feature is that each leg is a **cash/long blend**, not the pure-long anchor of FR-BDF
(eq 98–100): Australian corporate funding is substantially variable-rate, so each anchor carries an
$\omega_j$ share of the cash rate alongside its long-rate share, plus a spread:

$$i^{j}_t = \omega_j\,i^{au}_t + (1-\omega_j)\,i^{10Y}_t + s^{j}_t, \qquad j\in\{COE,\,LB,\,BBB\} \tag{15.7}$$

$$wacc_t = w^{COE}\,i^{COE}_t + w^{LB}\,i^{LB,firms}_t + w^{BBB}\,i^{BBB}_t \tag{15.8}$$

The funding weights $w^{COE}=0.50$, $w^{LB}=0.30$, $w^{BBB}=0.20$ are FR-BDF eq-100 weights, retained
**calibrated** because AU corporate-finance-mix data are sparse pre-2000 (they match ABS 5232
corporate-funding share ranges). The cash-rate share of the bank-loan anchor is $\omega_{lb}=0.5188$,
carried in the live model. It is anchored on the RBA F5 large-business variable-rate anchor regression
$i^{LB,firms} = a_1 i^{LB,firms}_{-1} + a_2 i^{au} + a_3 i^{10Y}$ ($\hat a_2=0.2297$, $\hat a_3=0.2588$,
$R^2=0.98$, N = 106; `results_corp_rate_anchor.txt`), which implies a **regression cash share** of
$a_2/(a_2+a_3)=0.4702$. We use a slightly higher $\omega_{lb}=0.5188$ (a modest upward adjustment on
the regression point estimate, consistent with the variable-rate share of the AU large-business loan
book at the upper end of the F5 sample), and disclose that the live value exceeds the
regression-implied 0.4702; it is best read as **estimated-then-adjusted** rather than a raw point
estimate. The equity and BBB shares ($\omega_{coe}=0.15$, $\omega_{bbb}=0.10$) are calibrated
long-duration. The two
corporate-spread persistences are AU OLS from RBA F3 matched-maturity corporate-minus-government yields:
$\rho_{LB}=0.7997$ (t = 11.4, $R^2=0.63$, N = 79) and $\rho_{BBB}=0.7611$ (t = 10.2, $R^2=0.58$, N = 79);
the equity-spread persistence $\rho_{COE}=0.92$ is calibrated (no traded AU equity-risk-premium series),
and $s^{COE}$ is a pure AR(1).

| Component | $w_j$ | $\omega_j$ (cash share) | $s^j_{SS}$ | $\rho_j$ | Status of $\rho_j$ |
|---|---|---|---|---|---|
| Cost of equity ($i^{COE}$) | 0.50 | 0.15 | 0.80 %/q | 0.92 | calibrated |
| Bank lending ($i^{LB,firms}$) | 0.30 | 0.5188 | 0.25 %/q | 0.7997 | estimated (t = 11.4) |
| BBB bonds ($i^{BBB}$) | 0.20 | 0.10 | 0.05 %/q | 0.7611 | estimated (t = 10.2) |
| **WACC** | 1.00 | — | — | — | — |

Table 15.2: WACC composition (weights FR-BDF-imported; the two spread persistences AU-estimated;
`results_corp_rate_anchor.txt`, `results_nfc_accelerator.txt`). The bank-loan cash share
$\omega_{lb}=0.5188$ is the live value, a modest upward adjustment on the RBA F5 regression-implied
$a_2/(a_2+a_3)=0.4702$ (see text); $\omega_{coe}=0.15$, $\omega_{bbb}=0.10$ are calibrated
long-duration.

**The real user cost.** The WACC is Fisher-deflated and Jorgenson-adjusted into a real cost of capital
in %/q:

$$uc^k_t = (wacc_t - \bar\pi^{au}_t) + 100\,\delta_K - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t}, \qquad uc^{k}_{gap,t}=uc^k_t - uc^k_{SS} \tag{15.9}$$

with depreciation $\delta_K=0.0134$ (fraction/q; the $100\,\delta_K$ converts it to the percent class),
a corporate-tax wedge $\alpha_{CIT}\,\tau^{CIT}_{gap}$ ($\alpha_{CIT}=0.02$), and the anchor
$\bar\pi^{au}$ the trend CPI inflation. The relative-price term $-(\pi^{IB}-\pi^{Q,dom})$ uses the
**ex-mining** value-added deflator $\pi^{Q,dom}$, not the aggregate $\pi^Q$, so a terms-of-trade
windfall (which lifts the aggregate deflator through mining export prices) does not spuriously spike
the user cost. The stationary gap $uc^k_{gap}$ is what enters the desired capital stock, via the
business-investment auxiliary $\widehat{rKB}$ of §8 — making the WACC chain the load-bearing monetary
$\to$ business-investment price.

### 15.4 The NFC financial accelerator: a leverage, not output-gap, accelerator

**The economic problem.** Earlier drafts let the corporate spreads respond to the **domestic output
gap** via a $\kappa_{spread}<0$ accelerator. On AU data that channel is the *wrong sign* and
insignificant: a contemporaneous regression of either spread on the output gap delivers
$\kappa_{spread}\approx +0.07$ (t $\approx 1.7$ for the A-rated spread, t $\approx 0.9$ for BBB), with
$\mathrm{corr}(s^{BBB},\hat y)\approx +0.10$. AU corporate spreads are simply not driven by the domestic
cycle. The output-gap accelerator was therefore deprecated — the calibrated $\kappa_{spread,LB}=-0.05$
and $\kappa_{spread,BBB}=-0.03$ remain inert in the parameter file but enter no equation. This wrong-
signed finding is the load-bearing justification for the re-specification, and it should be read as a
genuine AU result rather than a modelling convenience.

**The re-specification.** The accelerator is re-keyed onto the **business-credit leverage gap**. A
latent leverage gap (RBA D2 business-credit-to-output, HP-detrended) is a cyclical AR(1):

$$lev^{nfc}_{gap,t} = \rho_{lev}\,lev^{nfc}_{gap,t-1} + \alpha_{lev,y}\,\hat y^{au}_{t-1} + \varepsilon^{lev}_t \tag{15.10}$$

and the two spreads load **positively** on the lagged leverage gap (the equity spread stays a pure
AR(1)):

$$s^{LB,firms}_t = (1-\rho_{LB})\,s^{LB}_{SS} + \rho_{LB}\,s^{LB,firms}_{t-1} + \kappa^{LB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{LB}_t \tag{15.11}$$

$$s^{BBB}_t = (1-\rho_{BBB})\,s^{BBB}_{SS} + \rho_{BBB}\,s^{BBB}_{t-1} + \kappa^{BBB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{BBB}_t \tag{15.12}$$

All four loadings are **right-signed and significant**, so the accelerator now closes with the correct
economics: an expansion raises leverage ($\alpha_{lev,y}>0$), higher leverage widens spreads
($\kappa_{lev}>0$), the wider spreads raise the WACC, and the WACC damps business investment with a
one-quarter lag. This is the FR-BDF eq-50 / wp1044 §3.7.3 mechanism, implemented on the variable AU
spreads actually price — leverage, not the acyclical domestic gap.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\rho_{lev}$ | 0.9340 | 30.8 | 105 | estimated ($R^2=0.91$) | `results_nfc_leverage.txt` |
| $\alpha_{lev,y}$ | 0.4971 | 2.8 | 105 | estimated | `results_nfc_leverage.txt` |
| $\kappa^{LB}_{lev}$ | 0.0115 | 3.2 | 57 | estimated ($R^2=0.70$) | `results_nfc_leverage.txt` |
| $\kappa^{BBB}_{lev}$ | 0.0191 | 3.0 | 57 | estimated ($R^2=0.63$) | `results_nfc_leverage.txt` |
| $\kappa_{spread,LB}/\kappa_{spread,BBB}$ | −0.05 / −0.03 | (+0.07, t$\approx$1.7/0.9) | — | deprecated-inert (wrong-signed) | `results_nfc_accelerator.txt` |

Table 15.3: NFC leverage-accelerator estimates. The deprecated output-gap loadings are shown to
document the wrong-signed finding that motivated the re-specification. (The re-run in
`results_nfc_leverage.txt` reports $\hat\rho_{lev}=0.925$, $\hat\alpha_{lev,y}=0.643$; the live values
0.9340 / 0.4971 above are those carried in the model.)

### 15.5 The endogenous household debt-service ratio and deposit-income offset

**The DSR.** The household debt-service-ratio gap — previously a pure exogenous AR(1), which left the
most AU-specific monetary channel (variable-rate debt service) structurally dead — is now driven by
the mortgage rate, with a long-run cash-flow slope and a live endogenous-leverage level term:

$$DSR^{gap}_t = \rho_{DSR}\,DSR^{gap}_{t-1} + (1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t - i^{LH}_{SS}) + \kappa_{dsr,d2y}\,d2y^{gap}_t + \varepsilon^{DSR}_t \tag{15.13}$$

where $i^{LH}_{SS}=i_{SS}+(1-\omega_{lh})\,tp_{SS}+spread_{lh}$ is the mortgage-rate anchor (the
blended cash/long form of §11, with $\omega_{lh}=0.8829$, so AU mortgages reprice mostly off cash).
It is estimated as the ECB-sanctioned *cash-flow* shape (not an Euler term, so the consumption D1
present-value demotion logic does not apply), with $\rho_{DSR}=0.2897$ (t = 3.8, $R^2=0.84$, N = 128)
and a long-run slope $d2y_{ss}=5.91$ pp per %/q (slope coefficient $\gamma=4.20$, t = 8.5). The old
$\rho_{DSR}=0.86$ "persistence" was in fact the *mortgage rate's* persistence, absorbed once the rate
regressor enters. The implied annual debt-to-income is **1.48** — exactly the raw-series mean and
inside the RBA E2 1.4–1.9 range — so the slope reproduces the RBA cash-flow arithmetic (a sustained
100bp annual rise lifts debt service by 1.48pp of income). The endogenous-leverage level term
$\kappa_{dsr,d2y}\,d2y^{gap}$ ($\kappa_{dsr,d2y}=0.05$, calibrated, unidentified) ties debt service to
the debt *stock* built in the housing-leverage block, and is a live addition absent from earlier
drafts.

**The deposit-income offset.** A symmetric **asset-side** cash-flow leg — entirely new — nets the
borrower DSR drain. Higher deposit rates raise savers' interest income:

$$dep^{inc}_{gap,t} = \rho_{dep,inc}\,dep^{inc}_{gap,t-1} + (1-\rho_{dep,inc})\,dep2y_{ss}\,(i^{dep}_t - i^{dep}_{SS}) + \varepsilon^{dep}_t \tag{15.14}$$

with $dep2y_{ss}=3.1939$ (4× the last-decade deposit-to-income ratio of 0.80, from ABS 5232/5206; the
deposit offset is $\approx 44\%$ of the debt slope) and the deposit-income *gap* persistence
$\rho_{dep,inc}=0.2897$ (mirror of $\rho_{DSR}$; note this is `rho_dep_inc` in the code, and is
*distinct* from the deposit-*rate* repricing smoothing $\rho_{dep}=0.80$ that governs how the deposit
rate $i^{dep}$ itself tracks the cash rate).
Households are net interest *payers* on average — the net interest position averages −\$1.1bn/q — so the
deposit leg is a genuine offset, not a wash.

**Where they enter.** Both gaps enter the LIVE short-run consumption PAC ($\Delta\ln c^{level}$)
additively in $\Delta$ form (moved from the reporting-only trend target on 2026-07-03, deep-review M1 —
the channel now contributes to every IRF):

$$\Delta\ln c^{level}_t \ \supset\ \alpha_{DSR}\,\frac{DSR^{gap}_t - DSR^{gap}_{t-1}}{100} + \alpha_{dep}\,\frac{dep^{inc}_{gap,t} - dep^{inc}_{gap,t-1}}{100} \tag{15.15}$$

The $/100$ is the explicit percent$\to$fraction class seam (the consumption target is fraction-class
while the DSR gap is pp-class). The consumption loading $\alpha_{DSR}=-0.1006$ is **the weak leg**: it
is estimated right-signed but insignificant (t = −0.38, N = 122; written back verbatim with its
explicit class seam). The matching saver loading $\alpha_{dep}=0.05$ is calibrated positive (savers'
MPC below borrowers'). We are candid here: the DSR *mechanics* — the RBA cash-flow arithmetic, the
$d2y_{ss}$ slope, the mortgage-rate transmission — are honest and scenario-usable, but the
DSR$\to$consumption *margin itself* is weakly identified, and sharpening it (e.g. on payment-level
microdata moments) remains the open half of this block.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\rho_{DSR}$ | 0.2897 | 3.8 | 128 | estimated ($R^2=0.84$) | `results_dsr_endogenous.txt` |
| $d2y_{ss}$ | 5.9098 | ($\gamma$ t = 8.5) | 128 | estimated (D/Y = 1.48) | `results_dsr_endogenous.txt` |
| $\kappa_{dsr,d2y}$ | 0.05 | — | — | calibrated (unidentified) | spec |
| $\alpha_{DSR}$ | −0.1006 | −0.38 | 122 | estimated-insignificant (weak credit channel) | `results_dsr_endogenous.txt` |
| $dep2y_{ss}$ | 3.1939 | — | 123 | estimated (ABS 5232/5206) | `results_deposit_to_income.txt` |
| $\rho_{dep,inc}$ | 0.2897 | — | — | calibrated (mirror of $\rho_{DSR}$) | spec |
| $\alpha_{dep}$ | 0.05 | — | — | calibrated (saver MPC < borrower) | spec |

Table 15.4: Household DSR / deposit-income parameters. $\rho_{dep,inc}$ is the deposit-income *gap*
persistence (`rho_dep_inc` in the code); it is distinct from the deposit-*rate* repricing smoothing
$\rho_{dep}=0.80$, which governs how $i^{dep}$ tracks the cash rate and is not shown here.

### 15.6 Macroprudential reporting trio

The block also carries a small set of **report-only** macroprudential indicators — a bank-leverage
ratio $BLR$, and aggregate macroprudential-instrument and -utilisation indices $MAPI$/$MAPU$. These
track the FR-BDF/wp1044 macroprudential reporting variables and are useful for scenario narration, but
they feed no live behavioural equation: switching them on or off is bit-identical to the headline IRFs.
They are documented here for completeness and quoted, where relevant, only as accounting series.

### 15.7 Signature dynamics: the term-premium shock

The block's signature impulse is a **100bp term-premium shock** ($\varepsilon^{tp}$, scale 5.00 =
5 × the 0.05 %/q calibrated shock s.d., production VAR). It raises the long rate one-for-one on impact
and transmits a contractionary financial impulse without any movement in the cash rate — the cleanest
read on the cost-of-capital channel:

| Variable | Peak | Quarter |
|---|---|---|
| 10-year yield $i^{10Y}$ | +0.250% | Q1 (one-for-one) |
| Real GDP $\ln Q$ | −0.322% | Q9 |
| Output gap $\hat y^{au}$ | −0.254% | Q7 |
| Business-investment growth $\Delta\ln i^B$ | −0.672% | Q5 |
| Exchange rate $s^{gap}$ | −1.55% (AUD appreciates) | Q6 |
| CPI $\pi_{au}$ | −0.0654 %/q | Q3 |

Table 15.5: 100bp term-premium shock ($\varepsilon^{tp}$, scale 5.00 = 5 × the 0.05 %/q calibrated
s.d.), production VAR (REGIME=0). Peaks re-pinned from the current-vintage IRF pack
(`paper_irf_peaks.txt`, 2026-07-05); $\varepsilon^{tp}$ is not in the VAR gate battery of
`check_bk_var_report.txt` (which covers only the demand/commodity/foreign shocks), so this pack is the
authoritative source. CPI is percent-class (%/q, not $\times 4$-annualised).

The chain is exactly the one the WACC decomposition wires up: a higher long rate lifts every blended
funding cost, raises the WACC and the real user cost, and damps business investment, which feeds
through to output and the gap; the higher long rate also appreciates the AUD via the UIP block of §11.
The accelerator amplifies the path mildly — the cyclical downturn lowers leverage and partly *narrows*
spreads, a stabilising feedback — while the DSR/deposit legs add a small, weakly identified
consumption drag.

For the **monetary** transmission this block prices, see the headline 100bp tightening of §13. Under a
100bp cash-rate shock, the current production-VAR gate (REGIME=0, `check_bk_var_report.txt`) puts the
output-gap trough at $\hat y^{au}$ **−0.339% @Q7** and $s^{gap}$ **−0.624% @Q6**, with real GDP $\ln Q$
at **−0.367% @Q8** (from the matching `paper_irf_peaks.txt` pack). The long yield itself barely moves — it peaks at only $+0.019\%$ @Q2 and turns very
slightly negative later (about $-0.015$ @Q15, and only $-0.002$ by Q40, under the 100bp cash shock),
because a transitory cash shock leaves the
10-year almost unchanged under the expectations hypothesis. But the *blended* funding anchors — heavily
cash-weighted on the variable-rate AU funding mix — move the WACC, the user cost, and the mortgage rate
enough to deliver business-investment growth **−0.261% @Q4** and housing-investment growth
**−0.229% @Q4** (peaks from `paper_irf_peaks.txt`, 2026-07-05). Transmission deepens under the forward
financial regimes: the gap trough is **−0.386% @Q7** under the default HYBRID (REGIME=2, `check_bk_report_regime2.txt`) and
**−0.378% @Q6** under full-MCE (REGIME=1, `check_bk_report_regime1.txt`), against the VAR's **−0.339% @Q7** — the ordering driven by
the forward financial jumpers ($pv_i$, $pv_{i,uip}$) that live in this block and the FX block.

> **Units caution.** $DSR^{gap}$, $d2y^{gap}$, and the leverage gap $lev^{nfc}_{gap}$ are pp-class
> accounting/state variables; under large shock sizes they are not reported in ×100 percent terms and
> should not be quoted as percentages without rechecking the scale. The housing-leverage peaks at
> policy/1σ sizes (e.g. leverage $d2y^{gap}$ −0.181% @Q9 under the 100bp tightening) are reported
> in the housing chapter (§7).


`\clearpage`{=latex}

------

**Part VII — System properties**

------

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

## 17. Model properties: impulse responses

The preceding block chapters each closed with a *signature* response — the one impulse that
identifies a block's role. This chapter assembles those signatures into the systematic properties of
the assembled model. Every number quoted here is re-pinned from a fresh compile of the production
model on Dynare 7.0-arm64 / MATLAB R2026a, and the unit discipline is the two-class doctrine of §3:
real quantities, gaps, growth rates and log-levels are fraction-class (reported as percent, ×100);
inflation and interest rates are percent-class (reported in percent/quarter, ×1). Every impulse states
its shock size, because the magnitudes are linear in it.

The chapter proceeds from the headline outward. §17.1 fixes the solution apparatus, the three
expectation regimes, and long-run neutrality. §17.2 is the headline — the 100bp monetary tightening,
across the VAR / MCE / HYBRID regimes — and §17.3 takes the rest of the conditional responses
(commodity, foreign demand, government spending, cost-push, term premium) in turn. §17.4 turns to the
permanent shocks — the population / NAIRU / hours / TFP supply-side coherence and the permanent
exchange-rate pass-through — and §17.5 reports the unconditional second moments. §17.6 documents the
labour-market vacancy/Beveridge block and the state-dependence the linearised solution cannot show —
the OccBin unemployment floor and the optimal-control policy engine that enforces it. §17.7 evaluates
the operational forecast mode pseudo-out-of-sample against naive benchmarks, and §17.8 summarises.

### 17.1 Solution apparatus, the three regimes, and neutrality

AU-PAC is a pure gap/deviation system: every endogenous variable is either a stationary deviation
that is zero at steady state, or a trending $I(1)$ level whose detrended companion is zero at steady
state. The steady-state model is analytic and mostly zero — gaps at $0$, nominal anchors at their
pins, growth-rate variables at their balanced-growth drifts — with $\max|\text{static residual at }
\mathrm{dr.ys}| = 4.441\times 10^{-16}$, so there is no numerical SS solve to converge. The model
carries **405 endogenous variables** (358 declared + 47 Dynare auxiliaries), **92 exogenous shocks**
and **668 parameters**. These dimensions supersede the old paper's 373 / 80 / 553 and the interim
389 / 90 / 632 re-pin; the growth since the interim pin is the commodity-trend, FX-belief-state,
labour-share-anchor and vacancy/Beveridge additions documented below and in the block chapters. (The
2026-06-28 `kappa_debt` name collision — the fiscal transfer-rule speed and the housing net-equity
weight had shared a symbol — is resolved by a clean rename: $\kappa_{debt,fiscal}=0.05$ is the fiscal
transfer-rule speed, $\kappa_{debt}=0.3$ the housing net-equity weight; the fiscal block is
report-only, so all headline IRFs are bit-identical to before the rename.)

The same `au_pac.mod` is solved under three expectation regimes, selected by a compile-time switch:

- **VAR (REGIME=0, production).** Purely backward — every present-value object is a frozen companion-VAR
  expansion, no forward jumpers. Stability is the bounded-transition condition $\max|\mathrm{eig}(T)|=1.0$
  (unit roots for the $I(1)$ levels, no explosive mode); responses are propagated from the linearised
  backward transition $T=-J_0^{-1}J_{-1}$ rather than a Blanchard–Kahn decision rule. This is the
  paper's documented end-state, the ECB-BASE-recognisable default.
- **HYBRID (REGIME=2, default gate).** Only the three financial-market present values — the
  term-structure $pv_i$, the UIP jumper $pv_{i,uip}$, and the mortgage-rate $pv_{r,lh,gap}$ — are
  forward; the real-side spending blocks and all five PAC adjustment terms stay backward. Blanchard–Kahn
  determinate with $n_{\exp}=n_{\mathrm{fwd}}=3$, $\max|\mathrm{eig}|=1.0875$.
- **full-MCE (REGIME=1).** Every present-value object forward. Determinate with
  $n_{\exp}=n_{\mathrm{fwd}}=11$, $\max|\mathrm{eig}|=2.058$.

All three gates **PASS** under the current calibration (`check_bk_var` for the VAR, `check_bk` for the
two forward regimes). The early diagnosis — that full MCE was *intrinsically catastrophic* on a
trending-`dl` core — is retired: after the two ECB-(RE)BASE-diagnosed fixes documented in the
expectations chapter (demoting the explicit real-rate Euler channel, and normalising the forward-UIP
cumulant), full MCE is bounded, determinate, and gate-passing. Model-consistent expectations survive
in the paper as a *family* of usable configurations, with the VAR shipping as production and the two
forward regimes available for scenario and robustness work.

**Long-run neutrality** is a structural property, not an estimate. Hysteresis is switched off
($\lambda_{hyst}=0$, imposed), and the FX-bearing price-level accumulators are random walks off the
gap manifold whose only monetary-shock contribution is the cumulated stationary RER gap — which, since
$s^{gap}$ is a mean-reverting AR ($\rho_s=0.775$), nets to zero. So under a monetary shock every gap,
growth rate and nominal level reverts to its pre-shock value; permanence enters only through the
orthogonal permanent innovations of §17.4. The growth-neutrality of the five PAC blocks
($b_0+\sum\mathrm{AR}+\omega+\mathrm{GN}=1$) means a permanent change in trend growth passes through
one-for-one, which is what makes the permanent supply shocks of §17.4 reach output 1:1.

### 17.2 Monetary policy transmission (the headline)

Following the wp736 §6.2 protocol, we assess a 100 basis-point annualised cash-rate tightening, which
under the percent-class shock-std doctrine is a $0.25$ quarterly-percentage-point impulse, scaled by
$0.25/\sigma_{\varepsilon^i}\approx 2.26$ (the Taylor-rule residual std is
$\sigma_{\varepsilon^i}=0.1105$). The production response is a **moderate** contraction:

$$
\hat y^{au}\ \mathbf{-0.339\%\ @Q7},\qquad
\ln Q\ \mathbf{-0.367\%\ @Q8},\qquad
s^{gap}\ \mathbf{-0.624\%\ @Q6},\qquad
\pi_{au}\ \mathbf{-0.058\ \%/q\ @Q4}.
\tag{17.1}
$$

The 100bp tightening opens an output gap that troughs at **$-0.339\%$ at Q7** and a real-GDP level
that troughs at **$-0.367\%$ at Q8**; the AUD appreciates ($s^{gap}\,-0.624\%$ at Q6); CPI inflation
falls a near-flat **$-0.058\,\%/q$** at Q4 and wage inflation **$-0.106\,\%/q$**. The 10-year yield
barely moves against the $+0.25\,\%/q$ cash-rate impulse: a transitory short-rate shock leaves the
long rate almost unchanged under the expectations hypothesis, with the Fix-C term structure
($a_{1,i}=0.85$ belief-rate AR, normalised $pv_{i,uip}$) carrying the partial repair. The
rate-sensitive spending flows contract in step and employment growth falls. The full set of
production-VAR peaks is Table 17.1.

![100bp monetary IRFs, production VAR](paper_artifacts/irf_eps_i_v3.png)

*Figure 17.1 — AU-PAC responses to a 100bp annualised cash-rate tightening
(scale $0.25/\sigma_{\varepsilon^i}\approx 2.26$), production VAR (REGIME=0, $\max|\mathrm{eig}(T)|=1.0$,
purely backward).*

#### Table 17.1 — 100bp monetary tightening, production-VAR peaks

Activity / level / growth-rate rows in % deviation (fraction-class, ×100); inflation and yield rows in
%/quarter (percent-class, ×1); $\pi^Q$ annualised. Peaks read within Q1–Q40.

| Variable | Peak | Quarter |
|---|---|---|
| Real GDP $\ln Q$ | **−0.367%** | Q8 |
| Output gap $\hat y^{au}$ | **−0.339%** | Q7 |
| CPI inflation $\pi_{au}$ | −0.058 %/q | Q4 |
| Wage inflation $\pi_w$ | −0.106 %/q | Q4 |
| Consumption growth $\Delta\ln c$ | −0.188% | Q2 |
| Business-inv. growth $\Delta\ln i^B$ | −0.261% | Q4 |
| Housing-inv. growth $\Delta\ln i^H$ | −0.229% | Q4 |
| Employment growth $\Delta\ln n$ | −0.032% | Q5 |
| Exchange rate $s^{gap}$ | **−0.624%** | Q6 |
| 10-year yield $i_{10y}$ | +0.019 %/q | Q2 |
| Nominal GDP | −0.626% | Q8 |

The activity, exchange-rate, growth-flow and yield rows are read from the current `check_bk_var` gate
and the populated IRF-peaks manifest (`paper_irf_peaks.txt`); the nominal-GDP row is from the offline
nominal-aggregates report, whose expenditure-reconstructed nominal-GDP trough is $-0.626\%$ (its
reconstructed real leg $-0.388\%$ plus the deflator $-0.239$; the reconstruction sits a touch below the
direct $\ln Q$ headline because of the expenditure-side residual). The 10-year yield barely moves — its
Q2 peak is a mere $+0.019\,\%/q$ against the $+0.25\,\%/q$ cash impulse.

The CPI response is small because the AU CPI-direct Phillips slope is genuinely flat (the slack
coefficient is insignificant); the disinflation that does occur runs through the wage channel and
through the FX/import pass-through. The wage channel now rests on the AENA per-employee wage
Phillips: the own-lag is $\lambda_w=0.356$, CPI-indexation $\gamma_w=0$ (insignificant/wrong-signed on
AENA, so the wage anchors to $\bar\pi_{au}$ in the long run), and the slack slope
$\kappa_w=351.7$ enters on the present value of the unemployment gap $pv_{u\,gap}$. That headline
figure is on the fraction-class $pv_{u\,gap}$ scale (units-rescaled from the estimated slope-on-PV);
its economic content is an effective wage response of $\approx 0.644\,\%/q$ per 1pp unemployment gap.
This supersedes the old $\kappa_w=34.32$ CPI-slack story: monetary disinflation here is modest and the
wage-to-CPI leg carries it, not a steep activity slope.

The **housing/wealth block** carries the transmission deeper into household balance sheets — the
variable-rate cash-flow and net-equity-wealth channels central to Australian transmission. Under the
100bp tightening house prices fall, the wealth-gap composite and property income turn negative,
housing turnover contracts, and household leverage $d2y^{gap}$ eases while the user cost of capital
rises. (These per-channel peaks are documented in the housing chapter; they are `[GT?]` against a
populated IRF artifact at the current re-pin but qualitatively unchanged.)

#### 17.2.1 Regime ordering and the forward-amplification verdict

The three regimes give a clean ordering on the monetary gap trough (Table 17.2). The financial-market
forward jumpers **amplify** the contraction: HYBRID, where only those jumpers are forward, deepens the
output-gap trough to $-0.386\%$ and is the deepest of the three; full MCE, which *additionally* makes
the real-side present values forward, lands *between* VAR and HYBRID ($\hat y^{au}\,-0.378\%$) — the
real-side look-through partially offsets the financial amplification (forward-looking agents see
through the temporary shock), the same regime pattern FR-BDF reports (wp736 Fig. 6.2.2: Hybrid
deepest, MCE shallowest); and the backward VAR is shallowest ($-0.339\%$). So the ordering
by depth is **VAR $<$ MCE $<$ HYBRID**. (Regime identities are anchored by the eigenvalue
signatures in `check_bk_report_regime{1,2}.txt` — $n_{\exp}=11$ is full-MCE, $n_{\exp}=3$ HYBRID;
a `repin_irf.m` label transposition, fixed 2026-07-12, had swapped the two forward regimes in
earlier pins and drafts.)

#### Table 17.2 — 100bp monetary IRF by expectation regime

| Variable (peak) | VAR (REGIME=0) | full-MCE (REGIME=1) | HYBRID (REGIME=2) |
|---|---|---|---|
| Output gap $\hat y^{au}$ | **−0.339% @Q7** | −0.378% @Q6 | −0.386% @Q7 |
| Real GDP $\ln Q$ | **−0.366% @Q8** | −0.433% @Q8 | −0.451% @Q18 (deep/slow) |
| Exchange rate $s^{gap}$ | **−0.624% @Q6** | −0.586% | −0.611% |
| Unemployment gap $u^{gap}$ | **+0.105 pp @Q7** | +0.052 pp @Q5 | +0.115 pp @Q7 |
| BK / $n_{\exp}$ | backward; $\max\lvert\mathrm{eig}\rvert=1.0$ | $11/11$; $2.058$ | $3/3$; $1.0875$ |
| Stability gate | PASS | PASS | PASS |

*Troughs read from the current `check_bk_var` (VAR) and the regime-labelled `check_bk_report_regime{1,2}.txt`
gate outputs; the $u^{gap}$ row is the direct `oo_.irfs.u_gap_eps_i` peak (wired into the reporting
`var_list` 2026-07-12). The real-GDP $\ln Q$ trough deepens under the forward regimes; the
deepest-and-slowest is the HYBRID trough $-0.451\%$ at Q18, with full-MCE at $-0.433\%$ at Q8. The
unemployment response does **not** track the output-gap ordering: full MCE's $u^{gap}$ peak (+0.052 pp)
is the smallest and earliest (Q5), because employment is one of the blocks that becomes a
forward-looking PAC under full MCE (REGIME=1), so it looks through the transitory shock — whereas in
the two backward-labour regimes (VAR, HYBRID) employment error-corrects mechanically and unemployment
rises by ~0.11 pp @Q7.*

The economic reading is the financial-jumper channel. The UIP/rate present values price the persistent
expected tightening into a larger AUD appreciation and, via the (now correctly-signed) export-vs-FX
leg, a net-export contraction; in HYBRID that amplification is unopposed. This is where AU-PAC
**diverges from FR-BDF**: there the forward financial variables amplify (which AU-PAC reproduces) but
the forward *non-financial* variables dampen strongly, pulling full MCE *below* the backward VAR. In
AU-PAC the real-side look-through is too weak to overturn the financial amplification — consumption
error-corrects to an output-driven target rather than to a forward present value of income, and the one
forward income object reaches output only weakly — so full MCE stays *above* the VAR. The production
model nonetheless ships VAR, byte-identically, with the bounded forward regimes sitting alongside it.

The long run is money-neutral in all three regimes: the output gap reverts within the conventional
window, and the real level over several hundred quarters via the slow capital/capacity channel (the
VAR $\ln Q$ ends at $-0.005\%$, essentially at zero), with no permanent shift.

### 17.3 Conditional responses to the other shocks

The production VAR's stability gate bounds all the conditional shocks, so the responses below are
production output, not diagnostics. Each is quoted at its policy-relevant scale under the class-consistent
doctrine (a "1pp" quantity shock is $0.01$ in fraction units), and the scale is stated with each.

**10% commodity-price boom** ($\varepsilon^{pcom}$, scale 1.54; Figure 17.2). A slow capacity-export
cycle: real GDP climbs to **$+0.552\%$ at Q42** while the output gap *dips negative early* (demand lags
the supply build-out; the early trough is **$-0.081\%$ at Q9**) before turning positive at
**$+0.203\%$ at Q36**. It appreciates the AUD sharply
(**$s^{gap}\,-4.146\%$ at Q13**). The terms-of-trade income channel reaches
households weakly through property income (the Option-A leg, small but present, not zero), as the ABS
estimation finds. The large commodity-currency appreciation is a deliberate commodity-exporter feature,
on the high side of external AU-DSGE comparators; we disclose it as such rather than as a defect.

![10% commodity IRFs](paper_artifacts/irf_eps_pcom_v3.png)

*Figure 17.2 — 10% commodity-price boom ($\varepsilon^{pcom}$, scale 1.54), production VAR.*

**1pp foreign-demand shock** ($\varepsilon^{q\_us}$, scale 0.90; Figure 17.3). Mildly expansionary in
output — the output gap peaks at $+0.042\%$ (Q4) and the real level builds to $+0.076\%$ (Q45) — and
the AUD **appreciates** ($s^{gap}\,-0.531\%$ at Q17; model sign convention: $s$ up $=$ depreciation) on
the improved external demand — the trade/demand legs outweighing the US-rate UIP differential. (CPI is
essentially flat, $-0.0064\,\%/q$ at Q12; the FX response reverts, as the current non-monetary gate confirms.)

![1pp foreign-demand IRFs](paper_artifacts/irf_eps_q_us_v3.png)

*Figure 17.3 — 1pp foreign-demand shock ($\varepsilon^{q\_us}$), production VAR.*

**1pp government-spending shock** ($\varepsilon^{g}$; Figure 17.4). Real GDP peaks at the output gap
**$\hat y^{au}\,+0.394\%$ at Q4** with prices essentially unmoved. This is a substantially *smaller*
multiplier than earlier drafts reported (which quoted $\ln Q\,+1.49\%$): the
demand-determined-non-market rebuild makes a tax-financed own-production provision a **supply-side**
expansion (government output is produced, balanced-budget netting closes the demand loop), not a large
demand multiplier. The AUD moves only $-0.193\%$ ($s^{gap}$, Q13) and reverts.

![1pp government-spending IRFs](paper_artifacts/irf_eps_g_v3.png)

*Figure 17.4 — 1pp government-spending shock ($\varepsilon^{g}$), production VAR.*

**1pp cost-push shock** ($\varepsilon^{pQ\_nm}$, scale 1.43; Figure 17.5). The nominal block lights up
on impact — CPI inflation $\pi_{au}\,+0.624\,\%/q$, consumer inflation $\pi_c\,+0.853\,\%/q$ and
VA-price inflation $\pi^Q\,+0.790$ (annualised pp), all at Q1 — the AUD depreciates through the
inflation differential ($s^{gap}\,+2.279\%$ at Q2), and business-investment growth contracts
($\Delta\ln i^B\,-1.586\%$ at Q3).

![1pp cost-push IRFs](paper_artifacts/irf_eps_pQ_nm_v3.png)

*Figure 17.5 — 1pp cost-push shock ($\varepsilon^{pQ\_nm}$), production VAR.*

**100bp term-premium shock** ($\varepsilon^{tp}$, scale 5.00; Figure 17.6). Passes one-for-one into the
long yield ($i_{10y}\,+0.25\,\%/q$ at Q1) and contracts the rate-sensitive real side — real GDP
$\ln Q\,-0.322\%$ (Q9), the output gap $\hat y^{au}\,-0.252\%$ (Q7), business-investment growth
$\Delta\ln i^B\,-0.672\%$ (Q5) and the AUD ($s^{gap}\,-1.546\%$ at Q6) all fall. It is the cleanest
illustration of the WACC/term-structure leg in isolation.

![100bp term-premium IRFs](paper_artifacts/irf_eps_tp_v3.png)

*Figure 17.6 — 100bp term-premium shock ($\varepsilon^{tp}$), production VAR.*

A consolidated output view across the headline shocks is given in the overview panel,
`paper_artifacts/irf_overview_output_v3.png` (Figure 17.7).

The housing/fiscal-property block adds two further signatures worth recording, both order-1 and modest,
consistent with the weak-but-present AU wealth-MPC estimates. A **house-price shock** traces the
wealth$\to$consumption$\to$GDP arc (house price up $\to$ wealth gap up $\to$ $\ln C$ up $\to$ $\ln Q$
up), and a **+1pp stamp-duty shock** capitalises into house prices and propagates through the same arc
with the opposite sign, turnover falling sharply. (The per-step peaks are documented in the housing
chapter and flagged `[GT?]` against a populated IRF artifact at the current re-pin.)

### 17.4 Permanent shocks: supply-side coherence and exchange-rate pass-through

The conditional shocks above are all transitory — gaps that revert. The model is also designed to be
coherent under *permanent* supply-side shocks, which is the test the growth-neutral PAC construction
exists to pass. Table 17.3 reports the long-run GDP response to each permanent supply margin.

#### Table 17.3 — Permanent supply shocks: long-run GDP response (production VAR)

| Permanent shock | Long-run $\ln Q$ | Per-capita / verdict |
|---|---|---|
| +1% population ($\varepsilon^{pop\_bar}$) | **+0.991%** (ratio 0.991) | per-capita $\approx$0; 1:1 $\checkmark$ |
| −1pp NAIRU ($\varepsilon^{u^*}$, $\rho\to1$) | **+1.05%** (emprate +0.0105) | enters effective labour supply $\checkmark$ |
| +1% trend hours ($\varepsilon^{h^*}$, $\rho\to1$) | **+1.000%** | intensive margin 1:1 $\checkmark$ |
| +1% participation ($\varepsilon^{lfp^*}$) | scales to potential | $\checkmark$ |
| +1 s.d. TFP ($\varepsilon^{gprod}$) | **+1.068%** | Harrod-neutral, $\approx$1:1 $\checkmark$ |

The four-margin coherence is the payoff of the effective-labour-supply rebuild. A permanent +1%
population raises GDP one-for-one ($+0.991\%$) with per-capita output unchanged — no double-count and
no spurious Okun/rate response. A −1pp permanent reduction in the NAIRU raises the employment rate by
$+0.0105$ (the $(1-u^*)$ effective-supply correction) and lifts GDP $+1.05\%$, with the additive NAIRU
shifter and the wage-Phillips $u^*$ leg both removed. A permanent +1% in trend hours raises GDP
exactly $+1.000\%$ on the intensive margin. And, because productivity is labour-augmenting
(Harrod-neutral, $\lambda_N$, $\Delta\ln\mathrm{prod}=\Delta\ln\lambda_N$, with the desired
capital–output ratio $k^*\to0$), a +1 s.d. TFP innovation reaches GDP $\approx 1{:}1$ ($+1.068\%$)
rather than over-accumulating capital. All four margins are real — they raise potential output — and
none disturbs the nominal block.

#### 17.4.1 Permanent exchange-rate pass-through

The price-bearing levels are random-walk accumulators off the gap manifold, driven by a permanent
depreciation shock $\varepsilon^{e\_perm}$ orthogonal to the monetary shock. Pass-through is the
price-level move at Q200 divided by the permanent FX move (normaliser $e^{level}=0.01000$ at Q200, a
+1% permanent depreciation); the ratios are normalisation-invariant. Table 17.4 reports them.

#### Table 17.4 — Permanent FX pass-through (+1% permanent depreciation, $\varepsilon^{e\_perm}$, @Q200)

| Price level | Level @Q200 | **Pass-through** |
|---|---|---|
| Import (non-energy) $p^{M,ne}$ | +0.00571 | **0.571** |
| Energy import $p^{M,e}$ | +0.00805 | **0.805** |
| Export $p^{X}$ | +0.00688 | **0.688** |
| VA price (non-mining) $pQ_{nm}$ | +0.00025 | **0.025** |
| **Consumer $p^{C}$** | +0.00143 | **0.143** |

**Border ERPT is fast and near-complete** — energy 0.805, export 0.688, non-energy import 0.571 — and
pass-through is genuinely low only at the consumer (0.143) and on domestic value added (0.025). Both
low numbers are mechanical consequences of AU-validated structural shares: the consumer figure is the
import weight $\omega_{pc}=0.23$ in the consumption deflator, and the VA figure is the very slow
real-RER ECM speed $\theta_{rer}=0.0067$ operating on a domestic-content aggregate. Real-neutrality is
confirmed: $\ln Q$, $s^{gap}$ and $\hat y^{au}$ are all $\approx 0$ at Q200; only the nominal levels
move permanently. The four ECM *speeds* and *short-run* pass-throughs are AU-estimated and
(bar the borderline export speed) strongly significant, but the *long-run cointegrating weights* are
FR-BDF-anchored where the ~55-year foreign-price trend leaves the Engle–Granger ADF statistics
borderline; the magnitudes should be read with that imposition in mind. (The consumer figure is 0.143
in the current re-pin, slightly below the 0.151 of earlier drafts.)

A second permanent channel is the **Dutch-disease RER trend**. A permanent terms-of-trade shock
($\varepsilon^{tot\_perm}$, $1\sigma=0.05$) is real-neutral on the GDP *level* ($\ln Q\approx 0$ at
Q200) but carries a **permanent real-exchange-rate appreciation** (via the $s^{bar}$ permanent-FX
trend, $\theta_{rer,com}=0.107$, the cointegrating $\ln\mathrm{TWI}\!\sim\!\ln pcom$ levels
elasticity), routed only into the $I(1)$ export/import level targets and $e^{level}$ so the stationary
$s^{gap}$ stays mean-reverting. In the non-monetary gate the permanent-ToT $s^{gap}$ peaks at
$+1.890\%$ (Q12) and reverts (the trend/level channel carries the permanent piece). The Dutch-disease
effect thus shows as a permanent relative-price / RER shift, not a permanent output loss — the
resource-reallocation mechanism captured at the price margin.

### 17.5 Stochastic moments

Run under the production VAR at $N=20{,}000$ (2000-period burn-in, fixed seed), the model's
unconditional standard deviations track the data to order one for the central real and nominal
variables (Table 17.5). Two ratios are deliberately off unity and are disclosed as properties, not
bugs: the cash rate (reflecting $\sigma_{\varepsilon^i}=0.1105$ smoothed by $\lambda_i=0.9576$) and
the exchange-rate gap, which carries the deliberately UIP-calibrated FX variance ($\alpha_{s,uip}=
0.0185$). The 10-year yield is correspondingly low because the tamed Fix-C beliefs damp long-rate
variance. COVID inflates the data standard deviations throughout, which biases the ratios downward in
level. The agriculture carve-out is innocuous: $\mathrm{std}(\hat y^{au})\approx\mathrm{std}(\hat
y^{nonfarm})$ (farm weather adds a negligible increment). The specific ratios are carried from the
prior full-sample simulation and flagged `[GT?]` pending a re-run at the current vintage; the
qualitative reading (central variables at order one, FX and cash-rate variances deliberately off) is a
standing property.

#### Table 17.5 — Unconditional std ratios, simulated vs data (production VAR, $N=20{,}000$) [GT?]

| Variable | Class | sim std | data std | ratio |
|---|---|---|---|---|
| $\hat y^{au}$ | F (×100) | 1.83 | 1.04 | 1.76 |
| $\Delta\ln c$ | F (×100) | 1.81 | 1.78 | 1.02 |
| $\Delta\ln i^B$ | F (×100) | 4.79 | 2.79 | 1.72 |
| $\pi_{au}$ | P (×1) | 0.79 | 0.60 | 1.33 |
| $\pi_w$ | P (×1) | 0.91 | 1.16 | 0.79 |
| $i_{au}$ | P (×1) | 0.41 | 0.13 | 3.12 |
| $i_{10y}$ | P (×1) | 0.32 | 0.53 | 0.61 |
| $\hat y^{us}$ | F (×100) | 1.87 | 1.88 | 0.99 |
| $s^{gap}$ | F (×100) | — | — | 4.08 |

### 17.6 Labour-market vacancies, the unemployment floor, and state-dependence

The properties above are all order-1 linear responses, and one property the linearised solution
**cannot** show is state-dependence: at first order a shock has the same proportional effect whatever
the starting point of the cycle. Two additions make the model's non-linear structure explicit — a
vacancy/Beveridge block that damps unemployment volatility, and an occasionally-binding unemployment
floor that is the boom-side mirror of the effective lower bound. Both are recursive and default-off, so
the production IRFs above are unchanged; they add the machinery, not new baseline dynamics.

#### 17.6.1 The vacancy/Beveridge block

AU-PAC previously had **no** vacancies or matching: unemployment was a pure linear accounting identity,
$u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$, with no floor. Following the PEER-A author's advice
(unmet labour demand needs a proper adjustment, and $u$ must be stopped from going negative), a gated
`@#if BEVERIDGE` block now supplies one. Two variants are available: variant 1 is a DMP
search-and-matching block with free-floating vacancies; **variant 2 is an PEER-A buffer-stock block, the
production default** (`BEVERIDGE=2`).

The block is **recursive at its activation knobs' default of zero** ($\kappa_\theta=b_{fill,n}=0$): it
reads existing variables and feeds nothing back, so the **core is bit-identical** to the pre-block model
in every regime — verified by all three BK gates passing, the monetary IRF unchanged, and the
estimation vintage reproduced exactly. Until a knob is turned on it adds only the vacancy /
tightness / convex-$u$ **diagnostic objects**. The variant-2 equations (all mean-zero gaps, zero at
steady state) are:

- **equilibrium vacancy gap:** $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$ — the equilibrium vacancy rate
  moves with the NAIRU; purely cyclical shocks leave $u^{*gap}=0\Rightarrow vstar^{gap}=0$;
- **vacancies as unmet labour demand:** $v^{gap}=vstar^{gap}+\kappa_{buf}\,(\hat n-\widehat{\ln n})+
  \varepsilon_v$ — desired minus filled employment (PEER-A's "labour demand = employment + vacancies"
  identity), with the right cyclical sign;
- **tightness:** $\theta^{gap}=v^{gap}-\hat u$, with $\hat u=u^{gap}/(u^*_{ss}/100)$ the
  log-unemployment count ($u^*_{ss}=4.5$); the downward-sloping $(\hat u,\,v^{gap})$ locus is the
  Beveridge curve;
- **Cobb–Douglas matching:** job-finding $f^{gap}=(1-\xi_{match})\,\theta^{gap}$ and vacancy-filling
  $q^{gap}=-\xi_{match}\,\theta^{gap}$, with matching elasticity $\xi_{match}=0.50$;
- **convex measured-$u$ level (report-only, floored at 0):** $u_{meas}^{bev}=nairu_{rep}\,
  \exp(100\,u^{gap}/nairu_{rep})$, where $nairu_{rep}=u^*_{ss}+u^{*gap}$; near the steady state this is
  $\approx nairu_{rep}+u^{gap}$, but its convexity binds only at order $\ge 2$ / OccBin (it linearises
  away at order 1).

The two feedback legs are default-off: tightness raises wages ($+\kappa_\theta\,\theta^{gap}$ in the
$\pi_w$ curve) and vacancy-filling speeds hiring ($+b_{fill,n}\,q^{gap}_{-1}$ in the employment ECM).
The buffer-stock story is that when the market tightens, filling is hard ($q^{gap}<0$), hiring slows,
and excess labour demand is held as vacancies rather than pulling $u$ below the NAIRU — so a small
positive $b_{fill,n}$ **damps unemployment volatility** (illustratively $b_{fill,n}=0.10$ halves the
+100bp monetary $u$ response at order 1, smoothly).

The block is estimated against ABS 6354 Job Vacancies (via the OECD/FRED series `LMJVTTUVAUQ647S`; the
ABS SDMX endpoint was unreachable), ABS 6202 unemployment/employment, HP(1600) trends, 1993Q1–2023Q4
(the 2008Q3–2009Q3 survey suspension dropped, COVID dummied; `estimate_beveridge.m`,
`results_beveridge.txt`): $b_{ev,slope}=0.188$ (se 0.009; full-sample slope $-0.194$, $t=-18.4$),
$\kappa_{buf}=4.13$ ($t=3.3$; ex-COVID 6.44). The reference AR persistence (variant 1) is
$\rho_v=0.674$ and the vacancy-innovation std is $\sigma_{\varepsilon_v}=0.089$. Two parameters are
**calibrated, not estimated**, and the second is a deliberate honesty call: $\xi_{match}=0.50$
(Petrongolo–Pissarides; hires-flow data unavailable), and $b_{fill,n}=0$ — the reduced-form
$\Delta\ln E$-on-$q^{gap}_{-1}$ coefficient is $-1.51$, but that is **procyclicality** (slack coincides
with downturns), *not* the structural filling friction, and is not identified without matching-flow
data, so the wrong-signed $-1.51$ is **not** plugged in.

Against PEER-A — the closest AU comparator here — AUSPAC ports the buffer-stock structure faithfully:
PEER-A carries an equilibrium vacancy rate $v^*$ (a logistic trend evaluated at $u=u^*$) and defines
labour demand as employment plus net vacancies, with **no explicit matching function** (job-finding is
implicit via long-term-unemployment exit rates). AUSPAC's $vstar^{gap}$/$v^{gap}$ reproduce exactly
that "$v^*$ plus vacancy-in-labour-demand" design (labour demand via an identity, not a regressor),
and adds the diagnostic matching function on top.

New objects introduced by the block: variables `v_gap, theta_gap, f_gap, u_hat_bev, u_meas_bev`
(plus `vstar_gap, q_gap` for variant 2); shock `eps_v` ($\sigma=0.089$); parameters `bev_slope,
kappa_buf, b_fill_n` (variant 2), `rho_v, a_v_y, a_v_w, b_f_n` (variant 1) and the shared
`xi_match, kappa_theta`.

#### 17.6.2 The OccBin unemployment floor and optimal-control policy

The order-1 solution is **state-invariant** — the same shock gives the same proportional $u$ response
whether the economy starts at full employment or with ample slack. The convex $u_{meas}^{bev}$ level
above is the seam through which the PAC family delivers ZLB-style **convexity**: like the effective
lower bound on the policy rate, it is occasionally-binding and piecewise-linear, not smooth in the
expectations. An OccBin prototype (`prototype_bev_occbin.m`) makes the state-dependence visible: the
same shock produces different $u$ responses by distance from $u^*$ — near full employment the floor
binds and excess demand is absorbed into vacancies, while from a slack start the response is linear.

The floor is operationalised in the optimal-control forecast mode. **Mode 3** of
`forecast_optcontrol.m` (2026-07-07) computes the FRB/US / RBA-style loss-minimising cash-rate path
from the jump-off state — a finite-horizon linear-quadratic problem with loss

$$
L=\sum_{h}\beta^{h-1}\Big[w_\pi\,\pi^{gap\,2}+w_y\,act^{gap\,2}+w_{\Delta i}\,\Delta i^2+w_i\,i^{gap\,2}\Big],
\tag{17.2}
$$

in annualised percentage points, with the FRB/US baseline mandate $w_\pi=w_y=w_{\Delta i}=1$, $w_i=0$
and the activity gap taken as the **unemployment** gap. Each target is affine in the control $e$ (the
deviation of the Taylor-rule shock $\varepsilon_i$ from the estimated rule), $target=base+A\,e$, so the
unconstrained interior optimum is closed-form, $e^*=-Q^{-1}c$; the bound is imposed as a
bound-constrained quadratic program. The same three-regime toggle applies (`CFG.regime` 0 VAR / 1 MCE /
2 HYBRID-default): under VAR the policy multipliers are the causal Toeplitz IRF; under the forward
regimes they are the dense anticipated-shock (Fair–Taylor / LBJ stacked-time) multipliers, i.e.
forward guidance / commitment — a future cash change moves activity today.

The **unemployment floor is merged with the ELB as a second inequality in the same quadprog**
(2026-07-08). Both are linear in the policy path $e$: the ELB, $A_I\,e\ge (elb-4i_{ss})-i^{L}_0$, is a
bound on the **instrument** and is always feasible; the u-floor, $A_U\,e\ge (u_{floor}-u_{ss})-g^U_0$,
is a bound on an **outcome** that policy moves only with a lag, so it is enforced over a medium-term
window (`u_floor_start=4`) with a graceful infeasible-fallback. It is the exact **mirror of the ELB** —
it binds in booms, where the ELB binds in busts. The default configuration in the reference run
enforces a $3.0\%$ floor over a 20-quarter window jointly with the ELB in the policy QP; the floor
binds in $1$ of the $20$ constrained quarters. Both constraints are default-off, so with them relaxed
the forecast is bit-identical to the unconstrained optimal path.

The mode-3 engine is verified numerically: the multiplier algebra matches the state-space cash path to
$\max|\text{diff}|=3.6\times 10^{-14}$; the policy IRF has decayed to $\sim 10^{-3}$ by the horizon
(truncation negligible); and the forward-guidance channel is active only in the forward regimes
(non-zero upper-triangular activity multipliers, i.e. leads present). One caveat is disclosed with the
run: the LQ optimum minimises the *quadratic* loss, and because the current data-vintage jump-off is
extreme (a very high baseline peak cash rate), the reported cash-rate and activity *levels* are
implausible and should be refreshed with the data vintage before use. The **optimal-vs-baseline deltas,
the loss decomposition, the mandate ordering, and the constraint mechanics remain valid** — the level
artifact is a vintage issue, not a solver bug — so we report the engine's structure and its verified
mechanics, not its jump-off-contaminated level path.

### 17.7 Pseudo-out-of-sample forecast evaluation

The model's operational forecast mode — the production VAR regime, a residual-replay jump-off and
add-factor decay $\rho_{af}=0.5$, coefficients held fixed at their full-sample values — is evaluated
in a recursive pseudo-out-of-sample exercise over 36 expanding-window origins, 2015Q1–2023Q4, on the
1993Q2–2024Q4 vintage (`results_forecast_eval_mh.txt`, `forecast_backtest_mh.m`). At each origin the
model forecasts $h=1,2,4,8$ quarters ahead and is scored against a random walk and an AR(1) with
intercept *re-fit at each origin* on data through the origin; because COVID dominates several target
quarters, every cell is reported both for the full origin set and excluding the 2020Q1–2021Q4
jump-offs. GDP growth is not itself among the ten forecast observables, so consumption growth
$\Delta\ln c$ is the observable-space real-activity growth measure; the cash-rate RMSE is annualised
(×4). The RMSE cells below are carried from the prior evaluation run and flagged `[GT?]`, because the
current `results_forecast_eval_mh.txt` artifact is empty pending a re-run at the present vintage; the
qualitative verdict is a standing property of the residual-replay design.

#### Table 17.7 — Recursive pseudo-OOS RMSE ratios, model vs benchmarks (ratio < 1 = model wins) [GT?]

| Variable | $h$ | $N$ | RMSE | vs RW | vs AR(1) | $N$ exC | vs RW exC | vs AR(1) exC |
|---|---|---|---|---|---|---|---|---|
| $\pi_{au}$ (% q/q) | 1 | 36 | 0.63 | 0.81 | 0.96 | 28 | 1.17 | 0.98 |
| | 2 | 36 | 0.78 | 0.96 | 1.13 | 28 | 1.16 | 1.12 |
| | 4 | 36 | 0.78 | 0.91 | 1.10 | 28 | 0.94 | 1.07 |
| | 8 | 32 | 0.79 | 0.76 | 1.09 | 24 | 0.79 | 1.02 |
| $\hat y^{au}$ (pp) | 1 | 36 | 1.77 | 1.10 | 1.25 | 28 | 2.45 | 1.98 |
| | 2 | 36 | 2.38 | 1.11 | 1.40 | 28 | 1.15 | 1.19 |
| | 4 | 36 | 2.49 | 1.07 | 1.46 | 28 | 1.20 | 1.31 |
| | 8 | 32 | 2.87 | 1.00 | 1.59 | 24 | 1.22 | 1.46 |
| $i_{au}$ (ann. pp) | 1 | 36 | 0.07 | 0.81 | 0.80 | 28 | 0.59 | 0.58 |
| | 2 | 36 | 0.15 | 0.94 | 0.92 | 28 | 0.69 | 0.68 |
| | 4 | 36 | 0.30 | 1.05 | 1.02 | 28 | 0.93 | 0.91 |
| | 8 | 32 | 0.47 | 0.95 | 0.88 | 24 | 1.24 | 1.19 |
| $\Delta\ln c$ (% q/q) | 1 | 36 | 3.32 | 0.71 | 0.72 | 28 | 1.62 | 1.21 |
| | 2 | 36 | 3.09 | 0.66 | 0.70 | 28 | 1.07 | 1.03 |
| | 4 | 36 | 3.05 | 0.68 | 0.73 | 28 | 0.98 | 0.99 |
| | 8 | 32 | 3.21 | 0.68 | 0.65 | 24 | 0.97 | 0.98 |

*RMSE column = model RMSE, full origin set, in the units shown. "exC" columns exclude the
2020Q1–2021Q4 jump-offs (forecast targets may still fall in COVID quarters).*

The verdict is competitive-with-naive rather than dominant, and the pattern is informative. On the
full origin set the model beats the random walk in 12 of 16 variable–horizon cells — most clearly
for inflation at longer horizons (0.76 at $h=8$, mean reversion to the anchor doing the work; the
equation-level one-step check shows the same sign, the estimated CPI Phillips beating both RW and
AR(1)) and for the cash rate at short horizons — but the recursively re-fit AR(1) is the harder
benchmark (8 of 16). The output gap is the disclosed weak spot: $\hat y^{au}$ is so persistent that the
random walk is a strong forecaster, and the residual-replay/add-factor forecast never beats either
benchmark at any horizon. The COVID caveat cuts both ways: the striking full-sample consumption-growth
ratios ($\approx 0.7$ at every horizon) are earned mostly at COVID jump-offs, where the model's mean
reversion beats mechanical extrapolation of extreme quarters, and ex-COVID they collapse to parity —
while one-step inflation skill ex-COVID flips *against* the model (1.17 vs RW). The honest reading is
that the model's forecast value lies in multi-step inflation and rate paths and in scenario coherence,
not in out-forecasting simple benchmarks one quarter ahead.

### 17.8 Summary of model properties

The assembled model has six properties. (1) **Monetary transmission is moderate and money-neutral**:
a 100bp tightening troughs at $\hat y^{au}\,-0.339\%$ (Q7) / $\ln Q\,-0.367\%$ (Q8), with the AUD
appreciating $-0.624\%$, a near-flat CPI ($-0.058\,\%/q$, the AENA wage channel carrying the
disinflation), a small 10-year-yield move, and reversion to the balanced-growth path with no permanent
shift. (2) **The regime ordering is itself a result**: VAR $<$ HYBRID $<$ MCE
($-0.339\% < -0.378\% < -0.386\%$), the forward financial jumpers *amplifying* the contraction — the
reverse of FR-BDF's net dampening, because AU-PAC's real-side look-through is too weak to overturn the
financial amplification; all three regimes are bounded and gate-passing. (3) **The conditional
responses are production-grade and correctly signed**: a slow commodity capacity-export cycle
($\ln Q\,+0.552\%$ at Q42, AUD $-4.146\%$), a mildly expansionary foreign-demand shock with the AUD
depreciating, a modest supply-side government multiplier ($\hat y^{au}\,+0.394\%$, down from the old
$\ln Q\,+1.49\%$ after the demand-determined-non-market rebuild), a sharp cost-push nominal response,
and a one-for-one term-premium pass-through. (4) **The permanent supply margins are coherent**:
population, NAIRU, hours and TFP all reach GDP $\approx 1{:}1$, and permanent exchange-rate
pass-through is fast at the border (0.57–0.81), low at the consumer (0.143) and on domestic VA (0.025),
and real-neutral, with a permanent Dutch-disease RER trend on a permanent terms-of-trade move. (5)
**The second moments track the data to order one** for the central variables, with the deliberately
calibrated FX and cash-rate variances disclosed. (6) **State-dependence is made explicit** by the
recursive vacancy/Beveridge buffer (which damps unemployment volatility) and the OccBin unemployment
floor — the boom-side mirror of the ELB, enforced jointly in the optimal-control policy QP — through
which the PAC family delivers ZLB-style convexity that the order-1 solve cannot. Every headline
magnitude traces to the live model under its production VAR default and to a committed gate/re-pin
artifact; figures not yet re-generated at the current vintage are flagged `[GT?]` in place rather than
transcribed as fresh.

## 18. Australia-specific features and model comparison

The preceding chapters specified each behavioural block on its own terms. This chapter does two
consolidating jobs. First (§18.1–18.6) it collects, in one place, the departures from the
FR-BDF template that reflect genuine features of the Australian economy rather than estimation
convenience: the muted commodity-to-domestic-demand transmission; the *downstream-of-the-border*
exchange-rate-pass-through (ERPT) asymmetry; variable-rate mortgage transmission; the
commodity-currency and permanent Dutch-disease real-exchange-rate (RER) trend; the endogenous RBA
policy rule; and the United States as a single foreign bloc. The first four are substantive
market-structure innovations; the last two are open-economy closures. Second (§18.7) it benchmarks
AU-PAC against the template lineage — FR-BDF (Lemoine et al. 2019), its update wp1044 (Dubois et
al. 2026), ECB-MC (Angelini et al. 2025) and ECB-BASE/ECB-(RE)BASE (Adjemian et al. 2024) — and
against the Australian model suite — RBA-DSGE (RDP 2015-07), MARTIN, and PEER-A — recording
where AU-PAC agrees on signs and magnitudes and where it deliberately diverges, including the
labour-market vacancy/Beveridge buffer-stock block that AU-PAC ports directly from PEER-A. The
block-level equations, estimation tables and IRFs live in the chapters cross-referenced below; this
chapter states the *implications* and the *comparison*, and is necessarily terse on derivations.

All headline numbers are production-VAR (REGIME=0), the documented ECB-BASE default; the HYBRID and
full-MCE regimes are noted where the comparison turns on them. Shock sizes are stated with every IRF
number per the units doctrine (a 100bp policy/term-premium shock is $0.25/\sigma$; non-monetary
shocks are at policy size). IRF magnitudes are read from the live `check_bk_var` (VAR) and `check_bk`
(HYBRID/MCE) gate output, with the block-level signatures not surfaced by those gates taken from a
full IRF re-pin of the live model.

### 18.1 The muted commodity transmission

Australia is a net commodity exporter, so the terms of trade are, in textbook accounts, the
dominant driver of the cycle. AU-PAC reproduces the *direction* of that story but finds the
transmission to *domestic demand* genuinely weak — a substantive result, not a residual error. A
10% real commodity-price boom (`eps_pcom`, scale 10.0) raises the output gap only **+0.203% by
Q36**, on a slow capacity-driven climb, and appreciates the AUD strongly ($s^{gap}$ **−4.146% @Q13**);
it is inflationary on impact ($\pi_{au}$ +0.112 %/q @Q1, $\pi^Q$ +1.409 ann.pp @Q1). Mining
capex jumps ($\Delta\ln i^B$ +0.669% @Q2) but the household arc is faint. Three estimated facts
carry the diagnosis of *why* the domestic-demand transmission is muted:

1. **The mining supply chain is thin, rate-insensitive and ~70% foreign-owned.** Mining investment
   does not respond to the domestic rate ($\sigma_{ibm}=0$, estimated and dropped: long-rate
   $t=-0.76$); a price rise cannot push output above capacity in the short run ($\psi_{qm}=0$, the
   supply-constrained leg); and the foreign-ownership share $\phi_{fo}=0.70$ leaks the windfall
   abroad. The transmission runs through the mining-capacity (investment) channel, not household
   real income.
2. **The household terms-of-trade income channel is present but tiny.** The old paper recorded this
   channel as *dead* ($\lambda_{toti}=0$); it has since been rebuilt as Option A — the commodity
   windfall reaches household property income through the observed price level,
   $\alpha_{prop,com}\,pcom^{level}/100$ with $\alpha_{prop,com}=0.01$ inside the property-income
   gap (consumption chapter). The faithful framing is "present and empirically tiny, because mining
   profits are largely foreign-owned", not "dead".
3. **The fiscal windfall is not recycled procyclically.** The resource-CIT/royalty flow
   ($rev^{res}_{gap}=\chi_{cit}\,pcom^{level}+\chi_{roy}\,pcom^{level}_{-1}$, with $\chi_{cit}=0.011$,
   $\chi_{roy}=0.009$ pp-GDP per pp of the commodity level, *calibrated* to Treasury/PBO revenue
   sensitivities) feeds the live budget balance $b_G$, so a boom improves the public balance; but
   discretionary government spending does not respond procyclically. The windfall is therefore saved
   through the public balance rather than spent.

The asymmetry worth flagging is that a boom is *simultaneously* inflationary (via the food and
energy CPI sub-indices, §18.2) and expansionary (via mining capacity), but barely touches household
real income — the offsetting AUD appreciation does not reach the consumer because consumer-level
ERPT is low (§18.2). The result is robust to the 2026 trend/cycle refactor of the commodity block:
the observed price level now error-corrects to a permanent trend ($pcom^{bar}$, driven by the
permanent terms-of-trade shock `eps_tot_perm`) at the slow speed $\lambda_{pcom}=0.10$ (half-life
~6.6q), and mining investment is a *forward-looking* PAC (a frozen belief-VAR in production/HYBRID,
the analytic discounted-future-growth form in full-MCE), but the household muting survives intact.

### 18.2 ERPT asymmetry: fast at the border, low at the consumer

The single best-known Australian price fact — low pass-through of the exchange rate to consumer
prices — is, in AU-PAC, located *downstream of the dock* rather than at it. Each demand deflator
error-corrects toward an FX-bearing cointegrating *price level* in a two-step Engle–Granger
specification: step one fits the long-run level, step two the short-run adjustment speed. This is
the FR-BDF/wp1044 architecture, mapped onto AU-PAC's pure-gap manifold by carrying the nominal FX
and foreign-price *levels* as off-manifold backward random walks (the prices chapter). A permanent
+1$\sigma$ depreciation (`eps_e_perm`) passes through to the following price levels at Q200, where
the real economy has returned to its steady state (Table 18.1).

**Table 18.1 — Permanent exchange-rate pass-through by price level (@Q200, `eps_e_perm` +1σ)**

| Price level | Pass-through @Q200 |
|---|---|
| Import, non-energy ($p^{M,ne}$) | **0.571** |
| Energy import ($p^{M,e}$) | **0.805** |
| Export ($p^{X}$) | **0.688** |
| VA price, non-mining ($p^{Q}_{nm}$) | **0.025** |
| Consumer ($p^{C}$) | **0.143** |

Real neutrality is confirmed ($\ln Q$, $s^{gap}$, $\hat y^{au}$ all return to $\approx0$ at Q200).
Border pass-through is fast and near-complete — import 0.571, energy 0.805 (oil-dominated), export
0.688 — while pass-through is genuinely *low* only at the **consumer** level (**0.143**, via the
$\omega_{pc}=0.2162$ import weight in core consumer inflation) and on **domestic value added**
(0.025, the $\theta_{rer}=0.0067$ VA-price↔real-RER speed). This carries the documented stylised
fact of low *consumer-price* ERPT without the earlier model's pathology of zero *border*
pass-through (the old reduced-form $\beta_{pm}\,\hat s$ flow term had estimated with a perverse
$-8.59$ OLS sign). The asymmetry is the mechanism behind the §18.1 muting: the AUD appreciation in a
boom barely lowers consumer prices and so delivers little real-income gain.

**Estimation honesty.** The Engle–Granger ADF statistics on the cointegrating residuals are
borderline for all four AU-estimated ECMs ($-1.54$ to $-2.77$ against the conventional $-3.4$
threshold), because the ~55-year foreign-price trend prevents Australian data from separating the
long-run weights cleanly. The model therefore *imposes* the FR-BDF long-run cointegrating weights
($\beta_0=0.44$ import, $w_{px,va}=0.32$ export, $\omega_{pc}\approx0.23$ consumption, $\alpha_{pg}
=0.54$ government) and *estimates* only the load-bearing ECM speeds and short-run pass-throughs
(Table 18.2) — all strongly significant except the borderline export speed, retained under the
OLS-over-calibration convention.

**Table 18.2 — The AU-estimated FR-BDF two-step ECMs**

| Deflator | SR pass-through | ECM speed | Sample / N | Status |
|---|---|---|---|---|
| Import, non-energy | $b^{sr}_{pm}=0.549$ ($t=-15.1$, $\Delta pcm^{aud}$) | $-0.0255$ ($t=-2.27$) | 1970Q2–2025Q4, $T=223$ | estimated speeds/SR; LR imposed |
| Export | $b^{sr}_{px}=0.557$ ($t=27.3$, best-identified in block) | $-0.0347$ ($t=-1.53$, insig.) | 1982Q3–2025Q4, $T=174$ | estimated; LR renormalised |
| Consumption | — | $b_{ECM,pc}=0.089$ ($t=9.55$) | 1980Q1–2025Q4, $T=184$ | estimated; LR imposed |
| VA price ↔ real RER | — | $\theta_{rer}=0.0067$ ($t=5.04$) | 1970Q2–2025Q4, $T=223$ | estimated speed |

### 18.3 Variable-rate mortgage transmission

Australia's predominantly variable-rate mortgage market creates a structurally distinct household
cash-flow channel. The mortgage lending rate reprices toward a **blended anchor that is ~88% the
cash rate** (monetary chapter):

$$i^{LH}_t = \rho_{LH}\,i^{LH}_{t-1} + (1-\rho_{LH})\bigl(\omega_{LH}\,i^{au}_t + (1-\omega_{LH})\,i^{10Y}_t + spread_{LH}\bigr) + \varepsilon^{LH}_t, \tag{18.1}$$

with $\omega_{LH}=0.8829$ — the cash leg estimates significant ($t=3.21$) while the 10-year leg is
insignificant ($t=0.50$), confirming that Australian standard variable rates reprice off the cash
rate, not the bond curve — $\rho_{LH}=0.7996$ ($t=20.7$, $R^2=0.95$, $N=127$) and a sample-mean
spread $spread_{LH}=0.685$ %/q (~2.7% annual). An earlier 10-year-only anchor had left this channel
structurally dead: a 100bp tightening moved $i^{LH}$ by only ~0.001 (the long rate barely moved). The
re-anchored rate is the head of the AU-specific cash-flow complex, driving the endogenous
debt-service ratio, housing investment and house prices: in the headline 100bp tightening it pulls house
prices down ($ph^{gap}$ −1.252% @Q7), the leverage and turnover gaps down ($d2y^{gap}$ −0.181%
@Q9, $to^{gap}$ −0.699% @Q7), net-equity wealth down ($wealth^{gap}$ −0.809% @Q15)
and housing investment down ($\Delta\ln i^H$ −0.229% @Q4). This variable-rate cash-flow channel
is the most distinctively Australian feature of the transmission mechanism and is shared in emphasis
only with MARTIN among the comparators (§18.7).

### 18.4 The commodity-currency channel and the permanent Dutch-disease RER trend

The real exchange rate, previously a pure UIP relation, carries two resource-exporter additions (FX
chapter). A *transitory* commodity-currency leg enters the stationary gap,
$s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$, so that a boom appreciates the AUD; the loading
is calibrated small ($\beta_{s,tot}=0.0003$) once the UIP channel is restored ($\alpha_{s,uip}=
0.0185$, Fix-C), to avoid double-counting the monetary-reaction appreciation. The reduced-form
commodity-currency elasticity behind it ($+0.0624$, $t=3.10$, $N=175$) is significant; the small live
loading is the deliberate de-double-counting choice.

The substantive 2026 addition is a *permanent* **Dutch-disease RER trend**,

$$\bar s_t = -\theta_{rer,com}\,\overline{pcom}_t, \qquad \theta_{rer,com}=0.107, \tag{18.2}$$

estimated as the cointegrating-levels elasticity between the log trade-weighted index and the log
commodity-price level ($t=6.7$, $N=175$). A permanent commodity-price rise drives a permanent real
*appreciation* ($\bar s<0$ in the model's depreciation-up sign convention). The key
Blanchard–Kahn-safety choice is that this trend enters *only* the I(1) export/import level targets and
nominal FX `e_level` — never the stationary $s^{gap}$ or any growth equation (the reverted attempt to
route it through $s^{gap}$ blew up the moments, `check_moments` $s^{gap}$ 49×). A permanent
terms-of-trade shock (`eps_tot_perm`, scale 10.0) is thus real-neutral on the GDP *level* ($\hat
y^{au}$ +0.125% @Q12, reverting to $\approx0$) but leaves a permanent RER shift ($s^{gap}$ peaks
**+1.890% @Q12** and settles at a small permanent appreciation, +0.034% @Q400): the Dutch disease
shows as a permanent *relative-price* movement, not a permanent output loss. This is the
resource-exporter content closest in spirit to the Chen–Rogoff / RBA terms-of-trade–RER literature
and to PEER-A's input-output competitiveness, but AU-PAC routes the *permanent* trend through the level
targets only, which neither FR-BDF (a closed-ish euro-area design) nor ECB-MC carries.

### 18.5 Endogenous monetary policy

AU-PAC's short rate is set endogenously by an RBA Taylor rule, closing the stabilisation loop
demand shock → activity gap → rule → cash rate → demand. The rule responds — following MARTIN
and the RBA's dual-mandate framing — to the **unemployment gap, not the output gap** (the B1 swap):

$$i^{gap}_t = \lambda_i\,i^{gap}_{t-1} + (1-\lambda_i)\bigl(\alpha_i\,\pi^{au}_{gap,t-1} - \beta_u\,u^{gap}_{t-1}\bigr) + \varepsilon^i_t, \tag{18.3}$$

with heavy smoothing $\lambda_i=0.9576$, inflation weight $\alpha_i=0.3001$, and unemployment-gap
weight $\beta_u=64.4$. The value 64.4 is a units rescale (×100) of the Okun-equivalent intent 0.644:
$u^{gap}$ is fraction-class (0.01 = 1pp) while $i^{gap}$ and $\pi^{au}_{gap}$ are percent-class, so the
raw 0.644 operated at only ~1/100 of the intended strength (effective ~2.6bp p.a. per 1pp); 64.4
restores the intended ~0.644 %/q per 1pp unemployment gap (MARTIN-class). The legacy output-gap loading $\beta_i=0.0837$ is retained-but-unused.
The realised rate is $i^{au}=i^{gap}+\bar\iota$. A 100bp tightening (`eps_i`, scale $\approx2.26$)
lowers the output gap to **−0.339% @Q7** and appreciates the AUD ($s^{gap}$ **−0.624% @Q6**), moving
CPI only −0.058 %/q and the wage −0.106 %/q (the comparatively flat AU CPI-direct Phillips, now
correctly attributed to the *direct* slack channel rather than to an artifact of the wage-Phillips
slope). Real GDP $\ln Q$ troughs at **−0.367% @Q8**. Long-run monetary neutrality holds: all
cyclical and inflation variables revert to $\approx0$ (yhat_au end −0.005%), real levels more slowly
thereafter, with no permanent hysteresis ($\lambda_{hyst}=0$).

The wage channel that carries this slack response is empirically anchored. Since the 2026 switch of
the wage measure to average earnings per employee (AENA), the wage-Phillips slope on the present-value
unemployment gap is $\kappa_w=351.7$ *on the fraction-class PV scale*, with own-lag persistence
$\lambda_w=0.356$ and CPI-indexation weight $\gamma_w=0$ (both re-estimated on AENA; CPI indexation
came out insignificant/wrong-signed and was zeroed, so $\kappa_w$ carries the whole nominal slack
response). The large numeral is a units artifact of the PV rescale — the *effective* wage response is
$\approx$0.644 %/q per 1pp unemployment gap, the same Okun-equivalent order as the policy rule.

Two regime-dependent features are themselves results. First, the term structure carries the Fix-C
repair: the *belief* rate feeding the long-rate present value is a monotone AR(1) at $a_{1,i}=0.85$
(the legacy $\lambda_{i,belief}=0.1$ "detune" is retired) with a normalised forward-UIP weight, which
partially repairs a near-dead long rate (in the headline 100bp tightening $i_{10y}$ peaks +0.019 @Q2
and moves −0.015 in the late tail @Q15, up from $\approx0$). The dual persistence — live rule 0.9576 versus belief 0.85 — is load-bearing and
disclosed: it is a deliberate departure from the FR-BDF belief–live-consistency convention, made to
keep the $i^{gap}\to pv_{i,uip}\to s^{gap}\to$ trade $\to\hat y\to$ Taylor resonance bounded. Second,
the regime ordering of the gap trough: VAR **−0.339% @Q7** < full-MCE
**−0.378% @Q6** < HYBRID **−0.386% @Q7** — the forward *financial* jumpers amplify transmission, while
full MCE's additional forward real-side channels partially offset it (look-through), landing between
VAR and HYBRID — the same regime pattern FR-BDF reports. The production model stays
VAR.

Optimal-control and floors (forecast use). Beyond the estimated rule, the forecasting harness carries
an **optimal-control cash-rate path** (mode 3): a finite-horizon linear-quadratic problem minimising
$L=\sum\beta^{h-1}[w_\pi\pi^{gap2}+w_y\,act^{gap2}+w_{\Delta i}\Delta i^2+w_i\,i^{gap2}]$ (FRB/US
baseline weights 1,1,1,0 on inflation, the **unemployment** gap and the rate change), with a
closed-form interior optimum $e^*=-Q^{-1}c$ on the Taylor-shock deviation $e$ and the effective lower
bound imposed as a bound-constrained QP. The same solve carries an **unemployment floor** as a second
inequality — the mirror of the ELB (it binds in booms, the ELB in busts) — enforced over a medium-term
window because policy moves the *outcome* $u$ only with a lag. Both extensions are default-off and do
not touch the estimated model; they are documented here because the loss weights are the same
dual-mandate objects (inflation, the unemployment gap) as the policy rule, and an OccBin prototype
shows they deliver genuine *state-dependence* (the same shock gives different $u$ responses by distance
from $u^*$: near full employment the floor binds and excess demand is absorbed into vacancies, §18.7).

### 18.6 The United States as foreign bloc

AU-PAC is a small open economy with a deliberately **minimal single foreign bloc: the United
States** (foreign/RoW chapter). Four exogenous processes supply the rest-of-world drivers — the US
output gap $\hat y^{us}$ (AR(1), $\lambda_{q,us}=0.806$, the global-demand proxy), US inflation
($\lambda_{\pi,us}=0.653$ gap plus a slow anchor), the US policy and neutral rate (a stylised
two-parameter Taylor rule, $\alpha^{us}_i=\beta^{us}_i=0.5$, plus a persistent anchor), and an I(1)
world-demand trend $\ln wdr$ growing at the BGP rate. The bloc plugs into the domestic model through
five clean seams: the AU−US rate differential and PPP leg into $s^{gap}$; world-demand cointegration
into exports; world-demand rationing into mining ($\psi_{qm,wd}=0.1987$ on $\hat y^{us}_{t-1}$,
$t=2.21$); international-education demand into non-market; and the activity proxy into commodity
prices. The bloc is **monetary-policy-exogenous**, so the domestic monetary IRF is bit-identical with
or without it.

The AU-specific twist is that the *price* world-demand signal is carried by **China, not the US**:
in the commodity-price law the China industrial-production gap is the significant driver
($b^{cn}_{pcom}=1.0014$, $t=3.22$) while the US activity leg is insignificant ($b^{us}_{pcom}=0.29$,
$t=0.86$, kept verbatim). A 1pp foreign-demand shock (`eps_q_us`, scale 0.90) is mildly expansionary
($\hat y^{au}$ +0.042% @Q4) and *appreciates* the AUD ($s^{gap}$ −0.531% @Q17; model sign: $s$ up $=$
depreciation) — the external-demand trade legs outweigh the US-rate UIP differential. The US stands in for "world" because AU has no
direct observables for the wp1044 euro-area-foreign components and the AU-relevant world-demand signal
is China-borne; there are no competitor-price indices and no bilateral trade flows, unlike ECB-MC's
trade-weighted multi-partner external block.

### 18.7 Comparison with the template lineage and the AU model suite

**The template lineage (FR-BDF / wp1044 / ECB-MC / ECB-BASE).** AU-PAC is a faithful PAC-tradition
port that Australianises the supply side and the external block. The consumption ECM/forward
expectation, the two-step ERPT deflators, the term structure, the forward UIP, and the bank lending
rate are direct ports of FR-BDF's blocks; the wealth-in-target consumption restructure, the
three income sources (labour/transfer/property → `DIN`), the composite net-worth `TWR=FWN+HWN`, and
the stock-flow-consistent saving identity `GSN=DIN−CON` are ECB-MC `DE_HH_OCOR` renderings. AU-PAC
*matches* ECB-MC by demoting the direct real-rate Euler in consumption ($\alpha_{c,r}=0$) — ECB-MC
carries no such term, and this demotion is what de-amplifies AU's full/hybrid MCE — and follows
ECB-(RE)BASE in normalising the forward-UIP cumulant to a discounted *average* rate gap
($(1-\beta_{uip})$ prefactor, $\beta_{uip}=0.92$). AU-PAC *diverges* in five disclosed ways: (i) a pure
gap/deviation representation with off-manifold random-walk price levels (FR-BDF cointegrates in
levels); (ii) the *additive* gap form of the consumption target rather than ECB-MC's
income-minus-wealth degree-1 normalisation (every AU term is already a detrended SS-zero gap, so the
subtraction would flip the wealth sign); (iii) the belief rate detuned from the live rule (§18.5); (iv)
imposed long-run deflator weights where AU EG-ADF statistics are borderline (§18.2); and (v) the
resource-exporter additions (mining ratchet, commodity-currency, Dutch-disease RER trend, China
world-demand) that have no single-sector euro-area counterpart. The headline transmission — a 100bp
tightening trough of $\hat y^{au}$ −0.339% — sits in the central-to-lower part of the family range,
deliberately dimensionally honest.

**The Australian model suite.** Table 18.3 records the qualitative comparison. AU-PAC agrees on
*signs* with all four AU peers across monetary, foreign-demand and cost-push shocks, and on the
commodity *muting* with the RBA-DSGE finding (a roughly half-size GDP response, a flat Phillips, and
inert mining). Three structural levers drawn from peer AU models were tested on Australian data as
hypotheses rather than imposed: rate-sensitive mining investment (the PEER-B Tobin's-q lever) was
**rejected** (mining capex is rate-insensitive, long-rate $t=-0.76$); a separate resource-export RER
elasticity was **not warranted** (Australian resource volumes are price-taking and capacity-bound);
and decreasing returns to mining capital were implemented **the PEER-A way** — no explicit fixed
factor, a CES capital share below one ($\kappa_{qk,m}=0.51$; the levels elasticity estimates
$k_K=0.514$, $t=18.6$) plus the labour-supply/efficiency leg and a 4–16q time-to-build (front-loaded
gamma decay from a 4q mode, mean lag ~7.8q) cross-checked against the PEER-A 6–7q anchor. The one place
AU-PAC adopts PEER-A's faster machinery is the Tobin's-Q capital-stock accelerator in non-mining
investment ($\lambda_{kacc}=0.05$), calibrated small.

**The labour-market / vacancy block — a direct PEER-A port.** AU-PAC originally carried *no* vacancies
or matching: unemployment was a pure linear accounting identity with no floor. A gated block now adds
one, motivated directly by the PEER-A author's advice that an *unmet-labour-demand* margin is needed so
that excess demand adjusts properly and the unemployment rate cannot go negative in large simulations.
Two variants exist; the **default is the PEER-A buffer-stock (variant 2)**, chosen because an initial
DMP/matching variant (variant 1) produced a counter-cyclical vacancy sign and a ringing feedback.
PEER-A structures vacancies completely differently from a matching model: it has an **equilibrium
vacancy rate $v^*$** (a *logistic trend* consistent with $u=u^*$) and defines **labour demand =
employment + net vacancies** (its `NEBD = NEBT + (nv − rvast·nlf/100)` identity), so near full
employment excess demand shows up as vacancies rather than jobs — a buffer that damps
employment/unemployment volatility. There is **no explicit matching function**; job-finding is
implicit through long-term-unemployment (LTU) exit rates. AU-PAC's variant 2 ports exactly this:

- an equilibrium vacancy-rate gap tied to the NAIRU, $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$;
- vacancies as *unmet demand* = desired minus filled employment,
  $v^{gap}=vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})+\varepsilon_v$ — the PEER-A
  "labour-demand-via-an-identity" form, not a vacancy regressor;
- a filling-rate gap $q^{gap}=-\xi_{match}\theta^{gap}$ that (when activated) buffers hiring.

The slope $b_{ev,slope}=0.188$ (se 0.009) and buffer scale $\kappa_{buf}=4.13$ ($t=3.3$; ex-COVID
6.44) are estimated against ABS 6354 job vacancies (via OECD/FRED, the ABS SDMX API being unreachable)
and ABS 6202 employment over 1993Q1–2023Q4; the matching elasticity $\xi_{match}=0.50$ is calibrated
(Petrongolo–Pissarides). The block is **recursive at its default activation knobs**
($\kappa_\theta=b_{fill,n}=0$): it feeds nothing back, so the core model is **bit-identical** to the
pre-block version in every regime (verified: `check_bk` 0/1/2 PASS, monetary IRF unchanged, estimation
vintage reproduced exactly), adding only the vacancy/tightness/convex-$u$ diagnostic objects. Turning
the buffer on with a small positive $b_{fill,n}=0.10$ halves the +100bp monetary unemployment response
at order 1 (0.39→0.18 pp), smoothly. Honesty note: the reduced-form filling coefficient (−1.51) is
*procyclicality*, not the structural friction, and is deliberately **not** plugged in — the buffer is
disclosed as identified only up to the calibrated activation knob without matching-flow data. This
block is the mechanism behind the state-dependence flagged in §18.5.

**Table 18.3 — AU-PAC versus the Australian model suite**

| Feature | RBA-DSGE (RDP 2015-07) | MARTIN | PEER-B | PEER-A | AU-PAC |
|---|---|---|---|---|---|
| Expectations | rational (DSGE) | adaptive/backward | model-consistent | adaptive ($\approx$AU-PAC VAR) | VAR prod / HYBRID / full-MCE |
| Taylor-rule activity arg | output gap | unemployment gap | output gap | U−NAIRU wage Phillips | **unemployment gap** ($\beta_u=64.4$) |
| Monetary GDP sign/size | − , ~½ GDP | − | − | − | − , $\hat y^{au}$ −0.339% @Q7 |
| Phillips slope (CPI-direct) | flat | flat | — | cost-plus | flat; wage channel carries slack ($\kappa_w=351.7$, eff. $\approx$0.64) |
| Mining inv. rate-sensitivity | inert | — | Tobin's-q (rate-sensitive) | rate-insensitive | **rejected** ($\sigma_{ibm}=0$) |
| Mining decreasing returns | — | — | fixed factor | CES cap-share <1 | **PEER-A way** ($\kappa_{qk,m}=0.51$, $k_K=0.514$) |
| Variable-rate mortgage channel | — | emphasised | — | emphasised | **$\omega_{LH}=0.88$ cash-anchored** |
| Vacancies / labour-market buffer | — | — | matching | **$v^*$ + labour demand = emp + net vacancies (no matching fn)** | **PEER-A buffer-stock ported** (variant 2 default) |
| Commodity→domestic demand | weak/muted | — | ToT-driven | I-O competitiveness | **muted** ($\hat y^{au}$ +0.203% @Q36) |
| Dutch-disease RER trend | — | — | — | I-O RER level | **permanent $\bar s=-0.107\,\overline{pcom}$** |
| Foreign bloc | — | — | EA/world | trade-weighted | single US bloc; China prices |

Three comparisons deserve emphasis. First, the **commodity transmission** signs agree with RBA-DSGE
(RDP 2015-07): both find monetary signs correct at about half the GDP response, a flatter Phillips
curve than the textbook, and largely inert mining — and AU-PAC adds the explicit household-channel
diagnosis (foreign ownership, low consumer ERPT, unrecycled fiscal windfall) that explains *why*.
Second, the **variable-rate mortgage** cash-flow channel is the AU feature AU-PAC shares in emphasis
with MARTIN but renders more granularly — the endogenous debt-service ratio, leverage,
turnover and net-equity wealth complex (housing chapter) is best-in-class among the comparators; no
reference model carries mortgage turnover or mortgage-equity-withdrawal, and only PEER-A separates a
single housing-wealth aggregate. Third, the **vacancy/Beveridge** block is a rare case of AU-PAC
importing an PEER-A *structure* wholesale rather than a coefficient: the buffer-stock "labour demand =
employment + net vacancies" identity is exactly PEER-A's, and is the AU peer feature AU-PAC follows most
literally.

**Limitations and honesty.** The household commodity channel is faithfully *small*, not zero, but the
loading ($\alpha_{prop,com}=0.01$) rests on a weak/insignificant ABS estimate — the AU
foreign-ownership mute is real but the precise magnitude is poorly identified. The commodity-currency
loading $\beta_{s,tot}$ is held at a calibrated working value rather than pinned to its (significant)
data point, to avoid double-counting the UIP appreciation. The deflator long-run weights are imposed
under borderline cointegration. The belief–live rate detune buys bounded resonance at the cost of a
still-partial term-structure repair ($i_{10y}$ response repaired but not fully). The vacancy buffer is
identified only up to a calibrated activation knob absent matching-flow data. And the European
reference-model gap audit (the W1–W9 work packages) covered FR-BDF/ECB-MC/ECB-BASE but did not
systematically cover the AU peers MARTIN/peer AU models, so the comparison in Table 18.3 is on signs and
structure, not on a like-for-like estimated-IRF benchmark. These are disclosed deliberately: the
model's credibility rests on naming what is imposed, what is calibrated, and what the data weakly
identifies.

## 19. Conclusion

This paper has presented AU-PAC, a semi-structural macroeconomic model of the Australian
economy in the FR-BDF / ECB-BASE tradition (Lemoine et al. 2019, wp736; Dubois et al. 2026,
wp1044; Angelini et al. 2025, ECB-MC). It combines polynomial-adjustment-cost (PAC) behavioural
blocks that error-correct toward cointegrating targets with expectations supplied either by an
insulated belief companion (the production VAR regime) or by genuine forward recursions (the
HYBRID and full-MCE regimes). The contribution is not a new estimation method but a faithful
port of a mature euro-area architecture onto the supply side and external structure of a small,
open, net-commodity-exporting economy — and the discipline of saying, block by block, what is
estimated, what is imposed from theory, and what is calibrated because the ~55-year Australian
sample cannot identify it.

This concluding chapter does three things. §19.1 states what AU-PAC contributes. §19.2 collects
the central substantive findings developed across the body — muted commodity transmission,
the downstream exchange-rate-pass-through (ERPT) asymmetry, the wealth/income consumption arc,
the four-margin labour-supply coherence, and the buffer-stock labour-market floor that keeps
unemployment non-negative. §19.3 sets out the limitations the model discloses
rather than conceals. §19.4 gives the directions that follow. Except where a regime comparison is
stated explicitly, every number repeated here is the value from the **VAR (REGIME=0, production)**
regime — the backward-VAR expectation configuration the model ships by default; the two forward
configurations are **HYBRID (REGIME=2)** and **full-MCE (REGIME=1)**. The units doctrine of §3
applies (real quantities and gaps in percent, ×100; inflation and rates in percent/quarter, ×1),
and every impulse states its shock size.

### 19.1 What AU-PAC contributes

AU-PAC's contribution is a three-way join that the reference family does not carry in one model.
First, it Australianises the FR-BDF supply side into a **five-way gross-value-added partition**
(mining, non-mining market, non-market public, ownership of dwellings, agriculture; shares
summing to unity), with the full nonlinear-CES PAC engine on the non-mining-market workhorse and
thinner supply or statistical-trend blocks on the other four, closed by the **F2
gap-as-residual** flip $\hat y^{au}_t = \ln Q_t - \ln Q^N_t$ that ties the bottom-up production
aggregate to the expenditure side. Second, it carries the **ECB-MC household income-and-wealth
arc** — a wealth-anchored cointegrating consumption target, three income sources, and a
stock-flow-consistent saving→wealth loop — alongside a granular Australian **housing
credit/transaction complex** (variable-rate mortgage repricing, endogenous debt-service ratio,
leverage, turnover, stamp duty and ownership-transfer costs, net-equity wealth) that is
best-in-class among the comparators. Third, it adds resource-exporter content with no
single-sector euro-area counterpart: a commodity-currency channel, a **permanent Dutch-disease
real-exchange-rate trend** routed through level targets only, forward-PAC mining investment with
a full commodity trend/cycle decomposition, and China (not the US) as the world-demand price
signal. The whole is a pure gap/deviation system — no numerical steady-state solve
($\max|\text{static residual}| = 4.4\times10^{-16}$), long-run neutral by construction
($\lambda_{hyst}=0$), and gate-passing in all three expectation regimes (VAR backward,
$\max|\mathrm{eig}(T)|=1.0$; HYBRID $n_{\exp}=3$, $\max|\mathrm{eig}|=1.0875$; full-MCE
$n_{\exp}=11$, $\max|\mathrm{eig}|=2.058$). The compiled model has **405 endogenous variables,
92 exogenous shocks, and 668 parameters**.

The headline transmission case is moderate and money-neutral: a 100 bp cash-rate tightening
($\varepsilon^i$, scale $0.25/\sigma\approx2.26$) troughs the output gap at **−0.339% @Q7** and
real GDP at **−0.366% @Q8**, appreciates the AUD ($s^{gap}$ **−0.624% @Q6**), and lowers consumer
prices only −0.074 %/q ($\pi_c$ trough @Q4), with all levels reverting to $\approx$0 by Q200. A
result in its own right is the regime ordering of the output-gap trough —
**VAR (−0.339%) $\prec$ full-MCE (−0.378%) $\prec$ HYBRID (−0.386%)** — in which the forward
*financial* jumpers amplify transmission while the full-MCE real-side look-through partially
offsets it. On the hybrid-versus-MCE axis this is the *same* pattern as FR-BDF (hybrid deepest,
MCE shallower); the residual difference is that AU-PAC's full MCE stays deeper than its backward
VAR — the real-side look-through is too weak to overturn the financial amplification, because
consumption error-corrects to an output-driven target and the one forward income object reaches
output only weakly — whereas FR-BDF's MCE falls below its VAR. The production model nonetheless
ships the VAR regime byte-identically, the documented ECB-BASE default.

### 19.2 The central findings

**Muted commodity transmission to domestic demand.** Australia is a net commodity exporter, so
the terms of trade are textbook the dominant driver of the cycle. AU-PAC reproduces the
*direction* but finds the transmission to *domestic demand* genuinely weak — a substantive
result, not a residual error. A 10% commodity boom ($\varepsilon^{pcom}$, scale 1.54) raises real
GDP only **+0.552% @Q42** on a slow capacity-driven climb (the output gap peaks at only
$\hat y^{au}$ **+0.203% @Q36**), with the gap *dipping* negative early ($\hat y^{au}$
**−0.081% @Q9**, demand lagging the supply build), an inflationary impact ($\pi_{au}$
+0.112 %/q @Q1, $\pi^Q$ +1.409 ann.pp @Q1), a sharp AUD appreciation ($s^{gap}$ **−4.146% @Q13**),
and a mining-capex jump ($\Delta\ln i^B$ +0.669% @Q2). The household arc is faint (property income
+0.359% @Q36, $\ln C$ via wealth small). Three estimated facts carry it: the mining
supply chain is thin, rate-insensitive ($\sigma_{ibm}=0$) and ~80% foreign-owned
($\phi_{fo}=0.70$, so the windfall leaks abroad); the household terms-of-trade income channel is
present but tiny (the rebuilt Option-A leg, $\alpha_{prop,com}=0.01$ on $pcom^{level}$ — "present
and empirically small," not the earlier draft's "dead"); and the fiscal windfall is saved rather
than spent (corporate-tax revenue loads on the commodity gap, $\chi\approx0.24$, $t=3.8$, but
discretionary spending does not, $t=-1.1$). This agrees in sign and roughly-half-size with
RBA-DSGE (RDP 2015-07), and AU-PAC adds the explicit *why*.

**Downstream-of-the-border ERPT asymmetry.** The best-known Australian price fact — low
pass-through of the exchange rate to consumer prices — is located in AU-PAC *downstream of the
dock*, not at it. A permanent +1σ depreciation ($\varepsilon^{e\_perm}$) passes through at Q200
**0.571** to non-energy import prices, **0.805** to energy imports, and **0.688** to export
prices — fast and near-complete at the border — but only **0.143** to consumer prices (via the
$\omega_{pc}=0.2162$ import weight) and **0.025** to domestic value-added prices (the
$\theta_{rer}=0.0067$ VA-price↔real-RER speed). The result is real-neutral ($\ln Q$, $s^{gap}$,
$\hat y^{au}$ revert to $\approx$0). This carries the documented low-*consumer*-ERPT stylised fact
without the earlier model's pathology of zero *border* pass-through, and it is the mechanism
behind the commodity muting: the AUD appreciation in a boom barely lowers consumer prices and so
delivers little real-income gain.

**The wealth/income consumption arc.** The household block was restructured most heavily of all,
placing wealth and three income sources in the I(1) cointegrating target (the ECB-MC `DE_HH_OCOR`
form) so that wealth carries a genuine long-run marginal propensity to consume, with the
permanent-income elasticity restored to its ECB unit-elastic value ($a_{c,yh}=0.419$, replacing
the earlier 0.10 that was wrongly thought to break Blanchard–Kahn) and a stock-flow-consistent
saving→wealth loop closing the balance-sheet identity. The arc is live but modest, consistent
with weak-but-present Australian wealth-MPC estimates: a house-price shock ($\varepsilon^{ph}$,
$1\sigma=0.0162$) traces $wealth^{gap}$ **+0.66% @Q6** → $\ln C$ **+0.21% @Q9** → $\ln Q$ **+0.071%
@Q4**, and a +1 pp stamp-duty rise capitalises into house prices with the opposite sign (house
price −1.72%, wealth −0.74%, $\ln C$ −0.37% @Q24). No reference model carries mortgage turnover or
mortgage-equity-withdrawal, and only PEER-A separates a single housing-wealth aggregate.

**Labour-supply coherence.** The four-margin **effective labour supply** — population,
participation, hours, and the NAIRU entering through the employment-rate factor $(1-u^*)$ — makes
the model coherent under permanent supply shocks, the test the growth-neutral PAC construction
exists to pass. A permanent +1% population raises GDP exactly 1:1 (**+0.991%**, per-capita $\approx$0,
no employment double-count and no spurious Okun/rate response); a −1 pp NAIRU lifts GDP
**+1.05%** through effective supply (the additive NAIRU shifter and the wage-Phillips $u^*$ leg
both removed); +1% trend hours gives exactly **+1.000%**; and, with Harrod-neutral
labour-augmenting productivity ($k^*\to0$), a +1 s.d. TFP innovation reaches GDP $\approx$1:1
(**+1.068%**) rather than over-accumulating capital. These four margins anchor the supply side
without disturbing the nominal block.

**A labour-market buffer that stops unemployment going negative.** The most recent structural
addition equips what had been a pure linear unemployment accounting identity with a
vacancy/matching layer, on the PEER-A author's advice that unmet labour demand should adjust
properly and that measured unemployment must not be allowed to fall through zero. The default
variant is an PEER-A-style **buffer-stock** (`BEVERIDGE=2`): an equilibrium vacancy rate that
moves with the NAIRU ($vstar^{gap}=-b_{ev,slope}\,u^{*gap}$, $b_{ev,slope}=0.188$), vacancies as
unmet labour demand ($v^{gap}=vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})$, $\kappa_{buf}=4.13$,
$t=3.3$), a Cobb–Douglas job-finding/filling split ($\xi_{match}=0.50$ calibrated,
Petrongolo–Pissarides), and a convex measured-unemployment level floored at zero
($u_{meas}^{bev}=nairu_{rep}\exp(100\,u^{gap}/nairu_{rep})$). Its slopes are estimated against ABS
vacancies (6354), unemployment and employment (6202/6354), 1993Q1–2023Q4
(`results_beveridge.txt`); a DMP search-and-matching variant (`BEVERIDGE=1`) is available. Crucially
the block is **recursive at its activation knobs' default of zero** ($\kappa_\theta=b_{fill,n}=0$):
it feeds nothing back into wages or employment, so the core model is **bit-identical** to the
pre-block version in every regime (all three gates pass, the monetary IRF is unchanged, the
estimation vintage reproduces exactly) and it ships as a set of diagnostic vacancy/tightness/convex-$u$
objects until a knob is turned on. The one loading it *cannot* identify is stated plainly: the
filling→employment friction $b_{fill,n}$ is held at $0$ because the reduced-form
$\Delta\ln E$-on-$q^{gap}$ coefficient is procyclicality (slack coincides with downturns), not the
structural friction, and matching-flow data to separate them are unavailable.

### 19.3 Disclosed limitations

The model's credibility rests on naming what it cannot cleanly identify. **Borderline
cointegration:** the Engle–Granger ADF statistics on all four AU-estimated deflator ECMs are
borderline (−1.84 to −2.77 against the conventional −3.4 threshold), because the ~55-year
foreign-price trend prevents the data from separating the long-run weights; AU-PAC therefore
*imposes* the FR-BDF cointegrating weights and *estimates* only the load-bearing ECM speeds and
short-run pass-throughs — strongly significant except the borderline export speed, retained under
the OLS-over-calibration convention. **Calibration wedges:** the household commodity loading
($\alpha_{prop,com}=0.01$) rests on a weak/insignificant ABS estimate; the commodity-currency
loading $\beta_{s,tot}=0.0003$ is held at a calibrated working value, well below its large,
significant data point ($+0.107$, $t=6.7$), deliberately to avoid double-counting the UIP
appreciation; the belief–live policy-rate detune (live $\lambda_i=0.9576$ versus belief
$a_{1,i}=0.85$) buys bounded resonance at the cost of a still-*partial* term-structure repair
($i_{10y}$ moves only −0.015 @Q15 in the headline tightening); and several slow-moving labour-supply
trends are calibrated against RBA/Treasury anchors rather than freshly estimated. **Offline
levels steady state:** the model runs in pure deviation form, so its balanced-growth *levels* and
great ratios are reconstructed offline rather than solved in-model — the native trending-target
(`dl`) solve remains upstream-blocked, and the `ll`→`dd` conversion infrastructure is built
bit-identically but not yet turned on. **The $\alpha_k$ gross-vs-net wedge:** the legacy
gross-VA capital share ($\alpha_k=0.45$) is inconsistent with the net-accumulation share (~0.232)
the two $K/Y$ closures imply; $\alpha_k$ is now a retained-but-superseded single-sector legacy
object (the live CES capital share is $\alpha_{nm}=0.35$, and productivity enters Harrod-neutral
with $k^*\to0$), but a coordinated supply-block recalibration to reconcile the two shares — which
cascades into the TFP and growth drifts — is still outstanding. Finally, the European
reference-model gap audit (the W1–W9 work packages) covered FR-BDF / ECB-MC / ECB-BASE but did
not systematically benchmark the AU peers MARTIN / peer AU models, so that comparison is on signs
and structure, not on like-for-like estimated IRFs; and AU business investment structurally
*rejects* the wp1044 PAC restriction even on a clean ex-mining series, so its deep parameters are
borrowed from the better-identified French economy with AU dynamics entering through the
surrounding model.

### 19.4 Directions

Two structural frontiers dominate the agenda. The first is the **nominal $P\cdot Q$ migration**:
moving the expenditure aggregates off fixed shares onto endogenous nominal $P\cdot Q$ aggregation,
with first-class nominal lines ($\ln Y^{EN}$, $\ln C^N$, $\ln I^{BN}$, …) already carried as a
report-only overlay reconciled to GDP-E = GDP-P at machine precision — the endogenous-share
turn-on is the next step. The second is the **in-model levels (`dl`) conversion**: the `ll`→`dd`
de-drift infrastructure exists bit-identically through its scaffolding phases, but the live
trending-target solve is blocked because the PAC targets load the trending potential accumulator
$\ln Q^N$; restructuring those targets into clean I(1) components would let the native forward-PAC
operator run the exact discounted recursion and bridge AU-PAC to the project's stated end-state, a
genuine ECB-MC trending-target model. Around these sit the supporting refinements: reconciling the
$\alpha_k$ capital-share wedge in a coordinated supply pass; sharpening the deflator cointegrations
through longer or instrumented identification; pinning the commodity-income and DSR→consumption
loadings on better data and microdata moments; a channel-decomposition exercise of the
Mulqueeney-et-al. (2025) type, now that the cash-flow and wealth chains are structural; and adding
the omitted self-employed sector. On the policy-analysis side the harness has already been extended
with a finite-horizon **optimal-control** projection (forecast mode 3, §13.7): a linear-quadratic
loss-minimising cash-rate path from the jump-off state — the FRB/US / FR-BDF "optimal control"
exercise — solved in closed form on the deviation of the Taylor shock from the estimated rule, run
through the same three expectation regimes (backward via causal Toeplitz multipliers, forward via a
stacked-time anticipated-shock / commitment solve), with the effective lower bound and the new
buffer-stock **unemployment floor** imposed jointly as two linear inequalities in one bound-constrained
QP; both constraints default off, so the baseline forecast is unchanged. The natural sequel there is
to move policy state-dependence from the linear order-1 solve into an occasionally-binding treatment:
a companion OccBin prototype already shows that the *same* demand shock produces a different
unemployment response by distance from the NAIRU — near full employment the floor binds and the excess
demand spills into vacancies rather than into ever-lower unemployment — which is how the PAC family
would deliver genuine asymmetry, and which the closed-form mode cannot itself display. None of these
is load-bearing for the present results, all of which trace to the live production model under its VAR
default and to a committed re-pin artifact.

AU-PAC is, in the end, an exercise in disciplined fidelity: it imports a mature PAC architecture,
adapts it to the structural facts of a commodity-exporting open economy, and is candid about the
boundary between what the Australian data identify and what it borrows or calibrates. Its central
claims — muted commodity transmission, a downstream ERPT asymmetry, a modest but coherent
wealth/income arc, and a labour-supply block that responds 1:1 to permanent supply — are stated
with their estimation status attached, which is what makes them usable.


`\clearpage`{=latex}

------

**Appendices**

------

## Appendix A: Complete variable list

The production model carries **405 endogenous variables** — **358 explicitly declared in
`au_pac.mod` plus 47 Dynare-generated auxiliaries** (13 `AUX_DIFF*` and 34 `AUX_ENDO_LAG*`
slots minted for the model's leads and lags ≥ 2). This is the live re-pin
(`M_.endo_nbr = 405`, `M_.orig_endo_nbr = 358`); the old single-sector and intermediate drafts
(180, 220, 259, 373, 389) are superseded by the five-way industry split, the labour-supply
rebuild, the labour-market vacancy / Beveridge buffer-stock block, the housing
credit/turnover/wealth block, the commodity trend–cycle decomposition, the demand-determined
non-market sector, the agriculture quasi-industry, the nominal $P\cdot Q$ overlay, and the
permanent-FX RER trend.

AU-PAC is a **pure gap / deviation system**: $\max|\text{steady state}| = 0$. Every variable is
either (i) a stationary deviation with a zero steady state, (ii) a nominal anchor pinned to its
calibrated steady-state target ($i_{ss}=1.0491$, $\bar\pi_{au}=0.625$, $\bar\pi_{us}=0.5$,
$tp_{ss}=0.30$), (iii) a growth-rate variable sitting at its balanced-growth drift
($\Delta\ln Q^N = g_y = 0.75$, $\Delta\ln n = g_{pop}=0.35$, etc.), or (iv) a trending I(1)
level declared via Dynare `log_trend_var`/`log_deflator` and detrended internally, so its
*detrended* companion enters the decision rule at $0$. The tables below report the steady-state
*target* for the anchors/drift variables and "$0$" for every gap.

The catalogue is grouped **thematically by block** (declaration order is not preserved). Within
each table: variable name, a one-line description, and the steady-state value. Units follow the
two-class doctrine of the methodology chapter — *fraction* class (real quantities, gaps, growth
rates, log-levels, shares; displayed ×100), *percent* class (inflation $\pi_*$ and interest
rates $i_*$; already in percent/quarter). Report-only / diagnostic objects (which route nothing
into the live transmission) are flagged as such.

### A.1 Supply: aggregate potential, the five-way GVA partition, and the gap-as-residual (24)

The supply core partitions gross value added **five ways** — mining, non-mining market
(ex-agriculture), non-market (public), dwellings, agriculture — with the non-mining-market
branch a genuine nonlinear CES aggregator ($\sigma_{nm}=0.5366$). The aggregate gap is the **F2
gap-as-residual** flip $\hat y^{au}=\ln Q-\ln Q^N$, so the realised gap is a
production/demand hybrid residual, not a free accumulator.

| Variable | Description | SS |
|---|---|---|
| `ln_Q` | Aggregate real GDP (gross VA) log-level | 0 |
| `ln_QN` | Aggregate potential-output log-level | 0 |
| `ln_QN_recon` | Five-way reconciliation identity ($\equiv\ln Q^N$ to $\sim10^{-13}$) | 0 |
| `yhat_au` | Aggregate output gap, $\ln Q-\ln Q^N$ (F2 residual) | 0 |
| `ln_QN_m` / `ln_QN_nm` / `ln_QN_nmk` / `ln_QN_dw` / `ln_QN_ag` | Sector potential log-levels: mining / non-mining-market / non-market / dwellings / agriculture | 0 |
| `dln_y_star` | Aggregate potential-output growth | $g_y$ |
| `dln_y_star_m` / `dln_y_star_nm` / `dln_y_star_nmk` / `dln_y_star_dw` / `dln_y_star_ag` | Sector potential-growth laws | $g_y$/0 |
| `dln_y_star_dw_rep` | Report-only dwellings potential growth | 0 |
| `dln_k` / `dln_k_nm` | Aggregate / non-mining capital-services growth | 0 |
| `dln_lambdaN` / `ln_lambdaN` / `ln_lambdaN_LR` | Labour-augmenting (Harrod-neutral) TFP growth, smoothed level, RW level | 0 |
| `dln_prod` | Labour-productivity growth ($=\Delta\ln\lambda_N$) | 0 |
| `dln_ulc` | Unit-labour-cost growth | $\bar\pi_{au}$ |
| `dln_uc_k` / `uc_k` / `uc_k_gap` | User cost of capital: growth, level, gap | 0 / $wacc+\delta_k$ / 0 |
| `ln_pot_trend` / `nmk_trend` | Shared potential-intercept trend; non-market potential-trend residual | 0 |

The non-mining CES inputs (`ln_K_nm`, `ln_N_eff`, `ln_Leff_cyc`) and the de-drifted potential
cyclical companions are listed under §A.21 (trending I(1) `dd`-levels and de-drifted cyclical
companions).

### A.2 Labour: employment, NAIRU, participation, hours, and effective supply (29)

The labour block is rebuilt around a **four-margin effective labour supply**: population ×
participation × average hours × $(1-u^*)$. Trend employment is now a labour-*supply* object (not
output-inverted), and the NAIRU enters effective supply through the employment-rate change
$\Delta emprate=-\Delta u^*_{gap}/(100-u^*_{ss})$ rather than the retired additive shifter.

| Variable | Description | SS |
|---|---|---|
| `ln_N` / `ln_N_star` | Employment log-level; trend (potential) employment | 0 |
| `dln_n` / `dln_n_star_bar` | Employment growth; trend-employment growth | $g_{pop}$ / 0 |
| `dln_n_1` / `dln_n_2` / `dln_n_3` | Employment-growth lag auxiliaries (PAC) | 0 |
| `n_hat` | Employment ECM target (keyed on `yhat_nm`) | 0 |
| `ln_n_level` / `ln_n_level_nm` | Cyclical employment PAC accumulator (composite / non-mining clone) | 0 |
| `u_gap` | Cyclical unemployment gap | 0 |
| `u_star_gap` | Trend-NAIRU deviation (stationary, exogenous) | 0 |
| `dln_emprate` | Employment-rate change from the NAIRU, $(1-u^*)$ margin | 0 |
| `lfp_gap` / `lfp_star_gap` | Cyclical / trend participation-rate gap (extensive margin) | 0 |
| `dln_lfp_star` | Trend-participation growth | 0 |
| `h_gap` / `h_star_gap` | Cyclical / trend hours-per-worker gap (intensive margin) | 0 |
| `dln_h_star` | Trend average-hours growth | 0 |
| `ln_N_eff` | Effective labour input level (CES) | 0 |
| `ln_Leff_cyc` | Cyclical effective-labour anchor (investment-target input) | 0 |
| `nairu_rep` / `u_meas_rep` | Report-only NAIRU level and measured-unemployment reconstruction | $u^*_{ss}$ / — |
| `pi_w` / `pi_w_gap` | Wage inflation; wage-inflation gap ($\pi^w-\bar\pi_{au}$) | $\bar\pi_{au}$ / 0 |
| `pi_w_m` / `pi_w_nmk` | Mining / public-sector wage-inflation satellites (the latter drives `pi_g`) | $\bar\pi_{au}$ |
| `rw_gap` | Real-wage-growth gap | 0 |
| `dln_pop_bar` | Demographic-trend growth gap | 0 |

The aggregate wage Phillips curve applies the AENA-per-employee slope $\kappa_w=351.7$
(fraction-class rescale on the present-value scale; effective $\approx$0.644 %/q per 1pp u-gap, with
$\gamma_w=0$ carrying the nominal slack response) to the present-value $pv_{u\,gap}$ of §A.14;
the retired $+\kappa_w\!\cdot\!u^*$ NAIRU leg is gone (the NAIRU now enters via effective labour
supply). A gated tightness term $+\kappa_\theta\,\theta^{gap}$ (default $\kappa_\theta=0$) links
in the Beveridge block of §A.2b.

### A.2b Labour-market vacancy / Beveridge buffer-stock block (7)

Before this block, unemployment was a pure linear accounting identity
($u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$) with no floor. A gated `@#if BEVERIDGE` block
now adds vacancies, tightness, a matching function and a convex measured-unemployment level. Two
variants are compiled — `1` = DMP search-and-matching (free-floating vacancies); **`2` = the
PEER-A buffer-stock (the default)** — with the buffer variant declaring the extra `vstar_gap`,
`q_gap` pair. Each variant is **recursive at its activation knobs' default zero**
($\kappa_\theta=b_{fill,n}=0$): the objects below are diagnostic and feed nothing back into the
live transmission, so the core is bit-identical to the pre-block model in every regime. Turning a
knob on activates the buffer (e.g. a small positive $b_{fill,n}$ holds excess labour demand as
vacancies and damps the unemployment response). The slope $b_{ev,slope}=0.188$ and buffer scale
$\kappa_{buf}=4.13$ are estimated against ABS 6354 job vacancies (`results_beveridge.txt`); the
matching elasticity $\xi_{match}=0.50$ and $b_{fill,n}$ are calibrated (the reduced-form
filling coefficient is procyclicality, not the structural friction, and is not identified without
matching-flow data).

| Variable | Description | SS |
|---|---|---|
| `v_gap` | Vacancies gap (firms' unmet labour demand); buffer form $vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})+\varepsilon_v$ | 0 |
| `theta_gap` | Labour-market tightness gap, $\ln(V/U)=$ `v_gap` $-$ `u_hat_bev` | 0 |
| `f_gap` | Job-finding-rate gap from the matching function, $(1-\xi_{match})\,\theta^{gap}$ | 0 |
| `u_hat_bev` | Log-deviation of the unemployed count, $u^{gap}/(u^*_{ss}/100)$ | 0 |
| `u_meas_bev` | Report-only convex measured-unemployment **level** (pp), $nairu_{rep}\,e^{100\,u^{gap}/nairu_{rep}}$, floored at 0 | $u^*_{ss}$ |
| `vstar_gap` | (variant 2) Equilibrium vacancy-rate gap consistent with $u=u^*$, $=-b_{ev,slope}\,u^{*gap}$ | 0 |
| `q_gap` | (variant 2) Vacancy-filling-rate gap, $=-\xi_{match}\,\theta^{gap}$ (falls with tightness) | 0 |

The block also introduces one shock, `eps_v` (vacancy-posting innovation, std $0.089$;
Appendix B). The state-dependent unemployment floor that this structure motivates is enforced in
the optimal-control forecast (`forecast_optcontrol.m`), not inside the order-1 decision rule.

### A.3 Consumption and the household wealth/income arc (20)

Consumption error-corrects toward an I(1) cointegrating **OCOR** target carrying wealth and
permanent-income; a stock–flow-consistent income → saving → wealth → consumption loop closes
the accounting in gap space.

| Variable | Description | SS |
|---|---|---|
| `ln_C` / `ln_C_star` | Consumption log-level; target log-level | 0 |
| `dln_c` / `dln_c_star_bar` | Consumption growth; trend | $g_c$ / 0 |
| `c_hat` | Consumption I(1) target (OCOR: $a_{c,yh}=0.419$ perm income + wealth) | 0 |
| `ln_c_level` | Consumption PAC log-level accumulator | 0 |
| `cn_gap` | China industrial-production HP-gap (world-demand leaf for `dln_pcom`) | 0 |
| `wt_H_real_gap` | Household real **labour-income** gap | 0 |
| `tr_H_real_gap` | Household real **transfer-income** gap | 0 |
| `prop_H_real_gap` | Household real **property-income** gap (dividends + rent + net interest; carries the live, small ToT income leg $\alpha_{prop,com}\,pcom^{level}$) | 0 |
| `fwstock_gap` | Household **financial-wealth stock** gap (revalued lag + saving inflow) | 0 |
| `wealth_gap` | **Wealth composite** (housing + financial; **net** of mortgage debt, $-\kappa_{debt}\,d2y$, $\kappa_{debt}=0.3$) | 0 |
| `s_H_gap` | Household **saving-rate** gap (income $-$ consumption) | 0 |
| `yh_ratio_hat` | Income-ratio auxiliary target | 0 |
| `pv_yh` | Permanent-income present value (feeds `c_hat`) | 0 |
| `DSR_gap` | Debt-service-ratio gap (mortgage cash-flow channel) | 0 |
| `dep_inc_gap` | Asset-side deposit-income gap (partly nets the DSR drag) | 0 |
| `i_dep` | Household deposit rate | $i_{ss}+(1-\omega_{dep})tp_{ss}+s_{dep}$ |
| `dep2y` | (deposit-stock ratio inputs; see deposit law) | — |

### A.4 Housing: dwellings quasi-industry, prices, investment, credit, turnover, stamp duty (28)

Dwellings is a production-of-rent quasi-industry ($\kappa_{qh}=0.95$). The block adds an
endogenous credit/transaction layer — leverage, turnover, ownership-transfer costs and stamp
duty — capitalised into the house price and (via net-equity wealth) into consumption.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_dw` / `dln_y_star_dw` (above) | Dwellings gross-VA log-level | 0 |
| `pi_Q_dw` / `p_Qdw_level` | Dwellings VA-deflator inflation; price log-level | $\bar\pi_{au}$ / 0 |
| `yhat_dw_gap` | Dwellings output gap ($\equiv$ `yhat_nm`) | 0 |
| `dln_k_dw` / `ln_K_dw` | Dwellings capital-services growth; capital log-level | 0 |
| `hd_gap` | Dwellings-per-capita demand-pressure gap ($\approx$ inverse vacancy) | 0 |
| `ph_gap` / `dln_ph` | House-price gap; house-price growth | 0 |
| `ph_eq` | House-price equilibrium (capitalises $-\theta_{stamp}\tau_{stamp}$, slow real user cost) | 0 |
| `ln_IH` / `ln_IH_star` | Housing-investment log-level; target | 0 |
| `dln_ih` / `dln_ih_star_bar` / `dln_ih_1` | Housing-investment growth; trend; lag auxiliary | $g_{ih}$/0/0 |
| `ih_hat` | Housing-investment ECM target | 0 |
| `ln_ih_level` | Housing-investment PAC accumulator | 0 |
| `pi_ih` / `p_IH_level` / `p_IH_star_level` | Housing-investment deflator inflation; price level; target | $\bar\pi_{au}$/0/0 |
| `d2y_gap` | Endogenous mortgage-debt-to-income (leverage) gap | 0 |
| `to_gap` | Housing-turnover (transactions) gap | 0 |
| `uc_h_gap` | Composite real housing user-cost gap | 0 |
| `uc_trend` | Slow-reverting trend real housing user cost | 0 |
| `tau_stamp_gap` | Stamp-duty rate gap (policy lever) | 0 |
| `tau_prop_gap` | Property/land-tax rate gap | 0 |
| `i_lh` | Household bank lending (mortgage) rate | $i_{ss}+tp_{ss}+\textit{spread}_{lh}$ |
| `pv_r_lh_gap` | PV of the real-lending-rate gap (forward jumper in HYBRID/MCE) | 0 |
| `s_H_gap` | (saving-rate gap; listed in §A.3) | 0 |

### A.5 Business investment, capital, and the Tobin-Q accelerator (18)

Business investment is a composite of a non-mining wp1044 PAC clone (the one block whose strict
PAC restriction AU data reject — Appendix G) and a mining ECM leg. The desired-capital anchor is
the *exogenous* effective-labour level (so TFP → GDP is exactly 1:1, $k^*\to0$), with a small
Tobin-Q accelerator $\lambda_{kacc}=0.05$.

| Variable | Description | SS |
|---|---|---|
| `ln_IB` / `ln_IB_star` | Aggregate business-investment log-level; target | 0 |
| `dln_ib` / `dln_ib_star_bar` / `dln_ib_1` | Business-investment growth; trend; lag auxiliary | $g_{ib}$/0/0 |
| `ib_hat` | Business-investment ECM target (anchored to exogenous `ln_Leff_cyc`) | 0 |
| `ln_ib_level` / `ln_ib_level_nm` | Business-investment PAC accumulator (composite / non-mining clone) | 0 |
| `pi_ib` / `p_IB_level` / `p_IB_star_level` | Business-investment deflator inflation; price level; target | $\bar\pi_{au}$/0/0 |
| `ln_K` / `dln_k` (above) | Aggregate capital log-level | 0 |
| `ln_K_nm` | Non-mining capital log-level (CES input) | 0 |
| `rKB_hat` | Capital-return auxiliary target | 0 |
| `wacc` | Weighted average cost of capital (cash/long blended anchors) | $\textstyle\sum w_j i_j$ |
| `lev_nfc_gap` | NFC leverage gap (leverage-based financial accelerator) | 0 |
| `iv_gap` / `iv_stock` | Cyclical inventory flow gap; inventory stock/GDP gap (ECB `DE_SIVR`) | 0 |
| `i_COE` / `i_LB_firms` / `i_BBB` | Component corporate rates (equity / long bank / BBB) | $i_{ss}+tp_{ss}+s_{\cdot}$ |
| `s_COE` / `s_LB_firms` / `s_BBB` | Component corporate spreads | $s_{\cdot,ss}$ |

### A.6 Mining sector and commodity price (trend + cycle) (22)

Commodity price is decomposed into a permanent **trend** level (`pcom_bar`, driftless RW shifted
by the permanent ToT shock), an observed **level** (`pcom_level`, slow EC to trend), and a
stationary **gap** (`pcom_gap`). Mining investment is now a **forward-PAC** leg; the channels
read the observed *level*, so a permanent commodity shift has a real channel ($\lambda_{pcom}=0.10$).

| Variable | Description | SS |
|---|---|---|
| `pcom_bar` | Permanent commodity-price trend level (RW + `eps_tot_perm`) | 0 |
| `pcom_level` | Observed real commodity-price level (slow EC to `pcom_bar`) | 0 |
| `pcom_gap` | Commodity-price gap, `pcom_level − pcom_bar` (report-only units) | 0 |
| `dln_pcom` | Commodity-price growth | 0 |
| `q_m_gap` | Mining utilisation gap | 0 |
| `ib_m_hat` / `cf_ibm_gap` | Mining-investment forward-PAC target; mining quasi-rent cash-flow gap | 0 |
| `dln_ib_m` / `ln_ib_m_level` / `ln_ib_m_cyc` | Mining-investment growth; level accumulator; de-drifted cyclical level | 0 |
| `pac_expectation_pac_ib_m` | PAC expectation term, mining investment | 0 |
| `dln_k_m` / `ln_K_m` | Mining capital-services growth; mining capital log-level | 0 |
| `ln_Q_m` / `dln_Q_m` | Mining gross-VA log-level; growth | 0 |
| `ln_N_m` | Mining employment log-level | 0 |
| `pi_Q_m` / `p_Qm_level` | Mining VA-deflator inflation (world price-taker); price level | $\bar\pi_{au}$ / 0 |
| `p_Qm_level` (above) | — | 0 |
| `qn_m_abs` | Absolute mining potential reference (level bookkeeping) | 0 |
| `pcm_f_level` / `pcm_aud_level` | Foreign commodity-price level (RW); same in AUD | 0 |
| `p_oil_usd_level` / `p_oil_aud_level` | Oil price log-level in USD / AUD | 0 |

### A.7 Agriculture quasi-industry and non-farm reconciliation (9)

The farm sector ($GAG=GAGU+GRAIN$) is carved from the non-mining-market slice (VA weight
$w_{qn,ag}=0.0213$), weather-acyclical, with the *non-farm* measures read by the employment trend
so farm weather does not move the labour-market trend.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_ag` / `dln_Q_ag` | Agriculture gross-VA log-level; growth | 0 |
| `yhat_ag_gap` | Agriculture (rainfall/weather "GRAIN") output gap, acyclical | 0 |
| `ln_N_ag` | Agriculture employment log-level | 0 |
| `ln_Q_nonfarm` / `yhat_nonfarm` | Non-farm GVA log-level; non-farm output gap (LIVE; drives the employment trend) | 0 |
| `ln_N_nonfarm` | Non-farm employment log-level | 0 |
| `dln_prod_nf` | Non-farm labour-productivity growth (report-only) | 0 |
| `ln_Q_nonfarm` (above) | — | 0 |

### A.8 Non-market (public) demand-determined sector (8)

Non-market output is **demand-determined** (clones the live market machinery): an I-O demand
aggregate drives a supply norm, with the government own-production loading
$\theta_{g,nmk}=0.6292$ now routed through the *demand* aggregate.

| Variable | Description | SS |
|---|---|---|
| `ln_Q_nmk` / `dln_Q_nmk` | Non-market gross-VA log-level; growth | 0 |
| `ln_N_nmk` | Non-market employment log-level | 0 |
| `yhat_nmk_gap` | Non-market output gap ($\equiv$ `yhat_nm`) | 0 |
| `dln_Q_nm_dem` / `ln_Q_nm_dem` | Non-mining-market demand aggregate: growth; level | 0 |
| `dln_Q_nmk_dem` / `ln_Q_nmk_dem` | Non-market demand aggregate: growth; level | 0 |
| `yhat_nm_resid` / `yhat_nmk_resid` | Demand-vs-supply residual gaps (non-mining-market / non-market) | 0 |
| `p_Qg_level` | Public-services VA-price log-level | 0 |

### A.9 Non-mining-market gap and sector-gap identity (4)

| Variable | Description | SS |
|---|---|---|
| `yhat_nm` | Non-mining-market output gap (stationary AR $\rho=0.30$, trend-EC $\theta_{dem}=0.05$) | 0 |
| `ln_q_nm_real` | Non-mining real VA reference level | 0 |
| `ln_QN_nm_cyc` / `ln_QN_m_cyc` | De-drifted non-mining / mining potential cyclical levels | 0 |

### A.10 Prices and deflators (8 ECM deflators + CPI legs) (32)

All eight demand/VA deflators are FR-BDF two-step Engle–Granger error-correction equations onto
FX-bearing price *levels*; CPI is a structural aggregate of estimated food/energy/core/rent legs
reading a *domestic* (ex-mining) VA-inflation concept `piQ_dom`.

| Variable | Description | SS |
|---|---|---|
| `piQ` / `piQ_hat` | Aggregate VA-price inflation; VA-price error-correction target | $\bar\pi_{au}$ / 0 |
| `piQ_dom` | Domestic (ex-mining) VA inflation (CPI feed) | $\bar\pi_{au}$ |
| `pQ_level` / `pQ_level_nm` / `pQ_level_nm_cyc` | VA-price log-levels: aggregate / non-mining / de-drifted cyclical | 0 |
| `pi_c` / `pi_ib` / `pi_ih` (A.4/A.5) / `pi_x` / `pi_m` / `pi_g` | Demand deflators: consumption / business-inv / housing-inv / export / import / government | $\bar\pi_{au}$ |
| `pi_au` / `pi_au_gap` | Headline GDP-deflator (CPI) inflation; gap | $\bar\pi_{au}$ / 0 |
| `pi_au_food` / `pi_au_energy` / `pi_au_core` | CPI components: food / energy / core | $\bar\pi_{au}$ |
| `pi_au_trad` / `pi_au_nontrad` / `pi_au_trim` | CPI: tradables / non-tradables / trimmed-mean | $\bar\pi_{au}$ |
| `pi_m_ne` / `pi_m_e` | Non-energy / energy import-price inflation | $\bar\pi_{au}$ |
| `pi_ib` / `pi_ih` | (listed with their investment blocks) | $\bar\pi_{au}$ |
| `p_C_level` / `p_C_star_level` | Consumer price log-level; cointegrating target | 0 |
| `p_M_level` / `p_M_ne_level` / `p_M_ne_star_level` | Import price level; non-energy level; non-energy target | 0 |
| `p_M_e_level` / `p_M_e_star_level` | Energy import price level; target | 0 |
| `p_X_level` / `p_X_star_level` | Export price level; cointegrating target | 0 |
| `ln_P` / `ln_P_star` | Aggregate price log-level; target | 0 |
| `piQ_phil_rep` | Report-only activity-Phillips GDP-deflator benchmark (ECB W4) | 0 |

### A.11 Exchange rate and FX-bearing companions (5)

| Variable | Description | SS |
|---|---|---|
| `s_gap` | Real exchange-rate gap (UIP $\alpha_{s,uip}=0.0185$; $\rho_s=0.775$) | 0 |
| `s_bar` | Equilibrium RER **trend** (Dutch-disease, $=-\theta_{rer,com}\,pcom^{bar}$, $\theta=0.107$) | 0 |
| `e_level` / `de_level` | Nominal-FX log-level (RW + accumulated `s_gap` change + `s_bar`); PPP-drift companion (report-only) | 0 |
| `x_gap` | (export EC term; see Trade §A.12) | 0 |

### A.12 Trade: exports, the split import block, NFA / external (32)

The export target is now $\ln wdr + \ln Q^N_m$ (world demand plus mining capacity), with the
RER trend $s^{bar}+s^{gap}$ in the I(1) targets and the short-run FX leg $b_{3,x}=+0.10$. The
import block is split into non-energy and energy legs.

| Variable | Description | SS |
|---|---|---|
| `dln_x` / `ln_x_level` / `ln_x_eq` | Export growth; export log-level; LR equilibrium | 0 |
| `x_gap` | Export error-correction term | 0 |
| `dln_x_res` / `dln_x_nonres` | Resource / non-resource export-growth decomposition (report-only) | 0 |
| `dln_m` / `ln_m_level` | Aggregate import growth; log-import level (composite) | 0 |
| `dln_m_ne` / `dln_m_e` | Non-energy / energy import growth | 0 |
| `ln_m_ne_level` / `ln_m_e_level` | Non-energy / energy import-level accumulators | 0 |
| `ln_m_ne_eq` / `ln_m_e_eq` | Non-energy / energy import LR equilibria | 0 |
| `m_ne_gap` / `m_e_gap` | Non-energy / energy import EC terms | 0 |
| `ln_d_iad_ne` / `ln_d_iad_e` | Non-energy / energy import-weighted demand levels | 0 |
| `iad` / `iad_e` | Import-adjusted demand (non-energy / energy) | 0 |
| `nfa_gdp` | Net-foreign-assets / GDP gap (report-only units) | 0 |
| `tb_gap` / `tbn_gdp` | Real / nominal trade-balance gap (stationary) | 0 |
| `ca_gap` | Current-account gap (stationary) | 0 |
| `gni_gap` | Gross-national-income gap (foreign-ownership primary-income leg) | 0 |
| `inc_out_gap` | Net primary-income outflow (foreign owners' dividend leg) | 0 |

### A.13 Monetary policy, term structure, and the foreign / RoW bloc (16)

The Taylor rule responds to the **unemployment gap** ($\beta_u=64.4$, 0.644 %/q per pp); the term structure is
the Fix-C repair (belief rate monotone AR $a_{1,i}=0.85$, normalised $pv_{i,uip}$).

| Variable | Description | SS |
|---|---|---|
| `i_au` / `i_gap` / `ibar` | RBA cash rate; rate gap ($i_{au}-\bar\imath$); long-run rate anchor | $i_{ss}$ / 0 / $i_{ss}$ |
| `i_10y` | 10-year bond yield | $i_{ss}+tp_{ss}$ |
| `tp` | Term premium | $tp_{ss}$ |
| `cp_gap` | Sovereign-credit-premium gap (addend in `i_10y`) | 0 |
| `pv_i` / `pv_i_uip` | PV of expected short rates; forward-UIP present value | $i_{ss}$ / 0 |
| `pibar_au` | AU inflation anchor | $\bar\pi_{au}$ |
| `i_us` / `ibar_us` | US policy rate (foreign Taylor rule); US rate anchor | $i^{us}_{ss}$ |
| `pi_us` / `pi_us_gap` / `pibar_us` | US inflation; gap; anchor | $\bar\pi_{us}$ / 0 / $\bar\pi_{us}$ |
| `ustp_gap` | US term-premium gap (enters the UIP differential) | 0 |
| `yhat_us` | US output gap (foreign IS) | 0 |
| `ln_wdr` / `dln_wdr` / `ln_wdr_dd` | World demand for AU exports: I(1) trend level; growth; de-drifted | 0 |

### A.14 Expectations: belief-VAR shadow, PAC present-value objects, ECM targets (24)

In the production VAR regime, expectations are frozen closed-form policy-function expansions of
an estimated companion VAR; the `b_*` states are its insulated shadow.

| Variable | Description | SS |
|---|---|---|
| `pac_expectation_pac_c` / `pac_expectation_pac_ih` / `pac_expectation_pac_pQ_nm` / `pac_expectation_pac_ib_nm` / `pac_expectation_pac_n_nm` | PAC expectation terms: consumption / housing inv / non-mining VA-price / non-mining bus.-inv / non-mining employment | 0 |
| `pv_c_aux` / `pv_ib_aux` / `pv_ih_aux` / `pv_n_aux` / `pv_piQ_aux` / `pv_rKB_aux` | Belief-VAR PAC present-value correction terms | 0 |
| `pv_u_gap` | PV of future unemployment gaps (wage Phillips) | 0 |
| `b_yhat_nm` / `b_q_m_gap` / `b_yhat_nmk_gap` / `b_yhat_dw_gap` | Belief-VAR sector-gap shadow states | 0 |
| `b_i_gap` / `b_i_gap_lag` / `b_pi_au_gap` / `b_u_gap` / `b_yhat_us` | Belief-VAR rate / inflation / unemployment / US-gap shadow states | 0 |
| `dy_bar_gap` | Trend-GDP-growth random-walk gap (10th `varobs`) | 0 |

### A.15 Aggregate real levels and PAC accumulators (8)

| Variable | Description | SS |
|---|---|---|
| `ln_N_star` (A.2) / `ln_C_star` (A.3) / `ln_IB_star` (A.5) / `ln_IH_star` (A.4) | Target log-levels (grouped with their blocks) | 0 |
| `ln_m_level` | Import PAC log-level accumulator | 0 |
| `c_hat` / `ib_hat` / `ih_hat` / `n_hat` / `rKB_hat` / `yh_ratio_hat` | ECM/auxiliary targets (listed with their blocks above) | 0 |

### A.16 Government, fiscal rules, taxes, and the resource satellite (24)

Government is behavioural with four tax-rate instruments; the resource-fiscal satellite reads the
commodity *level* `pcom_level`.

| Variable | Description | SS |
|---|---|---|
| `ln_G` / `dln_g` / `dln_G_rep` | Government-consumption log-level; growth (level-EC to `g_hat`); report-only realised growth | 0 / 0 / $g_g$ |
| `g_hat` | Government-consumption ECM target (potential) | 0 |
| `dln_ig` / `ln_IG` | Government-investment (GFCF) growth; log-level | 0 |
| `dln_k_g` / `ln_K_g` | Public-capital-services growth; public-capital log-level (PIM) | 0 |
| `ln_QN_g` / `ln_QN_g_target` | Government potential-contribution level; target | 0 |
| `pi_g` (A.10) | Government deflator (uses `pi_w_nmk`) | $\bar\pi_{au}$ |
| `tau_GST_gap` / `tau_PAYG_gap` / `tau_CIT_gap` / `tau_stamp_gap` (A.4) | Tax-rate gaps: GST / PAYG / CIT / stamp duty | 0 |
| `rev_res_gap` / `gov_debt_res` | Resource-fiscal revenue gap (CIT+royalty windfall); govt-debt residual | 0 |
| `b_F` / `b_G` / `b_H` / `b_N` / `b_ROW` | Net-lending deviations: firms / govt / households / NPISH / rest-of-world | 0 |
| `w_F` / `w_G` / `w_H` / `w_N` | Sectoral net-asset (wealth) ratios | $w_{\cdot,ss}$ |
| `i_F` / `i_G` / `i_H` / `i_N` | Sectoral effective returns | $i_{ss}+tp_{ss}+\textit{prem}_\cdot$ |
| `tau_F` / `tau_G` / `tau_N` | Sectoral net-transfer ratios | $\tau_{\cdot,ss}$ |
| `yf_F` / `yf_G` / `yf_H` / `yf_N` | Sectoral property income | (see SS) |

These four-institutional-sector accounts close the flow of funds and are report-only into the
headline transmission.

### A.17 Macroprudential reporting and miscellaneous report-only states (4)

| Variable | Description | SS |
|---|---|---|
| `BLR_hat` | Bank-lending-rate nowcast injection (report-only AR(1)) | 0 |
| `MAPI_hat` / `MAPU_hat` | Macroprudential indicators on house price / housing-investment underwriting | 0 |
| `dy_bar_gap` (A.14) | Trend-GDP-growth RW gap | 0 |

### A.18 Native nominal aggregates and the nominal P·Q share overlay (24)

A report-only overlay carrying first-class nominal $P\cdot Q$ aggregates plus first-order nominal
share-deviation diagnostics (how the *nominal* composition reweights when relative prices/volumes
move), with two closure-check sums.

| Variable | Description | SS |
|---|---|---|
| `ln_YEN` | Nominal GDP log-level (ECB `DE_YEN`) | 0 |
| `ln_CN` / `ln_IBN` / `ln_IHN` / `ln_GN` | Nominal consumption / business-inv / housing-inv / government log-levels | 0 |
| `ln_XN` / `ln_MN` | Nominal exports / imports log-levels (ECB `DE_XTN`/`DE_MTN`) | 0 |
| `tbn_gdp` (A.12) | Nominal trade balance / GDP | 0 |
| `share_Qm_nom` / `share_Qnm_nom` / `share_Qnmk_nom` / `share_Qdw_nom` / `share_Qag_nom` | Nominal VA-share deviations: mining / non-mining / non-market / dwellings / agriculture | 0 |
| `share_VA_sum_nom` | Nominal VA-share closure check ($\Sigma=0$) | 0 |
| `share_c_nom` / `share_ib_nom` / `share_ih_nom` / `share_g_nom` / `share_ig_nom` / `share_x_nom` / `share_m_nom` | Nominal expenditure-share deviations | 0 |
| `share_E_sum_nom` | Nominal expenditure-share closure check ($\Sigma=0$) | 0 |

### A.19 GDP-E ≡ GDP-P reconciliation and demand identities (6)

| Variable | Description | SS |
|---|---|---|
| `yhat_dom` | Domestic-demand gap | 0 |
| `ln_Q_E` / `yhat_E` | Expenditure-side (GDP-E) level; gap (EC to bottom-up GDP-P) | 0 |
| `ln_Q_div` / `yhat_div` | Divisia-GDP reconciliation level; gap | 0 |
| `sd_gap` | GDP-E $-$ GDP-P statistical-discrepancy gap (report-only) | 0 |

### A.20 Dividend-income and miscellaneous (2)

| Variable | Description | SS |
|---|---|---|
| `ln_Q_div` (A.19) / `yhat_div` (A.19) | (Divisia reconciliation; listed above) | 0 |
| `iv_stock` (A.5) | (inventory stock; listed above) | 0 |

### A.21 Trending I(1) `dd`-levels and de-drifted cyclical companions (Layer-B)

The ll→dd levels migration carries the model's I(1) levels *trending* (via Dynare
`log_trend_var`/`log_deflator`), detrended internally so the *detrended* system is bit-identical
to the de-drifted gap model. The conversion is **not live** in production (REGIME=0 stays in
gap/deviation form); these are the bit-identical scaffolding. The trending companions and
de-drifted cyclical states declared for this purpose include `ln_QN_cyc`, `ln_QN_nm_cyc`,
`ln_QN_m_cyc`, `ln_QN_g_target`, `pQ_level_nm_cyc`, `ln_ib_m_cyc` (de-drifted cyclical states);
`ln_K_nm`, `ln_N_eff` (CES input levels); `ln_pot_trend`, `ln_nmk_resid` (shared potential
intercept and non-market residual level); and `ln_wdr_dd` (de-drifted world demand). At the
detrended steady state all of these sit at $0$.

### A.22 Dynare-generated auxiliary variables (47)

Beyond the 358 declared variables, the Dynare preprocessor mints **47 auxiliary variables** to
hold leads, lagged differences, and lags of order ≥ 2. These split into:

- **13 `AUX_DIFF*` / `AUX_DIFF_LAG*`** — auxiliary slots for lagged first differences entering
  PAC and ECM equations (4 `AUX_DIFF_*`, e.g. `AUX_DIFF_335`; 9 `AUX_DIFF_LAG_*`, e.g.
  `AUX_DIFF_LAG_338`).
- **34 `AUX_ENDO_LAG*`** — extra lag-order slots, dominated by two 15-deep PAC lag chains
  (`AUX_ENDO_LAG_131_1..15` and `AUX_ENDO_LAG_133_1..15`) plus four single lags
  (`AUX_ENDO_LAG_48_1`, `AUX_ENDO_LAG_261_1`, `AUX_ENDO_LAG_301_1`, `AUX_ENDO_LAG_1070_1`).

These auxiliaries are mechanical state-space book-keeping (not behavioural), each with a zero
steady state, and bring the total to **405 endogenous variables** matching $M_.endo\_nbr$.

---

**Reconciliation.** The thematic grouping above re-organises the live declaration order; a small
number of objects (target log-levels, the import accumulator, several auxiliary ECM targets, the
Divisia and inventory states) are described under their home block and merely cross-referenced
where they would otherwise duplicate. Counting each declared variable once, the catalogue covers
all **358 declared** objects; with the **47 Dynare auxiliaries** of §A.22 the model carries
**405 endogenous variables** in total ($M_.endo\_nbr = 405$), against **92 exogenous shocks**
(Appendix B) and **668 parameters** (Appendix E).

## Appendix B: Complete shock list

The production model declares **92 exogenous shocks** ($M_.\mathrm{exo\_nbr}=92$), up from
the 80 of the prior single-arc draft. The growth reflects the structural generations added since
that draft: the leverage/turnover and OTC/stamp-duty housing-credit block ($\varepsilon_{d2y}$,
$\varepsilon_{to}$, $\varepsilon_{stamp}$), the deposit-income channel ($\varepsilon_{dep}$,
$\varepsilon_{dep,inc}$), the four-margin labour-supply rebuild with trend participation and trend
hours ($\varepsilon_{lfpstar}$, $\varepsilon_{hstar}$, $\varepsilon_{uc\_tr}$), the global-
productivity composite ($\varepsilon_{gprod}$), the permanent-FX Dutch-disease terms-of-trade
trend ($\varepsilon_{tot\_perm}$), and — the two most recent additions — the idiosyncratic
fuel-import price shock of the energy-deflator split ($\varepsilon_{pfuel}$) and the vacancy-posting
innovation of the new labour-market Beveridge block ($\varepsilon_v$). Every standard deviation below is transcribed verbatim from the
live `shocks;` block (and cross-checked against the re-pinned `repin_exo_names.txt`). Where a
standard deviation is an OLS residual it is so noted; the remainder are calibrated. Three classes of
historical shock were retired into composites and do not appear: the single-sector aggregate
factor-demand paths ($\varepsilon_m$, $\varepsilon_{pm}$, $\varepsilon_n/\varepsilon_{ib}/
\varepsilon_{pQ}$ at the aggregate, now non-mining-clone-plus-mining composites), and the two COVID
effects (now carried as deterministic dummy *parameters* $b_{covid,*}$, not shocks).

### B.1 The two-class shock-std units doctrine

AU-PAC carries variables in two units classes (Chapter 1, §1.3), and the shock standard deviations
inherit the same split:

- **Percent class (×1):** innovations to rates, inflation rates and price-growth processes
  ($\varepsilon_i$, $\varepsilon_\pi$, $\varepsilon_w$, $\varepsilon_{10y}$, the deflator-inflation
  shocks $\varepsilon_{p*}$, …). Their stds are already in percent per quarter and enter unscaled.
- **Fraction class (×100 for display):** innovations to real-quantity log-deviations, gaps and
  growth deviations ($\varepsilon_q$, $\varepsilon_c$, $\varepsilon_{ib\_nm}$, $\varepsilon_s$,
  $\varepsilon_{ph}$, the vacancy-gap innovation $\varepsilon_v$, the permanent labour-augmenting
  level innovation $\varepsilon_{\lambda N,LR}$, …). (The permanent nominal-FX level innovation
  $\varepsilon_{e\_perm}$ is by contrast *percent*-class — see the units note in §B.11.)

Estimation is performed throughout in percent units. An OLS residual standard deviation estimated in
percent but entering a *fraction*-class equation is divided by 100 in the `shocks;` block (so e.g.
$\varepsilon_c=0.018362$ is the 1.84 %-residual rendered as a 0.0184 log-fraction). The mirror
caveat applies to cross-class transmission *coefficients* estimated percent-on-percent and applied
fraction-on-fraction (e.g. the wage-slack slope $\kappa_w$, the Phillips slope $\kappa_\pi$): these
are implicitly ~100× the literal OLS magnitude, and that re-scaling *is* the published transmission,
disclosed in the relevant block chapters. Of the 92 shocks, **85 carry an explicit `stderr`**; the
remaining **7** are the deliberately zero-variance belief-VAR shadow innovations of §B.12.

### B.2 E-SAT core shocks (8)

The eight core shocks of the Expectation-Satellite (E-SAT) backbone — the AU and US IS, Phillips and
anchor processes that the belief VAR is built around.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_q$ | 0.005356 | frac | AU IS-curve (demand-gap) residual | OLS |
| $\varepsilon_i$ | 0.1105 | pct | Monetary-policy (Taylor-rule) residual | OLS |
| $\varepsilon_\pi$ | 0.4867 | pct | AU Phillips cost-push residual | OLS |
| $\varepsilon_{q\_us}$ | 0.011118 | frac | US output-gap AR residual | OLS |
| $\varepsilon_{\pi\_us}$ | 0.2625 | pct | US inflation-gap residual | OLS |
| $\varepsilon_{ibar}$ | 0.01 | pct | Long-run rate-anchor drift | calibrated |
| $\varepsilon_{\bar\pi\,au}$ | 0.01 | pct | AU inflation-anchor drift | calibrated |
| $\varepsilon_{\bar\pi\,us}$ | 0.01 | pct | US inflation-anchor drift | calibrated |

### B.3 Supply and PAC-behavioural shocks (10)

Innovations to the five PAC behavioural blocks (consumption, non-mining VA-price, non-mining
business and household investment, non-mining employment), the inventory ECM, and the two
permanent supply trends.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_w$ | 0.72 | pct | Wage-Phillips residual (AENA per employee) | OLS |
| $\varepsilon_c$ | 0.018362 | frac | Consumption PAC residual | OLS |
| $\varepsilon_{pQ\_nm}$ | 0.6975 | pct | Non-mining VA-price (cost-push) shock | OLS |
| $\varepsilon_{ib\_nm}$ | 0.027211 | frac | Non-mining business-investment residual | OLS |
| $\varepsilon_{n\_nm}$ | 0.004852 | frac | Non-mining employment residual | OLS |
| $\varepsilon_{ih}$ | 0.013938 | frac | Household (dwelling) investment residual | OLS |
| $\varepsilon_{iv}$ | 0.00432 | frac | Inventory stock-EC residual | OLS |
| $\varepsilon_{\lambda N,LR}$ | 0.001 | frac | Permanent labour-augmenting ($\lambda_N$) level innovation | calibrated |
| $\varepsilon_{gprod}$ | 0.01 | frac | Global-productivity composite (+1% market $\lambda_N$ + world demand) | calibrated |
| $\varepsilon_{\bar{dy}}$ | 0.0005 | frac | Trend-GDP-growth (HP-trend) random-walk innovation | calibrated |

### B.4 Industry-split sectoral shocks (13)

GDP is the value-added-weighted sum of five industry branches — mining, non-mining market
(ex-agriculture), non-market (health/education/government), ownership-of-dwellings and agriculture —
so each branch carries its own utilisation-gap, trend and price innovations. (The commodity-price
shock $\varepsilon_{pcom}$ drives the *transitory* mining cycle; the *permanent* commodity trend is
$\varepsilon_{tot\_perm}$ of §B.11.)

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{pcom}$ | 6.4933 | pct | Commodity-price (A\$ ICP residual) shock | OLS |
| $\varepsilon_{cn}$ | 2.0853 | pct | China industrial-production yoy-gap innovation | OLS |
| $\varepsilon_{q\_m}$ | 0.01797 | frac | Mining utilisation-gap residual | OLS |
| $\varepsilon_{ib\_m}$ | 0.07706 | frac | Mining-investment residual (capex volatile) | OLS |
| $\varepsilon_{y\_nmk}$ | 0.0005 | frac | Non-market potential-growth trend innovation | calibrated |
| $\varepsilon_{nmk}$ | 0.00824 | frac | Non-market utilisation-gap residual | OLS |
| $\varepsilon_{nt}$ | 0.000698 | frac | Care-economy (NDIS) trend innovation, Labour Account | calibrated |
| $\varepsilon_{pdw}$ | 0.3622 | pct | Dwelling rent-deflator shock | OLS |
| $\varepsilon_{q\_dw}$ | 0.00239 | frac | Dwelling utilisation-gap residual | OLS |
| $\varepsilon_{ag}$ | 0.05854 | frac | Agriculture weather/GRAIN innovation (drives $\hat y^{ag}$) | OLS |
| $\varepsilon_{y\_ag}$ | 0.002 | frac | Agriculture potential-growth (GAGU) innovation | calibrated |
| $\varepsilon_{wm}$ | 0.09 | pct | Mining-wage satellite residual | OLS |
| $\varepsilon_{wnmk}$ | 0.1766 | pct | Public-wage follower residual (quarterly WPI) | OLS |

### B.5 Financial shocks (11)

Term-structure, term-premium, mortgage-rate and credit-spread innovations, the NFC leverage
satellite, and the three RBA-style nowcaster shocks.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{10y}$ | 0.0656 | pct | Term-structure (long-rate) residual | OLS |
| $\varepsilon_{tp}$ | 0.05 | pct | Term-premium shock | calibrated |
| $\varepsilon_{ustp}$ | 0.06 | pct | US 10Y term-premium gap | calibrated |
| $\varepsilon_{lh}$ | 0.0882 | pct | Mortgage-rate (lending-spread) residual | OLS |
| $\varepsilon_{COE}$ | 0.1 | pct | Equity (cost-of-equity) spread shock | calibrated |
| $\varepsilon_{LB\,firms}$ | 0.1 | pct | Bank-lending (firms) spread shock | calibrated |
| $\varepsilon_{BBB}$ | 0.1 | pct | BBB-bond spread shock | calibrated |
| $\varepsilon_{lev}$ | 1.403 | pp | NFC leverage-gap AR residual (reporting satellite) | OLS |
| $\varepsilon_{BLR}$ | 0.05 | — | Bank-Lending-Rate nowcaster | calibrated |
| $\varepsilon_{MAPI}$ | 0.50 | — | Mortgage Asset-Price Indicator nowcaster | calibrated |
| $\varepsilon_{MAPU}$ | 0.30 | — | Mortgage Asset-Price Underwriting nowcaster | calibrated |

### B.6 Trade, deflator and government-demand shocks (14)

The RER-gap and trade-volume innovations, the eight deflator-inflation shocks (including the
idiosyncratic fuel-import price shock of the energy-deflator split), the world-demand trend, and the
government-consumption demand shock.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_s$ | 0.03 | frac | Exchange-rate (RER-gap $s^{gap}$) shock ($\approx$AUD-TWI std 3%) | calibrated |
| $\varepsilon_x$ | 0.01 | frac | Total export ($\Delta\ln x$ ECM) shock | calibrated |
| $\varepsilon_{m\_ne}$ | 0.01 | frac | Non-energy import shock | calibrated |
| $\varepsilon_{m\_e}$ | 0.03 | frac | Energy import shock (more volatile) | calibrated |
| $\varepsilon_{wdr}$ | 0.005 | frac | World-demand (export-market) trend innovation | calibrated |
| $\varepsilon_{pc}$ | 0.15 | pct | Consumption-deflator shock | calibrated |
| $\varepsilon_{pib}$ | 0.5 | pct | Business-investment-deflator shock | calibrated |
| $\varepsilon_{pih}$ | 0.5 | pct | Housing-investment-deflator shock | calibrated |
| $\varepsilon_{px}$ | 0.5 | pct | Export-price shock | calibrated |
| $\varepsilon_{pm\_ne}$ | 0.5 | pct | Non-energy import-price shock | calibrated |
| $\varepsilon_{pm\_e}$ | 2.0 | pct | Energy import-price shock (volatile) | calibrated |
| $\varepsilon_{pfuel}$ | 11.4180 | pct | Idiosyncratic fuel-import price shock (6457 MPI SITC-3 residual vs $\beta_{fp}\,pcom$; refinery margins/composition) | OLS |
| $\varepsilon_{pg}$ | 0.5 | pct | Government-deflator shock | calibrated |
| $\varepsilon_g$ | 0.003 | frac | Government-consumption growth shock | calibrated |

The fuel shock $\varepsilon_{pfuel}$ was carved from the commodity block in the ECB-MC deflator
alignment: the energy-import deflator no longer moves one-for-one with the A\$ commodity price but
carries a large idiosyncratic residual (11.42 %/q, the SITC-3 refined-fuel MPI residual against
$\beta_{fp}\,pcom$). It reaches *only* the energy-import deflator chain, whose GDP-E weight
($w_{m,e}=0.05$) is small, so its aggregate footprint is minor.

### B.7 Fiscal and tax-instrument shocks (5)

The government-investment growth shock and the four behavioural tax instruments (GST, PAYG, CIT, and
the property-tax rate gap).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{ig}$ | 0.006 | frac | Government-investment growth shock ($\approx$2× $\varepsilon_g$) | calibrated |
| $\varepsilon_{\tau,GST}$ | 0.001 | frac | GST effective-rate gap | calibrated |
| $\varepsilon_{\tau,PAYG}$ | 0.002 | frac | PAYG effective-rate gap | calibrated |
| $\varepsilon_{\tau,CIT}$ | 0.003 | frac | CIT effective-rate gap | calibrated |
| $\varepsilon_{\tau,prop}$ | 0.0005 | frac | Property-tax effective-rate gap | calibrated |

### B.8 Labour-supply and vacancy shocks (7)

The four-margin effective-labour-supply rebuild (population × participation × hours ×
$(1-u^*)$) carries both cyclical-gap and trend innovations for the NAIRU, participation and hours
margins, plus the population-trend innovation. The seventh member, $\varepsilon_v$, is the
vacancy-posting innovation of the new labour-market Beveridge/vacancy block (default variant 2, the
PEER-A buffer-stock).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{u^*}$ | 0.1 | pp | Trend-NAIRU innovation (enters effective supply via $1-u^*$) | calibrated |
| $\varepsilon_{lfp}$ | 0.001 | frac | Participation-gap innovation | calibrated |
| $\varepsilon_h$ | 0.005 | frac | Hours-per-worker-gap innovation | calibrated |
| $\varepsilon_{lfpstar}$ | 0.0008 | frac | Trend-participation innovation (ABS 6202) | calibrated |
| $\varepsilon_{hstar}$ | 0.002 | frac | Trend-hours innovation (mirror $\varepsilon_h$) | calibrated |
| $\varepsilon_{\bar{pop}}$ | 0.0005 | frac | Population-trend growth innovation | calibrated |
| $\varepsilon_v$ | 0.089 | frac | Vacancy-posting (unmet labour-demand) innovation — Beveridge block | OLS |

The vacancy shock $\varepsilon_v$ hits the log-vacancy-rate gap $v^{gap}$; its standard deviation
(0.089, the log-vacancy-gap AR residual from `estimate_beveridge.m` / `results_beveridge.txt`) is the
only *estimated* std in this group. The Beveridge block is gated (`@#if BEVERIDGE`, default variant
2) and **recursive at its default activation knobs** ($\kappa_\theta=b_{fill,n}=0$): with the knobs
off it feeds nothing back into the core, so $\varepsilon_v$ moves only the diagnostic
vacancy/tightness/matching objects and the core simulation is bit-identical to the pre-block model.
The shock therefore appears in the census and the `shocks;` block, but its aggregate footprint is
zero until a feedback knob is turned on.

### B.9 Housing, wealth and consumption-arc shocks (12)

The household credit/transaction and wealth/income blocks: the house-price residual, the
debt-service-ratio and leverage/turnover laws, the OTC/stamp-duty instrument, the deposit-spread and
deposit-income channels, and the three income-source plus financial-wealth innovations that drive the
OCOR wealth-anchored consumption target and the stock-flow-consistent saving→wealth loop.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{ph}$ | 0.016239 | frac | House-price residual | OLS |
| $\varepsilon_{DSR}$ | 0.4688 | pp | Debt-service-ratio gap residual (endogenous law) | OLS |
| $\varepsilon_{d2y}$ | 0.5 | (gap) | Debt-to-income (leverage) gap innovation | calibrated |
| $\varepsilon_{to}$ | 0.5 | (gap) | Housing-turnover gap innovation | calibrated |
| $\varepsilon_{stamp}$ | 0.001 | frac | Stamp-duty rate-gap shock | calibrated |
| $\varepsilon_{dep}$ | 0.05 | pct | Deposit-spread innovation | calibrated |
| $\varepsilon_{dep,inc}$ | 0.25 | pp | Deposit interest-income gap residual | calibrated |
| $\varepsilon_{uc\_tr}$ | 0.0005 | frac | Trend real-user-cost innovation | calibrated |
| $\varepsilon_{wtH}$ | 0.012 | frac | Household labour-income gap innovation | calibrated |
| $\varepsilon_{tr}$ | 0.008 | frac | Transfer-income gap innovation | calibrated |
| $\varepsilon_{prop}$ | 0.015 | frac | Property-income gap innovation (ABS 5206) | calibrated |
| $\varepsilon_{fw}$ | 0.020 | frac | Financial-wealth stock-gap innovation (equities volatile) | calibrated |

### B.10 Foreign / US-bloc shocks (2)

The two remaining United-States-bloc innovations not already in the E-SAT core (§B.2).

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{\bar\imath\,us}$ | 0.01 | pct | US long-run rate-anchor drift | calibrated |
| $\varepsilon_{i\_us}$ | 0.15 | pct | US policy-rate residual | calibrated |

### B.11 Permanent FX, foreign-price and terms-of-trade innovations (3)

Three orthogonal-to-monetary permanent innovations move the FX-bearing price *levels* and the
permanent commodity trend, delivering the permanent exchange-rate pass-through (§D.1 of the manifest:
import 0.571, energy 0.805, export 0.688, consumer 0.143) and the Dutch-disease real-exchange-rate
trend, while leaving the GDP level long-run neutral. $\varepsilon_{tot\_perm}$ drives the
commodity-price trend $pcom^{bar}$ and, via $\bar s$, a permanent appreciation of the RER ($s^{gap}$
@Q200 $\approx +0.07$) without a permanent output loss. Note that $\varepsilon_{e\_perm}$ is
**percent**-class with std **1.0** (a 2026-07-03 units fix): its target $e^{level}$ has percent-class
consumers throughout, so std 1.0 delivers the intended 1% permanent nominal-FX level shift — the
earlier "0.01, fraction" label was the pre-fix mislabelling of the same 1% intent.

| Shock | Std | Class | Description | Status |
|-------|-----|-------|-------------|--------|
| $\varepsilon_{pcm\_f}$ | 1.0 | pct | Permanent foreign-commodity-price level innovation (RW $pcm^f_{level}$) | calibrated |
| $\varepsilon_{e\_perm}$ | 1.0 | pct | Permanent nominal-exchange-rate level innovation (RW $e^{level}$) | calibrated |
| $\varepsilon_{tot\_perm}$ | 0.05 | (perm) | Permanent commodity-price TREND innovation (drives $pcom^{bar}$) | calibrated |

> The $\varepsilon_{tot\_perm}$ std was lowered from a 0.50 placeholder to **0.05**: a permanent
> terms-of-trade shift is rare and small, and the high *observed* commodity persistence is carried by
> the slow transitory reversion ($\lambda_{pcom}=0.10$), not by a large permanent shock. The earlier
> 0.50 over-injected I(1) variance into the real channels and inflated the simulated moments.

### B.12 Belief-VAR shadow innovations (7)

The seven innovation slots of the insulated belief-VAR companion that generates the production-regime
(REGIME=0) and HYBRID-real-leg (REGIME=2) expectations. They are declared in `varexo` but carry **no
explicit `stderr`** (default zero variance) in production simulation: the belief companion is
deliberately policy/GE-decoupled, so under the production VAR it reads these shadow slots rather than
the live gaps.

$$\varepsilon_{var,c},\ \varepsilon_{var,ib},\ \varepsilon_{var,ih},\ \varepsilon_{var,n},\ \varepsilon_{var,pQ},\ \varepsilon_{var,rKB},\ \varepsilon_{var,yh}\quad(\text{std}=0).$$

### B.13 Shock-count reconciliation

The twelve groups above partition the census exactly, with no shock listed twice:

| Group | Count |
|-------|-------|
| B.2 E-SAT core | 8 |
| B.3 Supply / PAC behavioural | 10 |
| B.4 Industry-split sectoral | 13 |
| B.5 Financial | 11 |
| B.6 Trade / deflator / government-demand | 14 |
| B.7 Fiscal / tax | 5 |
| B.8 Labour supply / vacancy | 7 |
| B.9 Housing / wealth / consumption arc | 12 |
| B.10 Foreign / US bloc | 2 |
| B.11 Permanent FX / ToT | 3 |
| B.12 Belief-VAR shadow | 7 |
| **Total** | **92** |

Of the 92, **85 carry an explicit standard deviation** and **7** are the zero-variance shadow
innovations of §B.12. A separate measurement-error `shocks;` block — active only under the
Kalman-smoother / shock-decomposition path (OPS=1) — places measurement-error standard deviations on
the ten observables; it lives in $M_.H$, so the production simulation (OPS=0) is byte-identical with
or without it. For the shock decomposition, the 92 shocks are aggregated into seven reporting groups
(Monetary, Commodity/mining, Foreign/FX, Fiscal, Supply/prices, Private demand, Financial).

## Appendix C: Growth- and money-neutrality

AU-PAC is a pure gap/deviation system: every endogenous variable is either a stationary deviation that is zero at the steady state, or a trending I(1) level whose detrended companion is zero at the steady state. The closed-form `steady_state_model` carries no numerical solve; the maximum static residual evaluated at the reduced-form steady state is $4.44\times10^{-16}$ (replacing the Dynare steady-state check disabled by `nocheck`). Two structural properties follow and are the subject of this appendix:

1. **Growth-neutrality.** Every behavioural block is built so that a permanent shift in trend growth passes through to the corresponding level one-for-one, with no drift, no permanent gap, and no residual cointegration error. The mechanism is uniform: error-correction speeds, lagged-difference autoregressions, expectation weights and a minted growth-neutrality residual sum to one, and every *added* regressor is a stationary deviation that vanishes on the balanced-growth path (BGP).

2. **Money-neutrality.** The hysteresis switch $\lambda_{hyst}=0$ (imposed; mandate "DO NOT restore") shuts the only channel through which a transitory gap could leak into trend, so all nominal levels — including the FX-bearing price-level accumulators added by the FR-BDF pricing port and the native nominal expenditure aggregates — revert to their pre-shock value under a monetary shock. Permanence enters *only* through orthogonal permanent innovations.

The model carries **405** declared endogenous variables (source-declared variables plus Dynare auxiliaries), **92** exogenous shocks and **668** declared parameters. The production solution (`-DREGIME=0`, backward VAR) has $\max|\mathrm{eig}(T)|=1.000000$ (unit roots but no explosive root); the two forward configurations are bounded — HYBRID (`-DREGIME=2`, the default) $\max|\mathrm{eig}|=1.0875$, full-MCE (`-DREGIME=1`) $\max|\mathrm{eig}|=2.0577$ ($\le 2.0589$) — and all three Blanchard–Kahn gates PASS (Dynare 7.0-arm64 / MATLAB R2026a). We state the neutrality results as propositions with sketches; the full algebra is in the per-block chapters cited.

### C.1 The balanced-growth construction

All real aggregates share a single master drift. Labour-augmenting (Harrod-neutral) productivity grows at $g_{prod}=g_{\lambda N}=0.40$ %/quarter and population/labour-force at $g_{pop}=0.35$ %/quarter, so the BGP real-output drift is

$$g_y \;=\; g_{prod} + g_{pop} \;=\; 0.40 + 0.35 \;=\; 0.75 \quad\text{(\%/quarter)}. \tag{Appendix C.1}$$

The productivity input is labour-augmenting: labour productivity grows at $g_{\lambda N}$ directly (the retired Hicks-residual conversion $g_{\lambda N}/(1-\alpha)$ is gone), so a productivity gain reaches GDP exactly one-for-one with the desired capital deviation $k^*\to0$. Every real-aggregate long-run drift is pinned to the master value $g_y$ by construction: $g_c=g_{ib}=g_{ih}=g_x=g_m=g_g=g_{world}=g_{qm}=g_y=0.75$. The steady-state assignments place each gap at zero, each anchor at its calibrated pin ($\bar\imath=i_{ss}$, $\bar\pi_{au}=\pi^{ss}_{au}$, …), and each growth-rate variable at its drift ($\Delta\ln c=g_c$, $\Delta\ln n=g_{pop}$, $\Delta\ln Q^*=g_y$).

**Proposition C.1 (sector-drift offsets keep $\Delta\ln Q^*\equiv g_y$).** Aggregate potential growth is the GVA-weighted sum of the five sector potential growths,
$$\Delta\ln Q^*_t = w^{QN}_m\,\Delta\ln Q^{*,m}_t + w^{QN}_{nm}\,\Delta\ln Q^{*,nm}_t + w^{QN}_{nmk}\,\Delta\ln Q^{*,nmk}_t + w^{QN}_{dw}\,\Delta\ln Q^{*,dw}_t + w^{QN}_{ag}\,\Delta\ln Q^{*,ag}_t, \tag{Appendix C.2}$$
with weights $w^{QN}=(0.1180,\,0.5830,\,0.1849,\,0.0928,\,0.0213)$ for mining, non-mining market, non-market, dwellings and agriculture, $\sum w^{QN}=1$. The non-mining-market drift is not free but *offset-derived*,
$$g_{qnm} = \frac{g_y - w^{QN}_m\,g_{qm} - (w^{QN}_{nmk}+w^{QN}_{dw}+w^{QN}_{ag})\,g_y}{w^{QN}_{nm}},$$
which with $g_{qm}=g_y$ and $\sum w^{QN}=1$ resolves to $g_{qnm}=g_y$. The offset construction guarantees the VA-weighted aggregate trend (Appendix C.2) is *exactly* $g_y$ regardless of any individual sector drift, so re-pinning one sector's drift cannot break the aggregate BGP.

*Sketch.* Substitute the offset for $g_{qnm}$ into Appendix C.2 on the BGP (where each $\Delta\ln Q^{*,j}=g_{qj}$): the $w^{QN}_{nm}\,g_{qnm}$ term cancels the numerator algebraically, leaving $\Delta\ln Q^*=g_y$. The independent reconciliation variable $\ln Q^{N,\mathrm{recon}}=\sum_j w^{QN}_j\ln Q^N_{j}$ re-sums the *level* potentials at the same weights and equals $\ln Q^N$ to floating point (live residual $\approx10^{-13}$ across all shocks) — a no-leakage check on the disaggregation. $\square$

### C.2 The de-drift / gap architecture

Two trends are removed so the working system is stationary. Each I(1) level $\ln X$ carries a de-drifted companion that downstream ECM targets read; for potential output,
$$\ln Q^{N,cyc}_t = \ln Q^{N,cyc}_{t-1} + (\Delta\ln Q^*_t - g_y), \qquad \ln Q^{N,cyc,ss}=0. \tag{Appendix C.3}$$
The aggregate gap is then a *residual*, not an accumulator (the "F2 flip"): realised GDP $\ln Q$ is built bottom-up from sector value-added contributions plus inventories, potential is the weighted-sum $\ln Q^N$, and $\hat y^{au}=\ln Q-\ln Q^N$. This makes the realised gap a production/demand-hybrid residual rather than its own random-walk state, and is the reason a permanent trend shift cannot lodge in the gap: under any permanent supply shock $\ln Q$ and $\ln Q^N$ move together and the residual returns to zero.

The de-drifting is a *transformation, not a smoothing*: it removes the deterministic BGP drift exactly, leaving the stochastic content intact, so the detrended system is bit-identical to the older hand-de-drifted formulation. A little over half of the system is carried in levels (FX-bearing price levels, nominal aggregates, capital and debt stocks) and the remainder in gaps; every level has a de-drifted or stationary-difference companion that is zero at the steady state.

### C.3 Growth-neutrality of the five PAC blocks

**Proposition C.2 (PAC $\sum=1$).** For each of the five PAC behavioural blocks — VA-price (non-mining), consumption, business investment (non-mining), household investment, employment (non-mining) — the error-correction speed $b_0$, the lagged-difference AR coefficients, the expectation weight $\omega$ (the h-vector sum) and a minted growth-neutrality residual $\mathrm{GN}$ sum to one:
$$b_0 \;+\; \sum_k \mathrm{AR}_k \;+\; \omega \;+\; \mathrm{GN} \;=\; 1. \tag{Appendix C.4}$$
Hence a permanent shift in target growth raises the level one-for-one with no permanent gap.

*Sketch.* On a path where the target $X^*$ and the realised level grow at the common trend, the error-correction argument $(X^*_{t-1}-X_{t-1})$ is constant and the difference terms equal the common drift; imposing that the steady-state growth rate equals the target drift forces (Appendix C.4). The growth-neutral gains are *computed*, not free. The two surviving discounting PAC blocks and the re-anchored investment blocks set the analytical gain so the sum holds exactly:
$$\kappa^{pac}_{ib} = \frac{b_{0,ib}(1-\rho_{ib})}{1-(1-b_{0,ib})\beta_{pac}\rho_{ib}} = 0.0763,\qquad \kappa^{pac}_{ih} = \frac{b_{0,ih}(1-\rho_{ih})}{1-(1-b_{0,ih})\beta_{pac}\rho_{ih}} = 0.173,$$
(from the live ECM speeds $b_{0,ib}=0.096$, $b_{0,ih}=0.2974$, the aux persistences $\rho_{ib}=0.694$, $\rho_{ih}=0.699$, and $\beta_{pac}=0.98$), and the consumption block carries an explicit minted residual $\kappa_{c,gn}=0.0608$ on $(\Delta\ln Q^*_{t-1}-g_y)$. The VA-price block error-corrects at the estimated speed $b_{0,pQ}=0.258$; its activity term $b_{2,pQ}=-0.076$ is insignificant and wrong-signed (the genuine activity$\to$VA-price slope runs through the CES cost-push $\gamma_{ULC}+\gamma_{UCK}=0.3488+0.1878=0.5366$, not an ad-hoc Phillips term). The thin mining-investment block is a forward-PAC error-correction equation, and is neutral by inspection: its capacity ratchet inherits trend growth one-for-one through $\Delta\ln k^m$. $\square$

### C.4 Neutrality of the constrained wage Phillips curve and the deflator ECMs

**Wage Phillips.** The wage equation (now estimated on average earnings per employee, AENA) imposes that its inflation-type coefficients sum to one. With the CPI-indexation weight $\gamma_w=0$ (insignificant/wrong-signed in the AENA data) the constraint collapses to
$$\lambda_w + (1-\lambda_w) = 1,\qquad \lambda_w=0.356,$$
so steady-state wage inflation is pinned at trend CPI inflation plus productivity growth via the $(1-\lambda_w)$ loading on $\Delta\ln\mathrm{prod}$, and the wage share is stable on the BGP. The slack slope $\kappa_w=351.7$ (estimated on the present-value unemployment gap $pv_{u\,gap}$ — a slope-on-PV, units-rescaled to fraction class so its effective response is $\approx0.644$ %/q per 1pp $u$-gap) enters *only* through that stationary term, which vanishes on the BGP. Two stationary error-correction legs — the flow wage-norm term $-\lambda_{rw}\,rw^{gap}$ ($\lambda_{rw}=0.03$) and the level anchor $-\lambda_{rw,lvl}\,\ln\!\mathrm{rw}^{level}$ ($\lambda_{rw,lvl}=0.055$, promoted on a DF-GLS clearance) — both have steady-state value zero, so they discipline the labour share back toward its trend without disturbing wage-share neutrality.

**Demand deflators.** Each of the border/domestic deflators is a two-step Engle–Granger ECM whose long-run target is a weight on FX-bearing price *levels* carried as random-walk accumulators off the gap manifold. Neutrality is two-fold: (i) the contemporaneous inflation-type coefficients in each equation sum to one, so a permanent inflation shift passes through one-for-one; and (ii) the error-correction term vanishes identically along any path on which the target level and the realised price level grow at the common trend.

| Deflator (block) | LR target level weights | ECM speed | $\Sigma$ infl. coef |
|---|---|---|---|
| Consumption (P-A) | $0.784\,p^Q_{nm} + 0.216\,p^M_{ne}$ ($\omega_{pc}=0.216$) | $b^{pc}_{ECM}=0.089$ | 1.00 |
| Import, non-energy (P-D) | $0.44\,p^Q_{nm} + 0.56\,\mathrm{pcm}_{aud}$ ($\beta_{0,pm}=0.44$) | $0.026$ | 1.00 |
| Energy import (P-B) | $0.80\,p^{fuel}_{aud} + 0.20\,p^Q_{nm}$ ($\beta_{0,pm,e}=0.80$) | $0.10$ | 1.00 |
| Export (P-E) | $0.32\,p^Q_{nm} + 0.68\,p^{oil}_{aud}$ ($w_{px,va}=0.32$) | $0.035$ | 1.00 |
| VA price ↔ real RER (P-F) | $+\theta_{rer}(\mathrm{pcm}_{aud}-p^Q_{nm})$, $\theta_{rer}=0.0067$ | — | 1.00 |

The cointegrating EG-ADF statistics for the new ECMs are borderline ($-1.5$ to $-2.8$ against the $-3.4$ threshold): the roughly half-century foreign-price trend prevents AU data from sharply separating the long-run weights, so the LR weights are FR-BDF-anchored while the ECM *speeds* and short-run pass-throughs are AU-estimated and (except the export speed, $t=-1.53$) significant. This is disclosed candidly; the neutrality *property* is independent of the weight identification.

### C.5 Money-neutrality and the permanent-FX orthogonality

The FR-BDF port adds three permanent nominal accumulators off the gap manifold — the foreign-price level `pcm_f_level`, the nominal exchange-rate level `e_level`, and the world-oil level `p_oil_usd_level` — feeding the composite import-price levels and the deflator-level accumulators. The exchange-rate level is built as a random walk off the gap manifold,
$$e^{level}_t = e^{level}_{t-1} + \varepsilon^{e,\text{perm}}_t + \bigl(100\,(s^{gap}_t - s^{gap}_{t-1}) + (s^{bar}_t - s^{bar}_{t-1})\bigr). \tag{Appendix C.5}$$
The $\times100$ bridge on the fraction-class gap delta and the raw percent-class trend delta $s^{bar}=-\theta_{rer,com}\,pcom^{bar}$ put the full real RER change (trend plus gap) into the percent-class nominal level.

**Proposition C.3 (permanent-FX orthogonality reconciles ERPT with money neutrality).** The nominal-FX level carries a *permanent* component only through the orthogonal innovation $\varepsilon^{e,\text{perm}}$ (and its sibling accumulators theirs through $\varepsilon^{pcm,f}$, $\Delta\ln pcom$, and the permanent commodity trend in $s^{bar}$), each orthogonal to the monetary shock $\varepsilon^i$. Under a monetary shock the only contribution to $e^{level}$ is the cumulated stationary RER gap $\sum_t\Delta s^{gap}_t = s^{gap}_\infty - s^{gap}_0$; since $s^{gap}$ is a mean-reverting AR process ($\rho_s=0.775$) it returns to zero, the cumulated deltas net to zero, and the FX level — hence every FX-bearing price level and every nominal aggregate (a sum of a real level and a price level) — reverts to its pre-shock value. A *permanent* FX move passes through permanently; a *transitory* (monetary) FX move washes out. The two channels are separated by construction, so permanent exchange-rate pass-through coexists with long-run money neutrality.

*Confirmation 1 — transitory (money neutrality).* A 100bp monetary tightening in the production VAR ($\max|\mathrm{eig}(T)|=1.0$) drives the output gap to its trough $\hat y^{au}=-0.339\%$ @Q7 and the AUD to $s^{gap}=-0.624\%$ @Q6; the cyclical and inflation variables revert within the window ($\pi_{au}\,-0.058$ %/q, $\pi_w\,-0.106$ %/q, $s^{gap}\to0$, gap end $-0.005\%$) while the real-GDP *level* completes reversion only over a multi-hundred-quarter horizon. The cumulated-delta argument guarantees no *permanent* level shift: money neutrality holds in levels, just slowly. Under the two forward regimes the gap trough deepens monotonically as the financial jumpers amplify — VAR $-0.339\%$ $<$ full-MCE $-0.378\%$ $<$ HYBRID $-0.386\%$ — but all three revert.

*Confirmation 2 — permanent (real-neutral pass-through).* A permanent depreciation via $\varepsilon^{e,\text{perm}}$ (normaliser $e^{level}@\mathrm{Q200}=0.01000$) is permanent and real-neutral. The surviving pass-through is asymmetric — fast and near-complete at the border, low at the consumer and on domestic VA:

| Price level @Q200 | level | pass-through |
|---|---|---|
| Import (non-energy) $p^M_{ne}$ | $+0.00571$ | **0.571** |
| Energy import $p^M_e$ | $+0.00805$ | **0.805** |
| Export $p^X$ | $+0.00688$ | **0.688** |
| Consumer $p^C$ | $+0.00143$ | **0.143** |
| VA price (non-mining) $p^Q_{nm}$ | $+0.00025$ | **0.025** |

with $\ln Q$, $s^{gap}$, $\hat y^{au}$ all $\approx 0$ @Q200: the real economy is untouched and only nominal levels move permanently. The low consumer ERPT (0.143, via the $\omega_{pc}=0.216$ import weight in $\pi^c$) is the documented AU consumer-price fact, now carried correctly rather than washing out to zero as in the pre-port gap deflators. A *permanent* terms-of-trade shock ($\varepsilon^{tot,\text{perm}}$, the Dutch-disease RER trend with $\theta_{rer,com}=0.107$) is likewise real-neutral on the GDP level ($\ln Q@\mathrm{Q200}\approx0$; VAR reversion gate PASS) but leaves a permanent real-exchange-rate trend (the RER appreciates via $s^{bar}=-\theta_{rer,com}\,pcom^{bar}$): Dutch disease appears as a permanent relative-price/RER shift, not a permanent output loss.

### C.6 Long-run neutrality of every added gap state ($\lambda_{hyst}=0$)

The blocks added since the prior draft — the wealth/income→consumption arc, OTC/stamp-duty, leverage/turnover, NAIRU/participation/hours effective labour supply, the Tobin-Q capital accelerator, and the recursive Beveridge/vacancy diagnostics — are each built so that neutrality is preserved by construction. Two arguments cover them.

**Proposition C.4 (every added regressor is a stationary deviation).** Every new gap state ($wt^{gap}_H$, $tr^{gap}_H$, $prop^{gap}_H$, $fwstock^{gap}$, $wealth^{gap}$, $d2y^{gap}$, $to^{gap}$, $\tau^{gap}_{stamp}$, the participation/hours/NAIRU margins, and the vacancy/tightness objects $v^{gap}$, $\theta^{gap}$, $f^{gap}$) is a mean-reverting AR map driven only by *other* stationary gaps, with steady-state value zero. The wealth/income arc forms a finite cascade of stable AR maps — a labour-income boom raises saving, lifts the financial-wealth stock, and unwinds completely — and the only potentially non-reverting driver, the net-foreign-asset ratio `nfa_gdp`, is held out of the wealth composite ($\kappa_{nfa}=0$) so no permanent NFA level can leak into consumption. The Beveridge block is recursive at its activation knobs' default zero ($\kappa_\theta=b_{fill,n}=0$): the vacancy/tightness/convex-$u$ objects feed nothing back into the core, so the model is bit-identical to the pre-block system and adds only diagnostics. Because every leg the arc adds to the consumption target $\hat c$ and short-run law is *additive in gap space*, each vanishes on the BGP and contributes nothing to the Appendix C.4 growth-neutrality residual.

**Proposition C.5 (the only trend-leakage channel is gated off).** The single equation through which a transitory gap could enter trend is the supply-employment law,
$$\Delta\ln\bar N^*_t = \Delta\ln\overline{pop}_t + \Delta emprate_t + \Delta\ln lfp^*_t - \lambda_{hyst}\,\sigma_{ces}\,rw^{gap}_t, \tag{Appendix C.6}$$
whose $-\lambda_{hyst}\,\sigma_{ces}\,rw^{gap}$ term is the *only* path by which a transitory real-wage gap could leak into trend employment. With $\lambda_{hyst}=0$ it is dead (and the same switch gates two reporting-only investment-trend bars). Trend employment is therefore pure labour-supply headcount growth = population $\times$ participation $\times(1-u^*)$, where the NAIRU enters through the employment-rate growth $\Delta emprate=-(\Delta u^{*gap})/(100-u^*_{ss})$, log-linearised about the steady-state employment rate; the $(100-u^*_{ss})=95.5$ denominator (with $u^*_{ss}=4.5$) is why a 1pp NAIRU cut is a $+1.047\%$ employment-rate rise, not $+1\%$. Hours and participation enter as log deviations with unit coefficient (no base correction). The model is therefore long-run neutral.

*Verification.* In the production VAR, de-drifted potential reverts after a transitory shock ($\ln Q^{N,cyc}\to0$ by long horizons) and trend potential $\ln N^*\equiv 0$. The monetary "hump" in potential under the forward regimes reverts likewise; it is a genuine slow-reverting capacity channel (investment $\to$ capital $\to$ potential, non-mining depreciation $\delta_k\approx0.0134$, multi-decade half-life), *not* permanent hysteresis. The permanent supply experiments confirm the construction works in the intended direction: $+1\%$ population $\to$ GDP $+0.991\%$ (1:1, converging to $+1.000$; per-capita $\approx0$); $-1$pp NAIRU $\to$ GDP $+1.05\%$ (via the effective-labour-supply $(1-u^*)$ margin, with $\rho_{ustar}=1$ imposed for the permanent scenario); $+1\%$ trend hours $\to$ GDP $+1.000\%$; $+1\%$ trend participation $\to$ GDP $+1.000\%$; $+1$ s.d. Harrod-neutral productivity $\to$ GDP $+1.068\%$ (1:1, $k^*\to0$). Each permanent shock lands one-for-one on the level and leaves the per-capita gap, the rate gap and $s^{gap}$ at zero — the operational definition of growth-neutrality holding jointly with money-neutrality.

## Appendix D: h-vector decomposition

This appendix documents the **h-vectors**: the frozen closed-form expansions that turn each block's
infinite forward expectation sum into a finite linear combination of lagged states in the production
(VAR) regime. It is a technical companion to the expectations chapter (§3): there the role of the five
present-value (PV) objects and the six PAC blocks is set out economically; here we record *how* the
forward sums are operationalised, *how* the five PV objects map onto the belief-VAR companion, and the
machine-precision reproduction of the underlying $\chi$ / PV operator against the FR-BDF source.

Throughout, $\beta$ denotes a subjective discount factor, $\Phi$ the companion matrix of the belief VAR,
$\chi$ the PAC effective discount root, $b_t$ the vector of insulated belief states, and $X_t$ the
vector of model states a given PAC host loads. All gap and growth states are zero at steady state.

### Appendix D.1 What the h-vectors are

Each behavioural PAC block (consumption, the two investment blocks, employment, the VA-price) is the
first-order condition of a cost-minimisation over deviations from a target $y^*$ and $m$ differences of
the decision variable (the microfoundation is derived in §3.3). That FOC produces an error-correction
equation whose forward-looking element is a discounted sum of expected **target growth**,

$$\text{pac}_t \;=\; \sum_{i=0}^{\infty} d_i\,\mathbb{E}_t\,\Delta y^{*}_{t+i},\qquad
d_i \;=\; \frac{c_y}{c_y+c_\Delta}\,\chi^{\,i}, \tag{Appendix D.1}$$

where $\chi$ is the smallest stable root of the depth-$m$ characteristic polynomial and the weights
$d_i$ are normalised so that the **coefficient on $\mathrm{PV}(\Delta y^*)$ in the estimated regression
is structurally $+1$** (Lemoine et al. 2019, §3; reproduced as wp1044 §3.2). That $+1$ restriction is
the testable content of the PAC framework.

Under **VAR-based (production) expectations** the conditional forecast of the state at horizon $i$ is
$\mathbb{E}_t X_{t+i} = \Phi^{i} X_{t-1}$, so the infinite sum collapses to a *single* linear form in the
contemporaneous lagged state,

$$\text{pac}_t \;=\; \Big[\textstyle\sum_{i\ge 0} d_i\,e_{y^*}^{\prime}\Phi^{\,i}\Big]X_{t-1}
\;=\; h_0 + \mathbf{h}^{\prime}X_{t-1}, \tag{Appendix D.2}$$

and the row vector $\mathbf{h}$ (with constant $h_0$) is the **h-vector** for that block. It is a frozen
*policy-function literal*: the geometric operator $(I-\chi\Phi)^{-1}\chi\Phi$ pre-multiplied into the
target-state selector, evaluated once at the belief-VAR companion and written verbatim into the model.
The h-vectors are therefore neither hand-set nor separately estimated — they are machine-generated by
the regeneration pipeline (§D.4) and recomputed whenever the belief companion changes. Under the
forward (MCE / HYBRID) regimes the same host instead carries a live recursion (e.g. for consumption,
$\text{pac}^{c}_t=(1-b_{0c})\beta_{pac}\,\text{pac}^{c}_{t+1}+b_{0c}\Delta\hat c_t$, a hand-rolled $m=1$
forward PAC), and the h-vector is bypassed.

The production model carries **six** live h-vectors — `h_pac_c` (consumption), `h_pac_ih` (housing
investment), `h_pac_pQ_nm` (non-mining VA-price), `h_pac_ib_nm` (non-mining business investment),
`h_pac_n_nm` (non-mining employment), and the mining leg `h_pac_ib_m` (mining business investment).
Each is a constant plus a block-specific set of lagged-state loadings (between twenty and twenty-three
per block: consumption 23, non-mining VA-price 22, non-mining business investment 22, mining business
investment 21, non-mining employment 21, housing investment 20), spanning the four cyclical sector gaps
($\hat y^{nm}$, $\hat q^{m}$, $\hat y^{nmk}$, $\hat y^{dw}$), the belief policy-rate / inflation /
unemployment / US-gap and FX ($s^{gap}$) states, the price legs ($\pi^Q$, $\pi^m$, $\Delta\ln pcom$),
and each block's own realised target-projection state (e.g. `c_hat`, `ib_m_hat`). Two clones
(`h_pac_ib_nm`, `h_pac_ih`) carry the FR-BDF growth-neutral $\kappa_{pac}(X-\text{target})$ form on the
VAR side rather than a frozen literal; the rest are literals.

### Appendix D.2 The five PV objects and the insulated belief companion

Distinct from the PAC h-vectors are the **five present-value objects**, which enter as recursive
constraints in the structural identity layer (not inside the PAC expansion): `pv_yh`
(permanent-income → consumption target), `pv_u_gap` (unemployment → wage Phillips slack), `pv_i`
(short-rate → 10-yr yield), `pv_i_uip` (forward AU−US rate differential → exchange rate), and
`pv_r_lh_gap` (real lending-rate → consumption / housing). Each switches between a backward VAR branch
(production) and a forward jumper at a single compile-time switch `-DREGIME=N`, with per-object modes
*derived* from `REGIME` (0 = VAR, all backward; 1 = full-MCE, all forward; 2 = HYBRID, only the three
financial objects forward).

In the **forward branch** each PV is a geometric jumper at its own discount factor:

$$pv^{yh}_t=(1-\beta_c)\,\widehat{yh}_t+\beta_c\,pv^{yh}_{t+1},\qquad
pv^{u}_t=(1-\beta_w)\,u^{gap}_t+\beta_w\,pv^{u}_{t+1}, \tag{Appendix D.3}$$
$$pv^{i}_t=(1-\kappa_{10})\,i^{au}_t+\kappa_{10}\,pv^{i}_{t+1},\qquad
pv^{iuip}_t=(1-\beta_{uip})\big[(i^{au}_t-\bar\imath_t)-(i^{us}_t-\bar\imath^{us}_t)\big]+\beta_{uip}\,pv^{iuip}_{t+1}, \tag{Appendix D.4}$$

with $\beta_c=0.95$, $\beta_w=0.98$, $\kappa_{10}=0.97$ ($\approx$10-yr duration), $\beta_{uip}=0.92$ — all
calibrated subjective discounts (unidentified), and $pv^{rlh}$ a $\beta_c$ jumper on the real
mortgage-rate gap.

In the **VAR branch** (production) each PV is instead a frozen literal projection onto the *lagged*
belief states $b_{t-1}$ plus the three price legs:

$$pv^{\bullet}_t \;=\; \mathbf{h}^{\bullet\prime}\,b_{t-1}\;+\;(\text{piQ / pi\_m / dln\_pcom legs})\;+\;(\text{realised-target lag, where present}). \tag{Appendix D.5}$$

For example the consumption PV loads eleven belief states plus a $+0.3991\,\widehat{yh}_{t-1}$
target-persistence term on the income-to-output ratio gap (`yh_ratio_hat`); the term-structure PV
`pv_i` carries an exact $+1.0\,\bar\imath_{t-1}$ pass-through so the projected level is
steady-state-exact ($pv^{i}\!\to\! i_{ss}$); and `pv_i_uip` uniquely carries a small contemporaneous
$-0.08\,(i^{us}-\bar\imath^{us})$ and a `pi_us_gap` leg ($-0.0602$) — the only PV object with explicit
foreign-rate content. These literals were minted from the *same* belief companion vintage as the
h-vectors, so the two devices are mutually consistent.

The belief states $b_t$ are an **insulated companion VAR** — a self-contained satellite (non-mining,
mining, non-market and dwellings gaps; belief policy rate, inflation, unemployment, and US output gap)
driven by the model's *own* structural shocks but **one-way coupled**: live general-equilibrium states
never feed $b_t$. This insulation breaks the
$i^{gap}\!\to\! pv\!\to\! s^{gap}\!\to\!\text{trade}\!\to\!\hat y\!\to\!\text{Taylor}\!\to\! i^{gap}$
resonance that would otherwise destabilise an un-insulated pure VAR. Within the companion, the belief
policy-rate row is a **monotone AR(1) at $a_{1,i}=0.85$** (the Fix-C re-specification; the old
$\lambda_i^{belief}=0.1$ "detune" is retired and its parameter declared-but-unused) and responds to the
**unemployment gap** ($\beta_{u}^{belief}=9.90$ in model units — the ESAT-BVAR 2026-07-03 final,
entering the *contemporaneous* belief unemployment gap under a triangular $A_0$; this superseded the
earlier $2.73$ lag-feedback compromise, which was explosive under lag-1 feedback), and the belief
Phillips uses a *frozen* coefficient vintage (`*_belief`) matching the h-vector minting vintage,
deliberately distinct from the live CPI block.

This is a knowing departure from FR-BDF / ECB-MC, where the E-SAT satellite reproduces the model's own
policy rule (belief–live consistency). AUSPAC trades exact consistency for the insulation that bounds
the backward regime; the cost is a documented **seam** — the belief companion forecasts blind to the
$I(1)$ level content that each host error-corrects toward (e.g. ECB-MC likewise omits the house-price
state from its residential-investment belief, so the seam sits within the reference family).

A second, deliberate seam concerns the labour-market vacancy / Beveridge buffer-stock block (`v_gap`,
`theta_gap`, `f_gap`, `q_gap`, `vstar_gap`, and the convex measured-unemployment object `u_meas_bev`).
Those variables are **not** carried in the belief companion and appear in **no** h-vector or VAR-branch
PV literal: the companion states are unchanged by the block's addition. This is consistent by design —
the block is recursive at its activation knobs' default of zero ($\kappa_\theta=b_{fill,n}=0$), so it
feeds nothing back into the core and the expectation machinery is untouched. The vacancy states matter
for the forward projections only if a feedback knob is turned on (tightness→wage $\kappa_\theta$, or
filling→employment $b_{fill,n}$), at which point a belief-companion regeneration (§D.4) would be
required to admit them; until then the omission is a zero-cost, documented seam.

### Appendix D.3 The $\chi$ / PV operator and its machine-precision reproduction

The two ingredients behind every h-vector are (i) the effective discount root $\chi$ — the smallest
stable root of the depth-$m$ characteristic polynomial of (Appendix D.1), and (ii) the present-value
operator $\mathrm{PV}=(I-\chi\Phi)^{-1}\chi\Phi$ that maps the belief companion $\Phi$ into the
discounted-sum projection. Two faithfulness conditions must hold for the construction to be valid: the
closed-form operator must equal the truncated geometric sum $\sum_{h\ge 1}(\chi\Phi)^h$, and the
operator must be convergent, $\chi\cdot\max|\mathrm{eig}(\Phi)|<1$.

Both were verified for all five fitting blocks against an independent MATLAB re-implementation
(`verify_pac_chi_pv.m`, reading the estimation-side companion in `results_*.mat`); Table D.1 records the
result. The operator reproduces the geometric sum to **machine precision** (worst case
$9.4\times10^{-16}$) and is convergent in every block ($\chi\cdot\max|\mathrm{eig}(\Phi)|<1$). Where the
stored lag structure permits an independent re-solve, $\chi$ is reproduced from the characteristic
polynomial. Table D.1 is the last-recorded estimation-side verification; the production h-vector
literals in `au_pac.mod` were subsequently regenerated from a later belief companion (see the caveats
below the table), so the operator-faithfulness result carries over structurally while the individual
loadings are those quoted from `au_pac.mod`.

**Table D.1 — $\chi$ / PV-operator reproduction (`verify_pac_chi_pv.m`; $\beta=0.98$ calibrated; source: wp736 / wp1044 §3.3)**

| Block | $\chi$ | $\chi\cdot\max\lvert\mathrm{eig}(\Phi)\rvert$ | operator vs geom-sum | $\chi$ re-solved | target state | $h$ on target |
|---|---|---|---|---|---|---|
| VA-price | 0.1736 | 0.1725 | $9.4\times10^{-16}$ | (n/a) | $\hat u$ | 0.2048 |
| Consumption | 0.0100 | 0.0094 | $6.9\times10^{-18}$ | (n/a) | $\hat u$ | 0.0104 |
| Employment | 0.3679 | 0.3406 | $5.0\times10^{-15}$ | 0.3680 | $\hat n^{S}$ | 0.3502 |
| Housing inv. | 0.05779 | 0.05415 | $1.9\times10^{-15}$ | (n/a) | $IH^{gap}$ | 0.3048 |
| Business inv. | 0.5921 | 0.5542 | $8.4\times10^{-15}$ | 0.5921 | $\hat q$ | −0.0029 |

The construction also matches the FR-BDF source structurally. The current production `h_pac_pQ_nm`
literals (the values written into `au_pac.mod`) carry the same regressor structure and orders of
magnitude as wp1044 Table 3.3.4 — rate gap $i^{gap}$ $-0.0059$ (FR $-0.0035$, same sign/order), wage
inflation $\pi_w$ $+0.0534$ (FR $+0.0050$, same sign), output gap $\hat y^{nm}$ $+0.0734$ (FR $-0.0021$,
same order of magnitude), and the unemployment gap $+0.0689$. Two caveats keep this honest. First, the
unemployment-gap loading is now **positive** ($+0.0689$), whereas the FR value and AUSPAC's earlier
estimation-side companion were both mildly negative ($\sim -0.014$); the sign flipped when the belief
companion was regenerated after the Taylor-on-unemployment (B1) swap and the stronger belief-rate
feedback ($\beta_u^{belief}=9.90$), which reordered the projected co-movement of $u$ and the VA-price
target. Second, the standalone `verify_pac_chi_pv.m` VA-price comparison table (rate gap $-0.0077$,
u-gap $-0.0121$, wage $+0.0535$, output $+0.0102$) reflects the **estimation-side** companion vintage
that predates that regeneration, not the current production literals; only the wage-inflation and
target-persistence loadings are essentially unchanged across the two. The target-state persistence
($0.0332$ vs FR $\sim 0.62$) is the one large, stable difference, and traces to the lower AU target-AR
$\rho_{pQ}^{aux}=0.334$ vs FR $\sim 0.95$ — an estimated AU property, not a defect.

One tooling caveat is recorded for honesty: the **estimation-side** stored $\chi$ for employment
($0.21$) is not a root of its own stored characteristic polynomial (the only real root in $[0,1)$ is
$0.40$), i.e. the stored $\chi$ was inconsistent with the stored lag coefficients. This affected only
the *estimation* PV regressor; the **production** `h_pac_n_nm` was taken directly from Dynare's
`pac.print()` and re-verified bit-identical, so the production model is unaffected.

### Appendix D.4 The regeneration pipeline (Phase T policy-function workflow)

The h-vectors and the VAR-branch PV literals are produced by a closed-form policy-function workflow
(FR-BDF wp1044 §3.2.3; the Adjemian/Brayton/Zimic semi-structural-Dynare pattern):

1. For each PAC block, Dynare's `pac.print()` is run on a per-block auxiliary file to expand
   `pac_expectation()` as a linear combination of state variables — yielding the `h_pac_*` set.
2. `cherrypick()` extracts simulation-ready equations; `aggregate()` composes them with the structural
   identities into the production `au_pac.mod`.
3. The five PV-object VAR literals are patched from the same belief companion vintage.

The pipeline is re-run whenever the **belief companion** changes — the multi-sector industry split, the
agriculture carve, the wealth/income consumption arc, the demand-determined non-market rebuild, and the
Fix-C / B1 belief-rate and Taylor re-specification each triggered a regeneration and write-back. Each
regeneration is followed by a **belief-sync check** confirming the live and belief rows agree on the
intended structure (the most recent non-market rebuild passed 14/0). Importantly, the FR-BDF deflator
port and the wealth/income arc enter the *realised identity layer only*, so they touched the companion
matrix not at all and required **no h-vector regeneration**: the closed-form expansions printed under
the prior belief remained valid verbatim, and Blanchard–Kahn satisfaction was preserved across the
port. This "no-regeneration when the change is identity-layer-only" property is the documented low-risk
route used to add several blocks without re-opening the belief layer.

### Appendix D.5 Status and limitations

To be explicit about provenance: the **discount factors** ($\beta_c=0.95$, $\beta_w=0.98$,
$\kappa_{10}=0.97$, $\beta_{uip}=0.92$, $\beta_{pac}=0.98$) are calibrated; the **belief-companion
coefficients** are a mix of single-equation OLS estimates (e.g. the belief-IS own-lag
$\lambda_q=0.6769$, the mining utilisation-gap AR $\rho_{qm}=0.6352$, and the shared Taylor inflation
response $\alpha_i=0.3001$) and calibrations (e.g. $a_{1,i}=0.85$, $\beta_u^{belief}=9.90$, the GVA
combination weights); and the **h-vectors / VAR-branch PV literals are machine-generated** from those
inputs — not estimated, not hand-set. AUSPAC's companion is single-equation OLS / calibrated, *not* the ECB-MC / FR-BDF
system-Bayesian (Normal-inverse-Wishart SUR) estimate, and the dual $\lambda_i$ (live $0.9576$ vs
belief $0.85$) is a load-bearing, deliberately disclosed departure. The principal limitation is the
**belief seam** of §D.2: the frozen companion forecasts without the $I(1)$ level content the hosts
error-correct toward, so the projected expectations are internally consistent but not
general-equilibrium-consistent with the live model — a faithful replication of the ECB-MC App E
"backward-VAR PAC, zero leads" authors' choice rather than a bug.

## Appendix E: Complete parameter list

This appendix tabulates **every one of the model's 668 parameters** by name and value, grouped by
block, with the estimated / imposed / calibrated status marked wherever the block specifications
establish it. The single source of truth is the live `dynare/au_pac.mod` at HEAD (default
`-DREGIME=2`, HYBRID; `-DBEVERIDGE=2`, the PEER-A buffer-stock labour-market variant): the values below
are grepped from it by parameter name, and the headline dimensions are read directly off the
Dynare-generated `driver.m` (`M_.param_nbr`, `M_.endo_nbr`, `M_.exo_nbr`). The parameter *declaration*
is identical across the three expectation regimes (`-DREGIME=0` VAR-backward production, `1` full-MCE,
`2` HYBRID) and across the labour-market gate (`-DBEVERIDGE=1` DMP search-and-matching, `2`
buffer-stock); only the compile-time macro switches and a handful of activation knobs differ. A
machine-readable copy of the census ships alongside the model code.

The headline count is **668 parameters** (alongside **405 endogenous variables** and **92 exogenous
shocks**). The status taxonomy follows the project coefficient policy — **IMPOSE** theory targets
(cointegrating long-run weights, balanced-growth drifts), **ESTIMATE** error-correction speeds and
short-run dynamics, and **CALIBRATE** only where a parameter is unidentified by Australian data. Where
a value is a *computed function* of other parameters (the growth-neutral PAC gains, the CES
pass-through composites), it is marked IMPOSED-from. Detailed per-coefficient estimation tables
($t$-statistics, samples, `results_*.txt` source artifacts) live inside the relevant block chapters;
this appendix is the consolidated census.

### E.1 The count: 668, and how it grew from 632

The preprocessor reports **668 declared parameters** (`M_.param_nbr = 668` in `driver.m`). The count
moved from the 632 of the 2026-06-28 vintage in three tranches, all additive:

- the **labour-market vacancy / Beveridge block** (§E.4a) — nine new parameters across the two gated
  variants (`bev_slope`, `kappa_buf`, `b_fill_n`, `kappa_theta`, `xi_match` for the buffer-stock
  default; `rho_v`, `a_v_y`, `a_v_w`, `b_f_n` for the DMP variant);
- the **ECB-MC alignment workflow** — the labour-share level anchor `lambda_rw_lvl` and its employment
  cross-loading `a_n_rw`, the industry-decomposed Okun weights `w_okun_{m,nm,nmk}`, the trade
  expenditure-switching residual loadings `gamma_m_pne`/`gamma_m_pe`, the fuel-price pass-through
  `beta_fp`, and the agriculture export weight `w_x_ag`;
- the **belief-VAR companion expansion** — the FX/government belief states brought in
  `rho_s_belief`, `rho_g_belief`, `phi_g_belief`, `alpha_i_belief`, and eighteen new
  `h_pac_*_var_{g,s}_gap_*` present-value h-vector literals (the $s^{gap}$ and $g^{gap}$ columns added
  to the six PAC h-vector blocks).

The optimal-control forecast (mode 3) and the unemployment floor merged in the same window do **not**
add `.mod` parameters: they live entirely in the forecast harness `dynare/forecast_optcontrol.m` (the
loss weights and the ELB / u-floor bounds are configured there), so they leave the model's parameter
census untouched. They are documented in the forecasting chapter, not here.

The historical `kappa_debt` name-collision fix (2026-06-28) is folded into the above: two distinct
economic objects had collided on the single name `kappa_debt` in the `.mod` source — the **housing
net-equity weight** $\kappa_{debt}=0.3$ (the fraction of mortgage debt netted out of housing wealth in
the consumption-wealth composite) and the **fiscal transfer-rule speed** in the debt-stabilising
government block. Under the old declaration the housing weight, declared last, silently overrode the
fiscal speed to 0.3 (a last-wins assignment); the fix renamed the fiscal speed to
$\kappa_{debt,fiscal}=0.05$, restoring its intended value. Because the fiscal debt-rule block is
**report-only** (it does not feed the production real block), all headline IRFs are bit-identical
across that fix.

The Dynare auxiliary-variable count (**47**: 4 first-difference variables + 9 lag-of-difference
shifts + 34 lead/lag$\geq2$ shifts, from `M_.aux_vars`) is *not* part of the 668; auxiliaries are
minted by the preprocessor and counted among the 405 endogenous variables (which comprise 358 declared
plus 47 auxiliaries).

### E.2 Status taxonomy and how to read the tables

Each table below carries a **Status** column with one of:

| Code | Meaning |
|------|---------|
| EST | Estimated (single-equation OLS / constrained-OLS on ABS data; $t$-stat in the block chapter) |
| IMP | Imposed (theory target / cointegrating weight / FR-BDF-anchored LR coefficient) |
| IMP-f | Imposed-from: a computed function of other parameters (CES composites, growth-neutral PAC gains) |
| CAL | Calibrated (unidentified by AU data; set to a reference-model or steady-state value) |
| SS | Steady-state anchor or balanced-growth drift primitive |
| LEG | Legacy / unused — declared but does not enter any live equation (§E.11) |

Status is assigned where a block spec establishes it; entries left blank are short-run nuisance
coefficients whose status is documented in their block chapter. The two-class units doctrine applies
throughout: fraction-class couplings (display $\times100$) and percent-class couplings (display
$\times1$) are flagged in the relevant chapters and not repeated here.

### E.3 Steady-state anchors and balanced-growth drifts

These pin the analytic, mostly-zero steady state. Gaps are zero, anchors sit at these pins, and
growth-rate variables sit at the balanced-growth drifts.

| Name | Value | Status | Role |
|------|-------|--------|------|
| `i_ss` | 1.0491 | SS | SS quarterly cash rate ($\approx$4.27% p.a.) |
| `pi_ss_au` | 0.625 | SS | SS AU inflation (2.5% p.a., RBA midpoint) |
| `pi_ss_us` | 0.5 | SS | SS US inflation (2.0% p.a.) |
| `i_ss_us` | 0.625 | SS | SS US cash rate |
| `tp_ss` | 0.3 | SS | SS term premium (pp) |
| `u_star_ss` | 4.5 | SS | report-only NAIRU level (pp); `u_star_gap`=0 at SS |
| `g_pop` | 0.35 | SS | population / labour-force drift ($\approx$1.4% p.a.) |
| `g_prod` = `g_lambdaN` | 0.40 | SS | labour-augmenting (Harrod-neutral) productivity drift |
| `g_y` | 0.75 | SS | BGP potential-output drift (= `g_prod` + `g_pop`) |
| `g_c`,`g_ib`,`g_ih`,`g_x`,`g_m`,`g_g`,`g_qm`,`g_qnm`,`g_world` | 0.75 | SS | per-component drifts (all = `g_y`) |
| `delta_k` | 0.0134 | CAL | non-mining capital depreciation (PIM) |
| `delta_k_m` | 0.0154 | CAL | mining depreciation (PIM $\approx$6%/yr) |
| `delta_k_g` | 0.01229 | CAL | public capital depreciation |
| `delta_h` | 0.00718 | CAL | dwellings depreciation |
| `delta` | 0.1989 | CAL | inventory / generic depreciation primitive |
| `uc_k_ss` | 2.47391 | SS | SS real user cost of capital |
| `d2y_ss` | 5.9098 | SS | SS household debt-to-income |
| `dep2y_ss` | 3.1939 | SS | SS household deposit-to-income |
| `nfa_gdp_ss` | 0 | SS | SS net-foreign-assets/GDP (stationarised) |
| `spread_ss` | 0.5 | LEG | legacy generic spread |
| `s_BBB_ss`,`s_COE_ss`,`s_LB_firms_ss` | 0.05 / 0.8 / 0.25 | SS | SS corporate-finance spreads |
| `tau_F_ss`,`tau_G_ss`,`tau_N_ss` | 0.026 / 0.16 / 0.00026 | SS | SS sectoral tax rates |
| `w_F_ss`,`w_G_ss`,`w_N_ss` | −2.8 / −1.6 / 0.08 | SS | SS sectoral wealth/balance pins |

### E.4 CES supply, potential output, and the labour-supply margins

| Name | Value | Status | Role |
|------|-------|--------|------|
| `sigma_nm` | 0.5366 | EST | non-mining CES substitution elasticity (DFD-deflated, $t=12.9$) |
| `sigma_ces` | 0.5178 | EST | aggregate single-sector CES elasticity (legacy / reporting) |
| `alpha_nm` | 0.35 | CAL | non-mining CES capital share |
| `gamma_ulc_nm` | 0.3488 | IMP-f | $(1-\alpha_{nm})\sigma_{nm}$ ULC pass-through |
| `gamma_uck_nm` | 0.1878 | IMP-f | $\alpha_{nm}\sigma_{nm}$ user-cost pass-through |
| `lambda_hyst` | 0 | IMP | potential-output hysteresis OFF (money-neutral; mandate "do not restore") |
| `theta_dem` | 0.05 | CAL | demand→potential trend-cointegration speed (BK-safe) |
| `rho_ynm` | 0.30 | EST | non-mining output-gap AR(1) |
| `lambda_kacc` | 0.05 | CAL | Tobin-Q capital-stock accelerator (PEER-A route) |
| `okun_coeff` | −0.1143 | EST | belief-Okun slope (contemporaneous combination; ESAT-BVAR 2026-07-03) |
| `w_okun_nm`,`w_okun_nmk`,`w_okun_m` | 0.885216 / 0.108147 / 0.006637 | IMP-f | industry-decomposition weights for the aggregate Okun loading (Σ=1) |
| `rho_ustar` | 0.97 | CAL | NAIRU AR (ρ→1 for permanent NAIRU scenarios) |
| `rho_lfp` | 0.85 | EST | participation-gap AR(1) |
| `alpha_lfp_u` | −0.15 | EST | participation loading on unemployment gap |
| `rho_lfpstar` | 0.97 | CAL | trend-participation AR |
| `phi_lfp` | 0.5 | CAL | trend-participation loading |
| `rho_h` | 0.70 | EST | hours-gap AR(1) |
| `alpha_h_y` | 0.50 | EST | hours loading on output gap |
| `rho_hstar` | 0.90 | CAL | trend-hours AR |
| `lambda_h` | 0.10 | CAL | hours adjustment speed |
| `rho_pop` | 0.95 | CAL | population AR |
| `rho_nt` | 0.95 | CAL | net-migration / trend AR |
| `rho_lambdaN` | 0.95 | CAL | labour-augmenting-TFP AR |
| `alpha_k`, `g_lambdaN`, `g_prod` | 0.45 / 0.4 / 0.4 | LEG | single-sector legacy (superseded by Harrod-neutral $\lambda_N$) |

#### E.4a Labour-market vacancy / Beveridge block

The vacancy/matching block is new (merged 2026-07-08). Before it, unemployment was a pure linear
accounting identity — $u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$, with no floor and no way for
excess labour demand to spill into vacancies. A gated `@#if BEVERIDGE` block now supplies one. Two
variants share the same diagnostic objects: `BEVERIDGE=1` is DMP search-and-matching with
free-floating vacancies, and **`BEVERIDGE=2` (the default) is the PEER-A buffer-stock** structure, in
which vacancies are firms' *unmet* labour demand around an equilibrium vacancy rate $v^{*gap}$ tied to
the NAIRU. Both variants are **recursive at their activation knobs' default zero** ($\kappa_\theta =
b_{fill,n} = b_{f,n} = 0$): the block feeds nothing back into the core, so the production model is
**bit-identical** to the pre-block vintage in every regime, and the block adds only vacancy /
tightness / convex-$u$ *diagnostic* objects until a knob is turned on. The wage-curve tightness leg
$+\kappa_\theta\,\theta^{gap}$ and the employment-ECM filling legs $+b_{fill,n}\,q^{gap}_{-1}$ (v2) /
$+b_{f,n}\,f^{gap}_{-1}$ (v1) are the switches; a small positive $b_{fill,n}$ (e.g. 0.10) activates the
buffer and roughly halves the order-1 unemployment response to a 100bp tightening.

Estimated against ABS 6354 job vacancies (via OECD/FRED `LMJVTTUVAUQ647S`, the ABS SDMX endpoint being
unreachable), ABS 6202 unemployment/employment, HP(1600) trends, 1993Q1–2023Q4 (the 2008Q3–2009Q3
survey suspension dropped, COVID dummied; `estimate_beveridge.m`, `results_beveridge.txt`):

| Name | Value | Status | Role |
|------|-------|--------|------|
| `bev_slope` | 0.188 | EST | Beveridge slope: $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$ (equilibrium vacancy rate vs NAIRU; se 0.009, trend-$R^2$ 0.79; full-sample slope −0.194, $t=-18.4$) |
| `kappa_buf` | 4.13 | EST | buffer scale: $v^{gap}=vstar^{gap}+\kappa_{buf}(\hat n-\widehat{\ln n})+\varepsilon_v$ ($t=3.3$; ex-COVID 6.44) |
| `rho_v` | 0.6745 | EST | vacancy-gap AR(1) (DMP variant-1 process; $t=10.2$) |
| `xi_match` | 0.50 | CAL | matching-function elasticity on unemployment (Petrongolo–Pissarides; job-finding $f^{gap}=(1-\xi_{match})\theta^{gap}$, filling $q^{gap}=-\xi_{match}\theta^{gap}$; hires-flow data unavailable) |
| `b_fill_n` | 0 | CAL | v2 activation knob: vacancy-filling friction $q^{gap}_{-1}\to$ employment-ECM speed. Default 0. The reduced-form $\Delta\ln E$-on-$q^{gap}_{-1}$ coefficient (−1.51, $t=-3.3$) is **procyclicality, not the structural filling friction** — not identified without matching-flow data, so it is **not** plugged in |
| `kappa_theta` | 0 | CAL | shared activation knob: tightness $\theta^{gap}\to$ wage curve (pp per unit). Default 0 $\Rightarrow$ wage curve unchanged (bit-identical) |
| `a_v_y`,`a_v_w` | 0.60 / 0.30 | CAL | DMP variant-1 labour-demand pull (output gap) / real-wage drag on vacancy posting (v1 deprecated) |
| `b_f_n` | 0 | CAL | v1 activation knob: job-finding rate $f^{gap}_{-1}\to$ employment-ECM speed. Default 0 $\Rightarrow$ bit-identical |

New endogenous variables: `v_gap, theta_gap, f_gap, u_hat_bev, u_meas_bev` (shared, `BEVERIDGE>=1`)
plus `vstar_gap, q_gap` (variant 2). New shock: `eps_v` (std 0.089). The convex measured-unemployment
level $u_{meas}^{bev}=nairu_{rep}\exp(100\,u^{gap}/nairu_{rep})$ is report-only and floored at zero;
it is how the block delivers the PEER-A / ZLB-style *convexity* — the linear $u^{gap}$ maps to a
strictly positive, asymmetric measured rate. PEER-A itself carries an equilibrium vacancy rate and
defines labour demand as employment plus net vacancies, with no explicit matching function (job-finding
is implicit via long-term-unemployed exit rates); AUSPAC ports that buffer-stock structure and adds the
Cobb–Douglas matching diagnostics on top.

### E.5 PAC reaction coefficients (factor-demand and household blocks)

The five live PAC blocks (VA-price non-mining, consumption, business-investment non-mining,
household-investment, employment non-mining) plus the demand-side `a_*` target loadings. Each
behavioural PAC satisfies the growth-neutrality identity $b_0+\sum\text{AR}+\omega+\text{GN}=1$.

| Name | Value | Status | Block / role |
|------|-------|--------|-------------|
| `a_c_y`,`a_c_yh` | 0.419 / 0.419 | IMP | consumption target: permanent-income / household-income-ratio (ECB unit elasticity) |
| `a_c_i`,`a_c_pi` | −0.48 / 0.48 | EST | consumption target: nominal-rate / inflation gap |
| `a_c_PAYG`,`a_c_u`,`a_c_w` | −0.1 / 0 / 0.05 | EST/CAL | PAYG-tax / unemployment / wealth target loadings |
| `b0_c`,`b1_c`,`b2_c`,`b3_c` | 0.2006 / 0.01 / −0.71 / 0.0265 | EST | consumption ECM speed / AR / rate / output-gap |
| `kappa_c_gn` | 0.0607863 | IMP-f | consumption growth-neutral PAC gain |
| `kappa_inc` | 1 | CAL | permanent-income smoothing |
| `b_PAC_c` | 0.8263 | LEG | retired consumption-PAC weight |
| `a_ib_y`,`a_ib_pi`,`a_ib_u`,`a_ib_CIT` | 0.05 / 0.023 / 0.004 / −0.011 | EST/LEG | business-inv target loadings (`a_ib_CIT` legacy) |
| `b0_ib`,`b1_ib`,`b2_ib`,`b3_ib`,`b4_ib` | 0.096 / 0.33 / 0.11 / 0.69 / −0.03 | EST | business-inv ECM (`b4_ib` legacy) |
| `kappa_pac_ib` | 0.0762673 | IMP-f | business-inv growth-neutral PAC gain |
| `a_ih_y`,`a_ih_i`,`a_ih_pi`,`a_ih_u`,`a_ih_uc` | 0.301 / −0.3132 / 0.3132 / 0 / 0 | EST | household-inv target loadings |
| `b0_ih`,`b1_ih`,`b2_ih`,`b3_ih`,`b4_ih` | 0.2974 / 0.0609 / 0 / 0.2179 / 0 | EST | household-inv ECM (`b4_ih` legacy) |
| `kappa_pac_ih` | 0.179143 | IMP-f | household-inv growth-neutral PAC gain |
| `a_n_y`,`a_n_pop`,`a_n_i`,`a_n_pi`,`a_n_u` | 0.257 / 1 / 0 / 0 / 0 | EST/IMP | employment target loadings (`a_n_pop`=1 unit) |
| `a_n_rw` | −0.0159 | EST | employment target: real-wage / labour-share level cross-loading (ECB-MC alignment) |
| `b0_n`,`b1_n`,`b2_n`,`b3_n`,`b4_n`,`b5_n` | 0.5034 / 0.2391 / −0.0048 / 0.0201 / 0 / −0.0231 | EST | employment ECM |
| `a_pQ_y`,`a_pQ_w`,`a_pQ_i`,`a_pQ_u`,`a_pQ_pi`,`a_pQ_GST` | 0.043 / 0.4367 / −0.021 / −0.021 / 0.007 / 0.05 | EST/IMP | VA-price target loadings |
| `b0_pQ`,`b1_pQ`,`b2_pQ` | 0.2577 / 0.3037 / −0.076 | EST | VA-price (deflator) ECM speed / AR / rate |
| `gamma_ulc`,`gamma_uck` | 0.2951 / 0.2415 | LEG | aggregate ULC / user-cost (superseded by `_nm`) |
| `a_yh_y`,`a_yh_u` | 0.12 / −0.07 | EST | household-income-ratio target |
| `b_PAC_c`,`beta_pac`,`beta_c` | 0.8263 / 0.98 / 0.95 | LEG | retired PAC discounting primitives |

### E.6 Wage- and price-Phillips, monetary policy, term structure

| Name | Value | Status | Role |
|------|-------|--------|------|
| `kappa_w` | 351.7 | EST | wage-Phillips slack slope on `pv_u_gap` (AENA re-land, ESAT-BVAR 2026-07-03; PV-scale rescale of the OLS slope, effective $\approx$0.644 %/q per 1pp u-gap; `results_wage_phillips`) |
| `lambda_w`,`gamma_w` | 0.356 / 0.0 | EST | wage-Phillips inertia / CPI-indexation (AENA per-employee constrained OLS 2026-06-30; indexation insignificant/wrong-signed → 0) |
| `kappa_pi` | −0.0336 | EST | CPI-direct slack slope (insignificant; flat) |
| `kappa_pi_us` | 0.0131 | EST | US Phillips slope |
| `beta_u` | 64.4 | CAL | Taylor rule on **unemployment** gap (live; fraction-class rescale = 0.644 %/q per 1pp u-gap; deep-review M2 units fix 2026-07-03) |
| `beta_u_belief` | 9.90 | CAL | Taylor rule on the unemployment gap (belief VAR; LR-matched to the rescaled live rule under the triangular-A0 contemporaneous specification, ESAT-BVAR 2026-07-03; superseded the 2.73 compromise) |
| `beta_i` | 0.0837 | EST | Taylor rule smoothing/level term (retained declared; live rule uses `beta_u`) |
| `lambda_i` | 0.9576 | EST | live Taylor-rule interest smoothing |
| `lambda_i_belief` | 0.1 | LEG | belief-rate smoothing (retired detune; superseded by Fix-C) |
| `alpha_i`,`alpha_i_live` | 0.3001 / 0.3001 | EST | Taylor response gains |
| `alpha_i_belief` | (belief) | CAL | belief-rate inflation-gap response (own gain, no longer borrowing the live `alpha_i`; ESAT-BVAR 2026-07-03) |
| `a1_i`,`a2_i` | 0.85 / 0 | CAL | belief-rate AR(1) (Fix-C; AR(2) leg off) |
| `lambda_ibar`,`lambda_ibar_us` | 0.985 / 0.985 | CAL | rate-anchor smoothing |
| `lambda_pibar`,`omega_pibar`,`lambda_pibar_us` | 0.93 / 0.3 / 0.93 | CAL | inflation-anchor smoothing |
| `lambda_pi`,`lambda_pi_us` | 0.2588 / 0.6529 | EST | inflation-gap AR |
| `rho_tp`,`rho_ustp` | 0.8807 / 0.9 | EST | term-premium / sovereign-premium AR |
| `beta1_tp`,`beta2_tp` | 1 / 0.3 | IMP/CAL | term-premium expectations / level loadings |
| `rho_u_gap` | 0.946 | EST | unemployment-gap AR |
| `alpha_i_us`,`beta_i_us` | 0.5 / 0.5 | CAL | US Taylor rule |
| `kappa_10` | 0.97 | LEG | retired 10-yr expectations weight |

### E.7 Open economy, FX, and financial accelerator

| Name | Value | Status | Role |
|------|-------|--------|------|
| `alpha_s_uip` | 0.0185 | CAL | UIP / rate-differential FX strength (Fix-C normalised) |
| `alpha_s_pi` | 0.01 | CAL | inflation-differential FX loading (0.05→0.01 2026-07-03: loop gain rose ~100× with the ERPT units repair) |
| `alpha_s_rlong`,`alpha_s_nfa` | 0.02 / 0.002 | CAL | long-rate / NFA-stabiliser FX loadings |
| `beta_s_tot` | 0.0003 | EST | commodity-currency RER channel (re-conditioned) |
| `beta_s_perm` | 0.024 | CAL | permanent-FX RER-trend loading |
| `theta_rer` | 0.0067 | EST | VA-price↔RER backward-ECM speed ($t=5.04$) |
| `theta_rer_com` | 0.107 | CAL | Dutch-disease commodity→RER trend loading |
| `rho_s` | 0.775 | EST | RER-gap AR(1) (delivers money-neutrality) |
| `beta_uip` | 0.92 | CAL | UIP smoothing |
| `nfa_reval`,`theta_nfa` | 0.45 / 0.05 | CAL | NFA revaluation / mean-reversion |
| `beta_m_ne`,`gamma_m_ne`,`b0_m_ne`,`b1_m_ne` | 1 / −0.4 / 0.0625 / 0.095 | IMP/EST | non-energy import LR elasticities / ECM |
| `beta_m_e`,`gamma_m_e`,`b0_m_e`,`b1_m_e` | 1 / −0.19 / 0.11 / 0.38 | IMP/EST | energy import LR / ECM |
| `gamma_m_pne`,`gamma_m_pe` | −0.40 / −0.19 | CAL | import expenditure-switching on the import-price EC residuals (non-energy / energy; S2 final 2026-07-04) |
| `rho_pm_ne`,`alpha_pm_ne`,`rho_pm_e`,`alpha_pm_e` | 0.223 / 0.0568 / 0.1 / 0.05 | EST | import-price AR / loadings |
| `beta0_pm`,`b_ECM_pm_ne`,`b_sr_pm` | 0.44 / 0.0255 | IMP/EST | non-energy import-price LR / ECM speed / SR pass-through (`b_sr_pm`=0.5494) |
| `beta0_pm_e`,`b_ECM_pm_e`,`b_sr_pm_e` | 0.8 / 0.1 / 0.8 | IMP | energy import-price LR / ECM / SR |
| `beta_fp` | 0.9253 | EST | fuel-import price pass-through of the commodity index (gate G4, $t=6.1$) |
| `b0_x`,`b1_x`,`b2_x`,`b3_x` | 0.3749 / 0.0979 / 0.022 / 0.10 | EST/IMP | export ECM (`b3_x`=+0.10, wp1044 theory) |
| `beta_x`,`gamma_x`,`kappa_xq`,`eta_xm` | 1 / 0.4 / 0.1125 / 1 | IMP | export LR elasticities / capacity / resource link |
| `w_x_ag` | 0.10 | CAL | agriculture share of total exports (F8; drought→exports) |
| `w_px_va`,`b_ECM_px`,`b_sr_px` | 0.32 / 0.0347 / 0.5565 | IMP/EST | export-price LR / ECM / SR pass-through |
| `kappa_lev_LB`,`kappa_lev_BBB` | 0.0115 / 0.0191 | EST | leverage-based spread accelerators |
| `rho_lev`,`alpha_lev_y` | 0.934 / 0.4971 | EST | NFC leverage-gap AR / output loading |
| `rho_BBB`,`rho_COE`,`rho_LB_firms` | 0.7611 / 0.92 / 0.7997 | EST | corporate-rate AR |
| `w_BBB`,`w_COE`,`w_LB_firms` | 0.2 / 0.5 / 0.3 | CAL | blended-WACC weights |
| `omega_coe`,`omega_lb`,`omega_bbb` | 0.15 / 0.5188 / 0.1 | CAL | WACC composition |
| `rho_lh`,`omega_lh`,`spread_lh` | 0.7996 / 0.8829 / 0.6851 | EST | mortgage-rate AR / expectations / spread |
| `i_F_prem`,`i_H_prem`,`i_N_prem` | −0.0037 / −0.0007 / −0.001 | EST | sectoral rate premia |
| `rho_wacc`,`kappa_wacc` | 0.9 / 0.038 | LEG | retired WACC smoothing |

### E.8 Sectors, industry split, mining, dwellings, agriculture, non-market, fiscal

| Name | Value | Status | Role |
|------|-------|--------|------|
| `w_qn_m`,`w_qn_nm`,`w_qn_nmk`,`w_qn_dw`,`w_qn_ag` | 0.118 / 0.583 / 0.1849 / 0.0928 / 0.0213 | CAL | GVA-potential shares (Σ=1) |
| `share_n_nm`,`share_n_m`,`share_n_nmk`,`share_n_ag` | 0.98 / 0.02 / 0.31 / 0.026 | CAL | sector employment shares |
| `n_q_m`,`n_q_nmk`,`n_q_ag`,`a3_nem` | 0.2414 / 0.2538 / 0.25 / 0.1762 | EST/CAL | sector employment elasticities / mining accelerator |
| `rho_qm`,`psi_qm`,`psi_qm_wd` | 0.6352 / 0 / 0.1987 | EST | mining utilisation AR / commodity / world-demand |
| `kappa_qk_m`,`kappa_qk_g`,`kappa_qh` | 0.51 / 0.1079 / 0.95 | CAL | mining / public / dwellings capital elasticities |
| `b0_ibm`,`b1_ibm`,`b3_ibm`,`theta_ibm_cf`,`sigma_ibm` | 0.1269 / 0.0742 / 0.0986 / 1.9898 / 0 | EST | mining-investment forward-PAC ECM |
| `w_ttb4`…`w_ttb16` | 0.155344…0.02027 | IMP | mining time-to-build weights |
| `alpha_pQm`,`alpha_pQm1`,`rho_pQm`,`kappa_spill` | 1.2194 / −0.0265 / 0.2226 / 0.3908 | EST | mining-deflator commodity loadings / spillover |
| `rho_pcom`,`rho_pcomgap`,`lambda_pcom` | 0.3839 / 0.745 / 0.10 | EST/CAL | commodity-price AR / gap / trend-cycle split |
| `b_us_pcom`,`b_cn_pcom`,`rho_cn` | 0.2895 / 1.0014 / 0.365 | EST | commodity world-demand (US/China) |
| `delta_food_*`,`delta_energy_*`,`delta_trad_*`,`delta_trim_*` | (see CPI) | EST | disaggregated CPI loadings |
| `rho_pdw`,`phi_w_pdw`,`rho_dw`,`beta_dw_c`,`psi_dw` | 0.6848 / 0.0967 / 0.945 / 0.053 / 0 | EST | dwellings price / output |
| `rho_hd`,`alpha_ph_hd`,`c_eg`,`c_eg_h` | 0.714 / 0.8547 / 0.5481 / 0.5481 | EST | housing demand / equilibrium-correction |
| `rho_ag`,`w_qn_ag` | 0.6766 / 0.0213 | EST | agriculture AR / share |
| `rho_nmk`,`beta_nmk_xed`,`beta_nmk_c` | 0.2134 / 0.08 / 0.12 | EST | non-market output / int'l-education / consumption |
| `theta_g_nmk`,`theta_dem_nmk`,`w_nm_g` | 0.629234 / 0.05 / 0.581727 | CAL | demand-determined non-market route |
| `phi_g`,`b0_g`,`rho_g`,`rho_ig`,`b_ig` | −0.1 / 0.05 / 0.85 / 0.85 / 0.05 | EST/CAL | government spending / investment rules |
| `w_g`,`w_gc`,`w_gi`,`prod_pub` | 0.24 / 0.2 / 0.04 / 0 | LEG/CAL | public-spending weights |
| `chi_cit_gdp`,`chi_roy_gdp`,`phi_fo` | 0.011 / 0.009 / 0.7 | CAL | resource-fiscal / foreign-ownership |
| `rho_tau_GST`,`rho_tau_PAYG`,`rho_tau_CIT`,`rho_tau_stamp`,`rho_tau_prop` | 0.9 / 0.92 / 0.94 / 0.95 / 0.9 | EST | tax-gap AR processes |
| `alpha_GST`,`alpha_PAYG`,`alpha_CIT`,`alpha_tau` | 0.05 / 0.1 / 0.02 / 0.05 | CAL | tax-rule feedback |
| `rho_tr`,`alpha_tr_u`,`alpha_tr_tau`,`b_HtM_tr` | 0.5 / 0.3 / −0.4 / 0.05 | EST | transfer-income process |
| `kappa_debt_fiscal`,`rho_stab_1`,`rho_stab_2` | 0.05 / 0.1 / 0.25 | CAL | fiscal debt-stabilising rule (report-only) |

### E.9 Consumption-wealth arc, housing credit / transactions, CPI, foreign

| Name | Value | Status | Role |
|------|-------|--------|------|
| `kappa_debt` | 0.3 | CAL | housing net-equity weight (debt netted from housing wealth) |
| `kappa_ph`,`kappa_fw`,`kappa_nfa` | 1 / 0.5 / 0 | CAL | wealth-composite loadings (NFA leg off) |
| `rho_w`,`rho_fw` | 0.9 / 0.802 | EST | wealth-gap / financial-stock AR |
| `alpha_fw_i`,`alpha_fw_y`,`omega_sav`,`kappa_fw` | −0.675 / 0.1 / 0.1 / 0.5 | EST/CAL | financial-wealth loadings / saving inflow |
| `alpha_c_w`,`alpha_c_r` | 0 / 0 | LEG | retired short-run Euler wealth / real-rate terms |
| `beta_cl`,`beta_ct`,`beta_cp` | 0.03 / 0.02 / 0 | EST | permanent-income legs (property leg dropped) |
| `b_HtM`,`b_HtM_pr` | 0.32 / 0.05 | EST | hand-to-mouth labour / property loadings |
| `lambda_rw_lvl` | 0.055 | EST | labour-share (real-wage) level anchor in the wage curve (ECB-MC alignment; DF-GLS 10%, half-life $\approx$11q) |
| `rho_wtH`,`alpha_wtH_y`,`alpha_wtH_u`,`alpha_wtH_tau` | 0.5 / 0.5 / 0.3 / −0.4 | EST | labour real-income gap process |
| `rho_prop`,`alpha_prop_y`,`alpha_prop_ph`,`alpha_prop_i`,`alpha_prop_com` | 0.644 / 0.377 / 0.256 / 0.5 / 0.01 | EST | property-income process (ToT-income leg `alpha_prop_com`) |
| `w_sav_L`,`w_sav_T`,`w_sav_P`,`c_share_sav` | 0.899 / 0.152 / 0.129 / 0.88 | CAL | saving-rate income shares / consumption share |
| `b_HtM`,`b_HtM_pr`,`omega_dep`,`spread_dep`,`rho_dep` | 0.32 / 0.05 / 0.7 / −0.15 / 0.8 | EST/CAL | deposit-rate block |
| `rho_dep_inc`,`alpha_dep`,`rho_BLR`,`rho_MAPI`,`rho_MAPU` | 0.2897 / 0.05 / 0.9 / 0.85 / 0.8 | CAL | deposit-income / macroprudential |
| `rho_DSR`,`alpha_DSR`,`rho_d2y`,`kappa_d2y_ph`,`kappa_dsr_d2y` | 0.2897 / −0.1006 / 0.68 / 0.09 / 0.05 | EST/CAL | DSR / leverage cash-flow channel |
| `rho_to`,`a_to_ph`,`a_to_stamp`,`a_to_r`,`a_d2y_to` | 0.75 / 0.5 / 1.5 / 0.5 / 0.1 | EST/CAL | turnover block |
| `xriotc`,`theta_stamp`,`beta_rent_ph`,`beta_phy`,`beta_phuc` | 0.32 / 2 / 0 / 0 / 0 | CAL/LEG | OTC / stamp-duty / house-price legs |
| `theta_uc`,`rho_uc_tr`,`a_ih_uc`,`kappa_mort`,`kappa_ph_hyst` | 4 / 0.95 / 0 / 0.048 / 0.03 | CAL | user-cost-of-ownership / mortgage |
| `kappa_ib_y`,`kappa_ih_inc`,`kappa_ih_pop` | 0.06 / 0.03 / 1 | CAL | investment scaling |
| `w_cpi_food`,`w_cpi_energy`,`w_cpi_trad`,`w_cpi_rent` | 0.17 / 0.07 / 0.35 / 0.065 | IMP | CPI component weights |
| `delta_food_piQ`,`delta_food_pcom` | 0.2831 / 0.0346 | EST | food CPI loadings |
| `delta_energy_pm`,`delta_energy_pcom` | 0.066 / 0.0989 | EST | energy CPI loadings |
| `delta_trad_pm`,`delta_trad_pcom`,`delta_trad_s` | 0.85 / 0.15 / 0.1 | EST | tradables CPI loadings |
| `rho_trim`,`delta_trim_piQ`,`rho_food`,`rho_pc` | 0.85 / 0.7 / 0.4 / 0.67 | EST | trimmed-mean / food / consumer-price AR |
| `omega_pc`,`omega_pib`,`omega_pih`,`omega_pQ` | 0.2162 / 0.678 / 0.9626 / 0.46 | IMP/EST | deflator import / VA weights (`omega_pih`=0.96) |
| `b_ECM_pc`,`b_ECM_pib`,`b_ECM_pih` | 0.0888 / 0.07 / 0.008 | EST | deflator ECM speeds |
| `a_pQ_GST` and `lambda_q`,`lambda_q_us` | 0.05 / 0.6959 / 0.8057 | EST | GST pass-through / foreign-demand AR |
| `w_c`,`w_ib`,`w_ih`,`w_m`,`w_x`,`w_g` | 0.55 / 0.13 / 0.06 / 0.23 / 0.25 / 0.24 | CAL | GDP-E expenditure weights |
| `m_c`,`m_ib`,`m_ih`,`m_g`,`m_x` | 0.535742 / 0.670678 / 0.670678 / 0.299821 / 0.343808 | CAL | import content of demand |

### E.10 Belief-VAR h-vectors and other estimated companions

The belief-VAR companion carries six estimated PAC h-vector blocks — `h_pac_c_*` (consumption),
`h_pac_ih_*`, `h_pac_pQ_nm_*`, `h_pac_ib_nm_*`, `h_pac_ib_m_*` (mining), and `h_pac_n_nm_*`
(employment) — each ~16–23 coefficients regressing the present-value target on the lagged belief
states. The companion expanded when the **FX and government belief states** were added: each of the
six blocks now also carries $s^{gap}$ and $g^{gap}$ columns (the eighteen new
`h_pac_*_var_{g,s}_gap_*` literals of §E.1), and the companion picked up the belief-process primitives
`rho_s_belief`, `rho_g_belief`, `phi_g_belief`, `alpha_i_belief`, and the fiscal-block `beta_fp`. These
are individually estimated (constrained-OLS on the belief companion) and reproduce the PV recursion to
<1e-12. They are too numerous to table individually here; the live values are grepped from
`au_pac.mod` by name and the construction is described in the expectations chapter. Two of the six
blocks — `h_pac_ih_*` and `h_pac_ib_nm_*` — are carried only for self-documentation: those investment
laws now use the FR-BDF growth-neutral PAC gain (`kappa_pac_ih`, `kappa_pac_ib`) rather than the frozen
belief literal, so the entire `h_pac_ih_*` and `h_pac_ib_nm_*` literal sets appear in the Dynare "not
used" list (§E.11). The belief-Phillips primitives `lambda_pi_belief`=0.2588,
`kappa_pi_belief`=−0.0336, `alpha_pc_belief`=0.0006, `beta_pc_m_belief`=−0.0042,
`gamma_oil_belief`=0.03, `rho_*_aux` (consumption 0.581, business-inv 0.694, household-inv 0.699,
employment 0.743, VA-price 0.334, household-income 0.93, mining-inv 0.694) round out the companion.

### E.11 Unused / legacy parameters (the compile-warning list)

The live compile flags a large "Parameter(s) … not used in the model" warning (on the order of 110–130
tokens; a further handful are inert because they multiply a zeroed leg). They are retained for
backward compatibility with diagnostic scripts and for belief-aux consistency, and are entirely inert
at runtime — none enters a live equation, so dropping them would be bit-identical. They split into
three groups:

1. **Frozen-belief / h-vector vintages** (the largest group): the entire `h_pac_ih_*` and
   `h_pac_ib_nm_*` literal sets (those two investment blocks moved to the FR-BDF growth-neutral PAC
   gain), plus `rho_ibm_aux`, and the belief-Phillips primitives `beta_i_belief`, `lambda_i_belief`,
   `lambda_pi`, `kappa_pi`, `kappa_10`, `kappa_wacc`, `lambda_dom`.

2. **Single-sector legacy** superseded by the five-way industry split: the aggregate `gamma_ulc`,
   `gamma_uck`, `w_k_m`, `alpha_k`, `g_lambdaN`, `g_prod`, `lambda_qn`, the aggregate mining-block
   `b0_m`/`b1_m`/`b2_m`/`b3_m`, and `b4_ib`/`b4_ih`/`b_PAC_c`/`beta_c`/`beta_i`/`beta_pac`/`beta_w`/
   `beta_uip`/`beta_px`/`beta_pm_com`/`beta_pc_m`.

3. **Retired switches and dummies**: all ten `b_covid_crash_*` / `b_covid_bounce_*` COVID dummies;
   `kappa_spread_LB`/`kappa_spread_BBB` (replaced by the leverage accelerator); `beta_pm_e_com`,
   `xriotc`, `kappa_d2y_ph`, `m_xnr`, `w_g`, the `w_iad_{c,g,ib,ih,x}` import weights,
   `omega_{c,ib,ih,pQ}`, `rho_{L,pc,wacc,stab_2}`, `spread_ss`, `theta_g_nmk` (the old potential
   route), `beta_s_perm`, `rho_pcomgap`, `rho_iv`, `alpha_pc`/`alpha_pc_lag`/`alpha_pcom`,
   `gamma_oil`, `gamma_reval`, `a_ib_CIT`/`a_rKB_CIT`. The new Beveridge and DMP activation knobs
   (`kappa_theta`, `b_fill_n`, `b_f_n`, `a_v_y`, `a_v_w`) are *not* on this list: they are declared and
   referenced in the model, and merely evaluate to a null contribution at their default zero.

These legacy survivors are why the *declared* count (668) exceeds the count of parameters that
*actually move the model* ($\approx$540). The retention is deliberate: the diagnostic and
shock-decomposition scripts reference several of them, and the belief companion keeps the frozen
h-vector literals as a provenance trail of the pre-Fix-C and pre-industry-split vintages.

### E.12 Summary

| Quantity | Value |
|----------|-------|
| Total parameters declared | **668** (`M_.param_nbr`) |
| Endogenous variables | **405** (358 declared + 47 auxiliaries) |
| Exogenous shocks | **92** |
| Growth of the count since 06-28 | 632 → 668 (+36): Beveridge block, ECB-MC alignment, belief FX/govt states |
| Steady-state anchors / BGP drifts (§E.3) | $\approx$40 |
| CES supply / labour-supply margins incl. Beveridge (§E.4, E.4a) | $\approx$35 |
| Behavioural PAC + factor-demand `a_*`/`b*_*` (§E.5) | $\approx$70 |
| Wage/price-Phillips, policy, term structure (§E.6) | $\approx$30 |
| Open-economy / FX / financial accelerator (§E.7) | $\approx$50 |
| Sectoral / industry-split / fiscal (§E.8) | $\approx$90 |
| Consumption-wealth arc / housing credit / CPI (§E.9) | $\approx$90 |
| Belief-VAR h-vectors and companions (§E.10) | $\approx$130 |
| Unused / legacy (compile warning, §E.11) | $\approx$110–130 declared-but-unused |

Every value above is grepped from `dynare/au_pac.mod` at HEAD by parameter name (estimation
coefficients cross-checked against `data/pac_blocks/results_*.txt`, dimensions against
`+au_pac/driver.m`). The estimated-vs-imposed-vs-calibrated status is the project's published
transmission: long-run cointegrating weights are imposed to theory, error-correction speeds and
short-run dynamics are estimated on ABS data, and only the genuinely unidentified primitives (the CES
capital share, several AR-smoothing parameters, the UIP-calibrated FX loadings, the matching
elasticity `xi_match`, and the report-only fiscal block) are calibrated.

## Appendix F: Identification analysis

This appendix asks, for every coefficient that enters the production model, the only honest
question a semi-structural macro-model can answer: *does the Australian sample identify this
number, or is it brought in from theory or from a reference model?* The answer partitions the
parameter set into three classes — **estimated** (the data pin a sign, a magnitude, and a
$t$-statistic), **imposed** (theory or a long-run cross-equation restriction fixes the value
because the sample cannot separate it), and **calibrated** (the value is set to an external
anchor because the parameter is locally unidentified or collinear with a dominant channel). The
project's coefficient policy follows directly from this taxonomy: *impose* theory targets,
*estimate* error-correction speeds and short-run pass-throughs, and *calibrate* only the
genuinely unidentified residue.

The estimation methodology is single-equation OLS / constrained-OLS on each block, run on ABS
and external series; the full-system MCMC layer was retired (Phase L2). What follows therefore
reports identification at the equation level — the natural unit, since the model is a
collection of cointegrating targets and PAC/ECM dynamics rather than one joint likelihood.

### F.1 Why the joint Dynare `identification` command is not run

Dynare 7.0's `identification` command (which would deliver the Iskrev 2010 rank test and the
Komunjer–Ng 2011 structural-identification test) requires analytic differentiation of the
state-space mapping, and that is incompatible with the `diffuse_filter` the model uses to handle
its unit-root level accumulators — $\ln Q$, $\ln K$, $\ln C$, and the FX-bearing levels
$e^{level}$, $pcm_f^{level}$, $p_{oil}^{level}$, alongside the trending-`dl` deflator
infrastructure. On the live 405-endogenous / 668-parameter system (compiled at the production
regime `-DREGIME=0`) the command exits with

> `ERROR: analytic derivation is incompatible with diffuse filter`

Running the joint test would require either a fully stationarised re-statement of the model
(level accumulators replaced by their deviations) or a future Dynare release supporting analytic
derivation under diffuse filtering. Neither is in scope. The equation-level identification
evidence below — single-equation $t$-statistics and the cross-equation restrictions actually
imposed — is what supports the production parameterisation.

### F.2 Estimated: the speeds and short-run pass-throughs the AU data pin

The parameters the sample identifies well are exactly those the policy says to estimate: the PAC
error-correction speeds, the short-run AR and accelerator terms, and the slopes of the wage and
price Phillips curves. These carry their own $t$-statistics from single-equation regressions on
ABS series and enter the model as estimates. Table F.1 lists the load-bearing examples; the
per-block estimation tables in the behavioural chapters give the full set.

**Table F.1 — Representative data-identified coefficients (status: ESTIMATED).**

| Parameter | Role | Value | $t$ | N | Source |
|---|---|---|---|---|---|
| $\sigma_{nm}$ | non-mining CES substitution elasticity (domestic-final-demand deflator) | 0.5366 | 12.9 | — | `results_ces_nm_deflator_retest.txt` |
| $\kappa_w$ (OLS slope) | wage-Phillips slack slope (on $\hat u$) | 0.322 | −2.09 | 126 | `results_wage_phillips.txt` |
| $\rho_v$ | vacancy-gap persistence (Beveridge block) | 0.674 | 10.2 | — | `results_beveridge.txt` |
| $\rho_s$ | RER-gap persistence | 0.775 | sig. | — | FX block |
| PAC EC speeds $b_0$ | VA-price / consumption / inv / employment | 0.02–0.07 /q | sig. | — | block tables |

Two points qualify this table candidly:

1. **The wage-Phillips slope is significant but small in the raw OLS, and is restated under the
   two-class units doctrine.** The unconstrained slope of AENA (Average Earnings, National
   Accounts = compensation of employees per employee) wage growth on the unemployment gap is
   $-0.322$ with $t=-2.09$ over $N=126$ (1993–2024) — a *significant* response of wages to slack,
   the empirical fact the model is obliged to honour. Because the wage equation takes a
   fraction-class slack input and produces a percent-class wage output, and because the slope is
   applied to the present-value object $pv_{u\,gap}$ (roughly $0.098\times$ the contemporaneous
   gap under the employment-weighted belief companion), the live coefficient is the units-correct
   restatement $\kappa_w=351.7$ — the same $\approx 0.34$ %/q per-pp contemporaneous slope,
   re-expressed on the PV scale (the FR-BDF slope-on-PV convention). This is an *estimated* slope
   re-expressed in the model's units, not a free calibration: the data identify both its sign and
   its significance. (The old draft's $\kappa_w=34.32$ "flattest-CPI-of-all-peers deliberate
   property" reading was a slope-PV muting artifact and has been corrected; with the AENA switch
   CPI indexation $\gamma_w$ is insignificant/wrong-signed and imposed at zero, so $\kappa_w$
   carries the nominal slack response alone.)

2. **Sharp identification *at zero* is identification, not its absence.** The Australian
   single-equation CPI Phillips curve finds the direct output-gap, VA, and import channels jointly
   insignificant — the "AU flat CPI-direct" finding. The correct reading is that the data pin these
   loadings tightly at (or near) zero, not that they are weakly identified. The cyclical pressure on
   prices runs through the *wage* channel (the significant $\kappa_w$ above), not through a direct
   CPI accelerator. Likewise the output-gap channel into consumption is largely absorbed by the
   interest-rate channel, whose sign (negative — tightening depresses consumption) the data
   identify clearly even where the magnitude is uncertain over nearly an order of magnitude. The
   honest verdict is that the de-muted monetary transmission (production trough $\hat y^{au}=-0.371\%$,
   $\ln Q=-0.394\%$) rests on *well-determined* slopes — $\sigma_{nm}$ and $\kappa_w$ — not on
   weakly-identified ones.

### F.3 Imposed: long-run cointegrating weights the ~55-year foreign-price trend leaves borderline

The clearest *imposed* class is the set of long-run cointegrating weights in the FX and trade
ECMs and in the CES factor-demand targets. Two distinct reasons force imposition here.

First, the **shared foreign-price / commodity trend is near-unit-root over the available sample.**
The world-export-price and import-price series that anchor the trade and pass-through ECMs trend
strongly over the ~55-year span; Engle–Granger ADF tests on the cointegrating residuals are
*borderline* — the long-run weights cannot be cleanly separated from the trend by OLS. Rather than
report a fragile estimate, the model imposes the FR-BDF / wp1044-anchored long-run loadings and
estimates only the *speed* of return to them. This is the model's general design principle
(impose the target, estimate the speed) applied where the data are weakest.

Second, the **CES factor-share pass-throughs are pinned by the production structure, not freely
estimated.** The ULC and user-cost pass-throughs in the non-mining VA-price target,
$\gamma_{ulc}^{nm}=(1-\alpha_{nm})\,\sigma_{nm}=0.3488$ and $\gamma_{uck}^{nm}=\alpha_{nm}\,\sigma_{nm}=0.1878$,
are *functions* of the estimated elasticity $\sigma_{nm}$ and the capital share $\alpha_{nm}$;
they are imposed-from-CES (pinned, not free) so the deflator is consistent with the same
technology that governs factor demand. Imposing them rather than estimating each pass-through
independently is what keeps the supply block internally coherent.

A third, structural imposition is **$\lambda_{hyst}=0$** — no potential-output hysteresis. This is
imposed (not estimated) to guarantee money-neutrality: under a monetary shock every nominal level,
including the FX-bearing price-level accumulators, reverts to its pre-shock value by $H=200$. The
permanent-output coherence checks confirm the long-run system behaves as imposed: $+1\%$
population $\to$ GDP $+0.99\%$, $+1\%$ trend hours $\to +1.00\%$, $+1$ s.d. TFP $\to +1.07\%$
(Harrod-neutral $\approx$1:1), $-1$pp NAIRU $\to +1.05\%$.

### F.4 Calibrated: the genuinely unidentified residue, set conservatively and disclosed

The smallest class — and the one the policy reserves for parameters that are *unidentified* — is
calibrated. Four sub-cases recur, and each is disclosed because the model's credibility depends
on it.

**Channels the AU data find wrong-signed or insignificant.** The clearest example is the household
wealth/income arc. The financial-wealth marginal propensity to consume is *insignificant* on AU
data: in the level/stock specification controlling for housing wealth, $\alpha_{c,fw}=-0.017$ with
$t=-0.2$ ($R^2=0.767$, $n=113$; `results_fin_wealth_consumption.txt`), and the property-income leg
into consumption is similarly wrong-signed/insignificant (gross $-0.008$, $t=-0.4$). Because these
loadings cannot be estimated, they are calibrated to RBA marginal-propensity anchors
(Dvornak–Kohler) — the housing-wealth MPC $a_{c,w}=0.05$ and a small set of OCOR labour/transfer
loadings — and the property leg into the consumption target is set to zero. The result is a
*present-but-small* wealth channel (house-price shock $\to$ wealth $+0.66\%$ $\to \ln C +0.22\%$
$\to \ln Q +0.071\%$), faithful to the finding that these effects are real but weak in Australia.
The same candour applies to the terms-of-trade income channel into household property income
($\alpha_{prop,com}$, calibrated small) — it is live but empirically tiny.

**The vacancy-filling friction is not identified by reduced form.** The labour-market Beveridge /
buffer-stock block (default `BEVERIDGE=2`) supplies its own instance of exactly the calibration
discipline this appendix defends, so it is worth spelling out. Two of its parameters are
*estimated* and two are *calibrated*, and the boundary between them is an identification
boundary. The block is estimated against ABS 6354 Job Vacancies (obtained via the OECD/FRED series
`LMJVTTUVAUQ647S`, because the ABS SDMX API was unreachable) together with ABS 6202 unemployment
and employment, HP(1600)-detrended over 1993Q1–2023Q4 (the 2008Q3–2009Q3 survey-suspension window
dropped, COVID dummied; `estimate_beveridge.m`, `results_beveridge.txt`):

- The **Beveridge slope $b_{ev,slope}=0.188$** (se 0.009; the full-sample trend regression gives
  slope $-0.194$, $t=-18.4$) ties the equilibrium vacancy rate to the NAIRU,
  $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$. It is *estimated* — the trend co-movement of vacancies and
  the NAIRU is sharply identified.
- The **buffer scale $\kappa_{buf}=4.13$** ($t=3.3$; $6.44$ ex-COVID) is *estimated* from the
  regression of the cyclical log-vacancy gap on the cyclical employment gap, the empirical proxy
  for excess (unmet) labour demand in $v^{gap}=vstar^{gap}+\kappa_{buf}\,(\hat n-\widehat{\ln n})+\varepsilon_v$.
- The **matching elasticity $\xi_{match}=0.50$** is *calibrated* to the Petrongolo–Pissarides
  consensus, because the hires-flow (gross-matches) data that would identify the Cobb-Douglas
  matching function are unavailable; in the estimation it is used only to construct the
  filling-rate gap $q^{gap}=-\xi_{match}\,\theta^{gap}$.
- The **filling friction $b_{fill,n}=0$** is *calibrated*, and this is the sharp identification
  point. A naïve reduced form — augmenting the employment-growth ECM with the lagged filling gap,
  $\Delta\ln E_t=c+\phi\,\Delta\ln E_{t-1}+\gamma\,\widehat{\ln E}_{t-1}+b_{fill,n}\,q^{gap}_{t-1}$ —
  returns a coefficient of $-1.51$ ($t=-3.3$). But that coefficient is *procyclicality*, not the
  structural filling friction: slack (a low tightness gap, hence a high filling rate) coincides
  with downturns, so the regression picks up the business cycle, not the search externality that
  the model's leg $+b_{fill,n}\,q^{gap}_{t-1}$ is meant to carry. Without matching-flow data the
  structural friction cannot be separated from that cyclical correlation, so it is set to zero
  (which makes the employment ECM bit-identical to the pre-block model), and the $-1.51$ estimate
  is explicitly *not* plugged in. A small positive value activates the buffer smoothly — e.g.
  $b_{fill,n}=0.10$ roughly halves the order-1 $+100$bp monetary unemployment response — but that
  is a policy-experiment knob, not an identified number. The companion knob $\kappa_\theta$
  (tightness $\to$ wage) is likewise a default-off activation switch, not an estimate.

This is the buffer-stock structure adapted from PEER-A, which carries an equilibrium vacancy rate
and defines labour demand as employment plus net vacancies via an accounting identity, with no
explicit matching function; AUSPAC adds the Cobb-Douglas matching layer only to make the filling
mechanism visible, and keeps its two structural frictions calibrated for exactly the reason above.

**Parameters collinear with a dominant channel.** The additive OCOR cointegrating loadings cannot
be separated from the dominant output-gap and rate channels in the consumption target $\hat c$
under the AU sample length. They are calibrated to structural-accounting (stock-flow-consistent)
anchors rather than estimated. A future pairwise-collinearity matrix (available only under the
stationarised joint identification run of §F.1) would quantify exactly which pairs are
near-perfectly correlated under the parameter-to-moments mapping; the equation-level evidence
already flags the direction.

**BK-safety / structural calibrations.** A few values are set to keep the system well-behaved
rather than to match a moment: the demand→potential trend-cointegration speed $\theta_{dem}=0.05$
(BK-safe), the UIP / rate-differential FX strength $\alpha_{s,uip}=0.0185$ (Fix-C normalised,
calibrated to deliver the documented FX variance and term structure), the non-mining capital share
$\alpha_{nm}=0.35$, and the Tobin-Q capital accelerator $\lambda_{kacc}=0.05$ (calibrated small
because the data weakly identify the convergence speed). The deliberately large simulated RER
variance — $\mathrm{std}(s^{gap})$ ratio $\approx 4.1$ versus data — is the consequence of the
UIP-calibrated FX block, a disclosed design choice, not an identification failure.

Crucially, every calibrated loading is *small* and sits on a *stationary, mean-reverting* gap, so
none breaches the Blanchard–Kahn band (production VAR $\max|\mathrm{eig}(T)|=1.000$) or materially
widens the identified-parameter set. The model's genuine long-run content — the CES elasticity,
the wage slope, the EC speeds, the imposed cointegrating targets — is carried by the estimated and
imposed classes; the calibrated residue moves the IRFs only at order one.

### F.5 What a future joint run would add

A stationarised model without `diffuse_filter` would deliver three diagnostics the equation-level
approach cannot: the Iskrev (2010) rank test (a yes/no on local identification at the estimated
point), the Komunjer–Ng (2011) structural-identification test, and — most useful here — the
**pairwise collinearity matrix** flagging which parameter pairs are near-perfectly correlated under
the model's parameter-to-moments mapping. That matrix is the principled way to confirm the two
collinearity judgements made above on equation-level evidence: the FX/trade long-run weights (where
the ~55-year foreign-price trend leaves Engle–Granger ADFs borderline and the FR-BDF/wp1044 anchors
are imposed) and the additive OCOR consumption loadings (calibrated because they are collinear with
the dominant output-gap and rate channels in $\hat c$). It would not, however, rescue the two
Beveridge-block frictions of §F.4: $\xi_{match}$ and $b_{fill,n}$ are unidentified for want of
matching-flow *data*, not for want of a joint likelihood, and would remain calibrated even under a
full system run. These diagnostics remain pending future work; the equation-level evidence here is
sufficient to flag which magnitudes are well determined, which are imposed by design, and which
would benefit from additional data.

## Appendix G: Business-investment PAC rejection on AU data

This appendix documents the one block of the five-block partial replication that **rejects the
wp1044 PAC restriction on Australian data**, and the calibration fallback adopted in production as a
consequence. The other four blocks (VA-price, employment, consumption, housing investment) reproduce
a moderate error-correction structure with the wp1044 growth-neutrality restriction imposed; business
investment alone fails on every specification variant tested, and it fails the *same way* whether the
left-hand side is aggregate non-dwelling GFCF or the cleaner ex-mining (non-mining-market)
reconstruction introduced by the industry split. The block therefore carries the wp1044 deep
parameters verbatim — the **Option-1 hybrid calibration** — with the AU-specific dynamics entering
through the surrounding error-correction, accelerator, and demand machinery rather than through a
fitted forward-looking first-order condition.

The appendix is deliberately compact and self-contained: §G.1 states the structural restriction;
§G.2–§G.3 tabulate the eleven variants and the killer free-OLS diagnostic; §G.4 records the
alternative-target (terms-of-trade) test; §G.5 documents the adopted calibration; §G.6 shows the
industry split confirms rather than rescues the rejection; §G.7 closes with how the live block stands
today, including the PEER-A capital-stock accelerator added after this investigation. The live
estimation record is `data/pac_blocks/results_business_inv.txt` (aggregate) and
`results_business_inv_nm.txt` (ex-mining); the full narrative of the eleven-variant exploration is
preserved in the business-investment block spec.

### G.1 The structural restriction in question

wp1044 §3.5.3 (Eq 46) specifies the business-investment PAC equation. The first-order condition of
the firm's quadratic adjustment-cost problem delivers four present-value (PV) terms with *structural*
coefficients — they are identities of the model, not free parameters:

- $\mathrm{PV}(\Delta\hat q)_{t\mid t-1}$ at coefficient $+1$ (market value-added gap growth);
- $\mathrm{PV}(\Delta\bar q)_{t\mid t-1}$ at coefficient $+1$ (market value-added trend growth);
- $\mathrm{PV}(\Delta\log\hat r_{KB})_{t\mid t-1}$ at coefficient $-\sigma$ (user-cost gap growth);
- $\mathrm{PV}(\Delta\log\bar r_{KB,\,t-1})_{t\mid t-1}$ at coefficient $-\sigma$ (user-cost trend growth),

where $\sigma=\sigma_{ces}=0.5366$ is the AU labour-FOC CES substitution elasticity. The required
restriction is therefore

$$
\Delta\ln IB_t \;=\; \dots \;+\; (+1)\,\mathrm{PV}(\Delta\hat q) \;+\;(+1)\,\mathrm{PV}(\Delta\bar q)
\;-\;\sigma\,\mathrm{PV}(\Delta\log\hat r_{KB}) \;-\;\sigma\,\mathrm{PV}(\Delta\log\bar r_{KB}).
\tag{Appendix G.1}
$$

wp1044 reports these coefficients at exactly $+1$ and $-\sigma$ in its fitted equation (Table 3.5.13),
with $R^2=0.83$ on French data. The question for the AU replication is whether AU business-investment
data are consistent with the same $+1/-\sigma$ identities.

### G.2 The eleven specification variants

All variants are estimated on the same AU sample — $N\approx 121$ quarterly observations, 1993Q2–2023Q3
— with $\Delta\ln IB = 100\cdot\Delta\log(\text{au\_gfcf\_nondwelling})$ as the left-hand side. The
user-cost PV coefficient is fixed at the substitution elasticity: the imposed *model* value is
$\sigma_{ces}=0.5366$ (the aggregate labour-FOC CES elasticity that enters the simulation of Appendix
G.1), while the OLS diagnostics were run at the block's sample-vintage estimate $\sigma=0.5178$; the two
are within-sampling-error variants of the same elasticity and the rejection is invariant to which is
used. The wp1044 ingredients carried into each variant are: the error-correction term
on $\log(I^*_B/I_B)$, depth-2 own-lags, the four PV terms of (Appendix G.1), the derived
growth-neutrality combination $(1-\beta_1-\beta_2-\omega)(\Delta\bar q_{t-1}+\Delta\log\bar r_{KB,t-1})$,
the demand accelerator $\beta_3$ on a synthetic final-demand gap ($c+i^H+\text{exports}$), the
calibrated PAC weight $\omega=0.35$, and three COVID dummies (2020Q1–Q3). The variants progressively
relax the strict restriction, add AU-specific dummies, change the target variable, and drop the PAC
machinery entirely, to isolate *what* the data reject.

Table G.1 reports the raw $R^2$ and the verdict for each.

**Table G.1: Eleven specification variants of wp1044 Eq 46 on AU data**

| Variant | Spec | $R^2$ (raw) | Verdict |
|---|---|---|---|
| baseline | strict wp1044 PAC | 0.09 | Coefficients hit the clamps; almost no structural signal |
| v1 | strict PAC + 10 AU dummies (GST, GFC, mining-boom phases, COVID) | 0.11 | Dummies do not penetrate the over-fit PAC structure |
| v2 | pre-residualise dummies, then PAC on residuals | −23.7 | Two-stage approach inconsistent; PV depends on un-cleaned VAR |
| **v3-A** | **PV regressors with FREE coefficients + dummies** | **0.53** | Best fit; **PV($\Delta\hat q$) coef $=-5.03$ → PAC structurally rejected** |
| v3-B | strict PAC + dummies, single shot | −2.20 | Single-shot does not fix the wedge |
| v3-C | strict PAC + dummies, iterative, looser clamps | −67.0 | Diverges; $\beta_1,\beta_2$ hit the clamps |
| v4 | combined PV at coef $=+1$ (sum) + dummies | −33.0 | Weaker restriction still fails |
| v5 | strict PAC + dummies + ToT + 3-segment piecewise trends | −10.7 | $R^2_{adj}=0.73$ but raw $R^2=-10.7$; wedge persists |
| v6 | **Option 2: replace $q$ with $q_{AU}$ (ToT-augmented target)**, strict PAC + dummies | −39.1 | Commodity-augmented target still rejects strict PAC |
| wp736 | wp736 Eq 64 (2019 simpler 2-PV form) + dummies | −0.75 | The pre-COVID original spec also fails on AU |
| simplified | drops PV machinery: lags + ECM + $\Delta$df gap + dummies | 0.33 | $\beta_1=0.23\approx$ wp1044's 0.33; $\beta_3=0.82\approx$ wp1044's 0.69. **No PAC structure** but a useful reduced-form benchmark |

Two facts stand out. First, the only specification with a respectable raw fit (v3-A, $R^2=0.53$) is
the one that **abandons** the structural restriction by estimating the PV terms freely. Second, the
*reduced-form* benchmark that drops the PAC machinery altogether (simplified, $R^2=0.33$) recovers
short-run coefficients close to wp1044's calibrated values ($\beta_1=0.23$ vs 0.33, $\beta_3=0.82$ vs
0.69). The data tolerate a standard ECM-plus-accelerator; what they reject is specifically the
forward-looking FOC.

### G.3 The killer diagnostic (variant v3-A)

When the four PV regressors are estimated as free OLS regressors (v3-A, the highest-$R^2$ variant),
the structural restrictions of (Appendix G.1) are flatly rejected:

**Table G.2: Free-OLS PV coefficients vs the wp1044 structural identities (v3-A)**

| PV term | wp1044 imposed | v3-A AU free-OLS | Diagnostic |
|---|---|---|---|
| PV($\Delta\hat q$) | **+1.00** | **−5.03** | **Wrong sign, $5\times$ wrong magnitude** |
| PV($\Delta\bar q$) | +1.00 | +2.77 | Right sign, $2.8\times$ wrong magnitude |
| PV($\Delta\log\hat r_{KB}$) | $-\sigma=-0.54$ | −1.25 | Right sign, $2.3\times$ wrong magnitude |
| PV($\Delta\log\bar r_{KB}$) | $-\sigma=-0.54$ | +0.001 | Wrong sign, near-zero magnitude |

The lead-coefficient mismatch on $\mathrm{PV}(\Delta\hat q)$ — $-5.03$ against the required $+1.00$ —
is the structural killer. AU business-investment agents respond to forward-looking market-VA-growth
expectations in the *opposite* direction from wp1044's FOC prediction, and with five times the
magnitude. This is not a finite-sample noise problem: the mismatch is order-of-magnitude, it has the
wrong sign, and *no subset* of the four FOC restrictions is satisfied by the data. The trend term
$\mathrm{PV}(\Delta\bar q)$ keeps the right sign but the wrong magnitude; the user-cost trend term
collapses to zero.

### G.4 The alternative-target test (variant v6 / Option 2)

The most plausible benign explanation is not "AU agents are different" but "AU agents respond to a
*different target*" — specifically the commodity-augmented terms-of-trade target $q_{AU}=q+0.18\cdot
\log(\text{ToT})$, which would reflect the resource-export economy's value-added being driven by the
terms of trade rather than by smoothed domestic market VA. Variant v6 replaced $q$ with $q_{AU}$ in
the long-run target and re-ran the PV decomposition with free coefficients:

**Table G.3: Option-2 (ToT-augmented target) free-OLS PV coefficients**

| PV term | Option-2 v6 AU free-OLS | wp1044 would imply |
|---|---|---|
| PV($\Delta \hat q_{AU}$) | **−0.11** | +1 |
| PV($\Delta \bar q_{AU}$) | +0.30 | +1 |
| PV($\Delta\log\hat r_{KB}$) | −0.27 | $-\sigma=-0.54$ |
| PV($\Delta\log\bar r_{KB}$) | +0.025 | $-\sigma=-0.54$ |

The decisive result is $\mathrm{PV}(\Delta\hat q_{AU})\approx 0$: **changing the target variable does
not rescue the PAC structure.** AU business investment responds to forward-looking expectations of
neither market value added *nor* terms of trade with anything like the structural FOC coefficient.
Option 2 is empirically rejected and not pursued further. (Note that the production model *does* carry
a live terms-of-trade channel into investment — via the commodity-driven mining-capex leg and the
ToT-augmented user cost — but not through a fitted forward-looking FOC on a $q_{AU}$ target.)

### G.5 The Option-1 hybrid calibration adopted

The path-forward decision is the standard small-open-economy remedy when local data identify a
structural equation poorly: **import the deep parameters from the larger, better-identified economy
and let the country-specific dynamics enter through the rest of the model.** The business-investment
deep parameters are taken from wp1044 Table 3.5.13 and remain the live production values:

$$
b_{0,ib}=0.096,\quad b_{1,ib}=0.33,\quad b_{2,ib}=0.11,\quad b_{3,ib}=0.69,
\quad \omega_{ib}=0.35,\quad \sigma_{ces}=0.5366.
\tag{Appendix G.2}
$$

These override the Phase-V single-equation writebacks (which were $b_0=0.0181$, $b_1=0.0809$,
$b_2=0$, $b_3=0.3120$ — themselves the artefacts of the rejected fit). The wp1044 PAC *form* — coef
$+1$ on the VA-growth PV terms, coef $-\sigma$ on the user-cost PV terms — is preserved verbatim in
the simulation; only the deep parameters are imported. AU-specific business-investment dynamics enter
the production model through other routes:

- the AU-estimated E-SAT belief VAR propagating into the block's PAC expectation, now carrying the
  full post-split state — the non-mining-market gap $\hat y^{nm}$, the mining-capacity gap $q^m_{gap}$,
  the non-market gap $\hat y^{nmk}$ and the dwellings gap;
- the AU-estimated other PAC blocks feeding investment through the GDP identity and the demand block;
- the AU-estimated short-run shock $\varepsilon^{ib,nm}$ (stderr $=0.0272$);
- AU-specific commodity and mining-cycle shocks flowing through trade, the deflator block, and the
  real-WACC user cost.

The same logic underlies the live target re-specification: the desired-investment object $\widehat{ib}$
error-corrects to the **exogenous** effective-labour trend $\ell^{eff,cyc}$ (re-anchored 2026-06-23)
so capital does not chase its own output, pinning $k^*=0$ and keeping TFP/labour $\to$ GDP at exactly
$1{:}1$ (see the business-investment chapter for the full target and user-cost dynamics).

### G.6 The industry split confirms — not rescues — the rejection

The natural test of the "mining-sector dominance" hypothesis is to split AU business investment into
mining and non-mining components and re-estimate wp1044 Eq 46 on the cleaner ex-mining series, which
strips out the rate-insensitive, commodity-driven mining capex cycle. The result is that the
**non-mining series rejects the PAC structure as well**. On the ex-mining left-hand side the AU
iterative-OLS PAC returns:

**Table G.4: PAC re-estimation on the ex-mining (non-mining-market) GFCF series**

| Coefficient | Estimate | t-stat | Interpretation |
|---|---|---|---|
| $b_0$ (ECM speed) | 1.606 | 4.64 | Explosive ($>1$); not a valid error-correction speed |
| $b_1$ ($\Delta\ln IB$ lag-1) | 0.830 | 2.27 | Implausibly large momentum |
| $b_2$ ($\Delta\ln IB$ lag-2) | 0.561 | 1.68 | Borderline |
| $b_3$ ($\Delta$df gap accelerator) | −0.828 | −0.58 | **Wrong-signed and insignificant** |
| $\chi$ | 0.592 | — | — |
| $R^2$ | **0.18** | — | $N=121$; rejection confirmed |

*Source:* `results_business_inv_nm.txt` (iterative OLS, $\sigma=0.5178$, three COVID dummies). The
aggregate total-GFCF series is even weaker — $R^2\approx 0.09$, $\beta_3$ insignificant ($t<1$), and
no valid $\chi$ root ($N=120$; `results_business_inv.txt`). The file's own verdict is unambiguous:
"non-mining REJECTS too $\to$ wp1044 Option-1 calibration is the correct fallback for the `_nm` clone
(now validated on the ex-mining series)."

The economic reading is the cross-block conclusion of the business-investment chapter: **neither
component of AU business investment satisfies the strict restriction** — the mining leg because it is
supply/commodity-driven
and rate-insensitive (the mining capex domestic-rate elasticity is dropped, $\sigma_{ibm}=0$: the
rate-term OLS coefficient is insignificant, $t=0.90$, and the implied elasticity is wrong-signed), and
the non-mining leg because the
forward-looking AU FOC is itself mis-specified. Accordingly, the production model keeps the wp1044
calibration for the non-mining PAC and handles mining with a separate thin, rate-insensitive
error-correction equation ($b_{0,ibm}=0.1269$, $t=-2.51$; capacity ratchet $\kappa^m_{qk}=0.51$,
delivering PEER-A-style decreasing returns).

The industry split that hosts this test is now five-way at the value-added frontier — mining
($w^{QN}_m=0.118$), non-mining market ex-agriculture ($w^{QN}_{nm}=0.583$), non-market public
($w^{QN}_{nmk}=0.185$), ownership of dwellings ($w^{QN}_{dw}=0.093$) and agriculture
($w^{QN}_{ag}=0.021$) — but the BI rejection is anchored on the mining vs non-mining-business cut,
which is the relevant partition for wp1044 Eq 46. Candidate future extensions: (i) lengthen the AU
sample by splicing pre-1993 ANA data; (ii) extend the equation with a Bernanke–Gertler–Gilchrist
financial-accelerator shock (the leverage-based NFC accelerator now in the financial block is a
partial step in this direction); (iii) re-estimate wp1044 on a longer French sample to verify whether
part of the AU $R^2$ shortfall is a mechanical sample-length effect.

### G.7 What the live block looks like today

The Option-1 calibration is preserved, but two structural additions since this investigation deserve
a note here so the rejection is read in context rather than as the last word on the block.

First, the desired-investment target was re-anchored (2026-06-23) to the exogenous effective-labour
trend, so the forward-looking VA-growth FOC that this appendix rejected is effectively switched off in
production: the surviving wp1044 PAC term is the growth-neutral, backward form
$\kappa^{pac}_{ib}(\ell^{eff,cyc}-\sigma_{nm}\widehat{rKB}-\widehat{ib})$ with
$\kappa^{pac}_{ib}=0.0763$ derived from $(b_{0,ib},\rho_{ib},\beta_{pac})$, which goes to zero in the
long run so investment converges and $k^*=0$.

Second, the FR-BDF pure flow-target that this block inherited produces very slow capital convergence
(wp736 documents $\sim$40-year balanced-growth-path convergence). The production model adopts the
**PEER-A Tobin's-Q capital-stock accelerator** $\lambda_{kacc}\bigl[(\ell^{eff}+\lambda^N)-k^{nm}\bigr]$
with $\lambda_{kacc}=0.05$ (added 2026-06-25), keyed off the *exogenous* desired capital so it adds no
self-reinforcement and preserves the $1{:}1$ TFP/labour-to-GDP property; it shortens the half-life of
the non-mining capital gap from roughly 7.2 to 5.2 years. The accelerator's capital-gap coefficient is
right-signed but imprecise in the AU estimation, so $\lambda_{kacc}$ is calibrated small — the same
weak-identification verdict that drove the PAC rejection in the first place, now applied to the
capital-stock margin.

The net effect on the aggregate business-investment IRF is the qualitative story carried forward from
the business-investment chapter: a moderate, rate-sensitive non-mining leg combined with a damping,
rate-insensitive mining leg. Under a 100bp policy tightening (production VAR) aggregate
business-investment growth troughs at $\Delta\ln i^B=-0.260\%$ @Q4, contributing to the headline
output-gap trough of $-0.339\%$ @Q7 — a muted rate channel consistent with the AU DSGE evidence (RDP
2015-07), and a direct consequence of the rejection documented in this appendix: the forward-looking
investment FOC that would sharpen the rate channel is not identified on AU data, so it is not imposed.

## Appendix H: Methodology evolution and audit trail

This appendix records *how* the production calibration documented in the body chapters was
reached. It is provenance, not current specification: wherever a number here differs from a body
chapter, **the body chapter is authoritative** and the number here is a retired vintage shown to
make the lineage legible. The model's credibility rests on disclosing what changed and why, and on
retiring stale claims explicitly rather than letting them linger. The trail runs in several arcs:
the retired full-system Bayesian pipeline and the pivot to equation-by-equation OLS (§H.1); the
Phase L2 OLS audit and the E-SAT-shadow architectural fixes (§H.2); the trade-block oscillation
false trail that turned out to be an ABS *Trend*-versus-*Seasonally-Adjusted* data error (§H.3); the
industry five-way value-added split and the four-to-three expectation-regime collapse (§H.4); the
wealth/income consumption arc and the permanent-income restructure (§H.5); the wage-Phillips
slope history $\kappa_w:34.32\to125\to24.5\to17\to351.7$, including the 2026-06-30 switch of the wage
series to average earnings per employee (AENA) (§H.6); the Fix-C term-structure repair and the
Taylor-on-unemployment-gap swap (§H.7); the TFP$\to$GDP 1:1 supply rebuild (§H.8); the commodity
trend/cycle decomposition and the permanent-FX Dutch-disease RER trend (§H.9); the housing
credit/transaction block (§H.10); the dimension and IRF-headline lineage across drafts (§H.11); the
2026-06-28 `kappa_debt` name-collision fix (§H.12); the durable lessons (§H.13); the 2026-07-04
ECB-MC alignment workflow (§H.14); the labour-market vacancy/Beveridge buffer-stock block (§H.15);
and the optimal-control forecast mode with the occasionally-binding unemployment floor (§H.16).

The single recurring discipline behind every arc is the one stated in the body: *never impose a
stylized fact against a significant estimate, and never carry a stale number forward.* Several of the
episodes below are instances of an estimate having been mis-applied (a slope estimated on one object
and applied to another), mis-read (a Trend column read as a level), or silently overridden (a
parameter name re-used). The audit value of the trail is in naming the class of error each time.

### H.1 The retired Bayesian pipeline and the pivot to OLS

Early versions of the model used full-system Bayesian estimation (Metropolis–Hastings) as the
authoritative calibration. Its driver `au_pac_bayesian.mod` was **removed in cleanup commit `7995ce7`
and is not reproducible from the current tree**; the figures here are documented for provenance only.

The Expectation-SATellite (E-SAT) core was estimated by Bayesian MCMC (50,000 draws, two chains),
reporting a log marginal density (Modified Harmonic Mean) of **−1095.38**. A subsequent joint
full-system estimation identified 19 PAC and wage-block parameters plus 9 shock standard deviations
(`csminwel` mode search then 20,000 MH draws across two chains), reporting **Laplace LMD = −781.05**
and **MHM = −781.39**, with the Brooks–Gelman PSRF passing for all 28 parameters. Three findings from
that joint posterior are worth recording because they survived the pivot in spirit if not in number:
the wage Phillips slope identified cleanly with a positive structural sign; the CPI-indexation weight
$\gamma_w=0.354$ was large and sharp; and the consumption rate channel was significantly negative.

The project then **pivoted to equation-by-equation OLS** — the wp1044 (Dubois et al. 2026)
methodology — as the production calibration, and deleted the MCMC pipeline (production switch
`54d8ff7`; cleanup `7995ce7`). The motivating empirical finding from the switch is that the household
*direct* interest-rate coefficients are near zero under OLS, whereas the Bayesian priors had pulled
them toward economically significant values; the structural rate sensitivity instead loads onto the
forward present-value `pv_r_lh_gap` term. The Cogley–Sbordone time-varying-anchor extension was tested
at this stage and rejected (it worsened the Laplace LMD by 1.88 nats on AU data). All sixteen
single-equation estimators were subsequently ported to MATLAB (fifteen byte-identical to the original
implementations); the one non-trivial port lesson was that `readcell` parses ABS date strings
month-first whereas the construction code reads them day-first.

The pivot's standing claim — that the OLS calibration is the *production* one and the LMD headlines
are historical — is the reason every LMD figure in the old documentation must be read as provenance.

### H.2 The Phase L2 OLS audit and the E-SAT-shadow fixes (2026-05-28)

A systematic OLS pass replaced remaining wp1044 (France) calibrations with AU point estimates wherever
AU data existed (ABS 5206 IPD, RBA I02 commodity, RBA F11 TWI), under a *use-OLS-unless-Dynare-fails*
convention. Of roughly 35 audited coefficients, about 25 were written back as AU point estimates and
about 10 reverted, for one of two reasons: **(a) Blanchard–Kahn failure** — an unconstrained wage
Phillips indexation $\gamma_w=1.59>1$ closes a wage–price spiral, and the long-run trade elasticities
had insignificant or wrong-signed estimates whose magnitudes pushed eigenvalues outside the unit
circle; **(b) wrong estimator** — the spread/UIP parameters require GMM on a forward recursion, not
single-equation OLS. The audit also produced a perverse import-deflator flow coefficient (−8.59 on
$s^{gap}$, reverted), which motivated the eventual FR-BDF two-step ECM port. Two orphan calibrations
not part of any wp1044 specification (`b_di_c`, `b_ph_ih`) were zeroed.

The same review found three simulator state variables ($\hat y^{au}$, $\pi_{au}$, $u^{gap}$) defined by
E-SAT-style reduced-form equations rather than the FR-BDF structural identities. Per wp736, the E-SAT
IS/Phillips/Okun equations are the *forecasting* tools agents use, not the *defining* equations for
the simulator's states. The fix replaced them with structural identities and regenerated the five
`h_pac_*` policy-function blocks against the post-L2 calibration. A lesson recorded here — *additive
narrowing* — recurs through the later industry split: when a sector narrowing breaks BK, subtract the
sector-specific demand off the stable aggregate rather than renormalising by the sector share (the
$\times 1/\text{share}$ amplifies feedback and no stabiliser repairs the IRF afterwards).

### H.3 The trade-block oscillation: a Trend-versus-SA data error (2026-05-29 → 30)

An IRF oscillation of roughly eleven quarters was first (incorrectly) attributed to PAC-block ↔
demand-identity feedback, and a mixed wp1044/L2 hybrid was applied to the housing-investment and
employment speeds to shrink the policy-function loadings. Direct eigenvalue testing then showed the
dominant mode is invariant to every PAC lever (the $b_3$ accelerators, the $b_0$ speeds, policy
inertia) and moves *only* with the trade growth-persistence $b_{1,x}$:

| Experiment | Dominant mode after |
|---|---|
| $b_{3,ib}=0$ (BI accelerator off) | 0.9314 — unchanged |
| all $b_3=0$ (no contemporaneous demand loop) | 0.9314 — unchanged |
| $\lambda_i=0.50$ (less policy inertia) | 0.9329 — unchanged |
| all $b_0\times 4$ (faster PAC ECM) | 0.9316 — unchanged |
| $b_{1,x}\to 0.30$ | **mode gone** ($|\lambda|\approx 0.55$) |

Table H.1 — Eigenvalue test isolating the oscillation to the trade-persistence lever.

A robustness check made the high AU export persistence ($b_{1,x}\approx 0.78$) *look* genuine, and a
stability-constrained interim value was adopted. Pursuing the implied mining/non-mining export split
then surfaced the **actual root cause**: the export and import volume series in use were the ABS
*Trend* (Henderson-filter-smoothed) chain-volume columns, not Seasonally Adjusted. A Trend series is a
centred moving average; its mechanical AR(1) $\approx 0.74$ is smoothing, not economic momentum.
Re-estimated on the **Seasonally Adjusted** columns, $b_{1,x}=0.092$ and $b_{1,m,ne}=0.185$, so
$\sqrt{b_1}\approx 0.30/0.43$ places the complex roots well inside the unit circle and the oscillation
vanishes with no constraint. A follow-up full-model SA audit found one further instance of the same
class (an unemployment column read via a position heuristic; corrected to read the Series-Type
metadata row), with negligible impact. The durable lesson — recorded again in the 2026-06-22 data
audit, which found a live instance (an import-deflator regressor reading an ownership-transfer-costs
*Trend* column rather than the dwellings SA column, fixed in place) — is that ABS spreadsheets must be
read by Series-ID lookup with a Series-Type assertion, never by hardcoded column index.

### H.4 The industry split and the four-to-three regime collapse (2026-06)

The model was single-sector, then briefly two-sector (mining versus non-mining). It is now a
**five-way gross-value-added partition** with GDP formed as a VA-weighted sum (the reconstruction
identity holds to $2.7\times10^{-11}$; live VA weights $w^{QN}$ = mining 0.118 / non-mining market
0.583 / non-market 0.1849 / dwellings 0.0928 / agriculture 0.0213). The non-mining-market potential
was promoted from a log-linear surrogate to a genuine nonlinear CES aggregator in which the elasticity
$\sigma_{nm}=0.5366$ (t = 12.9) bites in the production function rather than only in a first-order
approximation; mining, dwellings, non-market and agriculture were given explicit level production
functions. Under the **F2 gap-as-residual flip**, the realised output gap became the residual
$\hat y^{au}=\ln Q-\ln Q^N$, a production/demand hybrid, with a trend-cointegration error-correction
term ($\theta_{dem}=0.05$) tying demand to potential so that the residual gap cointegrates under
permanent trend shocks. A `kappa_mqc` commodity-currency leak — a $\times 100$ units artifact that had
earlier inflated the commodity IRF — was retired here, cutting the 10%-commodity GDP peak from about
$+0.72\%$ to about $+0.17\%$ in the then-current vintage (later superseded again by the trend/cycle
rebuild of §H.9).

The expectation configurations were collapsed from **four** (VAR / O2 / Full-MCE / MCE-PAC) to
**exactly three** selected by a single `-DREGIME=N` switch: **REGIME=0** VAR backward (production
headline, $\max|\mathrm{eig}|=1.000$); **REGIME=1** full-MCE (every PV object forward,
$n_{\exp}=11$, $\max|\mathrm{eig}|=2.058$); **REGIME=2** HYBRID (the financial-market jumpers
`pv_i`/`pv_i_uip`/`pv_r_lh_gap` forward, the real side and PAC blocks backward, $n_{\exp}=3$,
$\max|\mathrm{eig}|=1.0875$; the production default). Two old claims were retired in the process: the
"O2" label, and the characterisation of full-MCE as *catastrophic* (a $\approx-99\%$ blow-up). The
blow-up predated the 2026-06-09 $s^{gap}$ re-specification; once that was in place full-MCE solves
cleanly and gate-passes. The genuine ordering — established only after the myopic-extractor artifact of
§H.5 was fixed — is that the forward regimes *amplify* the monetary transmission, not dampen it.

### H.5 The wealth/income consumption arc and the permanent-income restructure

The consumption block was rebuilt to carry the ECB-MC household income-and-wealth structure in gap
space, in four layers: a property-income process ($\rho_{prop}=0.644$, t = 7.2; $\alpha_{prop,ph}=0.256$,
t = 3.0); a financial-wealth gap; a bounded cointegrating target carrying wealth (`DE_HH_OCOR` form);
and an SFC saving$\to$wealth loop ($\rho_{fw}=0.802$, t = 13.7; $\alpha_{fw,i}=-0.675$, t = −2.56). A
key empirical correction is that the original short-run wealth term $\alpha_{c,w}$ was retired (set to
0): a wealth effect is a *level* effect, and the earlier first-difference rejection was itself a
mis-specification. Carrying wealth in both the cointegrating target and the short-run equation
double-counts.

Two later corrections retired stale claims of their own. First, the **myopic-extractor artifact**: the
IRF extractors silently fell back to a backward recursion $T=-J_0^{-1}J_{-1}$ that *drops the lead
block* whenever the forward solve failed, so a broken full-MCE solve masqueraded as a valid IRF
sitting near the VAR value. The break was bisected to a contemporaneous VA$\to$CPI deflator identity
that coupled a forward-jumping price level into the same period; the fix was a unified FR-BDF Eq-80
level-anchored ECM deflator serving all three regimes, plus a hardened extractor that *errors* rather
than dropping leads. The "VAR $\approx$ MCE, MCE shallower" reading was the artifact; properly solved,
the forward regimes are deeper.

Second, the **permanent-income routing**. The often-repeated claim that consumption $a_{c,yh}=0.10$
"because the unit elasticity breaks BK," and that the ToT income channel is "dead, $\lambda_{toti}=0$,"
were both retired. The unit-elasticity BK break no longer occurs: $a_{c,yh}$ was set to the ECB/FR-BDF
unit value **0.419** ($=1-\rho^c_{aux}$), moving the monetary output trough from $-0.35\%$ to
$-0.39\%$ with prices unchanged. The clarifying distinction — recorded so it is not re-muddled — is
that permanent income *does* reach GDP, through the cyclical target $\hat c$ (the FR-BDF eq-60 object,
unit long-run elasticity); only the *redundant* `pv_yh`$\to\ln C^\star$ Beveridge–Nelson trend object
is correctly excluded from the gap. The ToT income channel is **live but small**: a commodity windfall
reaches household property income via $\alpha_{prop,com}\cdot pcom^{level}$, faithfully tiny because
the AU household dividend response to commodities is empirically weak (foreign-ownership mute). The
dampening verdict was negative: even at unit elasticity, full-MCE stays deeper than VAR — the MCE/VAR
wedge is FX/rate-driven, not consumption-driven, and AU's belief companion is a lagged smoother rather
than an optimistic forecaster, so there is no optimism for forward agents to strip.

### H.6 The wage-Phillips slope history ($\kappa_w:\ 34.32\to125\to24.5\to17\to351.7$) and the AENA wage switch

The wage-Phillips slack slope $\kappa_w$ has the most instructive lineage in the model, because each
move corrected a *mis-application* of an estimate (or a change of units, or of the underlying wage
series) rather than re-estimating the economics.

1. **$34.32$.** The OLS slack slope is $0.3432$ per pp of unemployment gap (t = −2.96, N = 121),
   significant. An earlier draft had imposed a near-flat slope against this estimate, on the
   "stylized fact" that the AU Phillips curve is flat; correcting the $\times 100$ fraction-class units
   restored the significant value $\kappa_w=34.32$ ($=0.3432$ in fraction units). The lesson recorded:
   *never impose a stylized fact against a significant estimate.*
2. **$125$ (slope-on-PV).** The slope was estimated on the **contemporaneous** unemployment gap but
   *applied* to `pv_u_gap`, a discounted-mean object roughly $0.275\times$ the size of the
   contemporaneous gap, muting the wage channel about $3.6\times$. FR-BDF estimates the slope *on* the
   PV; the consistent value is $0.343/0.275\approx 1.25$ per pp, i.e. $\kappa_w=125$. With this
   correction the production CPI moved from $-0.10$ to $\approx-0.30$ %/q (peer-mid), and the
   "flattest CPI of all peers, deliberate property" story was **retired as an artifact** — the
   flatness was a slope-PV muting bug, not a property of AU pricing. (The CPI-direct slack channel
   *is* genuinely flat, $\kappa_{\pi}$ insignificant; the wage channel is steep. Only the latter had
   been muted.)
3. **$24.5$.** When the belief-rate term structure was repaired (§H.7, Fix-C), the belief present
   values changed and $\kappa_w$ was recalibrated to the new PVs, landing at $\kappa_w=24.5$
   alongside $\alpha_{s,uip}:0.075\to0.0185$.
4. **$17$ (the AENA wage switch).** On 2026-06-30 the wage-inflation object $\pi_w$ was switched from a
   synthetic unit-labour-cost proxy to **average earnings per employee (AENA)** — compensation of
   employees divided by employment (ABS 5206). The alternatives were rejected on data grounds: the
   total-compensation *bill* confounds hours and headcount, and the Wage Price Index produced a
   negative forecast. The re-estimation on AENA gave own-lag persistence $\lambda_w=0.356$ and
   CPI-indexation weight $\gamma_w=0$ (the AENA indexation term was insignificant and wrong-signed, so
   the wage anchors to $\bar\pi_{au}$ in the long run). The important *qualitative* consequence is that
   the real wage becomes flat / anchored under the AENA measure. $\kappa_w$ was then recalibrated to
   17 to preserve the then-current CPI transmission target ($\approx-0.18$ pp p.a.) — an IRF-target
   calibration made inside an economy that still carried the $e$-level ERPT seam and the near-nil
   Taylor activity leg. (A cautionary estimation note recorded from this switch: the constrained
   "$R^2$" reported on a gap-variance basis can turn negative — $-0.48$ here; the standard $R^2$ on
   $\pi_w$ is the meaningful one.)
5. **$351.7$ (live).** Two later units repairs removed the reasons for target-chasing. The 2026-07-03
   deep review restored the consumer ERPT to its estimated at-the-dock value and rescaled the Taylor
   unemployment leg to its intended per-pp response (§H.7). With the seam gone, $\kappa_w$ was re-landed
   from the ESAT-BVAR estimation onto the fraction-class **PV** unemployment-gap scale, giving the live
   $\kappa_w=351.7$ (the effective response is $\approx0.644$ %/q per 1pp of unemployment gap; its
   status is ESTIMATED, on AENA with $\lambda_w=0.356$, $\gamma_w=0$). The bare number is large only
   because it sits on the discounted-mean PV object in fraction-class units; the economics is the same
   steep wage / anchored real-wage curve, and year-ended CPI under 100bp stays inside the empirical RBA
   band.

A slope-on-PV audit confirmed $\kappa_w$ was the *unique* live proxy mismatch: the consumption
real-rate PV slope $\alpha_{c,r}$ has the same proxy origin but is deliberately set to 0 (the ECB
no-Euler choice); the permanent-income MPC $\kappa_{inc}$ is a unit theory target, not a slope; and the
PAC and FX legs enter with consistently-built coefficients.

### H.7 The Fix-C term-structure repair and the Taylor-on-u-gap swap

A belief-rate "detune" ($\lambda_{i,belief}=0.1$) had been adopted to tame an
$i^{gap}\to pv_{i,uip}\to s^{gap}\to\text{trade}\to\hat y\to\text{Taylor}\to i^{gap}$ resonance that
blows up the un-insulated VAR. Investigation showed the detune's *real* defect was not "$\lambda$ far
from peers" but a **broken term structure**: a 100bp monetary shock moved the 10-year yield by
$\approx 0$ because the belief that prices the long rate was a monotone near-unit-root AR(1) that
cannot reverse. The PV loading $1/(1-\beta\lambda)$ grows from $0.10$ at $\lambda=0.1$ to $\approx 8.2$
at $\lambda=0.96$ — so the tame-but-broken detune and the blow-up are *the same artifact*. Re-tuning
the existing companion could not make it reverse (the $(1-\lambda)$ smoothing gate structurally
prevents reversal), and an AR(2) reversal was the *wrong* lever — averaging over the cycle cancels the
negative lobe and *kills* the long rate.

**Fix-C** (merged `7bd99ab`) is the right lever: a monotone AR(1) belief rate at $a_{1,i}=0.85$
(peer-consistent; the detune *retired*) with a **normalised** $pv_{i,uip}$ weight $(1-\beta_{uip})$ that
bounds the FX response without requiring reversal. The repair is partial — the 10-year yield moves
$+0.034$ on a 100bp shock and its unconditional standard deviation rises $0.26\to0.65$ — because the
adopted $\rho=0.85$ sits below the live $0.9576$ (a higher $\rho$ re-ignites the resonance). The full
regen accompanying Fix-C recalibrated $\kappa_w:125\to24.5$ and $\alpha_{s,uip}:0.075\to0.0185$. The
honest cost is that the shared FX coefficients are tuned for the backward VAR, so HYBRID/MCE FX run
shallow; the HYBRID regime (which sums the live persistent rate forward) gives a fuller repair and is
retained as the IRF/scenario option.

The **B1 Taylor-on-unemployment-gap swap** (merged `b540ca3`) re-pointed the policy rule's activity
leg from the output gap to the U−NAIRU gap, in both the live rule and the belief companion, with the
five PV literals and five h-vectors regenerated. All three gates passed with **no re-tuning** of
$\kappa_w$ or $\alpha_{s,uip}$. At the swap the live coefficient was $\beta_u=0.644$ and the belief
$\beta_{u,belief}=0.769$; both were later rescaled in the 2026-07-03 units repair to their fraction-class
values $\beta_u=64.4$ and $\beta_{u,belief}=9.90$ (the $\times100$ bridge that gives the intended
$\approx0.644$ %/q response per 1pp of unemployment gap — MARTIN-class). The swap left the Fix-C term
structure intact (the HYBRID forward jumpers price the live rate, immune to the belief swap), and the
worry that a U-responsive rule would amplify FX proved unfounded — the persistent $u^{gap}$ enters
$pv_{i,uip}$ with a large negative loading that damps FX ($s^{gap}:-1.83\%\to-0.99\%$, VAR). The
production CPI moved $-0.31\to-0.18$ %/q, peer-central (MARTIN-consistent). What B1 buys is structural
faithfulness — a U-centric rule with no live/belief seam — at near-zero cost to output transmission.

### H.8 The TFP$\to$GDP 1:1 supply rebuild

A recurring capital-over-accumulation defect made a permanent +1% labour-augmenting TFP shock raise
GDP $+1.14\%$ ($k^\star$ drifting to $+0.32$): the desired-capital targets keyed off
*capital-inclusive* potential, so capital chased its own output contribution, and the frozen belief-VAR
PACs (minted for the old mean-reverting targets) let investment overshoot. The fix, applied
symmetrically to business and housing investment (merged `a405647`), re-anchored the investment and
employment targets to the **exogenous** effective-labour-supply trend and replaced the frozen PAC
literals with the analytically growth-neutral form $\kappa_{pac}(X-\text{target})$, which goes to zero
in the long run so actual investment converges to target. The load-bearing piece was the PAC regen:
re-anchoring the target alone left $k^\star$ at $0.22$ because the frozen PAC, loading the now-persistent
target with mean-reverting coefficients, injected the residual.

A follow-up zeroed the three residuals so GDP is *exactly* 1.0000: the employment and rate residuals
were one coupled object (un-rebuilt Leontief sector-employment legs that tied headcount to the output
level with no productivity offset), and the dwellings residual ($0.95$) was the housing-land share
receiving no productivity gain. Subtracting $\Delta\ln\lambda_N$ from each sector-employment driver and
adding the land-efficiency term to dwellings made all five sectors converge to 1.0000 with employment,
$u^{gap}$ and the rate at zero. Both edits net to zero for every non-TFP shock, so the monetary,
fiscal and commodity IRFs are bit-identical (verified $\max|\text{IRF diff}|=5.9\times10^{-14}$). The
cost is real: FOC-disciplined investment is less demand-responsive, so the monetary output *gap*
shallowed $-0.49\to-0.38$ — but prices and FX were bit-preserved. A separate Harrod-neutral
consistency fix (merged `2be4c53`) renamed the technology object `tfp`$\to$`lambdaN`
(labour-augmenting, PEER-B convention) and set $\Delta\ln\text{prod}=\Delta\ln\lambda_N$ rather than the
Cobb–Douglas–Hicks $\Delta\ln\text{tfp}/(1-\alpha_k)$, which had overstated the productivity-shock wage
and deflator response by about $1.82\times$. The live coherence numbers are +1 s.d. TFP $\to$ GDP
$+1.07\%$ ($\approx$1:1, Harrod-neutral) alongside +1% population $\to$ +0.99% and −1pp NAIRU $\to$ +1.05%.

### H.9 The commodity trend/cycle decomposition and the $s^{bar}$ Dutch-disease RER trend

The world-commodity-price block was re-architected (merged 2026-06-25) from an internally
inconsistent dual representation — a dampened mean-reverting gap for the real channels plus a separate
random-walk level for the nominal/deflator channels, with permanent shocks reaching *only* the nominal
side — into a clean **trend + observed-level + error-correction** decomposition: a driftless trend
$pcom^{bar}$ (I(1), zero real growth), an observed level $pcom^{level}$ error-correcting to it at speed
$\lambda_{pcom}=0.10$ (half-life $\approx 1.6$ yr; the old $(1-\rho_{pcomgap})=0.255$ was far too fast),
and the gap $pcom^{gap}=pcom^{level}-pcom^{bar}$. The first stage was bit-identical (the old dampened
accumulator was algebraically an EC to a fixed zero); the second routed a permanent terms-of-trade
move into the real channels (mining cash flow, fiscal royalties, foreign income, household property
income) so that a permanent commodity shift raises permanent mining capex, capacity, and fiscal flow,
with the output gap neutral. Mining investment was given a forward-looking PAC (Route B1) using a
frozen belief-VAR h-vector with $pcom^{gap}$ added as a belief state, with a growth-neutrality fix so
the persistent legs receive zero PAC (it had been overshooting +26%).

The deferred FX piece — the permanent **Dutch-disease RER trend** — was then executed: a new
real-exchange-rate trend $s^{bar}=-\theta_{rer,com}\cdot pcom^{bar}$ with $\theta_{rer,com}=0.107$
(the cointegrating $\ln\text{TWI}\sim\ln pcom$ elasticity) routed into the I(1) export/import *level*
targets and the FX level, **never** into the stationary $s^{gap}$ or growth rates. The
make-or-break lesson, recorded prominently: routing the I(1) $pcom^{bar}$ into a *stationary* gap (the
first FX attempt, $-\beta_{s,perm}\cdot pcom^{bar}$ in $s^{gap}$) made $s^{gap}$ itself I(1) and blew
up its simulated variance $49\times$; reverted. With the trend kept out of the gap block, the
permanent ToT shock is textbook Dutch disease — a permanent appreciation, non-resource exports down and
imports up permanently, resource exports up via capacity, the output *level* real-neutral — and the
moment validation passes ($s^{gap}$ stays near $4\times$ data std, all stationary standard deviations
unchanged). In the current VAR gate a 10% permanent terms-of-trade shock (`eps_tot_perm`) gives
$\hat y^{au}=+0.140\%$ @Q13 and $s^{gap}=+1.894\%$ @Q12 (AUD appreciates, fully reverting to a
permanent-level relationship). The transitory 10% commodity gap shock (`eps_pcom`) gives
$\hat y^{au}=+0.234\%$ @Q38 with an early gap *dip* (demand lags the slow capacity cycle) and
$s^{gap}=-4.115\%$ @Q13 (AUD appreciates) — superseding all earlier commodity headlines, including the
now-retired `kappa_mqc` vintage.

### H.10 The housing credit and transaction block

The housing block was extended (2026-06-25) with features absent from every reference model. A
cross-model survey is recorded as part of the audit: *no* reference (ECB-BASE/ECB-MC/FR-BDF in either
vintage/peer AU models/RBA) carries a mortgage-turnover, refinancing, or mortgage-equity-withdrawal
variable; PEER-A is the only reference separating housing from financial wealth in consumption; and the
FR-BDF update (Bové 2020) is the only one with a true accumulating debt stock, which it wires to house
prices rather than consumption. AU-PAC's cash-flow debt-service channel is therefore best-in-class for
AU. The additions were endogenous leverage ($d2y^{gap}$ building with house prices, $\rho_{d2y}=0.68$,
Hamilton t = 10.1), **net** housing equity (wealth net of debt, $\kappa_{debt}=0.3$), ownership-transfer
costs carved out ($\approx 1.8\%$ of GDP, $\approx\tfrac13$ of the dwellings line), and a stamp-duty
housing-wealth channel ($+1$pp duty $\to$ house $-1.72\%$, wealth $-0.74\%$, consumption $-0.41\%$),
unified at source through a housing-turnover variable ($to^{gap}$) that is the sole price$\to$leverage
route and the carrier of the stamp-duty lock-in. The turnover loadings could not be estimated (no AU
transactions series in the repository) and are calibrated; $\kappa_{d2y,ph}$ was weak and
detrend-fragile (the 1:1 price–leverage link lives in the *trend*, not the gap). A Tobin's-Q capital
accelerator ($\lambda_{kacc}=0.05$) was adopted from PEER-A to speed capital convergence (half-life
$\approx 7\to 5$ yr), keyed off the *exogenous* desired capital so TFP$\to$GDP stays 1:1 and the gap is
unchanged. All these additions are gate-passing, near-bit-identical at the production order-1 solve,
and pay off mainly in debt-cycle and stamp-duty-reform scenarios rather than the baseline IRFs.

### H.11 Dimension and IRF-headline lineage across drafts

The dimensions and the monetary trough are the figures most often transcribed stale, so their
progression is recorded explicitly. The endogenous/shock/parameter counts ran
$180/53/\!\sim\!351 \to 220/61/479 \to 373/80/553 \to 389/90/632 \to$ **405/92/668** (the current
canonical), driven by the industry five-way split, the FR-BDF pricing port, the wealth/income arc, the
housing credit block, the commodity and labour-supply rebuilds, the `kappa_debt` split of §H.12, the
ECB-MC labour-share and fuel-split additions of §H.14, and the Beveridge vacancy block of §H.15. The
monetary trough (100bp tightening, production VAR) ran through the vintages
$-0.081\%$ (gap, early) $\to -0.130\%/-0.144\%$ (post mortgage-rate and SA-data fixes) $\to$
$-0.2718\%$ (post $b_{3,x}$ export fix) $\to -0.329\%$ (the 2026-06-22 wealth-arc vintage) $\to$
$-0.371\%/-0.394\%$ (the 2026-06-28 re-pin) $\to$ **$\hat y^{au}=-0.3394\%$ @Q7, $s^{gap}=-0.6273\%$
@Q6** (the current VAR gate, `check_bk_var`). The old paper's $-0.329\%/-0.324\%$ headline, and the
still-older $-0.2718\%$ and $-0.081\%$ figures, are all stale. The regime ordering by gap trough is now
**VAR $-0.3394\%$ $<$ MCE $-0.3783\%$ $<$ HYBRID $-0.3861\%$**: the financial forward jumpers *amplify*
transmission, the opposite of the early "MCE shallower than VAR" reading (which was the myopic-extractor
artifact of §H.5). One export/FX sign fix anchors much of this lineage: the short-run export-vs-FX
coefficient $b_{3,x}$ was changed from a wrong-signed, insignificant AU OLS estimate ($-0.361$) to the
wp1044 theory value $+0.10$, which had been making a depreciation reduce exports and a commodity boom
contract GDP, and which inflated the NFA monetary response four-to-five-fold. (Between the 2026-06-28
re-pin and the current gate several post-06-28 workflows — the AENA switch of §H.6, the 2026-07-03
units repairs of §H.6–H.7, and the ECB-MC alignment of §H.14 — moved the trough; the level figures
above are the ones verifiable against the live `check_bk`/`check_bk_var` gate output. A full numeric
IRF re-pin of the body chapters against these artifacts is a standing follow-up item.)

### H.12 The `kappa_debt` name-collision fix (2026-06-28)

During the final re-pin a parameter **name collision** was found and fixed. The housing net-equity
weight $\kappa_{debt}=0.3$ (§H.10) shared its name with the fiscal transfer-rule debt-stabilisation
*speed*, which was intended to be $0.05$. Because both assignments used the same symbol, the last-wins
preprocessor behaviour **silently overrode the fiscal speed from $0.05$ to $0.3$** — a 6$\times$
unintended acceleration of the debt-stabilising transfer rule. The fix renamed the fiscal speed to
$\kappa_{debt,fiscal}=0.05$, taking the parameter count $631\to 632$ at the time. Because the
fiscal-debt channel is report-only (gated out of the live dynamics), **all headline IRFs were
bit-identical** — verified $\hat y^{au}=-0.3708\%$ @Q7 and $s^{gap}=-0.9949\%$ @Q5 unchanged at that
vintage, gate PASS. The episode is recorded here as a clean instance of the class of error this
appendix exists to surface: a silently-overridden estimate, caught only by a deliberate re-pin against
the live model.

### H.13 Durable lessons

The trail yields a short list of disciplines that the body chapters apply throughout:

- **Read ABS by Series-ID and assert the Series Type.** A *Trend* (Henderson-smoothed) column read as a
  level injects a spurious AR(1) $\approx 0.74$ (the eleven-quarter trade oscillation, §H.3; the
  import-deflator bug, 2026-06-22). Position heuristics silently mis-select Original/SA/Trend blocks.
- **Apply an estimate to the object it was estimated on.** The wage slope estimated on the
  contemporaneous gap but applied to a present value muted the channel $3.6\times$ ($\kappa_w$, §H.6).
- **Never impose a stylized fact against a significant estimate.** The "flat AU Phillips curve" was
  imposed against a $t=-2.96$ slack slope; the flatness was a muting artifact, not a property (§H.6).
- **Mind units-class seams.** A fraction-class gap entering a percent-class rule (or PV) runs at
  $\approx 1/100$ strength: the Taylor unemployment leg and the wage-PV slope both had to be $\times100$
  rescaled ($\beta_u:0.644\to64.4$, $\kappa_w$ onto the PV scale; §H.6–H.7), and the transitory FX
  pass-through into the import deflator needed the same bridge on the $s^{gap}$ delta (§H.14, the
  2026-07-03 `e_level` fix).
- **Wealth and trends are level effects.** A wealth effect rejected in first differences is
  mis-specified ($\alpha_{c,w}$, §H.5); an I(1) commodity trend routed into a stationary gap blows up
  the variance $49\times$ ($s^{bar}$, §H.9).
- **Frozen PACs must be regenerated when targets change.** Re-anchoring an investment target to a
  persistent driver without regenerating the mean-reverting PAC injects a permanent overshoot
  ($k^\star$, §H.8; the mining +26% overshoot, §H.9).
- **Gate the forward regimes and watch for silent fallbacks.** A broken forward solve masqueraded as a
  near-VAR IRF because the extractor dropped the lead block (§H.5); a reused parameter name silently
  overrode a calibration (§H.12). Both were caught only by a deliberate gate or re-pin, never by the
  routine suite.
- **A recursive add-on must be bit-identical to prove it.** Both the Beveridge block (§H.15) and the
  optimal-control constraints (§H.16) ship with their feedback knobs at zero and are verified
  bit-identical to the pre-block model before any knob is turned on — the add is auditable in isolation.

### H.14 The ECB-MC alignment workflow (2026-07-04)

A structured gap-versus-levels comparison against ECB-MC (Angelini et al. 2025, WP 3119) found two
places where the AU model carried a cointegrating relationship only in gap space, with no level anchor:
an I(1) labour share (no wage/ULC level error-correction anywhere — the real-wage gap $rw^{gap}$ was a
*flow*), and no wealth *stock* in the consumption target. A seven-stage workflow was executed and
committed the same day, under the project's estimate-before-imposition rule (impose theory targets,
estimate speeds and short-run dynamics, calibrate only if unidentified), one stage per commit with a
full gate battery each.

The stages that landed structural change:

- **H1 — labour-share level anchor.** A new log-level real-wage anchor `ln_rw_level` was added to the
  wage-Phillips equation with speed $\lambda_{rw,lvl}$, so the labour share now reverts rather than
  drifting. The acceptance test is that a wage cost-push $\varepsilon_w$ peaks the labour share
  $\approx+1.08\%$ and **fully reverts** (half-life $\approx11$q; it had been permanent). The speed
  landed *small* ($\lambda_{rw,lvl}=0.055$ live) because the labour-share cointegration is borderline
  (DF-GLS significant at 10%, break rejected); the loading is gated-small deliberately, promotable when
  the cointegration firms up.
- **S4 — employment real-wage leg.** The employment auxiliary picked up a real-wage-level term
  $a_{n,rw}=-0.0159$ (estimated), so a higher labour share drags employment.
- **H2 / Stage 3 — wealth-level anchor DATA-REJECTED.** The ECB-MC wealth-*level* target was tested and
  rejected for AU (the net-worth/GDP ratio is I(1) with an insignificant short-run loading); the
  reverting `wealth_gap` design is ratified rather than re-architected. This is disclosed at
  $\alpha_{c,w}$ with no machinery added — a stage *downgraded* by a data rejection rather than
  blocking the pipeline.
- **S/F — fuel split.** The import fuel-price series was split into USD and AUD legs with an estimated
  pass-through ($\beta_{fp}=0.925$, t = 6.1) and its own shock, re-pointing the import and energy
  deflators; the interest-rate moment fell from $8.79\times$ to $\approx5.26\times$ data std.
- **F8 / S2 — trade deflator re-point, definitive resolution.** A close-out probe showed that raw
  own-deflator relative-price trade legs are **nominal-contaminated**: a belief-anchored domestic VA
  price passes only $\approx2.5\%$ of a purely-nominal permanent FX shock (`eps_e_perm`), so raw
  relative-price levels would shift trade *volumes* permanently on a nominal shock. The final form is
  the real-exchange-rate (RER) switching leg plus the deflator's *own* error-correction residual
  ($(p_M-p_M^\star)/100$), which is stationary under every shock by construction and restores
  `eps_e_perm` neutrality. The definitive wall for a genuine-level export deflator is the nominal
  pass-through (trending-target territory), not a missing non-resource deflator.

A units repair rode alongside (2026-07-03, deep-review C1): `e_level` is percent-class, so the
fraction-class $s^{gap}$ delta feeding the import deflator needed a $\times100$ bridge (it had been
entering at $\approx1/100$ of the estimated pass-through). Net effect of the day: every ratified-hot
moment moved *toward* the data ($\hat y^{au}$ $2.10\to2.00$, $s^{gap}$ $3.64\to3.24$, $i_{au}$
$8.76\to5.22$, $\pi_w$ held). The standing open item is the prose re-pin of the paper against the
post-workflow artifacts (now also covering $\kappa_w=351.7$, the employment-Okun weights, $n_{hat}$,
`ln_rw_level`/$a_{n,rw}$, the fuel split, and the trade re-point). The recurring lesson from this arc:
route an I(1) object through a level error-correction, never a stationary gap; and disclose a
data-rejected ECB-MC channel plainly rather than imposing it.

### H.15 The labour-market vacancy / Beveridge buffer-stock block (2026-07-08, `BEVERIDGE=2` default)

AUSPAC previously had **no** vacancies or matching: unemployment was a pure linear accounting identity
$u^{gap}=-\widehat{\ln n}+\phi_{lfp}\,lfp^{gap}$ with no floor, so nothing stopped a large positive
demand shock from driving measured $u$ implausibly low. A gated `@#if BEVERIDGE` block adds a
labour-market matching layer, motivated by the PEER-A author's advice (unmet labour demand should route
into a proper adjustment and stop $u$ from going negative). It ships in two variants selected by the
gate value — `BEVERIDGE=1` is a DMP search-and-matching variant with free-floating vacancies;
**`BEVERIDGE=2` is the PEER-A buffer-stock variant, the production default and the one described below**.

The block is **recursive at its default activation knobs** ($\kappa_\theta=b_{fill,n}=0$): with the two
feedback loops off it feeds nothing back into the core, so the model is **bit-identical to the
pre-block version in every regime** (verified: `check_bk` for REGIME 0/1/2 PASS, the monetary IRF
unchanged at $\hat y^{au}=-0.3861\%$ HYBRID, the estimation vintage reproduced exact). Until a knob is
turned on it adds only the vacancy/tightness/convex-$u$ **diagnostic** objects. All the block's
variables are mean-zero gaps at steady state.

The buffer-stock equations, naming each object on first use, are:

- **Equilibrium vacancy gap:** $vstar^{gap}=-b_{ev,slope}\,u^{*gap}$ — the equilibrium vacancy rate
  moves inversely with the NAIRU gap $u^{*gap}$.
- **Vacancies as unmet labour demand** (desired minus filled employment):
  $v^{gap}=vstar^{gap}+\kappa_{buf}\,(\hat n-\widehat{\ln n})+\varepsilon_v$, where $\hat n$ is desired
  and $\widehat{\ln n}$ realised log-employment.
- **Tightness:** $\theta^{gap}=v^{gap}-\hat u$ (with $\hat u$ the log-unemployment gap).
- **Cobb–Douglas matching:** job-finding $f^{gap}=(1-\xi_{match})\theta^{gap}$ and filling
  $q^{gap}=-\xi_{match}\theta^{gap}$.
- **Convex measured unemployment** (report-only, floored at zero):
  $u^{bev}_{meas}=nairu_{rep}\,\exp(100\,u^{gap}/nairu_{rep})$.
- **Feedback (default OFF):** tightness raises wages by $+\kappa_\theta\theta^{gap}$ in $\pi_w$, and
  filling feeds employment by $+b_{fill,n}\,q^{gap}_{-1}$ in the employment ECM.

Estimation is against ABS 6354 Job Vacancies (via the OECD/FRED series `LMJVTTUVAUQ647S`; the ABS SDMX
API was unreachable), ABS 6202 unemployment/employment, HP(1600)-filtered over 1993Q1–2023Q4 (the
2008Q3–2009Q3 survey suspension dropped, COVID dummied; `estimate_beveridge.m`, `results_beveridge.txt`):

| Parameter | Value | Status | Note |
|---|---|---|---|
| $b_{ev,slope}$ | 0.188 (se 0.009) | estimated | trend-$R^2$ 0.79; full-sample slope −0.194, t −18.4 |
| $\kappa_{buf}$ | 4.13 (t 3.3) | estimated | ex-COVID 6.44 (t 4.8) |
| $\rho_v$ | 0.674 (t 10.2) | estimated | variant-1 AR persistence |
| $\varepsilon_v$ std | 0.089 | estimated | log-vacancy-gap residual |
| $\xi_{match}$ | 0.50 | calibrated | Petrongolo–Pissarides; hires-flow data unavailable |
| $b_{fill,n}$ | 0 | calibrated | see below |

Table H.2 — Beveridge / buffer-stock estimates (`BEVERIDGE=2`).

The $b_{fill,n}=0$ default is an *identification* honesty point, not a null result. The reduced-form
regression of employment growth on $q^{gap}_{-1}$ returns $-1.51$, but that coefficient is
**procyclicality, not the structural filling friction**: slack coincides with downturns, so the sign
and size reflect the cycle rather than a matching mechanism, and it is not identified without
matching-flow data. The advice is explicit — *do not* plug in $-1.51$; a small *positive* value
activates the buffer smoothly (e.g. $b_{fill,n}=0.10$ roughly halves the +100bp monetary $u$ response
at order 1).

Relative to PEER-A, which has an equilibrium vacancy rate (a logistic trend at $u=u^*$) and defines
labour demand as employment plus net vacancies but has *no explicit matching function* (job-finding is
implicit via long-term-unemployment exit rates), AUSPAC ports the buffer-stock structure faithfully:
labour demand enters via the identity, not as a regressor.

### H.16 Optimal-control forecast mode and the occasionally-binding unemployment floor (2026-07-07/08)

A finite-horizon linear-quadratic **optimal-control** forecast mode was added
(`forecast_optcontrol.m`), computing the loss-minimising cash-rate path from the current jump-off state
— the FRB/US / RBA "optimal control" projection. The policymaker minimises
$$L=\sum_{h=1}^{H}\beta^{h-1}\Big[w_\pi\,(\pi^{gap}_h)^2+w_y\,(act^{gap}_h)^2+w_{\Delta i}\,(\Delta i_h)^2+w_i\,(i^{gap}_h)^2\Big],$$
with all terms in annualised pp and the FRB/US baseline weights $(w_\pi,w_y,w_{\Delta i},w_i)=(1,1,1,0)$
on inflation, the **unemployment** gap ($act^{gap}$, the default activity target), the quarter-on-quarter
rate change, and the rate-level gap. Each target is affine in the control $e$ (the deviation of the
policy shock $\varepsilon_i$ from the estimated rule): $target=base+A\,e$, so $L$ is convex quadratic
and the interior optimum has the closed form $e^*=-Q^{-1}c$. The mode carries the same **3-regime
toggle** (`CFG.regime`: 0 VAR / 1 MCE / 2 HYBRID-default): in the backward regime the multiplier matrix
$A$ is a causal lower-triangular Toeplitz of the `eps_i` IRF; in the forward regimes it is a *dense*
anticipated-shock matrix built from the exact stacked-time (Fair–Taylor / LBJ) solve to a unit
anticipated shock at each horizon — i.e. forward guidance, so under REGIME=1/2 this is optimal policy
under commitment. A sweep hook (`OC_REGIME`) runs the same exercise across regimes.

Two occasionally-binding constraints are handled inside a single bound-constrained QP (`quadprog`),
because both are linear in the policy path $e$:

- the **effective lower bound** enters as $A_I e\ge (elb-4i_{ss})-i^{L}_0$ — a bound on the
  *instrument* (the cash rate), enforced over a near-term window and always feasible;
- the **unemployment floor** (merged 2026-07-08) enters as $A_U e\ge (u_{floor}-u_{ss})-g^U_0$ — a
  bound on an *outcome* that policy moves only with a lag, so it is enforced over a **medium-term
  window** (`u_floor_start=4`, with a graceful infeasible fallback).

The u-floor is the exact **mirror of the ELB**: it binds in *booms* (holding the projected path so
unemployment does not fall through the floor), where the ELB binds in busts. Both default OFF, so the
harness is bit-identical to the plain forecast until a bound is set.

The order-1 solve cannot show state-dependence, but a toolbox-free OccBin prototype
(`prototype_bev_occbin.m`, Guerrieri–Iacoviello guess-and-verify) demonstrates it on the estimated
buffer-stock IRFs: the *same* expansionary shock gives different $u$ responses by distance from $u^*$.
From a **tight** start ($u_0=3.0\%$) the unconstrained trough is an absurd $0.50\%$, the floor clips it
to $2.00\%$ for four quarters, and the excess demand is absorbed automatically into vacancies (via the
buffer identity $v^{gap}=\kappa_{buf}(\hat n-\widehat{\ln n})$); from a **slack** start ($u_0=6.0\%$)
the same shock is purely linear and the floor never binds. That "distance from $u^*$" convexity is a
genuine nonlinearity, and it is how the PAC family delivers state-dependence — occasionally-binding /
piecewise (like the ZLB), not smooth in the expectations. The floor level (2%) and shock size in the
prototype are illustrative, not estimated.

### H.17 The forward-regime label transposition and the 2026-07-12 IRF re-pin

A full-model evaluation (2026-07-12; `research/AUSPAC_MODEL_EVALUATION_2026-07-12.md`) found that
`repin_irf.m`'s forward-regime section had its two label strings transposed (`nm{reg+1}` indexed a
cell whose HYBRID and full-MCE entries were swapped), so every pin and paper draft descended from it
carried the HYBRID numbers under the full-MCE header and vice versa — while the *gate* reports
(`check_bk_report_regime{1,2}.txt`), which derive the regime from explicit `-DREGIME` flags and carry
the unambiguous eigenvalue signatures ($n_{\exp}=11$ full-MCE, $n_{\exp}=3$ HYBRID), were always
correctly labelled. Different sections had copied from different sources, so drafts were internally
split-brained on which forward regime is deeper. The corrected assignment — **VAR $-0.339\%$ $<$
full-MCE $-0.378\%$ (@Q6; $\ln Q$ $-0.433\%$ @Q8) $<$ HYBRID $-0.386\%$ (@Q7; $\ln Q$ $-0.451\%$
@Q18)** — reverses the headline "full MCE is deepest" reading of earlier drafts and *aligns* AU-PAC
with FR-BDF's regime pattern (wp736 Fig. 6.2.2: hybrid deepest, MCE shallower; the residual difference
is that AU-PAC's MCE stays above its VAR). The same re-pin refreshed the commodity IRF to the
post-C4-spillover / re-spliced-$\kappa^{gn}_c$ model (early gap dip $-0.217\%\to-0.081\%$ @Q9, late
peak $+0.234\%$@Q38$\,\to\,+0.203\%$@Q36, $\ln Q$ $+0.602\%\to+0.552\%$ @Q42, $s^{gap}$
$-4.115\%\to-4.146\%$), fixed a $\times100$ display bug in the pinned commodity CPI response (the
"+11.163%" pin was a percent-class variable double-scaled; true $+0.112$ %/q $\approx+0.45$ pp
annualised), and corrected three prose sign-labels on the foreign-demand FX response (the model
convention is $s$ up $=$ depreciation, so $s^{gap}=-0.531\%$ is an *appreciation*). The durable
lesson repeats H.13's: hand-copied labels drift exactly like hand-copied numbers — pin provenance to
machine-labelled artifacts (the regime-stamped gate reports), never to display-layer strings.

## References

Adjemian, S., Bokan, N., Darracq Pariès, M., Müller, G., and Zimic, S. (2024). "ECB-(RE)BASE: Heterogeneity in Expectation Formation and Macroeconomic Dynamics." *European Central Bank Working Paper* No. 2965. (Cited as "ECB-(RE)BASE" / "ECB WP 2965." The model-consistent variant of ECB-BASE by the same ECB-BASE/Dynare-PAC team; runs bounded full and hybrid model-consistent expectations with the monetary shock dampening. Its three present-value-resolvent-bounding devices — trend pulled out of every PV sum, no explicit real-rate Euler channel, term-premium/foreign block kept exogenous — are the diagnostic basis for the bounded full-MCE and HYBRID regimes.)

Adjemian, S., Brayton, F., and Zimic, S. (2024). "Solving Semi-Structural Models with Dynare." Dynare reference manual and workflow notes for the `pac_expectation` / `cherrypick` / `aggregate` pipeline used to build `dynare/au_pac.mod` from per-block auxiliary `.mod` files.

Adolfson, M., Laséen, S., Lindé, J., and Villani, M. (2007). "Bayesian Estimation of an Open-Economy DSGE Model with Incomplete Pass-Through." *Journal of International Economics*, 72(2), 481–511.

Angelini, E., Bokan, N., Ciccarelli, M., Lalik, M., and Zimic, S. (2025). "The ECB-Multi Country Model: A Semi-Structural Model for Forecasting and Policy Analysis for the Largest Euro Area Countries." *European Central Bank Working Paper* No. 3119. (Cited throughout as "ECB-MC" / "wp3119." The multi-country semi-structural PAC sibling of ECB-BASE; its Appendix E (German `DE` block) equations and Appendix F variable definitions are the per-domain template for the wealth/income→consumption arc, the five-way value-added split, and the gap-as-residual convention.)

Australian Bureau of Statistics (2024). "Australian National Accounts: Capital Stock and Capital Consumption (Tables 47, 48)." Cat. No. 5204.0. Annual factor-share series used for CES supply-side estimation.

Australian Bureau of Statistics (2024). "Australian National Accounts: Finance and Wealth (Household Balance Sheet)." Cat. No. 5232.0. Quarterly household financial-asset and net-worth series; source for the financial-wealth gap.

Australian Bureau of Statistics (2024). "Australian National Accounts: National Income, Expenditure and Product." Cat. No. 5206.0. Quarterly, seasonally adjusted. Expenditure aggregates, CVM volumes, and the Household Income Account income-decomposition series.

Australian Bureau of Statistics (2024). "Job Vacancies, Australia." Cat. No. 6354.0. Quarterly count of job vacancies (persons, seasonally adjusted); the survey was suspended 2008Q3–2009Q3. Obtained via the OECD/FRED mirror series `LMJVTTUVAUQ647S` (the ABS SDMX endpoint being unreachable at build time). Source for the labour-market vacancy / Beveridge buffer-stock block (with unemployment and employment from Cat. No. 6202.0); `estimate_beveridge.m`.

Australian Bureau of Statistics (2024). "Labour Force, Australia." Cat. No. 6202.0. Monthly/quarterly, seasonally adjusted. Unemployment rate, employment, participation and hours series underlying the four-margin effective-labour-supply block and the Beveridge-block tightness construction.

Australian Bureau of Statistics (2024). "Residential Property Price Indexes: Eight Capital Cities." Cat. No. 6416.0. Used for the housing-price gap from 2003Q3, spliced to a long-history series back to 1959Q3.

Australian Bureau of Statistics (2024). "Wage Price Index, Australia." Cat. No. 6345.0. Quarterly index, SA Private+Public All industries. Legacy wage-inflation observable; the current wage-Phillips curve is estimated on the AENA average-earnings-per-employee measure (compensation of employees from Cat. No. 5206.0 divided by employment from Cat. No. 6202.0).

Australian Bureau of Statistics (2025). "Private New Capital Expenditure and Expected Expenditure, Australia." Cat. No. 5625.0. Quarterly chain-volume measures, SA, by industry; mining vs non-mining capex split.

Ballantyne, A., Sharma, T., and Taylor, T. (2024). "Assessing Full Employment in Australia." *RBA Bulletin*.

Bank for International Settlements (2024). "Effective Exchange Rate Indices." BIS REER / NEER series for AUD.

Beckers, B. (2020). "Credit Spreads, Monetary Policy and the Price Puzzle." *RBA Research Discussion Paper* 2020-01.

Beechey, M.J. and Wright, J.H. (2009). "The High-Frequency Impact of News on Long-Term Yields and Forward Rates: Is It Real?" *Journal of Monetary Economics*, 56(4), 535–544.

Bishop, J. and Cassidy, N. (2017). "Insights into Low Wage Growth in Australia." *RBA Bulletin*, March 2017.

Bishop, J. and Cassidy, N. (2018). "Trends in Potential Output Growth." *RBA Bulletin*.

Bishop, J. and Tulip, P. (2017). "Anchoring Inflation Expectations in a Low Inflation Environment." *RBA Research Discussion Paper* 2017-08.

Bové, M., Boutin-Dufresne, F., and Penalver, A. (2020). "Modelling Household Debt Service in a Semi-Structural Framework." *Banque de France*. Candidate v3.0 extension for the mortgage-rate channel.

Brayton, F., Laubach, T., and Reifschneider, D. (2014). "The FRB/US Model: A Tool for Macroeconomic Policy Analysis." *FEDS Notes*, Board of Governors of the Federal Reserve System.

Cassidy, N. and Doyle, M.-A. (2018). "Wage Growth Puzzles and the Phillips Curve in Australia." *RBA Bulletin*, March 2018.

Cusbert, T. (2017). "Estimating the NAIRU and the Unemployment Gap." *RBA Bulletin*, June 2017.

Cusbert, T. and Kendall, E. (2018). "Meet MARTIN, the RBA's New Macroeconomic Model." *RBA Bulletin*, March 2018. (Cited as "MARTIN," the RBA's main full-system macroeconometric model.)

Dees, S., Henrot, M., and Vourc'h, A. (2022). "The Financial Accelerator in the Non-Financial Corporate Sector: Evidence and Modelling for FR-BDF." *Banque de France Working Paper*. Candidate v3.0 extension for the cost-of-capital channel.

Dubois, É., Aldama, P., Bonnet, X., Lepetit, A., Lemoine, M., Mogliani, M., and Zhutova, A. (2026). "FR-BDF Reloaded: An Update of the FR-BDF Model after a Decade of Use." *Banque de France Working Paper* No. 1044. (Cited as "wp1044." Source of the supply-block re-calibration method, the five PAC equation specifications replicated on AU data, and the imported BI calibration.)

Dvornak, N. and Kohler, M. (2007). "Housing Wealth, Stock Market Wealth and Consumption: A Panel Analysis for Australia." *Economic Record*, 83(261), 117–130 (originally *RBA Research Discussion Paper* 2003-07). Source for the Australian marginal-propensity-to-consume-out-of-wealth anchor.

Fair, R.C. and Taylor, J.B. (1983). "Solution and Maximum Likelihood Estimation of Dynamic Nonlinear Rational Expectations Models." *Econometrica*, 51(4), 1169–1185. The extended-path / stacked-time algorithm for solving forward-looking models under perfect foresight; the basis (with the LBJ refinement below) for the dense anticipated-shock policy multipliers in the optimal-control forecast mode (mode 3) and the forward-guidance channel of the HYBRID/MCE regimes.

Fair Work Commission (2024). "Annual Wage Review." Final decisions 2010–2024. Institutional source for the CPI-indexation channel in AU wage-setting.

Galí, J., Smets, F., and Wouters, R. (2011). "Unemployment in an Estimated New Keynesian Model." *NBER Macroeconomics Annual*, 26(1), 329–360.

Guerrieri, L. and Iacoviello, M. (2015). "OccBin: A Toolkit for Solving Dynamic Models with Occasionally Binding Constraints Easily." *Journal of Monetary Economics*, 70, 22–38. (Cited as "OccBin." Piecewise-linear method for occasionally-binding constraints; used for the prototype (`prototype_bev_occbin.m`) that makes the state-dependence of the unemployment response to a common shock visible — the buffer-stock floor binds near full employment and is slack otherwise — which the order-1 solution cannot show.)

Hambur, J., Cassidy, N., and Pugsley, B. (2024). "How Has Australian Monetary Policy Affected the Economy in Recent Years?" *RBA Research Discussion Paper*.

Iskrev, N. (2010). "Local Identification in DSGE Models." *Journal of Monetary Economics*, 57(2), 189–202.

Juillard, M. (1996). "Dynare: A Program for the Resolution and Simulation of Dynamic Models with Forward Variables through the Use of a Relaxation Algorithm." *CEPREMAP Working Paper (Couverture Orange)* No. 9602. (The "LBJ" stacked-time / relaxation solver — Laffargue (1990), Boucekkine (1995), Juillard (1996) — for perfect-foresight paths of models with leads, as implemented in Dynare and used to compute the dense anticipated-shock multiplier matrices in the optimal-control forecast mode and the forward regimes.)

Komunjer, I. and Ng, S. (2011). "Dynamic Identification of Dynamic Stochastic General Equilibrium Models." *Econometrica*, 79(6), 1995–2032.

Lemoine, M., Turunen, H., Chahad, M., Lepetit, A., Zhutova, A., Aldama, P., Clerc, P., and Laffargue, J.-P. (2019). "The FR-BDF Model and an Assessment of Monetary Policy Transmission to the French Economy." *Banque de France Working Paper* No. 736. (Cited throughout as "wp736" / "FR-BDF," the primary architectural reference for the PAC/gap design replicated on Australian data.)

McKibbin, W.J., Pedersen, M.B., and Robinson, T. (2015). "Improving the Macroeconomic Models Used for Monetary Policy at the Reserve Bank of Australia: A Small DSGE Model of the Australian Economy." *RBA Research Discussion Paper* 2015-07. (Cited as "RBA-DSGE." The RBA's small open-economy DSGE model used for the monetary-IRF sign and magnitude comparison.)

Mulqueeney, J., Ballantyne, A., and Hambur, J. (2025). "Monetary Policy Transmission through the Lens of the RBA's Models." *RBA Bulletin*, April 2025, pp. 9–18. (Overview of the RBA model suite, including MARTIN.)

Murphy, C.W. (2020). "Decisions in Designing an Australian Macroeconomic Model." *Economic Record*, 96(314), 252–270. (Cited as "PEER-A," the Murphy/Outlook Economics input-output–based neoclassical-CES + Keynesian model of the Australian economy — the closest AU comparator for the sector-block design, and the source of the buffer-stock labour-market structure (equilibrium vacancy rate, labour demand as employment plus net vacancies, no explicit matching function) that the AU-PAC Beveridge block ports.)

Petrongolo, B. and Pissarides, C.A. (2001). "Looking into the Black Box: A Survey of the Matching Function." *Journal of Economic Literature*, 39(2), 390–431. (The matching-function survey; source of the consensus Cobb–Douglas matching elasticity $\xi_{match}=0.5$ that is *calibrated* in the Beveridge block — an AU estimate is infeasible for want of hires-flow data — and used only to split labour-market tightness into the job-finding and vacancy-filling rates.)

Pissarides, C.A. (2000). *Equilibrium Unemployment Theory*, 2nd ed. Cambridge, MA: MIT Press. (The Diamond–Mortensen–Pissarides search-and-matching framework underlying the free-floating-vacancy variant (`BEVERIDGE=1`) of the labour-market block; the AU-PAC production default is instead the PEER-A buffer-stock variant.)

Reserve Bank of Australia (2024). "PEER-B: The RBA's Economy-wide Multi-sector Macroeconomic Model." (Cited as "PEER-B," the RBA's disaggregated multi-sector model; reference for the demand-determined non-market block and the land/dwellings production-of-rent treatment.)

Reserve Bank of Australia (2024). "Statement on Monetary Policy." Various issues, 2010–2024.

Reserve Bank of Australia (2024). "Statistical Tables: F1 (interest rates), F11 (mortgage rates), G3 (commodity prices)." Quarterly time series, 1976–2024.

Tinsley, P.A. (1993). "Fitting Both Data and Theories: Polynomial Adjustment Costs and Error-Correction Decision Rules." *FEDS Working Paper* No. 93-21, Board of Governors of the Federal Reserve System.

Zimic, S. (2023). "SemiStructDynareBasics: A Reference Implementation of FRB/US-style PAC Models in Dynare." ECB internal documentation and public GitLab repository. https://gitlab.com/srecko/SemiStructDynareBasics

