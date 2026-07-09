## 7. Housing: dwellings, prices, investment, and the credit block

Housing is the most heavily reworked block of AU-PAC since the previous draft. It is also the block
where Australia's structure diverges most sharply from the FR-BDF/ECB-BASE template: predominantly
variable-rate mortgages, a large owner-occupier sector valued at imputed rents, record net overseas
migration pressing against a slow-adjusting dwelling stock, and state stamp duties large enough to
matter for both prices and transaction volumes. The block ties together five distinct mechanisms — a
dwellings quasi-industry, a house-price law, a housing-investment PAC with its own deflator, a
housing-wealth channel into consumption, and a credit/transaction block (leverage, turnover,
debt-service, stamp duty, and ownership-transfer costs) — into one coherent housing/credit cycle.
Most of the machinery is wired **report-only / near-bit-identical** for the headline monetary IRF; the
load-bearing live channels are (a) housing investment into the GDP-E identity, (b) wealth and
debt-service into consumption, and (c) the CPI rent leg. The block is built for housing- and
debt-cycle scenarios and for policy levers (stamp duty, leverage) that no headline-only model can run.

Throughout, gap variables ($ph^{gap}$, $hd^{gap}$, $to^{gap}$, $d2y^{gap}$, $DSR^{gap}$,
$wealth^{gap}$) are zero at steady state; level accumulators ($\ln K^{dw}$, $\ln I^H$, $p^{IH,level}$)
trend on the balanced-growth path; and inflation/rate variables ($\pi^{Q}_{dw}$, $\pi^{IH}$, $i^{LH}$)
sit at their anchors. Coefficients are flagged estimated / imposed / calibrated throughout.

### 7.1 The dwellings quasi-industry (Production of Rent)

Ownership-of-dwellings value added is one of the five gross-value-added branches of potential output
(weight $w^{QN}_{dw}=0.0928$; see the supply block of §4). Its capacity is the PEER-A "Production of
Rent": dwelling-services capacity ratchets one-for-one off the dwelling **capital** stock plus a small
housing-**land** leg that grows with effective labour supply,

$$\ln QN^{dw}_t = \kappa_{qh}\,\ln K^{dw}_{t-1} + (1-\kappa_{qh})\,\big(\ln pot\_trend_t + \ln Leff^{cyc}_t\big) + \kappa_{qh}\,g_y \tag{7.1}$$

where $\ln pot\_trend_t$ is the shared balanced-growth-path trend intercept (the common $g_y$ drift
carried as a level, $\ln pot\_trend_t=\ln pot\_trend_{t-1}+g_y$; defined once for all sector production
functions in §4, eq. 4.22), and $\ln Leff^{cyc}_t$ is effective labour supply (below). With
the capital elasticity $\kappa_{qh}=0.95$ **estimated** (growth specification 0.950, $t=6.7$,
$R^2=0.578$; the levels specification 0.895, $t=16.1$; `results_dwelling_supply.txt`) — close enough to
unity to validate the PEER-A $cre=\xi_{cre}\,k_{dw}$ form. The $(1-\kappa_{qh})\ln Leff^{cyc}$ land leg
follows PEER-B's land-efficiency architecture ($Leff^{cyc}$ = population × participation × hours ×
$(1{-}u^*)$ × $\lambda_N$), so dwellings VA scales 1:1 under a uniform productivity, population, or NAIRU
gain and the block is bit-identical for non-housing supply shocks. The dwelling stock is a standard
perpetual inventory,

$$\Delta k^{dw}_t = (1-\delta_h-\tfrac{g_y}{100})\,\Delta k^{dw}_{t-1} + (\delta_h+\tfrac{g_y}{100})\,(\Delta\ln I^H_t - g_{ih}); \qquad \ln K^{dw}_t = \ln K^{dw}_{t-1} + \Delta k^{dw}_t + g_y \tag{7.2}$$

with quarterly depreciation $\delta_h=0.00718$ (annual 2.84%, **calibrated** by PIM inversion). Residential
construction $\Delta\ln I^H$ accumulates into the stock that rent capacity reads, closing the only
structural feedback loop in the housing block: prices → construction → stock → demand pressure. The
demand side of that loop is the dwellings-per-capita pressure gap,

$$hd^{gap}_t = \rho_{hd}\,hd^{gap}_{t-1} + (\Delta\ln\overline{pop}_t - \Delta k^{dw}_t), \tag{7.3}$$

a mean-reverting state ($\approx$ the inverse of the *dwelling* vacancy rate — distinct from the
labour-market vacancy $v^{gap}$ of the labour-supply chapter's Beveridge block) in which population
growth outrunning the dwelling stock raises pressure; it feeds house prices through $\alpha_{ph,hd}$
(§7.2). The model-form regression of
(7.3) is mechanically near-unit-root (it cannot separate trend reversion from the flow), so the
persistence is written back at the plain AR(1) value $\rho_{hd}=0.714$ — the total observed reversion,
and stability-conservative. Finally, dwelling-services (rent) inflation is cost-plus pass-through of
the wage gap,

$$\pi^{Q}_{dw,t} = \rho_{pdw}\,\pi^{Q}_{dw,t-1} + \phi_{w,pdw}\,\widetilde{\pi^w}_t + \varepsilon^{pdw}_t, \tag{7.4}$$

and enters headline CPI with the basket weight $w_{cpi,rent}=0.065$. This is one of the few **live**
dwelling channels (rent → CPI → policy).

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Capital elasticity (Production of Rent) | $\kappa_{qh}$ | 0.95 | 6.7 | 206 | estimated | `results_dwelling_supply.txt` |
| Dwelling depreciation (q) | $\delta_h$ | 0.00718 | — | — | calibrated (PIM inversion) | `results_dwelling_supply.txt` |
| Demand-pressure persistence | $\rho_{hd}$ | 0.714 | 23.4 | 142 | estimated (AR(1) writeback) | `results_housing_demand_pressure.txt` |
| Rent-deflator persistence | $\rho_{pdw}$ | 0.685 | 11.22 | 121 | estimated | `results_rent_cpi.txt` |
| Wage → rent pass-through | $\phi_{w,pdw}$ | 0.097 | 3.32 | 121 | estimated | `results_rent_cpi.txt` |
| CPI rent basket weight | $w_{cpi,rent}$ | 0.065 | — | — | calibrated (ABS 6401) | `results_rent_cpi.txt` |
| Realised dwelling-gap ← price | $\psi_{dw}$ | 0.0 | 1.8 | — | calibrated-OFF (decouples unit-root chain; est 0.012) | `results_dwelling_supply.txt` |

Table 7.1: Dwellings quasi-industry parameters.

The realised-dwelling-gap pass-through $\psi_{dw}$ is set to zero deliberately: its estimate (0.012,
$t=1.8$) is borderline, and switching it on couples a near-unit-root chain; the live dwelling block is
recursive/report-only and feeds $\ln QN_{recon}/\ln Q$ and the CPI rent leg, not the gap dynamics.

### 7.2 House prices: error correction with population pressure and stamp-duty capitalisation

Real house-price growth is an **estimated** error-correcting law: momentum, real-rate forcing, and
population pressure, reverting to a fundamentals trend $ph^{eq}$,

$$\Delta\ln P^H_t = \rho_{ph}\,\Delta\ln P^H_{t-1} + \alpha_{ph,y}\,\hat y^{au}_{t-1} + \alpha_{ph,r}\,\frac{\tilde\imath_{t-1}-\tilde\pi^{au}_{t-1}}{100} - \lambda_{ph}\,(ph^{gap}_{t-1}-ph^{eq}_{t-1}) + \alpha_{ph,hd}\,hd^{gap}_{t-1} + \varepsilon^{ph}_t, \tag{7.5}$$

with the gap accumulating as a random walk, $ph^{gap}_t = ph^{gap}_{t-1} + \Delta\ln P^H_t$. Of three
candidate forcing legs only the **price** leg survives joint estimation: the rents leg came back
wrong-signed ($t=-0.27$ — HFCE rents are roughly two-thirds imputed owner-occupier, which smooths the
vacancy signal away) and the utilisation leg wrong-signed ($t=-5.4$ — occupancy is near-full, so a
shortage cannot raise measured rent *volumes*). Dwelling-vacancy pressure therefore operates through
prices → construction ($b^{ih}_{ph}$, §7.3) → stock, the single negative-feedback loop. The output-gap forcing
$\alpha_{ph,y}=0$ is a standing **imposed** Blanchard–Kahn exception (it closes a
$ph^{gap}\!\to\!ih\!\to\!\hat y\!\to\!\Delta\ln P^H$ loop); the explicit $/100$ on the rate forcing is the
dimensional seam fix (the rate gap is percent-class, $\Delta\ln P^H$ fraction-class), so the rate leg
now contributes a sane sub-percent house-price response per 100bp rather than the absurd magnitudes that
the missing $/100$ once produced (the full general-equilibrium $ph^{gap}$ trough, accumulating through
the random-walk gap and the wealth/DSR feedbacks, is −1.25% @Q7; see §7.6). The EC *speed* $\lambda_{ph}$ is significant ($t=-4.29$): prices do mean-revert to the
fundamental trend, even where the Engle–Granger long-run income/rate loadings were not separately
identified on the 113-quarter sample.

The reverting target capitalises two slow forces:

$$ph^{eq}_t = \beta_{phy}\big(\widehat{wt}^H+\widehat{tr}^H+\widehat{prop}^H\big)_{t-1} + \beta_{phuc}\,uc^h_{gap,t-1} + \beta_{rent,ph}\,p^{Qdw}_{t-1} - \theta_{uc}\,uc^{trend}_{t-1} - \theta_{stamp}\,\tau^{stamp}_{gap,t-1}. \tag{7.6}$$

Here the three income terms are the household real-income gaps that also drive consumption:
$\widehat{wt}^H$ (wage income), $\widehat{tr}^H$ (transfer income), and $\widehat{prop}^H$ (property
income). The cyclical income and user-cost legs and rent capitalisation are **retired** ($\beta_{phy}=\beta_{phuc}=\beta_{rent,ph}=0$; not AU-identified / BK-unsafe). Two levels loadings are live: the
slow real-user-cost trend ($-\theta_{uc}\,uc^{trend}$ — a falling trend real rate raises the price-rent
ratio), and the **stamp-duty capitalisation** $-\theta_{stamp}\,\tau^{stamp}_{gap}$, an
ECB user-cost-of-ownership route by which a higher transaction tax lowers the equilibrium price. The
capitalisation strength $\theta_{stamp}=2.0$ is **calibrated** to roughly a 2% lower price target per
1pp of duty. The composite user cost that drives $uc^{trend}$ is the standard real cost of ownership,

$$uc^h_{gap}=\frac{i^{LH}-i^{LH}_{ss}}{100}-\frac{\tilde\pi^{au}}{100}+\tau^{prop}_{gap}-c^{eg}_h\,\Delta\ln P^H_{-1}, \tag{7.7}$$

mortgage-rate gap minus expected inflation plus property tax minus expected capital gain ($c^{eg}_h=0.548$, $t=2.53$, estimated), with $uc^{trend}$ its slow ($\rho_{uc,tr}=0.95$) accumulator.

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Price momentum | $\rho_{ph}$ | 0.5114 | 6.18 | 113 | estimated | `results_housing_demand_pressure.txt` |
| Real-rate forcing | $\alpha_{ph,r}$ | −0.8253 | −2.85 | 113 | estimated | `results_housing_capgains.txt` |
| EC speed to trend | $\lambda_{ph}$ | 0.1840 | −4.29 | 113 | estimated | `results_houseprice_ecm.txt` |
| Demand-pressure loading | $\alpha_{ph,hd}$ | 0.8547 | 2.21 | 113 | estimated | `results_housing_demand_pressure.txt` |
| Output-gap forcing | $\alpha_{ph,y}$ | 0.0 | — | — | imposed-0 (BK exception) | spec |
| Expected capital gain (user cost) | $c^{eg}_h$ | 0.5481 | 2.53 | 113 | estimated | `results_housing_capgains.txt` |
| User-cost-trend capitalisation | $\theta_{uc}$ | 4.0 | — | — | calibrated | spec |
| Stamp-duty capitalisation | $\theta_{stamp}$ | 2.0 | — | — | calibrated | spec |
| Trend user-cost persistence | $\rho_{uc,tr}$ | 0.95 | — | — | calibrated | spec |
| Cyclical / rent $ph^{eq}$ legs | $\beta_{phy},\beta_{phuc},\beta_{rent,ph}$ | 0.0 | — | — | retired (not AU-identified) | spec |

Table 7.2: House-price law and fundamentals target.

A switch of the rate forcing from the policy rate to the mortgage rate $i^{LH}$ was tested and
**rejected** (the policy rate fits better on every statistic, $R^2$ 0.361 vs 0.347; house prices respond
to rate *news* faster than the mortgage stock reprices, and the $i^{LH}$ cash-flow channel already runs
through DSR → consumption, §7.5).

### 7.3 Housing investment: target, PAC level law, and deflator ECM

The realised housing-investment target keeps the FR-BDF/wp1044 E-SAT form but is re-anchored to fix the
dwelling-capital-chasing overshoot of earlier drafts:

$$\widehat{ih}_t = \rho_{ih,aux}\,\widehat{ih}_{t-1} + a_{ih,y}\,\ln Leff^{cyc}_{t-1} + a_{ih,i}\,\frac{\tilde\imath_{t-1}}{100} + a_{ih,\pi}\,\frac{\tilde\pi^{au}_{t-1}}{100} + a_{ih,u}\,\tilde u_{t-1} + a_{ih,uc}\,uc^h_{gap,t-1} + \varepsilon^{var,ih}_t. \tag{7.8}$$

The income leg reads the **exogenous** effective-labour trend $\ln Leff^{cyc}$ with a unit elasticity
($a_{ih,y}=1-\rho_{ih,aux}=0.301$, **imposed** as the theory target), *not* the capital-inclusive
aggregate potential — so housing investment no longer chases its own dwelling capital (the source of the
old $+1.43$ overshoot). The rate pair is the real-rate restriction $a_{ih,i}=-a_{ih,\pi}=-0.3132$
(estimated), carried with an explicit $/100$ class seam; the unemployment and user-cost-LEVEL legs are
retired ($a_{ih,u}=a_{ih,uc}=0$, not identified).

The short-run level law is a second-order PAC error-correcting toward (7.8):

$$\begin{aligned}
\Delta\ln I^{H}_t = {}& b^{ih}_0\,(\widehat{ih}_{t-1}-\ln I^H_{t-1}) + b^{ih}_1\,\Delta\ln I^H_{t-1} + b^{ih}_2\,\Delta\ln I^H_{t-2} + \mathrm{PAC}^{ih}_t + b^{ih}_3\,\hat y^{au}_t \\
& + b^{ih}_{ph}\Big(ph^{gap}_{t-1}-\tfrac{p^{IH}_{t-1}-p^C_{t-1}}{100}\Big) + c_{eg}\,\Delta\ln P^H_{t-1} + \kappa_{ih,pop}\,\Delta\ln\overline{pop}_t + \varepsilon^{ih}_t,
\end{aligned} \tag{7.9}$$

where the production (REGIME ≠ 1) PAC is the FR-BDF growth-neutral form
$\mathrm{PAC}^{ih}=\kappa_{pac,ih}\,(\ln Leff^{cyc}_{t-1}-\widehat{ih}_{t-1})\to 0$ in the long run, with
$\kappa_{pac,ih}\approx0.179$ derived from $b^{ih}_0$, $\rho$ and $\beta_{pac}$; the full-MCE regime
(REGIME=1) instead carries the forward MCE-PAC
$\mathrm{PAC}^{ih}=(1-b^{ih}_0)\beta_{pac}\,\mathrm{PAC}^{ih}_{t+1}+b^{ih}_0(\widehat{ih}-\widehat{ih}_{-1})$.
Three behavioural additions sit on top of the bare PAC: a **Tobin-Q price-to-construction-cost** term
$b^{ih}_{ph}$ on the RPPI-versus-dwelling-IPD margin (the CPI deflators cancel in the ratio, so the
regressor isolates price relative to building cost — it identifies better than the price-only variant,
$R^2$ 0.144 vs 0.134, and resolves the 2021–24 episode where prices rose but costs rose faster);
**adaptive expected capital gains** $c_{eg}$ on lagged real price growth; and a **unit population
pass-through** $\kappa_{ih,pop}\,\Delta\ln\overline{pop}$, the demand-side counterpart to $hd^{gap}$.

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Target persistence | $\rho_{ih,aux}$ | 0.699 | — | — | estimated (90% CI [0.60,0.80]) | spec |
| Income leg (unit elastic) | $a_{ih,y}$ | 0.3010 | — | — | imposed-theory ($=1-\rho$) | spec |
| Real-rate pair | $a_{ih,i}=-a_{ih,\pi}$ | −0.3132 | — | — | estimated | spec |
| ECM speed | $b^{ih}_0$ | 0.2974 | 3.88 | 70 | estimated (SA-data; re-transcribed 2026-07-03) | `results_housing_inv.txt` |
| $\Delta\ln I^H$ lag | $b^{ih}_1$ | 0.0609 | 0.49 | 70 | estimated (insig.; re-transcribed 2026-07-03) | `results_housing_inv.txt` |
| $\Delta\ln I^H$ lag-2 | $b^{ih}_2$ | 0 | — | — | imposed-0 (not identified) | spec |
| Output-gap accelerator | $b^{ih}_3$ | 0.2179 | [GT?] | 70 | imposed (right-signed; near the OLS $\beta_2$) | `au_pac.mod` (b3_ih); est. $\beta_2$ 0.6066/$t$ 1.21, `results_housing_inv.txt` |
| Tobin-Q price-to-cost | $b^{ih}_{ph}$ | 0.0778 | 0.62 | 113 | estimated (joint w/ $c_{eg}$) | `results_housing_capgains.txt` |
| Adaptive capital gains | $c_{eg}$ | 0.5481 | 2.53 | 113 | estimated | `results_housing_capgains.txt` |
| Population pass-through | $\kappa_{ih,pop}$ | 1.0 | — | — | imposed-theory (unit) | spec |
| Growth-neutral PAC gain | $\kappa_{pac,ih}$ | $\approx$0.179 | — | — | derived | spec |

Table 7.3: Housing-investment target and short-run PAC coefficients.

The 2026-06-22 re-estimation onto seasonally adjusted ABS dwelling-investment volumes lowered the ECM
speed from $b^{ih}_0=0.60$ to **0.2974** ($t=3.88$; 0.3165 pre the 2026-07-03 re-transcription) and
re-signed the contemporaneous output-gap accelerator from the old draft's $-0.07$ to right-signed and
positive: the free OLS coefficient on the $\Delta y-\tilde y$ regressor is $\beta_2=0.6066$ ($t=1.21$,
insignificant, $N=70$; `results_housing_inv.txt`), and the live model carries the more
conservative imposed $b^{ih}_3=0.2179$ (right-signed, still small). The faster-ECM pattern relative to
wp1044 ($b^{ih}_0=0.12$) is common across AU blocks;
the AU OLS values are written back verbatim under the model's OLS-over-calibration rule, safely here
because the housing E-SAT belief-vector is invariant to the $b^{ih}_0/b^{ih}_1$ change so the projection
stays self-consistent and Blanchard–Kahn holds. The previous draft's Table reporting
$b^{ih}_0=0.5996$, $b^{ih}_1=0.3539$, $b^{ih}_3=-0.0723$, $\chi=0.3293$, $R^2=0.5016$ is **stale**.

**The housing-investment deflator** error-corrects toward a composite of the domestic VA price and the
FX-bearing import-price level (mirroring the business-investment deflator port):

$$\pi^{IH}_t=\rho_{pih}\pi^{IH}_{t-1}+\alpha_{pih}\pi^Q_t+\beta_{pih,m}\pi^M_t+(1-\rho_{pih}-\alpha_{pih}-\beta_{pih,m})\bar\pi^{au}_t+b^{ECM}_{pih}(p^{IH*}_{t-1}-p^{IH}_{t-1})+\varepsilon^{pih}_t, \tag{7.10}$$

$$p^{IH*}_t=\omega_{pih}\,pQ^{nm}_t+(1-\omega_{pih})\,p^M_t. \tag{7.11}$$

Because Australian dwellings are domestically produced, the estimated VA-price share is
$\omega_{pih}=0.9626$ ($t=107$, $N=184$) — far above the wp1044-anchored 0.17 of earlier drafts —
leaving only $(1-\omega_{pih})=0.037$ on the import-price level. The import-price level $p^{M,level}$ is
a random-walk accumulator carried **off** the gap manifold and driven by the orthogonal permanent
FX/commodity shocks, so a *permanent* depreciation still passes into dwelling-investment prices with no
re-pointing of the housing block — the same automatic inheritance carries $\pi^{IB}$ via $p^{M,level}$ —
but the dwelling-specific FX channel is now small. The direct pass-throughs $\alpha_{pih}=-0.055$,
$\beta_{pih,m}=-0.019$ and the EC speed $b^{ECM}_{pih}=0.008$ ($t=1.38$, weak) are AU-estimated, small,
and insignificant. Since $\pi^{IH}$/$\ln I^H$ feed no model dynamics, (7.10)–(7.11) are report-only and
bit-identical for the gap manifold.

### 7.4 Stamp duty, ownership-transfer costs, and housing turnover

Stamp duty is a pure exogenous **policy lever** with no automatic-stabiliser term (unlike the
GST/PAYG/CIT instruments of §14),

$$\tau^{stamp}_{gap,t}=\rho_{\tau stamp}\,\tau^{stamp}_{gap,t-1}+\varepsilon^{stamp}_t,\qquad \rho_{\tau stamp}=0.95. \tag{7.12}$$

It reaches the economy two ways: capitalisation into the price target ($-\theta_{stamp}$ in (7.6)) and
the **lock-in** into turnover. Real ownership-transfer costs (OTC) — about 1.8% of GDP, roughly a third
of dwelling investment, and previously omitted — ride on dwelling investment via the PEER-A template
$iotc=\xi_{iotc}\,\ln I^H$ with $\xi_{iotc}=0.32$ (calibrated, ABS 5206 A2304099V/A2304098T). PEER-A is
the only reference model that carves OTC out as a separate line.

Housing turnover is the single hinge of the transaction block:

$$to^{gap}_t=\rho_{to}\,to^{gap}_{t-1}+a_{to,ph}\,\Delta\ln P^H_{t-1}-a_{to,stamp}\,\tau^{stamp}_{gap,t-1}-a_{to,r}\,\frac{\tilde\imath_{t-1}}{100}+\varepsilon^{to}_t. \tag{7.13}$$

Transactions rise with price momentum and fall with both stamp duty (the lock-in effect) and the policy
rate (affordability). Turnover is the SINGLE driver of both new mortgage lending (→ leverage, §7.5) and
ownership-transfer costs, so a stamp-duty rise produces one coherent contraction in {transactions, new
debt, OTC}. The turnover loadings are all **calibrated** — there is no AU housing-transactions series in
the repository (the estimation script flags ABS 5601 "Lending Indicators" as the data gap), and
$a_{to,stamp}=1.5$ rests on a stamp-duty lock-in elasticity rather than a time series.[^stampcal]

[^stampcal]: The lock-in loading $a_{to,stamp}=1.5$ is a conservative calibration anchor, set to a
    Treasury-style stamp-duty transactions elasticity, not read from a fitted regression: the model
    lacks the state stamp-duty collections and property-transfer volumes (ABS 5601 new-loan
    commitments / CoreLogic turnover) needed to estimate it, which the turnover/leverage estimation
    scripts flag explicitly as the outstanding data gap. It is therefore reported as calibrated and
    treated in §7.7 as one of the least-anchored parameters of the block.

| Coef. | Symbol | Value | Status | Source |
|---|---|---|---|---|
| Stamp-duty gap persistence | $\rho_{\tau stamp}$ | 0.95 | calibrated (policy-durable) | spec |
| OTC / dwelling-investment ratio | $\xi_{iotc}$ | 0.32 | calibrated (ABS 5206; PEER-A) | spec |
| Turnover-gap persistence | $\rho_{to}$ | 0.75 | calibrated (no ABS 5601 data) | spec |
| Turnover ← price momentum | $a_{to,ph}$ | 0.50 | calibrated | spec |
| Turnover ← stamp duty (lock-in) | $a_{to,stamp}$ | 1.50 | calibrated (Treasury micro) | spec |
| Turnover ← policy rate | $a_{to,r}$ | 0.50 | calibrated | spec |

Table 7.4: Stamp duty, OTC, and turnover.

### 7.5 The credit block: leverage, debt service, and net-equity wealth

New lending equals turnover times loan-to-value, so endogenous mortgage **leverage** builds primarily
through turnover:

$$d2y^{gap}_t=\rho_{d2y}\,d2y^{gap}_{t-1}+a_{d2y,to}\,to^{gap}_{t-1}+\varepsilon^{d2y}_t. \tag{7.14}$$

The persistence $\rho_{d2y}=0.68$ is estimated (Hamilton-filtered RBA E2 debt-to-income, $t=10.1$). The
direct price→leverage shortcut $\kappa_{d2y,ph}\,ph^{gap}$ is **retired-but-declared**: its estimate is
weak and detrend-fragile (long-run loading 0.28, insignificant under HP filtering), and routing leverage
through turnover keeps the block mean-reverting and BK-safe. Leverage feeds the household
**debt-service-ratio**, the AU-specific variable-rate cash-flow channel:

$$DSR^{gap}_t=\rho_{DSR}\,DSR^{gap}_{t-1}+(1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t-i^{LH}_{ss})+\kappa_{dsr,d2y}\,d2y^{gap}_t+\varepsilon^{DSR}_t. \tag{7.15}$$

The long-run slope $d2y_{ss}=5.91$ pp per %/q ($\gamma=4.20$, $t=8.48$, estimated) implies an annual
debt-to-income of **1.48** — exactly the raw-series mean, and inside the RBA E2 range of 1.4–1.9 — so a
sustained 100bp rise lifts the DSR by 1.48pp of income. The previous draft's persistence of 0.864 was
the mortgage *rate's* persistence; once the rate regressor enters, the genuine DSR-gap persistence is
$\rho_{DSR}=0.29$ ($t=3.79$). The new $\kappa_{dsr,d2y}\,d2y^{gap}$ term — the endogenous-leverage
LEVEL effect, absent from the old DSR equation — adds a debt-stock channel on top of the rate channel.
The asset side is netted by a deposit-interest-income gap $dep\_inc\_gap$ (saver gain) with a saver MPC
$\alpha_{dep}=0.05$ below the borrower drain $\alpha_{DSR}=-0.10$.

Net household wealth is housing equity **net of mortgage debt**, plus financial wealth:

$$wealth^{gap}_t=\rho_w\,wealth^{gap}_{t-1}+(1-\rho_w)\big(\kappa_{ph}\,ph^{gap}_{t-1}-\kappa_{debt}\,d2y^{gap}_{t-1}+\kappa_{fw}\,fwstock^{gap}_{t-1}+\kappa_{nfa}\,nfa^{gdp}_{t-1}\big). \tag{7.16}$$

The net-equity term $-\kappa_{debt}\,d2y^{gap}$ with $\kappa_{debt}=0.3$ (calibrated; debt $\approx$ 30% of
housing value) is new: debt-financed booms raise net wealth less, and a debt overhang reduces it. The
external NFA leg stays off ($\kappa_{nfa}=0$, reversion-unsafe and AU-rejected; the faithful ECB-MC
external channel is the indirect property-income route). The two live routes by which the housing/credit
block reaches GDP are then through consumption: the DSR/deposit cash-flow **into the live short-run
consumption PAC** (moved from the reporting trend on 2026-07-03, deep-review M1),
$\Delta\ln C^{lev}\supset\alpha_{DSR}\,\Delta DSR^{gap}/100+\alpha_{dep}\,\Delta dep\_inc^{gap}/100$,
and the net-wealth gap into the long-run consumption target $c\_hat$ via the housing-wealth MPC
$a_{c,w}=0.05$ (effective long-run $\approx$ 0.12; weakly identified, RBA wealth-MPC anchor).

| Coef. | Symbol | Value | t | N | Status | Source |
|---|---|---|---:|---:|---|---|
| Leverage persistence | $\rho_{d2y}$ | 0.68 | 10.1 | — | estimated (Hamilton, RBA E2) | spec |
| Leverage ← turnover | $a_{d2y,to}$ | 0.10 | — | — | calibrated (no turnover data) | spec |
| Direct price→leverage | $\kappa_{d2y,ph}$ | 0.09 | 2.0 | — | retired-but-declared | spec |
| DSR persistence | $\rho_{DSR}$ | 0.2897 | 3.79 | 128 | estimated | `results_dsr_endogenous.txt` |
| DSR long-run slope | $d2y_{ss}$ | 5.910 | 8.48 | 128 | estimated ($\gamma=4.20$) | `results_dsr_endogenous.txt` |
| DSR ← leverage LEVEL | $\kappa_{dsr,d2y}$ | 0.05 | — | — | calibrated | spec |
| $\Delta DSR$ → consumption | $\alpha_{DSR}$ | −0.1006 | −0.38 | 122 | estimated (insig., right-signed) | `results_dsr_endogenous.txt` |
| $\Delta$deposit-income → C | $\alpha_{dep}$ | 0.05 | — | — | calibrated (saver MPC < borrower) | spec |
| Wealth-stock smoothing | $\rho_w$ | 0.90 | — | — | calibrated | spec |
| Housing weight | $\kappa_{ph}$ | 1.00 | — | — | calibrated | spec |
| **Net-equity (debt) weight** | $\kappa_{debt}$ | **0.3** | — | — | calibrated | spec |
| Financial-wealth weight | $\kappa_{fw}$ | 0.50 | — | — | calibrated | spec |
| External (NFA) weight | $\kappa_{nfa}$ | 0.00 | — | — | retired-OFF | spec |
| Housing-wealth MPC | $a_{c,w}$ | 0.05 | — | — | calibrated (weakly identified) | spec |

Table 7.5: Credit/transaction block and net-wealth composite.

**The mortgage rate** that closes the cash-flow chain is re-anchored on the cash rate rather than the
long rate. It smooths toward a blended anchor of the cash rate $i^{au}$ and the 10-year rate $i^{10Y}$,
plus a fixed margin,

$$i^{LH}_t=\rho_{LH}\,i^{LH}_{t-1}+(1-\rho_{LH})\big(\omega_{LH}\,i^{au}_t+(1-\omega_{LH})\,i^{10Y}_t+spread_{LH}\big)+\varepsilon^{LH}_t, \tag{7.17}$$

with the cash-rate share $\omega_{LH}=0.883$ ($t=3.21$, against the 10-year leg's $t=0.50$),
smoothing $\rho_{LH}=0.800$ ($t=20.65$), and a margin $spread_{LH}=0.685$ %/q ($\approx2.7\%$ annual),
all **estimated** ($R^2=0.949$, $N=127$; `results_mortgage_anchor.txt`). Australian mortgages are
predominantly variable-rate and reprice off the cash rate; the earlier 10-year-only anchor left the
cash-flow channel structurally broken (a 100bp tightening moved $i^{LH}$ by $\approx0.001$), whereas the
re-anchored estimate moves it by about $+0.15$ — the first link of the DSR chain.

> **Provenance note ($\kappa_{debt}$ collision).** The net-equity weight reuses the name
> $\kappa_{debt}$ that the fiscal debt-stabilising transfer rule (§14) also carried. Both were assigned,
> and the later assignment silently won, so the live value was **0.3 for both** the wealth composite and
> the (report-only) fiscal transfer rule — the earlier statement of 0.05 is stale. The 2026-06-28
> re-pin resolved this by renaming the fiscal speed $\kappa_{debt,fiscal}=0.05$ (a distinct parameter,
> adding one to the parameter count); because the fiscal block is report-only, all headline IRFs are
> bit-identical. The housing
> net-equity weight remains $\kappa_{debt}=0.3$.

### 7.6 Signature dynamics

The block's load-bearing live arc is house price → net wealth → consumption → GDP, with the credit
sub-block carrying the policy levers. All figures below are peaks (over Q1–Q40) from the production-VAR
regime — VAR (REGIME=0), the backward-looking production configuration — as re-pinned in the
supplementary IRF batch (`repin_supp_report.txt`); quantities and gaps are in percent (×100), rates in
%/q, and each shock's size is stated with it.

**House-price shock** (1 s.d. $\varepsilon^{ph}=0.01624$): $ph^{gap}$ +2.16% @Q2 → $wealth^{gap}$
+0.659% @Q6 → $\ln C$ +0.208% @Q9 → $\ln Q$ +0.0713% @Q4, with housing investment growth
$\Delta\ln i^H$ +1.03% @Q2. This is the +0.659% → +0.208% → +0.0713% (net wealth → consumption → GDP)
wealth-effect signature: a sizeable price gap, a modest net-wealth response (damped by smoothing and the
debt subtraction), and a small but coherent GDP gain through the consumption MPC.

**+1pp stamp duty** (target $\varepsilon^{stamp}=0.01$): $ph^{gap}$ **−1.72% @Q8**, $wealth^{gap}$
−0.736% @Q15, $\ln C$ **−0.372% @Q24**, turnover $to^{gap}$ −4.69% @Q8, leverage $d2y^{gap}$
−1.33% @Q11, $\ln I^H$ −0.797% @Q7, $\Delta\ln i^H$ −0.273% @Q5. The capitalisation route (7.6) lowers
the price target by about 1.7%, which feeds net wealth and then consumption; the lock-in route (7.13)
drives the larger transaction and new-lending contractions. This is the headline policy signature:
**+1pp duty → house −1.7%, C −0.37%**.

**Financial-wealth shock** (1 s.d. $\varepsilon^{fw}=0.02$): $wealth^{gap}$ +0.271% @Q7, $\ln C$
+0.0355% @Q19, $\ln Q$ +0.00739% @Q12 — small, the financial leg carrying half the housing weight.
**Leverage shock** (1 s.d. $\varepsilon^{d2y}=0.5$): $wealth^{gap}$ −3.03% @Q6 (the net-equity channel),
$\ln C$ −0.351% @Q17, $\ln Q$ −0.0805% @Q11. **Turnover shock** (1 s.d. $\varepsilon^{to}=0.5$):
$wealth^{gap}$ −0.991% @Q10, $\ln C$ −0.132% @Q21 — order-1 and modest.

**Under the headline 100bp monetary tightening** (policy shock $\varepsilon^{i}=0.25$) the housing block
moves early and large in its own units while contributing modestly to the aggregate (VAR (REGIME=0,
production) output-gap trough −0.339% @Q7): house prices $ph^{gap}$ trough at −1.25% @Q7, net wealth
$wealth^{gap}$ −0.809% @Q15, turnover $to^{gap}$ −0.699% @Q7, leverage $d2y^{gap}$ −0.181% @Q9, and
housing-investment growth $\Delta\ln i^H$ −0.229% @Q4. All revert toward zero over the long horizon,
consistent with long-run money neutrality; housing remains the early-moving, rate-sensitive expenditure
component, leading business investment.

### 7.7 Limitations

The honest reading of this block is that it is structurally rich but thinly identified on the
transaction side. The turnover and leverage-routing loadings ($\rho_{to}$, $a_{to,*}$, $a_{d2y,to}$,
$\kappa_{dsr,d2y}$) are calibrated for want of an AU housing-transactions series; the stamp-duty
capitalisation $\theta_{stamp}$ and the net-equity weight $\kappa_{debt}$ are calibrated to plausible
shares rather than estimated; and the two consumption-facing channels — the DSR cash-flow loading
$\alpha_{DSR}$ ($t=-0.38$) and the housing-wealth MPC $a_{c,w}$ — are weak/weakly identified, so the
GDP feedbacks are deliberately small. What is firmly estimated is the dwelling capacity elasticity, the
house-price error-correction (speed and population pressure), the housing-investment ECM, the rent
pass-through, the DSR long-run slope, and the mortgage-rate cash-rate anchor. Among the reference
models, PEER-A is the closest comparator (Production of Rent, OTC carve-out, stamp-duty lock-in); no
reference carries mortgage turnover/MEW or a stamp-duty wealth-liquidity channel, so the
turnover-unified OTC↔leverage and DSR cash-flow block is best-in-class but correspondingly the
least-anchored part of AU-PAC.
