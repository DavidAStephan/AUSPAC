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
