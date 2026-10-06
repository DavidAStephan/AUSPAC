# B — Can `phi_pc` be narrowed? Four estimators, one answer: no

**Session** 2026-07-29 · **HEAD** `66d4aed` (tree left dirty, nothing committed) · **Register** §4.8 / the
CPI-timing item · **Predecessor** `research/sessions_archive/session_2026-07-28/B_commodity_cpi_passthrough.md` §5.2
**Mandate** attempt to narrow `phi_pc`; land nothing. **Outcome: the attempt fails, and it fails
informatively.**

---

## 0. Headline — six findings, in decision order

1. **The `[0.48, 1.00]` interval reproduces exactly, and its cause is now identified — and it is
   NOT weak identification.** Inverting the model's map `ERPT(h=0) = 0.0923 − 0.0836·phi` against
   the HFCE moment `0.0284 (se 0.0120)` gives `phi = 0.7644 (se 0.1435)`, 95 % CI
   **`[0.483, 1.046]`**, upper-censored to `[0.48, 1.00]`. The slope `|dERPT/dphi| = 0.0836` is
   **7.0× the target's standard error**, so the objective is steep and `phi` is locally
   well identified. **The binding constraint is the precision of the data moment, not the
   parameter's identification.** Reaching a 95 % width of 0.20 needs `se(target) ≤ 0.0043` — a
   2.8× se reduction, i.e. roughly **8× the effective sample**. `[stated]`

2. **The principal's angle was tested and the restriction itself SURVIVES — but it does not buy a
   pin.** Formalised exactly: `cum^C_h = omega · Σ_k w_k(phi) · cum^M_{h−k}`, the consumer
   cumulative ERPT profile equals the *estimated border profile* run through the Koyck pipeline and
   scaled by the cost share, with the border and consumer distributed lags estimated as a **stacked
   system on a common sample with a joint HAC covariance** so `Cov(border, consumer)` is carried.
   Over `h = 0..12` the overidentifying **J-test does not reject** (p = 0.43 GLS, p = 0.999 diagonal
   weight, full sample). So "consumer timing = border timing plus a pipeline" is an admissible
   description of the data. **But the resulting interval is `[0.743, 0.981]` (width 0.238) at best,
   and it evaporates under two changes that the model itself dictates — see (3) and (4).**
   `[stated]`

3. **`phi_pc` is not separately identified from CONSUMER-INFLATION PERSISTENCE, and the model has
   neither.** The pass-1 consumer equation carried an own AR(1) (`rho_C = 0.556`, large). The
   model's `pi_c` has **no own lag**. Re-run in the model's own form (ECM level term, no AR), the
   border-restricted CMD collapses to **`phi = 0.000` with se 0.33–1.27, and `phi = 0` is not
   rejected at all** (`J0 − J = 0.00`). The same collapse happens in the direct estimator: Koyck
   NLS on realised import prices gives `phi = 0.765` with no AR term and **`phi = 0.000` once an
   AR term (`rho = 0.277`) is allowed to compete**. **Two different frictions fit the same ERPT
   profile; the remedy adds one of them, and the evidence cannot say which.** `[stated]`

4. **The discriminating test says the sluggishness is NOT import-specific — the remedy is aimed at
   the wrong leg.** Free distributed lags on **both** legs of `pi_c` simultaneously:

   | sample | import impact share | domestic impact share | shares equal? | domestic lags 1–8 = 0 | import lags 1–8 = 0 |
   |---|---|---|---|---|---|
   | full (N=216) | **0.423** | **0.284** | diff +0.139 (se 0.137), **t = 1.02** | **Wald 85.8/8, p < 1e−14** | Wald 17.1/8, p = 0.030 |
   | 1993Q2+ (N=132) | **0.495** | **0.392** | diff +0.104 (se 0.237), **t = 0.44** | **Wald 48.8/8, p < 0.001** | Wald 10.1/8, **p = 0.256** |

   The domestic cost leg is **at least as lagged as the import leg**, and in the decisive post-1993
   window the **import lags are jointly insignificant while the domestic lags are highly
   significant**. `phi_pc` puts a pipeline on the one leg the modern sample says is *not*
   lagged. `[stated]`

5. **In the post-float window the data reject the model's LEVEL of consumer ERPT, not only its
   timing — and no `phi_pc` can fix a level.** Long-run consumer ERPT: full sample
   `+0.1087 (se 0.0470)`, model 0.1610 is **1.11 σ** away (fine); **1993Q2+ `−0.0119 (se 0.0348)`,
   model 0.1610 is 4.97 σ away (rejected).** Because the Koyck weights sum to one *by design*,
   `phi_pc` is a pure timing instrument. This is visible directly in the model-space minimum
   distance: **three of four data profiles reject the model at every `phi` on the grid**
   (J = 80 / 64 / 156 on 7 df). `[stated]`

6. **Verdict: `phi_pc` does not narrow — the honest interval WIDENS.** Across four estimators the
   point estimate spans **0.00 to 0.97**, and the moving-block bootstrap of the single most direct
   estimator puts the 95 % interval at **`[0.000, 0.935]` with a bootstrap median of 0.000** — wider
   than, and not nested in, the `[0.48, 1.00]` it was meant to beat. **Recommendation: do NOT land
   the CPI remedy in a future session either, on the evidence as it now stands. Document the impact
   front-loading as a named RDP limitation.** Every "narrow" interval found in this pass belongs to
   a specification the data reject or one the model cannot deliver. `[stated]`

---

## 1. Method and provenance

Four estimators, all new this session, all self-contained and re-runnable:

| artefact | what |
|---|---|
| `data/pac_blocks/estimate_phi_pc_narrowing.m` / `results_phi_pc_narrowing.txt` | Routes 0 / A / B / C, pass 1 |
| `data/pac_blocks/estimate_phi_pc_narrowing2.m` / `results_phi_pc_narrowing2.txt` | pass 2: conditioned CMD, model-form consumer eq, `omega` fixed vs free, moving-block bootstrap, long-run level test |
| `data/pac_blocks/estimate_phi_pc_narrowing3.m` / `results_phi_pc_narrowing3.txt` | pass 3: the discriminating both-legs test |
| `data/pac_blocks/export_phi_pc_profiles.m` / `phi_pc_profiles.mat` | four estimated cumulative consumer ERPT profiles + HAC covariances |
| `dynare/b4_phi_pc_mindist.m` / `b4_phi_pc_mindist.txt` | **model-space** minimum distance: one Dynare build, `phi` swept on the exact backward `(T,R)` |

Data via `get_series` only (single source of truth): `A2303940R` (HFCE deflator, SA), `A2303730T`
(GDP deflator, SA), `A2303729J` (imports deflator, SA), `FXRTWI_full`, `x10001` (headline CPI).
Units `100·dlog` throughout = the model's **percent class**. Sign: TWI up = appreciation; all
reported ERPTs are flipped into the model's convention (`e_level` up = depreciation = prices up).
HAC Newey–West `L = 8` everywhere. A **2000Q3 GST dummy** is included in every consumer regression
— the model handles that event with its own `alpha_GST·tau_GST_gap`, so leaving it in the residual
is pure added noise. `[stated]`

**Model side is self-asserting.** `b4_phi_pc_mindist.m` builds `au_pac_b2erpt.mod`
(`-DREGIME=0 -DERPTLAG=1 -DCOMFX=1`, `beta_s_news = 0`) **once**, then rebuilds the exact backward
state space from `au_pac_b2erpt.dynamic_g1` per `phi` — no re-compile, machine precision. It
**asserts** that `phi = 0` reproduces the committed CPI ERPT profile and errors out otherwise;
the assertion passed at `Q1/Q2/Q3 = 0.1016 / 0.1564 / 0.1816`, matching 2026-07-28 §3.2 to 4 dp.
`max|eig| = 1.000000`, `n_exp = nfwd = 0`. **Only one Dynare process ran, and it built
`au_pac_b2erpt` only — `dynare/au_pac/` was not written by this session.** `[stated]`

**`b_sr_pm = 0.5494` and `omega_pc = 0.2162` were READ, never re-estimated or changed.**
`phi_pc` occurs **0 times** in `dynare/au_pac.mod` (verified by grep at the end of the pass).

---

## 2. TASK 1 — reproducing `[0.48, 1.00]`, and why it is wide

| target | value | implied `phi` | se | 95 % CI |
|---|---|---|---|---|
| HFCE impact, full sample | 0.0284 (se 0.0120) | **0.7644** | 0.1435 | **[0.483, 1.046]** → recorded `[0.48, 1.00]` |
| HFCE impact, 1993Q2+ | 0.0011 (se 0.0066) | 1.0909 | 0.0789 | [0.936, 1.246] — unattainable |

**Reproduced exactly.** The estimator is a *just-identified inversion of one moment*: sample
1970Q1–2026Q2 on the HFCE deflator, N = 215, HAC L = 8, and the width is **entirely**
`2 × 1.96 × se(target) / 0.0836`.

**The diagnosis matters for everything that follows.** This is **not** weak identification and
**not** a flat objective: `|dERPT/dphi| = 0.0836` is 7.0× the target se. It is **not** a short
effective sample in the mechanical sense either — 215 quarters is long. It is that the *moment
itself is barely 2 σ from zero* (`t = −2.37`). The consumer-price response to the exchange rate is
a genuinely small and imprecisely measured object in Australian data, and any estimator that
identifies `phi_pc` off that response inherits its noise one-for-one. **To narrow `phi_pc` you must
find a more informative moment, not a better-conditioned estimator.** That is what Routes A–C
attempt. `[stated]`

---

## 3. TASK 2 — the border-inherited-timing restriction

### 3.1 The exact formalisation

The border ERPT profile is estimated precisely. The model's `pi_c` takes `pi_m_ne` — the border
price — and multiplies it by the I-O cost share `omega_pc`, contemporaneously. The proposed remedy
interposes a Koyck pipeline. Written in terms of *cumulative dynamic multipliers with respect to a
permanent 1 % depreciation*, the remedy's content is **exactly**

```
cum^C_h  =  omega · Σ_{k=0..h} w_k(phi) · cum^M_{h−k} ,     w_k = (1−phi)·phi^k ,  Σ w = 1
```

with **`phi = 0` being the current model**: "the consumer leg inherits border timing with no extra
lag". So the principal's angle has a precise test — and note what it implies: **the border
coefficient cannot itself *supply* a value of `phi > 0`. `phi` is by construction the deviation
from border timing.** What the border *can* do is supply the **input kernel**, so that the consumer
data are asked only about `(omega, phi)` — 2 parameters from 8–13 moments instead of 1 from 1.
That pooling is the source of any narrowing available. `[inferred — this is the analytical step,
and it is the correct reading of the restriction]`

Implementation: border and consumer distributed lags (0–8 lags of `dlog TWI`, own dynamics, `dlog
pQ` control, GST dummy) estimated **on a common sample as a stacked system**, with the joint HAC
sandwich `V = D⁻¹ S D⁻¹` over the stacked scores so the cross-equation covariance is carried.
Cumulative multipliers by delta method. Classical minimum distance over `h ∈ {0,1,2,3,4,6,8,12}`
with the weight matrix eigenvalue-floored at `1e−3 · max eig` (the raw `Omega` is rank-deficient —
13 multipliers are functions of only 10 free coefficients per equation — and pass 1's unfloored
`pinv` produced a spuriously tight `phi = 0.790 ± 0.047` by loading near-null directions; that
number is **retracted**). `[stated]`

### 3.2 Result — the restriction is not rejected, and it does not pin `phi`

Full sample, N = 215, consumer equation **as pass 1 had it (own AR(1), `rho_C = 0.556`)**:

| weight | `omega` | **`phi`** | se | 95 % CI | J / df | p | `phi = 0` rejected? |
|---|---|---|---|---|---|---|---|
| GLS, `omega` free | 0.192 (0.067) | **0.862** | 0.061 | **[0.743, 0.981]** | 5.97 / 6 | 0.43 | yes, p = 0.011 |
| DIAG, `omega` free | 0.240 (0.057) | 0.826 | 0.089 | [0.652, 1.000] | 0.42 / 6 | 0.999 | yes, p < 0.001 |
| GLS, `omega` **fixed at 0.2162** | 0.2162 | 0.874 | 0.035 | [0.806, 0.942] | **6.13 / 7** | 0.52 | yes, p < 0.001 |

**The restriction survives** (J p-values 0.43–0.999). Best interval width **0.238** — a genuine
2.4× improvement on 0.563. **If this were the whole story, the answer would be "yes, it narrows,
to `phi ≈ 0.86 [0.74, 0.98]`".** It is not the whole story.

### 3.3 The restriction survives; the *specification* does not

Two changes are not optional — the model dictates both — and each one destroys the result.

**(a) `pi_c` has no own lag.** Re-running the consumer equation in the model's own form (ECM level
term, no AR):

| spec | `omega` | **`phi`** | se | 95 % CI | J p | `phi = 0` rejected? |
|---|---|---|---|---|---|---|
| full, model form, GLS, `omega` free | 0.038 (0.022) | **0.000** | 0.328 | [−0.64, 0.64] | 0.17 | **no — `J0 − J = 0.00`** |
| full, model form, DIAG, `omega` free | 0.021 (0.014) | **0.000** | 1.273 | [−2.49, 2.49] | 0.64 | **no** |

The model-form consumer cumulative profile is **flat and indistinguishable from zero at every
horizon**: `+0.0188, +0.0211, +0.0134, +0.0095, +0.0092, +0.0048, −0.0079, −0.0186, −0.0289…`
against standard errors of 0.011–0.030. The slow build-up that pass 1's estimator attributed to an
import pipeline was **consumer-inflation persistence**, and the model contains no such term.

**(b) `omega` is not free in the model.** Forcing `omega = omega_pc = 0.2162` — the only version
the model can actually deliver, since the Koyck weights sum to one — on the model-form profile
gives an apparently razor-sharp `phi = 0.822 ± 0.021`, **but `J = 36.0 on 7 df, p < 0.001`. The
restriction is rejected.** That apparent precision is the precision with which a *rejected* model
is fitted, and must not be read as a pin. Same pattern post-1993 (`phi = 0.872 ± 0.013`, J = 59.1,
p < 0.001). `[stated]`

> **Verdict on Task 2.** The border-to-consumer timing restriction is **not rejected by the data**
> — consumer timing is statistically compatible with border timing convolved with a geometric
> pipeline. **But the restriction does not pin `phi_pc`, because in the specification the model
> actually has (no `pi_c` own lag, `omega` fixed) the consumer profile carries no usable signal and
> `phi = 0` cannot be rejected.** The finding is not "consumer timing genuinely differs from border
> timing"; it is "the consumer profile is too weak to say". `[stated]`

---

## 4. TASK 3 — three alternative routes

### 4.1 Route B — direct Koyck NLS on the model's own `pi_c` equation

The most informative available regressor: **realised** import prices, not just their TWI-driven
component.

```
d p_C = c + a·d p_Q + b_EC·(p_C_star(−1) − p_C(−1)) + omega·PIPE_t(phi) + gst·D2000Q3 + e
PIPE_t(phi) = Σ_{k=0..16} w_k(phi)·d p_M,t−k
```

Concentrated least squares over a `phi` grid (linear in everything else given `phi`), full NLS-HAC
sandwich, plus a moving-block bootstrap (L = 8, B = 1500) because the Wald se is suspect near a
boundary.

| sample | AR term | **`phi`** | `omega` | HAC Wald 95 % | profile-SSR 95 % | **bootstrap 95 %** |
|---|---|---|---|---|---|---|
| full, N=208 | no | **0.765** | 0.148 | [0.537, 0.993] w 0.46 | [0.000, 0.800] | **[0.000, 0.935] w 0.94**, median **0.000** |
| full, N=208 | yes (`rho = 0.277`) | **0.000** | 0.049 | [−1.05, 1.05] | [0.000, 0.980] | [0.000, 0.920] |
| 1993Q2+, N=132 | no | **0.000** | 0.024 | [−1.85, 1.85] | [0.000, 0.980] | [0.000, 0.980] |
| 1993Q2+, N=132 | yes | **0.000** | 0.022 | [−1.96, 1.96] | [0.000, 0.980] | [0.000, 0.980] |

Three things to read here. **(i)** The point estimate on the full sample, no AR, is **0.765** —
strikingly the same as the single-moment inversion, an independent corroboration of the *point*.
**(ii)** The **bootstrap median is 0.000 while the point estimate is 0.765**: the sampling
distribution is bimodal and piles at the boundary, so the HAC Wald se (0.116) **materially
overstates** precision. The honest interval from the most direct estimator is `[0.000, 0.935]`.
**(iii)** Adding an AR term moves `phî` from 0.765 to 0.000 — the identification failure in (3) of
the headline, seen directly. Bootstrap `P(phi_full > phi_1993Q2+) = 0.346`: **the two windows'
estimates cannot even be signed apart.** `[stated]`

### 4.2 Route C — IV, instrumenting `d p_M` with `dlog TWI` lags 0–8

`phî = 0.000`; 95 % criterion-inversion set `[0.000, 0.730]`; `J(0) = 6.69 < J(0.5) = 8.17 <
J(0.75) = 10.86 < J(0.90) = 12.94` — **monotonically worse in `phi`.** When only the (arguably more
exogenous) FX-driven variation in import prices is used, the data prefer **no pipeline at all**.
This route points the opposite way from Route B's point estimate. `[stated]`

### 4.3 Route D — MODEL-SPACE minimum distance (the route the brief suggested)

Instead of a data-space kernel, match the **model's own** cumulative consumer ERPT profile —
computed inside `au_pac_b2erpt` at `REGIME=0` so it carries the ECM leg, the domestic-price
feedback and all GE — to each estimated data profile at `h ∈ {0,1,2,3,4,6,8,12}` simultaneously,
weighted by the profile's HAC covariance. One build, `phi` swept 0 → 0.97 on the exact `(T,R)`.

| data profile | `phî` | J / 7 df | p | 95 % criterion set | width |
|---|---|---|---|---|---|
| **full, AR consumer eq** | **0.89** | 12.55 | **0.084** | **[0.83, 0.97]** | **0.14** |
| full, MODEL FORM | 0.77 | 79.99 | **< 1e−13** | [0.75, 0.80] | 0.05 — **meaningless, model rejected** |
| 1993Q2+, AR consumer eq | 0.97 | 63.71 | < 1e−10 | [0.96, 0.97] | **model rejected** |
| 1993Q2+, MODEL FORM | 0.78 | 155.82 | < 1e−29 | [0.76, 0.79] | **model rejected** |

**Exactly one of four cells produces a fit the data do not reject**, and it is the cell whose
consumer equation carries the AR(1) the model does not have. The other three reject the model **at
every `phi` on the grid** — because, as §5 of the headline says, `phi` moves timing only and cannot
repair a disagreement about the *level* of long-run consumer ERPT. `[stated]`

---

## 5. TASK 4 — the resulting interval, stated plainly

**The pass-criterion.** For the remedy to become recommendable, the 95 % interval on `phi` must map
into a range of implied impact ERPT no wider than that moment's own standard error:
`2 × 1.96 × se(phi) × 0.0836 ≤ 0.0120` ⇒ **95 % width on `phi` ≤ 0.144.**

**Every interval found, ranked, with whether the underlying specification survives its own
specification test:**

| route | `phî` | 95 % interval | width | ≤ 0.144? | spec accepted by the data? |
|---|---|---|---|---|---|
| 2026-07-28 single-moment inversion | 0.764 | [0.48, 1.00] | 0.52 | no | just-identified (untestable) |
| **model-space MD, full + AR** | **0.89** | **[0.83, 0.97]** | **0.14** | **yes** | **yes (p = 0.084) — but see below** |
| CMD, full + AR, GLS, `omega` free | 0.862 | [0.743, 0.981] | 0.238 | no | yes (p = 0.43) |
| CMD, full + AR, `omega` = 0.2162 | 0.874 | [0.806, 0.942] | 0.136 | yes | **NO — J p < 0.001** |
| CMD, full + AR, diagonal W | 0.826 | [0.652, 1.000] | 0.348 | no | yes (p = 0.999) |
| CMD, 1993Q2+, MODEL FORM | 0.882 | [0.611, 1.153] | 0.54 | no | yes (p = 0.15) |
| CMD, full, MODEL FORM | **0.000** | [−0.64, 0.64] | 1.28 | no | yes (p = 0.17) |
| Koyck NLS, full, no AR (bootstrap) | 0.765 | **[0.000, 0.935]** | 0.94 | no | — |
| Koyck NLS, full, with AR | 0.000 | [0.000, 0.920] | 0.92 | no | — |
| Koyck NLS / CMD, 1993Q2+ | 0.000 | [0.000, 0.980] | 0.98 | no | — |
| IV | 0.000 | [0.000, 0.730] | 0.73 | no | — |
| model-space MD, 3 remaining cells | 0.77–0.97 | 0.01–0.05 | — | — | **NO — rejected at every `phi`** |

**Two cells meet the width criterion. Neither can be acted on.**

- `CMD, omega = 0.2162` (width 0.136) is **rejected by its own J-test at p < 0.001**. Precision
  under a rejected restriction is not a pin.
- `model-space MD, full + AR` (width 0.14, J p = 0.084) is the only genuinely non-rejected narrow
  cell, and I do **not** recommend acting on it, for four independent reasons: **(i)** it is 1 of
  4 cells and the other 3 reject the model at every `phi`; **(ii)** its criterion set is computed
  with an eigenvalue-floored weight matrix that is known to overstate precision — the *data-space*
  CMD against the very same profile gives `[0.743, 0.981]`, width 0.238, i.e. 1.7× wider;
  **(iii)** its data profile is generated by a consumer equation with `rho_C = 0.556`, a term the
  model does not contain, and §6 shows that term is doing the work; **(iv)** the bootstrap of the
  most direct estimator on the same sample puts the interval at `[0.000, 0.935]`.

> **The honest interval is the union of the intervals whose specifications the data accept:
> `[0.000, 0.935]` ∪ `[−0.64, 0.64]` ∪ `[0.743, 0.981]` ∪ `[0.611, 1.153]` ∪ `[0.83, 0.97]`
> ≈ the whole admissible range `[0, 1]`. `phi_pc` did not narrow. It WIDENED.** `[stated]`

---

## 6. The finding that changes the recommendation — the remedy is aimed at the wrong leg

The `phi_pc` / persistence identification failure (§0.3) is not a nuisance; it is separable, and I
separated it. The two hypotheses differ in exactly one place: **a Koyck import pipeline lags only
the import leg; intrinsic `pi_c` sluggishness lags both.** So estimate free distributed lags on
**both** legs of `pi_c` and compare their impact shares (`estimate_phi_pc_narrowing3.m`):

**Full sample (N = 216):** import impact share **0.423**, domestic impact share **0.284**;
difference `+0.139 (se 0.137), t = 1.02` — **not distinguishable**. Domestic lags 1–8 jointly:
**Wald 85.8 on 8 df, p < 1e−14**. Import lags 1–8 jointly: Wald 17.1, p = 0.030.

**1993Q2+ (N = 132):** import impact share **0.495**, domestic **0.392**; difference
`+0.104 (se 0.237), t = 0.44`. Domestic lags 1–8: **Wald 48.8, p < 0.001**. Import lags 1–8:
**Wald 10.1, p = 0.256 — insignificant.**

Individual domestic lag coefficients are large and precise (`+0.179 t=4.01`, `+0.112 t=3.42`,
`+0.068 t=2.15`, `+0.113 t=3.01`, `+0.131 t=3.66` full sample); individual import lags are mostly
noise.

> **`pi_c`'s missing friction is general, not import-specific — and in the decisive post-1993 window
> the import leg is the one that shows NO significant lag structure at all. A parameter that slows
> the import leg alone is the wrong instrument for the defect that is actually there.** The
> 2026-07-28 diagnosis (the model front-loads consumer ERPT) is **confirmed and unretracted**; the
> *localisation* of the defect to `omega_pc·pi_m_ne` is what this pass overturns. `[stated]`

**A second, independent reason not to proceed.** The remedy preserves the long run by construction,
but the long run is itself in dispute: long-run consumer ERPT is `+0.1087 (se 0.0470)` full sample
(model 0.1610 is 1.11 σ away — fine) and **`−0.0119 (se 0.0348)` post-1993 (model is 4.97 σ away —
rejected)**. **In the modern sample the data cannot establish that consumer FX pass-through exists
at any horizon.** Re-timing a pass-through whose existence the decisive window rejects is not a
defensible use of a new degree of freedom. `[stated]`

---

## 7. Recommendation and the honest remaining options

**RECOMMENDED: option (b) — leave the model as it is, and document the front-loading as a named
limitation in the RDP.** Not because the diagnosis was wrong — it was right, and it stands — but
because (i) `phi_pc` cannot be pinned; (ii) the discriminating test says a pipeline on the import
leg is the wrong instrument; (iii) the post-1993 sample disputes the level, not just the timing;
and (iv) the measured blast radius (≥17 committed pins, a −19 % move in the R0 monetary→CPI pin, a
−28 % move in full-MCE, three trough quarters, a belief-VAR regen decision) is far too large to buy
with a parameter whose 95 % interval is the whole unit interval.

**Suggested RDP wording** (limitation, not a defect claim): *the consumption deflator's import-cost
leg enters contemporaneously, so the model delivers 63 % of its long-run consumer exchange-rate
pass-through in the impact quarter against a distributed-lag estimate of roughly 40 %; the
mis-timing is measured and localised, but the parameter that would correct it is not identified by
Australian data (95 % interval spans the admissible range), and the same evidence indicates the
underlying sluggishness is not specific to the import leg.*

**Option (a) — calibrate with disclosure at a stated value — is NOT recommended, and I want to be
explicit about why**, because the point estimates are seductive: three independent estimators land
at 0.76 / 0.77 / 0.86–0.89. But the bootstrap median of the most direct one is **0.000**, the IV
route prefers **0.000**, the model-form CMD prefers **0.000**, and adding an AR term to any
specification sends it to **0.000**. A calibration at 0.75 would be choosing one mode of a bimodal
objective and moving two RDP headline numbers on it. If a future principal nevertheless elects to
calibrate, the only defensible value is **`phi_pc = 0.75`** (the conservative smallest-change end,
inside every accepted interval except the model-form one, and the value already gate-measured:
HYBRID headroom improves 0.000444 → 0.000461, monotone in `phi_pc`) — and it must be labelled a
**calibration with a disclosed unidentified interval of `[0, 1]`**, never an estimate.

**The productive next step, if the front-loading is ever revisited, is a different question from
the one this session was given.** Settle **"import pipeline or `pi_c` persistence?"** *first*. §6
already tilts hard toward persistence, and unlike `phi_pc` a `pi_c` own-lag would be identified off
the domestic leg, where the data are strong (`t = 3.0–6.4` on individual lags). That is a
specification change of the same class and would need the same principal sign-off — but it would at
least be estimable. **This session makes no proposal to build it and did not test its gates.**

---

## 8. Scope discipline — what this pass did NOT do

- **Nothing landed.** `dynare/au_pac.mod` was not opened for editing; `phi_pc` occurs **0 times**
  in it (grep-verified after the last run). No new parameter, variable, equation or state was
  committed to the live model. No `pi_c` edit.
- **`b_sr_pm = 0.5494` was read, never re-estimated and never changed** — as required. It appears in
  this pass only as a documented constant and as the harness-validation target; the border
  regressions reproduced `g₀ = −0.5027 / −0.5040 / −0.4824 / −0.4910` (t = −13 to −17) across
  configurations, consistent with the 2026-07-28 record and with the committed value at 1.6–1.8 σ.
- **COMFX.** Nothing here bears on it and **no proposal to activate it is made or implied**. It is
  dead on K6 and stays dead. The one place it touched this pass — the `-DCOMFX=1` build flag in
  `b4_phi_pc_mindist.m` — was run with `beta_s_news = 0`, i.e. **inert**, purely so the profiles are
  comparable to the committed COMFX = 0 pins.
- **No gate was re-run and none was disturbed.** One Dynare process, `au_pac_b2erpt` only;
  `dynare/au_pac/` was not written by this session. The `phi_pc = 0` self-assertion in
  `b4_phi_pc_mindist.m` passed, confirming the variant still reproduces the committed CPI ERPT
  profile exactly.
- **Retraction, mine, from within this session:** the pass-1 Route A figure `phi = 0.790 ± 0.047`
  (95 % CI `[0.698, 0.882]`) is **withdrawn** — it came from a `pinv` on a rank-deficient weight
  matrix. The conditioned replacement is `0.862 ± 0.061`, and it is superseded in turn by §3.3.
- **Tree left dirty, as instructed.** No commit, no stash, no branch. New untracked files:
  four estimation scripts under `data/pac_blocks/`, `dynare/b4_phi_pc_mindist.m`, and this report.
  Their `.txt` / `.mat` outputs are covered by the repo's existing `.gitignore` rules
  (`*.txt`, `dynare/*.txt`, `*.mat`), consistent with every other estimator in `data/pac_blocks/`.
  Untracked `*_m7fixa.*` files in the tree belong to **another agent**, not to this pass.
