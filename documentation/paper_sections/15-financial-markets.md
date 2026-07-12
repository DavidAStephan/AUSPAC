## 15. Financial markets: term premium, WACC, and the accelerator

### 15.1 Role in the model

This chapter is the **price-of-finance chain** — the block that converts the RBA cash rate
$i^{au}$ into the cost of capital faced by firms and households, and that supplies the credit-cycle
amplification around it. It has four sub-blocks, each of which feeds a behavioural equation
documented elsewhere:

1. **The term structure.** A 10-year government yield $i^{10Y}$ is built as the present value of
   expected short rates plus a term premium $tp$. $i^{10Y}$ is the long-duration anchor for *every*
   other rate in the model — corporate, mortgage, deposit, and sectoral asset returns.
2. **The WACC decomposition.** Three funding sources (equity, A-rated bank loans, BBB bonds), each a
   blend of cash $i^{au}$ and long $i^{10Y}$ plus a spread, value-weighted into a weighted-average
   cost of capital $wacc$, then deflated to a real Jorgenson user cost $uc^k$. This is the principal
   monetary $\to$ business-investment transmission price (the user cost feeds the desired-capital FOC
   of §8).
3. **The NFC financial accelerator, re-specified as a *leverage* accelerator.** The corporate spreads
   no longer load on the (acyclical, wrong-signed) AU output gap; they load on a business-credit
   leverage gap that itself rises with the cycle. An expansion raises leverage, leverage widens
   spreads, spreads raise the WACC, and the WACC damps investment with a lag.
4. **The household debt-service ratio (DSR), endogenised**, with a matching asset-side deposit-income
   offset. The cash rate moves household debt service through the variable-rate mortgage; a symmetric
   deposit-income leg nets the borrower drain. Both feed the consumption growth target.

Three project-policy headlines define the block. First, the term structure runs the **Fix-C** design:
the belief present value $pv_i$ that anchors the long rate is a *monotone* AR(1) at persistence
$a_{1,i}=0.85$, and the UIP forward object $pv_{i,uip}$ is written in *normalised* discounted-average
form. This retired an earlier "detune" ($\lambda_{i,belief}=0.1$, kept defined only for compatibility)
and a second-lag ($a_{2,i}>0$) belief-rate law whose AR(2) reversal collapsed the long rate; §15.2
sets out the fix. Second, the NFC accelerator was **re-keyed off leverage** after AU corporate spreads
were found acyclical (indeed wrong-signed) on the output gap. Third, the household DSR was **made
endogenous** to the mortgage rate — closing the variable-rate cash-flow channel that AU monetary
policy runs through and that earlier drafts left structurally dead. We follow FR-BDF (Lemoine et al.
2019, eqs 95–100) for the term-structure/WACC architecture and the wp1044 update (Dubois et al. 2026,
§3.5.3, §3.7.3) for the leverage accelerator and household-credit block, implementing both on AU data.

Throughout, interest-rate and premium variables are **percent class** (×1, already in %/q); gaps and
the leverage/DSR objects are reported in percentage *points* (pp). All gap and premium variables are
zero at steady state; rates sit at their anchors.

### 15.2 The term structure and the term premium

**Long-rate core.** The 10-year yield is the expectations-hypothesis present value of expected future
short rates plus a term premium and a sovereign premium:

$$pv_{i,t} = (1-\kappa_{10})\,i^{au}_t + \kappa_{10}\,\mathrm{E}_t[pv_{i,t+1}] \tag{15.1}$$

$$i^{10Y}_t = pv_{i,t} + tp_t + cp^{gap}_t + \varepsilon^{10Y}_t \tag{15.2}$$

with the duration parameter $\kappa_{10}=0.97$ (calibrated, effective duration $\approx 10$ years). In
the production VAR regime (REGIME=0, the backward-looking default used for the headline IRFs) $pv_i$ is
the frozen belief-companion literal — the backward-VAR present value of the policy-rate path; in the
HYBRID (REGIME=2) and full-MCE (REGIME=1) regimes it is the forward recursion (15.1).
The sovereign/country premium $cp^{gap}$ (steady state zero, set in the fiscal block) is a *live*
addition relative to earlier drafts of this block, which omitted it.

**Fix-C: the belief rate and the UIP forward object.** The present value in (15.1) is only as
well-behaved as the *belief* path of the policy rate that feeds the backward regime. That belief rate
is a monotone AR(1),

$$b^{i}_{gap,t} = a_{1,i}\,b^{i}_{gap,t-1} + \alpha_{i}^{belief}\,b^{\pi}_{gap,t-1} - \beta_u^{belief}\,b^{u}_{gap,t} + \varepsilon^{i}_t, \qquad a_{1,i}=0.85 \tag{15.3}$$

with the second lag switched off ($a_{2,i}=0$, so the retained $b^{i}_{gap,lag}$ term is inert). An
earlier AR(2) specification put a reversal in the belief path, which — compounded through the present
value — collapsed the 10-year yield; Fix-C replaced it with the single, monotone $a_{1,i}=0.85$ decay.
The companion belief rate here responds to the **unemployment** gap contemporaneously (the triangular
$A_0$ of the ESAT belief-VAR) with $\beta_u^{belief}$, consistent with the Taylor-on-unemployment rule
of §12. In parallel, the forward UIP object used by the FX block is written in normalised form,

$$pv_{i,uip,t} = (1-\beta_{uip})\,\big[(i^{au}_t-\bar\imath)-(i^{us}_t-\bar\imath^{us})\big] + \beta_{uip}\,\mathrm{E}_t[pv_{i,uip,t+1}], \tag{15.4}$$

so that the $(1-\beta_{uip})$ prefactor makes $pv_{i,uip}$ a discounted-*average* rate differential
rather than an unscaled sum. The old $\lambda_{i,belief}=0.1$ detune and the claim that "$pv_{i,uip}$
collapsed" are retired: the parameter is kept defined only for backward compatibility and enters no
live equation.

**Term premium.** The premium mean-reverts to its steady state but now carries two additional legs — a
domestic cyclical leg and a US spillover:

$$tp_t = \rho_{tp}\,tp_{t-1} + (1-\rho_{tp})\,tp_{SS} + \beta_1^{tp}\,\hat y^{au}_{t-1} + \beta_2^{tp}\,ustp^{gap}_t + \varepsilon^{tp}_t \tag{15.5}$$

$$ustp^{gap}_t = \rho_{ustp}\,ustp^{gap}_{t-1} + \varepsilon^{ustp}_t \tag{15.6}$$

The premium persistence $\rho_{tp}=0.8807$ is **AU OLS** on the yield-curve proxy
$tp_t = i^{10Y}_t/4 - i^{au}_t$ (re-confirmed at $\hat\rho_{tp}=0.8662$, t = 20.6, $R^2=0.767$,
N = 131, 1993Q1–2025Q4; the calibrated 0.8807 was left unchanged), replacing the earlier near-unit-root
value of 0.98. The implied sample-mean spread is 0.177 %/q, but $tp_{SS}$ is left **calibrated at
0.30 %/q**: the term premium is latent relative to the observable yield-curve spread, and the sample
mean is recorded for a future steady-state recalibration rather than imposed. Both new legs vanish at
steady state, so $tp_{SS}$ — and the steady-state long rate
$i^{10Y}_{SS} = i_{SS} + tp_{SS} = 1.0491 + 0.30 = 1.349\%$ quarterly ($\approx 5.4\%$ annual) — are
preserved.

The two new legs are **calibrated/adopted**, not estimated: the cyclical loading $\beta_1^{tp}=1.0$ is
a D1 prior (the result file shipped 0.00; the leg was activated as a sign-checked follow-up), and the
US$\to$AU pass-through $\beta_2^{tp}=0.30$ with $\rho_{ustp}=0.90$ is adopted from the ACM 10-year
term-premium literature because there is no clean AU latent-TP series and FRED's ACMTP10 was
unreachable at estimation. We disclose these as calibration choices; a regression of $\Delta i^{10Y,AU}$
on $\Delta i^{10Y,US}$, and a direct estimate of $\rho_{ustp}$, are left for a future data refresh.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $a_{1,i}$ (belief-rate AR) | 0.85 | — | — | calibrated (Fix-C monotone; $a_{2,i}=0$) | spec |
| $\rho_{tp}$ | 0.8807 | 20.6 | 131 | estimated ($R^2=0.767$; re-confirm 0.8662) | `results_term_premium.txt` |
| $tp_{SS}$ | 0.30 %/q | — | — | calibrated (sample-mean 0.177 recorded) | `results_term_premium.txt` |
| $\beta_1^{tp}$ | 1.0 | — | — | calibrated (D1 prior; shipped 0.00, then activated) | spec |
| $\beta_2^{tp}$ | 0.30 | — | — | adopted (US$\to$AU TP pass-through) | `results_term_premium.txt` |
| $\rho_{ustp}$ | 0.90 | — | — | calibrated (ACM 10Y TP $\approx 0.85$–0.95) | `results_term_premium.txt` |
| $\kappa_{10}$ | 0.97 | — | — | calibrated (~10yr duration) | spec |

Table 15.1: Term-structure parameters.

### 15.3 The WACC decomposition and the real user cost

The cost of capital entering the business-investment FOC decomposes into three funding sources. The
AU-specific feature is that each leg is a **cash/long blend**, not the pure-long anchor of FR-BDF
(eq 98–100): Australian corporate funding is substantially variable-rate, so each anchor carries an
$\omega_j$ share of the cash rate alongside its long-rate share, plus a spread:

$$i^{j}_t = \omega_j\,i^{au}_t + (1-\omega_j)\,i^{10Y}_t + s^{j}_t, \qquad j\in\{COE,\,LB,\,BBB\} \tag{15.7}$$

$$wacc_t = w^{COE}\,i^{COE}_t + w^{LB}\,i^{LB,firms}_t + w^{BBB}\,i^{BBB}_t \tag{15.8}$$

The funding weights $w^{COE}=0.50$, $w^{LB}=0.30$, $w^{BBB}=0.20$ are FR-BDF eq-100 weights, retained
**calibrated** because AU corporate-finance-mix data are sparse pre-2000 (they match ABS 5232
corporate-funding share ranges). The cash-rate share of the bank-loan anchor is $\omega_{lb}=0.5188$,
carried in the live model. It is anchored on the RBA F5 large-business variable-rate anchor regression
$i^{LB,firms} = a_1 i^{LB,firms}_{-1} + a_2 i^{au} + a_3 i^{10Y}$ ($\hat a_2=0.2297$, $\hat a_3=0.2588$,
$R^2=0.98$, N = 106; `results_corp_rate_anchor.txt`), which implies a **regression cash share** of
$a_2/(a_2+a_3)=0.4702$. We use a slightly higher $\omega_{lb}=0.5188$ (a modest upward adjustment on
the regression point estimate, consistent with the variable-rate share of the AU large-business loan
book at the upper end of the F5 sample), and disclose that the live value exceeds the
regression-implied 0.4702; it is best read as **estimated-then-adjusted** rather than a raw point
estimate. The equity and BBB shares ($\omega_{coe}=0.15$, $\omega_{bbb}=0.10$) are calibrated
long-duration. The two
corporate-spread persistences are AU OLS from RBA F3 matched-maturity corporate-minus-government yields:
$\rho_{LB}=0.7997$ (t = 11.4, $R^2=0.63$, N = 79) and $\rho_{BBB}=0.7611$ (t = 10.2, $R^2=0.58$, N = 79);
the equity-spread persistence $\rho_{COE}=0.92$ is calibrated (no traded AU equity-risk-premium series),
and $s^{COE}$ is a pure AR(1).

| Component | $w_j$ | $\omega_j$ (cash share) | $s^j_{SS}$ | $\rho_j$ | Status of $\rho_j$ |
|---|---|---|---|---|---|
| Cost of equity ($i^{COE}$) | 0.50 | 0.15 | 0.80 %/q | 0.92 | calibrated |
| Bank lending ($i^{LB,firms}$) | 0.30 | 0.5188 | 0.25 %/q | 0.7997 | estimated (t = 11.4) |
| BBB bonds ($i^{BBB}$) | 0.20 | 0.10 | 0.05 %/q | 0.7611 | estimated (t = 10.2) |
| **WACC** | 1.00 | — | — | — | — |

Table 15.2: WACC composition (weights FR-BDF-imported; the two spread persistences AU-estimated;
`results_corp_rate_anchor.txt`, `results_nfc_accelerator.txt`). The bank-loan cash share
$\omega_{lb}=0.5188$ is the live value, a modest upward adjustment on the RBA F5 regression-implied
$a_2/(a_2+a_3)=0.4702$ (see text); $\omega_{coe}=0.15$, $\omega_{bbb}=0.10$ are calibrated
long-duration.

**The real user cost.** The WACC is Fisher-deflated and Jorgenson-adjusted into a real cost of capital
in %/q:

$$uc^k_t = (wacc_t - \bar\pi^{au}_t) + 100\,\delta_K - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t}, \qquad uc^{k}_{gap,t}=uc^k_t - uc^k_{SS} \tag{15.9}$$

with depreciation $\delta_K=0.0134$ (fraction/q; the $100\,\delta_K$ converts it to the percent class),
a corporate-tax wedge $\alpha_{CIT}\,\tau^{CIT}_{gap}$ ($\alpha_{CIT}=0.02$), and the anchor
$\bar\pi^{au}$ the trend CPI inflation. The relative-price term $-(\pi^{IB}-\pi^{Q,dom})$ uses the
**ex-mining** value-added deflator $\pi^{Q,dom}$, not the aggregate $\pi^Q$, so a terms-of-trade
windfall (which lifts the aggregate deflator through mining export prices) does not spuriously spike
the user cost. The stationary gap $uc^k_{gap}$ is what enters the desired capital stock, via the
business-investment auxiliary $\widehat{rKB}$ of §8 — making the WACC chain the load-bearing monetary
$\to$ business-investment price.

### 15.4 The NFC financial accelerator: a leverage, not output-gap, accelerator

**The economic problem.** Earlier drafts let the corporate spreads respond to the **domestic output
gap** via a $\kappa_{spread}<0$ accelerator. On AU data that channel is the *wrong sign* and
insignificant: a contemporaneous regression of either spread on the output gap delivers
$\kappa_{spread}\approx +0.07$ (t $\approx 1.7$ for the A-rated spread, t $\approx 0.9$ for BBB), with
$\mathrm{corr}(s^{BBB},\hat y)\approx +0.10$. AU corporate spreads are simply not driven by the domestic
cycle. The output-gap accelerator was therefore deprecated — the calibrated $\kappa_{spread,LB}=-0.05$
and $\kappa_{spread,BBB}=-0.03$ remain inert in the parameter file but enter no equation. This wrong-
signed finding is the load-bearing justification for the re-specification, and it should be read as a
genuine AU result rather than a modelling convenience.

**The re-specification.** The accelerator is re-keyed onto the **business-credit leverage gap**. A
latent leverage gap (RBA D2 business-credit-to-output, HP-detrended) is a cyclical AR(1):

$$lev^{nfc}_{gap,t} = \rho_{lev}\,lev^{nfc}_{gap,t-1} + \alpha_{lev,y}\,\hat y^{au}_{t-1} + \varepsilon^{lev}_t \tag{15.10}$$

and the two spreads load **positively** on the lagged leverage gap (the equity spread stays a pure
AR(1)):

$$s^{LB,firms}_t = (1-\rho_{LB})\,s^{LB}_{SS} + \rho_{LB}\,s^{LB,firms}_{t-1} + \kappa^{LB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{LB}_t \tag{15.11}$$

$$s^{BBB}_t = (1-\rho_{BBB})\,s^{BBB}_{SS} + \rho_{BBB}\,s^{BBB}_{t-1} + \kappa^{BBB}_{lev}\,lev^{nfc}_{gap,t-1} + \varepsilon^{BBB}_t \tag{15.12}$$

All four loadings are **right-signed and significant**, so the accelerator now closes with the correct
economics: an expansion raises leverage ($\alpha_{lev,y}>0$), higher leverage widens spreads
($\kappa_{lev}>0$), the wider spreads raise the WACC, and the WACC damps business investment with a
one-quarter lag. This is the FR-BDF eq-50 / wp1044 §3.7.3 mechanism, implemented on the variable AU
spreads actually price — leverage, not the acyclical domestic gap.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\rho_{lev}$ | 0.9340 | 30.8 | 105 | estimated ($R^2=0.91$) | `results_nfc_leverage.txt` |
| $\alpha_{lev,y}$ | 0.4971 | 2.8 | 105 | estimated | `results_nfc_leverage.txt` |
| $\kappa^{LB}_{lev}$ | 0.0115 | 3.2 | 57 | estimated ($R^2=0.70$) | `results_nfc_leverage.txt` |
| $\kappa^{BBB}_{lev}$ | 0.0191 | 3.0 | 57 | estimated ($R^2=0.63$) | `results_nfc_leverage.txt` |
| $\kappa_{spread,LB}/\kappa_{spread,BBB}$ | −0.05 / −0.03 | (+0.07, t$\approx$1.7/0.9) | — | deprecated-inert (wrong-signed) | `results_nfc_accelerator.txt` |

Table 15.3: NFC leverage-accelerator estimates. The deprecated output-gap loadings are shown to
document the wrong-signed finding that motivated the re-specification. (The re-run in
`results_nfc_leverage.txt` reports $\hat\rho_{lev}=0.925$, $\hat\alpha_{lev,y}=0.643$; the live values
0.9340 / 0.4971 above are those carried in the model.)

### 15.5 The endogenous household debt-service ratio and deposit-income offset

**The DSR.** The household debt-service-ratio gap — previously a pure exogenous AR(1), which left the
most AU-specific monetary channel (variable-rate debt service) structurally dead — is now driven by
the mortgage rate, with a long-run cash-flow slope and a live endogenous-leverage level term:

$$DSR^{gap}_t = \rho_{DSR}\,DSR^{gap}_{t-1} + (1-\rho_{DSR})\,d2y_{ss}\,(i^{LH}_t - i^{LH}_{SS}) + \kappa_{dsr,d2y}\,d2y^{gap}_t + \varepsilon^{DSR}_t \tag{15.13}$$

where $i^{LH}_{SS}=i_{SS}+(1-\omega_{lh})\,tp_{SS}+spread_{lh}$ is the mortgage-rate anchor (the
blended cash/long form of §11, with $\omega_{lh}=0.8829$, so AU mortgages reprice mostly off cash).
It is estimated as the ECB-sanctioned *cash-flow* shape (not an Euler term, so the consumption D1
present-value demotion logic does not apply), with $\rho_{DSR}=0.2897$ (t = 3.8, $R^2=0.84$, N = 128)
and a long-run slope $d2y_{ss}=5.91$ pp per %/q (slope coefficient $\gamma=4.20$, t = 8.5). The old
$\rho_{DSR}=0.86$ "persistence" was in fact the *mortgage rate's* persistence, absorbed once the rate
regressor enters. The implied annual debt-to-income is **1.48** — exactly the raw-series mean and
inside the RBA E2 1.4–1.9 range — so the slope reproduces the RBA cash-flow arithmetic (a sustained
100bp annual rise lifts debt service by 1.48pp of income). The endogenous-leverage level term
$\kappa_{dsr,d2y}\,d2y^{gap}$ ($\kappa_{dsr,d2y}=0.05$, calibrated, unidentified) ties debt service to
the debt *stock* built in the housing-leverage block, and is a live addition absent from earlier
drafts.

**The deposit-income offset.** A symmetric **asset-side** cash-flow leg — entirely new — nets the
borrower DSR drain. Higher deposit rates raise savers' interest income:

$$dep^{inc}_{gap,t} = \rho_{dep,inc}\,dep^{inc}_{gap,t-1} + (1-\rho_{dep,inc})\,dep2y_{ss}\,(i^{dep}_t - i^{dep}_{SS}) + \varepsilon^{dep}_t \tag{15.14}$$

with $dep2y_{ss}=3.1939$ (4× the last-decade deposit-to-income ratio of 0.80, from ABS 5232/5206; the
deposit offset is $\approx 44\%$ of the debt slope) and the deposit-income *gap* persistence
$\rho_{dep,inc}=0.2897$ (mirror of $\rho_{DSR}$; note this is `rho_dep_inc` in the code, and is
*distinct* from the deposit-*rate* repricing smoothing $\rho_{dep}=0.80$ that governs how the deposit
rate $i^{dep}$ itself tracks the cash rate).
Households are net interest *payers* on average — the net interest position averages −\$1.1bn/q — so the
deposit leg is a genuine offset, not a wash.

**Where they enter.** Both gaps enter the LIVE short-run consumption PAC ($\Delta\ln c^{level}$)
additively in $\Delta$ form (moved from the reporting-only trend target on 2026-07-03, deep-review M1 —
the channel now contributes to every IRF):

$$\Delta\ln c^{level}_t \ \supset\ \alpha_{DSR}\,\frac{DSR^{gap}_t - DSR^{gap}_{t-1}}{100} + \alpha_{dep}\,\frac{dep^{inc}_{gap,t} - dep^{inc}_{gap,t-1}}{100} \tag{15.15}$$

The $/100$ is the explicit percent$\to$fraction class seam (the consumption target is fraction-class
while the DSR gap is pp-class). The consumption loading $\alpha_{DSR}=-0.1006$ is **the weak leg**: it
is estimated right-signed but insignificant (t = −0.38, N = 122; written back verbatim with its
explicit class seam). The matching saver loading $\alpha_{dep}=0.05$ is calibrated positive (savers'
MPC below borrowers'). We are candid here: the DSR *mechanics* — the RBA cash-flow arithmetic, the
$d2y_{ss}$ slope, the mortgage-rate transmission — are honest and scenario-usable, but the
DSR$\to$consumption *margin itself* is weakly identified, and sharpening it (e.g. on payment-level
microdata moments) remains the open half of this block.

| Coefficient | Value | t | N | Status | Source |
|---|---|---|---|---|---|
| $\rho_{DSR}$ | 0.2897 | 3.8 | 128 | estimated ($R^2=0.84$) | `results_dsr_endogenous.txt` |
| $d2y_{ss}$ | 5.9098 | ($\gamma$ t = 8.5) | 128 | estimated (D/Y = 1.48) | `results_dsr_endogenous.txt` |
| $\kappa_{dsr,d2y}$ | 0.05 | — | — | calibrated (unidentified) | spec |
| $\alpha_{DSR}$ | −0.1006 | −0.38 | 122 | estimated-insignificant (weak credit channel) | `results_dsr_endogenous.txt` |
| $dep2y_{ss}$ | 3.1939 | — | 123 | estimated (ABS 5232/5206) | `results_deposit_to_income.txt` |
| $\rho_{dep,inc}$ | 0.2897 | — | — | calibrated (mirror of $\rho_{DSR}$) | spec |
| $\alpha_{dep}$ | 0.05 | — | — | calibrated (saver MPC < borrower) | spec |

Table 15.4: Household DSR / deposit-income parameters. $\rho_{dep,inc}$ is the deposit-income *gap*
persistence (`rho_dep_inc` in the code); it is distinct from the deposit-*rate* repricing smoothing
$\rho_{dep}=0.80$, which governs how $i^{dep}$ tracks the cash rate and is not shown here.

### 15.6 Macroprudential reporting trio

The block also carries a small set of **report-only** macroprudential indicators — a bank-leverage
ratio $BLR$, and aggregate macroprudential-instrument and -utilisation indices $MAPI$/$MAPU$. These
track the FR-BDF/wp1044 macroprudential reporting variables and are useful for scenario narration, but
they feed no live behavioural equation: switching them on or off is bit-identical to the headline IRFs.
They are documented here for completeness and quoted, where relevant, only as accounting series.

### 15.7 Signature dynamics: the term-premium shock

The block's signature impulse is a **100bp term-premium shock** ($\varepsilon^{tp}$, scale 5.00 =
5 × the 0.05 %/q calibrated shock s.d., production VAR). It raises the long rate one-for-one on impact
and transmits a contractionary financial impulse without any movement in the cash rate — the cleanest
read on the cost-of-capital channel:

| Variable | Peak | Quarter |
|---|---|---|
| 10-year yield $i^{10Y}$ | +0.250% | Q1 (one-for-one) |
| Real GDP $\ln Q$ | −0.322% | Q9 |
| Output gap $\hat y^{au}$ | −0.254% | Q7 |
| Business-investment growth $\Delta\ln i^B$ | −0.672% | Q5 |
| Exchange rate $s^{gap}$ | −1.55% (AUD appreciates) | Q6 |
| CPI $\pi_{au}$ | −0.0654 %/q | Q3 |

Table 15.5: 100bp term-premium shock ($\varepsilon^{tp}$, scale 5.00 = 5 × the 0.05 %/q calibrated
s.d.), production VAR (REGIME=0). Peaks re-pinned from the current-vintage IRF pack
(`paper_irf_peaks.txt`, 2026-07-05); $\varepsilon^{tp}$ is not in the VAR gate battery of
`check_bk_var_report.txt` (which covers only the demand/commodity/foreign shocks), so this pack is the
authoritative source. CPI is percent-class (%/q, not $\times 4$-annualised).

The chain is exactly the one the WACC decomposition wires up: a higher long rate lifts every blended
funding cost, raises the WACC and the real user cost, and damps business investment, which feeds
through to output and the gap; the higher long rate also appreciates the AUD via the UIP block of §11.
The accelerator amplifies the path mildly — the cyclical downturn lowers leverage and partly *narrows*
spreads, a stabilising feedback — while the DSR/deposit legs add a small, weakly identified
consumption drag.

For the **monetary** transmission this block prices, see the headline 100bp tightening of §13. Under a
100bp cash-rate shock, the current production-VAR gate (REGIME=0, `check_bk_var_report.txt`) puts the
output-gap trough at $\hat y^{au}$ **−0.339% @Q7** and $s^{gap}$ **−0.624% @Q6**, with real GDP $\ln Q$
at **−0.367% @Q8** (from the matching `paper_irf_peaks.txt` pack). The long yield itself barely moves — it peaks at only $+0.019\%$ @Q2 and turns very
slightly negative later (about $-0.015$ @Q15, and only $-0.002$ by Q40, under the 100bp cash shock),
because a transitory cash shock leaves the
10-year almost unchanged under the expectations hypothesis. But the *blended* funding anchors — heavily
cash-weighted on the variable-rate AU funding mix — move the WACC, the user cost, and the mortgage rate
enough to deliver business-investment growth **−0.261% @Q4** and housing-investment growth
**−0.229% @Q4** (peaks from `paper_irf_peaks.txt`, 2026-07-05). Transmission deepens under the forward
financial regimes: the gap trough is **−0.386% @Q7** under the default HYBRID (REGIME=2, `check_bk_report_regime2.txt`) and
**−0.378% @Q6** under full-MCE (REGIME=1, `check_bk_report_regime1.txt`), against the VAR's **−0.339% @Q7** — the ordering driven by
the forward financial jumpers ($pv_i$, $pv_{i,uip}$) that live in this block and the FX block.

> **Units caution.** $DSR^{gap}$, $d2y^{gap}$, and the leverage gap $lev^{nfc}_{gap}$ are pp-class
> accounting/state variables; under large shock sizes they are not reported in ×100 percent terms and
> should not be quoted as percentages without rechecking the scale. The housing-leverage peaks at
> policy/1σ sizes (e.g. leverage $d2y^{gap}$ −0.181% @Q9 under the 100bp tightening) are reported
> in the housing chapter (§7).
