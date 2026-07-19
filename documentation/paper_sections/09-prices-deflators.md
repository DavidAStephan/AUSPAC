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
