## 8. Business investment and the capital stock

### 8.1 Role in the model

Business investment is the rate-sensitive leg of aggregate demand and the flow that
accumulates the non-mining capital stock. In AU-PAC it is a **composite of two structurally
distinct legs**. The **non-mining-market** leg, the subject of this chapter, is a flexible
accelerator that error-corrects toward a CES user-cost target and reads a real, blended
weighted-average cost of capital (WACC); it is the only investment margin through which
monetary policy transmits to the desired capital stock. The **mining** leg is a thin,
no-PAC, rate-*insensitive* error-correction block driven by the commodity-price gap, covered
in the mining and commodity chapter (§4). Aggregate business investment is the share-weighted
sum of the two levels,

$$\ln IB^{lev}_t = w^{ib}_{nm}\,\ln IB^{nm}_t + w^{ib}_m\,\ln IB^{m}_t, \qquad w^{ib}_{nm}=0.79,\; w^{ib}_m=0.21 \tag{8.1}$$

where the mining flow share $w^{ib}_m=0.21$ is data-grounded (ABS 5204 Table 64, FY2022–23
mining share of non-dwelling GFCF, chain volume). Because the mining leg is rate-insensitive
($\sigma_{ibm}=0$: the estimated rate term is insignificant, t = 0.90, and its implied
elasticity is absurd and wrong-signed, so the term is dropped — see §4), the rate-insensitive
21% mining capex *damps* the aggregate investment response to monetary policy. This matches
the muted business-investment transmission found in AU DSGE models (RBA-DSGE, RDP 2015-07).

Two project-policy headlines define this block and are developed below: (i) the wp1044 PAC
restriction is **rejected on AU data**, even on a clean ex-mining series, so the deep
short-run parameters are the wp1044 calibration imported verbatim (the Option-1 fallback,
detailed in §8.3 and Appendix G); and (ii) the desired-investment target was re-anchored to
the **exogenous** effective-labour trend so that capital does not chase its own output
($k^*\!\to\!0$, so labour/TFP $\to$ GDP is exactly 1:1), and a Tobin's-Q **capital-stock
accelerator** was added to speed the otherwise very slow convergence the FR-BDF flow-target
structurally lacks.

### 8.2 The desired-investment target and the user cost

**Long-run target.** Desired non-mining investment is the CES capital-demand first-order
condition: the desired stock error-corrects to the **exogenous** effective-labour-supply
trend $\ell^{eff,cyc}$ minus the elasticity-weighted user cost. As a persistent state,

$$\widehat{ib}_t = \rho_{ib}\,\widehat{ib}_{t-1} + (1-\rho_{ib})\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\,\widehat{rKB}_{t-1}\bigr) + \varepsilon^{var,ib}_t \tag{8.2}$$

with target persistence $\rho_{ib}=0.694$ (estimated, E-SAT auxiliary) and the non-mining CES
substitution elasticity $\sigma_{nm}=0.5366$ (estimated on the AU labour FOC). Keying the
target off the *exogenous* labour trend — rather than the capital-inclusive potential
$\ln Q^N_{nm}$ used in pre-2026-06 drafts — pins $k^*=0$ and breaks the
capital$\to$output$\to$target loop, so a permanent labour-supply or TFP shock raises GDP
one-for-one (chapter §2). The belief-VAR aux shock $\varepsilon^{var,ib}$ is declared for the
companion but deliberately **not** shocked in production (to avoid double-counting; see §8.6).

**Live user cost.** The user cost entering the target is itself a persistent state driven by
the real-WACC user-cost *gap*, not the policy rate alone:

$$\widehat{rKB}_t = \rho_{rKB}\,\widehat{rKB}_{t-1} + a^{rKB}_{uc}\,\frac{uc^k_{gap,t-1}}{100} + \varepsilon^{var,rKB}_t \tag{8.3}$$

with $\rho_{rKB}=0.162$ (estimated) and the user-cost-gap loading $a^{rKB}_{uc}=60$
(calibrated). The $/100$ is the explicit percent$\to$fraction class seam: $uc^k$ is a
percent-class object (%/q) while $\widehat{rKB}$ is fraction-class.

The user cost itself is a Jorgenson real cost of capital in %/q,

$$uc^k_t = (wacc_t - \bar\pi^{au}_t) + 100\,\delta_K - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t} \tag{8.4}$$

— the real (Fisher-deflated) WACC plus depreciation ($\delta_K=0.0134$/q, PIM $\approx$
5.4%/yr, fraction$\to$%/q via $\times100$), minus a relative-price term (the
business-investment deflator $\pi^{IB}$ against the **ex-mining** domestic VA price
$\pi^{Q,dom}$, so a terms-of-trade windfall does not spuriously spike the user cost), plus
the corporate-income-tax wedge $\alpha_{CIT}\,\tau^{CIT}_{gap}$ ($\alpha_{CIT}=0.02$). The
user-cost gap $uc^k_{gap}=uc^k - uc^k_{ss}$ feeds $\widehat{rKB}$ in (8.3) and its change
$\Delta uc^k$ feeds the VA-price passthrough (§19). Equations (8.4) and the CIT wedge,
$\pi^{Q,dom}$ relative-price seam, and indirect routing through $\widehat{rKB}$ are all new
relative to the old paper's eq-27 form ($UC^K=WACC+\delta_K-(\pi^{IB}-\pi^Q)$ read directly
into the flow law against the *aggregate* VA price), which is now stale.

**Blended WACC.** The WACC is an explicit weighted average of the cost of equity, A-rated
firm loans, and BBB corporate bonds,

$$wacc_t = w_{COE}\,i^{COE}_t + w_{LB}\,i^{LB}_t + w_{BBB}\,i^{BBB}_t, \qquad w_{COE}=0.5,\, w_{LB}=0.3,\, w_{BBB}=0.2 \tag{8.5}$$

each leg a cash/long-rate blend plus a leverage-driven credit spread carrying the NFC
financial accelerator (chapter §14). This replaces the old paper's single reduced-form WACC:
the spreads now respond to corporate leverage, so an expansion that raises leverage widens
spreads, raises the WACC, and damps investment with a one-quarter lag.

### 8.3 Short-run dynamics: the PAC/ECM flow law

The non-mining business-investment level obeys an error-correction law with two own-lags, a
forward PAC expectation term, a contemporaneous non-mining output-gap accelerator, and the
capital-stock accelerator (§8.4):

$$\begin{aligned}
\Delta\ln IB^{nm}_t = {} & b_0\bigl(\widehat{ib}_{t-1}-\ln IB^{nm}_{t-1}\bigr) + b_1\,\Delta\ln IB^{nm}_{t-1} + b_2\,\Delta\ln IB^{nm}_{t-2} \\
 & + \mathrm{PAC}^{ib,nm}_t + b_3\,\hat y^{nm}_t + \lambda_{kacc}\bigl[(\ell^{eff}_{t-1}+\lambda^N_{t-1}) - k^{nm}_{t-1}\bigr] + \varepsilon^{ib,nm}_t
\end{aligned} \tag{8.6}$$

The PAC expectation is the FR-BDF growth-neutral form — a discounted expected target-growth
term that vanishes in the long run as $\widehat{ib}$ converges to its persistent driver
$X=(\ell^{eff,cyc}-\sigma_{nm}\widehat{rKB})$, so investment converges and $k^*=0$:

$$\mathrm{PAC}^{ib,nm}_t = \kappa^{pac}_{ib}\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\widehat{rKB}_{t-1} - \widehat{ib}_{t-1}\bigr), \qquad \kappa^{pac}_{ib}=0.0763 \tag{8.7}$$

This term is backward-looking (no forward jumper), so it is compatible with the production
VAR (REGIME 0) and HYBRID (REGIME 2) regimes; the full-MCE (REGIME 1) branch replaces it with
a hand-rolled $m{=}1$ forward recursion. The chain coefficient
$\kappa^{pac}_{ib}=b_0(1-\rho_{ib})/[1-(1-b_0)\beta_{pac}\rho_{ib}]=0.0763$ is *derived* from
$b_0,\rho_{ib},\beta_{pac}$.

**Estimation and the AU PAC rejection.** The deep parameters $(b_0,b_1,b_2,b_3,\omega)$ are
the wp1044 calibration imported verbatim, because the strict-PAC restriction is *rejected* on
AU data. Table 8.1 contrasts the wp1044 calibration used in production against the AU
iterative-OLS estimate on a genuine **ex-mining** GFCF series.

**Table 8.1 — Non-mining business-investment short-run coefficients: wp1044 calibration (used in production) vs AU iterative-OLS (rejected)**

| Coefficient | wp1044 (USED IN PRODUCTION) | AU ex-mining OLS | t | Status / source |
|---|---|---|---|---|
| $b_0$ — ECM speed on $(\widehat{ib}-\ln IB^{nm})$ | **0.096** | 1.606 (SE 0.346) — explosive | 4.64 | wp1044-CALIBRATED; `results_business_inv_nm.txt` |
| $b_1$ — $\Delta\ln IB^{nm}$ lag 1 | **0.33** | 0.830 (SE 0.365) — explosive | 2.27 | wp1044-CALIBRATED |
| $b_2$ — $\Delta\ln IB^{nm}$ lag 2 | **0.11** | 0.561 (SE 0.335) | 1.68 | wp1044-CALIBRATED |
| $b_3$ — non-mining gap accelerator (on $\hat y^{nm}$) | **0.69** | −0.828 (SE 1.431) — wrong-signed, insig. | −0.58 | wp1044-CALIBRATED |
| $\omega_{ib}$ — PAC weight | **0.35** | 0.35 | — | wp1044-CALIBRATED |
| $\chi$ — PAC root | — | 0.5921 | — | (no valid restriction) |
| $\sigma$ — CES elasticity | $\sigma_{nm}=0.5366$ | 0.5366 | — | ESTIMATED (AU labour-FOC) |
| **$R^2$** | **0.83 (wp1044, FR data)** | **0.18** ($N=121$) | — | — |

On the ex-mining series the AU fit is $R^2=0.18$; the demand accelerator $b_3$ is statistically
insignificant *and wrong-signed* (t = −0.58); and the ECM-speed and AR coefficients hit their
explosive bounds ($b_0=1.61$, $b_1=0.83$). No valid PAC restriction survives. The aggregate
total-GFCF series is weaker still ($R^2\approx0.09$, $b_3$ insignificant, no valid $\chi$ root;
`results_business_inv.txt`, $N=120$). The verdict in the results file is explicit: "non-mining
REJECTS too $\to$ wp1044 Option-1 calibration is the correct fallback." The decisive point —
sharper than the single-sector draft could state — is that the rejection is **not** an
artefact of bolting rate-insensitive mining capex onto a services FOC: the rejection survives
re-estimation on the clean ex-mining series. The full diagnostic (the eleven specification
variants, the killer free-OLS lead-coefficient $\mathrm{PV}(\Delta\hat q)=-5.03$ against the
imposed +1, and the rejection of the terms-of-trade-augmented Option-2 target) is in
Appendix G. The interpretation is the standard small-open-economy response when local data
identify a block poorly: import the deep parameters from a larger, better-identified economy
(France) and let the country-specific dynamics enter through the surrounding model, the AU
shock variances, the AU-estimated E-SAT belief VAR, and the GDP/demand identity.

### 8.4 The Tobin's-Q capital-stock accelerator

The pure FR-BDF flow-target structure converges to the balanced-growth-path capital stock
very slowly: with depreciation-plus-growth $\delta_K+g_y/100\approx 0.021$/q and a weak
output-gap accelerator, the empirical non-mining-capital half-life is about **7 years**
(FR-BDF documents $\sim$40-year convergence as a consequence of its flow-target). Among the
reference models, only **PEER-A** converges materially faster, through a Tobin's-Q
capital-stock-gap term $a_4(q-1)$. AU-PAC adopts that mechanism (2026-06-25) as the final
term in (8.6),

$$\lambda_{kacc}\bigl[(\ell^{eff}_{t-1}+\lambda^N_{t-1}) - k^{nm}_{t-1}\bigr], \qquad \lambda_{kacc}=0.05 \tag{8.8}$$

— investment is pushed up when the **desired** capital stock (the exogenous
$\ell^{eff}+\lambda^N$, labour input plus labour-augmenting efficiency) exceeds the actual
non-mining capital stock $k^{nm}$. The accelerator is keyed off *exogenous* desired capital,
so the gap is zero at steady state, it adds **no** self-reinforcement, and it preserves the
1:1 TFP/labour$\to$GDP property of §8.2. It speeds convergence: the non-mining-capital
half-life falls from $\sim$7.2 years to $\sim$5.2 years. The coefficient is
**calibrated small** ($\lambda_{kacc}=0.05$): in the nesting estimation the capital-gap term
is right-signed but imprecise/insignificant, so the data weakly identify it and it is set
small rather than written back. This is the single biggest addition relative to the old
paper, whose investment ECM had no such term.

**Capital stock.** The accelerator's actual stock is the non-mining slice of the aggregate
capital stock built by the perpetual-inventory law,

$$k^{nm}_t = k^{nm}_{t-1} + \Delta k^{nm}_t + g_y \tag{8.9}$$

with $k^{nm}$ trending at $g_y$ (the K/Y ratio constant on the BGP), $\Delta k^{nm}$ the
non-mining slice of aggregate capital growth, and the aggregate growth following the exact
log-linear perpetual-inventory recursion with $\delta_K=0.0134$/q. The non-mining CES capital
share is $\alpha_{nm}=0.35$.

> **Three structural assumptions (recap).** The block's behaviour rests on three choices made in
> §8.2–§8.4: **(i)** the desired-investment target keys off the *exogenous* effective-labour
> trend $\ell^{eff,cyc}$, not capital-inclusive potential; **(ii)** the Tobin's-Q accelerator is
> keyed off *exogenous* desired capital, so its gap is zero at steady state and it adds **no**
> self-reinforcement; and **(iii)** together these pin $k^*=0$, so a permanent labour-supply or
> TFP shock raises GDP one-for-one and capital never chases its own output. Every result below
> inherits these three properties.

### 8.5 Selected parameters

**Table 8.2 — Key business-investment parameters**

| Parameter | Value | Role | Status |
|---|---|---|---|
| $b_0,b_1,b_2,b_3$ | 0.096 / 0.33 / 0.11 / 0.69 | ECM speed, two own-lags, gap accelerator | wp1044-CALIBRATED (PAC rejected on AU) |
| $\omega_{ib}$ | 0.35 | PAC growth-neutrality weight | wp1044-CALIBRATED |
| $\kappa^{pac}_{ib}$ | 0.0763 | growth-neutral PAC gain | DERIVED |
| $\lambda_{kacc}$ | 0.05 | Tobin's-Q capital-stock accelerator speed | CALIBRATED (cap-gap right-signed but insig.) |
| $\sigma_{nm}$ | 0.5366 | non-mining CES elasticity (loads $\widehat{rKB}$) | ESTIMATED (CES) |
| $\rho_{ib}$ | 0.694 | $\widehat{ib}$ target persistence | ESTIMATED (E-SAT aux) |
| $\rho_{rKB}$ | 0.162 | $\widehat{rKB}$ persistence | ESTIMATED (E-SAT aux) |
| $a^{rKB}_{uc}$ | 60.0 | user-cost-gap loading on $\widehat{rKB}$ | CALIBRATED |
| $\delta_K$ | 0.0134 | non-mining capital depreciation (/q) | CALIBRATED (PIM $\approx$ 5.4%/yr) |
| $\alpha_{CIT}$ | 0.02 | CIT-wedge loading in $uc^k$ | CALIBRATED |
| $w_{COE}/w_{LB}/w_{BBB}$ | 0.5 / 0.3 / 0.2 | WACC funding-mix weights | CALIBRATED |
| $w^{ib}_{nm}/w^{ib}_m$ | 0.79 / 0.21 | non-mining / mining flow shares | CALIBRATED (ABS 5204 T64) |

In the Status column, **ESTIMATED (CES)** marks a parameter identified from the non-mining
capital-demand first-order condition on AU factor-share data ($\sigma_{nm}$), while
**ESTIMATED (E-SAT aux)** marks a persistence parameter estimated inside the auxiliary
belief-VAR (E-SAT) companion that supplies the model's expectation objects — the persistent
target and user-cost states $\widehat{ib}$ and $\widehat{rKB}$ in (8.2)–(8.3). **wp1044-CALIBRATED**
means the value is the wp1044 (FR-BDF) short-run coefficient imported verbatim after the strict
PAC restriction was rejected on AU data (§8.3).

The business-investment deflator $\pi^{IB}$ enters $uc^k$ through a small ECM whose own
error-correction term $\alpha_{pib}=-0.086$ is insignificant and wrong-signed; we retain it
for the relative-price term and disclose its weakness. The reporting-only object
$\Delta\ln IB^{*,bar}$ (the classic FR-BDF $\kappa_{ib,y}\hat y - \sigma\Delta\widehat{rKB}$
accelerator target) feeds no model dynamics and is gated off by $\lambda_{hyst}=0$, retaining
only the neutral user-cost term so the reported $\ln IB$ trend reverts; it is a vestige of the
old-paper target form, not the live target.

### 8.6 Shocks

The short-run ECM residual $\varepsilon^{ib,nm}$ has AU-estimated std 0.0272 (fraction class).
The belief-VAR aux shocks $\varepsilon^{var,ib}$ (target) and $\varepsilon^{var,rKB}$ (user
cost) are declared for the companion but deliberately **left out of the production shocks
block** to avoid double-counting the realized laws. The user-cost/WACC channel also responds
to the monetary, corporate-spread, term-premium and leverage shocks documented in the
monetary (§13) and financial-accelerator (§14) chapters.

### 8.7 Signature dynamics: the monetary investment IRF

All IRF magnitudes in this section are the **production-VAR** responses — REGIME = 0, the
purely backward-looking regime used to generate the model's headline dynamics — read from the
canonical peak pack `dynare/paper_irf_peaks.txt` (cross-checked against `check_bk_var_report.txt`
and `audit_monetary_report.txt`). Each is quoted with its shock size. Fraction-class variables
(growth rates, gaps, log-levels) are reported as a percent; percent-class variables (inflation,
rates) as "%/q".

Under the headline **100bp monetary tightening** (production VAR; policy-size impulse
$0.25/\sigma$, scale $\approx$ 2.26), business-investment *growth* $\Delta\ln i^B$ reaches its
most negative value of **−0.261% @Q4** — the rate-sensitive non-mining leg reading the
persistent real WACC while error-correcting toward a falling capital target, damped by the
rate-insensitive mining leg. This investment-growth trough sits close to (and slightly ahead
of) the aggregate output-gap trough of **−0.339% @Q7** ($\hat y^{au}$) and the real-GDP trough
of **−0.366% @Q8** ($\ln Q$; chapter §13). The AUD appreciates, with $s^{gap}$ peaking at
**−0.624% @Q6**. The user cost moves up on impact ($uc^k$ +0.073 %/q @Q1). All levels revert
to $\approx 0$ over the long horizon (the model is long-run money-neutral), so the investment
level reverts likewise — the accelerator simply gets it there faster.

Business investment is also the loudest single channel in the **commodity**, **cost-push** and
**term-premium** shocks. A **10% commodity boom** (production VAR, scale 1.54) lifts
$\Delta\ln i^B$ to **+0.669% @Q2** — the mining-capex impulse, now honestly muted after the
2026-06 coupling rescale removed the former $\times$100 units leak (the old "+35%" surge). A
**1pp cost-push shock** (the non-mining VA-price shock $\varepsilon^{pQ}_{nm}$; scale 1.43)
gives $\Delta\ln i^B$ **−1.586% @Q3** — the largest investment response in the battery, driven
by the jump in the real user cost and a depreciated AUD. A **100bp term-premium shock**
($\varepsilon^{tp}$; scale 5.00) gives $\Delta\ln i^B$ **−0.672% @Q5**, working through the
long-rate legs of the blended WACC (§8.2). A **1pp foreign-demand shock** (scale 0.90) lifts
$\Delta\ln i^B$ only **+0.031% @Q3** — mildly expansionary.

In stochastic moments (production VAR, $N=20{,}000$; `check_moments_report.txt`), the simulated
standard deviation of $\Delta\ln i^B$ is **1.09$\times$** the data (sim 4.56 vs data 4.19,
fraction class $\times$100) — squarely within the O(1) target band and reasonable for an
investment-growth series whose data variance is inflated by COVID and the mining-capex cycle.

The qualitative reading carries forward from the old paper: a *moderate*, rate-sensitive
non-mining leg plus a *damping* rate-insensitive mining leg, now with a faster (accelerator-
assisted) capital convergence. Only the magnitudes are refreshed, and the rejection of the
strict wp1044 PAC restriction — at both the aggregate and the clean non-mining level — remains
the block's defining empirical result.
