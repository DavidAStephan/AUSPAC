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
**$-0.627\%$ @Q6**. The forward-financial HYBRID (REGIME=2) regime is comparable on FX (trough
**$-0.587\%$**, re-disciplined by the normalised $pv^{uip}$), a milder ordering than the *gap* trough
where the forward jumpers *amplify* the real response (VAR $-0.339\%$ < HYBRID $-0.387\%$); here the FX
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
capacity–export cycle: real GDP $\ln Q$ climbs to **$+0.595\%$ @Q40** and the aggregate output gap
$\hat y^{au}$ turns positive (**$+0.234\%$ @Q38**), after a small early dip while demand lags the
supply build-out — the *non-mining* gap $\hat y^{nm}$, which bears the appreciation and the
crowding-out, dips **$-0.133\%$ @Q6**. The ToT$\to$property-income$\to$consumption channel is present
but small (real property-income gap **$+0.359\%$ @Q36**). These peaks are read from the REGIME=0
supplementary re-pin at the 10% impulse; the aggregate response is on the high side of external
AU-DSGE comparators ($\sim 1.4\%$ FX), disclosed as a deliberate commodity-exporter feature downstream
of strong commodity$\to$inflation$\to$RBA pass-through.

**Foreign demand.** A 1pp foreign-demand shock ($\varepsilon^{q,US}$; shock size $0.01 = 0.90$
residual s.d.) is mildly expansionary and **depreciates** the AUD: in the VAR (REGIME=0, production)
regime $s^{gap}$ peaks at **$-0.512\%$ @Q17** and the output gap $\hat y^{au}$ at **$+0.036\%$ @Q4**
(real GDP $\ln Q$ $+0.076\%$ @Q40 [GT?] — the gate reports the output gap, not $\ln Q$, for the
non-monetary battery). The depreciation reflects the world-demand quantity channel working through net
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
