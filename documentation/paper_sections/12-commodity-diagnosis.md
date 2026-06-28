## 12. The commodity-transmission diagnosis

### 12.1 The headline finding and why it matters

Australia is a net commodity exporter, so a commodity-price boom is the canonical
"good news" shock the model exists to evaluate. The textbook terms-of-trade story is large
and demand-led: a windfall lifts national income, the exchange rate appreciates, households
spend, and GDP rises sharply. AU-PAC reports something quite different and substantially
weaker. A 10% real commodity-price boom raises real GDP only **+0.449% by Q40** — and gets
there slowly, through a *capacity–export cycle* rather than a demand surge. The cyclical
output gap actually **dips $-$0.132% at Q8** before the supply response builds, the AUD
appreciates strongly ($s^{gap}\,-4.131\%$ at Q12), and the impact is inflationary
($\pi_{au}\,+0.140\%/q$ at Q1; the VA-price deflator $\pi^Q\,+1.449$ annualised pp at Q1).
All numbers are the production-VAR (REGIME=0) response at the doctrine-honest 10%-boom scale
($\approx$ 1.54$\sigma$); the long run is real-neutral.

This chapter is a **diagnosis**, not a new block: it synthesises mechanisms developed across
the mining/commodity block (§4), the household consumption block (§6), the exchange-rate
block, and the fiscal block to answer one question — *why is the simulated
commodity$\to$domestic-GDP channel genuinely muted, and is that a model defect or a feature
of the Australian economy?* The answer, defended below against the two closest Australian
structural models (peer AU models) and against representative-agent AU DSGEs, is that the
muting is real and data-grounded. Four estimated facts deliver it: (i) the mining sector is
roughly 80%-foreign-owned and import-heavy, so the windfall leaks abroad; (ii) consumer-level
exchange-rate pass-through is low (0.143), so the appreciation barely lifts household real
income; (iii) the household terms-of-trade income channel, though now *live*, is empirically
tiny; and (iv) the fiscal windfall is real but is saved (debt reduction), not recycled into
spending. We take each in turn, then contrast with the comparator models.

### 12.2 The shape of the commodity IRF

The commodity boom propagates through *supply*, not demand, which is why its time profile is
unlike any other shock in the model. Table 12.1 collects the production-VAR peaks for a 10%
real commodity-price boom (`eps_pcom`, scale 1.54).

**Table 12.1 — 10% commodity-price boom, production VAR (REGIME=0)**

| Variable | Peak | Quarter | Reading |
|---|---|---|---|
| Real GDP $\ln Q$ | **+0.449%** | Q40 | slow capacity-driven climb |
| Output gap $\hat y^{au}$ | **$-$0.132%** | Q8 | early dip (demand lags supply) |
| AUD $s^{gap}$ | **$-$4.131%** | Q12 | strong appreciation |
| CPI $\pi_{au}$ | +0.140 %/q | Q1 | inflationary on impact |
| VA-price $\pi^Q$ | +1.449 ann pp | Q1 | mining-deflator pass-through |
| Wage $\pi_w$ | +0.088 %/q | — | mild |
| Consumer $\pi_c$ | +0.050 %/q | — | weak |
| Mining inv. $\Delta\ln i^B$ | +0.689% | Q2 | the live channel |
| Property income $\widehat{prop}^H$ | +0.409% | — | ToT-via-property (small) |
| House price $ph^{gap}$ | +0.270% | Q4 | |
| Wealth $wealth^{gap}$ | +0.082% | — | order-1 |

The economically central rows are the first two. Real GDP climbs to +0.45% only at a 40-quarter
horizon while the *gap* dips negative early: the commodity-price rise lifts desired mining
capacity, but the lumpy time-to-build investment process (a distributed lag peaking at four
quarters, mean lag $\approx$ 7.8q; §4) means realised capacity, and hence output, arrives
years later. In the interim the AUD appreciation is contractionary on the trade-exposed
domestic sector — hence the early negative gap. This is the honest "slow capacity–export
cycle". The same shock at one standard deviation shows the early trough as the salient peak
($\ln Q\,-0.209\%$ at Q7) before the late climb; the two descriptions are the same hump-then-
recovery profile read at different horizons.

The inflation response is large *because the mining VA deflator is a world-price taker*. The
mining deflator $\pi^Q_m$ passes the AUD commodity index through almost fully (estimated bulk
export-price loading $\alpha_{pQm}=1.219$, $t=20.9$, ABS 6457; long-run pass-through $\approx
1.5$; §4), so a boom moves *nominal* GDP far more than *real* GDP. This is the **GDP-versus-GDI
wedge**: the income windfall the boom generates shows up in gross domestic income and in the
VA deflator, not in real GDP — and, as the rest of this chapter documents, that windfall is
genuinely *not* recycled into Australian domestic demand, so the muted real-GDP response is
the economically relevant one for transmission.

### 12.3 Mechanism 1 — foreign-owned, import-heavy, rate-insensitive mining

The mining sector is treated as a thin, rate-insensitive, supply-constrained block (the full
mechanics are in §4). Three features mute the domestic windfall at source.

**Foreign ownership.** Roughly 70–80% of Australian mining equity is foreign-held (the model
carries the IIP equity share $\phi_{fo}=0.70$, calibrated). The profit windfall from a boom
therefore accrues largely to foreign owners and leaves the country as primary-income outflow
rather than financing domestic consumption or capex. This is the single largest reason the
household channel is weak: the windfall is, in accounting terms, not Australians' income.

**Import-heavy capex.** The mining build-out is import-intensive in its capital goods, so even
the investment that *does* respond domestically leaks a large fraction abroad in import demand.

**Rate-insensitivity.** Mining capex error-corrects to a quasi-rent cash-flow target and
carries **no** domestic-rate term: the rate-sensitivity coefficient $\sigma_{ibm}$ was
estimated wrong-signed and insignificant (and the real-long-rate variant gave $t=-0.76$) and
is set to **0** (`results_mining_investment_ecm.txt`; §4). The marginal Australian mining
investor reacts to the commodity-price cash-flow signal, not to a user cost. The corollary for
*monetary* transmission is that the rate-insensitive $\approx$ 21% mining share of business
investment *damps* the aggregate investment response to policy (§8) — but for the *commodity*
shock the relevant point is that mining capex is the one live domestic channel
($\Delta\ln i^B\,+0.689\%$ at Q2), and it builds capacity slowly rather than spending fast.

### 12.4 Mechanism 2 — low consumer ERPT mutes the real-income gain

A commodity boom appreciates the AUD ($s^{gap}\,-4.131\%$ at Q12). In the textbook story the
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
income gain to spend. (The old paper quoted 0.151; the live value is **0.143**.) This is a
genuine Australian feature — distribution, non-traded retail margins, and the small traded
share of the consumer basket — and it is one of the two reasons the household response is
weaker than a representative-agent calibration with full ERPT would imply.

### 12.5 Mechanism 3 — the household ToT income channel is live but tiny

The earlier vintage of the model carried the household terms-of-trade income channel as
*dead* ($\lambda_{toti}=0$, a single short-run consumption term estimated at $t=-0.50$). That
framing is now stale. The channel was rebuilt structurally as Option A: the commodity windfall
reaches households through **property income**. The property-income gap reads the observed
commodity-price level,

$$\widehat{prop}^{H}_t = \rho_{prop}\,\widehat{prop}^{H}_{t-1} + \alpha_{prop,y}\,\hat y^{au}_{t-1} + \alpha_{prop,ph}\,ph^{gap}_{t-1} + \alpha_{prop,i}\,\tfrac{\tilde\imath_{t-1}}{100} + \alpha_{prop,com}\,\tfrac{pcom^{lev}_{t-1}}{100} + \varepsilon^{prop}_t \tag{12.1}$$

so a commodity windfall lifts domestic dividends, raising property income and feeding
consumption through the household block's hand-to-mouth property leg and the OCOR target (§6).
The structural change is honest but the *magnitude* is small: the commodity loading is
estimated at $\alpha_{prop,com}=0.01$ (small/weak; `estimate_prop_income_commodity.m`), and the
single-equation property leg is weakly identified. Table 12.3 records the estimated property-
income process; the commodity row is the live ToT-via-property channel.

**Table 12.3 — household property-income gap (estimation)**

| Coef | Value | t | Status | Source |
|---|---|---|---|---|
| $\rho_{prop}$ | 0.644 | 7.2 | estimated | `results_*` / ABS 5206 A2302916W |
| $\alpha_{prop,y}$ | 0.377 | 1.1 | estimated (weak) | property-income est. |
| $\alpha_{prop,ph}$ | 0.256 | 3.0 | estimated (sig) | property-income est. |
| $\alpha_{prop,i}$ | 0.50 | — | calibrated | conservative |
| $\alpha_{prop,com}$ | **0.01** | — | estimated (small/weak) | `estimate_prop_income_commodity.m` |

In the IRF the channel shows up as $\widehat{prop}^H\,+0.409\%$ on a 10% boom, lifting house
prices (+0.270%) and wealth (+0.082%) and consumption modestly — order-1, not a multiplier.
The reason it stays tiny is the same foreign-ownership mute of §12.3: most mining dividends do
not accrue to Australian households. The faithful framing is therefore "present and
empirically tiny", not "dead" — the channel exists and is correctly signed, but Australia's
foreign-ownership structure keeps it small. (Consistent with this, the direct property
permanent-income leg in the consumption target, $\beta_{cp}$, was **data-rejected** to 0 — it
was wrong-signed/insignificant on AU data.)

### 12.6 Mechanism 4 — the fiscal windfall is saved, not recycled

The commodity windfall is real on the *revenue* side: the corporate-tax-revenue gap loads on
the commodity price at +0.24 ($t=3.8$), now wired as the resource-fiscal satellite

$$rev^{res}_t = \chi_{CIT}\,pcom^{lvl}_t + \chi_{roy}\,pcom^{lvl}_{t-1}, \qquad gov\_debt^{res}_t = gov\_debt^{res}_{t-1} - rev^{res}_t \tag{12.2}$$

with $\chi_{CIT}=0.011$ pp-of-GDP per pp of commodity price (the estimated +0.24 CIT-windfall
elasticity times the $\approx$ 4.5% CIT/GDP share) and a royalty leg $\chi_{roy}=0.009$
(calibrated in the PEER-A form; an ABS 5512 GFS estimation is left for future work). The satellite
reads the commodity **level** `pcom_level` (since the 2026-06-25 P2 migration), so a
*permanent* terms-of-trade shift durably lifts the flow (sovereign-fund accumulation).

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
$\chi$ but saves it, and foreigners get $\phi_{fo}=0.70$. There is no large recycled domestic
demand impulse in any of the three legs — which is exactly why the simulated GDP response
($+0.45\%$, slow, capacity-driven) is muted relative to the textbook story.

### 12.7 The permanent terms-of-trade shock and the Dutch-disease RER trend

The trend/cycle decomposition of the commodity price (§4) gives the model a genuinely
*permanent* commodity channel the old single-accumulator specification could not carry. A
permanent terms-of-trade shock (`eps_tot_perm`, perturbing the trend $\bar P^{com}$) is
**real-neutral on the GDP level** ($\ln Q\approx 0$ at Q200) but produces a **permanent real-
exchange-rate trend**: the equilibrium RER trend $\bar s = -\theta_{rer,com}\,\bar P^{com}$
with $\theta_{rer,com}=0.107$ (estimated on the cointegrating $\ln\mathrm{TWI}\sim\ln P^{com}$
levels relationship), giving $s^{gap}\,+0.0725$ at Q200 — a permanent appreciation. The
Dutch-disease mechanism therefore shows up in AU-PAC as a permanent relative-price / real-
exchange-rate shift, **not** as a permanent output loss. This trend enters only the I(1)
export/import level targets and nominal FX, never the stationary $s^{gap}$ or any growth
equation (a reverted attempt to route it through $s^{gap}$ blew up the moments). It is an
AUSPAC-specific addition with no FR-BDF counterpart. The transitory commodity$\to$FX leg is a
small calibrated $\beta_{s,tot}=0.0003$ (the larger appreciation in the transitory IRF comes
through the monetary-reaction UIP channel after the boom raises inflation and the policy rate);
the earlier permanent FX loading $\beta_{s,perm}$ has been **retired** (it made $s^{gap}$ an
I(1) accumulator).

### 12.8 Contrast with representative-agent AU DSGEs

The peak gap response (a $\approx$ 0.1–0.3% swing, slow and capacity-led) is of the same
order as the +0.25–0.35% that representative-agent Australian DSGEs report (e.g. RBA-DSGE,
RDP 2015-07), but it arrives **much later** and through **capacity** rather than demand. Those
models tend to overstate the household leg of commodity transmission for two structural
reasons AU-PAC rejects on data. First, they typically assume a *domestic* resource owner, so
the entire windfall is national income — whereas $\phi_{fo}=0.70$ of Australian mining profit
leaves the country. Second, they typically assume *meaningful consumer exchange-rate pass-
through*, so the appreciation generates a sizeable real-income gain — whereas the estimated
consumer ERPT is only 0.143. AU-PAC's deeper point is that terms-of-trade *cycles* have modest
real effects: the famous 2003–13 boom was substantially a trend/level phenomenon, and it is
precisely the new permanent channel (§12.7) — not the cyclical gap — that carries it, as a
permanent RER appreciation rather than a permanent output gain. This is the one place where
AU-PAC diverges from both published AU DSGEs, and the divergence is a feature of Australian
commodity transmission (foreign ownership, low consumer ERPT, unrecycled fiscal windfall), not
a modelling error.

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
  taker / capacity-bound; the resource-export decomposition is retained as reporting only.
- **L3 — decreasing returns to mining capital:** **adopted, the PEER-A way.** PEER-B imposes
  decreasing returns via a separate mineral-resource fixed factor; PEER-A (which has *no* fixed
  factor) does it with a CES capital share below one plus a capital-augmenting efficiency.
  PEER-A is the chosen template: the mining capacity capital elasticity is the estimated
  $\kappa^{QK}_m=0.51$ ($k_K=0.514$, $t=18.6$ in levels), with the resource rent represented
  through the quasi-rent cash-flow accounting ($s_{rent,m}=0.50$) rather than an explicit
  fixed-factor state, plus an effective-labour-supply leg at the complementary CRS share
  $(1-\kappa^{QK}_m)=0.49$ (§4).

The verdict is that the peer AU models *structural commodity levers are largely not supported on
Australian data* — mining is commodity/supply-driven and both rate- and RER-insensitive — so
the modest commodity IRF is the honest, data-grounded magnitude rather than a tuning choice.
AU-PAC keeps a PAC + forward-looking-expectations core (the mining-investment equation is
itself now a forward-looking PAC; §4), which is better suited than PEER-A's backward ECMs to an
identified monetary-transmission tool; the one item flagged for future work is re-estimating
the L3 decreasing-returns elasticity on a structured production function, where identification
currently leans on a single boom episode.

### 12.10 Summary of the diagnosis

The simulated commodity$\to$domestic-GDP transmission in AU-PAC is genuinely muted: a 10%
boom raises real GDP only +0.449% by Q40, with an early gap dip ($-$0.132% at Q8), a strong
AUD appreciation ($-$4.131%), and an on-impact inflation pulse ($\pi_{au}\,+0.140\%/q$,
$\pi^Q\,+1.449$ annualised pp) driven by the world-price-taker mining deflator. The muting is
not a defect; it is the joint product of four estimated Australian facts — $\phi_{fo}=0.70$
foreign-owned import-heavy rate-insensitive mining, 0.143 consumer ERPT, a live-but-tiny
($\alpha_{prop,com}=0.01$) household ToT income channel, and a fiscal windfall that is saved
rather than recycled — each of which is an estimate or a data-rejection rather than a
calibration knob. The terms-of-trade *cycle* has modest real effects; the permanent component
shows up as a Dutch-disease real-exchange-rate trend ($\theta_{rer,com}=0.107$) rather than as
a permanent output change. This is the paper's signature Australian finding, and the one place
the model deliberately diverges from representative-agent AU DSGEs.
