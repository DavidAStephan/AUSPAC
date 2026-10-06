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

A full-model evaluation (2026-07-12; `research/audits_reviews/AUSPAC_MODEL_EVALUATION_2026-07-12.md`) found that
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
