<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# ADVERSARIAL REVIEW — econometrics lens (pass 2)

**Target:** `research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md` — **FINAL**, 2026-08-04 06:52.
**Role:** refute D1 / D2 / D3. **Lens:** the econometrics of D3; the recovered `gamma_m`; whether the
§4 experiment can settle anything; and whether *any* specification on this data identifies the demand
elasticity.
**Supersedes** the 2026-08-03 21:10 file at this path, which reviewed audit **v1**. The FINAL audit has
absorbed most of that pass; this file reviews the FINAL text and, where it contradicts the earlier
pass, says so.
**Method:** every number below is my own independent replication in Python, built from
`data/model_data_quarterly.csv`, `data/trade_price_data.mat`, `dynare/estimation_data.mat`,
`dynare/estimation_meta.mat`. No MATLAB, no Dynare, no `.mod` edit, no git operation. Parameter values
only via `python3 dynare/aux/model_facts.py`. Sample 1993Q3–2025Q4, **N = 130** unless stated.
Replication script:
`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/2c263a73-f0e7-4eff-9cf9-4699129b5f74/scratchpad/iad.py`

---

## VERDICT: **REVISE**

The audit's two central econometric conclusions — **β is not identifiable on this data** and **the
"wrong-signed γ" ruling is false** — survived everything I threw at them, and I strengthened the
first by constructing a fourth, independent basis specifically to break it. D3 = BUG stands.

But **three load-bearing items in the FINAL text are wrong**, one of them a number that drives a
sentence destined for the register, and **the experiment as drafted omits the one specification
capable of changing a compiled parameter**. Six blocking items, §6.

---

## 0. Replication baseline — the committed artefact does reproduce

Alignment used: master grid = the ABS 5206 volume grid **1959Q3–2025Q4** (266 obs);
`dln_c`/`dln_ib` from `estimation_data.mat` (1993Q2–2026Q1) keyed by `year*10+quarter`; `dln_ih` from
`A2304098T` in `data/model_data_quarterly.csv`, same key; `s_gap_proxy` on the 1970Q2 TWI grid.

> **`trade_price_data.mat` is a MIXED-VINTAGE file** `[stated, computed]`: its volume block has 266
> obs ending **2025Q4** while its TWI block has 225 obs ending **2026Q2** and is byte-identical
> (max|diff| = 0.0) to the current CSV. Not previously recorded anywhere in the audit folder.

`estimate_trade_imports.m` — committed `results_imports.txt` vs my independent build:

| regressor | committed (N=126) | mine (N=130) |
|---|---|---|
| `(intercept)` | +1.0575 (t +1.60) | +1.0453 (t +1.60) |
| `ln_m_centered(-1)` | **−0.2560** (t −4.68) | **−0.2560** (t −4.75) |
| `ln_d_iad(-1)[%]` | −0.0044 (t −0.34) | −0.0036 (t −0.27) |
| `s_gap(-1)` | +18.8560 (t +3.61) | +18.7765 (t +3.68) |
| `dln_m(-1)` | +0.0695 (t +0.88) | +0.0698 (t +0.90) |
| R² | 0.1840 | 0.1837 |

`[stated, computed]` The committed artefact **is** reproducible. The N gap is exactly four quarters of
data vintage. This settles **designer open question 1** — see §5.1.

---

## 1. What the D3 regression actually identifies

### 1.1 The brief's stated mechanism is imprecise; its conclusion is right

The brief says *"mixing an I(0) dependent-side EC term with an I(1) regressor drives the latter's
coefficient toward zero."* That is a variance-swamping story (`Σx̃² = O_p(T³)` under drift, so
`a₂ = O_p(T^{−3/2}) → 0`). It is **not** the mechanism here. Frisch–Waugh on my sample:

```
sd( ln_d_iad(-1) | other regressors ) = 16.280 %      <- variation is NOT scarce
corr( that residual , y residual )    = -0.0242       <- it is ORTHOGONAL
a2 = -0.003582                                        (= OLS coefficient, by FWL)
```

`[stated, computed]` `a₂ ≈ 0` because the **correlation** is nil, not because the denominator swamps
the numerator. The precise statement: HP1600 strips `ln_m`'s own trend, so the only dependent-side
signal `ln_d_iad` could explain is the error-correction combination `ln_d_iad − ln_m`, and that
combination is (near-)orthogonal to `ln_d_iad` itself. **The regression is arranged so that the
object it is supposed to estimate is annihilated by construction.** Same verdict; cleaner mechanism;
and it matters because the two stories imply different fixes (§5.2).

Two confirmations that the near-zero `a₂` is a design artefact, not a measurement:

* **Remove the HP filter, keep both levels.**
  `y = 1 + a₁·ln_m(-1)·100 + a₂·ln_d_iad(-1)·100 + a₃·s_gap(-1) + a₄·dln_m(-1)` gives
  `a₁ = −0.0465 (t −2.45)`, **`a₂ = +0.1358 (t +2.22)`**, `a₃ = +10.43 (t +2.09)`, R² 0.081.
  `a₂` is significant and right-signed the moment `ln_m` keeps its trend. `[stated, computed]`
* That specification's implied EC speed, **`b₀ = 0.0465`**, lands within 3% of the compiled
  `b0_m_ne = 0.048` (`model_facts`; `au_pac.mod:1838`). The production parameters are internally
  consistent with an *unfiltered* specification and inconsistent with the filtered one.

### 1.2 `a₁ = −0.2560` is an HP-cycle artefact — and the RDP eats it

`a₁` is not an EC speed. AR(1) of `HP1600(ln_m)` on the same sample: `ρ = 0.7851 (t +14.5)`, so
`1 − ρ = 0.2149` and `|a₁|/(1−ρ) = 1.19`. `[stated, computed]` `a₁` is, to within 19%, the filter's
own cycle-reversion rate — **5.3× the compiled `b0_m_ne`**.

Per the FINAL audit's own §3.1, `results_imports.mat` is read by `make_rdp_decompositions.m:492`.
**The RDP's import decomposition is therefore drawn with an EC speed 5.3× too fast.** The audit
records the dependency qualitatively; it does not size it. Sized here.

### 1.3 D3's asymmetry is real, but the audit points at the wrong leg

`au_pac.mod:3309` — `dln_m = w_m_ne*dln_m_ne + w_m_e*dln_m_e + g_m` — makes `dln_m_ne` a **demeaned**
growth rate, so `ln_m_ne_level` (`:3324`) is a cumulated demeaned growth: a **detrended** log level.
`au_pac.mod:3316` subtracts `g_c, g_ib, g_ih, g_g, g_x` from all five `iad` legs, so `ln_d_iad_ne`
(`:3328`) is detrended too. **Both model objects are detrended; the model has no deterministic trend
anywhere in the block.**

So HP-detrending `ln_m` in the estimator is **model-consistent**. The defect is that the *other* leg
was left un-detrended. The brief spots the right asymmetry and then §4.5 of the audit resolves it by
**un-detrending `ln_m`** (levels Engle–Granger) — moving the estimator *further* from the model's
basis. §3.5 item 5 concedes the point and calls it *"Disclosure, not a defect."* I disagree: §5.2.

---

## 2. D4 — the half-demeaning. **Real defect; provably zero parameter footprint.**

`meta.demean_values`: `dln_c_mean = 0.75962572`, `dln_ib_mean = 1.24296503` %/q; both series have
sample mean exactly 0 in `estimation_data.mat` `[stated, verified]`. Leg means over my window:
`dln_c +0.7611`, `dln_ib +1.2696`, `dln_ih +0.5299`, `dln_g +0.8879`, `dln_x +0.9568`,
`dln_m +1.4608` — my `dln_ih` mean matches the audit's §3.3 table exactly, so we are on the same
alignment. Omitted mass `0.193×0.75962572 + 0.276×1.24296503 = 0.489666 %/q`; `mean(iad_data)`
as-coded `+0.5095`, with means restored `+0.9992`. `[stated, computed]`

**The refutation.** `iad_raw(t) − iad(t) = 0.489666` for **every** `t` in the estimation window (both
series are non-NaN throughout), so
`ln_d_iad_raw(t) − ln_d_iad(t) = 0.489666·(t − t₀)` — **exactly a linear trend**. In any specification
containing `[1, t]`, D4 is exactly collinear with the trend regressor and every other coefficient is
numerically invariant. Verified, not argued:

| dl estimator | as-coded | D4-corrected |
|---|---|---|
| Step 1 trend | +0.9713 | +0.4816 |
| Step 1 `s_gap` | **+55.318 (t +3.27)** | **+55.318 (t +3.27)** |
| Step 2 `z(-1)` → `b₀` | **+0.0468 (t −2.00)** | **+0.0468 (t −2.00)** |
| Step 2 `dln_m(-1)` → `b₁` | **+0.0795** | **+0.0795** |
| levels `β̂` (trend, NW8) | **+1.8262 (se 0.2222)** | **+1.8262 (se 0.2222)** |
| levels `γ̂` (model conv.) | **−0.4087** | **−0.4087** |
| levels `δ̂` | +0.6303 | −0.2640 ( = 0.6303 − β̂×0.489666 ✓ ) |
| HP-both-sides `β̂` | +1.4102 | +1.4102 |
| ADF(4) `penratio`, const+trend | −1.23 | −1.23 |

`[stated, computed]`

> **`IAD_AUDIT.md` §3.3's claim that the half-demeaning is "the root defect" / "the real
> identification failure" is WRONG.** It changes no coefficient in any trend-inclusive or HP
> specification, and it does not move the cointegration verdict. It is not why β is unidentified.

What D4 *does* do, and what the text should say instead:

1. **Corrupts one narrative number.** `results_imports_dl.txt`'s *"import-penetration: imports outgrow
   demand 3.8%/yr"* is `+0.4816 %/q = 1.93%/yr` once corrected — and **exactly 0.00 %/q** in the
   model-consistent basis (§3.1). The audit's "~2× overstated" is right; the honest statement is
   *"the model-basis penetration trend is zero."*
2. **Changes every *no-trend* specification** — which is the model's own case, since `ln_m_ne_eq`
   (`:3342`) has no trend: `β̂ 3.158 → 1.542`; `γ̂` (model conv.) `−0.189 → −0.457`. This is D4's only
   substantive econometric footprint and the audit does not report it.
3. `R²(ln_d_iad ~ 1,t)` = **0.869 as-coded, 0.969 corrected**. "Correcting" D4 by restoring the raw
   means makes the β/δ collinearity **worse**, not better. §3.3 uses the artefact to explain the
   collinearity; the causation runs the other way.

---

## 3. Can *any* specification identify β? **No — and I built a fourth basis to try.**

### 3.1 The model-consistent basis (which nobody has run)

`au_pac.mod:3316` demeans **five of five** legs; the estimator demeans **two of five**. Neither the
audit's basis (a1), nor (a2) as described, nor spec (d) reproduces the model's object. I built it:
restore the two `estimation_data` means, subtract each leg's own sample mean, cumulate, and pair with
the HP-detrended `ln_m` — which per §1.3 *is* the model's treatment of the import level.

```
mean(iad_model_basis) = +0.0000  (by construction)
cumulated index vs [1,t]:  drift -0.1025 %/q,  R2 = 0.3015     (as-coded: +0.4150, R2 0.869)

UNRESTRICTED   y = 1 + a1*HP(ln_m)(-1) + a2*ln_d_iad_dm(-1) + a3*s_gap(-1) + a4*dln_m(-1)
   a1 = -0.2846 (t -5.26)   a2 = +0.0679 (t +2.16)   a3 = +19.158 (t +3.84)   R2 0.213
   => b0 = 0.2846 ;  beta = 0.238 (se 0.110, t vs 1 = -6.91) ;  gamma_model = -0.673

BETA = 1 IMPOSED (single EC term)
   EC(-1) = +0.1088 (t +3.50)   s_gap(-1) = +11.794 (t +2.42)   dln_m(-1) = +0.0183
   => b0 = 0.1088 ;  gamma_model = -1.084
```

`[stated, computed]` A **fourth** basis, a **fourth** β̂ (0.238), disagreeing with all three the audit
already has (0.29 / 1.83 / 3.16). Strongest available corroboration of §3.4; I could not break it.

**It also produces a live number the drafted experiment would never generate:
`b₀ = 0.1088 (t +3.50)` — 2.3× the compiled `b0_m_ne = 0.0480`.** See §5.2.

### 3.2 There is no cointegration — in any basis

ADF(4), my computation:

| series | deterministics | ADF t | 5% cv |
|---|---|---|---|
| `100·ln_m` | const+trend | −1.39 | −3.45 |
| `ln_d_iad` as-coded | const+trend | −2.14 | −3.45 |
| `ln_d_iad` D4-corrected | const+trend | −2.14 | −3.45 |
| **`ln_d_iad` model basis (5/5 demeaned)** | const | **−0.64** | −2.89 |
| `penratio = (ln_m − ln_d_iad)·100` | const+trend | −1.23 | −3.45 |
| `penratio` D4-corrected | const+trend | −1.23 | −3.45 |
| **EC term, model basis, β = 1** | const | **−1.08** | −2.89 |
| Step-1 EG residual `z` (β imposed, trend, `s_gap`) | const | **−1.07** | EG ≈ −3.4 |
| `s_gap_proxy` | const | −3.81 | −2.89 → **I(0) ✓** |

`[stated, computed]` My numbers differ from the audit's §3.4 table by ≤ 0.16 on every row (lag/trim
conventions) and agree on **every verdict**. The model's own error-correction term — the thing that
would justify the architecture — is I(1) at ADF −1.08.

Two consequences the audit does not draw:

* **`beta_m_ne = 1.00` is correct, for a stronger reason than the audit gives.** Not "β̂ is dispersed
  across specifications" (a symptom) but *"the cointegrating relation the estimator presupposes is
  absent from the data, so β has no sampling interpretation at all."*
  **⇒ Imposing β = 1 is the right call on every weight basis. D1 is therefore an accounting question
  ONLY: no re-estimation can support or refute it, and the D1 fix must ship *without* any
  accompanying re-estimation of β.** That is the brief's central question and this is my answer.
* **NEW DEFECT — `b0_m_ne = 0.0480`'s own provenance over-claims.** `au_pac.mod:1838` cites
  *"t = −2.01, N = 126"*; my replication gives `t = −2.00, N = 130`. But that `t` is the **Step-2 ECM
  statistic**, whose null distribution under no cointegration (Banerjee/Boswijk) has a 5% cv near
  **−3.5 … −3.8**, not −1.96. At −2.00 it **fails to reject no cointegration.** `b0_m_ne` is therefore
  *calibrated-by-OLS*, and the `:1838` comment is a Leg-E-class over-claim of exactly the family the
  register already tracks. Not in the audit.

---

## 4. γ = +73.67 — the units error, the sign error, and the audit's own error

### 4.1 What produces exactly +73.67 against −0.40

Two compounding basis errors, both violating CLAUDE.md's visible-bridge rule.

**Units (×100).** `s_gap_proxy = ln_twi − HP1600(ln_twi)`, *"units: log points (small)"*
(`prepare_trade_price_data.m:163`) — **FRACTION** class; I measure sd **0.05640**, max|·| **0.21356**.
The estimator's LHS and `ln_m_centered` are **PERCENT**. `gamma_m_ne` multiplies `(s_bar/100 + s_gap)`
— a fraction — inside a fraction-class gap (`au_pac.mod:3342`), so it is dimensionless. The printed
`73.6701` is `100 × elasticity`.

> ⚠ **The brief's own hard rule 4 has this backwards**, listing `s_gap` in the PERCENT class.
> CLAUDE.md's Conventions section is right (FRACTION), and `:3342`'s explicit `s_bar/100` bridge,
> `:2862` (*"the fraction-class `s_gap` delta"*) and `:3231` all confirm it. An auditor working from
> the brief's units rule would invert this finding.

**Sign (×−1).** `s_gap_proxy` is built from the RBA TWI, **up = AUD APPRECIATION**. The model's
`s_gap` is **up = DEPRECIATION** — stated twice in the monolith, `:1376` and `:1408`
(*"model sign s up=DEPRECIATION"*). The required flip is written down **in the same folder** at
`estimate_rer_commodity.m:9-12` and is applied for `theta_rer_com`; neither trade estimator applies
it. `[stated]`

⇒ `gamma_model = −(printed)/100`:

| artefact | printed | classical t | model convention |
|---|---|---|---|
| `results_imports.txt` `gamma_m` | +73.6701 | +3.61 | **−0.7367** |
| `results_imports_dl.txt` Step-1 `s_gap` | +54.82 | +3.26 | **−0.5482** |
| `results_imports_dl_precovid.txt` (trend) | +54.0876 | +3.87 | **−0.5409** |
| `results_imports_dl_precovid.txt` (trend+boom) | +55.5825 | +4.11 | **−0.5558** |
| **my replication, production Step 1** | **+55.318** | **+3.27** | **−0.5532** |
| compiled `gamma_m_ne` | — | — | −0.40 |

**Every artefact is right-signed once converted.** `results_imports_dl*.txt`'s annotation
*"gamma WRONG-SIGNED (+) → AU cannot identify relative price"* is **false**, and `au_pac.mod:1835`'s
*"AU can't identify it"* rests on it. I independently confirm the audit's §3.4 retraction — it is the
audit's single most valuable finding and it survived everything I threw at it.

### 4.2 **BLOCKING — the audit's own γ number is contaminated by a one-quarter `s_gap` misalignment**

§3.4's **"this pass"** column reports `dl Step-1, production spec: −0.317 (t 1.81)` and
`+ mining-boom: −0.329 (t 2.09)`, and on that basis the text asserts *"the production spec is
**insignificant** on the current vintage."* Its own "REVIEW_dim" and "committed artefact" columns say
−0.553 and −0.548.

My correctly-aligned replication gives **−0.5532 (t +3.27)**, reproducing the committed artefact
(−0.548, t +3.26) to 1%. I then searched a 12-variant misalignment grid for whatever produces −0.32:

| variant | γ (model conv.) | classical t |
|---|---|---|
| correct alignment | −0.5532 | +3.27 |
| `dln_ih` shifted ±1q, ±2q | −0.5455 … −0.5774 | +3.19 … +3.45 |
| `dln_c`/`dln_ib` shifted +1q, +2q | −0.5790, −0.6000 | +3.43, +3.54 |
| **`s_gap` shifted −1q** | **−0.3289** | **+1.88** |
| **`s_gap` shifted −1q + boom ramp** | **−0.3332** | **+2.11** |
| `s_gap` shifted −2q | −0.1674 | +0.93 |

`[stated, computed]` The audit's pair (−0.317 t 1.81 / −0.329 t 2.09) matches the **`s_gap` lagged one
quarter** pair (−0.3289 t 1.88 / −0.3332 t 2.11) and matches nothing else in the grid. γ is the only
coefficient in this regression materially sensitive to a one-quarter shift, which is why the error
surfaces here and nowhere else.

> **§3.4's "this pass" γ column is off-by-one in `s_gap`, and the sentence "the production spec is
> *insignificant* on the current vintage" is unsupported.** Fix before any register text is written —
> that sentence is the justification for a ruling.

**The verdict it supports survives, for a better reason.** HAC (Newey–West, 8 lags) on the same
Step-1 regression: **t = +1.62** (correct alignment), +1.95 with the boom ramp; and the Step-1
residual is I(1) (§3.2), so even the HAC `t` is non-standard. The correct sentence is
*"HAC-insignificant (t = +1.62), and non-standard regardless because the Step-1 residual has a unit
root"* — not *"insignificant on the current vintage."*

### 4.3 **BLOCKING — the disclosed γ range mixes incommensurable estimators, and points the wrong way**

§3.4's *"Range −0.15 … −1.68, a factor of eleven"*, and the §4.6 print-line
`[compiled -0.40; audit range -0.15..-1.68]`, mix two objects that do not measure the same quantity:

* **Levels-regression coefficients on a *stationary* regressor** (dl Step 1; β-free levels). These do
  **not** recover a long-run multiplier. With `ln_m` adjusting at speed `b₀` toward target `γ·s`, and
  `s` an AR(1) with persistence `ρ`, the levels projection coefficient is
  `γ · b₀ρ / (1 − (1−b₀)ρ)`. Measured: `ρ(s_gap) = 0.7478 (t +13.0)`, half-life **2.4 q**; the import
  half-life at `b₀ = 0.048` is **14.1 q**. Attenuation factor **0.1246** — imports never approach their
  RER-implied long run before the RER gap has reverted three times over.
* **ADL / ECM ratios `a₃/b₀`**, which *do* recover the long-run multiplier, unattenuated.

Like with like `[stated, computed]`:

| object | γ, model convention |
|---|---|
| ADL, no trend, no HP (`a₃/b₀`) | **−2.24** |
| ADL, with trend, no HP | **−1.68** |
| model-basis ECM, β = 1 (`a₃/b₀`) | **−1.08** |
| dl Step 1, −0.553 ÷ 0.1246 | **−4.44** |
| levels + trend NW8, −0.409 ÷ 0.1246 | **−3.28** |

> Every unattenuated read of the AU data puts `|γ_m|` between **1.1 and 4.4**. `−0.40` is not the
> midpoint of a range straddling it — it is an **order of magnitude below the bottom of it**.

This inverts the disclosure. The audit's framing invites a future reader to treat −0.40 as a
reasonable central value; the data say it is a **conservative floor**. That is still a good ruling,
and the *stability* argument makes it a strong one: tripling `|gamma_m|` would triple the
FX→trade→`yhat`→Taylor loop gain in a model with `0.0396%` of HYBRID band left
(`check_bk.m:92-108`; audit §5.5 stop 1).

**Recommended T0-c text:** keep −0.40; disclose it as a **stability-motivated conservative floor**
against an attenuation-corrected AU range of −1.1 … −4.4, sign confirmed, magnitude not pinned. Do
**not** disclose it as "AU can't identify it," and do not quote −0.15 … −1.68.

*Corroboration I could not break:* the earlier pass's "10–35× attenuation" (Monte Carlo) is the same
phenomenon; my closed form gives **8.0×** at `b₀ = 0.048`. Same order — but the "10–35×" has no
reproducible derivation in the audit folder and should be re-cited to the analytic formula above.

### 4.4 The export leg confirms the slip is a class, and confirms it is not corroboration

`results_exports.txt` (02-Jul-2026): `gamma_x = +10.8107` printed against compiled `gamma_x = +0.4`
(`model_facts`; `au_pac.mod:1548`). Same conversion ⇒ **−0.108 in model convention — wrong-signed** —
on `t = +0.57` (level leg) / `t = −1.14` (contemporaneous). `[stated]` I independently confirm §3.4's
balance paragraph and the withdrawal of the export corroboration. The RER sign/units slip is a
**four-artefact family** (`results_imports.txt`, `results_imports_dl.txt`,
`results_imports_dl_precovid.txt`, `results_exports.txt`) — a class, not a slip.

---

## 5. Are the proposed re-estimation designs sound?

### 5.1 RESOLVED — designer open question 1 (`a₁ = −0.2560` vs `−0.2032`; N = 126 vs 130)

**`−0.2560` is correct and reproducible; the `−0.2032` implementations are wrong.** My independent
build reproduces `a₁ = −0.2560` to 4 dp on current data, and `−0.2575` restricted to the last 126
observations. **`dln_ih` alignment is not the cause:** shifting `dln_ih` by ±1q, ±2q moves `a₁` to
−0.2565 / −0.2804 / −0.2815 / −0.2951 — never near −0.2032. `[stated, computed]` My
`mean(dln_ih) = 0.5299` matches the audit's §3.3 table, i.e. the correct alignment is the
`year*10+quarter` key onto the volume grid, as `estimate_trade_imports.m` codes it.

**The N gap is pure vintage:** `trade_price_data.mat`'s volume block ends 2025Q4; the committed
`results_imports.txt` was run four quarters earlier still. `[stated, computed]`

⇒ The audit's demotion of **A8** from assert to REPORT is right; its stated reason (*"two faithful
re-implementations disagree"*) is now superseded — **they were not both faithful.** The VINTAGE ROW
should record the four-quarter gap and the mixed-vintage `.mat`; that is the real finding.

### 5.2 §4.5 (levels Engle–Granger) — sound as description, but it is not the model's basis

**Sound:** the choice over "HP both sides" survives my check. HP-both-sides gives
`β̂ = +1.4102, se 0.1335, CI [1.15, 1.67], R² 0.466` — a *confident* answer with an I(1) EC term
underneath it, i.e. a two-sided-filter artefact. (Audit says 1.47, CI [1.07, 1.87]; same conclusion.)
It is also **exactly invariant to D4** (1.4102 both ways) — another instance of §2. `[stated, computed]`

**Unsound as drafted:** specification (d) fits a deterministic trend `δ` the model does not have, and
the design never runs the specification the model *does* have. §3.5 item 5 calls this *"disclosure,
not a defect."* It is a defect of the **experiment**, because:

* the only compiled parameters at stake (`b0_m_ne`, `b1_m_ne`) are estimated conditional on `δ`;
* the model-basis estimate of that same object is **`b₀ = 0.1088 (t +3.50)`, 2.3× the compiled
  0.0480** (§3.1) — a discrepancy spec (d) is structurally incapable of surfacing;
* the model-basis penetration trend is **0.00 by construction**, which is the cleanest statement of
  the D4 finding.

> **Add specification (e) — MODEL BASIS.** All five `iad` legs demeaned by their own sample means
> (after restoring `meta.demean_values` on `dln_c`/`dln_ib`), cumulated; `ln_m` HP1600-detrended;
> **no deterministic trend**; β = 1 imposed *and* free; ECM step on the resulting EC term. Print `b₀`,
> `b₁`, γ in model convention, and the ADF of the EC term. It is the only specification in the design
> whose coefficients live in the `.mod`'s own basis, and the only one that could change a compiled
> number.

### 5.3 §4.7 asserts

* **A4** (`max|s_gap_proxy| < 0.5`, `std < 0.2`) is a good **units** precondition — measured
  0.2136 / 0.0564, passes with room. But it **cannot catch the error that actually occurred**, which
  was the sign.
* **The §4.6 "sign-convention record" is too weak to promote to an assert, and I can prove it.** The
  design proposes printing `corr(s_gap_proxy, dln_pcom)` and *"expect > 0: commodity currency."*
  Under my own independently-constructed, plausible-looking `pcom` alignment I get **corr = −0.194**,
  against `results_rer_commodity.txt`'s implied **+0.23**. `[stated, computed]` I believe my alignment
  is the wrong one — **which is exactly the point: a correlation-sign guard whose value flips under
  an alignment error is not a guard.** Do not make it an assert.
* **The durable fix is naming, not asserting.** In every affected estimator, immediately after load:
  ```matlab
  s_gap_model = -D.s_gap_proxy;   % TWI up = APPRECIATION -> model s_gap up = DEPRECIATION
                                  % (estimate_rer_commodity.m:9-12). NEVER use s_gap_proxy below this line.
  ```
  and print every RER coefficient `/100` labelled `[model convention, dimensionless]`. A sign error
  that must be *re-introduced* to occur is a different risk class from one that must be *remembered*
  to avoid.
* **A5** (`N` identical across bases) is in tension with basis (a2)'s mining split: if a `dln_ib_m`
  series exists with a shorter span, the §4.2 union mask shortens `N` for *every* basis and breaks
  comparability with the committed artefacts. §4.2 anticipates this ("`dln_ib_m` if available") —
  make the consequence explicit in the VINTAGE ROW rather than letting A5 abort the run.
* **A8** as re-drafted (`abs(mean(E.dln_c)) < 1e-6`) is well-chosen. Keep.
* **A7** is a tautology check on arithmetic. Harmless; keep.

### 5.4 The experiment as drafted cannot fail, and should be cut

§4's own opening concedes it *"cannot adjudicate the weight basis"*; §5.5 deletes triggers 2, 3 and 4
as decision criteria. What remains of the econometric half — Steps 1 / 1b / 2 across six bases — is a
table of numbers none of which may be promoted, at the cost of a full MATLAB run and implementer time.

> **Recommendation:** keep §4.3 (the AU content artefact), the VINTAGE ROW, the demeaning audit and
> the HP-absorption regression test; **add specification (e)**; and **drop Steps 1/1b/2 for bases (b),
> (c′) and (c-AU)**. Six descriptive fits on a non-cointegrated system are no more informative than one.

### 5.5 Residual size — confirmed, with a correction the audit is missing

dl Step-2 residual sd = **2.636 %/q = 0.026360 FRACTION** (2.64× the compiled `eps_m_ne` stderr 0.01);
one-step 0.024516; model basis 0.025381 `[stated, computed]` — inside the audit's cited 0.0253–0.0260.
**But `eps_m_ne` sits on `dln_m_ne`, not `dln_m` (`au_pac.mod:3350`), and `w_m_ne = 0.95`**, so the
implied `eps_m_ne` sd is `/0.95` = **0.0263 – 0.0274**, i.e. **2.63 – 2.74×**. §5.3's *"do not
promote"* is right and I strengthen the reason: these are residuals of regressions with `R² ≈ 0.04–0.05`
and an I(1) EC term — **misspecification variance, not shock variance**. Endorsed without qualification.

---

## 6. BLOCKING — fix before the memo or register text is written

1. **§3.4's "this pass" γ column is off-by-one in `s_gap`** (−0.317 / −0.329 reproduce only under
   `s_gap` lagged one quarter; correct alignment gives −0.5532, t +3.27, reproducing the committed
   artefact). The sentence *"the production spec is insignificant on the current vintage"* is
   unsupported. Replace with *"HAC(NW8)-insignificant (t = +1.62), and non-standard regardless
   because the Step-1 residual is I(1)."* — §4.2
2. **§3.3's "the root defect / the real identification failure" is wrong.** D4 is exactly collinear
   with a linear trend and changes no coefficient in any trend-inclusive or HP specification
   (verified numerically, §2). Re-cast as: a *narrative* defect (the 3.8%/yr penetration figure) plus
   a real footprint confined to **no-trend** specifications (β 3.16→1.54, γ −0.189→−0.457). The
   identification failure is the absence of cointegration, which is D4-invariant. — §2
3. **The disclosed γ range −0.15…−1.68 mixes attenuated and unattenuated estimators** and makes −0.40
   look central when it is an order of magnitude below the bottom of the AU range (−1.1 … −4.4
   attenuation-corrected). Fix §3.4, the §4.6 print line and the T0-c disclosure text; keep −0.40 and
   re-justify it as a stability-motivated conservative floor. — §4.3
4. **Add specification (e), the model basis, to §4.5.** It is the only specification in the `.mod`'s
   own basis and it returns `b₀ = 0.1088 (t +3.50)` against the compiled 0.0480. An experiment that
   cannot surface a 2.3× discrepancy in a compiled parameter is mis-scoped. — §5.2
5. **New defect, not in the audit: `au_pac.mod:1838`'s `t = −2.01` is compared to the wrong critical
   value.** It is a Banerjee/Boswijk ECM statistic (5% cv ≈ −3.5…−3.8) and fails to reject no
   cointegration. `b0_m_ne` is calibrated-by-OLS; the comment over-claims. Leg-E class — add to §3.6
   and to the Tier-3 list. — §3.2
6. **Downgrade the §4.6 `corr(s_gap_proxy, dln_pcom)` sign record; do not promote it to an assert**
   (I get −0.194 under an independent alignment). Replace with the `s_gap_model = -s_gap_proxy` naming
   discipline across all four affected estimators. — §5.3

**Non-blocking corrections.** (i) `estimate_trade_imports.m:22` and `estimate_trade_imports_dl.m:22`
cite *"au_pac.mod lines 819-823"*; the weights are at **1822–1826** (819–823 is the
`rho_rKB_aux … nfa_gdp_ss` declaration block) `[stated]`. (ii) Record the `trade_price_data.mat`
mixed vintage (volumes 2025Q4, TWI 2026Q2) in §3.6. (iii) I independently confirm the "impossible
statistic": `results_imports_dl.txt` prints `trend +0.9489 (t=+0.00)` where my replication of the
identical regression gives **t = +42.03**.

---

## 7. WHAT SURVIVED — I tried to break these and failed

1. **D3 = BUG.** The one-step estimator cannot recover β, and `a₁ = −0.2560` is an HP-cycle artefact
   5.3× the compiled EC speed. Independently reproduced and independently explained (FWL
   orthogonality, not variance swamping). The audit's characterisation — *"not the root defect of the
   import block; the root defect of the evidence about the import block"* — is exactly right.
2. **β is not identifiable on this data, in any specification.** I built a fourth basis
   (model-consistent) specifically to break this and got a fourth β̂ (0.238) and a fourth failed
   cointegration test (ADF −1.08 on the model's own EC term). **`beta_m_ne = 1.00` imposed is correct
   on every weight basis; `au_pac.mod:1834` gets no edit; D1 is an accounting question only.**
3. **The γ sign/units retraction.** All four trade artefacts are right-signed once the documented
   TWI↔model flip and the ÷100 bridge are applied; `results_imports_dl*.txt`'s *"gamma WRONG-SIGNED
   → AU cannot identify relative price"* is false; `au_pac.mod:1835`'s conclusion survives but its
   stated reason does not. Confirmed on five independent specifications.
4. **`gamma_m_ne = -0.40` should not be promoted away from** — though the reason changes (§4.3).
5. **Do not promote the residual sd** — confirmed and made stricter by the `/0.95` correction (§5.5).
6. **The export corroboration is correctly withdrawn** — `gamma_x` flips to −0.108 against a compiled
   +0.4, insignificant. Confirmed independently.
7. **§4.1 I/O guard, §4.2 sample discipline, A8-as-drafted, A4 as a units guard, the HP-absorption
   regression test, and the demeaning audit** are well-designed. The demotion of A8-the-assert to a
   VINTAGE ROW is right (for a different reason — §5.1).
8. **The §5.5 stop conditions.** Nothing in this lens weakens stop 1 (register §1.-4 root-displacement
   analysis; 0.0396% of band) or stop 4 (energy twin in the same commit). §4.3 *adds* to stop 1: any
   future move on `|gamma_m|` toward the estimated range is a large loop-gain change on a model with
   essentially no band left, so the conservative calibration is doing stability work as well as
   measurement work.

---

## 8. Verdicts — econometrics lens only

| | designer | this review |
|---|---|---|
| **D1** | BUG | **Cannot be adjudicated by estimation — and now provably so.** β is not identifiable on any basis, so no fit comparison can support or refute the weight basis. If D1 is a bug it is a bug in *accounting*; the fix must ship without any accompanying re-estimation of β. No objection from this lens; no support either. |
| **D2** | BUG | Out of lens. |
| **D3** | BUG | **BUG — confirmed**, with the mechanism restated (§1.1), the wrong leg re-identified (§1.3), one sub-claim refuted (D4-as-root, §2), one number refuted (§4.2), one disclosure inverted (§4.3), and one new defect added (`b0_m_ne`'s critical value, §3.2). |
| **D4** | first-class defect | **Real as a construction defect; provably zero parameter footprint.** Exactly collinear with a linear trend; it explains no part of the failed identification. |

**Overall: REVISE.** Six blocking items in §6. The audit's core conclusions are sound and I could not
break them; what needs fixing is one contaminated number that drives a ruling, one over-claimed causal
attribution, one mis-framed disclosure, one missing specification, one un-recorded `.mod` over-claim,
and one guard that cannot guard.
