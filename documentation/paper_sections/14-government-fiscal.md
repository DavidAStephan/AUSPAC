## 14. Government, fiscal rules, and taxes

This chapter sets out the public sector. It is organised around five behavioural objects and one
accounting block: (i) the **fiscal-demand rule** — government consumption $G$ and investment $I^G$ as
level-error-correcting flows anchored to potential; (ii) the **public-capital** accumulator
$\ln K^g$ that feeds non-market capacity; (iii) the route by which a spending expansion is
*supply-side* — the demand-determined non-market own-production loading $\theta_{g,nmk}$; (iv) the
**government deflator** $\pi^g$ as a Baumol wage-cost rule; (v) the **four tax-rate instruments**
(GST, PAYG, CIT, stamp duty) and where they act; and (vi) the **resource-fiscal satellite** and the
**financing block** (the debt-stabilising transfer rule and the stock-flow-consistent sector
balances). Three design facts dominate and recur below: the fiscal rule is *calibrated-structural*
because the Australian data reject the level-EC form behaviourally; a government-spending rise is
*expansionary through own-production*, not through a large demand multiplier; and the financing block
is *largely report-only but no longer inert* — a single live seam runs from the resource windfall and
the budget balances into the sovereign risk premium, on imposed (AU-negligible) elasticities.

Conventions follow the units doctrine of §3: log-levels, gaps, growth rates and shares are
fraction-class (×100 for display as percent); inflation and interest rates ($\pi_*$, $i_*$) are
percent-class (already in pp). All gap and growth variables are zero at steady state.

### 14.1 The fiscal-demand rule

**Role.** Government final consumption and general-government investment are the policy demand
components. We model each as a behavioural flow that error-corrects in levels toward aggregate
potential, in the FR-BDF (Lemoine et al., 2019, eq. 42) / ECB-MC house style — "$G$ a constant share
of potential, error-correcting like every other component." The key honesty point is that this *form*
is, for Australia, **not** an estimated behavioural law: government's share of output trended up over
the sample and the level-EC fails to cointegrate (Engle–Granger ADF $t=0.45$ against a $<-2.9$
threshold; `results_govt_ec.txt`). We therefore keep the FR-BDF form but **calibrate** its
coefficients to two structural jobs — making the spending shock steady-state-neutral, and delivering
mild countercyclical automatic stabilisation.

**Target.** The error-correction anchor is a de-drifted copy of aggregate potential. Writing $\hat g$
for the reporting copy and $\ln Q\!N^{g,\text{tgt}}$ for the level the spending flows correct to,

$$\hat g_t = \ln Q\!N_t, \qquad \ln Q\!N^{g,\text{tgt}}_t = \ln Q\!N^{g,\text{tgt}}_{t-1} + \big(\Delta\ln y^{\star}_t + (g_g - g_y)\big). \tag{14.1}$$

The target tracks potential growth $\Delta\ln y^{\star}$ offset by the government-vs-output drift wedge
$(g_g-g_y)$, which is exactly zero because government demand is imposed to grow on the balanced-growth
path, $g_g = g_y = 0.75$ (= $g_{\lambda N}\,0.40 + g_{pop}\,0.35$, with $g_{\lambda N}$ the
labour-augmenting productivity rate).

**Short-run dynamics.** Government-consumption growth is a persistent flow with a level-EC pull and a
countercyclical gap term:

$$\Delta\ln G_t = g_g + \rho_g(\Delta\ln G_{t-1}-g_g) + b_{0,g}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln G_{t-1}\big) + \phi_g\,\hat y^{au}_t + \varepsilon^g_t. \tag{14.2}$$

The level-EC term $b_{0,g}\,(\text{target}-\ln G_{t-1})$ kills the permanent demand drift an $\varepsilon^g$
impulse would otherwise inject — making the long run steady-state-neutral — and $\phi_g<0$ shaves
spending when the gap is positive (the automatic stabiliser). Government investment is split out as
its own mirror flow, anchored to the same potential target and driving the public-capital PIM, but
with no stabiliser term:

$$\Delta\ln I^G_t = g_g + \rho_{ig}(\Delta\ln I^G_{t-1}-g_g) + b_{ig}\big(\ln Q\!N^{g,\text{tgt}}_{t-1}-\ln I^G_{t-1}\big) + \varepsilon^{ig}_t, \qquad \ln I^G_t = \ln I^G_{t-1}+\Delta\ln I^G_t. \tag{14.3}$$

Total government demand $w_g=0.24$ decomposes into a consumption weight $w_{gc}=0.20$ and an
investment weight $w_{gi}=0.04$ (ABS expenditure shares).

The candour of the calibration is worth stating plainly: OLS on the AU sample gives a *negative*
consumption-growth AR ($\rho_g=-0.19$, $t=-2.3$), a level-EC speed indistinguishable from zero
($b_{0,g}=0.0017$, $t=0.1$), and a *wrong-signed, insignificant* gap term ($\phi_g=+0.0056$, $t=1.6$).
None of these is usable as behaviour, so we impose the FR-BDF structure and disclose. This is the
cleanest example of the project's coefficient policy: where OLS rejects the behavioural form, we
calibrate a structural device and say so.

Table 14.1: Fiscal-demand rule — calibration vs OLS

| Coef | Value | OLS (t) | Status | Source |
|---|---|---|---|---|
| $\rho_g$ | 0.85 | $-0.19$ ($-2.3$) | Calibrated (structural) | `results_govt_ec.txt` |
| $\phi_g$ | $-0.10$ | $+0.0056$ (1.6) | Calibrated (small countercyclical, disclosed) | `results_govt_ec.txt` |
| $b_{0,g}$ | 0.05 | $0.0017$ (0.1) | Calibrated (SS-neutrality device; G/Y not cointegrated) | `results_govt_ec.txt` |
| $\rho_{ig}$ | 0.85 | — | Calibrated (mirror of $\rho_g$) | spec |
| $b_{ig}$ | 0.05 | — | Calibrated (mirror of $b_{0,g}$) | spec |
| $w_g,\,w_{gc},\,w_{gi}$ | 0.24 / 0.20 / 0.04 | — | Calibrated (ABS shares) | spec |
| $g_g$ | $=g_y=0.75$ | — | Imposed (balanced growth) | spec |

$N=142$, $R^2=0.054$ for the consumption-growth regression; cointegrating elasticity $\ln G\!\sim\!\ln Y
= 1.106$ (theory $1.0$, near unity but the residual fails to cointegrate).

### 14.2 Public capital and the supply-side spending channel

**Public-capital PIM.** Government investment drives a perpetual-inventory public-capital stock:

$$\Delta\ln K^g_t = (1-\delta_{k,g}-g_y/100)\,\Delta\ln K^g_{t-1} + (\delta_{k,g}+g_y/100)\,(\Delta\ln I^G_t-g_g), \qquad \ln K^g_t = \ln K^g_{t-1}+\Delta\ln K^g_t+g_y, \tag{14.4}$$

with public-services depreciation $\delta_{k,g}=0.01229$ (= CFC/K from the national accounts). The
stock $\ln K^g$ is a trending I(1) reporting leaf: it feeds **only** the non-market capacity, nothing
else reads it.

**Public capital into potential.** Public capital enters non-market (public-services) potential at the
capital *cost* share — output is measured at cost (compensation of employees plus consumption of
fixed capital), so there is no public user-cost first-order condition:

$$\Delta y^{\star,nmk}_t = g_y + \kappa^g_{qk}\,\Delta\ln K^g_{t-1} + (1-\kappa^g_{qk})(\Delta y^{\star}_{t-1}-g_y)+\text{nmk\_trend}_t + \varepsilon^{y,nmk}_t, \tag{14.5}$$

with $\kappa^g_{qk}=0.1079$ (= CFC/(COE+CFC), the cost-share elasticity, imposed as a theory target,
following PEER-B) and $\text{nmk\_trend}$ an AR(1) care-economy trend leaf. This is the channel by which
*permanent* public investment lifts potential.

**The own-production demand route.** A spending expansion is expansionary not through a large Keynesian
demand multiplier but through the own-production of public-services output. After the 2026-06-24
demand-determined non-market rebuild (PEER-A's single demand-determined HUC industry, §4.6),
the government-funded slice of public-services production enters the **non-market demand aggregate**
$\Delta\ln Q^{nmk}_{dem}$ as

$$\text{govt own-production leg} = w_{gc}\,w_{nm,g}\,(\Delta\ln G_t - g_g) + w_{gi}\,n_{ib}\,(\Delta\ln I^G_t - g_g), \tag{14.6}$$

with $n_{ib}=0.013219$ the general-government-investment VA content, while an income-netting identity
$\ln Q\!N^g$ removes the same government-funded production from private (consumption) income, so the
demand loop closes balanced-budget. The consumption leg's own-production loading is the derived share

$$\theta_{g,nmk} = \frac{w_{nm,g}\,w_{gc}}{w^{QN}_{nmk}} = \frac{0.581727\times 0.20}{0.1849} = 0.629234, \tag{14.7}$$

with $w_{nm,g}=0.581727$ the non-market VA content of government spending (from the I-O bridge, under
the hard constraint $w_{nm,g}\,w_g\le w^{QN}_{nmk}$). Two points correct the earlier paper. First,
$\theta_{g,nmk}=0.6292$, **not** the pre-rebuild $0.7551$. Second, it now acts through the **demand
aggregate** route (eq. 14.6), **not** through potential: the demand-determined rebuild dropped the
$\theta_{g,nmk}\!\cdot\!\ln G$ own-production driver from non-market potential (eq. 14.5), and the
residual drag coefficient went $(1-\theta_{g,nmk}-\kappa^g_{qk})\to(1-\kappa^g_{qk})$, preserving the
$g_y$ trend exactly. Identically, $w_{gc}\,w_{nm,g}=w^{QN}_{nmk}\,\theta_{g,nmk}$, so the two framings
agree at the weight. The non-market demand aggregate itself error-corrects back to the supply norm at
speed $\theta^{nmk}_{dem}=0.05$.

### 14.3 The government deflator

The public-services deflator is a cost-plus (Baumol) rule — public-sector wage inflation net of
(essentially zero) public productivity, blended with the inflation anchor:

$$\pi^g_t = \rho_{pg}\,\pi^g_{t-1} + \alpha_{pg}\,(\pi^w_{nmk,t}-\text{prod}_{pub}) + (1-\rho_{pg}-\alpha_{pg})\,\bar\pi^{au}_t + \varepsilon^{pg}_t, \qquad p^{Qg,\text{lvl}}_t = p^{Qg,\text{lvl}}_{t-1} + (\pi^g_t-\bar\pi^{au}_t) + \pi^{ss}_{au}. \tag{14.8}$$

with $\rho_{pg}=0$ (no AR), the public-sector wage share $\alpha_{pg}=0.54$ (national-accounts COE
share), and $\text{prod}_{pub}=0$ (imposed; no measured public productivity growth — the Baumol
assumption shared with PEER-B and FR-BDF eq. 92). The wage driver $\pi^w_{nmk}$ is the *public-sector*
wage inflation, not aggregate $\pi^w$ — a correction relative to the old header comment. The rule is
steady-state-invariant.

### 14.4 Tax-rate instruments

The model carries four tax-rate gaps. GST, PAYG and CIT are persistent rate gaps with a *revenue-side*
automatic stabiliser (rates rise in booms); stamp duty is a pure policy lever with no stabiliser:

$$\tau^j_{gap,t} = \rho_{\tau,j}\,\tau^j_{gap,t-1} + \alpha_\tau\,\hat y^{au}_{t-1} + \varepsilon^{\tau,j}_t,\quad j\in\{GST,PAYG,CIT\}; \qquad \tau^{stamp}_{gap,t}=\rho_{\tau,stamp}\,\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t. \tag{14.9}$$

Each instrument acts at one place in the model (all loadings calibrated):

- **GST** $\to$ CPI directly, $\pi_c = \dots + \alpha_{GST}\,\tau^{GST}_{gap}+\dots$ with
  $\alpha_{GST}=0.05$, and into the non-mining VA-price belief proxy via $a_{pQ,GST}=0.05$.
- **PAYG** $\to$ consumption, a drag $-\alpha_{PAYG}\,\Delta\tau^{PAYG}_{gap}$ in the consumption
  trend ($\alpha_{PAYG}=0.10$), plus terms in the household wage/transfer real-income gaps.
- **CIT** $\to$ the non-mining user cost of capital, $uc_k=\dots+\alpha_{CIT}\,\tau^{CIT}_{gap}$
  ($\alpha_{CIT}=0.02$) — so a CIT rate rise is contractionary for investment.
- **Stamp duty** $\to$ the house-price target (capitalisation $-\theta_{stamp}\,\tau^{stamp}_{gap,t-1}$,
  $\theta_{stamp}=2.0$) and housing-turnover lock-in ($-a_{to,stamp}\,\tau^{stamp}_{gap,t-1}$,
  $a_{to,stamp}=1.50$, the AU transaction lock-in). Real ownership-transfer costs ride
  $iotc=x_{riotc}\,\ln I^H$ with $x_{riotc}=0.32$ (the PEER-A $iotc=x_{riotc}\,i^{dw}$ form). The
  stamp-duty signature is documented with the housing block: a +1pp duty gives house price $-1.72\%$
  @Q8, wealth $-0.74\%$, and consumption $-0.41\%$ @Q24.

Table 14.2: Tax-instrument parameters (all calibrated)

| Param | Value | Role |
|---|---|---|
| $\rho_{\tau,GST}$ / $\rho_{\tau,PAYG}$ / $\rho_{\tau,CIT}$ / $\rho_{\tau,stamp}$ | 0.90 / 0.92 / 0.94 / 0.95 | Rate-gap persistence (most durable = stamp) |
| $\alpha_\tau$ | 0.05 | Revenue-side automatic stabiliser (on lagged $\hat y^{au}$) |
| $\alpha_{GST}$ / $\alpha_{PAYG}$ / $\alpha_{CIT}$ | 0.05 / 0.10 / 0.02 | $\to$ CPI / consumption / user-cost |
| $\theta_{stamp}$ / $a_{to,stamp}$ / $x_{riotc}$ | 2.0 / 1.50 / 0.32 | Stamp capitalisation / turnover lock-in / OTC–dwelling-investment ratio |

These instruments and the OTC/stamp-duty additions are all post-2026-06-19 and absent from the old
paper; the four-instrument layer is new first-class material.

### 14.5 The resource-fiscal satellite

The commodity windfall reaches the fiscal block as a revenue flow — company-tax plus royalty revenue
(in pp of GDP), cumulating into a resource-debt tracker:

$$rev^{res}_t = \chi_{CIT}\,pcom^{lvl}_t + \chi_{roy}\,pcom^{lvl}_{t-1}, \qquad gov\_debt^{res}_t = gov\_debt^{res}_{t-1}-rev^{res}_t, \tag{14.10}$$

with $\chi_{CIT}=0.011$ and $\chi_{roy}=0.009$ pp-of-GDP per pp of commodity price. The CIT leg is the
estimated fact that the CIT-rate gap co-moves significantly with the commodity gap
(`results_tot_fiscal_channels.txt` reports the sign as a "significant fiscal fact"; the underlying
elasticity of $+0.24$, $t=3.8$ is [GT?] — not stated numerically in the visible results file);
$\chi_{CIT}$ is calibrated to that fact times the ${\sim}4.5\%$ CIT/GDP share, and the royalty leg
$\chi_{roy}$ is calibrated in the PEER-A form (estimation on ABS 5512 GFS is left for future work).
Three design choices matter. First, the channel is deliberately **not** routed through the CIT *rate*
instrument $\tau^{CIT}_{gap}$ — which feeds the user cost of capital, so a boom would turn
contractionary. Second, as of the 2026-06-25 nominal-overlay migration the flow reads the commodity
price **LEVEL** $pcom^{lvl}$ (not the gap), so a *permanent* terms-of-trade improvement durably lifts
it (sovereign-fund accumulation); for transitory shocks the behaviour is bit-identical to the gap
form. Third — and this is a change from the earlier paper — as of the 2026-07-04 industry-PAC audit
the resource flow $rev^{res}$ is **no longer report-only**: it enters the live government budget
balance $b_G$ (eq. 14.12), so a commodity boom improves $b_G$, lifts net government wealth $w_G$, and
thereby (i) narrows the sovereign risk premium and (ii) loosens the debt-stabilising transfer rule.
Only the cumulative $gov\_debt^{res}$ accumulator stays a reporting-only sovereign-fund satellite.

The windfall is real but **not recycled to discretionary spending** — the government-spending response
to commodities is wrong-signed and insignificant (accumulated-price leg $t=-1.1$, commodity-gap leg
$t=-1.3$; `results_tot_fiscal_channels.txt`) — so it accrues as debt reduction, fiscal honesty without
a discretionary demand impulse. Consistent with the terms-of-trade accounting (§6.6, §12),
households get $\approx 0$, the government gets $\chi$, and the foreign-owned share ($\phi_{fo}=0.70$)
of the mining profit is debited from the current account (the counterparty to $b_G$ is the rest-of-world
balance $b_{ROW}$, since royalties are paid out of the largely foreign-owned mining surplus).

### 14.6 The financing block and debt-stabilising transfer rule

The financing side closes stock-flow-consistently as a system of sector transfers ($\tau_*$), balances
($b_*$) and net-wealth stocks ($w_*$). The load-bearing behavioural element is the **debt-stabilising
transfer rule**: government transfers error-correct toward a net-government-wealth target $w^G_{ss}=-1.6$,
plus an automatic stabiliser,

$$\tau^G_t = (1-\rho_{s1})\,\tau^G_{t-1}+\rho_{s1}\,\tau^G_{ss} - 0.05\,\hat y^{au}_t + \kappa_{debt,fiscal}\,(w_{G,t-1}-w^G_{ss}), \tag{14.11}$$

at speed $\kappa_{debt,fiscal}=0.05$ (debt rising $\to$ lower transfers $\to$ balance recovers; the
$-0.05\,\hat y^{au}$ term is the stabiliser). The government balance closes as

$$b_G = -w_{gc}(\Delta\ln G - g_g) - w_{gi}(\Delta\ln I^G - g_g) + 0.30\,\hat y^{au} - (\tau_G-\tau_G^{ss}) + \tfrac{1}{100}(i_G-(i_{ss}+tp_{ss}))\,w_G^{ss} + \tfrac{1}{100}rev^{res}, \tag{14.12}$$

the wealth stock updates $w_G = 0.98\,w_{G,t-1}+0.02\,w_G^{ss}+b_G$, and the rest-of-world balance is
the residual $b_{ROW}=-(b_F+b_G+b_H+b_N)$. The $\tfrac{1}{100}$ factors on the debt-service and
resource legs are a 2026-07-04 percent-to-fraction units fix (the four $(i_X-ss)\,w^{ss}_X$ service
legs were previously ~100× overweight, which had let the service cost swamp the real/fiscal drivers).

**The financing block is now *mostly* report-only, with one live seam.** The transfer/balance/wealth
system was historically inert — none of $\tau_*/b_*/w_*$ or $b_{ROW}$ fed a live behavioural equation,
and government transfers reach only the report-only household-income identity $yf_H$. That inertness is
now *broken in one place*: net government wealth $w_G$ and the balance $b_G$ drive the **sovereign risk
premium**

$$cp^{gap}_t = \rho_{cp}\,cp^{gap}_{t-1} - \phi_{db}\,(w_{G,t-1}-w^G_{ss}) - \phi_{df}\,b_{G,t-1}, \tag{14.13}$$

which enters the 10-year yield ($i_{10y}=pv_i+tp+cp^{gap}$) and hence the whole term structure. So the
loop from spending / cyclical revenue / the resource windfall through $b_G$, $w_G$, $cp^{gap}$ and
$i_{10y}$ **is live**. The honest qualifier is that its elasticities are *imposed, not estimated, and
AU-negligible*: $\phi_{db}=0.30$ and $\phi_{df}=0.15$ are the ECB-MC values (DE\_CP\_10Y form), and the
direct AU estimation rejects the channel — $\kappa_{sov}=-0.008$ ($t=-0.87$), wrong-signed and
insignificant, with the AU 2-year rate explaining 92\% of the 10-year (Australia is AAA and AGS yields
track global rates, not domestic debt; `results_sovereign_premium.txt`). The premium is therefore
present for structural completeness but economically tiny in AU. The remaining live fiscal-debt
channels one might want — a genuine debt accumulator and an NFA$\to$consumption link — stay data-gated.

Table 14.3: Financing block — calibrated targets and the live-premium loadings

| Param | Value | Role |
|---|---|---|
| $\rho_{s1}$ | 0.1 | Transfer-rule reversion speed |
| $\kappa_{debt,fiscal}$ | 0.05 | Debt-stabilising transfer speed ($\tau^G\!\to\!w^G_{ss}$) |
| $w^F_{ss}$ / $w^G_{ss}$ / $w^N_{ss}$ | $-2.8$ / $-1.6$ / $0.08$ | Sector net-wealth targets |
| $\tau^F_{ss}$ / $\tau^G_{ss}$ / $\tau^N_{ss}$ | 0.026 / 0.16 / 0.00026 | Transfer steady states |
| $\phi_{db}$ / $\phi_{df}$ | 0.30 / 0.15 | Sovereign premium on net-wealth / balance (imposed ECB; AU-negligible) |
| $\rho_{cp}$ | 0.85 | Sovereign-premium smoothing |

**Name-collision fix (cross-ref Appendix H, methodology-evolution).** The symbol $\kappa_{debt}$ was
historically assigned both the housing net-equity weight ($0.3$) and this fiscal transfer-rule speed
($0.05$), with Dynare's last-wins rule silently overriding the fiscal speed to $0.3$. The 2026-06-28
fix renames the fiscal speed $\kappa_{debt,fiscal}=0.05$, restoring the intended value; because the
premium loop's AU elasticities are negligible, the headline IRFs are effectively unchanged across the
fix (the 100bp production-VAR (REGIME=0) monetary trough $\hat y^{au}\,-0.339\%$ @Q7 / $s^{gap}\,-0.624\%$
@Q6 verified essentially unmoved).

### 14.7 Signature dynamics: the government-spending IRF

The block's signature is the response to a 1pp-of-GDP government-spending impulse ($\varepsilon^g$,
production VAR regime). From the current VAR gate (`check_bk_var_report.txt`), the output gap peaks at
$\hat y^{au}\,+0.394\%$ @Q4 and the real exchange rate moves only slightly, $s^{gap}\,-0.193\%$ @Q13,
with CPI essentially flat ($\pi_{au}\,+0.00005$ %/q @Q4). Consumption *falls* modestly on impact and
housing investment ticks up. This is the demand-determined own-production picture: a tax-financed
provision expansion lifts public-services value-added (the supply route of eq. 14.6) while the
balanced-budget income-netting offsets private demand — so the multiplier is modest and the price and
currency responses negligible. A government-spending expansion is supply-side, not a demand boom.

This peak is at a *near horizon* (Q4) and is materially smaller than the old paper's $\ln Q\,+1.49\%$
@Q40. The earlier figure routed the own-production share through *potential* and used the pre-rebuild
$\theta_{g,nmk}=0.7551$; the 2026-06-24 demand-determined non-market rebuild, together with the
TFP$\to$GDP 1:1 supply re-anchoring, brings the response to $\hat y^{au}\,+0.394\%$ @Q4.

Table 14.4: Government-spending impulse (1pp of GDP, production VAR)

| Variable | Response | Horizon | Source |
|---|---|---|---|
| $\hat y^{au}$ (output gap) | $+0.394\%$ | Q4 | `check_bk_var_report.txt` |
| $s^{gap}$ (real AUD) | $-0.193\%$ | Q13 | `check_bk_var_report.txt` |
| $\pi_{au}$ (CPI) | $+0.00005$ %/q | Q4 | `o2_table75_VAR.txt` |
| $\ln Q$ (real GDP) | $+0.39\%$ [GT?] | Q4 | — |
| $\Delta\ln c$ (consumption growth) | falls on impact [GT?] | impact | — |
| $\Delta\ln i^H$ (housing inv. growth) | rises on impact [GT?] | impact | — |

(The three [GT?] rows carried headline figures $\ln Q\,+0.3915\%$, $\Delta\ln c\,-0.0797\%$,
$\Delta\ln i^H\,+0.0554\%$ in the 2026-06-28 manifest; they are consistent with the $\hat y^{au}$ peak
but could not be re-verified against the current gate artifacts, so a numeric re-pin is a follow-up.)

### 14.8 Limitations and reference-model contrast

The block keeps the FR-BDF/ECB-MC fiscal-rule *form* but, candidly, calibrates its coefficients
because the AU data reject the level-EC behaviourally; AU adds the explicit consumption/investment
split ($w_{gc}$/$w_{gi}$) and a public-capital PIM not separately modelled in single-sector FR-BDF.
The non-market provision is demand-determined, PEER-A-style (a single demand-determined HUC industry
with cost-plus public ULC), as are the OTC and stamp-duty capitalisation/turnover templates. PEER-A
differs in carrying an explicit *live* government financing/debt block; AU-PAC's financing block is
mostly report-only, with the single live seam running from the budget balances and the resource
windfall into the sovereign premium on imposed (AU-negligible) elasticities, and the genuine debt
accumulator and NFA$\to$consumption links left data-gated. On the deflator, AU follows PEER-B's Baumol
form ($\text{prod}_{pub}=0$) and the cost-share elasticity $\kappa^g_{qk}$. The main honest caveats
are three: the royalty elasticity $\chi_{roy}$ is calibrated pending an ABS 5512 GFS estimation; the
CIT-windfall elasticity underlying $\chi_{CIT}$ is a "significant fiscal fact" whose exact magnitude
is not re-sourced here; and the sovereign-premium loop, though live, rests on imposed ECB elasticities
that the AU data do not support (kept for structural completeness, economically trivial for Australia).
