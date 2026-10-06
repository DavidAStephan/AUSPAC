<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# `w_iad_*` content-vs-share audit — DESIGN + VERDICTS

**Register:** opens §1.-6 (first bullet). **Related rulings:** §5.44 (marginal-VA-content
REJECTED; this audit is reopen-condition 1 of 4), §1.-4 (HYBRID root-displacement, still open),
§1.-5 (sd_gap diagnosis).

**Role:** DESIGNER. No MATLAB was run for this document. Every model-state value below came from
`python3 dynare/aux/model_facts.py <name>`; every arithmetic figure is reproduced from those
values and is marked `[stated, computed]`. No `.mod` file was edited.

---

## 0. Verdict summary

| defect | verdict | one line |
|---|---|---|
| **D1 content-vs-share** | **BUG** | The coefficient on a component's growth in an import *growth* equation must be the share `μ_j·w_j/w_m`. The implemented vector is a *content* vector `μ_j`. Both alternative readings (`iad` as a contribution; the weights as shares) are refuted — the share reading implies a **58.7% import content for dwelling investment** and **7.7% for consumption** against the model's own ABS-measured 21.62%. |
| **D2 foreign provenance** | **BUG** | `wp1044` is **not in `references/`** [stated] — its Eq-107 recipe is `[assumed-absent]` and I do not speculate. What *is* establishable in-repo is enough: the non-energy weights carry **no** provenance citation at all in the `.mod`; the only `wp1044` citation is on the *energy* twin (`:1827`); the values were never re-based despite AU I-O contents being in-repo and already used to derive the sibling `m_*`/`n_*`/`omega_pc` vector; and the one disclosure that would license a foreign calibration (`:1821` "import-CONTENT … NOT shares") is itself falsified by D1. |
| **D3 estimator detrending** | **BUG** — and the *diagnosis in the scouting note is too kind* | The HP substitution does not merely "drive the coefficient toward zero": it makes the regression identify **`b0·(β−1)`, not `b0·β`**. Under the theory's own unit elasticity the true coefficient is **exactly zero**, so `−0.0044 (t=−0.34)` is *confirmation* of `β=1`, and the correct recovery is **β̂ = 1 + a₂/b₀ = 0.983 ± 0.051** — not `−0.0173`. The `γ = +73.67` "units smell" is real but is a **reporting** bug, not an estimation one: `÷100` (percent LHS on a fraction-class `s_gap_proxy`) and a **sign flip** (`s_gap_proxy` up = APPRECIATION; model `s_gap` up = DEPRECIATION) give **γ = −0.737 (t = 3.61)**, and the production `dl` estimator's independent levels estimate gives **−0.548 (t = 3.26)** / **−0.541 (t = 3.87)** pre-COVID. The `.mod`'s "AU can't identify it" is **false**. |

**Additional finding, not in the D1–D3 brief** (§1.6): a fourth candidate — a missing `×100`
bridge on the RER leg of `ln_m_ne_eq` — was chased and **REFUTED**. The check and its resolution
are recorded because an auditor should see it was done.

**The one-sentence headline.** The import block's *aggregate* elasticity is right by arithmetic
luck (`Σ w_iad_ne = 1.073 ≈ 1`, which a five-component content vector with mean content ≈0.21
also produces — so `Σ≈1` is **not** evidence for the share reading); its *composition* is wrong
by 2.80× against consumption and 1.44× the other way against business investment; and the two
`.mod` comments that would have caught it (`:1821` "NOT shares", `:1835` "AU can't identify it")
are both false.

---

## 1. D1 — content-vs-share

### 1.1 The algebra, derived here

Let real imports be exhaustively attributable to final-demand components,
`M_t = Σ_j μ_j · D_{j,t}`, with `μ_j` the import content (real imports per unit of real
component *j*). Differentiating logarithmically,

```
dM/M = Σ_j (μ_j D_j / M) · (dD_j / D_j)          ⇒          dln M = Σ_j s_j · dln D_j
```

with

```
s_j ≡ μ_j D_j / M = μ_j w_j / w_m                and         Σ_j s_j = Σ_j μ_j D_j / M = 1 exactly.
```

So **the coefficient on `dln D_j` in an import growth equation is a SHARE, `s_j = μ_j·w_j/w_m`,
and the coefficient vector sums to 1 by construction.** A content vector `μ_j` is what
multiplies a *level* (`M = Σ μ_j D_j`), never a *growth rate*; `Σ_j μ_j` has no accounting
referent at all.

`au_pac.mod:3316` writes `iad = w_iad_ne_c·(dln_c − g_c) + …` — i.e. it puts `w_iad_ne_j` exactly
where `s_j` belongs, while `:1821` declares the vector to be `μ_j` ("import-CONTENT coefficients,
NOT shares — need not sum to 1"). **The declaration and the use site are mutually inconsistent.**
That inconsistency is the defect; it does not depend on where the numbers came from.

### 1.2 Is there some other reading that makes the implemented form correct?

Two candidate rescues, both tested. Both fail.

**Rescue A — `iad` is a *contribution* (pp of GDP), not a growth rate.** Then `iad` would be
`Σ_j μ_j w_j dln D_j` and the implemented coefficients would be `μ_j w_j`, not `μ_j`. Test it
dimensionally at **both** use sites, which need not agree:

* `:3350` `dln_m_ne = b0_m_ne·m_ne_gap(-1) + b1_m_ne·dln_m_ne(-1) + iad + eps_m_ne`. `iad` enters
  with a **hard-wired unit coefficient** alongside `dln_m_ne`, so `iad` must be in `dln_m_ne`
  units = *non-energy import volume log-growth*. A contribution is `w_m ×` smaller. **Fails.**
* `:3328` `ln_d_iad_ne = ln_d_iad_ne(-1) + iad`, feeding `:3342`
  `ln_m_ne_eq = beta_m_ne·ln_d_iad_ne + …` and `:3346` `m_ne_gap = ln_m_ne_eq − ln_m_ne_level`
  where `ln_m_ne_level` accumulates `dln_m_ne`. So `ln_d_iad_ne` must be in *import log-level*
  units. **Fails, independently.**

Both sites agree: `iad` is an import-volume log-growth. Rescue A is refuted twice over. Note the
asymmetry that makes this decisive: a *uniform* scale error in `iad` could in principle be
absorbed by `beta_m_ne` at site B — but **not** at site A, where the coefficient on `iad` is
literally `1`. And the error here is not uniform anyway; it is compositional.

**Rescue B — the weights *are* shares, and only their numerical values are foreign (i.e. D1 is
form-correct and this is purely D2).** Test by inverting: if `w_iad_ne_j` (recombined with the
energy twin) were `s_j`, the implied Australian import contents are `μ_j = s_j·w_m/w_j`.

| j | `w_j` | implied `μ_j` under the SHARE reading | model's own AU `μ_j` | plausible? |
|---|---|---|---|---|
| c | 0.55 | **0.0772** | `omega_pc = 0.2162` (ABS 5209 I-O, direct+indirect) | **NO** — contradicts a parameter in the same file by 2.80× |
| ib | 0.13 | **0.4645** | `1 − omega_pib = 0.322` | no |
| ih | 0.06 | **0.5865** | — | **NO** — 58.7% import content for Australian dwelling investment is not a defensible number for any economy |
| g | 0.20 | 0.1163 | — | (unconstrained) |
| x | 0.25 | 0.2952 | — | (unconstrained) |

`[stated, computed from model_facts values]`. **Rescue B is refuted.** The dwellings row alone
kills it; the consumption row kills it against a value in the same `.mod`.

**Conclusion: the numbers are contents (or content-like), and they occupy the slot where shares
belong. D1 = BUG.**

### 1.3 The size of the error

Metric: the **import leakage per 1% rise in component *j***, expressed in pp of GDP, i.e. the
coefficient inside `w_m·dln_m` — the object that actually enters `ln_Q_E` at `:3472` and the
production `ln_Q` demand chain. Correct value = `μ_j·w_j`; implemented value =
`w_m·(w_m_ne·w_iad_ne_j + w_m_e·w_iad_e_j)`.

| j | `w_j` | implemented coef in `w_m·dln_m` | content-consistent `μ_j·w_j` | ratio |
|---|---|---|---|---|
| c | 0.55 | **0.042481** | **0.118910** | **0.357×** (2.80× too small) |
| ib | 0.13 | **0.060387** | **0.041860** | **1.443×** |
| ih | 0.06 | **0.035190** | *(needs AU `μ_ih`)* | — |
| g  | 0.20 | **0.023265** | *(needs AU `μ_g`)* | — |
| x  | 0.25 | **0.073795** | *(needs AU `μ_x`)* | — |

`[stated, computed]`. Correct shares where AU contents exist: `s_c = 0.2162·0.55/0.23 = **0.5170**`
against an implemented `dln_m` coefficient of `0.1847`; `s_ib = 0.322·0.13/0.23 = **0.1820**`
against `0.2626`.

**Two internal consistency tests, both failed:**

1. *Content-exhaustiveness.* `Σ_j w_j·(w_iad_ne_j + w_iad_e_j) = **0.27826** vs `w_m = 0.23` —
   **+21.0%**. Read as contents, the vector claims more imports than the model's own import
   share. (Non-energy alone: `0.25714` vs `w_m·w_m_ne = 0.2185`, +17.7%.) `[stated, computed]`
2. *Coverage.* The GDP-E aggregator at `:3472` carries **seven** demand legs —
   `w_c, w_ib, w_ih, w_gc, w_gi (= 0.04), w_x, −w_m` plus the inventories term
   `(iv_gap − iv_gap(-1))`. `iad` has **five**, with no `dln_ig` leg and no inventories leg.
   Government investment and inventories both carry import content and are silently assigned
   zero. `[stated]`

### 1.4 Why the error hides — and why `Σ = 1.073` is *not* exculpatory

Under a **uniform** 1% rise in all five components, `iad = Σ w_iad_ne_j = 1.073%` — near
unit-elastic, which is the *correct aggregate* behaviour, and is also what the correct share
vector delivers (`Σ s_j = 1` exactly). So every aggregate-elasticity check passes and only
composition is wrong.

It is tempting to read `Σ = 1.073 ≈ 1` as evidence that the vector *is* a share vector (shares
sum to 1 by construction). **It is not.** A five-component *content* vector with mean content
≈ 0.21 also sums to ≈ 1, and Australia's own contents do exactly that
(`0.216 + 0.322 + μ_ih + μ_g + μ_x`). `Σ ≈ 1` is arithmetic coincidence with 5 components and a
~20% average import content, and it is precisely why this survived. **Do not use `Σ ≈ 1` as
evidence in either direction.** The decisive test is the implied-content back-out of §1.2.

The consequence is exactly the observed signature: exports happen to be nearly right
(`w_x/w_m = 1.087 ≈ 1`, so content and share nearly coincide), consumption — where
`w_c/w_m = 2.391` — is off by 2.8×, and business investment (`w_ib/w_m = 0.565`) over-responds by
1.44×. **A monetary shock is ~90% a consumption shock, so it leaks worst.**

### 1.5 The mining-capex leg — a second, separable finding

`:3313` states: *"Mining capex is import-heavy: strip it from the generic `dln_ib` term and route
the sole mining channel via `omega_m_imp*w_ib_m*dln_ib_m`."*

`omega_m_imp = 0.174` `[stated]` versus the generic `w_iad_ne_ib = 0.276`. On the model's own
numbers mining capex is **less** import-intensive than generic business investment, not more; and
against the model's other AU business-investment content (`1 − omega_pib = 0.322`) it is less
still. Holding total `dln_ib` fixed and shifting composition toward mining changes `iad` by
`w_ib_m·(omega_m_imp − w_iad_ne_ib) = **−0.02142**` per 1% `[stated, computed]` — mining-intensive
investment *reduces* imports in the compiled model. **The comment asserts the opposite of what
the parameters do.** This is a Check-G-class prose defect and is true independent of the D1 fix
(it survives the content→share conversion, since both legs pick up the same `w_ib/w_m` factor).

Note also that the impulse experiment matters: a 1% rise in `dln_ib_m` *with non-mining
unchanged* raises `dln_ib` by `w_ib_m·1%`, which the `−w_ib_m·dln_ib_m` term exactly cancels, so
the net effect is `+omega_m_imp·w_ib_m = +0.0365` — positive and structurally correct. The defect
is the *relative* content, not the netting.

`omega_m_imp` is **not** free to re-scale: `:1727` uses it as a genuine content in
`phi_mcapex_dom = (1 − omega_m_imp)·m_ib = 0.553980`. Any share-form fix must therefore convert
it *at the `iad` use site* (or introduce a separate share parameter), not change its value. See
§3.2.

### 1.6 Candidate D4 (missing `×100` on the RER leg) — CHASED AND REFUTED

Because the brief demands unit pedantry, the following was checked and must be recorded as
closed rather than left as an unstated worry.

`ln_m_ne_eq = beta_m_ne·ln_d_iad_ne + gamma_m_ne·(s_bar/100 + s_gap) + gamma_m_pne·((p_M_ne_level − p_M_ne_star_level)/100)`.
`ln_d_iad_ne` accumulates `iad`, whose drift constants are `g_c = g_y = 0.75` — a *percent*-looking
number. If `ln_d_iad_ne` were PERCENT-class while `(s_bar/100 + s_gap)` is FRACTION-class, the
RER and relative-price legs would be **100× too weak** and the calibrated `−0.40` would act as
`−0.004`.

**Refuted.** `au_pac.mod:4551-4556` (the shocks-block units doctrine) is explicit: the FRACTION
class contains *"real-quantity log-deviations & growth deviations (`yhat_*`, `q_m_gap`,
`dln_c/ib/ih/x/m/g/n` deviations, `s_gap`, `ph_gap`, `ln_*-levels`) — display ×100"*
`[stated]`. Corroborated three independent ways: `dynare/pins/CURRENT_IRF_PINS.txt` header —
*"fraction-class printed ×100 (%)"* — so the pinned `s_gap peak −0.672%` is `−0.00672` in the
solve `[stated]`; `:3223` `tb_gap = 100*(−w_x·x_gap + w_m·(…))` documents the volume gaps as
fraction-class needing a `×100` bridge into pp-of-GDP `[stated]`; and `:3206`
`ln_XN = ln_x_level + p_X_level/100` treats `ln_x_level` as log-class against a percent-class
deflator `[stated]`. The drift constants (`g_y = 0.75`) are a *reporting* seam only — they are
always subtracted at the point of use (`(dln_c − g_c)` in `iad`, `w_m·(dln_m − g_m)` in `ln_Q_E`),
so they never enter the dynamics. **`ln_m_ne_eq` is unit-consistent. There is no missing `×100`.
D4 does not exist.**

This also fixes the conversion arithmetic used in D3 below: the *estimator* works in PERCENT
against a FRACTION-class `s_gap_proxy`, so its recovered `γ` is `100×` the dimensionless
elasticity. The `100×` lives in the estimator, not the model.

---

## 2. D2 — foreign provenance, never re-based

### 2.1 What is establishable in-repo

* `references/` contains exactly: `FR-BDF-update.pdf`, `RBA_mon_transmission.pdf`, `peera/`,
  `dsge-aus.pdf`, `ecb-base.pdf`, `ecb-mc.pdf`, `ecb-re-base.pdf`, `peerb/`, `rba-dsge.pdf`,
  `wp736.pdf`. **`wp1044` is absent** `[stated]`. Its Eq-107 recipe — whether it defines contents
  or shares, and on what basis — is **`[assumed-absent]`**. I do not speculate about it, and no
  argument in this document rests on it.
* Inside `au_pac.mod`, `wp1044` appears **twice**: `:1827` (the *energy* IAD weights) and `:4540`
  (business investment). **The non-energy weights at `:1821-1826` carry no provenance citation at
  all** — only the falsified "import-CONTENT … NOT shares" description `[stated]`.
* `data/pac_blocks/estimate_trade_imports.m:22` reads
  `% wp1044 iad weights (from au_pac.mod lines 819-823)` — an attribution that is **second-hand
  from the `.mod`** and whose line numbers are stale by ~1000 lines `[stated]`.
* `data/make_rdp_decompositions.m:506` hardcodes the same five numbers
  (`w_c=0.193; w_ib=0.276; w_ih=0.161; w_g=0.106; w_x=0.337;`) with **no citation at all** — a
  third, uncontrolled copy of the vector `[stated]`.
* Australia's own contents are in-repo and already used for exactly this purpose: `omega_pc =
  0.2162` ("ABS 5209 I-O, direct+indirect"), `1 − omega_pib = 0.322`, `omega_m_imp = 0.174`, and
  the whole `m_*`/`n_*`/`w_nm_*` vector derived from `data/io_tables_australia.xlsx` by
  `data/build_io_bridge.m` `[stated]`. The machinery to derive an import-content vector from that
  same table is already present — `build_io_bridge.m:113-116` reads the `P6` imports row, and
  `leak_C = 1 − sum(B·f_C)/sum(f_C)` is the imports-plus-taxes complement of the VA content
  `[stated]`. Nothing was missing; it simply was not done.
* Project doctrine: *"ABS for all Australian series, FRED only for foreign"* and *"calibrate only
  where unidentified — and disclose when you calibrate"* (CLAUDE.md) `[stated]`.

### 2.2 Verdict

**BUG.** Transcribing a reference model's calibration is legitimate and this project does it
often — but the licence for it is (i) the parameter is unidentified on AU data, and (ii) the
calibration is *disclosed*. Neither holds. AU I-O contents exist in the repo, are used elsewhere
for the sibling coefficients, and disagree with the transcription; and the disclosure at `:1821`
is not merely thin, it is **false** (D1). The honest alternative reading — "deliberate calibrated
transcription, disclosure merely imprecise" — does not survive the fact that the *use site* and
the *declaration* describe two different mathematical objects.

**Severity is conditional and mostly subsumed.** If the D1 fix is adopted the values are replaced
by AU-derived shares and D2 disappears with it. D2 stands alone only in the counterfactual where
D1 were somehow ruled DELIBERATE.

**What is *not* claimed:** that `wp1044`'s numbers are wrong for France, that they are contents
rather than shares in the source, or anything else about the source document. `[assumed-absent]`.

---

## 3. D3 — estimator detrending mismatch

### 3.1 Which estimator is production

Two live estimators, and the distinction matters:

| file | writes | status | supplies |
|---|---|---|---|
| `estimate_trade_imports.m` | `results_imports.{mat,txt}` (23-Jul-2026 14:48) | **one-step; the D3-broken spec** | nothing in the `.mod` — but **`results_imports.mat` is read by `data/make_rdp_decompositions.m:492`**, so it drives the paper's import decomposition figure `[stated]` |
| `estimate_trade_imports_dl.m` | *nothing* — prints only (162 lines, no `fopen`) | **production**; two-step Engle-Granger, `β` imposed at 1, explicit penetration trend, **both sides in levels** | `b0_m_ne = 0.0480`, `b1_m_ne = 0.0804` (promoted 2026-07-24) `[stated]` |

So the D3 mis-specification does **not** contaminate `b0_m_ne`/`b1_m_ne`. It contaminates (a) the
RDP import-decomposition figure and (b) — more damagingly — the two `.mod` provenance comments
that rest on mis-read output.

**Ancillary provenance defect** `[stated]`: `results_imports_dl.txt` records that it was
"Generated … by `run_imports_dl_withfile.m`" — **a file that does not exist in the repo**; and
`data/check_estimation_vintage.m:64` registers the job
`'estimate_trade_imports_dl' → 'results_imports_dl.txt'`, expecting a script that writes no file.
The production `b0_m_ne`/`b1_m_ne` artefact is therefore not reproducible by any in-repo script
(the numbers *are* reproducible to stdout by `estimate_trade_imports_dl.m`). Tier-3 Leg-E class.

### 3.2 What the broken regression actually identifies

`estimate_trade_imports.m:115-124` runs

```
(dln_m − iad_data)  =  c + a1·ln_m_centered(-1) + a2·ln_d_iad_scaled(-1) + a3·s_gap(-1) + a4·dln_m(-1)
```

with `ln_m_centered = (ln_m − HP1600(ln_m))·100` and `ln_d_iad_scaled` a **cumulated, un-detrended
I(1) level** in the same percent scale.

The theory it is meant to estimate is
`dln_m − iad = b0·(β·ln_d_iad(-1) + γ·s_gap(-1) − ln_m(-1)) + b1·dln_m(-1)`, i.e. the EC regressor
must be the **level** `ln_m(-1)`. Substituting the HP-detrended series instead is not a neutral
reparameterisation: with `a1 = −b0`,

```
a1·ln_m_centered = −b0·ln_m + b0·ln_m_trend
```

so the regression **silently includes `+b0·ln_m_trend` as an extra regressor**. But
`ln_m ≈ ln_d_iad + δ·t + const` (that *is* the production `dl` estimator's Step-1 cointegration,
`R² = 0.931`, penetration `δ ≈ +0.95 %/q`), and HP1600 passes exactly that low-frequency content,
so `ln_m_trend ≈ ln_d_iad + δ·t + const`. Therefore

```
b0·ln_m_trend + a2·ln_d_iad  ≈  b0·β·ln_d_iad     ⟹     a2  ≈  b0·(β − 1)
```

**The regression identifies `b0·(β−1)`, not `b0·β`.** Under the theory's own unit elasticity the
true value of `a2` is **exactly zero**.

### 3.3 Re-reading the reported numbers

`results_imports.txt` `[stated]`: `a1 = −0.2560 (t=−4.68)`, `a2 = −0.0044 (se 0.0130, t=−0.34)`,
`a3 = +18.8560 (se 5.2213, t=+3.61)`, `a4 = +0.0695 (t=0.88)`, `R² = 0.1840`, `N = 126`.

**β.** As coded, `beta_m_hat = a2/b0 = −0.0173`. Correctly recovered given the HP absorption:

```
β̂ = 1 + a2/b0 = 1 − 0.0172 = 0.9828        se(β̂) = se(a2)/b0 = 0.0130/0.2560 = 0.0508
   t(H0: β = 1) = a2/se(a2) = −0.34         t(H0: β = 0) = 19.35
```

`[stated, computed]`. **The data cannot reject unit elasticity and reject zero elasticity
overwhelmingly.** The reported `−0.0173` is not a demand elasticity at all; it is
`(β̂ − 1)` mislabelled. The `.mod`'s `beta_m_ne = 1.00` is therefore **supported by this very
regression**, not imposed against it — the opposite of the standing story.

**γ.** Two independent errors in the recovery line `gamma_m_hat = b(4)/b0_m_hat`:

1. **Units.** LHS and `ln_m_centered` are PERCENT (`×100` of log); `s_gap_proxy` is
   `ln_twi − HP1600(ln_twi)` in raw log points, i.e. **FRACTION**
   (`data/prepare_trade_price_data.m:163`, comment *"units: log points (small)"*) `[stated]`.
   The model's `gamma_m_ne` multiplies a fraction inside a fraction-class gap (§1.6), so it is a
   dimensionless elasticity. The recovery therefore needs a **`÷100`**.
2. **Sign.** `s_gap_proxy` is built from the RBA TWI, **up = AUD APPRECIATION**. The model's
   `s_gap` is **up = DEPRECIATION** (`:1376`, `:1408`). The convention clash and the required flip
   are written down explicitly elsewhere in the same folder —
   `data/pac_blocks/estimate_rer_commodity.m:9-12`: *"TWI up = AUD APPRECIATION ⇒ `s_gap_proxy` up
   = appreciation. The MODEL's `s_gap` is OPPOSITE (up=DEPRECIATION…). So the model coefficient …
   = −(estimated `s_gap_proxy` elasticity)."* `[stated]` — **and the two trade estimators never
   apply it.**

Corrected:

| source | as reported | ÷100 | model convention (sign-flipped) | t |
|---|---|---|---|---|
| `estimate_trade_imports.m` one-step | `+73.6701` | `+0.7366` | **−0.737** | **3.61** |
| `dl` Step-1, full sample | `s_gap +54.82` | `+0.5482` | **−0.548** | **3.26** |
| `dl` Step-1, pre-COVID | `+54.0876` | `+0.5409` | **−0.541** | **3.87** |
| `dl` Step-1, pre-COVID + mining-boom ramp | `+55.5825` | `+0.5558` | **−0.556** | **4.11** |

`[stated, computed]`. **Right-signed, significant at t ≈ 3.3–4.1, and stable to ±3% across four
specifications and two samples.** The compiled value is `gamma_m_ne = −0.40`, calibrated on the
belief that the estimate was wrong-signed.

Note the triangulation that confirms both corrections at once: the naïve `+73.67` differs from
the calibrated `−0.40` by a factor of `−184`; the decomposition is
`(−1 sign) × (100 units) × (1.84 genuine calibration gap)`, and the `dl` estimator's independent
`−0.548` gives `(−1) × (100) × (1.37)`. The `100` is fully explained by §1.6's class analysis;
nothing is left over.

### 3.4 The falsified `.mod` comments

Three `.mod` claims rest on the mis-read output and are **false**:

| line | claim | status |
|---|---|---|
| `:1834` | `beta_m_ne = 1.00; // theory unit demand elasticity (imposed)` | value **correct**, framing wrong — it is *supported* (β̂ = 0.983 ± 0.051), not merely imposed |
| `:1835` | `gamma_m_ne = -0.40; // relative-price elasticity (calibrated; AU can't identify it)` | **FALSE.** AU identifies it at −0.55 (t = 3.3–4.1), stable across samples |
| `results_imports_dl.txt` | `"gamma WRONG-SIGNED (+) → AU cannot identify relative price"` | **FALSE** — the `+` is the appreciation convention |

The same convention omission has spread to the **export** block: `results_exports.txt` reports
`gamma_x_hat = +10.81` and `b3_x = −7.5603`, and `:1528` records
`b3_x = 0.10; // imposed to theory; AU OLS wrong-signed/insig`. Applying the flip and `÷100`,
`b3_x` reads **+0.0756** — *right*-signed and close to the imposed `0.10`; only "insignificant"
(t = −1.14) survives. **Out of scope for this audit — recorded as a new register item, not folded
into the fix.**

### 3.5 Additional model-vs-estimator mismatches in `iad_data`

`estimate_trade_imports*.m:83-85` builds `iad_data = Σ w_iad_ne_j·dln_j` — which differs from the
model's `iad` in four ways `[stated]`:

1. **No drift subtraction.** The model uses `(dln_j − g_j)`; the estimator uses raw `dln_j`. So the
   estimator's `ln_d_iad` carries a drift (≈ `Σ w_iad_ne_j·g_j ≈ 0.80 %/q`) that the model's
   `ln_d_iad_ne` does not. The `dl` estimator's explicit trend absorbs it; the one-step's
   intercept absorbs the level but not the trend.
2. **No mining-capex split.** Neither `− w_ib_m·dln_ib_m` nor `+ omega_m_imp·w_ib_m·dln_ib_m`. The
   offset differs from the model's `iad` by `w_ib_m·(w_iad_ne_ib − omega_m_imp)·dln_ib_m =
   0.02142·dln_ib_m` — and `dln_ib_m` swings by tens of percent through 2005-2013.
3. **Aggregate-for-non-energy substitution.** Total `dln_m` is regressed with non-energy weights
   (documented in the header; 95% share).
4. **NaN carry-forward** at `:97-101`: `ln_d_iad(t) = ln_d_iad(t-1)` on a missing `iad`, which is a
   silent level break rather than a propagated NaN.

None of these is the headline defect, but all four belong in the experiment's report so the
basis comparison is not confounded by them.

---

## 4. W2 — THE DECISIVE EXPERIMENT

**New file: `data/pac_blocks/iad_basis_experiment.m`** (implementers write it; the **main session**
runs it). This is a **measurement** script: almost everything is REPORT, asserts are confined to
data-integrity preconditions.

### 4.1 Hard I/O contract

* **MAY write, and only these:**
  `data/pac_blocks/results_iad_basis_experiment.txt`
  `data/pac_blocks/results_iad_basis_experiment.mat`
  `data/import_content_au.csv` (new, derived AU import-content vector — see §4.3)
* **MUST NOT write** `results_imports.{txt,mat}`, `results_imports_dl*.{txt,mat}`,
  `io_bridge_coefficients.csv`, `trade_price_data.mat`, or **any** file under `dynare/`.
* **MUST NEVER touch `dynare/estimation_data.mat`** — gitignored and unrecoverable.
* Enforce this in code, not by convention:

```matlab
FORBIDDEN = { 'estimation_data.mat', 'estimation_meta.mat', 'nairu_bar.mat', ...
              'results_imports.txt', 'results_imports.mat', 'results_imports_dl.txt', ...
              'results_imports_dl_precovid.txt', 'results_imports_dl_precovid.mat', ...
              'io_bridge_coefficients.csv', 'trade_price_data.mat' };
OUTPUTS   = { OUT_TXT, OUT_MAT, OUT_CSV };
for k = 1:numel(OUTPUTS)
    [~,nm,ex] = fileparts(OUTPUTS{k});
    assert(~any(strcmpi([nm ex], FORBIDDEN)), 'ABORT: output %s is on the protected list', OUTPUTS{k});
    assert(isempty(strfind(OUTPUTS{k}, [filesep 'dynare' filesep])), 'ABORT: refuses to write under dynare/');
end
```

Open the two `.mat` inputs **read-only** (`load`, never `save` to those paths).

### 4.2 Sample discipline

One sample for all bases. Build the full aligned panel first, form the union-of-NaN mask across
**every** series any basis uses (including all five `dln_j`, `dln_ib_m` if available, `ln_m`,
`s_gap_proxy`, and their lags), and apply that single mask everywhere. Report the span
(`first–last` quarter) and `N` once, and **assert** that `N` is identical across bases (§4.7 A5).
A basis that appears to fit better on a different sample proves nothing.

### 4.3 Deriving the AU import-content vector (§4.3 is a precondition for bases b/c/d)

Reuse `build_io_bridge.m`'s machinery **without touching it or its tracked CSV**. Copy its local
helpers (`fd_vector`, `fd_vector_multi`, `numcell`, `find_label_row`, `cell2str`,
`str2double_any`, `ismissing_cell`) into `iad_basis_experiment.m` as local functions, and rebuild
`x`, `v`, `V_hat`, `L = Table7/100`, `B = V_hat·L` from `data/io_tables_australia.xlsx` exactly as
`build_io_bridge.m:60-90` does.

Then add the **imports** analogue that `build_io_bridge.m` never built:

```
imp_row  = find_label_row(t2, 'P6');
imp(i)   = numcell(t2{imp_row, i+1});          % direct imports used by product i
imp_ratio(i) = imp(i)/x(i)   (guard x>0);      M_hat = diag(imp_ratio);
mu_j     = sum( M_hat * L * f_j ) / sum(f_j)   % direct+indirect import content per $ of FD column j
```

for `f_j` = the `COL_C`, `COL_I` (the 3-column GFCF block), `COL_G`, `COL_X`, and `COL_INV`
columns. Report `mu_c, mu_i (GFCF), mu_g, mu_x, mu_inv` and the residual tax/other content
`tax_j = 1 − va_j − mu_j`.

Then apply, **with the substitution flagged in the printout**:

| j | source | flag |
|---|---|---|
| c | `omega_pc = 0.2162` from the `.mod` **and** the freshly derived `mu_c`; report **both**, use `omega_pc` for the headline basis and `mu_c` for a sensitivity row | `MODEL` / `IO-DERIVED` |
| ib | `1 − omega_pib = 0.322` **and** derived `mu_i` | `MODEL(inferred)` / `IO-DERIVED` |
| ih | derived `mu_i` (GFCF, the same substitution `build_io_bridge.m:162,176` already makes for `w_nm_ih`/`m_ih`) | **`PROXY — GFCF total, not dwellings-specific`** |
| g | derived `mu_g` | `IO-DERIVED` |
| x | derived `mu_x` | `IO-DERIVED` |
| ib (mining) | `omega_m_imp = 0.174` | `MODEL` |

⚠ **`1 − omega_pib = 0.322` is a `[inferred]` import content, not a stated one.** `:1559` defines
`omega_pib` as the *domestic-VA weight in the business-inv ECM deflator target*, so its complement
is imports **plus** net taxes plus other-sector content, and it lives in a *price* frame while
`w_ib` is a chain-volume expenditure share. The derived `mu_i` is the like-for-like object;
report the two side by side and say which the headline uses. This is the same frame-splice that
sank the marginal-content design (register §5.44 Leg 2) and it must not be repeated silently.

### 4.4 The four bases

For each basis, the coefficient vector `κ_j` applied to `dln D_j`:

* **(a) STATUS QUO** — `κ = w_iad_ne` = `(0.193, 0.276, 0.161, 0.106, 0.337)`, `Σ = 1.073`. Run in
  **two variants** so the model-vs-estimator gap of §3.5 is measured, not confounded:
  * **a1 `estimator-faithful`** — exactly `estimate_trade_imports.m`'s `iad_data`: raw `dln_j`, no
    mining split. **This variant must reproduce `results_imports.txt` to ≤1e-4 on every
    coefficient** (report the max abs deviation; see §4.7 A8).
  * **a2 `model-faithful`** — `(dln_j − ĝ_j)` with `ĝ_j` the sample mean growth, plus the mining
    split `−w_ib_m·dln_ib_m + omega_m_imp·w_ib_m·dln_ib_m` if a `dln_ib_m` series is available;
    if it is not, say so and print `MINING SPLIT OMITTED — no dln_ib_m series` rather than
    silently dropping it.
* **(b) SHARE FORM, AU contents** — `κ_j = μ_j·w_j/w_m` with the §4.3 vector and
  `w = (0.55, 0.13, 0.06, 0.20, 0.25)`, `w_m = 0.23`. Report `Σ κ_j` — it will **not** be 1,
  because the `μ` (nominal I-O, basic prices) and `w` (chain-volume expenditure) frames differ.
  **Report the gap; do not hide it.**
* **(c) SHARE FORM, NORMALISED** — `κ_j = (μ_j w_j/w_m) / Σ_k(μ_k w_k/w_m)`, `Σ κ_j ≡ 1`. This is
  the accounting requirement (§1.1) and is frame-robust: it survives the splice because
  normalisation cancels any common scale between the two frames. **This is the promotion
  candidate.**
* **(d) D3-FIXED SPECIFICATION** — see §4.5. Run for **(a1)**, **(b)** and **(c)** so the
  spec-effect and the basis-effect are separately identified.

Additionally report a **(c′) seven-leg** variant that adds `dln_ig` (weight `w_gi = 0.04`) and, if
an inventories series is available, the inventories leg — normalised to 1 — to size the coverage
gap of §1.3 test 2. Report-only; not a promotion candidate this pass.

### 4.5 Specification (d): both sides in the same space

**Choose the levels Engle-Granger form, not "both HP-detrended".** Justification, on the record:

* The theory object is a **cointegration** between `ln_m` and `ln_d_iad` with an imposed unit
  elasticity plus a penetration trend. HP-detrending both sides throws away exactly the
  low-frequency variation that identifies `β` and `γ`, leaving an EC speed estimated on filter
  artefacts (this project has been bitten by Henderson-Trend-induced spurious AR(1) before —
  `prepare_trade_price_data.m:129-136`).
* It is the form the **production** parameters already come from, so `b0_m_ne = 0.0480` /
  `b1_m_ne = 0.0804` are reproducible as a control.
* It nests the identification question: with `β` **free** it answers "can AU identify the demand
  elasticity?" directly, which the HP form structurally cannot (§3.2).

Three steps per basis:

* **Step 1 (β imposed = 1)** — `penratio = (ln_m − ln_d_iad)·100 = c + δ·t + γ_p·s_gap_proxy + z`.
  Report `δ` (%/q and %/yr), `γ_p`, `t`, `R²`, `N`.
* **Step 1b (β FREE — the identification test)** —
  `ln_m·100 = c + β·(ln_d_iad·100) + δ·t + γ_p·s_gap_proxy + z`. Report `β̂`, `se`, **`t(H0: β=1)`**
  and `t(H0: β=0)`. This is the clean answer to "was `beta_m_ne = 1.00` imposed against the data or
  supported by it?"
* **Step 2 (ECM)** — `(dln_m − iad_data) = c + a·z(-1) + b·dln_m(-1)`; report `b0 = −a`, `t`, `b1`,
  `t`, `R²`, `N`.

And the **one-step D3-broken control**, for basis (a1) only, to reproduce `results_imports.txt`
and print the two corrected recoveries alongside the as-coded ones.

### 4.6 What every basis must print

Per basis, one block:

```
BASIS <id> : <name>                                   [sample YYYYQq-YYYYQq, N=<n>]
  kappa vector           c=<>  ib=<>  ih=<>  g=<>  x=<>        Sum=<>
  content provenance     c=<flag> ib=<flag> ih=<flag> g=<flag> x=<flag>
  IMPLIED COEF inside w_m*dln_m (pp of GDP per 1% of component):
                         c=<>  ib=<>  ih=<>  g=<>  x=<>
    -- consumption headline: <>            (status quo 0.042481; content-consistent 0.118910)
    -- compare to w_j:      c=0.55 ib=0.13 ih=0.06 g=0.20 x=0.25
  CONSISTENCY   Sum_j w_j*mu_j = <>   vs w_m = 0.23   (gap <> %)
  STEP 1  (beta imposed 1)  delta=<> %/q   gamma_p=<> (t=<>)   R2=<>
      gamma  DIMENSIONLESS  = gamma_p/100        = <>
      gamma  MODEL CONVENTION (sign-flipped)     = <>       [compiled gamma_m_ne = -0.40]
  STEP 1b (beta FREE)       beta_hat=<> (se <>)  t(H0 beta=1)=<>  t(H0 beta=0)=<>
                            gamma_p=<> (t=<>)  delta=<>  R2=<>
  STEP 2  (ECM)             b0=<> (t=<>)  b1=<> (t=<>)  R2=<>   [compiled b0_m_ne=0.0480 b1_m_ne=0.0804]
  RESIDUALS   sd(resid) = <> %/q  = <> FRACTION   [compiled eps_m_ne stderr = 0.01]
              DW=<>  LjungBox(4) p=<>  JarqueBera p=<>  ADF(z) stat=<> (5% cv -3.43)
              max|resid| = <> at <YYYYQq>
```

Then two cross-basis tables: (i) implied consumption coefficient, `γ` (model convention),
`β̂`, `b0`, `R²`, `sd(resid)` — one row per basis; (ii) the same for specification (d) only.

Three standalone diagnostics, printed once:

* **HP-absorption proof (§3.2).** Regress `HP1600(ln_m)·100` on `[1, t, ln_d_iad·100]`. **Predict:
  coefficient on `ln_d_iad` ≈ 1 and `R²` > 0.99.** Print both plus the coefficient's `se`. If the
  coefficient is ≈1, `a2 ≈ b0(β−1)` is established empirically and §3.3's re-reading of β̂ is
  confirmed rather than asserted.
* **Sign-convention proof.** Print `corr(s_gap_proxy, dln_pcom)` and
  `corr(s_gap_proxy, penratio)`, with the expected signs stated inline (commodity currency ⇒
  positive; appreciation raises import penetration ⇒ positive). Print in the report, verbatim:
  `NOTE: s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION; all model-convention
  gammas below carry the sign flip.`
* **Model-vs-estimator `iad` gap.** `max|iad_a1 − iad_a2|`, its date, and
  `corr(iad_a1, iad_a2)`.

### 4.7 Assert-vs-report discipline

**ASSERT — data-integrity preconditions only. Eight, and no more.** Every assert message must
name the file and the tolerance.

| # | assert | why it is an integrity precondition, not a result |
|---|---|---|
| A1 | all five inputs exist and load (`trade_price_data.mat`, `dynare/estimation_data.mat`, `dynare/estimation_meta.mat`, `io_tables_australia.xlsx`, `get_series('A2304098T')` returns non-empty) | a missing input silently yields an empty sample |
| A2 | the re-derived VA machinery reproduces the **committed** `io_bridge_coefficients.csv` — `w_nm_c`, `m_c`, `m_ib`, `n_c`, `w_qn_m` all to `<1e-6` | proves the copied I-O reader is faithful **before** any new number derived from it is trusted |
| A3 | per FD column, `va_j + mu_j + tax_j = 1` to `<1e-6` | closure of the I-O content decomposition; a violation means the `P6`/`V1` rows were misread |
| A4 | `max abs(s_gap_proxy) < 0.5` and `std(s_gap_proxy) < 0.2` | **units precondition**: confirms `s_gap_proxy` is FRACTION-class (log points), not percent. If this fires, every `γ` in the report is `100×` wrong and the run must abort, not warn |
| A5 | `N` identical across all bases and all specifications | a basis comparison on different samples is not a comparison |
| A6 | output-path guard of §4.1 (protected-name list + no `dynare/` prefix) | prevents the unrecoverable-file accident |
| A7 | basis (c) satisfies `abs(Σκ − 1) < 1e-12` | the normalisation actually normalised |
| A8 | basis (a1) reproduces `results_imports.txt` — all five coefficients to `<1e-4` | proves the harness is the same estimator, so any difference downstream is the basis and not a re-implementation |

**REPORT — everything else.** In particular: fit, elasticities, `t`-stats, residual diagnostics,
the content-consistency gap `Σ w_j μ_j` vs `w_m`, `Σκ` for basis (b), and the ADF verdict. None of
these may `error()`. A measurement script that asserts on a *result* cannot report a surprising
result — which is the only kind worth running for.

**Never assert** that basis (c) beats basis (a). That is the question.

---

## 5. W3 — what a fix costs and what it delivers

### 5.1 The change set

Three separable tiers. **Every `.mod` block below is MAIN-SESSION-ONLY.** Each `old` block was
verified to appear **exactly once** in `dynare/au_pac.mod` by exact-substring count
(`python3`, `str.count`); the counts are printed inline.

---

**TIER 0 — comment corrections. Zero model risk, no re-solve, do these regardless of the verdict
on Tiers 1-2.** These are falsified claims about the model, of the class Check E/Check G exist to
catch.

*Block T0-a — the falsified declaration.* **exact-substring count in `au_pac.mod` = 1** ✓

OLD (verbatim, note the em-dash in the comment):
```
// Non-energy import IAD weights (import-CONTENT coefficients, NOT shares — need not sum to 1).
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```
NEW (Tier-0-only form — values UNCHANGED, description corrected to the truth):
```
// Non-energy import IAD weights. THESE ARE THE COEFFICIENTS ON COMPONENT GROWTH in `iad` (:3316),
// where the correct object is the SHARE s_j = mu_j*w_j/w_m (mu_j = import content), which sums to 1
// by construction. The previous comment here ("import-CONTENT coefficients, NOT shares — need not
// sum to 1") was FALSE on both nouns: read as contents these values imply a 21% overshoot of w_m
// (Sum_j w_j*(w_iad_ne_j+w_iad_e_j) = 0.27826 vs w_m = 0.23); read as shares they imply an AU import
// content of 58.7% for dwelling investment and 7.7% for consumption, against the model's own
// ABS-measured omega_pc = 0.2162. AUDIT 2026-08-03, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md.
// The VALUES BELOW ARE UNCHANGED pending the basis experiment (data/pac_blocks/iad_basis_experiment.m);
// the implemented consumption coefficient inside w_m*dln_m is 0.042481 vs a content-consistent 0.118910.
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```

*Block T0-b — the mining "import-heavy" claim.* **count = 1** ✓

OLD (verbatim; leading tabs are real):
```
	// Non-energy IAD (import-weighted absorption of demand). Mining capex is import-heavy: strip it from the generic
	// dln_ib term and route the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m.
```
NEW:
```
	// Non-energy IAD (import-weighted absorption of demand). Mining capex is routed on its OWN import content
	// (omega_m_imp) rather than the generic dln_ib coefficient: strip it from the generic dln_ib term and route
	// the sole mining channel via omega_m_imp*w_ib_m*dln_ib_m. NB the previous wording here ("Mining capex is
	// import-heavy") is FALSE on the compiled parameters: omega_m_imp = 0.174 < w_iad_ne_ib = 0.276, so holding
	// total dln_ib fixed a shift toward mining LOWERS iad by w_ib_m*(0.174-0.276) = -0.02142 per 1%. (A rise in
	// dln_ib_m with non-mining unchanged still raises iad by +omega_m_imp*w_ib_m = +0.0365 -- the netting is
	// correct; the falsified claim is the RELATIVE content.) AUDIT 2026-08-03, research/model_build/accounting_identities/w_iad_audit_2026-08-03/.
```

*Block T0-c — the "AU can't identify it" claim.* **count = 1** ✓ **Value unchanged in Tier 0.**

OLD (verbatim, one line):
```
gamma_m_ne = -0.40;     // relative-price elasticity (calibrated; AU can't identify it)
```
NEW:
```
gamma_m_ne = -0.40;     // relative-price elasticity. CALIBRATED-DISCLOSED, and the standing rationale is
                        // WITHDRAWN: "AU can't identify it" rested on two REPORTING errors in the trade
                        // estimators (audit 2026-08-03) -- (i) no ÷100 (percent-class LHS on a FRACTION-class
                        // s_gap_proxy) and (ii) no sign flip (s_gap_proxy up = APPRECIATION; model s_gap up =
                        // DEPRECIATION, the convention written down at estimate_rer_commodity.m:9-12 and never
                        // applied here). Corrected, AU identifies it at -0.55: dl Step-1 -0.548 (t=3.26) full
                        // sample, -0.541 (t=3.87) pre-COVID, -0.556 (t=4.11) pre-COVID+boom; the one-step
                        // estimator gives -0.737 (t=3.61). Value KEPT at -0.40 pending the basis experiment
                        // (a re-pin of gamma_m_ne is an estimation change -> full §3 battery); see
                        // research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md §3.3.
```

---

**TIER 1 — the D1/D2 fix (the promotion candidate).** Replace the content vector with the basis-(c)
normalised share vector.

Two designs; **recommend Option 1**:

* **Option 1 — values-only, one new parameter.** Keep the names `w_iad_ne_*`, set them to basis-(c)
  shares, and add `s_iad_ne_ibm = μ_ib_m·w_ib/w_m` for the mining leg. Minimal diff, minimal
  BK-risk surface. `omega_m_imp` **keeps its value** — it is load-bearing at `:1727`
  (`phi_mcapex_dom = (1 − omega_m_imp)·m_ib = 0.553980`) where it is used correctly *as a content*.
* **Option 2 — explicit-content form.** Declare `omega_m_{c,ib,ih,g,x}` and write `iad` with visible
  `(w_j/w_m)` factors, e.g. `omega_m_c*(w_c/w_m)*(dln_c − g_c) + …`. Doctrine-purer (the bridge is
  visible at the use site, so the error class cannot recur) but 5 new parameters and a larger
  equation diff. Present to the human; do not choose unilaterally.

The Option-1 `.mod` blocks are **T0-a with values replaced** (same OLD block, count = 1) plus this
equation edit — **count = 1** ✓:

OLD (verbatim):
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + omega_m_imp * w_ib_m * dln_ib_m;
```
NEW:
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + s_iad_ne_ibm * w_ib_m * dln_ib_m;
```

**Numeric values are `{{TO-FILL from basis (c)}}` and are deliberately not specified here.** `μ_ih`,
`μ_g`, `μ_x` do not exist in the repo; they are produced by §4.3. Writing guessed numbers into a
MAIN-SESSION-ONLY block would be exactly the failure mode this project calls staleness. The energy
twin `w_iad_e_*` must be re-based on the same basis in the same pass (it is the same defect at 5%
scale) — or, if the I-O table cannot separate energy imports, explicitly left alone **with that
stated in the comment**, not silently.

**Mechanical guard (required — "either delete it or make it self-asserting").** Add a sub-check to
`dynare/aux/check_weight_closure.py` (Check H): `abs(Σ_j w_iad_ne_j + <mining recombination> − 1) <
1e-9`, plus a stored back-out assert that `w_iad_ne_j·w_m/w_j` reproduces the recorded content
vector in `data/import_content_au.csv` to 1e-6. Without this the vector rots back into a content
vector the next time someone "updates the I-O numbers". Bumps Check H's sentinel count.

---

**TIER 2 — `gamma_m_ne` promotion `−0.40 → −0.55`.** Supported (t = 3.3–4.1, stable across two
samples and three specs) and the project rule *"never impose a stylised fact against a significant
estimate"* points at it. **Recommend: SEPARATE and SEQUENCED AFTER Tier 1, not bundled.** It is a
37% strengthening of the FX→import-volume channel, which feeds `tb_gap → nfa_gdp → −alpha_s_nfa` —
a live FX stabiliser loop (`:3231`, `:3198`) — and the FX block already carries a documented
underdamping history (`alpha_s_pi` re-calibrated `0.05 → 0.01` for exactly this reason, `:1374`).
Bundling would make an eigenvalue failure un-attributable.

---

**TIER 3 — estimator and paper hygiene (not the monolith; a designer may direct these edits).**

1. `data/pac_blocks/estimate_trade_imports.m` — the recovery block at `:135-146`. Either add the
   `÷100` and the sign flip and correct `beta_m_hat` to `1 + b(3)/b0_m_hat` **with the HP-absorption
   derivation in the header**, or — better, per the staleness doctrine — mark it **SUPERSEDED** at
   the top, make it self-asserting (abort unless run with an explicit `--legacy` flag), and move
   the live measurement to `iad_basis_experiment.m`. Recommend the latter.
2. `data/pac_blocks/estimate_trade_imports_dl.m` — same two corrections in its Step-1 print, and
   retract the `"gamma WRONG-SIGNED (+) → AU cannot identify relative price"` annotation.
3. `data/make_rdp_decompositions.m:506` — the third uncontrolled copy of the weight vector.
   Replace the five hardcoded literals with a read from `dynare/aux/model_object.json` (or from
   the pin/artefact chain), so the RDP figure cannot decouple from the model. Note it also loads
   `results_imports.mat` at `:492` — the D3-broken coefficients — so the paper's import
   decomposition must be regenerated after Tier 3, and **Check F will fire**.
4. `data/check_estimation_vintage.m:64` — the job points at a script that writes no file and cites
   a generator (`run_imports_dl_withfile.m`) that does not exist. Either restore a writing wrapper
   or re-point the job.
5. **New register item (out of scope here):** the same sign/units omission in
   `estimate_trade_exports.m` falsifies `:1528`'s `b3_x` "wrong-signed" claim (corrected reading
   **+0.0756** vs imposed `0.10`) and `gamma_x`'s "AU can't identify it". Open it; do not fix it in
   this pass.

### 5.2 Re-estimation, battery, repin

Tier 1 changes a structural coefficient vector ⇒ **estimation change** ⇒ the full register §3
battery, serially, never concurrently (shared `dynare/au_pac/`):

1. `check_bk_var` (REGIME=0), `check_bk` (HYBRID), `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE) —
   **all three**.
2. `bash dynare/aux/check_tier3_sync.sh` — needs a clean tree; git-mutates and restores.
3. `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m`.
4. `check_gn_residuals` (from repo root).
5. `repin_irf` — **with the vintage env var set** (it silently back-dates otherwise) — then
   `derive_nominal_pins` / `derive_supply_pins`.
6. `irf_uncertainty_bands` (C18 fan).
7. `python3 dynare/aux/check_structural_claims.py` (Check E),
   `check_prose_staleness.py --all`, `find_dead_names.py`, `check_weight_closure.py` (Check H, with
   the new sub-check).
8. `export_model_object` — **compile before export** (it stamps the current sha over last-compile
   values).

### 5.3 The binding risk: HYBRID stability slack

`dynare/gates/check_bk.m:92-108` `[stated]`: the committed HYBRID `max|eig| = 1.087599179` sits
`+0.000642657` above the analytic `1/beta_uip = 1.086956522`, consuming **59.1%** of the total
`0.001086956` headroom. Remaining headroom `0.000444299` = **0.0409% of the eigenvalue's own
level**; after the two 2026-08-02 widenings the band-based slack is **0.000430 = 0.0396%**. The
file carries a standing prohibition: *"TWO adjudicated displacements in one day means the
ROOT-DISPLACEMENT MECHANISM … deserves its own scoped analysis before any third widening — register
§1.-4"*, and *"A further +0.04%-of-level displacement still FAILS this gate."*

**The Tier-1 change is precisely the class that has twice displaced this root** — a demand-side
reader change (the 5-reader level re-point, +0.049%; the ECB-BASE growth-form `ib` accelerator,
+0.042%). Its direction cannot be signed a priori. Therefore:

> **The register §1.-4 root-displacement analysis is a HARD PRECONDITION for Tier 1, not a
> follow-up.** If HYBRID fails and the mechanism is not understood, `check_bk.m:100` prohibits
> widening and the fix does not land. This is the same wall that stopped §5.44.

Tier 0 and the measurement experiment carry **zero** stability risk and should proceed regardless.

### 5.4 What the fix would deliver — and a correction to the framing

The brief frames the payoff as "`eps_m_ne` is 16.9% of `var(sd_gap)`". **That is not what a
composition fix moves, and the memo should not promise it.**

* `eps_m_ne` enters `dln_m_ne` at `:3350` with a **unit** coefficient and
  `stderr 0.01` (`:4613`) — a round, **calibrated** number, not the estimated residual std. The
  `dl` Step-2 has `R² = 0.043` on a `dln_m` whose own std is several %/q, so the honest residual is
  plausibly ~2× the declared `0.01`. Changing the basis does not change the shock's assumed size,
  so **`eps_m_ne`'s absolute contribution to `var(sd_gap)` barely moves** unless the stderr is
  re-derived from the new residual. Re-deriving it is the second deliverable, and it is what would
  actually move the 16.9% — in an unknown direction. The experiment must therefore report
  `sd(resid)` in FRACTION class per basis against the compiled `0.01` (§4.6).
* The **real** target is `sd_gap`'s **G1 group** — "uncovered demand content", `β = 53.2%`,
  shut-off `1.9223`, within which `G1c = 0.2782` and `G1x = 0.3185` dominate
  (`SD_GAP_MEMO.md` §4) `[stated]`. Raising the consumption import leakage from `0.042481` to
  `0.118910` per 1% of `dln_c` directly shrinks `yhat_E`'s consumption response toward `yhat_au`;
  `w_c·d̃ln_c` is `sd_gap`'s largest single leg (L1, `β = 0.7515`) and `−w_m·d̃ln_m` (L7,
  `β = 0.1255`) is the only leg that nets against it. **Predicted sign: `std(sd_gap)` falls.**
  Magnitude: unknown, and I decline to invent one — but note the `ib`/`ih` legs move the *other*
  way (`ib` 1.44× → 1.00×, `ih` likewise falls), so the net is a genuine measurement, not a
  guaranteed win.
* **The IRF cost is first-order and must be stated up front.** A monetary contraction is ~90% a
  consumption shock; more than doubling the consumption import leakage means more of the demand
  fall leaks abroad, so `−w_m·dln_m` cushions GDP more and **the `eps_i` trough gets shallower**.
  Order of magnitude: a 1% permanent fall in `C` moves the LR import target by `−0.185%` today
  vs `−0.517%` corrected, i.e. the GDP offset goes `+0.0425pp → +0.1189pp`; at a `C` response of
  ~0.6% that is roughly `+0.05pp` on a pinned trough of **`−0.377% @Q8`** (`CURRENT_IRF_PINS.txt`,
  2026-08-03 vintage) — **~10-13% shallower** `[inferred, order-of-magnitude only]`. Partly offset
  by the smaller `ib`/`ih` leakages. Every RDP monetary figure and every pin reprices.

### 5.5 What would make the fix NOT worth doing — stated in advance

Any **one** of these, and the answer is "Tier 0 only, park Tiers 1-2":

1. **HYBRID fails and §1.-4 is not done.** Hard blocker. `check_bk.m:100` prohibits a third
   widening; this is not negotiable by argument.
2. **Basis (c) does not fit better than basis (a1) on the same sample** — no improvement in
   Step-2 `R²`, no reduction in `sd(resid)`, no move of Step-1b's `β̂` toward 1. Then the change is
   a theory-driven recalibration with no empirical support, bought at the price of a full repin,
   an RDP refresh, and an eigenvalue gamble. Defer.
3. **`sd(resid)` under basis (c) is not materially below basis (a1)'s.** Then the "shrinks the
   import block's unexplained variance" claim collapses and only the accounting argument survives.
   Accounting hygiene alone does not buy a repin at 0.04% of stability slack.
4. **`Σ_j w_j μ_j` deviates from `w_m` by more than ~20% even with I-O-derived AU contents.** Then
   the frame splice (nominal basic-price I-O vs chain-volume expenditure shares) is doing most of
   the work, basis (c)'s normalisation is carrying the result rather than the data, and the
   "ABS-sourced" claim is weak. Decompose the frames first (register §1.-6 bullet 2, the `s_c`
   decomposition) — which is *already* an open precondition.
5. **The `eps_i` `yhat_au` trough moves by more than ~15% of level.** Then this is not an
   accounting-hygiene fix, it is a transmission re-specification, and it must be sequenced with the
   other pending estimation changes (the parked `share_iv_nom` equations, the owed RDP refresh)
   rather than landed alone. One repin, not three.
6. **`μ_ih` cannot be separated from total GFCF.** If dwellings must ride the GFCF proxy, the `ih`
   share is the least-defensible element of the new vector — and `ih` is currently the *second*
   worst offender (implied content 58.7%). Landing a fix whose weakest number is the one that most
   needed fixing is not an improvement worth a repin. Report the proxy flag prominently.

---

## 6. W4 — verification protocol for the main session

**Serial. Never concurrent** — the gate scripts share `dynare/au_pac/` and concurrency produces
bogus FAILs.

### Phase 0 — measurement only (no model change; safe to run now)

```
matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/iad_basis_experiment.m')"
```

**Expected artifacts:** `data/pac_blocks/results_iad_basis_experiment.{txt,mat}`,
`data/import_content_au.csv`. **Expected NOT to change:** `results_imports.{txt,mat}`,
`results_imports_dl*`, `io_bridge_coefficients.csv`, `trade_price_data.mat`, everything under
`dynare/`. Verify with `git status --porcelain` before and after — **only the three new paths may
appear**.

**Adjudication (Phase 0):**

| check | pass | fail ⇒ |
|---|---|---|
| A1–A8 all pass | yes | STOP; the harness is wrong, not the model |
| A8 reproduces `results_imports.txt` to <1e-4 | yes | STOP; re-implementation drift, all comparisons void |
| HP-absorption coefficient ≈ 1, `R²` > 0.99 | yes | §3.2's derivation is not empirically confirmed — downgrade the β̂ = 0.983 reading to `[inferred]` and say so |
| Step-1b `t(H0: β=1)` \| < 2 | yes | `beta_m_ne = 1.00` is *not* data-supported; that is a separate finding and must be recorded, not buried |
| `γ` model-convention lands in `[−0.8, −0.4]` with `t > 2` on ≥3 of 4 specifications | yes | the §3.3 sign/units correction is not robust; withdraw Tier 2 and soften T0-c |

**Rollback trigger (Phase 0):** any write outside the three permitted paths ⇒ `git checkout --` the
offending file immediately and treat the run as void. `dynare/estimation_data.mat` is
**unrecoverable** — if it is touched, stop everything.

### Phase 1 — Tier 0 comment corrections

Apply T0-a / T0-b / T0-c (values unchanged). Then:

```
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all
matlab -sd dynare -batch "check_bk_var"
```

**Adjudication:** the model must be **bit-identical**. `check_bk_var_report.txt` must reproduce the
committed `max|eig|` to every printed digit. **Rollback trigger:** any change in any eigenvalue ⇒
a comment edit touched code; revert and re-diff.

### Phase 2 — root-displacement analysis (register §1.-4) — GATE

Do this **before** Tier 1. It is not part of this audit's scope; it is a precondition. Until it
exists, Tier 1 must not be applied.

### Phase 3 — Tier 1, if and only if Phase 0 clears §5.5 and Phase 2 is done

Apply the T0-a-with-values block, the `iad` equation edit, the `s_iad_ne_ibm` declaration, and the
Check H sub-check. Then, **in this order**:

```
matlab -sd dynare -batch "check_bk_var"
matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"
python3 dynare/aux/check_weight_closure.py
python3 dynare/aux/check_structural_claims.py
matlab -batch "addpath('dynare/paper'); export_model_object"      # AFTER a compile
matlab -sd dynare -batch "check_gn_residuals"                      # from repo root per its own requirement
matlab -batch "run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"
# clean tree required:
bash dynare/aux/check_tier3_sync.sh
# repin — SET THE VINTAGE ENV VAR:
matlab -sd dynare -batch "repin_irf"
matlab -sd dynare -batch "derive_nominal_pins"
matlab -sd dynare -batch "derive_supply_pins"
matlab -sd dynare -batch "irf_uncertainty_bands"
```

**Adjudication (Phase 3):**

| criterion | pass |
|---|---|
| REGIME=0 BK | PASS; unit-root count unchanged vs baseline |
| HYBRID BK | PASS **without widening the band**. Report `max\|eig\|` to 9 dp and the displacement in % of level |
| full-MCE BK | PASS |
| Check H | all sub-checks, including the two new ones |
| Check E | no new findings |
| `check_gn_residuals` | GN identity holds |
| Tier-3 sync | 10/10 |
| `derive_nominal_pins` / `derive_supply_pins` | no `error()` (they re-derive independently and abort on divergence) |
| `eps_i` `yhat_au` trough | records the new value; compare to `−0.377% @Q8`; if `\|Δ\|/0.377 > 0.15`, invoke §5.5 trigger 5 |

**Rollback triggers (Phase 3):**

* HYBRID `max|eig|` displacement > +0.04% of level ⇒ **revert Tier 1 immediately**; do not widen
  the band (`check_bk.m:100`).
* Unit-root count changes in any regime ⇒ revert; a share-vector change must not alter the
  cointegration count.
* `derive_*_pins` `error()`s ⇒ revert; the pin chain has decoupled.
* Check H fails ⇒ the new share vector does not sum to 1; the fix is arithmetically wrong.
* Tier-3 < 10/10 ⇒ revert and diagnose before anything else.

### Phase 4 — paper

Check F will fire (28/37 comparable blocks were already calibration-DRIFTED before this change).
Regenerate `make_rdp_decompositions` **after** Tier-3 item 3 of §5.1 (so it stops reading the
D3-broken `results_imports.mat`), then rebuild with `documentation/rdp/build.sh` and **check the
exit status** — the paper can silently fail to build and grepping for "undefined" does not detect
it.

### Phase 5 — record

Update `research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_MEMO.md` (every `{{TO-FILL}}`), append
`register_entry_draft.md` into `research/open project issues.md` §1.-6 / §5, and **leave the tree
dirty**. The human commits.

---

## 7. Provenance of every number quoted here

| number | source |
|---|---|
| all parameter values | `python3 dynare/aux/model_facts.py <name>` at model-sha1 `83f4a59f…` `[stated]` |
| `0.042481`, `0.118910`, `0.5170`, `0.1820`, `0.0772`, `0.4645`, `0.5865`, `0.27826`, `−0.02142`, `+0.0365` | arithmetic on those values, reproduced in this pass `[stated, computed]` |
| `β̂ = 0.9828 ± 0.0508`, `t(β=1) = −0.34`, `t(β=0) = 19.35` | recomputed from `results_imports.txt` `[stated, computed]` |
| `γ = −0.737 / −0.548 / −0.541 / −0.556` | `results_imports.txt`, `results_imports_dl.txt`, `results_imports_dl_precovid.txt` with the `÷100` + sign flip applied `[stated, computed]` |
| `b3_x` corrected `+0.0756` | `results_exports.txt` `b(7) = −7.5603`, same two corrections `[stated, computed]` |
| `std(sd_gap) = 2.0692`, `eps_m_ne 16.9%`, G1 `β = 53.2%`, L1 `β = 0.7515`, L7 `β = 0.1255` | `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` §3-§4 `[stated]` |
| HYBRID slack `0.0409% / 0.0396%`, the standing prohibition | `dynare/gates/check_bk.m:92-108` `[stated]` |
| `eps_i yhat_au −0.377% @Q8` | `dynare/pins/CURRENT_IRF_PINS.txt` (2026-08-03 vintage) `[stated]` |
| `~10-13% shallower trough` | order-of-magnitude arithmetic, **`[inferred]`** — not a prediction to be quoted |
| wp1044 Eq-107's content | **`[assumed-absent]`** — the document is not in `references/` |
| `μ_ih`, `μ_g`, `μ_x` for Australia | **do not exist in the repo**; produced by §4.3 |
