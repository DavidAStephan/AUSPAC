# A — COMFX Phase-A: the decay test, and K5 re-adjudicated on evidence

**Session** 2026-07-27 (calendar 2026-07-26) · **HEAD** `4e3d4db` (tree had no tracked modifications at
start; see §10 for what this pass leaves) · **Register item** §4.3 (C16), the impact-magnitude leg.

**Sign convention used throughout this report: APPRECIATION-POSITIVE** (a positive number means the
AUD appreciates when commodity prices rise). `CURRENT_IRF_PINS.txt`, `au_pac.mod` and the measurement
artefact `dynare/a_comfx_activate_measure.txt` quote **MODEL sign** (`s_gap < 0` = appreciation).
Where model-sign numbers appear they are labelled as such. The committed base impact elasticities are
`-0.018837 / -0.018437 / -0.019518` in model sign = `+0.0188 / +0.0184 / +0.0195` here.

---

## 0. Headline

1. **The task premise is out of date on one point, and this must be corrected before anything else.**
   `data/pac_blocks/estimate_comfx_news.m` **was written and run** on 2026-07-26 (committed in
   `1207ab2`) and reproduces **bit-identically apart from its timestamp line** at this data vintage.
   The C1 report's closing note ("the §4.1 LP estimator was specified but not written") is stale — it
   was written before a later pass in the same session executed it. Phase A's *estimation* was
   executed; what was never executed is the **decay test**, which is what this pass adds.

2. **K5 is MIS-SPECIFIED FOR THIS PROFILE — but not for the reason the verifier gave, and the
   correct reason is worse for K5.** The verifier said the implied ρ is window-dependent. It is. But
   the deeper fact, now measured, is that **ρ_rp_com is not identified at any useful precision**:
   its HAC standard error is **0.20–0.41**, and K5's 0.85 threshold together with the spec's 0.35
   working value both sit **inside the 95 % confidence interval of essentially every estimate**. A
   threshold rule on a parameter with that standard error has no power; which side it lands on is
   chosen by the analyst's window, not by the data. K5 cannot adjudicate anything and must be retired.

3. **The two-component reading is directionally corroborated but NOT statistically established
   either.** Under properly-constructed tests (single-regression joint HAC covariance, minimum-distance
   nested tests) the single-AR(1) null is **not rejected** in 9 of 9 primary cells, and the
   window-equality null is **not rejected** in 9 of 9. The point estimates lean two-component in
   **7 of 9** cells (ρ_impact 0.57–0.86 vs ρ_medium 0.87–0.99; the 2 exceptions are both in the
   spec whose roots are upward-contaminated by the driver's own persistence, §3.3/§4.2), but the data
   cannot reject either reading at 5 %. **Neither ABANDON-because-persistent nor KEEP-because-fast is
   established. The register was right that the question was open; it is still open, and now provably
   unanswerable with this data.**

4. **The register's reduced-form comparator of 0.0624 is itself wrong for the job it is doing, by a
   factor of ~4.** Properly estimated, the **impact** commodity→AUD elasticity is **0.22–0.27** in
   all nine spec × sub-sample cells (tightest: **0.2206, HAC se 0.0739, t = 2.99**, filter-free,
   1993Q2+). §4.3's undershoot is therefore **~12×, not ~3.3×**.

5. **And that is what kills COMFX — on measurement, not on K5.** Set at its honestly-estimated
   magnitude (`beta_s_news = 0.2163`), activation **flips the sign of the committed
   commodity→CPI impact pin in all three regimes** (`pi_au` Q1 `+0.112 → −0.108 %/q`): C1's own **K6
   FIRES**, and **K3 also fires in REGIME=0** (Q4 elasticity 0.188 > 0.170). Fixing the econometrics
   does not rescue the channel — it replaces a powerless kill criterion with a well-founded one.

6. **K1 does NOT fire, and this is now measured rather than argued.** With `-DCOMFX=1`, max|eig| is
   **exactly** the committed COMFX=0 value in all three regimes and at **every** parameterisation
   tested, including ρ_rp_com = 0.90: VAR **1.000000**, HYBRID **1.087599** (band ≤ 1.088043, the
   ~0.0004-headroom constraint **untouched**), full-MCE **2.216785**. All three *official* gates PASS.
   The block-triangularity argument is confirmed empirically.

7. **Recommendation: STAY-OFF-BUT-NOW-ESTIMATED.** Retire K5 as mis-specified, replace it with an
   identification criterion (§7), and relabel the actual blocker: it is not persistence, it is that
   the model cannot simultaneously carry the data's impact FX elasticity and its own pinned positive
   commodity CPI impulse. That tension is a **new, better-posed successor item** (§9).

---

## 1. Data inventory — every series C1 names is present; nothing substituted

| C1 §4.1 requirement | in-repo status | evidence |
|---|---|---|
| `pcom` = `get_series('GRCPAIUSD')`, RBA i02 col 4, **US$/world** index | **PRESENT** | `data/model_data_quarterly.csv` col 143; aligned n = 176, 1982Q3–2026Q2 |
| `TWI` = RBA F11, `rba_f11_pre2009.xls` col 15 spliced with `rba_f11_exchange.xls` col 3 | **PRESENT** | both files in `data/abs_rba/` |
| — same TWI via the consolidated single-source path | **PRESENT and IDENTICAL** | `get_series('FXRTWI_full')`: n_overlap = 176, **corr(ln) = 1.000000, max abs ln difference = 0.0000 pp** |
| `GRCPAIAD` (the A$ index C1 says *not* to substitute) | present, **not used** | col 20 — confirmed not read |
| AU cash rate / US policy rate for C1's rate-differential robustness leg | **ABSENT — C1's `[assumed-absent]` still holds** | no policy-rate column in `model_data_quarterly.csv`; `data/fred_*.csv` holds only `IRLTLT01AUQ156N` (AU *long* yield). A `FEDFUNDS` pull is still required and was not made. |

**Doctrine note, worth acting on separately.** The committed `estimate_comfx_news.m` reads the F11
`.xls` files **raw**, which is a deviation from the repo doctrine (*builders* read raw, *estimators*
read `get_series`). It inherited this from `estimate_rer_commodity.m`. I confirmed the deviation is
**harmless at this vintage** — the raw splice and `get_series('FXRTWI_full')` are identical to
`0.0000 pp` — so no result depends on it, but it is a live fork risk and the check is now built into
the new estimator's header output. `[stated]`

---

## 2. What was already executed, and its reproduction

`data/pac_blocks/estimate_comfx_news.m` → `results_comfx_news.txt`, re-run this pass:
**identical to the committed artefact except the timestamp line** (`diff` on lines 2+ is empty).
`[stated]` So the LP profile, `b_0(1993Q2+) = +0.1838` (HAC t = +2.20), the `rho_hat = 0.5151`
AR(1), the K4-does-not-fire verdict and the K5-fires-at-0.90 verdict all replicate exactly. Nothing
in this pass overturns the LP *numbers*; what it overturns is the *inference drawn from them*.

**LP continuity check.** The verifier's window-dependence table is reproduced on identical inputs:

| fitting window | h≤2 | h≤3 | h≤4 | h≤6 | h≤8 | h≤12 |
|---|---|---|---|---|---|---|
| **verifier (2026-07-26)** | 0.625 | 0.565 | 0.545 | 0.605 | 0.770 | 0.860 |
| **this pass, same method** | 0.622 | 0.588 | 0.570 | 0.716 | 0.868 | 0.904 |

Close at h≤2/3/4, diverging at h≤6/8 (different grid/weight details — the verifier's exact code was
not available). **The verifier's substantive claim replicates: the implied ρ is monotone in the
window and crosses 0.85 only once the h = 6–9 tail is in the fit.** `[stated]`

---

## 3. The decay test — design, and why it is built this way

**New artefacts:** `data/pac_blocks/estimate_comfx_decay_test.m` → `results_comfx_decay_test.txt`.

### 3.1 The methodological problem with the existing evidence

Both the K5 number and the verifier's table are **curve fits to local-projection point estimates**.
That construction cannot support a test, because horizon-*h* LP regressions **overlap**: running 13
separate regressions does not deliver the joint covariance of `(b_0 … b_12)`, and without that matrix
there is no statistic — only an eyeball and a threshold. This is the whole reason the K5-vs-verifier
dispute could not be settled: **neither side had a test.**

### 3.2 The fix — a finite distributed lag

A single regression
```
y_t = a + Σ_{j=0..12} β_j x_{t-j} + e_t
```
delivers the **full 13×13 joint HAC covariance `V_β`** from one sandwich. Every hypothesis about the
*shape* of the profile then becomes a testable nonlinear restriction, via minimum distance:
```
J(θ) = min_θ (β̂ − f(θ))' V_β^{-1} (β̂ − f(θ))   ~   χ²(13 − dim θ)
```
and nested shape hypotheses are compared by **J-differences, distributed χ²(#restrictions)**.

### 3.3 Why spec D is primary — the null K5 tested was the wrong null for its own regressor

The wedge's algebra (`au_pac.mod:3070`) is
`rp_com_t = rho_rp_com·rp_com(-1) + beta_s_news·(dln_pcom_t/100)`, with net contribution to `s_gap_t`
exactly `−rp_com_t`. So the model implies, **exactly and with no convolution**:
```
∂ s_gap_t / ∂ dln_pcom_{t−j}  =  − beta_s_news · rho_rp_com^j
```
Regressing the RER gap on **`dln_pcom` lags** (spec D) therefore identifies `(beta_s_news, rho_rp_com)`
*directly*, with `β_j = A·ρ^j` as the **literal** functional form of the null.

The C1 LP instead regressed on the **surprise** `u_t`. A unit surprise makes the *driver* follow
`rho_hat^k`, so the response of the wedge to a surprise is the **convolution** of the wedge's ρ with
the driver's own persistence — **not** `A·ρ^j`. **`b_h = b_0·ρ^h` was never the correct null for the
profile K5 was computed on**, and part of the "persistence" K5 measured is the commodity price's own,
not the wedge's. Fitting the correct convolved null to the surprise profile gives
ρ_rp_com = **0.698** (1993Q2+), 0.878 (full), 0.902 (ex-COVID) — i.e. **the decisive window drops well
below 0.85 the moment the null is specified correctly.** `[stated]`

### 3.4 Specifications run

| spec | y | x | role |
|---|---|---|---|
| **D** | `s_proxy` = 100·(ln TWI − HP1600 trend), pp | `dln_pcom` lags | **PRIMARY** — maps 1:1 to the wedge algebra |
| **S** | `s_proxy` | surprise `u` lags | cross-check; regressors near-orthogonal (AR(1) of `u` = +0.069, t = 0.90) |
| **DT** | 100·`dln_twi`, profile **cumulated** | `dln_pcom` lags | **FILTER-FREE** — no HP filter anywhere; guards against two-sided-filter contamination |
| LP | as committed | as committed | continuity only (§2), not a test |

Sub-samples: full / **1993Q2+** (inflation-targeting — the decisive window per the `theta_cost`
precedent) / ex-COVID. HAC Newey–West Bartlett at **L = 4, 8, 16**; primary **L = 8** for the FDL legs
(a single non-overlapping regression); the LP leg keeps the mandated **L = h+4**.

### 3.5 The four tests — null, statistic, critical value

| | null | statistic | df | 5 % crit |
|---|---|---|---|---|
| **A** | `β_j = A·ρ^j` for **all** j = 0…12 (one AR(1) generates the whole profile) | MD overidentification `J` | 11 | **19.675** |
| **B** | same, restricted to the **impact window** j = 0…4 | MD `J`; also reports ρ_impact with an MD standard error | 3 | **7.815** |
| **C** | **the register's demanded test.** The AR(1) root of the impact block (j ≤ 4) **equals** that of the medium block (j ≥ 5) | `LR = J(restricted) − J(unrestricted)` | 1 | **3.841** |
| **D** | `C = 0` in `β_j = A·ρ^j + C·1{6≤j≤9}` (no separate medium-horizon component) | `LR = J(M1) − J(M3)` | 1 | **3.841** |

Test C is the clean form of "can one AR(1) span both windows"; test D is the clean form of
"two-component vs single AR(1)". **Both are single restrictions with no boundary or
unidentified-nuisance problem** — unlike a free two-geometric alternative, whose `C = 0` nesting sits
on a boundary with ρ₂ unidentified under the null. A two-free-geometric fit is reported in the
artefact but explicitly **flagged INFORMATIONAL and not tested**, because its J-difference is not χ².

---

## 4. Results

### 4.1 Summary table (primary L = 8)

| spec | sub-sample | N | **β₀** | se | ρ (all j) | se | J_A (χ²₁₁) | **ρ (j≤4)** | se | ρ (j≥5) | LR_C | LR_D |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| D | full | 163 | +0.2215 | 0.126 | 0.904 | 0.083 | 12.07 | 0.450 | 0.401 | 0.914 | 1.65 | 2.93 |
| **D** | **1993Q2+** | 133 | **+0.2574** | **0.127** | 0.690 | 0.206 | 13.39 | **0.360** | **0.328** | 0.914 | 0.28 | 1.59 |
| D | ex-COVID | 159 | +0.2270 | 0.126 | 0.910 | 0.079 | 10.68 | 0.446 | 0.412 | — | 0.89 | 1.60 |
| S | full | 162 | +0.2220 | 0.126 | 0.924 | 0.079 | 13.21 | 0.800 | 0.248 | — | 0.10 | **4.71** |
| S | 1993Q2+ | 133 | +0.2574 | 0.128 | 0.848 | 0.114 | 14.28 | 0.768 | 0.248 | — | 0.01 | 0.66 |
| S | ex-COVID | 158 | +0.2290 | 0.127 | 0.946 | 0.080 | 11.24 | 0.810 | 0.269 | — | 0.00 | **4.85** |
| DT | full | 163 | +0.2584 | 0.074 | 0.990 | 0.071 | 18.29 | 0.872 | 0.156 | — | 3.81 | 3.46 |
| **DT** | **1993Q2+** | 133 | **+0.2206** | **0.074** | 0.506 | 0.295 | 16.58 | **0.466** | **0.214** | 0.516 (se 1.63) | 0.08 | 0.65 |
| DT | ex-COVID | 159 | +0.2694 | 0.076 | 0.990 | 0.060 | 15.96 | 0.928 | 0.130 | — | 1.62 | 1.82 |

**bold** = rejects at 5 %. χ² 5 % criticals: χ²₁ = 3.841, χ²₃ = 7.815, χ²₆ = 12.592, χ²₉ = 16.919,
χ²₁₀ = 18.307, χ²₁₁ = 19.675.

### 4.2 Test verdicts

- **TEST A (single AR(1) spans the whole profile): NOT REJECTED, 9 of 9 cells at L = 8.** Largest
  J = 18.29 vs 19.675. At L = 16 it rejects in exactly one cell (DT-full, 20.89).
- **TEST C (one root spans both windows): NOT REJECTED, 9 of 9 cells at L = 8.** Largest
  LR = 3.81 vs 3.841 (DT-full — borderline). At L = 16 it rejects in one cell (DT-full, 7.40).
- **TEST D (a separate medium-horizon component exists): rejects in 2 of 9 cells at L = 8** (spec S
  full 4.71, spec S ex-COVID 4.85) — **and in neither case in the decisive 1993Q2+ window** (0.66).
  At L = 16 it rejects in one further cell (D-full, 4.09).
- **Direction leans two-component in 7 of 9 cells at L = 8.** The unrestricted segmented fit puts
  ρ_impact **below** ρ_medium, often by a lot: D-1993Q2+ (0.600 vs 0.880), D-full (0.560 vs 0.890),
  D-ex-COVID (0.630 vs 0.870), DT-1993Q2+ (0.570 vs 0.990), DT-full (0.670 vs 0.990), DT-ex-COVID
  (0.860 vs 0.990), S-full (0.850 vs 0.910). **The two exceptions are both spec S**
  (S-1993Q2+ 0.850 vs 0.820; S-ex-COVID 0.910 vs 0.900) — and that is consistent rather than
  awkward: spec S's roots are *upward-contaminated by the driver's own persistence* (§3.3), which
  inflates its impact root specifically. The point estimates lean two-component; the standard errors
  say we cannot prove it.

**Verdict on the reading: the verifier's two-component diagnosis is directionally corroborated in
every specification and statistically established in none.** `[stated for the statistics; the
economic interpretation of the h = 6–9 component — plausibly M7's NFA/FEER leg — remains
`[inferred]` and is not tested here.]`

### 4.3 What ρ the IMPACT window alone supports — and the identification failure

The impact window is what the wedge is meant to capture, so this is the load-bearing number:

| spec, 1993Q2+ (decisive), L = 8 | ρ (j ≤ 4) | se | 95 % CI | excludes 0.85? | excludes 0.35? |
|---|---|---|---|---|---|
| **D** (primary) | **0.360** | 0.328 | [−0.28, 1.00] | no | no |
| **DT** (filter-free, tightest se) | **0.466** | 0.214 | [0.05, 0.89] | no | no |
| S (surprise) | 0.768 | 0.248 | [0.28, 1.25] | no | no |
| — DT, **full** sample, for contrast | 0.872 | 0.156 | [0.57, 1.18] | no | **yes** |

**This is the decisive finding of the pass.** The impact-window root's point estimate is
**0.36–0.47 in the decisive window — essentially the spec's proposed 0.35** — but its standard error
is 0.21–0.33. Across the 27 (spec × sub-sample × bandwidth) cells the point estimate ranges
**0.30 to 0.93**. The whole-profile root ranges **0.39 to 0.99**. And the CIs are so wide that
**one specification excludes 0.35 while another nearly excludes 0.85**.

**`rho_rp_com` is not identified by this data.** That is a stronger and more useful statement than
"window-dependent": the window-dependence the verifier found is *itself* well inside the parameter's
own sampling error, so the window sensitivity is a *symptom*, not the disease.

### 4.4 The impact magnitude is robust — and much larger than the register's comparator

`β₀` is the most stable object in the whole exercise: **0.221 to 0.269 across all nine cells**,
invariant to sub-sample, to bandwidth, to whether the dependent variable is HP-filtered, and to
whether the regressor is the level growth rate or the surprise. Tightest estimate: **0.2206, HAC
se 0.0739, t = 2.99** (DT, filter-free, 1993Q2+).

| comparator | value | what it is |
|---|---|---|
| **this pass, β₀** | **0.22 – 0.27** | properly-specified **impact** elasticity, 12 lags controlled, HAC |
| C1's LP `b_0` (1993Q2+) | 0.1838 | same object, surprise regressor, 2 lags |
| C1 growth-on-growth | 0.1656 | no lag structure |
| **register §4.3's comparator** | **0.0624** | **static gap-on-gap, no lags, DW = 0.49** |
| model, COMFX = 0 | 0.0188 / 0.0184 / 0.0195 | R0 / R1 / R2 |

**The 0.0624 figure is not an impact elasticity.** It is a static regression of one level-gap on
another with DW = 0.49 — it mixes every horizon and inherits the level (cointegrating) channel that
`theta_rer_com = 0.107` already carries. Using it as §4.3's impact target understates the impact
elasticity by **~4×**, and hence understates §4.3's undershoot: **the true impact gap is ~12×, not
~3.3×.** `[stated]`

### 4.5 Bonus finding for M7 — the filter-free level pass-through

The DT leg's **cumulated** profile is the response of the *level* of ln TWI to a permanent 1 pp rise
in ln pcom. Full sample: **+0.258 on impact, +0.188 by j = 12** — essentially flat, i.e. **the AUD's
entire long-run response to a commodity price rise arrives on impact and does not accumulate.**
1993Q2+: +0.221 on impact, ~0.07–0.18 thereafter, bracketing the repo's own levels elasticity
`theta_rer_com = 0.107`.

The model, by contrast, delivers a REGIME=0 commodity elasticity that **rises** from 0.019 at Q1 to
**0.855 by Q13**. Caveats are real and I am not going to hide them: the data object is the *nominal*
TWI while `s_gap` is a *real* gap, and a cumulated growth response is not literally a gap response.
`[inferred]` But the order of magnitude is not in doubt, and it is direct independent support for
**M7**: the data say pass-through is fast and small (~0.2, flat); the model says it is slow and large
(0.02 → 0.86). Hand this to the M7 owner.

---

## 5. K5 RE-ADJUDICATED

**K5 as written: "The LP decay implies `rho_rp_com > 0.85` → ABANDON the news framing."**

### K5 is MIS-SPECIFIED FOR THIS PROFILE. Three independent defects, in increasing severity:

1. **Wrong null for its own regressor.** K5 fitted `b_h = b_0·ρ^h` to a profile measured against the
   commodity **surprise**. The model-implied shape for a surprise profile is the **convolution** of
   the wedge's ρ with the driver's persistence, not a bare geometric (§3.3). Refitting the correct
   null on the same data gives **0.698 in the decisive window** — below the threshold. K5's number
   was partly measuring the commodity price's own persistence and attributing it to the wedge.

2. **No joint covariance, hence no test.** K5's statistic was a diagonally-weighted curve fit to
   overlapping LP point estimates with no covariance between horizons. It produced a number, not an
   inference, and could not report a standard error — which is exactly why the window sensitivity was
   invisible until the verifier looked for it.

3. **The parameter it thresholds is not identified.** se(ρ) = 0.20–0.41; K5's 0.85 and the spec's
   0.35 both sit inside the 95 % CI of essentially every estimate (§4.3). **A threshold rule cannot
   discriminate a parameter whose confidence interval spans the threshold in both directions.**
   This defect is fatal on its own and is independent of defects 1 and 2.

### And to be equally plain about the alternative, which I was asked to be willing to reach:

**The single-AR(1) reading is NOT rejected either** (TEST A: 9/9 non-rejections; TEST C: 9/9). So I
cannot say "K5 fired on a mirage and the profile is really fast-decaying." **What I can say is that
the data do not distinguish the two readings, that the estimated impact root's point estimate sits at
0.36–0.47 in the decisive window, and that ρ ≈ 0.90 is not the data's best guess in any
correctly-specified fit of the impact window.** K5's *conclusion* (ρ ≈ 0.90) is not supported; K5's
*concern* (that the response might be a re-badged level channel) is not refuted.

### Replacement criterion

> **K5′ (identification, replaces K5).** `rho_rp_com` must be estimable precisely enough to
> distinguish a **news** channel from a **level** channel. Operationally: on the decisive 1993Q2+
> sub-sample, the impact-window root must satisfy
> **`ρ̂_impact + 1.96 · se(ρ̂_impact) < 0.85`**, i.e. the data must *reject* the level reading rather
> than merely fail to confirm it.
> **MEASURED: 0.360 + 1.96 × 0.328 = 1.003 (spec D); 0.466 + 1.96 × 0.214 = 0.885 (spec DT).**
> **K5′ FIRES in both.** Outcome: **not ABANDON, and not ESTIMATED-DORMANT — `UNIDENTIFIED`.** The
> shape parameter cannot be set from evidence, so any activation must carry an explicit
> unidentified-parameter disclosure and a sensitivity band over ρ ∈ [0.35, 0.90], not a point value.

K5′ is a real criterion, not a softening: it fires, and it fires on both specifications.

---

## 6. Estimates, standard errors, and the measured consequences of activation

### 6.1 The parameters

From spec D / DT, 1993Q2+ decisive window, L = 8, with `beta_s_news = (β₀ − 0.0188)/1.1035`
(the C1 §4.2 residual construction, GE loop gain 1.1035):

| | estimate | HAC se | t | committed |
|---|---|---|---|---|
| β₀ (total impact elasticity, apprec-positive) — **spec D** | +0.2574 | 0.1272 | +2.02 | — |
| β₀ — **spec DT** (filter-free, tightest) | +0.2206 | 0.0739 | +2.99 | — |
| **`beta_s_news`** — from spec D | **0.2163** | **0.1152** | — | 0.0395 |
| **`beta_s_news`** — from spec DT | **0.1829** | **0.0670** | — | 0.0395 |
| **`rho_rp_com`** — impact window, spec D | **0.360** | **0.328** | — | 0.35 |
| **`rho_rp_com`** — impact window, spec DT | **0.466** | **0.214** | — | 0.35 |

Two things follow.

- **`rho_rp_com = 0.35` is vindicated as a point value and useless as an estimate.** The point
  estimate in the decisive window (0.36 / 0.47) is essentially the spec's working value. But
  se = 0.21–0.33 means this is agreement by luck, not by identification.
- **`beta_s_news = 0.0395` is statistically too small.** Against the DT estimate,
  (0.1829 − 0.0395)/0.0670 = **2.14** — the committed value is rejected at ~5 %. It is too small
  because it was moment-matched to the mis-specified 0.0624 comparator (§4.4).

### 6.2 Activation measured in all three regimes, `-DCOMFX=1`

`dynare/a_comfx_activate_measure.m` → `a_comfx_activate_measure.txt`. Parameters varied via
`set_param_value` + re-solve; **`au_pac.mod` was not edited.** REGIME=0 uses the exact backward
state-space (`T,R` rebuilt from `dynamic_g1`), byte-compatible with `repin_irf.m`'s REGIME=0 leg;
REGIME=1/2 use `stoch_simul`, as `repin_irf` does. `s_gap` elasticities below are quoted
**appreciation-positive** (the artefact prints model sign).

**Q4 normalisation, stated explicitly because it is easy to get wrong.** C1's "Q4 elasticity" (and
therefore K3's 0.17 threshold) divides `s_gap` by the *`pcom` level at Q4*; the pin file divides by the
*shock size* (10). The ratio is **1.22893** (verified: base 0.169346 / 1.22893 = 0.13780 = C1's
0.1378; committed 0.180227 / 1.22893 = 0.1466 = C1's 0.1466). **K3's 0.17 threshold in C1 convention
= 0.2089 in pin convention.** Q4 figures below are converted to **C1 convention** so they are
directly comparable to K3.

| | max&#124;eig&#124; | n_exp = nfwd | **Q1 elast** | Q2 | **Q4 (C1 conv.)** | **`pi_au` Q1 %/q** | `yhat` peak % |
|---|---|---|---|---|---|---|---|
| **REGIME=0 (VAR)** · band ≤ 1.000001 | | | | | | | |
| (a) `beta_s_news = 0` — inertness check | **1.000000** | 0 = 0 | **+0.018837** | +0.0581 | 0.1378 | **+0.1116** | +0.2461 |
| (b) 0.0395 / 0.35 — **COMMITTED** | **1.000000** | 0 = 0 | +0.062352 | +0.0984 | 0.1466 | +0.0715 | +0.2473 |
| (c) 0.2163 / 0.36 — **ESTIMATED** | **1.000000** | 0 = 0 | **+0.257123** | +0.2814 | **0.1883 ⚠K3** | **−0.1082 ⚠K6** | +0.2542 |
| (d) 0.2163 / 0.90 | **1.000000** | 0 = 0 | +0.257123 | +0.4100 | **0.4223 ⚠K3** | **−0.1082 ⚠K6** | +0.3646 |
| (e) 0.0395 / 0.90 | **1.000000** | 0 = 0 | +0.062352 | +0.1224 | **0.1898 ⚠K3** | +0.0715 | +0.2658 |
| **REGIME=1 (full-MCE)** · band ≤ 2.221267 | | | | | | | |
| (a) `beta_s_news = 0` | **2.216785** | 11 = 11 | **+0.018437** | +0.0384 | 0.0582 | +0.1193 | +0.0607 |
| (b) 0.0395 / 0.35 — COMMITTED | **2.216785** | 11 = 11 | +0.061926 | +0.0752 | 0.0605 | +0.0791 | +0.0647 |
| (c) 0.2163 / 0.36 — **ESTIMATED** | **2.216785** | 11 = 11 | **+0.256575** | +0.2424 | 0.0720 | **−0.1006 ⚠K6** | +0.0828 |
| (d) 0.2163 / 0.90 | **2.216785** | 11 = 11 | +0.256206 | +0.3709 | **0.2735 ⚠K3** | **−0.1020 ⚠K6** | **−0.1611 ⚠sign flip** |
| (e) 0.0395 / 0.90 | **2.216785** | 11 = 11 | +0.061858 | +0.0991 | 0.0975 | +0.0789 | +0.0596 |
| **REGIME=2 (HYBRID)** · band ≤ 1.088043 | | | | | | | |
| (a) `beta_s_news = 0` | **1.087599** | 3 = 3 | **+0.019518** | +0.0412 | 0.0554 | +0.1115 | +0.1847 |
| (b) 0.0395 / 0.35 — COMMITTED | **1.087599** | 3 = 3 | +0.062976 | +0.0781 | 0.0576 | +0.0714 | +0.1887 |
| (c) 0.2163 / 0.36 — **ESTIMATED** | **1.087599** | 3 = 3 | **+0.257489** | +0.2452 | 0.0690 | **−0.1081 ⚠K6** | +0.2077 |
| (d) 0.2163 / 0.90 | **1.087599** | 3 = 3 | +0.256593 | +0.3724 | **0.2700 ⚠K3** | **−0.1074 ⚠K6** | +0.2018 |
| (e) 0.0395 / 0.90 | **1.087599** | 3 = 3 | +0.062812 | +0.1017 | 0.0946 | +0.0716 | +0.1846 |

### 6.3 What the table establishes

- **Inertness check (row a) PASSES exactly in all three regimes.** With `beta_s_news = 0`, the Q1
  elasticity reproduces the committed COMFX=0 pins to all printed digits
  (0.018837 / 0.018437 / 0.019518) and max|eig| equals the committed value exactly. `[stated]`
- **K1 DOES NOT FIRE, anywhere, at any parameterisation** — including ρ_rp_com = 0.90. max|eig| is
  **numerically identical** to the committed COMFX=0 value in all 15 cells, and `n_exp = nfwd` holds
  throughout. **The HYBRID's ~0.0004 headroom is completely untouched (1.087599 vs band 1.088043).**
  The block-triangularity argument — spectrum(augmented) = spectrum(current) ∪ {ρ_rp_com} — is now
  **measured, not inferred.** `[stated]`
- **All three OFFICIAL gates PASS with `-DCOMFX=1`**, at the committed values, run this pass:
  `check_bk_var` **1.000000 PASS**; `check_bk` HYBRID **1.087599 ≤ 1.088043 PASS**;
  `DYN_FLAGS="-DREGIME=1"` `check_bk` full-MCE **2.216785 ≤ 2.221267 PASS**. SS residual 4.441e-16 in
  all three. (The tracked report pins these overwrite were **backed up and restored** — see §10.)
- **K6 FIRES at the estimated magnitude, in ALL THREE REGIMES.** `pi_au` Q1 goes
  **+0.112 → −0.108 %/q** (R0), **+0.119 → −0.101** (R1), **+0.112 → −0.108** (R2). C1 predicted K6
  would bind at `beta_s_news ≳ 0.11`; the estimate is 0.18–0.22, so it binds decisively. This is not
  a rounding technicality — **it reverses the sign of a committed pin** (`10% eps_pcom: pi_au peak
  +0.112 %/q @Q1`), which C1 itself called "the largest pin consequence".
- **K3 FIRES at the estimated magnitude in REGIME=0** (0.1883 > 0.17) — and, importantly,
  **K3 also fires at the COMMITTED magnitude if the K5 persistence reading is right** (row e:
  0.1898 > 0.17). So *both* live readings of the decay produce a K3 failure somewhere.
- **Row (d) additionally flips the sign of the REGIME=1 output response** (`yhat` peak
  +0.061 % → −0.161 %). The high-magnitude/high-persistence corner is not merely costly, it is
  qualitatively wrong.

**Synthesis: there is no parameterisation of COMFX that is simultaneously (i) supported by the
estimated impact magnitude and (ii) compatible with C1's own K3/K6.** The only parameterisation that
passes every criterion is the committed `(0.0395, 0.35)` — and §4.4/§6.1 show that value is
moment-matched to a comparator this pass demonstrates is wrong by ~4×, and is itself rejected at ~5 %
against the properly-estimated β₀.

---

## 7. Kill-criterion ledger, post-evidence

| # | criterion | status |
|---|---|---|
| **K1** | any gate exceeds its committed value with `-DCOMFX=1` | **DOES NOT FIRE.** Measured identical in all 3 regimes at all 5 parameterisations; all 3 official gates PASS. |
| **K2** | `-DCOMFX=0` not bit-identical | **DOES NOT FIRE.** Verified 2026-07-26; this pass's inertness row (a) independently corroborates. |
| **K3** | activated **Q4** elasticity > 0.17 | **FIRES** at the estimated magnitude in REGIME=0 (0.1883), and at the *committed* magnitude if ρ = 0.90 (0.1897). Does **not** fire at `(0.0395, 0.35)`. |
| **K4** | LP `b_0` insignificant or < 0.030 on 1993Q2+ | **DOES NOT FIRE.** β₀ = 0.221–0.257, t = 2.0–3.0, ~7× the 0.030 floor. |
| **K5** | LP decay implies ρ > 0.85 | **RETIRED — MIS-SPECIFIED (§5).** Wrong null, no covariance, and thresholds an unidentified parameter. |
| **K5′** | *replacement:* `ρ̂_impact + 1.96·se < 0.85` on 1993Q2+ | **FIRES** (1.003 spec D; 0.885 spec DT). Outcome **UNIDENTIFIED**, not ABANDON. |
| **K6** | activated commodity `pi_au` Q1 turns ≤ 0 | **FIRES** at the estimated magnitude in **all three regimes** (−0.108 / −0.101 / −0.108 %/q). |
| — | C1 do-not-wire floor: activated Q1 < 0.040 | does not bind (activated Q1 = 0.257). |

---

## 8. Limitations I am not going to bury

1. **β₀ is an upper bound on the *causal* elasticity.** The US$ commodity index is exogenous to the
   AUD by numeraire construction, but **not** exogenous to global risk appetite, which independently
   moves the AUD. No instrument was used. `[inferred]` This is the single most important unresolved
   threat to §4.4's conclusion. It cannot plausibly explain a 12× gap, but it could plausibly explain
   part of the 0.22-vs-0.0624 discrepancy. **A candidate instrument already exists in-repo:**
   `data/fred_china_ip_yoy.csv`. Not used here; a proper IV/local-projection-IV leg is the natural
   successor and was out of scope for a decay test.
2. **`s_proxy` is a *nominal* TWI gap; `s_gap` is a *real* exchange rate gap.** Inherited from the C1
   spec and from `estimate_rer_commodity.m`. The DT (filter-free) leg removes the HP-filter concern
   but not this one.
3. **The h = 6–9 component is measured but not explained.** M7's NFA/FEER leg is the natural
   candidate `[inferred]`; nothing here tests it.
4. **C1's rate-differential robustness leg still cannot be run** (§1) — no policy-rate series in-repo.
   It matters only for ρ, i.e. only for the parameter already established as unidentified.
5. **`V_β` conditioning.** cond(`V_β`) runs 27–96 for specs D/S and 300–960 for the cumulated DT leg;
   min eigenvalue ≥ 8.8e-05 throughout, so every matrix inverted is positive definite. Results are
   reported at three bandwidths precisely because the DT leg's conditioning is the weakest, and it is
   the DT leg where the two L = 16 rejections concentrate. `[stated]`

---

## 9. Successor item this pass opens (better-posed than §4.3's current form)

> **The model cannot carry both the data's impact FX elasticity and its own pinned positive commodity
> CPI impulse.** At β₀ ≈ 0.22–0.26 the commodity shock becomes **disinflationary on impact**
> (−0.11 %/q) in all three regimes, against a committed pin of **+0.112 %/q**. One of the two is
> wrong. Either (i) the estimated FX elasticity is overstated (the identification threat in §8.1), or
> (ii) the model's commodity→CPI **impact pass-through is too strong**, in which case the defect is
> in the price block, not the FX block, and COMFX was never the right instrument for §4.3.
> **This is the question that actually blocks activation, and it is not the question K5 was asking.**

---

## 10. Artefacts, and what this pass leaves behind

**New (untracked, `.txt` outputs are gitignored):**

| path | what |
|---|---|
| `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_comfx_decay_test.m` | the decay test |
| `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/results_comfx_decay_test.txt` | its full output (all specs × sub-samples × bandwidths) |
| `/Users/davidstephan/Documents/AUSPAC/dynare/a_comfx_activate_measure.m` | 3-regime `-DCOMFX=1` activation/spectrum measurement |
| `/Users/davidstephan/Documents/AUSPAC/dynare/a_comfx_activate_measure.txt` | its output |
| `/Users/davidstephan/Documents/AUSPAC/research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md` | this report |

**Regenerated, no tracked change:** `data/pac_blocks/results_comfx_news.txt` (gitignored; identical
to the pre-existing artefact except its timestamp line).

**`au_pac.mod` was NOT edited.** All parameter variation was via `set_param_value` + re-solve.

**Disclosure — tracked pins touched and restored.** Running the three official gates with
`-DCOMFX=1` overwrites four tracked report pins (`check_bk_report.txt`,
`check_bk_report_regime1.txt`, `check_bk_report_regime2.txt`, `check_bk_var_report.txt`). They were
**backed up before the runs and restored byte-for-byte afterwards**, so the committed COMFX=0 pins
are not polluted with COMFX=1 content. `git status` shows **no tracked modifications** from this pass.
(Untracked `dynare/m7_*.m`, `dynare/c_shock_diag*.m`, `data/pac_blocks/m7_rer_horizon_lp.m` are
**not mine** — concurrent agents.)

**No commit, stash, push or branch was made.**

**Reproduce:**
```
/Applications/MATLAB_R2026a.app/bin/matlab -batch \
  "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_comfx_decay_test.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare \
  -batch "a_comfx_activate_measure"
# gates (BACK UP the four check_bk*report*.txt pins first):
DYN_FLAGS="-DCOMFX=1"             matlab -sd dynare -batch "check_bk_var"
DYN_FLAGS="-DREGIME=2 -DCOMFX=1"  matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1 -DCOMFX=1"  matlab -sd dynare -batch "check_bk"
```

---

## 11. DECISION RULE FOR THE ADJUDICATOR

Take these in order. Each branch is falsifiable against a measured number in this report.

**Step 1 — Is K5 retired?** **Yes, unconditionally.** K5 is mis-specified for this profile on three
independent grounds (§5), one of which (thresholding an unidentified parameter) is fatal on its own.
Replace it with **K5′**, which **fires** and returns **UNIDENTIFIED**. *This step requires no
judgment; it is an econometric error, not a close call.* Update the `.mod` header and register §4.3
accordingly, and **stop describing the situation as "K5 fired → ABANDON-grade".**

**Step 2 — Choose exactly one of four dispositions.**

| | choose this if … | is that condition met? |
|---|---|---|
| **ACTIVATE** (`COMFX = 1` default) | parameters estimated **AND** band-safe **AND** materially closes the gap **AND** no other kill criterion fires | **NO.** Estimated ✔, band-safe ✔ (K1 clean, all 3 gates PASS, HYBRID headroom untouched), closes the gap ✔ (0.019 → 0.257, 100 % of the corrected target) — **but K6 fires in all three regimes and K3 fires in REGIME=0.** Activation would flip the sign of a committed pin. **RULED OUT.** |
| **STAY-OFF-BUT-NOW-ESTIMATED** | β₀ is estimated and robust, the gate battery is clean, but activation is blocked by a *different*, named, measured obstacle | **YES — all three hold.** ◀ **RECOMMENDED** |
| **STAY-OFF-UNESTIMATED** | Phase A never ran, or produced nothing usable | **NO.** Phase A ran, reproduces bit-identically, and now has a magnitude estimated at t = 2.0–3.0 with a standard error. This label is no longer factually available. |
| **REMOVE THE BLOCK** | the channel can never be safely activated, so it is dead weight and a staleness trap | **NOT YET.** Removal is warranted only if §9 resolves *against* the FX block. See Step 4. |

**Step 3 — What "STAY-OFF-BUT-NOW-ESTIMATED" concretely requires.**
1. `COMFX` default stays **0**. Do **not** flip it.
2. Rewrite the `.mod` header + register §4.3: K5 **retired as mis-specified** (not "fired"); K5′
   fires as **UNIDENTIFIED**; the real blocker is **K6** (and K3 in REGIME=0) **at the estimated
   magnitude**.
3. Record the estimates as estimates: **`beta_s_news` = 0.183 (se 0.067) / 0.216 (se 0.115)**;
   **`rho_rp_com` = 0.37–0.47 (se 0.21–0.33), UNIDENTIFIED**. Note that the committed 0.0395 is
   **rejected at ~5 %** as too small, and that it is moment-matched to a comparator now shown wrong.
4. **Correct the register's §4.3 comparator from 0.0624 to 0.22–0.27** and restate the undershoot as
   **~12×, not ~3.3×**. This correction is independent of COMFX's fate and should land either way.
5. Open the §9 successor item. Hand §4.5 to the M7 owner.
6. Nothing in 1–5 is IRF-moving: **no `repin_irf` / `derive_*_pins` / C18 / C21 / Tier-3 / RDP
   cascade is triggered.**

**Step 4 — The two conditions that would reopen the decision, stated in advance so neither side can
move the goalposts later.**
- **→ ACTIVATE** becomes available **iff** §9 resolves in the FX block's favour *and* K6/K3 are
  cleared at the estimated magnitude: i.e. an IV estimate of β₀ (China-IP instrument) survives at
  ≥ 0.15 **and** a diagnosed reduction in commodity→CPI impact pass-through leaves activated
  `pi_au` Q1 > 0 **and** Q4 elasticity ≤ 0.17 in all three regimes. Then, and only then, the full
  re-pin cascade applies.
- **→ REMOVE** becomes correct **iff** §9 resolves the other way: if the commodity→CPI impact pin
  (+0.112 %/q) is confirmed as right, the model cannot accommodate any impact FX elasticity near the
  data's, COMFX can never be safely activated, and the block should be deleted rather than left as a
  permanently-off staleness trap.

**Do not adopt a fifth option of "activate at a K6-safe `beta_s_news ≈ 0.11`."** That value is
neither the estimate nor the committed calibration — it is a fresh moment-match chosen to avoid a
failing test, which is precisely the practice the register objected to in the first place.
