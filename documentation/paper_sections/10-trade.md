## 10. External trade and the balance of payments

This chapter carries the open-economy real flows: export volume, import volume (split into
energy and non-energy sub-components), and the net-foreign-asset position. It is a proper
FR-BDF-style error-correction system. Each volume has an I(1) cointegrating **level target**
and a deviation-form short-run equation that error-corrects toward it; the targets are driven
by an income/demand trend and by the real exchange rate. The real exchange rate that enters
the targets is the sum of a **permanent Dutch-disease RER trend** $\bar s_t$ — driven by the
commodity-price trend $\overline{pcom}_t$ — and the **stationary RER gap** $s^{gap}_t$, where
the model sign convention is that a rise in $s$ is a **depreciation** of the AUD. (The RER
trend and gap are themselves objects of the exchange-rate block; see §12 "The exchange rate
and UIP".)

Three jobs frame the block. First, **exports** keep the FR-BDF foreign-demand/RER ECM on
total volume, then decompose by construction into a resource (mining) stream and a non-resource
stream — a reporting split, because mining value added reaches GDP through the supply block
(§4 "Mining and the commodity sector"), not as an independent export demand impulse. Second,
**imports** are the import-weighted absorption of domestic demand, carrying the mining-capex
import nexus that strips mining investment out of the generic investment leg and re-injects it
at its own higher import content. Third, the **external position** ($nfa\_gdp$, $tb\_gap$,
$ca\_gap$) is a stationary accounting satellite: its NFA-to-consumption leg is switched off
($\kappa_{nfa}=0$), but — unlike earlier drafts — it is **not** fully inert, because the RER
gap reads a small FEER stabiliser off the NIIP deviation ($\alpha_{s,nfa}=0.002$; §12). The
whole satellite is constructed to mean-revert and stays Blanchard–Kahn safe in all three
regimes.

The block adopts the FR-BDF export/import income-and-RER ECM and the energy/non-energy import
split of Lemoine et al. (2019) and the Dubois et al. (2026) update wholesale. Where it departs
from the references — unit long-run income elasticities, a commodity-price-driven RER trend,
the resource/non-resource split, the agriculture export slice and the mining-capex nexus —
those departures are documented below and disclosed as imposed-theory, calibrated, or
AU-specific.

### 10.1 Exports — aggregate ECM and the resource/non-resource split

**Long-run target.** Total exports cointegrate to a weighted I(1) target: the non-resource
share to the world-demand trend $\ln WDR_t$ at unit elasticity, the resource share to mining
nominal capacity $\ln Q\!N^m_t$, a rural share to agriculture value added $\ln Q^{ag}_t$, with
the real exchange rate (trend plus gap) entering:

$$\ln X^{eq}_t = (1-w^{res}_x-w^{ag}_x)\,\beta_x\,\ln WDR_t \;+\; w^{res}_x\,\ln Q\!N^m_t \;+\; w^{ag}_x\,\ln Q^{ag}_t \;+\; \gamma_x\Big(\tfrac{\bar s_t}{100} + s^{gap}_t\Big),
\qquad x\_gap_t = \ln X^{eq}_t - \ln X^{lvl}_t. \tag{10.1}$$

Three features distinguish (10.1) from the single-sector antecedent. The income anchor is now
the **I(1) world-demand level** $\ln WDR_t$, not a US output gap; the **resource share
tracks mining capacity inside the target itself**, so the bulk of AU exports — mining value
added shipped abroad — is anchored to the mining supply block rather than to foreign cyclical
demand; and a small **agriculture slice** $w^{ag}_x\,\ln Q^{ag}_t$ ($w^{ag}_x=0.10$, the rural
share of gross exports) lets drought/harvest shocks reach export volumes directly rather than
being absorbed by the farm-output gap (§6 "Agriculture"). All legs trend at the balanced-growth
rate $g_y$, so the convex weights leave the target's drift at $g_y$. The permanent appreciation
that a commodity boom produces ($\bar s_t<0$ in a boom, since $\bar s = -\theta^{com}_{rer}\,\overline{pcom}$)
enters here as an I(1) **level** shift that permanently lowers non-resource competitiveness —
the Dutch-disease channel — while leaving the stationary gap and the growth rates untouched.
The factor $\bar s_t/100$ is the percent-to-fraction bridge on the trend leg; the gap $s^{gap}_t$
is already fraction-class.

The RER — rather than an own-deflator relative price — is the competitiveness object for
exports **by design**. A same-day 2026-07 probe re-pointed $\gamma_x$ at the model's own
relative-price level (the ECB-MC own-deflator form the import targets use) and was rejected:
under a purely nominal permanent depreciation the belief-anchored VA-price self-correction fights
the RER pull at roughly 38:1, so the export level would shift permanently on a nominal shock
(money non-neutrality in trade volumes). A genuine own-deflator export leg would need the
trending-target re-architecture; under the current architecture the RER $(\bar s + s^{gap})$ is
the real-competitiveness object. Imports do not have this defect (their deflator targets are
commodity/oil-in-AUD anchored, so they pass FX through by construction — see §10.2).

**Short-run ECM.** Total export growth is a deviation-form AR(1) error-correcting to the
trending target, with a drift equal to the balanced-growth rate $g_x = g_y$:

$$\Delta\ln X_t = g_x + b^x_0\,x\_gap_{t-1} + b^x_1(\Delta\ln X_{t-1}-g_x) + b^x_2\,\hat y^{US}_t + b^x_3\,s^{gap}_t + \varepsilon^x_t. \tag{10.2}$$

The short-run competitiveness coefficient $b^x_3$ is the **headline 2026-06 trade sign-fix**.
Free AU OLS returned $b^x_3 = -7.56$ (recovered structural value; $t=-1.14$, insignificant) —
wrong-signed, since it implied a depreciation *lowering* exports. That error propagated into
two pathologies: a depreciation made exports fall, and a commodity boom (which appreciates the
AUD) made GDP contract. We **impose the wp1044 theory value $b^x_3 = +0.10$** (a depreciation
raises exports), matching the competitiveness loadings elsewhere in the trade and FX blocks.
The correction de-mutes monetary transmission — the export channel now transmits a
policy-induced AUD appreciation into a correctly-signed demand drag — and removes the
commodity-boom-contracts-GDP sign pathology.

**The decomposition (reporting-only).** Total export growth is split into a resource and a
non-resource stream that sum to it by construction (with $w^{res}_x$ the mining share of gross
exports):

$$\Delta\ln X^{res}_t = \eta_{xm}(\Delta\ln Q^m_t - g_{qm}) + b_{xres}\,s^{gap}_t,
\qquad \Delta\ln X^{nonres}_t = \frac{\Delta\ln X_t - w^{res}_x\,\Delta\ln X^{res}_t}{1-w^{res}_x}. \tag{10.3}$$

Resource exports follow mining value-added growth one-for-one ($\eta_{xm}=1$); non-resource is
the residual. Two coherence points are load-bearing. (i) $\Delta\ln X^{res}$ and
$\Delta\ln X^{nonres}$ are reporting-only — they feed no other equation and have no IRF or
real-economy footprint. (ii) The commodity-to-export effect is **not** added back into the
non-mining demand gap; mining VA reaches GDP only through the mining supply side. An earlier
industry-split draft subtracted $w_x\,w^{res}_x\,\Delta\ln X^{res}$ from the non-mining gap;
that was a one-sided phantom drag (it removed demand that was never added) and produced the
commodity-boom-contracts-GDP pathology. The subtraction has been removed, so resource exports
carry no demand-side footprint.

**Estimation.** The export equation is estimated by OLS on the ABS 5206 Seasonally-Adjusted
chain-volume series (the SA-vs-Trend identification asymmetry is the subject of §10.4). The
error-correction *speed* is strongly significant and AU-estimated; the long-run elasticities
and the short-run foreign-demand/RER loadings are not identified on the AU sample and are
imposed at their FR-BDF wp1044 theory values or calibrated.

**Table 10.1. Export equation — coefficients**

| Coef. | Value | t-stat | N | Status | Source |
|---|---|---|---|---|---|
| $b^x_0$ (ECM speed) | 0.3749 | −4.62 | 126 | **Estimated** ($R^2=0.20$, SA OLS; re-transcribed 2026-07-03) | `results_exports.txt` |
| $b^x_1$ (persistence, AR1) | 0.0979 | 1.07 (insig) | 126 | **Estimated** (SA-fix from 0.8673 on Trend; re-transcribed 2026-07-03) | `results_exports.txt` |
| $b^x_2$ (SR world demand) | 0.0220 | insig | 126 | **Estimated** (AU OLS $+0.33$ insig) | model |
| $b^x_3$ (SR competitiveness) | **+0.10** | — | — | **Imposed-theory** (wp1044; AU OLS −7.56 wrong-signed/insig — the sign fix) | model |
| $\beta_x$ (LR demand elast.) | 1.00 | — | — | **Imposed-theory** (unit; AU OLS $-0.30$ wrong-signed/insig) | model |
| $\gamma_x$ (LR RER elast.) | 0.40 | — | — | **Calibrated** (unidentified; AU OLS $\approx$+10.8 excessive) | model |
| $w^{ag}_x$ (agriculture export share) | 0.10 | — | — | **Calibrated** (ABS 5368 rural share) | model |
| $\eta_{xm}$ (resource / mining-VA) | 1.00 | — | — | **Calibrated** (accounting; report-only) | model |
| $w^{res}_x$ (mining export share) | 0.513 | — | — | **Calibrated** (I-O / gross-trade) | model |
| $b_{xres}$ (resource RER elast.) | 0.0 | — | — | **Calibrated** (unidentified; insig) | model |

The gross-value weights partition total exports as resource $w^{res}_x=0.513$, agriculture
$w^{ag}_x=0.10$, and non-resource (the remainder, $\approx0.387$), so the effective non-resource
RER elasticity implied by the total-basis $\gamma_x=0.40$ is $\gamma_x/(1-w^{res}_x)\approx0.82$,
inside the literature band under the maintained doctrine that resource volumes are RER-inelastic
(price-taker capacity exports, $b_{xres}=0$).

### 10.2 Imports — the ECM and the mining-capex import nexus

**Composite imports** are the volume-share weighted sum of an energy and a non-energy
sub-component, with drift $g_m=g_y$:

$$\Delta\ln M_t = w^{ne}_m\,\Delta\ln M^{ne}_t + w^{e}_m\,\Delta\ln M^{e}_t + g_m,
\qquad (w^{ne}_m,\,w^{e}_m) = (0.95,\,0.05). \tag{10.4}$$

**Import-weighted absorption of demand (the IAD index).** Each demand component enters imports
at its own import content. The non-energy index is

$$iad_t = w^{iad,ne}_c\,\widehat{\Delta\ln C}_t
+ w^{iad,ne}_{ib}\big(\widehat{\Delta\ln I^B}_t - w^m_{ib}\,\Delta\ln I^B_{m,t}\big)
+ w^{iad,ne}_{ih}\,\widehat{\Delta\ln I^H}_t
+ w^{iad,ne}_{g}\,\widehat{\Delta\ln G}_t
+ w^{iad,ne}_{x}\,\widehat{\Delta\ln X}_t
+ \omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_{m,t}, \tag{10.5}$$

where the hatted growth terms are deviations from each component's drift. This is the
**mining-capex import nexus**. Once business investment became a mining/non-mining composite
(§9 "Business investment"), the generic investment term $w^{iad,ne}_{ib}\,\Delta\ln I^B$
already carried mining capex. The nexus (i) strips mining capex out of the generic investment
flow — the $-w^m_{ib}\,\Delta\ln I^B_m$ inside the investment leg — and (ii) re-injects it at
its own, higher import content $\omega^{imp}_m=0.174$ (the final term). Mining capex is capital
equipment with no energy-good import content, so the energy index $iad^e_t$ uses the same
mining-stripped investment flow but carries no $\omega^{imp}_m$ term.

The arithmetic is exact and worth stating. With $w^m_{ib}=0.21$, the sole mining-capex import
channel is $\omega^{imp}_m\,w^m_{ib}\,\Delta\ln I^B_m = 0.174\times 0.21\times\Delta\ln I^B_m
\approx 0.037\,\Delta\ln I^B_m$. Without the strip-and-reinject correction, mining capex would
leak into imports at $w^{iad,ne}_{ib}+\omega^{imp}_m = 0.276+0.174 = 0.450$, i.e. $2.59\times$
its intended import content; the additive subtraction restores the leakage to exactly
$\omega^{imp}_m=0.174$.

**The non-energy block** accumulates the IAD demand index into a cointegrating level, sets a
unit-elasticity target with the real exchange rate and the deflator's own error-correction
residual, and error-corrects:

$$\ln M^{ne,eq}_t = \beta^{ne}_m\,\ln D^{iad,ne}_t + \gamma^{ne}_m\Big(\tfrac{\bar s_t}{100}+s^{gap}_t\Big) + \gamma^{ne}_{pm}\,\frac{p^{M,ne}_{lvl,t}-p^{M,ne,\star}_{lvl,t}}{100},
\qquad
\Delta\ln M^{ne}_t = b^{ne}_0\,m^{ne}\_gap_{t-1} + b^{ne}_1\,\Delta\ln M^{ne}_{t-1} + iad_t + \varepsilon^{ne}_t. \tag{10.6}$$

Non-energy imports cointegrate at **unit** income elasticity ($\beta^{ne}_m=1$) to the
accumulated IAD index, error-correct at speed $b^{ne}_0$, and track the contemporaneous IAD
flow. The target carries two competitiveness legs, which is the **S2 resolution** of 2026-07.
The first is the RER $(\bar s+s^{gap})$: the negative elasticity ($\gamma^{ne}_m=-0.40$) means
a permanent appreciation ($\bar s<0$) raises the import-demand target — Dutch disease again, via
the I(1) level only. The second, $\gamma^{ne}_{pm}=-0.40$, loads on the import deflator's **own
EC residual** $(p^{M,ne}_{lvl}-p^{M,ne,\star}_{lvl})$, a stationary object that is zero at steady
state under all shocks by construction. This split is the correction of an intermediate draft
that used the *raw* relative-price level $(p^{M,ne}_{lvl}-p^{C}_{lvl})$: because the import
deflator passes a nominal FX shock through fully while the consumer deflator is largely anchored
to the belief-driven domestic VA price (which passes only $\approx2.5\%$ of it), the raw wedge —
and hence import volumes — would shift permanently on a purely nominal depreciation. Loading on
the *EC residual* instead keeps the transitory, un-passed-through import-price component (genuine
expenditure switching survives) while restoring neutrality to a permanent nominal FX shock. The
energy block is structurally identical with $\_e$ parameters ($\gamma^e_m=-0.19$,
$\gamma^e_{pm}=-0.19$; fuel-price switching via the oil-in-AUD chain residual).

This is also a substantive correction of the *income* elasticity in the antecedent specification,
which set $\beta_m=1.50$ ("$>1$ captures rising import openness") on an HP-detrended target. That
target destroyed the cointegration (the free income elasticity collapsed to $\approx0$), so the
live model imposes the **unit** theory elasticity and instead estimates the dynamics off the
genuine I(1) demand index.

**Table 10.2. Import block — coefficients and IAD weights**

| Coef. | Value | t-stat | N | Status | Source |
|---|---|---|---|---|---|
| $b^{ne}_0$ (non-energy ECM speed) | 0.0618 | −2.24 | 103 | **Estimated** (re-transcribed 2026-07-03; was 0.0625) | `results_imports_dl.txt` |
| $b^{ne}_1$ (non-energy AR1) | 0.2320 | +2.54 | — | **Estimated** (re-transcribed 2026-07-03; the earlier 0.0950 was a silent-drift orphan) | `results_imports_dl.txt` |
| $\beta^{ne}_m$ (LR income elast.) | 1.00 | — | — | **Imposed-theory** (unit; AU OLS dead) | model |
| $\gamma^{ne}_m$ (LR RER elast.) | −0.40 | — | — | **Calibrated** (unidentified; AU OLS +55.9 wrong-signed) | `results_imports_dl.txt` |
| $\gamma^{ne}_{pm}$ (deflator EC-residual switching) | −0.40 | — | — | **Calibrated** (S2 final; same scale as $\gamma^{ne}_m$) | model |
| $b^e_0,\,b^e_1$ (energy ECM, AR1) | 0.11, 0.38 | — | — | **Calibrated** | model |
| $\gamma^e_m,\,\gamma^e_{pm}$ (energy RER / deflator-residual elast.) | −0.19, −0.19 | — | — | **Calibrated** | model |
| $\omega^{imp}_m$ (mining-capex import content) | 0.174 | — | — | **Calibrated** (I-O $\approx$0.16–0.18; LNG/equipment) | model |
| $w^{iad,ne}_{c,ib,ih,g,x}$ | 0.193, 0.276, 0.161, 0.106, 0.337 | — | — | **Calibrated** (wp1044 / AU I-O) | model |

The non-energy ECM speed $b^{ne}_0=0.0618$ replaces the antecedent's $0.3090$: the latter was
estimated against an HP-detrended target and is not comparable. The AR(1) term $b^{ne}_1=0.2320$
is the genuine estimate ($t=+2.54$) recovered after the import-series column/seasonal-type bug
was corrected in the 2026-06 data audit and re-transcribed against the current data chain; the
antecedent's "$\beta_m>1\Rightarrow$ openness" prose is therefore retired.

### 10.3 The external position — NFA, the trade balance, and the income outflow

The balance-of-payments satellite has its NFA-to-consumption leg switched off ($\kappa_{nfa}=0$),
but is otherwise live: the RER gap reads a small FEER stabiliser off the NIIP deviation (§12).
The nominal-on-nominal trade balance, the bounded trade-balance gap, the foreign-owner income
outflow, the NIIP stock and the current-account gap are

$$tbn\_gdp_t = w_x(\ln X\!N_t - \ln Y\!E\!N_t) - w_m(\ln M\!N_t - \ln Y\!E\!N_t), \tag{10.7}$$

$$tb\_gap_t = 100\big(-w_x\,x\_gap_t + w_m(w^{ne}_m\,m^{ne}\_gap_t + w^{e}_m\,m^{e}\_gap_t)\big) + w^{res}_x\,w_x\,pcom\_gap_t, \tag{10.8}$$

$$nfa\_gdp_t = nfa\_gdp_{t-1} - \theta_{nfa}\big(nfa\_gdp_{t-1}-\overline{nfa}^{ss}\big) + tb\_gap_t - inc\_out\_gap_t + nfa^{reval}\cdot 100\,(s^{gap}_t - s^{gap}_{t-1}), \tag{10.9}$$

with $ca\_gap_t = tb\_gap_t - inc\_out\_gap_t$ and the foreign-owner dividend leg
$inc\_out\_gap_t = \phi_{fo}\,w^{m}_{qn}\,(pcom^{lvl}_t + 100\,q^m\_gap_t)$, where $\phi_{fo}=0.70$
is the foreign-ownership share of mining equity (the channel by which a commodity boom remits
profit to foreign owners; see §4). The $100\times$ factors in (10.8)–(10.9) are fraction-to-pp
bridges that put the volume gaps and the FX-revaluation term into the same pp-of-GDP class as the
percent-class $pcom\_gap$ terms-of-trade and $inc\_out\_gap$ legs.

The form of (10.8) is deliberate. $tb\_gap$ is the **bounded stationary EC-residual** trade
balance — the only form that keeps $nfa\_gdp$ Blanchard–Kahn safe in the forward HYBRID/MCE
regimes, where an actual nominal current account would drift under the financial jumpers. The
NIIP/GDP stock mean-reverts through the $-\theta_{nfa}$ stock-EC toward $\overline{nfa}^{ss}=0$
(calibrated; half-life $\approx$14 quarters), receives the trade-balance flow net of the income
outflow, and is revalued by the FX move at the calibrated net-exposure share $nfa^{reval}=0.45$
(a 1% depreciation lifts the NIIP by $\approx0.45$pp of GDP).

Two things make the satellite live rather than pure decoration. First, the RER gap $s^{gap}$
reads a **FEER competitiveness stabiliser** $-\alpha_{s,nfa}(nfa\_gdp_{t-1}-nfa\_bar_{t-1})$ with
$\alpha_{s,nfa}=0.002$ (§12): an above-equilibrium NIIP nudges the AUD to appreciate. Second, the
FEER anchor $nfa\_bar$ is not a static constant but a **model-consistent, commodity-trend-implied
NIIP level**,

$$nfa\_bar_t = (1-\theta_{nfa})\,nfa\_bar_{t-1} - \phi_{fo}\,w^{m}_{qn}\,\overline{pcom}_t, \tag{10.10}$$

which carries the same recursion the NIIP law follows under the *permanent* foreign-dividend
outflow. Because the stabiliser reads the deviation $(nfa\_gdp-nfa\_bar)$ net of this level, a
permanent terms-of-trade shift no longer drags a spurious permanent wedge into the stationary
$s^{gap}$ — this is the FEER-seam fix (2026-07), and it is why a permanent commodity/ToT shock now
leaves the RER *gap* reverting to zero (the permanent appreciation is carried entirely by the
trend $\bar s$; see §10.5). What remains switched off is only the wealth channel: $\kappa_{nfa}=0$
means the NFA-to-consumption link is dead (rejected on AU data and reversion-unsafe), so $nfa\_gdp$
transmits to the real economy solely through the small FEER stabiliser, not through household
wealth.

**Table 10.3. External-position parameters**

| Coef. | Value | Role | Status | Source |
|---|---|---|---|---|
| $\theta_{nfa}$ | 0.05 | NIIP stock-EC speed (half-life $\approx$14q) | **Calibrated** | model |
| $nfa^{reval}$ | 0.45 | FX-revaluation loading on NIIP | **Calibrated** ($\approx$ net FX-exposure share) | model |
| $\overline{nfa}^{ss}$ | 0.0 | NIIP/GDP gap stock-EC target | **Imposed** (gap form) | model |
| $\alpha_{s,nfa}$ | 0.002 | FEER stabiliser: $s^{gap}$ loading on $(nfa\_gdp-nfa\_bar)$ | **Calibrated** (small; live) | model |
| $\kappa_{nfa}$ | 0.0 | NFA → consumption loading (leg OFF) | **Calibrated** (data-gated) | model |
| $\phi_{fo}$ | 0.70 | Foreign-ownership share of mining equity (dividend outflow) | **Calibrated** (ABS/BoP) | model |
| $\theta^{com}_{rer}$ | 0.107 | RER-trend Dutch-disease elast. ($\bar s=-\theta^{com}_{rer}\,\overline{pcom}$) | **Estimated** (ln TWI ~ ln pcom levels coint.) | model |
| $w_x,\,w_m$ | 0.25, 0.23 | Export / import GDP expenditure shares | **Calibrated** (ABS) | model |

### 10.4 Identification: the seasonally-adjusted-vs-Trend asymmetry

The trade block is the canonical illustration of the identification asymmetry that runs through
the whole model: AU data pin the adjustment *speeds* and short-run *persistence*, but cannot
separate the long-run cointegrating weights against Australia's ~55-year secular openness trend.

The persistence terms have a clean diagnostic history. An earlier draft estimated the short-run
dynamics on ABS *Trend* (Henderson-smoothed) chain-volume series, which induced spurious
persistence: the AR(1) coefficients came back at $b^x_1\approx0.87$ and $b^{ne}_1\approx0.74$.
A Trend series is a centred moving average, so its mechanical AR(1) is smoothing, not economic
momentum. The trade-volume block collapses to a second-order difference equation in the level
with complex roots of modulus $\sqrt{b_1}$, and an eigenvalue decomposition confirmed a
dominant ~11-quarter mode loading almost entirely on the trade-level states, invariant to every
PAC lever and moving only with $b_1$. Re-estimating on the **Seasonally-Adjusted** columns
collapses the AR terms to $b^x_1=0.0979$ ($t=1.07$) and $b^{ne}_1=0.232$ ($t=2.54$), so
$\sqrt{b_1}$ places the roots well inside the unit circle and the oscillation vanishes with no
stability constraint. The durable lesson — recorded in the methodology appendix — is to read ABS
spreadsheets by the "Series Type" metadata row, never by hardcoded column index, since Original /
Seasonally Adjusted / Trend blocks sit in different columns and silently selecting Trend injects
spurious persistence.

The error-correction speeds, by contrast, are strongly significant on the SA sample
(with one disclosed sample-stability caveat: excluding the 2020--21 border-closure quarters
raises the export speed from 0.37 to 0.56, a 2.3-s.e. move — COVID trade disruptions
materially slow the estimated reversion; `results_precovid_robustness.txt`)
($b^x_0$: $t=-4.62$, $N=126$; $b^{ne}_0$: $t=-2.24$, $N=103$). The long-run elasticities
($\beta_x,\,\gamma_x,\,\beta^{ne}_m,\,\gamma^{ne}_m$) and the short-run foreign-demand/RER
loadings are not identified: free OLS returns insignificant or wrong-signed income elasticities
and excessive RER magnitudes for both volumes (e.g. $\gamma_x\approx+10.8$,
$\gamma^{ne}_m\approx+55.9$, both wrong-signed relative to theory). These weights are therefore
imposed at the wp1044 theory values or calibrated, and flagged as such in Tables 10.1–10.2. The
resource/non-resource split ($\eta_{xm},\,w^{res}_x$), the agriculture slice ($w^{ag}_x$) and the
mining-capex import content ($\omega^{imp}_m$) are calibrated from ABS input–output and
gross-trade shares — they are accounting de-double-counting devices, not behavioural elasticities.

Relative to the references: MARTIN capture rising import openness with a deterministic
short-run trend $+\alpha t$, which violates balanced growth. AU instead relies on unit-elasticity
cointegration to the demand index, with no ad-hoc trend in the deviation-form model. The
permanent Dutch-disease RER trend $\bar s$ is an AU-specific addition with no direct ECB
counterpart.

### 10.5 Signature dynamics

The trade block's signatures are best read across four shocks (all from the production VAR,
REGIME=0, `check_bk_var_report.txt`; quote the shock size with each number).

*Monetary tightening (100bp).* The AUD appreciates sharply — the RER gap $s^{gap}$ troughs at
**−0.624% @Q6** — and the export channel, with $b^x_3$ now correctly signed, transmits that
appreciation into a demand drag rather than a perverse offset; this is part of why the de-muted
production output-gap trough is **−0.339% @Q7**. The NFA satellite, under the forward MCE
jumpers, registers $nfa\_gdp$ at about **−0.32%** (and reverts to $\approx$0).

*1pp foreign-demand shock (eps_q_us).* Mildly expansionary, with a slow capacity-export cycle:
the output gap climbs to **+0.042% @Q4** while the AUD **appreciates** ($s^{gap}$ **−0.531% @Q17**;
model sign: $s$ up $=$ depreciation) on the improved external demand — the trade channel outweighing
the foreign-UIP differential, operating as in the single-sector block.

*10% commodity boom (eps_pcom).* The signature open-economy response. The AUD **appreciates**
strongly ($s^{gap}$ **−4.146% @Q13**) and, on the slow mining capacity-export cycle, the output
gap climbs to **+0.203% @Q36**. With $b^x_3$ corrected this is expansionary overall, not the
commodity-boom-contracts-GDP pathology of the antecedent, and every gap-target reverts to
$\approx$0 by the long horizon.

*Permanent exchange-rate pass-through (eps_e_perm, +1σ, @Q200; `permanent_fx_irf`).* The
trade-price levels show fast, near-complete border pass-through: import (non-energy) **0.571**,
energy import **0.805**, and export **0.688**, against only **0.143** at the consumer and **0.025**
on domestic VA; real GDP, the gap and $s^{gap}$ all return to $\approx$0 (real-neutral). [GT?] —
the border pass-through figures (0.571/0.805/0.688/0.025) are carried from the `permanent_fx_irf`
manifest of an earlier vintage and flagged for a fresh Q200 re-run; the consumer value 0.143 is
current.

*Permanent terms-of-trade shock (eps_tot_perm).* This is where the FEER-seam fix (§10.3) shows.
The shock leaves the GDP level neutral and produces a **permanent Dutch-disease appreciation
carried by the RER trend $\bar s$**, not by the stationary gap: the RER *gap* $s^{gap}$ now peaks
at **+1.890% @Q12 and reverts** (end +0.034%), whereas the earlier draft — before $nfa\_bar$ was
made model-consistent — left a spurious permanent $s^{gap}$ wedge. The permanent relative-price
shift lives entirely in $\bar s$ and the I(1) trade targets it drives; the boom shows as a
permanent relative-price shift, not a permanent output loss and not a permanent RER *gap*.
