## 13. Monetary policy and the term structure

This chapter documents the model's monetary core: the RBA policy rule, the term structure that
prices the long yield off expected future short rates, and the bank-rate complex that carries the
cash rate out into the household mortgage and deposit rates. It is the block that closes the
stabilisation loop — a demand shock opens an activity gap, the rule moves the cash rate, and the rate
propagates back through demand — so it sets the depth and timing of every conditional response in the
paper. Three features distinguish the current specification from the model's earlier drafts and from
the FR-BDF template it ports: the rule now leans against the **unemployment gap** rather than the
output gap (the MARTIN convention for Australia); the *belief* (companion-VAR) rate has been
re-specified as a monotone AR(1) under "Fix-C", partially repairing a previously near-dead long rate;
and the mortgage rate has been re-anchored on the cash rate, restoring the variable-rate cash-flow
channel that is central to Australian monetary transmission.

### 13.1 The endogenous policy rule

AU-PAC's short rate is the RBA cash rate, set endogenously by an inertial Taylor rule. The rule is
written in deviation form: the cash-rate *gap* $i^{gap}_t = i^{au}_t - \bar\iota_t$ smooths its own
lag and leans against the lagged inflation and activity gaps,

$$
i^{gap}_t = \lambda_i\, i^{gap}_{t-1}
          + (1-\lambda_i)\bigl(\alpha_i^{live}\, \tilde\pi^{au}_{t-1} - \beta_u\, u^{gap}_{t-1}\bigr)
          + \varepsilon^i_t,
\tag{13.1}
$$

where $\tilde\pi^{au}_t = \pi^{au}_t - \bar\pi^{au}_t$ is the CPI-inflation gap and
$u^{gap}_t = u_t - u^*_t$ is the unemployment gap (the deviation of unemployment from the NAIRU of
§5). The realised level cash rate adds the slow-moving neutral-rate anchor,

$$
i^{au}_t = i^{gap}_t + \bar\iota_t, \qquad
\bar\iota_t = \lambda_{\bar\iota}\,\bar\iota_{t-1} + (1-\lambda_{\bar\iota})\, i_{ss} + \varepsilon^{\bar\iota}_t,
\tag{13.2}
$$

with $i_{ss} = 1.0491$ %/quarter ($\approx 4.2\%$ annual) and a near-unit-root anchor
($\lambda_{\bar\iota}=0.985$): nominal anchoring of the rule is carried by $\bar\iota$, not by the gap.

Two design choices in (13.1) are worth stating plainly. First, **the activity argument is the
unemployment gap, not the output gap.** The earlier drafts of this paper wrote the rule with an
output-gap weight $\beta_i$; the live rule replaces that leg with $-\beta_u\,u^{gap}$, so a higher
unemployment rate (relative to the NAIRU) cuts the cash rate. This is the MARTIN convention,
matching the RBA's dual-mandate framing in which the labour-market (Okun) gap is the operational
target. The loading $\beta_u = 64.4$ is **imposed** as the Okun-equivalent of the historical
output-gap response, $\beta_u = \beta_i/|\text{okun}|$ with the retained legacy estimate
$\beta_i = 0.0837$ and a calibrated Okun coefficient of $-0.13$; $\beta_i$ itself is now a
retained-but-unused legacy parameter. Second, the rule is **heavily inertial**: $\lambda_i = 0.9576$
is a half-life of roughly sixteen quarters, so the rule moves the rate slowly and a transitory shock
to demand is met by a gradual, persistent rate path rather than a sharp one. The inflation loading is
$\alpha_i^{live} = \alpha_i = 0.3001$ (an optional `STRONG_TAYLOR` robustness flag raises it to 1.04
to verify the Taylor principle, but the production rule uses the estimate).

Table 13.1 collects the rule's parameters and their status. The two persistence/loading legs that
matter most — $\lambda_i$ and $\alpha_i$ — are AU single-equation OLS write-backs (the historical
Metropolis–Hastings posteriors were $\lambda_i \approx 0.828$ and $\alpha_i \approx 0.279$,
reconciled in the methodology chapter); $\beta_u$ is imposed by the Okun conversion, not freely
estimated, and is disclosed as such.

**Table 13.1 — Policy-rule parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\lambda_i$ | 0.9576 | Live-rule rate persistence (smoothing) | Estimated (AU OLS; MH 0.828) | rule reconciliation |
| $\alpha_i$ | 0.3001 | Inflation-gap response | Estimated ($\approx$ MH 0.279) | rule reconciliation |
| $\beta_u$ | 64.4 | Unemployment-gap response (fraction-class; = 0.644 %/q per pp $\approx$ 2.6pp annual, MARTIN-class) | Imposed ($=100\times\beta_i/\lvert\text{okun}\rvert$; x100 = the 2026-07-03 units repair -- the pre-repair 0.644 rode the percent/fraction seam at ~1/100 effective strength) | B1 swap + M2 rescale |
| $\beta_i$ | 0.0837 | Legacy output-gap loading (declared, unused) | Estimated (legacy; MH 0.135) | — |
| okun_coeff | $-0.13$ | Okun coefficient for $\beta_i\!\to\!\beta_u$ | Calibrated | — |
| $\lambda_{\bar\iota}$ | 0.985 | Cash-rate anchor AR(1) | Calibrated | — |
| $i_{ss}$ | 1.0491 | Cash-rate steady state (%/q) | Calibrated (sample mean) | — |

### 13.2 The belief rate and the dual persistence (Fix-C)

The model's expectations are formed by a frozen companion VAR (the belief block of §1) whose own
policy-rate row supplies the discounting state inside the term-structure and UIP present values. The
companion's cash rate is

$$
b^{i,gap}_t = a_{1,i}\, b^{i,gap}_{t-1} + a_{2,i}\, b^{i,gap}_{lag,t-1}
            + \alpha_i\, b^{\pi}_{t-1} - \beta_u^{belief}\, b^{u}_{t-1} + \varepsilon^i_t,
\tag{13.3}
$$

with $a_{2,i}=0$ so that the second lag is off and the belief rate is a *monotone AR(1)* at
$a_{1,i}=0.85$, responding (like the live rule, after the B1 swap) to the belief unemployment gap with
$\beta_u^{belief}=2.73$ (impact-matched: $(1-\lambda_i)\times 64.4$; larger values destabilise the backward companion -- see Table 13.2 note).

The belief rate's persistence is deliberately **distinct from the live rule's**. The live rule
persists at $\lambda_i = 0.9576$; the belief is the separate $a_{1,i}=0.85$. This dual persistence is
load-bearing and is disclosed as a departure from the FR-BDF/ECB-MC belief–live-consistency
convention, under which the satellite's policy-rate row reproduces the model's own rule. The reason is
a resonance: a consistent (near-unit-root) belief rate would feed a large forward present value of the
rate gap into the UIP cumulant, blowing up the exchange rate and re-igniting the
$i^{gap}\!\to\! pv^{uip}\!\to\! s^{gap}\!\to\!$ trade $\to\hat y\to$ Taylor loop. Detuning the belief
breaks that loop while leaving the live rule at its estimated persistence.

The *form* of the detuning is the substance of "Fix-C". The earlier drafts achieved bounding by a
crude device — a "fast" belief rate $\lambda_i^{belief}=0.1$ (half-life $0.30$q) that collapsed the
$pv^{uip}$ loading from roughly $+8$ to $+0.1$. That tamed the FX response but it also broke the term
structure: a belief rate that mean-reverts in a single quarter cannot reverse, and an AR(1) belief
that can only decay leaves the long rate effectively dead. Fix-C retired the $0.1$ detune in favour of
a peer-consistent $a_{1,i}=0.85$ AR(1) and normalised the UIP present-value weight (§13.4), which
partially restores the 10-year yield's response without re-opening the FX resonance. A natural
question is whether an AR(2) reversal in the belief rate (an $a_{2,i}<0$ leg, letting the believed rate
path overshoot and return) would repair the long rate further; the answer found in development is no —
the reversal *kills* the long rate rather than restoring it, so $a_{2,i}$ is held at zero. The legacy
$\lambda_i^{belief}=0.1$ parameter is retained inert for compatibility but no longer governs the
belief rate.

### 13.3 The term structure

The 10-year government yield is built on the expectations hypothesis: it is the present value of
expected future short rates plus a term premium and a sovereign risk premium. The present value of the
short-rate path is a geometric discounting,

$$
pv_{i,t} = (1-\kappa_{10})\, i^{au}_t + \kappa_{10}\, \mathrm{E}_t[pv_{i,t+1}],
\qquad \kappa_{10}=0.97,
\tag{13.4}
$$

whose discount factor $\kappa_{10}=0.97$ gives an effective duration of about ten years. The long yield
adds the term premium and a (zero-at-steady-state) country risk premium $cp\_gap$,

$$
i^{10Y}_t = pv_{i,t} + tp_t + cp\_gap_t + \varepsilon^{10Y}_t.
\tag{13.5}
$$

The term premium itself is an estimated AR(1) reverting to its steady state, now carrying a
domestic-cyclical leg and a US spillover,

$$
tp_t = \rho_{tp}\, tp_{t-1} + (1-\rho_{tp})\, tp_{ss}
     + \beta_{1,tp}\,\hat y^{au}_{t-1} + \beta_{2,tp}\, ustp^{gap}_t + \varepsilon^{tp}_t,
\tag{13.6}
$$

where both forcing legs are zero at steady state so that $tp_{ss}$ is preserved. The persistence
$\rho_{tp}=0.8807$ is AU OLS on the proxy $tp_t = i^{10Y}_t/4 - i_t$ (t = 22.0, $R^2 = 0.79$, N = 127,
1993Q1–2024Q4); the implied sample-mean spread is $0.125$ q, but $tp_{ss}$ is left calibrated at
$0.30$ %/q because the premium is latent relative to the observable yield-curve spread. The
domestic-cyclical loading $\beta_{1,tp}=1.0$ on the lagged output gap and the US pass-through
$\beta_{2,tp}=0.30$ (on a calibrated $\rho_{ustp}=0.90$ AR(1) US-term-premium gap) are both calibrated
— the results file shipped $\beta_{1,tp}=0.00$ first and the domestic leg was turned on in a later
sign-checked commit; there is no clean AU latent-term-premium series to estimate $\beta_{2,tp}$ against.

The arithmetic of the steady state is clean and unchanged: the long yield rests at
$i^{10Y}_{ss} = i_{ss} + tp_{ss} = 1.0491 + 0.30 = 1.349$ %/quarter ($\approx 5.4\%$ annual). The
block is **regime-aware**: in the production VAR regime $pv_i$ is a frozen companion-VAR present-value
literal (deviation form, made steady-state-exact by a unit pass-through of the lagged anchor), so the
yield internalises the expected mean-reverting cash-rate path through the companion; in the HYBRID and
full-MCE regimes (13.4) is the genuine forward recursion. The Fix-C re-specification of the belief rate
enters the production yield through the literal's belief states.

**Table 13.2 — Term-structure and risk-premium parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\kappa_{10}$ | 0.97 | Long-rate PV discount ($\approx$ 10-yr duration) | Calibrated | — |
| $\rho_{tp}$ | 0.8807 | Term-premium AR(1) | Estimated (t = 22.0, $R^2$ = 0.79, N = 127) | `results_term_premium.txt` |
| $tp_{ss}$ | 0.30 | Term-premium steady state (%/q) | Calibrated (implied 0.125; left at 0.30) | `results_term_premium.txt` |
| $\beta_{1,tp}$ | 1.0 | TP loading on lagged output gap | Calibrated (shipped 0.00 first; live 1.0) | `results_term_premium.txt` |
| $\beta_{2,tp}$ | 0.30 | US$\to$AU term-premium pass-through | Calibrated (no clean AU latent-TP series) | `results_term_premium.txt` |
| $\rho_{ustp}$ | 0.90 | US 10Y TP-gap AR(1) | Calibrated (FRED ACMTP10 unreachable) | `results_term_premium.txt` |
| $a_{1,i}$ | 0.85 | Belief rate persistence (Fix-C, monotone AR(1)) | Calibrated (peer-consistent; was 0.1 detune) | Fix-C |
| $a_{2,i}$ | 0.0 | Belief AR(2) reversal (off) | Calibrated-off | Fix-C |
| $\beta_u^{belief}$ | 2.73 | Belief unemployment-gap response | Imposed (impact-matched $(1-\lambda_i)\beta_u$; the LR-matched 9.66 and naive x100 76.9 make the belief companion explosive, max$|$eig$|$ 1.07/1.36) | M2 rescale |

### 13.4 The forward UIP present value

The same belief rate also drives the exchange rate through a forward present value of the AU–US
policy-rate differential,

$$
pv^{uip}_t = (1-\beta_{uip})\bigl[(i^{au}_t-\bar\iota_t) - (i^{us}_t-\bar\iota^{us}_t)\bigr]
           + \beta_{uip}\,\mathrm{E}_t[pv^{uip}_{t+1}], \qquad \beta_{uip}=0.92.
\tag{13.7}
$$

This object is the UIP driver consumed by the exchange-rate gap of §12. The detail that makes (13.7)
behave is the **normalisation** introduced by Fix-C: the $(1-\beta_{uip})$ prefactor makes $pv^{uip}$ a
discounted *average* rate gap rather than the un-normalised cumulant of the earlier drafts, in which
the present value evaluated to roughly $8\times$ the contemporaneous rate gap at a near-unit-root belief
rate and blew up the FX response. With the normalised weight and the monotone belief rate, the spot
AUD internalises a bounded multiple of the policy-rate differential. As with $pv_i$, this is a frozen
literal in the production VAR regime and the genuine forward recursion under HYBRID/MCE; its steady
state is zero.

### 13.5 The bank-rate complex: mortgage and deposit rates

The long yield and the cash rate anchor the household bank-rate complex. The decisive equation for
Australian transmission is the **mortgage (bank lending) rate**, which reprices toward a blended
cash/long anchor,

$$
i^{LH}_t = \rho_{LH}\, i^{LH}_{t-1}
         + (1-\rho_{LH})\bigl(\omega_{LH}\, i^{au}_t + (1-\omega_{LH})\, i^{10Y}_t + spread_{LH}\bigr)
         + \varepsilon^{LH}_t.
\tag{13.8}
$$

The economics of this block turn on $\omega_{LH}$. Australian mortgages are predominantly
variable-rate and reprice off the cash rate, so the anchor is roughly **88% the cash rate and only 12%
the 10-year**: the re-estimation on RBA/ABS mortgage-rate data gives $\omega_{LH}=0.8829$ (the cash-rate
leg significant at t = 3.21; the 10-year leg insignificant at t = 0.50), $\rho_{LH}=0.7996$ (t = 20.7,
$R^2 = 0.95$, N = 127) and a spread of $spread_{LH}=0.6851$ %/q ($\approx 2.7\%$ annual). This
re-anchoring is the single most consequential fix in the block. The earlier specification anchored the
mortgage rate on the 10-year rate only ($\omega_{LH}=0$): because a transitory cash-rate shock barely
moves the 10-year under the expectations hypothesis, that left the household cash-flow channel
**structurally dead** — a 100bp tightening moved the mortgage rate by only about $0.001$. Under the
re-anchored estimate, the same 100bp tightening moves $i^{LH}$ by **+0.15 @Q9**, restoring the first
link of the cash-flow chain (the second being the endogenous debt-service ratio of the housing block,
§8). The mortgage rate then drives the DSR, housing investment, and house prices.

The deposit/savings rate $i^{dep}$ takes the same blended-anchor form with a *below-cash* margin
($\omega_{dep}=0.70$, $spread_{dep}=-0.15$, $\rho_{dep}=0.80$, all calibrated); it feeds the
deposit-interest-income offset that partially nets the borrower's DSR drain. The further rate objects
that route the long yield onward — the WACC funding rates ($i^{COE}$, $i^{LB,firms}$, $i^{BBB}$) and the
sectoral asset returns ($i^F$, $i^G$, $i^H$, $i^N$) — belong to the financial-accelerator/WACC block
(§14) and the household cash-flow block and are documented there.

**Table 13.3 — Bank-rate-complex parameters**

| Parameter | Value | Role | Status | Source |
|---|---|---|---|---|
| $\rho_{LH}$ | 0.7996 | Mortgage-rate smoothing | Estimated (t = 20.65, $R^2$ = 0.949, N = 127) | `results_mortgage_anchor.txt` |
| $\omega_{LH}$ | 0.8829 | Cash-rate share of mortgage anchor | Estimated (cash t = 3.21; 10y t = 0.50) | `results_mortgage_anchor.txt` |
| $spread_{LH}$ | 0.6851 | Mortgage spread over anchor (%/q) | Estimated (sample-mean margin) | `results_mortgage_anchor.txt` |
| $\beta_{uip}$ | 0.92 | Forward-UIP PV continuation weight | Calibrated | — |
| $\omega_{dep}$ | 0.70 | Cash-rate share of deposit anchor | Calibrated | — |
| $spread_{dep}$ | $-0.15$ | Deposit margin below anchor (%/q) | Calibrated | — |
| $\rho_{dep}$ | 0.80 | Deposit-rate smoothing | Calibrated | — |

### 13.6 Signature dynamics: the 100bp monetary tightening

The block's signature is the conditional response to a 100bp cash-rate tightening — a positive
$\varepsilon^i$ impulse scaled to a $+0.25$ %/q (i.e. $+25$bp quarterly $=$ 100bp annual) impact on the
cash rate. Table 13.4 reports the headline peaks in the production VAR regime; the impulse moves the
realised cash rate $i^{au}$ to its $+0.250$ %/q impact and the rule then unwinds it gradually under the
$\lambda_i=0.9576$ smoothing.

**Table 13.4 — 100bp tightening, production VAR (scale $\approx 2.26$)**

| Variable | Peak | Quarter |
|---|---|---|
| Cash rate $i^{au}$ | +0.250 %/q (impact) | Q1 |
| Output gap $\hat y^{au}$ | $-0.327\%$ | Q7 |
| Real GDP $\ln Q$ | $-0.349\%$ | Q8 |
| Exchange rate $s^{gap}$ | $\pm0.8\%$ cycle| Q5 |
| 10-year yield $i^{10Y}$ | $-0.037$ %/q | Q15 |
| CPI inflation $\pi_{au}$ | $-0.047$ %/q | Q4 |
| Wage inflation $\pi_w$ | $-0.147$ %/q | Q4 |
| VA-price inflation $\pi^Q$ (ann. pp) | $-0.246$ | Q4 |
| Consumption growth $\Delta\ln c$ | $-0.233\%$ | Q2 |
| Business-inv. growth $\Delta\ln i^B$ | $-0.267\%$ | Q3 |
| Housing-inv. growth $\Delta\ln i^H$ | $-0.233\%$ | Q4 |

Several features are worth drawing out. **The term structure is partially repaired but still flat.**
The 10-year yield moves only $-0.037$ %/q at its Q15 trough against the $+0.250$ %/q cash-rate impulse:
a transitory short shock barely shifts the long rate under the expectations hypothesis, exactly as the
$\kappa_{10}=0.97$ duration implies. This is the intended signature, but the candid reading is that the
repair is partial — Fix-C lifted the response from the pre-fix near-zero (the long rate was effectively
dead under the old $0.1$-detune belief), but the production yield's reaction remains muted because the
belief rate at $a_{1,i}=0.85$ is less persistent than the live rule. A fully consistent belief would
move the long rate more but would re-open the FX resonance; the production model accepts the
partial-repair trade-off and documents it.

**The transmission is endogenously stabilising and long-run neutral.** The rule closes the loop
(demand shock $\to$ activity gap $\to$ rule $\to$ rate $\to$ demand), and all real and nominal levels
revert to $\approx 0$ at long horizons (real GDP is at $-0.0145\%$ by Q200), confirming monetary
neutrality. The deepest real effect is the early, rate-sensitive expenditure: housing and consumption
growth trough first (Q2–Q4), business investment shortly after, and the output gap bottoms at
$-0.327\%$ in Q7. The household cash-flow chain is live: through the re-anchored mortgage rate, the
100bp tightening troughs house prices at $-1.22\%$ (Q7), housing wealth at $-0.86\%$ (Q18), and turnover
at $-0.69\%$ (Q7) — the variable-rate channel that the old 10-year-only anchor had severed.

**The forward regimes amplify.** Table 13.5 reports the output-gap trough across the three expectation
regimes. The financial forward jumpers deepen transmission: HYBRID (only $pv_i$, $pv^{uip}$,
$pv_{r,lh}$ forward) reaches $-0.402\%$ and full-MCE $-0.387\%$, both deeper than the VAR's $-0.327\%$,
because the forward-looking long rate and exchange rate carry more of the policy news on impact. The
exchange-rate response shows the same ordering in reverse — the production VAR's $s^{gap}=-0.995\%$ is
deeper than HYBRID's $-0.822\%$ and MCE's $-0.561\%$ here, reflecting that the shared UIP coefficients
were tuned for the production VAR; this is a disclosed cost of the regime-shared calibration rather
than a structural property.

**Table 13.5 — Output-gap trough by expectation regime (100bp tightening)**

| Regime | $\hat y^{au}$ trough | $\ln Q$ trough | $s^{gap}$ peak |
|---|---|---|---|
| VAR (REGIME = 0, production) | $-0.327\%$ @Q7 | $-0.349\%$ @Q8 | $\pm0.8\%$ cycle@Q5 |
| full-MCE (REGIME = 1) | $-0.387\%$ @Q7 | $-0.441\%$ @Q8 | $-0.561\%$ |
| HYBRID (REGIME = 2) | $-0.402\%$ @Q7 | $-0.522\%$ @Q16 | $-0.822\%$ |

For completeness, the term premium is itself a shockable lever. A 100bp term-premium shock
($\varepsilon^{tp}$) raises the 10-year yield one-for-one on impact ($i^{10Y}=+0.25$ @Q1), and because
it bypasses the cash rate and bites directly on the WACC and the long-rate leg of the mortgage anchor,
it transmits to activity comparably to a policy shock: real GDP troughs at $-0.254\%$ (Q9), the output
gap at $-0.195\%$ (Q7), and the AUD at $s^{gap}=-1.315\%$ (Q6). This is the channel through which
financial-conditions news — distinct from the policy rate — reaches the real economy.

### 13.7 Reference models and limitations

The term structure (13.4)–(13.5), the forward UIP present value (13.7) and the blended-anchor lending
rate (13.8) are direct ports of FR-BDF's financial block (Lemoine et al., 2019, §4.8). The deliberate
**AU departure** is the dual persistence of §13.2: detuning the belief rate from the live rule breaks
the FR-BDF belief–live-consistency convention to bound the FX/rate resonance, a trade-off the FR-BDF
single-regime design never has to make. The bounded-MCE family of ECB-(RE)BASE (Adjemian et al., 2024)
motivated the Fix-C re-specification — the normalised UIP cumulant and the monotone belief rate are
that paper's prescription for keeping hybrid/MCE bounded. The **Taylor rule on the unemployment gap**
follows MARTIN, the RBA/Treasury Australian convention; the heavy variable-rate mortgage
pass-through ($\omega_{LH}\approx 0.88$) is the distinctively Australian cash-flow channel that PEER-A
also emphasises.

Three limitations are disclosed honestly. First, the long-rate repair is partial: the production
10-year yield still moves little (−0.037 %/q per 100bp) because the production-belief rate is less
persistent than the live rule — the cost of bounding the FX loop. Second, several of the
term-premium legs ($tp_{ss}$, $\beta_{1,tp}$, $\beta_{2,tp}$, $\rho_{ustp}$) are calibrated or adopted
rather than estimated, for want of a clean AU latent-term-premium series; only the AR(1) persistence
$\rho_{tp}$ is AU-identified. Third, the FX magnitudes are shared-coefficient artefacts in the forward
regimes: the UIP loadings were tuned for the production VAR, so the HYBRID/MCE exchange-rate responses
are shallower than a regime-specific re-tune would deliver. None of these compromises the headline
property that the block is built to deliver — endogenous, inertial, long-run-neutral stabilisation
with a live Australian cash-flow channel.
