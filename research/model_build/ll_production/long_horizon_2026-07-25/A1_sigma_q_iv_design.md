# A1 — `sigma_q` native re-estimation: IV / SVAR identification design

**Task:** NEXT_STEPS §4.1 (B13 Phase 3) — design a defensible IV and/or SVAR identification of the
belief-IS rate slope `sigma_q`, using **in-repo data only**.
**Author role:** econometric designer. **No model edits were made.** HEAD `0943d68`, tree clean.
**Date:** 2026-07-25. **Deliverable script to be written:** `data/pac_blocks/estimate_belief_is_iv.m`.

---

## 0. Headline verdict

> **INFEASIBLE with in-repo data.** No instrument in the repository satisfies both relevance
> (first-stage F > 10) and a defensible exclusion restriction. The recursive-SVAR fallback is
> **sign-unstable** across ordering, lag length and COVID treatment, so it cannot arbitrate either.
>
> **Recommendation: KEEP `sigma_q = 0.0042`, but not silently.** The evidence produced by this
> exercise is *worse for the current in-file justification than for the current value*: the
> "percent-native posterior 0.0555–0.0648" cited in the `.mod` comment is **prior-dominated, not a
> data estimate**, and the unrestricted projection slope is statistically zero. The correct
> disposition is to **reclassify `sigma_q` from CALIBRATED to IMPOSED (belief–live transmission
> consistency)** with a reproducible inversion formula, and to correct the provenance comment.
>
> The estimator below should still be **built and run**, because the decision rule needs its
> diagnostics on the record and because a future data acquisition (§7) makes it live.

---

## 1. Fact inventory (what is actually in the repo)

### 1.1 The parameter and its equation

| Item | Value / location | Evidence |
|---|---|---|
| `sigma_q = 0.0042` | `dynare/au_pac.mod:1068` | [stated] |
| Belief-IS equation | `dynare/au_pac.mod:1920`: `b_yhat_nm = lambda_q*b_yhat_nm(-1) - sigma_q*(b_i_gap(-1) - b_pi_au_gap(-1)) + delta*b_yhat_us(-1) + phi_g_belief*b_g_gap(-1) + eps_q;` | [stated] |
| `lambda_q = 0.6769`, `delta = 0.0033`, `phi_g_belief = 0.0284` | `au_pac.mod:1066–1074` (ESAT-BVAR 2026-07-03) | [stated] |
| In-file provenance | "CALIBRATED LIVE-CONSISTENT … single-equation slope is unidentified by the gap-on-rate simultaneity … percent-native posterior 0.0555 even under a 0.0648-pinning prior … 0.0042 makes the belief IS transmit a 100bp rate gap to ~−0.33% LR belief gap = the LIVE economy response. Disclosed as calibrated." | [stated] |
| Cross-class doctrine note | `au_pac.mod:4236` — percent-on-percent couplings incl. `sigma_q` are implicitly ~100× stronger than literal OLS | [stated] |
| Downstream copies | **6 of the 9** `dynare/aux/*.mod` companions carry a literal `sigma_q = 0.0042` (`aux_business_inv_m`, `aux_business_inv_nm`, `aux_consumption`, `aux_employment_nm`, `aux_housing_inv`, `aux_pQ_nm`; the `_dd` variants and `aux_housing_trend` do not); `dynare/make_rdp_var_irfs.m:59` carries it too | [stated] |
| **Stale vintage found** | `dynare/forecast_eval.m:28` still carries `lambda_q = 0.6959; sigma_q = 0.0648; delta = 0.1989` — the **pre-2026-07-03** ESAT vintage, three parameter generations behind, and `0.0648` is the un-bridged percent-native number | [stated] — see §8, out of scope for the promotion decision but a real defect |

### 1.2 The existing estimator

`data/pac_blocks/estimate_esat_bvar.m` (241 lines):

- Bayesian SUR (NIW, two-block Gibbs) over 7 belief rows; the IS row is `rows{1}` (line 65).
- **Data sources** [stated]: `data/l2_data_layer.mat` (u_hat, piQ, COVID dummies, dates),
  `dynare/supply_data_sector.mat` (q_nm_lvl, q_m_lvl), `data/trade_price_data.mat` (g_vol,
  dln_pcom, pi_m_obs), `dataset.csv` (au_ygap, au_pi, au_irate, us_ygap, au_irate_bar, au_pi_bar).
  **None of these go through `get_series`** — the estimator reads intermediates directly.
- **Sample:** 1993Q2–2024Q4, **N = 127** [stated, `results_esat_bvar.matport.txt` line 2].
- **All RHS are lagged** (`Lg = @(x) x(smp-1)`, line 60). There is therefore **no contemporaneous
  simultaneity** in the literal sense; see §2.
- **Unit conversion is explicit**: the `conv` map sets `sigma_q → 1/100` (percent-native → model
  units); the transcription footer prints `sigma_q = P.bm{1}(2)/100`. [stated]

### 1.3 The "posterior" is the prior — the single most important finding

From `data/pac_blocks/results_esat_bvar.matport.txt` [stated]:

```
sigma_q   prior mean 0.0648   prior sd 0.0250   post mean 0.0552   post sd 0.0047
lambda sensitivity:  lam=0.10 -> 0.0640 | lam=0.20 -> 0.0552 | lam=0.50 -> 0.0306
```

The row's prior sd is `lam * s0` with `s0 = 0.005/0.2 = 0.025`; at the production `lam = 0.2` the
**effective prior sd is 0.005**, and the **posterior sd is 0.0047**. The data move the parameter by
less than one prior sd of shrinkage. Loosening the prior monotonically drives the estimate **down**
(0.0640 → 0.0552 → 0.0306). [stated from the numbers, [inferred] as to interpretation:] the sample
is pulling toward zero and only the prior is holding `sigma_q` up.

**Pilot confirmation** (§4): unrestricted OLS on the same row gives `sigma_q = 0.0016`
(HAC se 0.0155), i.e. **t = 0.10**.

So the in-file justification sentence — "percent-native posterior 0.0555 even under a 0.0648-pinning
prior" — reads as *data evidence for a small-but-positive slope*. It is not. It is the prior. This
must be corrected regardless of the promotion decision.

### 1.4 Units algebra (fixes the whole conversion chain)

| Object | Class | Units | Evidence |
|---|---|---|---|
| `b_yhat_nm` | **fraction** (log-dev) | 0.01 = 1pp | [stated] B13 §2.2.5; CONTEXT units doctrine |
| `b_i_gap`, `b_pi_au_gap` | **percent** | %/q | [stated] B13 §2.1 |
| `sigma_q` | bridge | fraction output per %/q input | [stated] B13 §2.2.5 |
| `au_irate` in `dataset.csv` | %/q | `au_irate = cash rate / 4` | [stated] `data/build_dataset.m:86` |

Therefore:

```
100bp p.a. cash-rate gap        ==  0.25 in b_i_gap units
sigma_q^model                   ==  sigma_q^percent-native / 100
LR belief gap (%) per 100bp     ==  100 * sigma_q^model * 0.25 / (1 - lambda_q)
                                 =  77.375 * sigma_q^model          (at lambda_q = 0.6769)
```

Checks:
- `sigma_q = 0.0042` → **LR = 0.325%**. Matches the in-file "~−0.33%". ✓ [stated formula, computed here]
- Inversion: `sigma_q = LR* * (1 - lambda_q) / 25`. With `LR* = 0.33` → **0.004265**. The in-file
  0.0042 corresponds to `LR* = 0.3250%`. [inferred] — this is how the calibration was solved.
- ESAT percent-native 0.0552 → model **0.000552** → **LR = 0.0427%**. That is **7.6× weaker** than
  the live economy.
- Live anchor on the record: `dynare/CURRENT_IRF_PINS.txt:98` — 100bp `eps_i`, `yhat_au` trough
  **VAR −0.3694%** | MCE −0.4104% | HYBRID −0.4149%. [stated] The belief VAR is used in REGIME=0,
  so **−0.3694%** is the like-for-like live comparator; the mod's "~−0.33%" is the sustained-gap LR
  metric, a different (slightly smaller) object. **This ~11% metric mismatch is itself an open
  audit item** — see §6 K3.

### 1.5 Candidate instruments actually present in the repo

Read via `get_series` from `data/model_data_quarterly.csv` (1947Q1–2026Q2 grid):

| Series | Content | Coverage | n | Verdict |
|---|---|---|---|---|
| `GRCPAIUSD` | RBA commodity price index, USD | 1982Q3–2026Q2 | 176 | relevant-ish, **not excludable** |
| `GRCPAIAD` | RBA commodity price index, AUD | 1982Q3–2026Q2 | 176 | endogenous (contains AUD) |
| `GDPC1` | US real GDP (FRED) | 1947Q1–2026Q1 | 317 | **not excludable** (`delta` leg is already in the equation but the exclusion needs *no other* channel) |
| `OECDNAEXKP01IXOBSAQ` | OECD total GDP index | 1962Q1–**2023Q3** | 247 | **not excludable**; also ends 2023Q3 → truncates sample |
| `CHNPRINTO01IXPYM` | China IP, yoy | 1999Q1–**2023Q4** | 100 | **not excludable**; short |
| `FXRTWI_full` | AUD trade-weighted index | 1970Q2–2026Q2 | 225 | **endogenous** (jointly determined with the cash rate) |
| `FCMYGBAG2D` / `FCMYGBAG10D` | AU govt 2y/10y yields | **2013Q2/Q3**–2026Q2 | 52 / 53 | **too short**; also endogenous |
| `au_10y` (`data/manual_data_quarterly.csv`) / `au_i10` (`extended_dataset.csv`) | AU 10y | full sample | — | endogenous; not in `model_data_quarterly` so violates the get_series doctrine |

**Explicitly searched for and NOT present** [assumed-absent, verified by grep across `data/` and `research/`]:

- Any RBA cash-rate **futures / OIS / announcement-window surprise** series.
- Any published **monetary-policy shock** series (Romer–Romer, Beckers, high-frequency).
- Any **RBA SMP forecast vintages** (needed for a forecast-orthogonalised shock).
- Any **US/foreign policy rate** (no FEDFUNDS/DFF/TB3MS anywhere; `dataset.csv` carries only
  `us_ygap` and `us_pi`).
- `data/abs_rba/rba_f2_capital_market_yields.csv` **is** daily, but starts **20-May-2013** (3,208
  non-blank obs) and holds **bond yields only, no cash rate**. A daily "Kuttner-style" surprise
  cannot be constructed from it, and 2013+ is the least informative sub-period (ELB-adjacent).
- `data/abs_rba/rba_g02_commodity.csv` is a **corrupt HTML block page**, not data.

---

## 2. Why the equation is under-identified (state this correctly — the in-file text is imprecise)

The `.mod` comment attributes the problem to "gap-on-rate simultaneity". Strictly, **every RHS term
is lagged**, so there is no within-period simultaneity. The two real problems are:

**(P-A) Policy foresight / omitted information (an OVB problem).**
`eps_q` is the one-step forecast error *of the 9-state belief companion*. The RBA's information set
at `t-1` is strictly larger (it publishes 2-year forecasts). If the RBA tightens at `t-1` because it
foresees a positive demand shock at `t`, then `Cov(i_{t-1}, eps_q_t) > 0`, so the coefficient on
`-(i - pi)` is biased **toward zero (or negative)**. Deeper lags `i_{t-2}, i_{t-3}` do **not** fix
this: RBA foresight spans multiple quarters, so they are correlated with `eps_q_t` too. This kills
the "internal lag instrument" route on assumption, before any weak-instrument concern.

**(P-B) Successful systematic stabilisation (a Sims/Goodfriend problem).**
`sigma_q` is asked to reproduce the *transmission* of a policy **shock**. A reduced-form projection
of the gap on the lagged rate identifies the *historical partial correlation under systematic
policy*. If policy has been stabilising, that correlation shrinks toward zero **even when true
transmission is strong**. So the projection slope and `sigma_q` are **not estimates of the same
object**, and "the OLS number is small" is not, by itself, evidence against 0.0042.

Both problems are only solved by isolating exogenous variation in the policy rate. That requires an
instrument that (i) moves the cash rate and (ii) has **no other route into AU non-mining demand**.

**The exclusion test to apply, stated once:**
> *Does the candidate shift AU non-mining market-sector demand through any channel other than the
> policy rate?* If the **model itself wires such a channel**, the instrument is excluded by the
> project's own structure and may not be used.

Applying it to the repo candidates:

- **Commodity prices** — FAIL. `au_pac.mod` routes `dln_pcom`/`pcom_gap` into mining output, mining
  investment, the ToT income channel (`alpha_prop_com`), the fiscal windfall, the belief Phillips
  (`gamma_oil_belief`) and the exchange rate. The model asserts multiple direct channels.
- **US / OECD / China demand** — FAIL. `delta*b_yhat_us(-1)` is already the direct leg *in this very
  equation*; the exclusion restriction would require that world demand affects `b_yhat_nm` **only**
  through `delta` (already conditioned on) and the rate — contradicted by the trade block, the
  non-market international-education leg (`beta_nmk_xed`) and `psi_qm_wd`.
- **TWI** — FAIL. Jointly determined with the policy rate; the model has explicit FX→trade→demand legs.
- **Term spread** — FAIL. It is a forward policy-expectation object; it prices the same anticipated
  demand that contaminates `eps_q` (that is precisely P-A, restated).
- **Deeper own lags of the rate** — FAIL on P-A.

**Conclusion: the in-repo instrument set is empty on exclusion grounds alone.** The pilot in §4 then
shows it is *also* empty on relevance grounds, which is a useful independent confirmation but not
the binding constraint.

---

## 3. Estimator design (build it anyway — the diagnostics are the deliverable)

### 3.1 Estimating equation (percent-native, exactly the ESAT `rows{1}` design)

```
ynm_t = c + lambda_q * ynm_{t-1}
          + sigma_q * [ -( i_gap_{t-1} - pi_gap_{t-1} ) ]        <-- endogenous regressor
          + delta   * us_{t-1}
          + phi_g   * ggap_{t-1}
          + Gamma'  * D_t                                        <-- 6 COVID dummies
          + eps_t
```

- `ynm` = 100 × (log `q_nm_lvl` − HP1600 trend), pp.
- `i_gap` = `au_irate − au_irate_bar` (%/q); `pi_gap` = `au_pi − au_pi_bar` (%/q).
- `us` = `us_ygap` (pp); `ggap` = 100 × HP1600 gap of log `g_vol` (pp).
- `D` = `del_20Q1 … del_21Q2` (6 COVID dummies from `l2_data_layer.mat`).
- **Endogenous regressor:** `x_{t-1} ≡ -(i_gap_{t-1} - pi_gap_{t-1})`, the negative real cash-rate gap.
- **Exogenous regressors (included instruments):** `1, ynm_{t-1}, us_{t-1}, ggap_{t-1}, D_t`.

### 3.2 Specification test to run first (cheap, informative)

Estimate the **unrestricted** variant with separate coefficients on `i_gap_{t-1}` and
`pi_gap_{t-1}`, and Wald-test the real-rate restriction `beta_i = -beta_pi`. HAC-robust. Report the
p-value. If the restriction is rejected, the "real rate" reading of the equation is itself
questionable and that belongs in the disclosure.

### 3.3 Instrument sets to report (all reported, **none endorsed**)

| Set | Instruments (all lagged) | Relevance argument | Exogeneity argument | Status |
|---|---|---|---|---|
| Z1 | `dln GRCPAIUSD_{t-1}, _{t-2}` | Commodity terms of trade drive AU inflation and hence the RBA reaction function | AU is a price-taker in world commodity markets at quarterly frequency | **REJECTED** on exclusion (model wires 5+ direct channels) |
| Z2 | `dln GDPC1_{t-1}, _{t-2}` | World cycle → AU cycle → policy | US GDP is exogenous to AU | **REJECTED** on exclusion (trade + `delta` leg already conditioned) |
| Z3 | `dln FXRTWI_full_{t-1}, _{t-2}` | FX enters the reaction function via import prices | — | **REJECTED**: endogenous |
| Z4 | `(au_10y − cash)_{t-1}, _{t-2}` | Term spread predicts the policy path | — | **REJECTED**: prices the anticipated demand (P-A); also violates get_series doctrine |
| Z5 | `x_{t-2}, x_{t-3}, x_{t-4}` | Rate persistence | Predetermined | **REJECTED** on P-A (multi-quarter foresight) |
| Z6 | Z1 ∪ Z2 ∪ Z4 (overidentified) | — | — | **REJECTED**; reported only to produce a Hansen J and an AR set |

### 3.4 Diagnostics, thresholds, inference

- **First stage:** regress `x_{t-1}` on included instruments + excluded instruments.
  Report (a) partial R², (b) homoskedastic F, (c) **HAC-robust Wald F** on the excluded instruments
  (for one endogenous regressor this equals the Kleibergen–Paap rk Wald F), (d) the
  **Montiel Olea–Pflueger effective F**.
  **Thresholds:** `robust F > 10` is the *minimum* gate; `effective F > 23.109` is required for the
  5% worst-case-bias claim. Below 10 → the 2SLS point estimate is **not reportable as a point
  estimate**, only the AR set is.
- **Overidentification:** two-step GMM **Hansen J** (report Sargan too for comparability), with
  `p ≥ 0.10` required. State in the output that J tests only the *overidentifying* restrictions and
  **cannot validate** the set — a set that is uniformly invalid can pass J.
- **HAC:** Newey–West, Bartlett kernel, **fixed bandwidth 4** (one year at quarterly frequency;
  Newey–West rule `floor(4*(T/100)^(2/9))` = 4 at T ≈ 127). Report Andrews-automatic bandwidth as a
  secondary column.
- **Weak-IV-robust inference:** **Anderson–Rubin** 95% set for `sigma_q` on a grid
  `-3.0 : 0.005 : 3.0` (percent-native). This is the operative inference whenever robust F < 10.
- **Samples:** (S1) 1993Q2–2024Q4, N = 127 — *must reproduce the ESAT sample exactly*;
  (S2) extended to the current supply vintage (1990Q1–2025Q4 grid → N ≤ 131);
  (S3) pre-COVID 1993Q2–2019Q4. COVID dummies always included in S1/S2.
- **Unit conversion, applied once at the end:** `sigma_q^model = sigma_q^percent-native / 100`;
  then print `LR% = 77.375 * sigma_q^model` alongside every candidate.

---

## 4. Pilot diagnostics already run (Python, indicative only)

MATLAB is **not on PATH in this session** (`which matlab` → not found), so the design was pre-tested
in Python against the same raw inputs. **Caveats:** `ggap` was omitted (the E4 fiscal control);
`ynm` was rebuilt from `supply_data_sector.mat` on the 1990Q1–2025Q4 grid (144q) while ESAT used the
2024Q4-vintage `l2` alignment; HP1600 applied over the full available span. Numbers are therefore
**indicative, not reproductions**. Script: `scratchpad/pilot_sigma_q.py`, `pilot2.py`, `pilot3.py`.

**(A) Unrestricted OLS, percent-native, N = 131**

```
lambda_q = 0.7163 (0.0711)    sigma_q = 0.0025 (HAC 0.0161)   delta = 0.0028 (0.0038)
-> model units 0.000025   ->  LR per 100bp = 0.002%
```

With a constant and full controls: `sigma_q = 0.0016 (HAC 0.0155), t = 0.10`. **Statistically zero.**

**(B) First-stage relevance for `x_{t-1}` (controls: `ynm_{t-1}, us_{t-1}, D`)**

| Instrument set | F | N |
|---|---|---|
| `dpcom_usd_{t-1,t-2}` | **5.08** | 129 |
| `dGDPC1_{t-1,t-2}` | **1.31** | 129 |
| `dTWI_{t-1,t-2}` | **1.43** | 129 |
| `slope_{t-1,t-2}` | **3.08** | 130 |
| `x_{t-2..t-4}` | **6.01** | 128 |
| pooled (dpcom+dGDPC1+slope) | **5.89** | 129 |

**Every set fails F > 10.** The strongest is 6.0. This is weak-instrument territory independently
of the exclusion failures.

**(C) 2SLS (illustrative; exclusion NOT defended)**

```
dpcom_usd      sigma_q =  0.0147 (0.0379)   Sargan J = 0.35 df 1
dGDPC1         sigma_q = -0.0623 (0.0822)   J = 0.83 df 1
dTWI           sigma_q =  0.0840 (0.0845)   J = 0.86 df 1
slope          sigma_q =  0.0315 (0.0492)   J = 0.01 df 1
x_{t-2..4}     sigma_q =  0.0017 (0.0289)   J = 3.15 df 2
pooled         sigma_q =  0.0016 (0.0258)   J = 2.06 df 3
```

Point estimates wander over `[-0.062, +0.084]` with SEs 2–5× the estimates and **sign flips** —
the textbook signature of weak instruments. J never rejects, which under weak instruments is
uninformative.

**(D) Anderson–Rubin 95% set** (Z6 = `dpcom_{t-1,t-2}, slope_{t-1}, dGDPC1_{t-1}`, N = 129, q = 4)

```
AR 95% set (percent-native):  [-0.0900, +0.0950]
   contains 0                    : YES
   contains 0.0552 (ESAT)        : YES
   contains 0.42  (= model 0.0042): NO
```

**Read this carefully.** The AR set *excludes* the calibration — but the set is only a valid
confidence set **if the instruments are valid**, and §2 establishes they are not. Under invalid
instruments the AR set is a confidence set for the wrong parameter. It is reported here because the
decision rule (§5) must confront it, not because it is decisive. Its upper bound
0.095 percent-native → model 0.00095 → **LR = 0.0735%**, still 4.4× weaker than the live economy.

**(E) Information-augmented projections** (adding candidate variables as *controls*, not instruments —
the OVB-reduction robustness)

```
baseline            lam=0.699  sigma_q= 0.0016 (0.0155)  t= 0.10
+dpcom_usd(-1)      lam=0.698  sigma_q= 0.0011 (0.0162)  t= 0.07
+dTWI(-1)           lam=0.706  sigma_q=-0.0001 (0.0157)  t=-0.01
+slope(-1)          lam=0.699  sigma_q= 0.0005 (0.0159)  t= 0.03
+dpcom+dTWI+slope   lam=0.705  sigma_q=-0.0014 (0.0166)  t=-0.09
+qm(-1)+u(-1)       lam=0.500  sigma_q=-0.0109 (0.0124)  t=-0.89
+all                lam=0.501  sigma_q=-0.0086 (0.0141)  t=-0.61
```

Widening the information set does **not** restore a positive slope — it pushes it slightly negative.
So P-A (foresight OVB) is *not* the whole story; P-B (successful stabilisation) is doing real work.

**(F) Recursive SVAR, `Y = [ynm, qm, pi_gap, u, i_gap]`, Cholesky, `i` ordered LAST, 100bp impact**

| Spec | N | `ynm` trough (pp) @h | cum `ynm` / cum `i` |
|---|---|---|---|
| full 1993–2025, p=2, no dummies | 126 | −0.0363 @1 | **+0.0047** |
| full, p=2, COVID dummies | 126 | −0.0159 @6 | **+0.0080** |
| pre-COVID ≤2019Q4, p=2 | 106 | −0.0031 @17 | **+0.2902** |
| pre-COVID ≤2019Q4, p=4 | 104 | −0.0146 @4 | **+0.2770** |
| full, p=4, COVID dummies | 124 | −0.0528 @4 | **−0.0972** |

Ordering robustness (full, dummies, p=2): moving `qm` around leaves the answer unchanged; dropping
to a 4-var `[ynm, u, pi, i]` gives cum ratio **−0.2000**, and a 3-var `[ynm, pi, i]` gives **−0.1058**.

**The cumulative multiplier flips sign** (+0.29 pre-COVID vs −0.20 in the small system). The
recursive SVAR does **not** identify AU monetary transmission on this sample.

**(G) Belief companion under each candidate** (9-state companion rebuilt exactly as
`companion_local()` in `estimate_esat_bvar.m`, `eps_i` normalised to a 0.25 impact on `i_gap`)

| `sigma_q` (pct-native → model) | `ynm` trough @h | cum `ynm`/cum `i` | LR sustained-100bp |
|---|---|---|---|
| 0.0552 → 0.000552 (ESAT) | −0.0249 @4 | −0.1725 | **−0.0427%** |
| **0.4200 → 0.004200 (LIVE, in-file)** | **−0.1897 @4** | **−1.3835** | **−0.3250%** |
| 0.0025 → 0.000025 (OLS) | −0.0011 @4 | −0.0077 | −0.0019% |

Live comparator: `CURRENT_IRF_PINS.txt` VAR-regime `yhat_au` trough **−0.3694%** per 100bp `eps_i`.
Note the belief companion at 0.0042 troughs at −0.19%, i.e. **about half** the live trough — because
the belief `i_gap` path (AR at `a1_i = 0.85`) decays faster than the live model's endogenous rate
path. So the calibration is consistent on the **sustained-gap LR metric** (0.325% vs "~0.33%") but
only ~51% on the **shock-IRF trough metric**. **This metric ambiguity is an open item (§6 K3).**

---

## 5. DECISION RULE (for the adjudicator — apply mechanically)

Let `s_hat` be a candidate in **percent-native** units and `s_model = s_hat / 100`.
Define `LR(s_model) = 77.375 * s_model` (percent, per sustained 100bp).
Live anchors: `LR* = 0.33%` (sustained-gap metric, in-file) and `TROUGH* = 0.3694%`
(`CURRENT_IRF_PINS.txt`, REGIME=0/VAR).

### 5.1 PROMOTE requires **all** of P1–P5

**P1 — Relevance.** HAC-robust first-stage F on the excluded instruments **≥ 10** in sample S1,
**and** Montiel Olea–Pflueger effective F **≥ 23.109**, **and** the AR 95% set is bounded.
*Pilot: max F = 6.01. FAILS.*

**P2 — Validity.** Hansen J p ≥ 0.10 with ≥ 2 overidentifying restrictions, **and** every
instrument in the promoting set passes the §2 exclusion test in writing — i.e. **no channel from
that instrument into `b_yhat_nm` is wired anywhere in `au_pac.mod` other than through the policy
rate.** Z1–Z6 all fail this clause by inspection of the model's own equations.
*Pilot: FAILS (exclusion), regardless of J.*

**P3 — Sign & significance.** `s_hat > 0` **and** the AR 95% set lies entirely in `(0, ∞)`.
*Pilot AR set = [−0.090, +0.095], contains 0. FAILS.*

**P4 — Stability.** `s_hat` varies by **≤ ±30%** across {S1, S2, S3} × {instrument lag depth 2, 4},
with **no sign flips**.
*Pilot 2SLS spans [−0.062, +0.084] with sign flips. FAILS.*

**P5 — Consistency confrontation (mandatory disclosure, gates the promotion path).**
Report `LR(s_model)` and the belief-companion `ynm` trough at `s_model`. Then:
- **P5a** — if `LR(s_model) ∈ [0.25%, 0.45%]` (±~⅓ around the live 0.33–0.37% band):
  **promote**; belief–live transmission consistency is preserved by the estimate itself. Record
  that the calibration was *vindicated by data*, not overturned.
- **P5b** — if `LR(s_model)` falls **outside** that band, promotion is permitted **only** with all
  of: (i) an explicit written statement of the belief–live inconsistency being created, quantified
  as `LR(s_model)` vs `LR*` and as the trough ratio vs `TROUGH*`; (ii) execution of the **full
  regen cascade** (below); (iii) **explicit human sign-off**, because promoting knowingly destroys
  the property `0.0042` was constructed to deliver. An agent may **not** take P5b unilaterally.

**Regen cascade triggered by any change to `sigma_q`** (scope it before promising a promotion):
`dynare/au_pac.mod:1068` → the **6** `dynare/aux/*.mod` companions carrying `sigma_q = 0.0042`
→ h-vector regeneration (`h_pac_*` loadings on `i_gap`/`pi_au_gap`) → PAC weight re-solve →
`dynare/make_rdp_var_irfs.m:59` → all three BK gates (`check_bk_var`, `check_bk`,
`DYN_FLAGS="-DREGIME=1" check_bk`) → `dynare/aux/check_tier3_sync.sh` → `repin_irf.m` →
RDP/paper re-pin. **This is a multi-session change, not a parameter edit.**

### 5.2 KEEP (default) — trigger and obligations

**KEEP** if **any** of P1–P4 fails. *On the pilot evidence, P1, P2, P3 and P4 all fail → KEEP.*

KEEP is **not** "do nothing". It carries mandatory, **documentation-only** obligations (no parameter
value changes, no `.mod` numeric edits):

- **K1 — Correct the provenance comment at `au_pac.mod:1068`.** The clause "percent-native posterior
  0.0555 even under a 0.0648-pinning prior" implies data support that does not exist. Replace with
  the honest statement: prior sd 0.005 vs posterior sd 0.0047; prior-tightness sensitivity
  0.0640/0.0552/0.0306 at λ = 0.1/0.2/0.5; unrestricted HAC OLS 0.0016 (se 0.0155, t = 0.10);
  information-augmented projections in [−0.011, +0.002]; AR 95% set [−0.090, +0.095] percent-native
  under an instrument set whose exclusion restriction the model's own wiring refutes.
- **K2 — Record that the AR set excludes the calibration** and that this is *not* decisive, with the
  §2 reason (invalid instruments ⇒ confidence set for the wrong parameter; plus P-B: the projection
  and `sigma_q` are different objects under systematic stabilisation).
- **K3 — Reclassify `sigma_q` from CALIBRATED to IMPOSED.** Under project policy ("impose theory
  targets, estimate what is identified, calibrate only if unidentified"), belief–live transmission
  consistency **is** a theory/consistency target: the belief VAR is the agents' forecasting rule and
  must not systematically misprice the policy transmission the live model generates. State the
  inversion explicitly in-file: `sigma_q = LR* * (1 - lambda_q) / 25`, and record that `0.0042`
  corresponds to `LR* = 0.3250%`. **Also record the open metric ambiguity**: on the shock-IRF trough
  metric the belief companion reaches only −0.19% vs the live −0.3694% pin, i.e. ~51%. Decide (in a
  follow-up) which metric is the target and make the number *reproducible* rather than hand-set.
- **K4 — Log the stale vintage** in `dynare/forecast_eval.m:28` (`lambda_q=0.6959, sigma_q=0.0648,
  delta=0.1989`) as a separate defect. It is a **units bug as well as a vintage bug**: `0.0648` is
  the un-bridged percent-native number sitting where a model-unit number belongs (a 100× error), and
  it is the exact defect the 2026-07-03 note says was fixed in the `.mod`. Not part of this decision.

### 5.3 ESCALATE — the one branch that is neither

**ESCALATE to a human** if **P1 and P2 both pass** (a genuinely relevant *and* defensibly excludable
instrument appears — realistically only after the §7 acquisition) **but** P5a fails, i.e. the
credible estimate is bounded away from the live-consistent value. That is the genuinely hard case:
real evidence that beliefs are less rate-sensitive than the live economy, against an internal
consistency requirement. Do not resolve it silently in either direction. Present:
`s_model`, its AR set, `LR(s_model)` vs `LR* = 0.33%`, the trough vs `TROUGH* = 0.3694%`, and the
cost of the regen cascade.

### 5.4 Rule summary table

| Branch | Trigger | Action |
|---|---|---|
| **PROMOTE** | P1∧P2∧P3∧P4∧P5a | Replace 0.0042, run full regen cascade, re-pin |
| **PROMOTE (gated)** | P1∧P2∧P3∧P4∧P5b | Human sign-off required; cascade; disclose the inconsistency created |
| **KEEP** | ¬(P1∧P2∧P3∧P4) | Keep 0.0042; execute K1–K4 documentation obligations |
| **ESCALATE** | P1∧P2 pass, P5a fails | Human decision; no unilateral action |

**Verdict on the pilot evidence: KEEP + K1–K4.**

---

## 6. What would most change this verdict

1. A **relevant and excludable instrument** (§7 D1/D2). This is the binding constraint.
2. Evidence that the **live −0.3694% trough itself** is wrong. `sigma_q` inherits whatever the live
   model says; if the live monetary transmission is re-pinned, `sigma_q` moves mechanically under
   K3's inversion, without any new econometrics.
3. A **decision on the matching metric** (sustained-gap LR vs shock-IRF trough). If the trough metric
   is adopted, the consistent `sigma_q` is roughly **double** the current 0.0042 — a change of the
   same order as anything the econometrics could deliver, obtained at zero data cost. **This is the
   highest-value follow-up in the whole item.**

---

## 7. Data acquisition that would unblock a real identification

**D1 (first-best) — AU monetary-policy surprise series.**
Announcement-window changes in **ASX 30-day interbank cash rate futures** (and 90-day bank bill
futures for the path factor) around RBA Board decision times, 1993–present, aggregated to quarterly
sums. Exclusion holds **by construction** (a 30-minute window around the announcement cannot contain
the quarter's demand shock). AU applications typically achieve first-stage F well above 20. With
this in hand the right estimator is **LP-IV / Proxy-SVAR**, not 2SLS on a projection: regress
`ynm_{t+h}` on the instrumented policy rate for `h = 0..16`, then minimum-distance `sigma_q` to the
resulting IRF using the belief companion. Source: ASX historical futures settlement data, or an
already-published AU shock series (e.g. RBA RDP monetary-surprise datasets).
**Volume:** one column, ~130 quarterly observations. **Blocker:** not in repo; requires network.

**D2 (second-best) — RBA Statement on Monetary Policy forecast vintages.**
Published SMP forecasts of GDP growth, unemployment and trimmed-mean CPI at 1–2 year horizons,
1993–present, digitised into a quarterly panel. Enables a **Romer–Romer forecast-orthogonalised**
cash-rate change: project the policy change on the RBA's own forecasts and forecast revisions, and
use the residual. This directly removes P-A (foresight OVB). It does **not** remove P-B, so it is
strictly weaker than D1, but it is publicly available in full.
**Volume:** ~6 columns × ~130 quarters. **Blocker:** requires scraping the SMP archive.

**D3 — what does NOT unblock it.** Extending the sample, refreshing the ABS vintage, adding more
in-repo controls, or a longer daily F2 file. The SVAR instability in §4(F) is a
regime/systematic-policy problem, not a data-availability problem; and every in-repo candidate fails
exclusion on the model's own wiring, which no amount of additional AU macro data repairs.

---

## 8. Implementation recipe — `data/pac_blocks/estimate_belief_is_iv.m`

Mechanical, for a Sonnet coder. **Read-only w.r.t. the model: do not edit `au_pac.mod`, any
`dynare/aux/*.mod`, or any parameter anywhere.** Output is a `.matport.txt` report only.

**Output file:** `data/pac_blocks/results_belief_is_iv.matport.txt`
**Run:** `matlab -sd data/pac_blocks -batch "estimate_belief_is_iv"` (or from repo root with the
path added — match whatever the sibling estimators do).

### Step 0 — Header
```matlab
% estimate_belief_is_iv.m -- IV/SVAR identification attempt for the belief-IS rate slope sigma_q.
% Design: research/model_build/ll_production/long_horizon_2026-07-25/A1_sigma_q_iv_design.md
% READ-ONLY w.r.t. the model. Produces evidence for the A1 decision rule; changes no parameter.
clear; clc; rng(20260725);
projectdir = fullfile(fileparts(mfilename('fullpath')), '..', '..');
addpath(fullfile(projectdir,'data','pac_helpers'));
addpath(fullfile(projectdir,'data'));            % get_series
```

### Step 1 — Reproduce the ESAT sample **exactly**
Copy `data/pac_blocks/estimate_esat_bvar.m` **lines 23–58 verbatim** (the `%% 1. Data assembly`
block through `fprintf('sample: ...')`). This gives `dts, kL2, yagg, pi_gap, i_gap, us, u, ynm, qm,
ggap, DUM, smp, Lg, Cn, D, nd`. Do **not** re-derive them — identical construction is what makes the
result comparable to the ESAT posterior.

**Self-asserting probe (repo convention — make the script fail loudly if the sample drifts):**
```matlab
assert(numel(smp)==127, 'A1: sample changed (N=%d, expected 127) -- ESAT comparability broken', numel(smp));
assert(year(dts(smp(1)))==1993 && quarter(dts(smp(1)))==2, 'A1: sample start moved');
assert(year(dts(smp(end)))==2024 && quarter(dts(smp(end)))==4, 'A1: sample end moved');
```
If the vintage has since moved, **do not silently proceed** — print the new window, set a flag, and
report both S1-as-found and S2-extended separately.

### Step 2 — Instrument block, **via `get_series`** (doctrine: estimators read `get_series`)
```matlab
gs = @(nm) getfield(struct(), 'x');   % placeholder -- use the real two-output form:
[d_pc, v_pc]   = get_series('GRCPAIUSD','Q');            % RBA commodity index, USD
[d_us, v_us]   = get_series('GDPC1','Q');                % US real GDP
[d_twi,v_twi]  = get_series('FXRTWI_full','Q');          % AUD TWI
[d_oe, v_oe]   = get_series('OECDNAEXKP01IXOBSAQ','Q');  % OECD GDP index (ends 2023Q3)
[d_cn, v_cn]   = get_series('CHNPRINTO01IXPYM','Q');     % China IP yoy (1999Q1-2023Q4)
```
Convert each to `100*diff(log(.))` (China IP: also `100*diff(log(.))` of the index; document that it
is a yoy index so the transform is a growth-of-growth — report it, do not promote on it). Align onto
`dts` with the same `align_by_key(key(d), v, kL2)` helper the ESAT script uses. Then take
`Lg(.)`/`lag2` selections on `smp`.

Term spread (`au_10y - au_cash_rate`) is **only** available in `data/manual_data_quarterly.csv` /
`extended_dataset.csv`, not in `model_data_quarterly.csv`. Read it via the L2/extended route the ESAT
script already uses, and **label it explicitly in the report as a get_series-doctrine exception,
reported-but-rejected**.

### Step 3 — Block A: OLS baseline + real-rate restriction test
- `ols_with_se.m` in `pac_helpers` for the point estimates; add a local Newey–West (Bartlett, L = 4)
  covariance — check whether `ols_with_se.m` already offers HAC before writing your own.
- Report `lambda_q, sigma_q, delta, phi_g` with HAC SEs and t-stats, N, R².
- **A2:** unrestricted `beta_i`, `beta_pi`; HAC Wald test of `beta_i = -beta_pi`; report p.

### Step 4 — Block B: information-augmented projections
Re-run Block A adding, one at a time and then jointly: `dln pcom_{t-1}`, `dln TWI_{t-1}`,
`slope_{t-1}`, `qm_{t-1}`, `u_{t-1}`. Report the `sigma_q` path. Label clearly: **OVB-reduction
robustness, not an IV.**

### Step 5 — Block C: first stage
For each set Z1…Z6: regress `x_{t-1} = -(i_gap-pi_gap)_{t-1}` on `[1, ynm_{t-1}, us_{t-1},
ggap_{t-1}, D]` + Z. Report partial R², homoskedastic F, **HAC-robust Wald F**, and the
**Montiel Olea–Pflueger effective F**. Print `PASS/FAIL` against **10** and against **23.109**.

### Step 6 — Block D: 2SLS / two-step GMM
For each set: 2SLS point estimate, HAC SEs, **Hansen J** (+ Sargan), df, p-value. Print, beside each
`sigma_q`, its model-unit value `/100` and `LR% = 77.375 * s_model`. Print the boilerplate warning
that J cannot validate a uniformly invalid set.

### Step 7 — Block E: Anderson–Rubin set
Grid `-3.0 : 0.005 : 3.0` percent-native. For each `s`, form `r = ynm - s*x`, and test the excluded
instruments in `r ~ [included] + Z` with a HAC-robust Wald F against `F_{q, N-k}` at 5%. Report
`[lo, hi]`, whether the set is bounded/empty/unbounded, and membership of `{0, 0.0552, 0.42}`.

### Step 8 — Block F: recursive SVAR + minimum-distance
- `Y = [ynm, qm, pi_gap, u, i_gap]`, Cholesky, **`i_gap` ordered LAST**.
  *Identifying assumption, state it verbatim in the output:* "the policy rate responds within the
  quarter to `ynm, qm, pi, u`, but none of them responds within the quarter to the policy shock.
  This is the standard CEE recursive assumption. It is **not testable**, and at quarterly frequency
  the zero-impact restriction on output is the assumption doing all the work."
- Specs: `p ∈ {2,4}` × sample `{S1/S2 full, S3 pre-COVID}`, COVID dummies as exogenous regressors in
  the full-sample runs. Normalise the shock so the **impact `i_gap` = 0.25** (= 100bp p.a.).
- Report per spec: `ynm` trough and horizon, `sum(irf_ynm)/sum(irf_i)` over 25q, and a
  **sign-stability flag** (PASS only if **all** specs give trough < 0 **and** cum ratio < 0).
- **Minimum distance:** rebuild the 9-state belief companion by copying `companion_local()` from
  `estimate_esat_bvar.m` (states `1 ynm, 2 qm, 3 nmk, 4 dw, 5 i, 6 pi, 7 u, 8 us, 9 g`), shock
  `eps_i` via `x0 = A0 \ e5` rescaled so `x0(5) = 0.25`, and solve
  `s_MD = argmin_s sum_{h=0..16} ( irf_belief_ynm(h; s) - irf_svar_ynm(h) )^2`
  by 1-D golden section / `fminbnd` over `s ∈ [-1, 2]` percent-native (the belief IRF is linear in
  `s`, so the analytic least-squares solution is also fine and preferable). Report `s_MD` per SVAR
  spec, plus `LR(s_MD/100)`.
- **Do not report `s_MD` as a promotable estimate if the sign-stability flag fails.**

### Step 9 — Block G: decision-rule evaluator
Print, in this exact order, a machine-readable block:
```
[A1-DECISION]
P1_relevance   : PASS|FAIL  (robustF=..., effF=..., set=...)
P2_validity    : PASS|FAIL  (HansenJ p=..., exclusion_argument=WRITTEN|ABSENT)
P3_sign        : PASS|FAIL  (AR set = [lo, hi])
P4_stability   : PASS|FAIL  (max |spread| = ...%, sign_flips = ...)
P5_consistency : LR(s_hat)=...%  vs LR*=0.33%  vs TROUGH*=0.3694%  -> P5a|P5b
VERDICT        : PROMOTE | PROMOTE_GATED | KEEP | ESCALATE
```
Every candidate `s_hat` produced anywhere in the script must appear in a final table with columns:
`source | s_pctnative | s_model | LR% | belief_trough% | verdict_relevant?`.

### Step 10 — Report writing
Use `write_results.m` from `pac_helpers` if its signature fits; otherwise `fopen`/`fprintf` in the
`results_*.matport.txt` style of `results_esat_bvar.matport.txt` — header line with generation
timestamp, sample window and N; then blocks A–G; then the transcription footer. **The footer must
NOT emit a "transcription target" for `sigma_q` unless VERDICT = PROMOTE.**

### Step 11 — Cross-check against the pilot
The Python pilot (§4) should be reproduced to within the `ggap`/vintage differences noted there.
Expect OLS `sigma_q` in `[-0.01, +0.01]` and max first-stage F in `[4, 8]`. **A first-stage F above
10 from any of Z1–Z6 would be a red flag that the sample or the transform diverged from the pilot —
investigate before believing it.**

---

## 9. Evidence-class summary

| Claim | Class |
|---|---|
| `sigma_q = 0.0042`, model units, fraction-per-percent; its equation and downstream copies | [stated] |
| `100bp == 0.25` in `b_i_gap` units (`au_irate = cash/4`) | [stated] |
| `sigma_q^model = sigma_q^pct-native / 100` (the ESAT `conv` map) | [stated] |
| ESAT posterior sd (0.0047) ≈ effective prior sd (0.005); λ-sensitivity 0.0640/0.0552/0.0306 | [stated] |
| "The ESAT posterior is prior-dominated, not data evidence" | [inferred] from the above |
| Unrestricted OLS `sigma_q = 0.0016 (0.0155)`; first-stage F ≤ 6.01; AR set [−0.090, +0.095]; SVAR sign instability | [stated] — Python pilot, indicative (omits `ggap`, vintage caveats in §4) |
| No monetary-surprise / OIS / futures / SMP-forecast / US-policy-rate data in repo | [assumed-absent] — verified by grep over `data/`, `research/`, `dataset.csv`, `model_data_quarterly.csv` |
| Every in-repo instrument fails exclusion because the model itself wires a direct channel | [inferred] from the model's own equations (`gamma_oil_belief`, `psi_qm_wd`, `alpha_prop_com`, `delta`, trade block) |
| `0.0042` corresponds to `LR* = 0.3250%` via `sigma_q = LR*(1-lambda_q)/25` | [inferred] — arithmetic reproduces the in-file "~−0.33%" |
| Belief-companion trough at 0.0042 is −0.19% vs live pin −0.3694% (metric mismatch) | [stated] pin; [inferred] the mismatch's significance |
| `dynare/forecast_eval.m:28` carries a stale, un-bridged `sigma_q = 0.0648` | [stated] |

---

## 10. One-line register entry

> **NEXT_STEPS §4.1 / B13 Phase 3 — `sigma_q` IV/SVAR: INFEASIBLE in-repo.** No instrument satisfies
> relevance (max F = 6.0 < 10) *or* exclusion (every candidate has a model-wired direct channel to
> `b_yhat_nm`); the recursive SVAR is sign-unstable across ordering/lags/COVID treatment. **KEEP
> 0.0042**, reclassify CALIBRATED → **IMPOSED (belief–live transmission consistency,
> `sigma_q = LR*(1-lambda_q)/25`)**, and correct the provenance comment: the cited ESAT "posterior
> 0.0555–0.0648" is prior-dominated (posterior sd 0.0047 vs prior sd 0.005), and the unrestricted
> projection slope is 0.0016 (HAC se 0.0155). Unblocks only on acquiring RBA announcement-window
> policy surprises (ASX 30-day interbank futures) or SMP forecast vintages. **Highest-value
> follow-up is free of new data:** resolve whether the consistency target is the sustained-gap LR
> (0.325%, current) or the shock-IRF trough (live pin 0.3694%, implies roughly double `sigma_q`).
