## 18. Australia-specific features and model comparison

The preceding chapters specified each behavioural block on its own terms. This chapter does two
consolidating jobs. First (§18.1–18.6) it collects, in one place, the six departures from the
FR-BDF template that reflect genuine features of the Australian economy rather than estimation
convenience: the muted commodity-to-domestic-demand transmission; the *downstream-of-the-border*
exchange-rate-pass-through (ERPT) asymmetry; variable-rate mortgage transmission; the
commodity-currency and permanent Dutch-disease real-exchange-rate (RER) trend; the endogenous RBA
policy rule; and the United States as a single foreign bloc. The first four are substantive
market-structure innovations; the last two are open-economy closures. Second (§18.7) it benchmarks
AU-PAC against the template lineage — FR-BDF (Lemoine et al. 2019), its update wp1044 (Dubois et
al. 2026), ECB-MC (Angelini et al. 2025) and ECB-BASE/ECB-(RE)BASE (Adjemian et al. 2024) — and
against the Australian model suite — RBA-DSGE (RDP 2015-07), MARTIN, and PEER-A — recording
where AU-PAC agrees on signs and magnitudes and where it deliberately diverges. The block-level
equations, estimation tables and IRFs live in the chapters cross-referenced below; this chapter
states the *implications* and the *comparison*, and is necessarily terse on derivations.

All headline numbers are production-VAR (REGIME=0), the documented ECB-BASE default; the HYBRID and
full-MCE regimes are noted where the comparison turns on them. Shock sizes are stated with every IRF
number per the units doctrine (a 100bp policy/term-premium shock is $0.25/\sigma$; non-monetary
shocks are at policy size).

### 18.1 The muted commodity transmission

Australia is a net commodity exporter, so the terms of trade are, in textbook accounts, the
dominant driver of the cycle. AU-PAC reproduces the *direction* of that story but finds the
transmission to *domestic demand* genuinely weak — a substantive result, not a residual error. A
10% real commodity-price boom (`eps_pcom`, scale 1.54) raises real GDP only **+0.449% by Q40**, on
a slow capacity-driven climb, while the output gap actually *dips* early ($\hat y^{au}$ **−0.132%
@Q8**) because demand lags the supply build; it is inflationary on impact ($\pi_{au}$ +0.140 %/q @Q1,
$\pi^Q$ +1.449 ann.pp) and appreciates the AUD strongly ($s^{gap}$ **−4.131% @Q12**). Mining capex
jumps ($\Delta\ln i^B$ +0.689) but the household arc is faint (property-income gap +0.409,
$\ln C$ via wealth small). The full diagnosis is in §"Why the commodity channel is muted"; three
estimated facts carry it:

1. **The mining supply chain is thin, rate-insensitive and ~80% foreign-owned.** Mining investment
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
3. **The fiscal windfall is not recycled procyclically.** The corporate-tax-revenue gap loads on
   the commodity gap (significant, $\chi\approx0.24$, $t=3.8$), but discretionary government
   spending does not ($t=-1.1$, wrong-signed) — so the boom is saved through the public balance
   rather than spent.

The asymmetry worth flagging is that a boom is *simultaneously* inflationary (via the food and
energy CPI sub-indices, §18.2) and expansionary (via mining capacity), but barely touches household
real income — the offsetting AUD appreciation does not reach the consumer because consumer-level
ERPT is low (§18.2). The result is robust to the 2026 trend/cycle refactor of the commodity block:
the observed price level now error-corrects to a permanent trend ($pcom^{bar}$, driven by the
permanent terms-of-trade shock `eps_tot_perm`) at the slow speed $\lambda_{pcom}=0.10$, and mining
investment is a *forward-looking* PAC (a frozen belief-VAR in production/HYBRID, the analytic
discounted-future-growth form in full-MCE), but the household muting survives intact.

### 18.2 ERPT asymmetry: fast at the border, low at the consumer

The single best-known Australian price fact — low pass-through of the exchange rate to consumer
prices — is, in AU-PAC, located *downstream of the dock* rather than at it. Each demand deflator is
a two-step Engle–Granger error-correction equation toward an FX-bearing cointegrating *price level*,
the FR-BDF/wp1044 architecture mapped onto AU-PAC's pure gap manifold by carrying the nominal FX and
foreign-price *levels* as off-manifold backward random walks (the prices chapter). A permanent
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
borderline for all four AU-estimated ECMs ($-1.84$ to $-2.77$ against the conventional $-3.4$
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
| VA price ↔ real RER | — | $\theta_{rer}=0.0067$ ($t\approx5.0$) | 1970Q2–2025Q4, $T=223$ | estimated speed |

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
debt-service ratio, housing investment and house prices: in the headline tightening it pulls house
prices down ($ph^{gap}$ −1.224% @Q7), the leverage and turnover gaps down ($d2y^{gap}$ −0.179% @Q9,
$to^{gap}$ −0.692% @Q7), net-equity wealth down ($wealth^{gap}$ −0.859% @Q18) and housing investment
down ($\Delta\ln i^H$ −0.233% @Q4). This variable-rate cash-flow channel is the most distinctively
Australian feature of the transmission mechanism and is shared in emphasis only with MARTIN
among the comparators (§18.7).

### 18.4 The commodity-currency channel and the permanent Dutch-disease RER trend

The real exchange rate, previously a pure UIP relation, carries two resource-exporter additions (FX
chapter). A *transitory* commodity-currency leg enters the stationary gap,
$s^{gap}_t \mathrel{-}= \beta_{s,tot}\,pcom^{gap}_t$, so that a boom appreciates the AUD; the loading
is calibrated small ($\beta_{s,tot}=0.0003$) once the UIP channel is restored ($\alpha_{s,uip}=
0.0185$, Fix-C), to avoid double-counting the monetary-reaction appreciation. The cointegrating-levels
elasticity behind it ($+0.107$, $t=6.7$, $N=175$) is large and significant; the small live loading
is the deliberate de-double-counting choice.

The substantive 2026 addition is a *permanent* **Dutch-disease RER trend**,

$$\bar s_t = -\theta_{rer,com}\,\overline{pcom}_t, \qquad \theta_{rer,com}=0.107, \tag{18.2}$$

estimated from the cointegrating relation between the log trade-weighted index and the log
commodity-price level. A permanent commodity-price rise drives a permanent real *appreciation*
($\bar s<0$ in the model's depreciation-up sign convention). The key Blanchard–Kahn-safety choice is
that this trend enters *only* the I(1) export/import level targets and nominal FX `e_level` — never
the stationary $s^{gap}$ or any growth equation (the reverted attempt to route it through $s^{gap}$
blew up the moments). A permanent terms-of-trade shock (`eps_tot_perm` +1σ) is thus real-neutral on
the GDP *level* ($\ln Q\approx0$ @Q200) but leaves a permanent RER shift ($s^{gap}$ +0.0725 @Q200,
permanent appreciation): the Dutch disease shows as a permanent *relative-price* movement, not a
permanent output loss. This is the resource-exporter content closest in spirit to the Chen–Rogoff /
RBA terms-of-trade–RER literature and to PEER-A's input-output competitiveness, but AU-PAC routes the
*permanent* trend through the level targets only, which neither FR-BDF (a closed-ish euro-area design)
nor ECB-MC carries.

### 18.5 Endogenous monetary policy

AU-PAC's short rate is set endogenously by an RBA Taylor rule, closing the stabilisation loop
demand shock → activity gap → rule → cash rate → demand. The rule responds — following MARTIN
and the RBA's dual-mandate framing — to the **unemployment gap, not the output gap** (the B1 swap):

$$i^{gap}_t = \lambda_i\,i^{gap}_{t-1} + (1-\lambda_i)\bigl(\alpha_i\,\tilde\pi^{au}_{t-1} - \beta_u\,u^{gap}_{t-1}\bigr) + \varepsilon^i_t, \tag{18.3}$$

with heavy smoothing $\lambda_i=0.9576$, inflation weight $\alpha_i=0.3001$, and unemployment-gap
weight $\beta_u=64.4$ (the Okun-equivalent of the legacy output loading, units-corrected 2026-07-03; $\beta_i=0.0837$ is now a
retained-but-unused legacy parameter). The realised rate is $i^{au}=i^{gap}+\bar\iota$. A 100bp
tightening (`eps_i`, scale $\approx2.26$) lowers the output gap to **−0.371% @Q7** and real GDP to
**−0.394% @Q8**, appreciates the AUD ($s^{gap}$ **−0.995% @Q5**), and moves CPI only −0.047 %/q and
the wage −0.147 %/q (the comparatively flat AU CPI-direct Phillips, now correctly attributed to the
*direct* slack channel rather than to an artifact of the wage-Phillips slope; the wage channel is
empirically anchored, $\kappa_w=34.32$ on the present value). Long-run monetary neutrality holds: all
cyclical and inflation variables revert to $\approx0$ by Q200, real levels more slowly thereafter,
with no permanent hysteresis ($\lambda_{hyst}=0$).

Two regime-dependent features are themselves results. First, the term structure carries the Fix-C
repair: the *belief* rate feeding the long-rate present value is a monotone AR(1) at $a_{1,i}=0.85$
(the legacy $\lambda_{i,belief}=0.1$ "detune" is retired) with a normalised forward-UIP weight,
which partially repairs a near-dead long rate ($i_{10y}$ moves −0.037 in the headline tightening,
up from $\approx0$). The dual persistence — live rule 0.9576 versus belief 0.85 — is load-bearing and
disclosed: it is a deliberate departure from the FR-BDF belief–live-consistency convention, made to
keep the $i^{gap}\to pv_{i,uip}\to s^{gap}\to$ trade $\to\hat y\to$ Taylor resonance bounded. Second,
the regime ordering of the gap trough is monotone in forward-lookingness: VAR −0.371% < MCE −0.379% <
HYBRID −0.415% — the forward *financial* jumpers amplify transmission, and full MCE's additional
real-side smoothing only partly offsets that. The production model stays VAR.

### 18.6 The United States as foreign bloc

AU-PAC is a small open economy with a deliberately **minimal single foreign bloc: the United
States** (foreign/RoW chapter). Four exogenous processes supply the rest-of-world drivers — the US
output gap $\hat y^{us}$ (AR(1), $\lambda_{q,us}=0.806$, the global-demand proxy), US inflation
($\lambda_{\pi,us}=0.653$ gap plus a slow anchor), the US policy and neutral rate (a stylised
two-parameter Taylor rule, $\alpha^{us}_i=\beta^{us}_i=0.5$, plus a persistent anchor), and an I(1)
world-demand trend $\ln wdr$ growing at the BGP rate $g_{world}=g_y=0.75$ %/q. The bloc plugs into
the domestic model through five clean seams: the AU−US rate differential and PPP leg into $s^{gap}$;
world-demand cointegration into exports; world-demand rationing into mining ($\psi_{qm,wd}=0.1987$ on
$\hat y^{us}_{t-1}$, $t=2.21$); international-education demand into non-market; and the activity proxy
into commodity prices. The bloc is **monetary-policy-exogenous**, so the domestic monetary IRF is
bit-identical with or without it.

The AU-specific twist is that the *price* world-demand signal is carried by **China, not the US**:
in the commodity-price law the China industrial-production gap is the significant driver
($b^{cn}_{pcom}=1.0014$, $t=3.2$) while the US activity leg is insignificant ($b^{us}_{pcom}=0.29$,
$t=0.86$, kept verbatim). A 1pp foreign-demand shock (`eps_q_us`, scale 0.90) is mildly expansionary
($\ln Q$ +0.059% @Q40, $\hat y^{au}$ +0.043% @Q4) and *depreciates* the AUD ($s^{gap}$ −0.528% @Q19)
— US demand lifts US rates, widening the differential against Australia. The US stands in for "world"
because AU has no direct observables for the wp1044 euro-area-foreign components and the
AU-relevant world-demand signal is China-borne; there are no competitor-price indices and no
bilateral trade flows, unlike ECB-MC's trade-weighted multi-partner external block.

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
($(1-\beta_{uip})$ prefactor). AU-PAC *diverges* in five disclosed ways: (i) a pure gap/deviation
representation with off-manifold random-walk price levels (FR-BDF cointegrates in levels); (ii) the
*additive* gap form of the consumption target rather than ECB-MC's income-minus-wealth degree-1
normalisation (every AU term is already a detrended SS-zero gap, so the subtraction would flip the
wealth sign); (iii) the belief rate detuned from the live rule (§18.5); (iv) imposed long-run
deflator weights where AU EG-ADF statistics are borderline (§18.2); and (v) the resource-exporter
additions (mining ratchet, commodity-currency, Dutch-disease RER trend, China world-demand) that
have no single-sector euro-area counterpart. The headline transmission — a 100bp tightening trough
of $\hat y^{au}$ −0.371% / $\ln Q$ −0.394% — sits in the central-to-lower part of the family range,
deliberately dimensionally honest.

**The Australian model suite.** Table 18.3 records the qualitative comparison. AU-PAC agrees on
*signs* with all four AU peers across monetary, foreign-demand and cost-push shocks, and on the
commodity *muting* with the RBA-DSGE finding (a roughly half-size GDP response, a flat Phillips, and
inert mining). Three structural levers drawn from peer AU models were tested on Australian data as
hypotheses rather than imposed: rate-sensitive mining investment (the PEER-B Tobin's-q lever) was
**rejected** (mining capex is rate-insensitive, long-rate $t=-0.76$); a separate resource-export RER
elasticity was **not warranted** (Australian resource volumes are price-taking and capacity-bound);
and decreasing returns to mining capital were implemented **the PEER-A way** — no explicit fixed
factor, a CES capital share below one ($\kappa_{qk,m}=0.51$, $k_K=0.514$, $t=18.6$) plus the
labour-supply/efficiency leg and a 4–16q time-to-build (mean lag 7.8q) cross-checked against the
PEER-A 6–7q anchor. The one place AU-PAC adopts PEER-A's faster machinery is the Tobin's-Q
capital-stock accelerator in non-mining investment ($\lambda_{kacc}=0.05$), calibrated small.

**Table 18.3 — AU-PAC versus the Australian model suite**

| Feature | RBA-DSGE (RDP 2015-07) | MARTIN | PEER-B | PEER-A | AU-PAC |
|---|---|---|---|---|---|
| Expectations | rational (DSGE) | adaptive/backward | model-consistent | adaptive ($\approx$AU-PAC VAR) | VAR prod / HYBRID / full-MCE |
| Taylor-rule activity arg | output gap | unemployment gap | output gap | U−NAIRU wage Phillips | **unemployment gap** ($\beta_u=64.4$) |
| Monetary GDP sign/size | − , ~½ GDP | − | − | − | − , $\ln Q$ −0.394% @Q8 |
| Phillips slope (CPI-direct) | flat | flat | — | cost-plus | flat (wage channel carries slack, $\kappa_w=34.32$) |
| Mining inv. rate-sensitivity | inert | — | Tobin's-q (rate-sensitive) | rate-insensitive | **rejected** ($\sigma_{ibm}=0$) |
| Mining decreasing returns | — | — | fixed factor | CES cap-share <1 | **PEER-A way** ($\kappa_{qk,m}=0.51$) |
| Variable-rate mortgage channel | — | emphasised | — | emphasised | **$\omega_{LH}=0.88$ cash-anchored** |
| Commodity→domestic demand | weak/muted | — | ToT-driven | I-O competitiveness | **muted** (+0.449% GDP @Q40) |
| Dutch-disease RER trend | — | — | — | I-O RER level | **permanent $\bar s=-0.107\,\overline{pcom}$** |
| Foreign bloc | — | — | EA/world | trade-weighted | single US bloc; China prices |

Two comparisons deserve emphasis. First, the **commodity transmission** signs agree with RBA-DSGE
(RDP 2015-07): both find monetary signs correct at about half the GDP response, a flatter Phillips
curve than the textbook, and largely inert mining — and AU-PAC adds the explicit household-channel
diagnosis (foreign ownership, low consumer ERPT, unrecycled fiscal windfall) that explains *why*.
Second, the **variable-rate mortgage** cash-flow channel is the AU feature AU-PAC shares in emphasis
with MARTIN but renders more granularly — the endogenous debt-service ratio, leverage,
turnover and net-equity wealth complex (housing chapter) is best-in-class among the comparators; no
reference model carries mortgage turnover or mortgage-equity-withdrawal, and only PEER-A separates a
single housing-wealth aggregate.

**Limitations and honesty.** The household commodity channel is faithfully *small*, not zero, but the
loading ($\alpha_{prop,com}=0.01$) rests on a weak/insignificant ABS estimate — the AU
foreign-ownership mute is real but the precise magnitude is poorly identified. The commodity-currency
loading $\beta_{s,tot}$ is held at a calibrated working value rather than pinned to its (large,
significant) data point, to avoid double-counting the UIP appreciation. The deflator long-run weights
are imposed under borderline cointegration. The belief–live rate detune buys bounded resonance at the
cost of a still-partial term-structure repair ($i_{10y}$ response repaired but not fully). And the
European reference-model gap audit (the W1–W9 work packages) covered FR-BDF/ECB-MC/ECB-BASE but did
not systematically cover the AU peers MARTIN/peer AU models, so the comparison in Table 18.3 is on signs
and structure, not on a like-for-like estimated-IRF benchmark. These are disclosed deliberately: the
model's credibility rests on naming what is imposed, what is calibrated, and what the data weakly
identifies.
