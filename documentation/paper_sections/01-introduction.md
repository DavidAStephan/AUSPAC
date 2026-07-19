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
