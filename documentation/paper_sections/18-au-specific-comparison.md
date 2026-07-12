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
