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
