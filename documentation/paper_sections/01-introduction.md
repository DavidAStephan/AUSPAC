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
steady-state solve, carrying **389 endogenous variables, 90 exogenous shocks and 632
parameters** (46 Dynare auxiliaries). The production regime is purely backward
($\max|\mathrm{eig}(T)|=1.0$); the two forward regimes are Blanchard–Kahn determinate and
gate-passing on Dynare 7.0-arm64 / MATLAB R2026a. The remainder of this introduction sets out
what is new in this draft (§1.1), the headline results (§1.2), the structure of the paper
(§1.3), and a brief note on how the present numbers supersede earlier drafts (§1.4).

### 1.1 Contributions

This draft documents the model after several structural generations beyond the single-sector
replication. Seven contributions stand out; each is developed, with its estimation table and
signature impulse response, in the chapter cited.

**(i) A five-way gross-value-added supply partition.** The single-sector FR-BDF production
block is disaggregated into five chain-volume GVA branches whose weights sum to unity:
non-mining market ex-agriculture ($w^{QN}_{nm}=0.583$), mining ($0.118$), non-market public
services ($0.185$), ownership of dwellings ($0.093$) and agriculture ($0.021$). Only the
non-mining-market branch carries the full FR-BDF nonlinear CES aggregator plus factor first-
order conditions plus the PAC engine (the substitution elasticity $\sigma_{nm}=0.545$,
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

**(v) Labour-supply coherence.** Effective labour supply is built on four margins —
population, participation, hours and the NAIRU — multiplied through a single effective-labour
object that all five sector potentials read. The NAIRU enters via the effective employment rate
$(1-u^*)$ rather than an additive wage-Phillips shifter (both the old $\kappa_{unm}$ shifter and
the redundant $\kappa_w\!\cdot\!u^*$ leg are removed), and trend employment is written in
labour-supply form rather than inverted off output. The payoff is exact long-run accounting: a
permanent $+1\%$ population shock raises GDP $+0.99\%$ (per-capita $\approx0$), a $-1$pp NAIRU
raises GDP $+1.05\%$, $+1\%$ trend hours gives exactly $+1.00\%$, and TFP maps to GDP exactly
1:1 (Harrod-neutral labour-augmenting productivity, $k^*\to0$), with a Tobin-Q capital
accelerator ($\lambda_{kacc}=0.05$) speeding convergence (§4, §5).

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

Supporting these are the open-economy closure against a single US foreign bloc with a separate
Chinese world-demand signal in the commodity block (§11), the financial block — term structure,
a "Fix-C" monotone-AR(1) belief rate ($a_{1,i}=0.85$) that repairs a previously near-dead long
yield, a blended-WACC and an NFC leverage accelerator (§15) — a Taylor rule that leans on the
**unemployment gap** ($\beta_u=64.4$ on the fraction-class gap = 0.644 %/q per pp) rather than the output gap, and a native nominal-$P\cdot Q$
overlay reconciling the production and expenditure measures of GDP (§16).

### 1.2 Headline results

The headline transmission case is a 100 bp monetary tightening (the doctrine-honest scale
$0.25/\sigma$). In the production VAR regime the output gap troughs at **$-0.352\%$** (Q7),
real GDP at **$-0.388\%$** (Q8), and the AUD at $-0.59\%$ (Q6, an appreciation; the estimated companion damps the old rebound cycle), with
CPI inflation down a modest $-0.046$ %/q, the wage $-0.072$ %/q and the value-added-price
deflator $-0.246$ annualised pp — and the long run is money-neutral, with the gap and all
nominal levels reverting to $\approx0$. The forward regimes *amplify* the gap trough rather than
damp it (HYBRID $-0.401\%$, full-MCE $-0.386\%$, against VAR $-0.352\%$): it is the financial
forward jumpers (the term structure and UIP), not the real-side present values, that deepen
transmission. The earlier "full-MCE is intrinsically catastrophic" diagnosis is overturned —
after the $s^{gap}$ re-specification (normalised UIP loading) and the consumption restructure,
full MCE is bounded and gate-passing.

Two results are genuinely Australia-specific. The first is an **exchange-rate-pass-through
asymmetry that lives downstream of the border, not at the dock.** Measured at horizon $H=200$
from a permanent $+1\sigma$ depreciation, pass-through is fast and near-complete at the border —
**0.571** to non-energy import prices, **0.805** to energy imports, **0.688** to export prices —
but collapses to **0.143** at the consumer and **0.025** on domestic value-added prices, all
real-neutral. Weak FX→CPI transmission is therefore a property of the distribution-and-retail
margin, not of an absent border channel. The second is **muted commodity transmission to
domestic demand.** A 10% real commodity-price boom raises real GDP only **+0.449% by Q40**, and
reaches it slowly through a capacity–export cycle rather than a demand surge: the output gap
*dips* $-0.132\%$ at Q8 before supply builds, the AUD appreciates sharply ($s^{gap}\,-4.131\%$
at Q12), and the impact is inflationary ($\pi_{au}\,+0.140$ %/q, $\pi^Q\,+1.449$ annualised pp).
Four estimated facts deliver the muting — foreign-owned, import-heavy mining; low consumer-level
pass-through; a live but tiny household terms-of-trade income channel; and a saved (not
recycled) fiscal windfall — and the model defends it as a feature of the Australian economy, not
a defect, against the AU comparators peer AU models (§12, §18).

The remaining conditional responses round out the picture: a 1 pp foreign-demand shock is mildly
expansionary ($\ln Q\,+0.059\%$ at Q40, AUD depreciating); a 1 pp government-spending shock now
moves $\ln Q$ only $+0.397\%$ at Q4 — far below the old draft's $+1.49\%$, the direct consequence
of the demand-determined, tax-financed non-market rebuild; a 1 pp cost-push shock is the
inflation case ($\pi_{au}\,+0.819$, $\pi_c\,+1.120$); and a 100 bp term-premium shock contracts
$\ln Q$ by $-0.254\%$. These signatures, the permanent-shock coherence, and the unconditional
second moments are assembled in §17.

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
  hours and the NAIRU (§5).
- **Part III — Domestic demand (§6–§8).** The wealth/income consumption arc (§6); the housing,
  dwellings and credit/transaction block (§7); business investment and the capital stock (§8).
- **Part IV — Prices and the open economy (§9–§12).** The value-added price core and the
  FX-bearing deflator system (§9); external trade and the balance of payments (§10); the
  exchange rate, commodity currency and Dutch-disease RER trend (§11); and the commodity-
  transmission diagnosis (§12).
- **Part V — Policy, finance and closure (§13–§16).** Monetary policy and the term structure
  (§13); government, fiscal rules and taxes (§14); financial markets, the WACC and the
  accelerator (§15); and aggregation, identities and neutrality (§16).
- **Part VI — Properties and comparison (§17–§18).** The systematic impulse-response properties
  and second moments (§17); and the Australia-specific features benchmarked against the FR-BDF/
  ECB lineage and the RBA model suite — RBA-DSGE, MARTIN, peer AU models (§18).

Appendices give the complete variable, shock and parameter catalogues; the growth- and
money-neutrality proofs; the PAC $h$-vector and identification analyses; the business-investment
PAC-rejection study; and a methodology-evolution appendix consolidating the patch history.

### 1.4 A note on lineage and superseded numbers

This is a ground-up rewrite, and several headline numbers from earlier drafts are now stale and
should not be cited from those sources. The Taylor rule leans on the unemployment gap, not the output
gap; the "flattest CPI of all peers, deliberate" property was a muting artifact, now corrected; the
$\lambda_i^{belief}=0.1$ belief "detune" is retired in favour of the Fix-C monotone AR(1); the
consumption permanent-income elasticity is the unit $0.419$, not $0.10$; the government multiplier is
$\approx+0.39\%$, not $+1.49\%$. Where an earlier draft's claim conflicts with the live model, the
live value governs and the supersession is stated in the methodology-evolution appendix.

> **Revision note (2026-07-03, deep-review fix set).** A pre-release audit found and repaired a set
> of percent-vs-fraction units seams and inert wirings; the production model changed accordingly and
> this draft's parameter tables are updated, and **the full ground-truth re-pin (`repin_run.sh`) has
> been executed on the post-fix model — the headline prose figures carry the re-pinned values** (deep
> per-chapter satellite figures are refreshed on the same battery's artifacts). The fix set: (i) the nominal-FX
> level $e$ now carries the fraction-class $s^{gap}$ with its $\times100$ bridge — consumer
> exchange-rate pass-through had been running at $\sim$1/100 of its estimated at-the-dock value —
> and the permanent Dutch-disease trend $\bar s$ enters the fraction-class trade targets as
> $\bar s/100$ (a $+10\%$ permanent ToT shock is now a permanent $+0.65\%$ real-GDP boom with real
> exports $+6.4\%$, where the pre-fix model showed a spurious $-3.5\%$ recession); (ii) the Taylor
> unemployment leg is rescaled to its intended per-pp strength ($\beta_u=64.4$ fraction-class
> $=0.644$ %/q per pp, with the belief rule impact-matched at $\beta_u^{belief}=2.73$ — larger belief
> responses destabilise the backward companion); (iii) the external block ($tb$, NIIP) is on one
> pp-of-GDP class; (iv) the DSR/deposit cash-flow legs moved into the LIVE consumption PAC; (v) the
> consumption PAC is growth-neutral (the $+22\%$ permanent overshoot under permanent supply shifts is
> removed); (vi) $\kappa_w$ returned to the estimation-anchored $34.32$ and $\alpha_{s,\pi}$ was
> re-damped to $0.01$ under the corrected pass-through; (vii) the five core PAC/trade speeds are
> re-transcribed to the current reproducible data chain (`data/check_estimation_vintage.m` verifies
> all nine tracked coefficients EXACT, with the historical vintage pinned for provenance). Post-fix
> production monetary IRF (100bp): output gap trough $\approx-0.33\%$, year-ended CPI trough
> $\approx-0.11$ pp; HYBRID $-0.40\%$; full-MCE $-0.39\%$ with a now-live inflation response
> ($-0.034$ %/q peak, previously $\approx 0$). All three regime gates pass.
