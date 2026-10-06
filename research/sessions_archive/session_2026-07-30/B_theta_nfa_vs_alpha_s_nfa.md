# B — LOCUS OF THE FEER OVER-RESPONSE: `theta_nfa` vs `alpha_s_nfa`

**Role:** settle which parameter in the `G_FEER` chain is the locus of the medium-horizon
commodity→RER over-response, or establish that neither is.
**Date:** 2026-07-30 session dir. Tree HEAD `66d4aed` (main), `dynare/au_pac.mod` UNMODIFIED.
**Prior:** `research/sessions_archive/session_2026-07-29/A_m7_comparator_provenance.md` (the audit that raised the
question, and whose closing caution was *"FIX-A may be correcting the right symptom at the wrong
parameter"*).

> ## VERDICT UP FRONT
>
> **`theta_nfa` is NOT the locus, and the caution can be closed.** `theta_nfa` *is* estimable — more
> sharply than anyone in this repo has assumed — but it is estimable only as an **accounting**
> object, and the data put it at **0.0130–0.0156**, i.e. **3.2–3.8× SMALLER than the committed
> 0.05**, not larger. Because `G_FEER ∝ 1/theta_nfa`, moving `theta_nfa` toward its measured value
> makes the FEER over-response **worse by 3.85×** (`G_FEER 0.8116 → 3.1214`; Q8–Q16 window
> elasticity `0.7677 → 0.8772`, measured, REGIME=0). `theta_nfa` cannot fix the symptom in either
> direction: raising it would fix `G_FEER` but is contradicted by every empirical measure of
> NIIP/GDP reversion; lowering it to the data value worsens the symptom.
>
> **`alpha_s_nfa` remains the only lever in the chain.** It is the sole parameter whose adjustment
> reduces the over-response, and the only direct data comparator on it (rebuilt here, from scratch)
> puts it at **≈1.1×10⁻⁴, 95%-upper ≈3.3×10⁻⁴, against a committed 2.0×10⁻³** — 18× the point
> estimate, 6× the upper bound.
>
> **But the honest headline is structural, not parametric (possibility 4).** The FEER channel's gain
> is `1/theta_nfa`, and `theta_nfa`'s *behavioural* content — the thing the model actually needs it
> for — is **not identified at all**: AU's NIIP/GDP is a unit root (ADF `t = +0.09` to `+0.42`,
> never rejects), and the current account shows **no** measurable feedback onto the lagged NIIP
> (Bohn `t = +1.56`, and `−0.87` with controls). The stabiliser is a level-on-level channel keyed to
> a near-I(1) stock through a reduced-form device the repo's own 2026-06-19 scoping already called
> *"a reduced-form mechanical stock-EC, not an economic stabiliser."* **No calibration of
> `alpha_s_nfa` is stable to a future re-set of `theta_nfa`.**
>
> **RECOMMENDATION: NO parameter change this pass.** Three independent reasons, §6.

---

## 0. Findings

| # | Finding | Class |
|---|---|---|
| **B1** | The model's `nfa_gdp` law error-corrects to a **CONSTANT** (`nfa_gdp_ss = 0`, `:3185`), not to `nfa_bar`. `nfa_bar` (`:3200`) is a separate auxiliary that appears **only in `s_gap`** and is *constructed* to carry the same root `(1−theta_nfa)`. The task brief's caution (a) — "the EC is toward a moving target" — is therefore true of the *FEER regressor* but **not** of the law that defines `theta_nfa`. `theta_nfa` is estimable from a constant-target EC. | [stated] |
| **B2** | Confronted with data in which the flow terms are **observed**, the model's `nfa_gdp` law is an **exact accounting identity**. ABS 5302's own decomposition closes to **$2m** on 150 quarters, and `Δ(NFA/Y) − flows/Y` equals `−[1−1/(1+g)]·(NFA/Y)_{t−1}` with **corr = 1.000000, max abs err 1.5×10⁻³ pp**. There is *no residual mean reversion left to estimate*. `theta_nfa`'s only identified counterpart is the **nominal-GDP denominator drag**. | [stated, measured] |
| **B3** | That drag is **sharply estimated**: `theta_nfa = 0.01408 (se 0.00104)`, half-life **48.9q**. Three independent routes agree: accounting `0.0141 (0.0010)`; structural regression with flow coefficients free `0.01561 (0.00607)` (and those coefficients come out at `1.0014` / `1.0975`, ratifying the model's unit restriction); model-consistent gap-NLS toward `nfa_bar(theta)` `0.0130 (0.0011)`, half-life 53.0q, robust across three `pcom_bar` smoothings. **`theta_nfa = 0.05` is rejected: SSR at 0.05 is 8.0–8.7× the profile minimum.** | [stated, measured] |
| **B4** | The **behavioural** reading of `theta_nfa` is **not identified**. NFA/GDP is a unit root on every ADF specification (`t = +0.094, +0.417, −0.535, +0.107` vs 5% crit −2.88/−3.43); plain AR(1) gives `rho = 1.0092 (se 0.0153)`, i.e. `theta = −0.0092`, **wrong-signed**; AR(1)+trend gives `theta = 0.0040 (se 0.0154)`, indistinguishable from zero. A Bohn sustainability test finds **no** CA response to the lagged NIIP (`b = +0.0151`, HACse 0.0097, `t = +1.56`; `−0.0021`, `t = −0.87` with 2 CA lags). | [stated, measured] |
| **B5** | **Moving `theta_nfa` toward the data makes the symptom worse, measured.** REGIME=0, `eps_pcom` 10pp: window elasticity `0.7677 → 0.8772` at `theta_nfa = 0.0130` (`+14.3%`); `G_FEER 0.8116 → 3.1214` (`3.85×`); `s_gap` peak `4.211@Q13 → 4.994@Q16`. Under the register's own C1 comparator the rejection statistic rises **`+9.17 → +10.60`**. | [stated, measured] |
| **B6** | **`theta_nfa` is NOT load-bearing for BK in any regime**, contrary to the "stationarity backstop" rationale. At `theta_nfa = 0.0130`: REGIME=0 `max|eig| = 1.000000000`; REGIME=1 `2.216784974` (BASE `2.216785046`); REGIME=2 `1.087594269` (BASE `1.087599179`). All inside band, all with unchanged explosive counts. The backstop argument for `0.05` is not demonstrated at the gate. | [stated, measured] |
| **B7** | **`theta_nfa` has the wider blast radius, but only for permanent shocks.** It is live in exactly two equations (`nfa_gdp` `:3185`, `nfa_bar` `:3200`; `:3190/:3195/:3198/:3199` are comments). For transitory `eps_pcom`, `pcom_bar = 0 ⇒ nfa_bar ≡ 0` and only the `nfa_gdp` law matters. For `eps_tot_perm`, `theta_nfa` sets the permanent NIIP anchor `nfa_bar* = −(phi_fo·w_qn_m/theta_nfa)·pcom_bar`: measured `−16.52 → −63.54` model units going 0.05→0.0130 (**3.85× deeper**), i.e. it re-scales the entire ratified permanent-ToT scenario. `alpha_s_nfa` is live in one equation (`s_gap`, both PVMODE branches `:3131`/`:3137`) and touches nothing else. | [stated, measured] |
| **B8** | **NEW, and it cuts against the register: a 4× units mismatch in the direct comparator.** `nfa_gdp` accumulates flow legs (`tb_gap`, `inc_out_gap`) that are shares of **same-frequency** GDP with no `/4` bridge, so 1 unit of `nfa_gdp` = 1pp of **QUARTERLY** GDP = 0.25pp of annual GDP. The 2026-07-29 F8 comparator regressed RER on NFA/**annual** GDP. In commensurate units `0.889` is **`+16.7` HAC-se** above the data, not `+3.90`; and FIX-A's `0.200` is `+2.99`, still rejected. Independently confirmed by the `nfa_bar` steady-state arithmetic (§4.2). | [stated for the algebra / inferred for the intent] |
| **B9** | **`G_FEER` is not the object the comparator tests.** It is a long-run *level* gain; the register's statistic is a Q8–Q16 *window* elasticity. They do not move together: at `theta_nfa = 0.0130` `G_FEER` rises **3.85×** while the window elasticity rises **1.14×**. Calibrating on `G_FEER` and testing on the window is an object mismatch of the same family as the two already withdrawn. | [stated, measured] |
| **B10** | **Replication of prior numbers (standing lesson).** I independently reproduce, to the printed digit: F8(a) `−0.1891`, (b) `−0.4022`, (c) `+0.0675 / HACse 0.2107 / n=148`, (d) `−0.0080`; the model side `0.0188 / 0.1378 / 0.4153 / 0.8551`, window `0.7677`, peak `4.211@Q13`; FIX-A `0.0188 / 0.1029 / 0.2321 / 0.3542`, peak `1.947@Q9`; `G_FEER = 0.8116`; all three BK gates to 9dp. **One discrepancy:** F8(e) ADL(1) long run — prior `−0.2154`, mine `−0.2438` (parameterisation difference, immaterial). The `.mod`'s own "half-life ~14q" at `theta_nfa=0.05` is **correct** (13.5q). | [stated, measured] |

---

## 1. What `theta_nfa` actually is, before estimating it

```
:3185  nfa_gdp = nfa_gdp(-1) - theta_nfa*(nfa_gdp(-1) - nfa_gdp_ss) + tb_gap - inc_out_gap
                 + nfa_reval*(100*(s_gap - s_gap(-1)))          nfa_gdp_ss = 0   (:1451)
:3200  nfa_bar = (1 - theta_nfa)*nfa_bar(-1) - phi_fo*w_qn_m*pcom_bar
:3131  s_gap   = rho_s*s_gap(-1) - ... - alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))   [PVMODE_iuip==0]
:3137  s_gap   =                 - ... - alpha_s_nfa*(nfa_gdp(-1) - nfa_bar(-1))   [PVMODE_iuip==1]
```

Two things follow immediately, and they matter for how the estimation must be set up.

**(i) The `nfa_gdp` law error-corrects to a constant, not to `nfa_bar`.** This corrects caution (a) in
the brief. `nfa_bar` is not the target of the stock law; it is a separately-generated auxiliary that
enters *only* the FEER regressor, built to carry the identical root `(1−theta_nfa)` so that the gap
`(nfa_gdp − nfa_bar)` nets the permanent component at every horizon. `theta_nfa` can therefore be
estimated from a constant-target EC (§2.1–2.3) **and** from the moving-target gap (§2.4); both are
the same parameter, and I do both. [stated]

**(ii) With observed flows, the law is an accounting identity, not a behavioural equation.**
`ca_gap = tb_gap − inc_out_gap` (`:3202`) plus the revaluation leg *is* the balance-of-payments
accumulation of the NIIP. The extra `−theta_nfa·nfa_gdp(−1)` is whatever is left over. In the data
there is exactly one thing left over — the **nominal-GDP denominator**:

```
NFA_t/Y_t = (NFA_{t-1}/Y_{t-1})·(Y_{t-1}/Y_t) + (transactions_t + valuation_t)/Y_t
          = (1 - g_t/(1+g_t))·nfa_{t-1} + flows_t
```

so **`theta_nfa ≡ g/(1+g)`**, the nominal GDP growth rate, *if* the model's flow legs are taken at
their stated coefficient of 1. Any *behavioural* content in `theta_nfa` beyond that has to show up as
a systematic response of the flows to the lagged stock — which is the Bohn test in §2.5.

---

## 2. Estimation

**Data, as constructed (reusing the 2026-07-29 build and saying so).**

- NIIP: ABS 5302 Table 2, `data/abs_rba/abs_5302_iip_niip.xlsx` sheet `Data1`.
  `A3484240C` (position, end of period) for the stock; and — this is what the prior pass did not
  use — the full flow decomposition `A3484236L` (transactions), `A3484237R` (price),
  `A3484238T` (exchange rate), `A3484239V` (other). ABS convention `+ = net LIABILITY`, so
  `NFA = −NIIP`. 151 obs, 1988Q3–2026Q1.
- Nominal GDP: `abs_5206_124` (= `A2304402X`, GDP chain volume SA) × `A2303730T` (GDP IPD, SA) / 100,
  via `get_series`. 4-quarter rolling sum for the annual-GDP denominator.
- Merged sample **n = 148, 1989Q2–2026Q1**. NFA/annual GDP: mean **−50.03pp**, range
  −63.09 to −22.61, last −24.47. *(This reproduces the prior pass's `n=148`, `mean −50.0`,
  span −63.1 to −22.6 exactly.)*
- Mean nominal GDP growth **1.396%/q (5.74% p.a.)** ⇒ `g/(1+g) = 0.01386`.

### 2.1 The ABS decomposition closes — so the identity is testable, not assumed

```
close - (open + transactions + price + fx + other) :  max|err| = 2 $m over 150 quarters
open_t - close_{t-1}                              :  max|err| = 0 $m
```

### 2.2 Accounting-implied `theta_nfa`

```
Δ nfa_q - flows/Y   vs   -[1 - 1/(1+g)]·nfa_q(-1)
    corr = 1.000000     max|err| = 1.499e-03 pp
    OLS (no const)   theta = 0.01408  (se 0.00104)    half-life 48.9 q
```

There is **no residual reversion**. Once the observed BoP flows are in the equation at coefficient
1 — the model's own restriction — the entire remaining movement in NFA/GDP is the denominator.

### 2.3 Structural regression, flow coefficients free (does the model's restriction hold?)

```
Δ nfa_q = c + (-theta)·nfa_q(-1) + b_ca·(transactions/Y) + b_val·(valuation/Y)
  theta = 0.01561 (se 0.00607)   b_ca = 1.0014   b_val = 1.0975   R2 = 0.876   n = 150
imposing b_ca = b_val = 1 (the model's restriction):
  theta = 0.01533 (se 0.00602)   half-life 44.9 q   resid sd 2.52 pp
```

The unit restriction on the flows is **supported** (`b_ca` is 1.00, `b_val` 1.10). `theta_nfa = 0.05`
is `(0.05 − 0.0153)/0.0060 = +5.8` standard errors above this estimate.

### 2.4 Model-consistent gap NLS toward `nfa_bar(theta)` — the brief's caution (a), handled

The gap law implied by `:3185` + `:3200` is `gap_t = (1−θ)·gap_{t−1} + flows_t` with
`nfa_bar_t = (1−θ)·nfa_bar_{t−1} − phi_fo·w_qn_m·pcom_bar_t`, `phi_fo·w_qn_m = 0.0826`. Because
`nfa_bar` depends on `θ`, this is a genuine profile NLS, not a linear regression. `pcom_bar` is built
as a one-sided local-level (RW+noise) trend of `100·ln(GRCPAIAD / GDP-IPD)` — the same commodity
series the model's own `dln_pcom` uses (`prepare_trade_price_data.m:167`), deflated and demeaned —
with the signal-to-noise ratio varied over three settings as robustness.

| `pcom_bar` smoothing `q` | `theta_hat` | se | half-life | SSR@0.014 | SSR@**0.05** | SSR@0.10 |
|---|---|---|---|---|---|---|
| 0.005 | **0.01300** | 0.00109 | 53.0 q | 1064 | **9355** | 46 360 |
| 0.020 | **0.01300** | 0.00115 | 53.0 q | 1165 | **9242** | 45 940 |
| 0.100 | **0.01300** | 0.00120 | 53.0 q | 1280 | **9229** | 45 750 |

Interior minimum, not a corner, in all three. **`theta_nfa = 0.05` carries 8.0–8.7× the SSR of the
optimum.** The moving-target construction does not rescue `0.05`; it lands in the same place as the
constant-target routes.

### 2.5 Is there *behavioural* reversion at all? No.

| test | result |
|---|---|
| ADF, const, 1 lag | `t = +0.094`, implied AR1 root **1.0015** |
| ADF, const, 4 lags | `t = +0.417`, root **1.0076** |
| ADF, const+trend, 1 lag | `t = −0.535`, root 0.9915 (HL 81q) |
| ADF, const+trend, 4 lags | `t = +0.107`, root **1.0019** |
| AR(1) + const | `rho = 1.0092 (se 0.0153)` ⇒ `theta = −0.0092`, **wrong-signed** |
| AR(1) + const + trend | `rho = 0.9960 (se 0.0154)` ⇒ `theta = 0.0040 (se 0.0154)` |
| **Bohn:** `ca/Y_t` on `nfa_{t−1}` | `b = +0.01507` (HACse 0.00965, `t = +1.56`), n = 150 |
| **Bohn** + 2 CA lags | `b = −0.00209` (HACse 0.00239, `t = −0.87`), n = 148 |

5% ADF criticals −2.88 (c) / −3.43 (ct). Nothing comes close. This is the brief's anticipated
outcome — *"a unit-root or near-unit-root result is entirely possible"* — and it is a finding, not a
failure: **`theta_nfa` cannot be fixed by estimation as a behavioural stabiliser either.** The repo
reached the same conclusion by a different route on 2026-06-19
(`research/blocks/households/WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md:137`): *"`theta_nfa` is a
**reduced-form mechanical stock-EC, not an economic stabiliser**."*

---

## 3. What the data-supported `theta_nfa` implies for `G_FEER` — Task 2

**Chain, arithmetic re-verified:** `G_FEER = (w_x_res·w_x − phi_fo·w_qn_m)·(1/theta_nfa)·(alpha_s_nfa/(1−rho_s))·100`
`= (0.513·0.25 − 0.70·0.1180)·(1/θ)·(a/0.225)·100`; at `θ=0.05, a=0.002` → **0.8116**. ✔

| `theta_nfa` | source | half-life | `G_FEER` (a=0.002) | ratio to committed |
|---|---|---|---|---|
| 0.0130 | gap-NLS (§2.4) | 53.0 q | **3.1214** | 3.85× |
| 0.0141 | accounting (§2.2) | 48.9 q | **2.8779** | 3.55× |
| 0.0153 | structural (§2.3) | 44.9 q | 2.6521 | 3.27× |
| **0.0500** | **committed** | **13.5 q** | **0.8116** | 1.00× |
| 0.1000 | — | 6.6 q | 0.4058 | 0.50× |
| 0.2000 | — | 3.1 q | 0.2029 | 0.25× |

**The data-supported values are all on the wrong side.** To reach the FIX-A target of `0.200` while
holding `theta_nfa` at its measured `0.0130`, `alpha_s_nfa` would have to fall to **1.17×10⁻⁴** —
not FIX-A's `4.5×10⁻⁴`.

### 3.1 Against the direct NIIP→RER comparator — treated as a bound

I rebuilt the 2026-07-29 F8 comparator from scratch (ABS 5302 + ABS 5206 + RBA F11 `FXRTWI_full`,
HAC NW L=8, n=148). Reproduction is exact on four of five specifications:

| spec | prior pass | **mine** |
|---|---|---|
| (a) levels | −0.1891 / 0.1615 / −1.17 | **−0.1891 / 0.1615 / −1.17** |
| (b) levels+trend | −0.4022 / 0.1568 / −2.56 | **−0.4022 / 0.1568 / −2.56** |
| (c) HP1600 gap/gap | **+0.0675 / 0.2107 / +0.32** | **+0.0675 / 0.2107 / +0.32** |
| (d) differences | −0.0080 / 0.1469 / −0.05 | **−0.0080 / 0.1469 / −0.05** |
| (e) ADL(1) long run | −0.2154 | −0.2438 *(parameterisation differs; immaterial)* |

Rerun with NFA scaled by **quarterly** GDP — the model's own `nfa_gdp` unit class, see §4.2 — spec
(c) gives **`+0.0498` (HACse 0.0503, `t = +0.99`)**.

The comparator **bounds, it does not ratify.** Two reasons, both stated: (i) valuation endogeneity
runs *against* the model's sign — a depreciation mechanically raises the AUD value of foreign-currency
assets (the model itself carries `nfa_reval = 0.45` for exactly this), which biases the measured
elasticity **down**, so `+0.0498` is a lower bound on any true structural elasticity; (ii) both series
are highly persistent and `R² = 0.006`. A real-TWI variant could **not** be built — no US CPI or
foreign price level exists in `model_data_quarterly.csv`. [assumed-absent]

Taking it as a bound, in commensurate units:

| model object (per unit of `nfa_gdp`) | value | `t` vs data `+0.0498 (se 0.0503)` |
|---|---|---|
| committed `alpha_s_nfa/(1−rho_s)·100` | 0.8889 | **+16.7** |
| FIX-A (`a = 0.00045`) | 0.2000 | **+2.99** |
| implied by the data point estimate | 0.0498 → `a ≈ 1.1×10⁻⁴` | 0 |
| implied by the data 95% upper bound | 0.1484 → `a ≈ 3.3×10⁻⁴` | — |

---

## 4. Identification comparison — Task 3, the decision-relevant part

### 4.1 Side by side

| | **`theta_nfa`** | **`alpha_s_nfa`** |
|---|---|---|
| committed | 0.05 | 0.002 |
| declared in `.mod` | "stock-EC … half-life ~14q" (`:1447`) — no identification claim | "Calibrated small (**unidentified on AU**, like `gamma_x`)" (`:1453`) |
| **identified in AU data?** | **YES, but only as an accounting object** — the nominal-GDP denominator drag, `0.0130–0.0156`, se 0.001–0.006. **NO as a behavioural stabiliser** — unit root, Bohn zero. | **NO.** One weak, endogeneity-contaminated direct regression, `+0.0498 (se 0.0503)`, statistically zero and wrong-signed in both level specs. |
| data verdict on the committed value | **rejected**, `+5.8σ` too fast; SSR 8.0–8.7× the profile minimum | **bounded above**: 18× the point estimate, 6× the 95% upper bound |
| direction the data pull | **DOWN** (0.05 → 0.013) | **DOWN** (0.002 → ~0.0001) |
| effect on the symptom of moving toward data | **WORSE**, `G_FEER ×3.85`, window `0.7677 → 0.8772` | **BETTER**, window `0.7677 → 0.2383` (at `a=1.17e-4`, `θ=0.0130`) |
| live occurrences | **2 equations**: `nfa_gdp` `:3185`, `nfa_bar` `:3200` | **1 equation, 2 branches**: `s_gap` `:3131`, `:3137` |
| blast radius beyond `s_gap` | **YES** — sets the permanent-ToT NIIP anchor `nfa_bar* = −(phi_fo·w_qn_m/θ)·pcom_bar`; measured `−16.52 → −63.54` model units at `θ=0.0130`. Re-scales the ratified perm-ToT scenario and the C19 `phi_fo` sensitivity. | **NO** — nothing else reads it. |
| BK-binding? | **NO** in any regime (B6) | not binding (max\|eig\| moves ≤2×10⁻⁵ across the whole sweep) |

### 4.2 The units point (B8), derived twice

**Route 1 — flow algebra.** `tb_gap = 100·(−w_x·x_gap + w_m·(…)) + w_x_res·w_x·pcom_gap` (`:3177`)
is a quarterly flow expressed as a share of quarterly GDP. Summing such terms into a stock
(`:3185`) with **no `/4` bridge** yields a stock expressed as a share of **quarterly** GDP. Data
confirms the scale: NFA is **−50.0pp of annual GDP = −195.1pp of quarterly GDP**.

**Route 2 — `nfa_bar` steady state, measured.** A permanent 10% commodity price rise raises the
foreign-owner income outflow by `phi_fo·w_qn_m·10 = 0.826` units/quarter. Simulated
`nfa_bar` converges to **−16.519** (analytic `−(0.0826/0.05)·10 = −16.520` ✔). Read as
quarterly-GDP class that is **−4.13pp of annual GDP** — which is exactly what a permanent extra
outflow of 0.83% of annual GDP p.a. error-corrected at 18.5%/yr should produce (`0.826/0.185 =
4.46pp`). Read as annual-GDP class it would be −16.5pp, four times too deep. **Quarterly-GDP class
is the self-consistent reading.** [stated]

Consequence: the model's NIIP→RER level elasticity is `4 × 0.8889 = 3.556` pp of RER per pp of
**annual**-GDP NIIP. The 2026-07-29 comparator compared `0.889` against a per-**annual**-GDP data
estimate — a 4× mismatch **in the lenient direction**. Corrected, `t(0.889) = +16.7`, not `+3.90`;
`t(0.200) = +2.99`, still rejected. This is a *third* independent object mismatch on this chain
and it should be recorded as such.

**Side-check that did NOT settle it, reported for completeness:** I regressed the ABS FX-revaluation
component (`A3484238T`) on `100·dln(TWI)`. In quarterly-GDP class `b = +0.2152` (HACse 0.1471,
`t = +1.46`, R² 0.044); in annual-GDP class `+0.0538`. `nfa_reval = 0.45` sits between them
(2.1× the quarterly estimate, 8.4× the annual). The regression is too weak to adjudicate, so **the
units claim rests on the two derivations above, not on this.** It does however flag that
`nfa_reval = 0.45` — commented as "~45% of GDP net foreign-currency exposure", an *annual*-GDP
figure — may itself be in a different unit class from the flow legs beside it. Separate ticket.

### 4.3 What else would move

- **Changing `theta_nfa`:** every `eps_tot_perm` scenario (the perm-ToT boom, the FEER anchor,
  `C19-phifo-sensitivity`), plus the `nfa_gdp` amplitude on every shock (`nfa_gdp` peak
  `3.730 → 4.969` at `θ=0.0130`), plus a documentation cascade — `theta_nfa`'s half-life is quoted
  in `documentation/_provenance/model_spec/10-trade.md:148,178`, `12-exchange-rate-fx.md:156`,
  `documentation/AUSPAC_WORKING_PAPER.md:8893`, `paper_sections/24-appendix-E-parameters.md:246`,
  and three RDP inventory chunks.
- **Changing `alpha_s_nfa`:** `s_gap` only, hence the commodity→RER profile, the FX→CPI ERPT loop and
  the monetary `s_gap` swing. Contained.

---

## 5. Verdict — all four possibilities, honestly

**(1) `alpha_s_nfa` too big — SUPPORTED, and it is the only workable lever.** Committed `2.0×10⁻³`
against a direct-comparator point estimate of `≈1.1×10⁻⁴` and a 95% upper bound of `≈3.3×10⁻⁴`;
`+16.7σ` in commensurate units. It is declared unidentified in the `.mod` itself, it is the only
parameter in the chain whose reduction fixes the symptom, and it is the only one with a contained
blast radius. **This is the locus, in the sense of "the right place to intervene."**

**(2) `theta_nfa` too small — REFUTED.** This was the live hypothesis and it is dead. `theta_nfa`
would have to be **raised** to ~0.20 (half-life 3.1q) to deliver `G_FEER = 0.2029` by itself. Every
empirical route says the opposite: the accounting counterpart is 0.0141, the gap-NLS 0.0130, the
structural regression 0.0153, and the *behavioural* reversion the model actually wants is a **unit
root**. A 3.1-quarter half-life for AU's NIIP/GDP is not defensible on any reading of the data.

**(3) Both mis-set — TRUE, but they COMPOUND rather than offset.** `theta_nfa = 0.05` *is* wrong
(3.6× too fast vs its identified counterpart), and `alpha_s_nfa = 0.002` *is* too big. But
correcting `theta_nfa` toward the data multiplies the gain by 3.85, so it makes the required
`alpha_s_nfa` correction ~4× **larger**, not smaller. Anyone landing an `alpha_s_nfa` value today is
implicitly betting that `theta_nfa = 0.05` never gets re-opened. **It should be re-opened, and that
is why no `alpha_s_nfa` calibration is safe this pass.**

**(4) The specification itself — PARTLY SUPPORTED, and this is the finding that matters most.**
Three structural problems, in descending order of consequence:

- **(4a) The channel is a level-on-level stabiliser keyed to a stock that is I(1) in AU data.** The
  model makes it stationary by *assumption* (`theta_nfa = 0.05`), and the assumed reversion speed is
  what sets the channel's gain (`1/theta_nfa = 20`). This is structurally the same error the repo
  already diagnosed and fixed for commodity prices — *"never route an I(1) into a stationary gap"*
  (`project_commodity_trend_rearchitecture`). Here the I(1) object is routed in through a
  hand-set reversion rate that is doing double duty as a stationarity device and a gain.
- **(4b) `G_FEER` is not the object being tested (B9).** It is a long-run level gain; the register's
  statistic is a Q8–Q16 window elasticity, and at `θ=0.0130` the two move by 3.85× and 1.14×
  respectively. Any calibration keyed to `G_FEER` and validated on the window is mismatched.
- **(4c) The 4× unit-class mismatch (B8)**, which makes the true over-response larger than recorded
  and which also puts `nfa_reval` in a different class from its neighbours.

**Bottom line for the principal:** the caution *"FIX-A may be correcting the right symptom at the
wrong parameter"* is **resolved: FIX-A is at the right parameter.** But it is calibrating a gain
whose denominator (`theta_nfa`) is a hand-set device the data reject by 5.8σ in the direction that
would make the symptom worse, and it is being validated against comparators that are in the wrong
unit class and about the wrong horizon object. The correct next move is structural, not another
digit on `alpha_s_nfa`.

---

## 6. Recommendation — Task 5

# **NO PARAMETER CHANGE THIS PASS.**

Three independent reasons, any one of which is sufficient:

1. **The target is not yet known to 4×.** Until B8 is adjudicated, we do not know whether the
   quantity to be matched is `0.0498` or `0.0675` per unit of `nfa_gdp`. Landing a calibration on a
   target with a live 4× units question is exactly the failure mode of the last two sessions.
2. **The calibrated object and the tested object are different (B9).** `G_FEER` and the window
   elasticity move by different factors under the very parameter under review.
3. **`theta_nfa = 0.05` is now a known-rejected value (5.8σ) that is CLOSED-by-omission, not
   CLOSED-by-decision.** Re-setting `alpha_s_nfa` today prices in a `theta_nfa` the data reject.
   The two must be decided together or not at all.

**"We now understand which parameter is wrong" is the deliverable**, and it is complete: it is
`alpha_s_nfa`, the gain `1/theta_nfa` that multiplies it is unidentified and mis-set in the adverse
direction, and the channel's specification is the deeper issue.

### 6.1 If the adjudicator nonetheless wants values — measured, REGIME=0, `eps_pcom` 10pp

All from serial Dynare runs on unmodified `au_pac.mod` (exact `T/R` counterfactuals + proper
re-solves for eigenvalues). Baseline row reproduces the committed pins exactly.

| config | elQ1 | elQ4 | elQ8 | elQ13 | elQ20 | peak@q | **window Q8–16** | `G_FEER` | `G_FEER`/4 |
|---|---|---|---|---|---|---|---|---|---|
| **BASE** `θ=0.0500 a=0.002` | 0.0188 | 0.1378 | 0.4153 | 0.8551 | 1.4832 | 4.211@13 | **0.7677** | 0.8116 | 0.2029 |
| `θ=0.0130` (gap-NLS) `a=0.002` | 0.0188 | 0.1389 | 0.4348 | 0.9750 | 2.0566 | 4.994@16 | **0.8772** | 3.1214 | 0.7803 |
| `θ=0.0141` (accounting) `a=0.002` | 0.0188 | 0.1388 | 0.4342 | 0.9711 | 2.0362 | 4.963@16 | **0.8735** | 2.8779 | 0.7195 |
| `θ=0.0200` `a=0.002` | 0.0188 | 0.1386 | 0.4310 | 0.9504 | 1.9306 | 4.801@16 | — | 2.0289 | 0.5072 |
| `θ=0.1000` `a=0.002` | 0.0188 | 0.1363 | 0.3917 | 0.7267 | 0.9865 | 3.637@11 | — | 0.4058 | 0.1014 |
| `θ=0.2000` `a=0.002` | 0.0188 | 0.1336 | 0.3527 | 0.5525 | 0.5081 | 3.037@10 | — | 0.2029 | 0.0507 |
| FIX-A `θ=0.0500 a=0.00045` | 0.0188 | 0.1029 | 0.2321 | 0.3542 | 0.4713 | 1.947@9 | **0.3279** | 0.1826 | 0.0457 |
| `θ=0.0130 a=0.00045` | 0.0188 | 0.1031 | 0.2369 | 0.3836 | 0.6048 | 2.003@9 | — | 0.7023 | 0.1756 |
| **`θ=0.0130 a=0.000117`** (data θ, `G_FEER` held) | 0.0188 | 0.0952 | 0.1915 | 0.2515 | 0.2973 | 1.597@7 | **0.2383** | 0.1826 | 0.0457 |
| `θ=0.0500 a=0` (leg off) | 0.0188 | 0.0924 | 0.1753 | 0.2047 | 0.1898 | 1.488@7 | **0.1971** | 0 | 0 |

**Per-regime `max|eig|`, proper re-solves, serial:**

| config | REGIME=0 (band 1.000000) | REGIME=1 (≤2.221267) | REGIME=2 (≤1.088043) |
|---|---|---|---|
| **BASE** | **1.000000000** | **2.216785046** | **1.087599179** |
| `θ=0.0130 a=0.002` | 1.000000000 | 2.216784974 | 1.087594269 |
| `θ=0.0141 a=0.002` | 1.000000000 | 2.216784977 | 1.087594465 |
| `θ=0.0500 a=0.00045` | 1.000000000 | 2.216786914 | 1.087609774 |
| `θ=0.0130 a=0.000117` | 1.000000000 | 2.216787319 | 1.087611794 |
| `θ=0.0500 a=0` | 1.000000000 | 2.216787467 | 1.087612914 |

All three baseline gate values reproduce **to 9 dp**. Every configuration passes; explosive-root
counts (0 / 11 / 3) are invariant. **No configuration on this chain is BK-binding.**

*If* a single change is eventually authorised, the internally coherent pair is
`theta_nfa = 0.0130` **and** `alpha_s_nfa = 0.000117` — the only combination in the table that is
simultaneously (i) at the data-identified `theta_nfa`, (ii) at a `G_FEER` matching FIX-A's, and
(iii) at a window elasticity (`0.2383`) inside every object-consistent empirical comparator. It is
**not** recommended this pass, for the three reasons above.

---

## 7. Reproduction

Scratch scripts, left in the **session scratchpad, NOT in the repo**
(`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/c8eb04f8-b7df-4c4a-b179-c1fdde59ab8c/scratchpad/`):

| script | output | what it does |
|---|---|---|
| `B_theta_nfa_est.m` | `B_theta_nfa_est_out.txt` | ABS 5302 build, identity check, accounting/AR/ADF/structural/Bohn estimates, `G_FEER` table |
| `B_niip_rer_and_gap.m` | `B_niip_rer_and_gap_out.txt` | independent replication of the F8 direct comparator (3 unit classes) + the gap-NLS profile |
| `B_units_reval.m` | `B_units_reval_out.txt` | the `nfa_reval` unit-class side-check (inconclusive, reported as such) |
| `B_theta_cf.m` | `B_theta_cf_out.txt`, `B_theta_cf_eig.txt` | REGIME=0 `theta_nfa`/`alpha_s_nfa` counterfactuals + eigenvalues |
| `B_theta_cf2.m` | `B_theta_cf2_out.txt` | 3-regime window elasticity + `max|eig|` |
| `B_blast.m` | `B_blast_out.txt` | `theta_nfa` blast radius on the permanent-ToT `nfa_bar` anchor |

`B_theta_cf*.m` / `B_blast.m` are run from `dynare/` with the scratchpad on the path. **All Dynare
runs were serialised, one process at a time.** `au_pac.mod` was never edited; every counterfactual
is a `set_param_value` / `M_.params` perturbation.

**No tracked file was modified. No git operation was performed. No new file was written into the
repo except this report.** Untracked working-tree files present at exit
(`dynare/au_pac_m7fixa.mod`, `dynare/au_pac_A3141*_SCRATCH.mod`, `data/pac_blocks/estimate_phi_pc_narrowing*.m`,
`research/sessions_archive/session_2026-07-29/`, `research/sessions_archive/session_2026-07-30/A_3141_claim_audit.md`) originate from
other agents, not from this one.
