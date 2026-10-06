<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# ADVERSARIAL REVIEW — lens: DIMENSIONS AND ACCOUNTING

**Target:** `research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md` (designer verdicts D1=BUG, D2=BUG, D3=BUG).
**Brief:** refute them. Work every derivation independently.
**Constraints honoured:** no MATLAB/Dynare run; no edit to `dynare/au_pac.mod`; no git write; all
parameter values via `python3 dynare/aux/model_facts.py`. Python replication scripts live in the
session scratchpad (`rep2.py`–`rep5.py`), not in the repo.

**VERDICT: REVISE.**
D1 survived every attack I could mount, including one rescue the designer never tested. D2 survived
and I found a stronger AU-specific falsification than the one the designer used. **D3's *verdict*
("the estimator is mis-specified") survives, but the designer's *re-diagnosis* is refuted on the
designer's own pre-registered test, and both numbers derived from it — `β̂ = 0.9828 ± 0.0508` and
`γ = −0.55` — do not survive.** Tier 2 must be withdrawn and T0-c rewritten. Two Tier-1 design
defects and one guaranteed-to-abort assert are also blocking.

---

## 0. Summary table

| item | designer | this review | status |
|---|---|---|---|
| D1 content-vs-share | BUG | **BUG — CONFIRMED**, and understated (energy twin is 17×, not "5% scale") | survives |
| D2 foreign provenance | BUG | **BUG — CONFIRMED**, with a better AU-specific falsification (the export leg) | survives |
| D3 estimator mis-specification | BUG | **BUG — CONFIRMED**, but for a different and larger reason | survives |
| D3 re-reading `a2 ≈ b0(β−1)` ⇒ `β̂ = 0.983 ± 0.051` | headline claim | **REFUTED** — designer's own HP-absorption test returns **1.6442**, not ≈1 | **blocking** |
| D3 "`beta_m_ne = 1.00` is *supported*, not imposed" | headline claim | **REFUTED** — β is *unidentified* here (`corr(ln_d_iad, t) = 0.933`); free-β gives 1.83/3.16 depending on the trend | **blocking** |
| D3 ÷100 + sign flip on γ | claim | **CONFIRMED** independently (3 ways) | survives |
| D3 "AU identifies γ at −0.55, stable ±3%" ⇒ **Tier 2** | promotion candidate | **REFUTED** — γ ranges −0.19 (t=0.91) to −1.68 across specs; the spec the data prefer gives **−0.409**, i.e. the compiled −0.40 | **blocking** |
| §3.5 item 1 "estimator uses raw `dln_j`" | stated fact | **FALSE for 2 of 5 legs** — `dln_c`/`dln_ib` are DEMEANED. This is the real root defect | **blocking** |
| Tier-1 Check H sub-check `\|Σ w_iad_ne − 1\| < 1e-9` | required guard | **asserts a false identity** (five legs do not exhaust final demand) | **blocking** |
| §4.3 mapping `ib → 1 − omega_pib` | experiment design | **double-counts mining** — the generic leg needs μ_ib_nm = 0.3613, not 0.322 | **blocking** |
| assert A8 (`reproduce results_imports.txt to <1e-4`) | hard assert | **will abort the run** — the artefact is a stale data vintage (N=126 vs 130 today) | **blocking** |
| §1.6 D4 (missing ×100 on the RER leg) | chased, refuted | **agree — refuted**, and I add a fourth corroboration | survives |

---

## 1. Independent derivation of the import-demand index

Let real imports be exhaustively attributable to final-demand columns, `M = Σ_j μ_j D_j`, with `μ_j`
the total (direct + indirect) import requirement per unit of column *j*. Then

```
dM = Σ_j μ_j dD_j        ⇒        dln M = Σ_j (μ_j D_j / M) dln D_j = Σ_j s_j dln D_j
s_j ≡ μ_j D_j / M = μ_j w_j / w_m ,        Σ_j s_j = (Σ_j μ_j D_j)/M = 1 exactly.
```

The coefficient on a **growth rate** is a **share**; the coefficient on a **level** is a **content**.
`Σ_j μ_j` has no accounting referent. `au_pac.mod:3316` places `w_iad_ne_j` where `s_j` belongs while
`:1821` declares it to be `μ_j` ("import-CONTENT coefficients, NOT shares — need not sum to 1").
Declaration and use site describe different mathematical objects. **This is the defect and it is
independent of where the numbers came from.** [stated — `au_pac.mod:1821`, `:3316`]

### 1.1 The two use sites — do they want the same weights?

The brief asks specifically whether one usage can be right while the other is wrong. Answer: **both
want shares, but they are not equally constrained, and the asymmetry matters for the fix.**

* **Site A — growth.** `:3350` `dln_m_ne = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne`.
  `iad` enters with a **literal unit coefficient** alongside `dln_m_ne`, so `iad` is in
  non-energy-import log-growth units. **Scale-sensitive and composition-sensitive.**
* **Site B — level.** `:3328` `ln_d_iad_ne = ln_d_iad_ne(-1) + iad`; `:3342`
  `ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + …`; `:3346` `m_ne_gap = ln_m_ne_eq − ln_m_ne_level`, and
  `ln_m_ne_level` accumulates `dln_m_ne` (`:3325`). So `ln_d_iad_ne` must be a de-drifted import
  log-**level**. Writing `κ = c·s` and `β = 1/c` leaves site B numerically unchanged: **site B is
  invariant to a uniform rescale of the weight vector, absorbed by `beta_m_ne`.** It is sensitive
  only to **composition**.

Consequence, which the designer states in one clause and which I confirm and sharpen: the current
vector's **uniform** error (`Σκ = 1.073` instead of 1) is a real defect **only at site A**; its
**compositional** error is a defect at both. A fix that normalises the vector to sum to 1 while
holding `beta_m_ne = 1` therefore changes site B *only* through composition, and site A through
both. Anyone reasoning about the eigenvalue risk should know that the two channels differ.

### 1.2 Drift consistency — the model side is CLEAN

Checked because the brief asks and because a drift leak into an accumulator is a unit-root hazard.

* All five `iad` legs are de-drifted deviations: `(dln_c − g_c)` etc., and `g_c = g_ib = g_ih = g_g =
  g_x = g_m = g_y = 0.75` [stated — `model_facts`, `au_pac.mod:1187-1194`].
* The mining leg's `dln_ib_m` is **SS = 0 by construction**: `:2562`
  `ln_ib_m_cyc = ln_ib_m_cyc(-1) + dln_ib_m;  // de-drifted (SS=0) companion`, with the trending twin
  carrying the drift explicitly at `:2560` (`+ g_y`). [stated]
* Therefore `iad` has SS = 0, `ln_d_iad_ne` has no drift, and it is comparable term-by-term with
  `ln_m_ne_level` (which accumulates the SS-0 `dln_m_ne`, the drift being restored separately at
  `:3309` via `+ g_m`). **The `.mod`'s `iad` is drift-consistent. There is no drift defect in the
  model object.** [stated]

The drift defect is entirely in the *estimated* object — and it is worse than §3.5 says. See §4.

One consequence worth recording: because all `g_j` are equal and all legs de-drifted, the model has
**no import-penetration trend at all** on its BGP, while the estimator fits one (`δ`). Promoting any
coefficient estimated *conditional on δ* into a model with no `δ` is itself a basis splice. Not a
defect — a disclosure the memo should carry.

### 1.3 Arithmetic — every designer figure reproduced independently

All values from `model_facts` at model-sha1 `83f4a59f…`; arithmetic mine. [stated, computed]

| leg | κ_tot = `w_m_ne·w_iad_ne + w_m_e·w_iad_e` | coef inside `w_m·dln_m` | implied μ under the SHARE reading | implied % of all imports |
|---|---|---|---|---|
| c  | 0.18470 | **0.042481** | **0.0772** | 18.5% |
| ib | 0.26255 | **0.060387** | **0.4645** | 26.3% |
| ih | 0.15300 | **0.035190** | **0.5865** | 15.3% |
| g  | 0.10115 | **0.023265** | **0.1163** | 10.1% |
| x  | 0.32085 | **0.073795** | **0.2952** | 32.1% |

* `μ_c·w_c = 0.2162 × 0.55 = **0.118910**`; implemented `0.042481`; ratio **0.3573** (2.80× too small). ✓ designer
* `s_c = 0.2162 × 0.55 / 0.23 = **0.5170**`. ✓ designer
* `Σ_j w_j·(w_iad_ne_j + w_iad_e_j) = **0.27826** vs `w_m = 0.23` → **+21.0%**. ✓ designer
* Non-energy alone `0.25714` vs `w_m·w_m_ne = 0.2185` → **+17.7%**. ✓ designer.
  *The main session's scouting note compared `0.257` to `w_m = 0.23` (+11.8%, "a 12% inconsistency").
  That is a frame error — `0.257` is the non-energy vector and its benchmark is `0.2185`, not `0.23`.
  The designer's version is the correct one.*
* Mining composition shift `w_ib_m·(omega_m_imp − w_iad_ne_ib) = 0.21 × (0.174 − 0.276) = **−0.02142**`;
  mining-only impulse `+omega_m_imp·w_ib_m = **+0.0365**`. ✓ designer, including the netting point.

The `w_j` used for the `g` leg is `w_gc = 0.20`, correctly: `iad` reads `dln_g`, which enters `ln_Q_E`
at `:3472` with `w_gc`, while `dln_ig` (weight `w_gi = 0.04`) is a separate variable absent from `iad`.
[stated]

### 1.4 `Σ = 1.073` is uninformative — confirmed, with the structural reason

Exhaustiveness requires `Σ_j w_j μ_j = w_m`. The five legs carry `Σ_j w_j = 1.19`, so the
*weighted-mean* content consistent with `w_m = 0.23` is `0.23/1.19 = 0.1933`, and an unweighted
five-vector of contents around that level sums to ≈ 0.97. **A correct AU content vector and a correct
AU share vector both sum to ≈ 1.** `Σ ≈ 1` carries literally zero discriminating information.
[computed] The decisive test is the implied-content back-out of the table above, and it is decisive:
**58.7% import content for Australian dwelling investment**, and **7.7% for consumption against the
model's own ABS-measured `omega_pc = 0.2162` in the same file.**

### 1.5 Rescues tested

* **Rescue A (`iad` is a pp-of-GDP contribution).** Refuted at site A by the literal unit coefficient,
  and independently at site B by the `ln_m_ne_level` comparison. ✓ designer.
* **Rescue B (the weights *are* shares; only the values are foreign).** Refuted by the implied-content
  column. ✓ designer.
* **Rescue C — NOT TESTED BY THE DESIGNER, tested here.** *`iad` is the log-growth of a **geometric**
  import-weighted demand index `IAD = Π_j D_j^{κ_j}`, so the `κ_j` are free **elasticities**, not
  accounting shares, and need not sum to 1.* This rescues the functional form — `dln IAD = Σ κ_j dln D_j`
  is exactly the implemented equation. It **fails on the values**: a geometric index is a first-order
  approximation to `Σ_j μ_j D_j` only when its exponents equal the value shares `s_j`, so any other
  exponent vector makes `IAD` not an approximation of the import aggregate at all. Read instead as
  *behavioural* elasticities, the reading dies at **site B**: `κ_c = 0.193` with `beta_m_ne = 1` says a
  **permanent** 1% rise in consumption raises the **long-run** import target by 0.193%, i.e. the import
  intensity of consumption falls permanently and without bound. That is a long-run violation of
  `M = Σ μ_j D_j` with stable `μ`. **Rescue C refuted.**

**D1 = BUG. I could not break it.**

### 1.6 D1 is *understated*: the energy twin is 17×, not "the same defect at 5% scale"

`iad_e` enters `dln_m_e` at `:3370` with the same literal unit coefficient, and
`ln_m_e_eq = beta_m_e·ln_d_iad_e + …` with `beta_m_e = 1.00` imposed as a unit elasticity (`:1843`).
But `Σ w_iad_e = **0.058**` [computed]. So:

* **Under the share reading required by site A/B, the energy block's demand elasticity is 0.058
  against an imposed 1.00 — a 17× under-response.** A permanent uniform +1% in all demand raises the
  long-run energy-import target by 0.058%.
* **Under the content reading, `Σ_j w_j·w_iad_e_j = 0.02112` vs the energy import share
  `w_m·w_m_e = 0.0115` — an +83.7% overshoot** [computed], nearly four times the non-energy block's
  +17.7%.

The energy twin is therefore incoherent under *both* readings and by a much larger factor. It also
explains the aggregate: the total elasticity of `dln_m` to a uniform +1% is
`0.95×1.073 + 0.05×0.058 = **1.02225**` [computed] — the non-energy +7.3% overshoot is partly
cancelled by the energy 17× undershoot. The "arithmetic luck" of §1.4 is in fact **two errors
partially cancelling**, which is exactly the pattern register §5.44 already records for the
marginal-content design. The audit should say so; "the same defect at 5% scale" understates it and
would license leaving the twin alone.

### 1.7 Two Tier-1 design defects (blocking)

**(a) The proposed Check H sub-check asserts a false identity.** §5.1 Tier 1 requires
`abs(Σ_j w_iad_ne_j + <mining recombination> − 1) < 1e-9`. But `Σ_j s_j = 1` holds **over all final
demand columns**, and `iad` covers five of them: `w_gi = 0.04` (government investment) and the
inventories flow are excluded — the designer's own §1.3 test 2. The correct identity for the included
legs is

```
Σ_{j ∈ legs} s_j = 1 − (imports attributable to the omitted columns)/M   <  1
```

which for `μ_gi ≈ 0.20` is already `1 − 0.008/0.23 ≈ 0.965` before inventories [computed,
illustrative μ]. Hard-asserting `1.0` at `1e-9` would (i) force a ~3–4% over-assignment of imports
onto the five included legs, and (ii) **make the wrong invariant self-asserting** — the precise
inversion of the CLAUDE.md doctrine it is invoked under. Either extend `iad` to seven legs *and then*
assert 1, or assert against the recorded `data/import_content_au.csv` closure
`Σ_{legs} w_j μ_j / w_m` with a stated tolerance. Basis (c)'s normalisation-to-1 inherits the same
objection and should be re-labelled "normalised to the five-leg closure", not "the accounting
requirement".

**(b) §4.3's `ib → 1 − omega_pib = 0.322` double-counts mining.** The generic `ib` leg in `iad` is
`w_iad_ne_ib·((dln_ib − g_ib) − w_ib_m·dln_ib_m)` — mining capex is **stripped out** and routed on its
own content. So the coefficient there must be the **non-mining** content, not the aggregate:

```
μ_ib_nm = (μ_ib − w_ib_m·μ_ib_m)/(1 − w_ib_m) = (0.322 − 0.21×0.174)/0.79 = 0.3613
s_ib_nm = 0.3613 × 0.13/0.23 = 0.2042        s_ib_m = 0.174 × 0.13/0.23 = 0.0983
check:  0.2042×0.79 + 0.0983×0.21 = 0.18200 = 0.322×0.13/0.23  ✓
```

[computed] Feeding the aggregate 0.322 into the generic leg while separately routing mining at 0.174
assigns mining's *below-average* content twice and biases business investment's total leakage down by
`w_ib_m·(μ_ib_nm − μ_ib)·w_ib/w_m ≈ 0.0222` of the coefficient. The designer's §1.3 "content-consistent
`μ_ib·w_ib = 0.041860`" is likewise the *total* ib benchmark, not the generic leg's. The
`s_iad_ne_ibm = μ_ib_m·w_ib/w_m` formula in Tier 1 Option 1 **is** dimensionally correct (the `w_ib_m`
factor is already at the use site) — the defect is only in the §4.3 mapping table.

---

## 2. D2 — foreign provenance

I could not refute it, and I add a falsification that is stronger than the designer's because it
needs neither `wp1044` nor a contested AU content.

**The export leg is AU-implausible under both readings.** `κ_x = 0.337` as a content is a **33.7%
import content of Australian exports**; as a share it implies `μ_x = 0.337×0.23/0.25 = 0.2952` and
assigns **32.1% of all Australian imports to exports** [computed]. Australia's exports are bulk iron
ore, coal, LNG and agriculture — commodity extraction with low imported-input intensity. For France,
embedded in European supply chains, ~30% is unremarkable. **The vector's single largest element is
precisely the one where AU and FR structures differ most, and it was transcribed unchanged.** That
is a re-basing failure visible without opening `wp1044`. [inferred — no in-repo AU `μ_x` exists; the
implausibility is a judgement about Australian trade structure, not a measured refutation]

Corroborating, in-repo and checkable:
* `references/` = `FR-BDF-update.pdf, RBA_mon_transmission.pdf, peera/, dsge-aus.pdf, ecb-base.pdf,
  ecb-mc.pdf, ecb-re-base.pdf, peerb/, rba-dsge.pdf, wp736.pdf`. **`wp1044` is absent** [stated].
  Its Eq-107 recipe is `[assumed-absent]`; nothing below rests on it.
* `wp1044` appears twice in `au_pac.mod`: `:1827` (the **energy** twin) and `:4540` (business
  investment). **The non-energy weights at `:1821-1826` carry no provenance citation at all** [stated].
* `estimate_trade_imports.m:22` cites `% wp1044 iad weights (from au_pac.mod lines 819-823)` —
  second-hand from the `.mod`, line numbers ~1000 stale [stated]. Its own header comments cite
  `wp1044 1.5` for the LR income elasticity and `wp1044 0.06 / -0.4 / 0.23` for `b0/γ/b1` [stated] —
  i.e. the source model runs `β = 1.5`, while AUSPAC imposes `β = 1.0` and recovers the missing
  penetration elasticity nowhere. Worth a line in the memo.
* `make_rdp_decompositions.m:506` holds a third uncontrolled copy with no citation [stated].

**Caveat the designer should carry more visibly.** Half of the "disagrees with AU's own contents"
argument is `1 − omega_pib = 0.322`, and `:1559` defines `omega_pib` as the **domestic-VA weight in
the business-investment ECM deflator target** — a *price*-frame residual whose complement is imports
**plus** net taxes plus other content. It is `[inferred]`, not an import content. The consumption row
(`omega_pc`, explicitly "import content of HFCE … ABS 5209 I-O, direct+indirect" [stated]) and the
dwelling row (58.7%, refuted on its own) carry D2; the `ib` row does not.

**D2 = BUG. Survives.** Severity remains conditional and mostly subsumed into D1, as the designer says.

---

## 3. D3 — the verdict survives; the diagnosis does not

I reproduced both estimators in Python from `data/trade_price_data.mat`, `dynare/estimation_data.mat`,
`dynare/estimation_meta.mat` and `data/model_data_quarterly.csv` (read-only; nothing written to the
repo).

**Replication fidelity** [stated, computed]:

| coefficient | `results_imports.txt` | this replication |
|---|---|---|
| `ln_m_centered(-1)` | **−0.2560** (t −4.68) | **−0.2560** (t −4.75) |
| `ln_d_iad(-1) [%]` | −0.0044 (t −0.34) | −0.0036 (t −0.27) |
| `s_gap(-1)` | +18.8560 (t 3.61) | +18.7765 (t 3.68) |
| `dln_m(-1)` | +0.0695 | +0.0698 |
| `R²`, `N` | 0.1840, 126 | 0.1837, **130** |

and for the `dl` estimator: Step-1 `trend +0.9713` vs committed `+0.9489`, `s_gap +55.32 (t 3.27)` vs
`+54.82 (t 3.26)`, `R² 0.933` vs `0.931`; Step-2 `z(-1) −0.0468 (t −2.00)` vs `−0.0480 (t −2.01)`,
`R² 0.041` vs `0.043`. The residual gap is a **data vintage** difference: `trade_price_data.mat` holds
266 quarters ending 2025Q4 while the current panel runs to 2026Q1, and the committed `N = 126` implies
an estimation panel that then ended ~2024Q4. Grid identification was confirmed by testing four
candidate date grids; only `vol = 1959Q3, est = 1993Q2` reproduces `a1 = −0.2560` (the alternatives
give −0.2160 / −0.2609 / −0.1982). This is close enough for structural diagnostics and I mark every
inference from it accordingly.

### 3.1 The designer's own pre-registered test FAILS

`IAD_AUDIT.md` §4.6 and §6 pre-commit to: *"Regress `HP1600(ln_m)·100` on `[1, t, ln_d_iad·100]`.
**Predict: coefficient on `ln_d_iad` ≈ 1 and `R²` > 0.99.**"* — and §6's adjudication row says a
failure means *"§3.2's derivation is not empirically confirmed — downgrade the β̂ = 0.983 reading."*

Result [stated, computed]:

```
HP1600(ln_m)*100  ~  1 + t + ln_d_iad*100        coef on ln_d_iad = +1.6442 (se 0.1282, t 12.8)   R2 = 0.9738
HP1600(ln_m)*100  ~  1 +     ln_d_iad*100        coef on ln_d_iad = +3.1325 (se 0.0684, t 45.8)   R2 = 0.9420
```

**1.6442, not ≈1. `R² = 0.974`, not > 0.99.** The premise `ln_m_trend ≈ ln_d_iad + δt + c` is false,
so `a2 ≈ b0·(β − 1)` is not established, and

> **`β̂ = 1 + a2/b0 = 0.9828 ± 0.0508` is void.**

The relevant projection for an omitted-variable reading of the one-step regression is onto the
*included* regressor span, which contains no trend — the second line, coefficient **3.13**. Taken
literally that would give `β̂ ≈ 3.13 + a2/b0 ≈ 3.12`, which is as unbelievable as 0.983 is convenient.
The honest conclusion is that neither back-out is meaningful. §0's headline *"the correct recovery is
β̂ = 0.983 ± 0.051"* and §3.4's *"it is **supported** (β̂ = 0.983 ± 0.051), not merely imposed"* must
be withdrawn, not merely marked `[inferred]`.

### 3.2 Why — and it is a units/basis defect, squarely in this lens

`estimate_trade_imports*.m:83-85` builds

```matlab
iad_data = w_iad_ne_c*dln_c_full + w_iad_ne_ib*dln_ib_full + w_iad_ne_ih*dln_ih_aligned
         + w_iad_ne_g*dln_g + w_iad_ne_x*dln_x;
```

where `dln_c_full`/`dln_ib_full` come from `dynare/estimation_data.mat` and the other three from raw
ABS. **The two `estimation_data` series are DEMEANED; the three ABS series are RAW.** [stated]

`dynare/estimation_meta.mat`'s `meta.demean_values` records `dln_c_mean = **0.75962572**` and
`dln_ib_mean = **1.24296503**` %/q, and both series have sample mean exactly 0.000000 in the file
[stated, read directly]. Sample means over the estimation window, all in %/q [stated, computed]:

| leg | mean | source | de-drifted? |
|---|---|---|---|
| `dln_c`  | **+0.0019** | `estimation_data.mat` | **YES (0.7596 removed)** |
| `dln_ib` | **−0.0570** | `estimation_data.mat` | **YES (1.2430 removed)** |
| `dln_ih` | +0.5383 | raw ABS `A2304098T` | no |
| `dln_g`  | +0.8840 | raw ABS `A2304080V` | no |
| `dln_x`  | +0.9659 | raw ABS `A2304114F` | no |
| `dln_m`  | +1.4644 | raw ABS `A2304115J` | no (LHS) |
| `iad_data` | **+0.4905** | — | **half** |

So the estimator's `iad_data` is de-drifted on **two of five legs**, against a model that de-drifts
**all five**. §3.5 item 1 of the audit — *"No drift subtraction. The model uses `(dln_j − g_j)`; the
estimator uses raw `dln_j`"* — is **factually wrong for 40% of the vector**, and getting it wrong is
what hid the consequence:

> **`mean dln_m − mean iad_data = +0.9739 %/q` — the entire "import-penetration trend" — is
> `0.193×0.7596 + 0.276×1.2430 = **0.4897 %/q** demeaning artefact, i.e. **50.3% of it**.**
> [stated, computed]

`results_imports_dl.txt`'s annotation *"trend +0.9489 … import-penetration: imports outgrow demand
3.8%/yr"* is therefore overstated by roughly 2×; with plausible raw drifts restored the penetration
falls to ~0.55–0.62 %/q. That annotation is quoted forward in the audit (§3.2) as an established fact.

### 3.3 The real identification failure: β and δ are collinear

Because `ln_d_iad` is a mis-drifted cumulation, it is **a deterministic trend in disguise**:
`corr(ln_d_iad, t) = **0.9328**` over the estimation window; `corr(ln_m, t) = 0.9644`;
`corr(ln_m, ln_d_iad) = 0.9748` [stated, computed]. Freeing β (the designer's Step-1b):

```
ln_m*100 ~ 1 + beta*(ln_d_iad*100) + t + s_gap        beta = +1.8262 (se 0.1273)  delta = +0.6303   R2 = 0.9752
                                                       t(H0 beta=1) = +6.49
ln_m*100 ~ 1 + beta*(ln_d_iad*100)     + s_gap        beta = +3.1584 (se 0.0639)                     R2 = 0.9506
                                                       t(H0 beta=1) = +33.78
```

`1.8262 × 0.4905 + 0.6303 = 1.526 ≈ 1.4644` — **β and δ are simply splitting one common drift.**
Dropping the trend doubles β̂. These are I(1)-on-I(1)-plus-trend regressions with a highly persistent
residual (the ECM speed on that residual is `b0 = 0.048`, half-life ≈ 14 quarters), so the standard
errors are not interpretable in any case.

**Conclusion: the demand elasticity is not identified in this construction.** That is a *different*
and *stronger* statement than "the HP substitution drove the coefficient toward zero", and it cuts the
other way politically: it means `beta_m_ne = 1.00` being **imposed** is defensible, and the standing
`.mod` framing ("theory unit demand elasticity (imposed)") is **correct as written**. What is *not*
established either way is whether 1.0 is the right number — the data here cannot say.

### 3.4 γ — the corrections are right; the replacement number is not

**Both corrections CONFIRMED, three ways each.**

*Units (÷100).* `s_gap_proxy = ln_twi − HP1600(ln_twi)`, `prepare_trade_price_data.m:163`, comment
*"units: log points (small)"* → FRACTION class [stated]. The estimator's LHS and `ln_m_centered` are
PERCENT. `gamma_m_ne` multiplies `(s_bar/100 + s_gap)`, a fraction, inside `ln_m_ne_eq`, a
fraction-class log level, so the model object is dimensionless. `γ_recovered = a3/b0` is therefore
100× the model object. ✓ And I independently confirm the designer's §1.6 refutation of the phantom D4:
the fraction-class reading of `ln_d_iad_ne` is corroborated by `au_pac.mod:4551-4556` (shocks-block
units doctrine), `:3223` (`tb_gap = 100*(…)`), `:3206` (`ln_XN = ln_x_level + p_X_level/100`), and —
my fourth — `:3342`'s own `s_bar/100` bridge, which would be incoherent if the leg it sits in were
percent-class.

*Sign.* Model `s_gap` **up = DEPRECIATION**: `au_pac.mod:1376-1377` *"Enters `s_gap` with a MINUS
(`s_gap` up = depreciation)"* and `:1408` *"model sign s up=DEPRECIATION"* [stated].
`s_gap_proxy` is built from the RBA TWI, **up = APPRECIATION**; `estimate_rer_commodity.m:9-12`
writes the required flip down explicitly and the two trade estimators never apply it [stated].
Empirical confirmation: `corr(s_gap_proxy, dln_pcom) = **+0.27**` [stated, computed] — the
commodity-currency sign, i.e. TWI-gap up co-moves with commodity price rises = appreciation. ✓

**So the annotation `"gamma WRONG-SIGNED (+) → AU cannot identify relative price"` is FALSE, and T0-c's
retraction is justified.** That part of D3 survives intact.

**But the replacement point estimate does not.** Same data, same sample, four *genuinely different*
specifications [stated, computed; model convention = `−(recovered)/100`]:

| specification | γ (model convention) | t |
|---|---|---|
| `dl` Step-1, **β imposed = 1**, trend (the production spec) | **−0.553** | 3.27 |
| `dl` Step-1, **β free**, trend | **−0.409** | 2.75 |
| `dl` Step-1, β free, **no trend** | **−0.189** | 0.91 |
| correctly-specified one-step ECM (`ln_m` in **levels**, trend) | **−1.684** | 2.34 |
| the D3-broken one-step (HP `ln_m`) | −0.733 | 3.68 |

**A factor of nine.** The audit's *"stable to ±3% across four specifications and two samples"* is an
artefact of its four rows being **the same regression** — `dl` Step-1 with/without a mining-boom
ramp, on nested full/pre-COVID samples. That is one specification measured four times, not four
specifications.

And the sting: **the single specification the data actually prefer — β free, since β = 1 is rejected
at t = 6.49 in that very regression — returns γ = −0.409, i.e. the compiled `gamma_m_ne = −0.40` to
two decimal places.** [stated, computed]

> **Tier 2 (`gamma_m_ne −0.40 → −0.55`) is not supported and must be withdrawn.** Writing *"AU
> identifies it at −0.55"* into `au_pac.mod` would replace one false claim with another — a Check-G
> event by construction.

T0-c should retract the *rationale* ("wrong-signed", "can't identify") and keep the value, disclosing
the range `[−0.19, −1.68]` and the fact that the preferred spec reproduces −0.40. That is both honest
and, conveniently, a smaller diff.

### 3.5 The committed `dl` artefact prints a wrong t-stat

`results_imports_dl.txt` Step 1 reads `trend +0.9489 (t=+0.00)`. My replication of the same regression
gives **t = +42.03** [stated, computed]. A trend that carries `R² = 0.93` cannot have `t = 0.00`. The
file's stated generator `run_imports_dl_withfile.m` **does not exist in the repo**, and the in-repo
`estimate_trade_imports_dl.m` (162 lines) writes no file at all, while
`data/check_estimation_vintage.m:64` registers the job as if it did [stated — designer's finding,
confirmed]. So the artefact is not merely unreproducible; **it demonstrably contains at least one wrong
printed number**, and the audit quotes it four times as evidence. Any promotion resting on it needs the
writing wrapper built first (Tier-3 item 4) and the file regenerated.

### 3.6 `iad_data` vs the model's `iad` — corrected inventory

Restating §3.5 of the audit with the correction, since the experiment's basis (a2) depends on it:

1. **Drift: HALF de-drifted, not un-de-drifted** (§3.2 above). The a2 "model-faithful" variant must
   therefore **add back** `dln_c_mean = 0.7596` and `dln_ib_mean = 1.2430` before subtracting `ĝ_j`,
   or it will double-subtract on two legs. As specified in §4.4, basis (a2) is wrong.
2. No mining-capex split (offset `0.02142·dln_ib_m`). ✓ designer.
3. Aggregate `dln_m` regressed with non-energy weights. ✓ designer.
4. NaN carry-forward at `:97-101` — a silent level break. ✓ designer. Note it also *reduces*
   `ln_d_iad`'s drift further, compounding item 1.
5. **NEW — `make_rdp_decompositions.m:497-501` uses the wrong date grids.** It hardcodes
   `vol_dates_m = datetime(1959,10,1) + calquarters(...)` (1959**Q4**) and
   `est_dates_m = datetime(1993,1,1) + calquarters(...)` (1993**Q1**), against the true 1959Q3 and
   `M.meta.sample_start` = 1993Q2 which `estimate_trade_imports.m` reads properly. That is a **two-quarter
   relative misalignment**. Re-running the one-step regression on that grid gives `a1 = −0.2160`
   (vs −0.2560) and `a3 = +27.40` (vs +18.86) [stated, computed]. The RDP import decomposition is
   therefore wrong for a **third** reason, on top of the hardcoded weight copy (`:506`) and the
   D3-broken `results_imports.mat` (`:492`). Add to Tier-3 item 3.

**D3 = BUG. Survives — the estimator is mis-specified in more ways than the audit found. The audit's
re-diagnosis and both of its derived promotions do not survive.**

---

## 4. Blocking corrections

1. **Withdraw `β̂ = 0.9828 ± 0.0508`** from §0 and §3.3, and the §3.4 line *"it is supported …, not
   merely imposed"*. Replace with the identification finding: `corr(ln_d_iad, t) = 0.933`; free-β gives
   1.83 (with trend) / 3.16 (without); the HP-absorption coefficient is 1.6442 with `R² = 0.974`, so the
   pre-registered confirmation **failed**. State that the demand elasticity is **not identified** in this
   construction, and that this leaves `beta_m_ne = 1.00 (imposed)` correct as written.
2. **Withdraw Tier 2.** Rewrite T0-c to retract the *rationale* only, disclosing γ ∈ [−0.19, −1.68]
   across specifications and that the β-free spec returns −0.409 ≈ the compiled −0.40.
3. **Correct §3.5 item 1** and add the demeaned/raw defect with `meta.demean_values` cited; re-label the
   `0.9489 %/q` penetration trend as **50.3% demeaning artefact**; fix basis (a2)'s construction so it
   does not double-subtract on `dln_c`/`dln_ib`.
4. **Drop or restate the Check H sub-check** `|Σ w_iad_ne − 1| < 1e-9` (§1.7a). Assert against the
   recorded five-leg closure, not against 1, or extend `iad` to seven legs first.
5. **Fix the §4.3 `ib` mapping** to the non-mining content `μ_ib_nm = 0.3613` (§1.7b), and split the
   headline `μ_ib·w_ib = 0.041860` benchmark accordingly.
6. **Assert A8 will abort the Phase-0 run.** `results_imports.txt` was generated on a shorter panel
   (`N = 126` vs `N ≈ 130` today) and `trade_price_data.mat` is a 2025Q4-vintage file against a 2026Q1
   panel. A `<1e-4` hard assert on all five coefficients cannot pass. Demote it to a REPORT with a
   printed max-deviation, or pin the vintage explicitly. As written, Phase 0 aborts before producing
   anything — and §6's adjudication reads that abort as *"STOP; the harness is wrong"*, which would be
   the wrong conclusion.

## 5. Non-blocking, recommended

7. Record the energy twin at its true severity (§1.6): 17× under-response at site A/B, +83.7% content
   overshoot, and the two-error cancellation that produces the aggregate 1.0223. "The same defect at 5%
   scale" invites leaving it alone.
8. Record `make_rdp_decompositions.m`'s two-quarter grid misalignment (§3.6 item 5).
9. Record that `results_imports_dl.txt` prints `t = +0.00` for a coefficient whose true t is ≈ +42
   (§3.5), and stop quoting the file until it is regenerated by a script that exists.
10. Record the export-leg AU-implausibility as D2's headline evidence (§2) — it needs neither `wp1044`
    nor the contested `1 − omega_pib`.
11. Record that the model has **no** import-penetration trend (`g_m = g_y`) while every estimator fits
    one, so any coefficient estimated conditional on `δ` is being promoted across a basis change (§1.2).
12. Note `wp1044`'s own `β = 1.5` (per `estimate_trade_imports.m:145`) against AUSPAC's imposed 1.0 — a
    transcription that took the weights but not the elasticity.

## 6. WHAT SURVIVED

Stated separately, as required.

* **The D1 accounting derivation.** `s_j = μ_j w_j/w_m`, summing to 1 over all final-demand columns;
  contents multiply levels, shares multiply growth rates. Re-derived from scratch here.
* **D1 = BUG.** Three rescues tested (contribution basis; shares-with-foreign-values; and a
  geometric-index/free-elasticity reading the designer never tried) — all three refuted, the third at
  the long-run cointegration site.
* **Every arithmetic figure in §1.3 and §1.4 of the audit.** `0.042481`, `0.118910`, `0.3573`, `0.5170`,
  `0.0772`, `0.4645`, `0.5865`, `0.27826`, `0.25714`, `−0.02142`, `+0.0365` — all reproduced
  independently from `model_facts` values.
* **The mining-leg finding (§1.5).** `omega_m_imp = 0.174 < w_iad_ne_ib = 0.276`, so `:3313`'s "Mining
  capex is import-heavy" is false on the compiled parameters, while the *netting* is structurally
  correct. Both halves confirmed.
* **`Σ = 1.073 ≈ 1` is not evidence for the share reading.** Confirmed, and given a sharper structural
  reason (§1.4).
* **The refutation of candidate D4** (missing `×100` on the RER leg). Confirmed, with a fourth
  corroboration.
* **D2 = BUG.** Not refutable; strengthened.
* **D3's verdict that the estimator is mis-specified.** Confirmed, and worse than diagnosed.
* **The ÷100 units bridge and the TWI sign flip.** Both confirmed independently, the sign empirically
  via `corr(s_gap_proxy, dln_pcom) = +0.27`. The *"wrong-signed ⇒ AU cannot identify"* annotation is
  genuinely false.
* **The model object's drift consistency.** All five `iad` legs de-drifted, `dln_ib_m` SS = 0 by
  `:2562`, `iad` SS = 0, `ln_d_iad_ne` comparable with `ln_m_ne_level`. No `.mod` drift defect exists.
* **The MAIN-SESSION-ONLY block counts.** Independently verified by exact-substring count
  (`python3`, `str.count`) against `dynare/au_pac.mod`: **T0-a = 1, T0-b = 1, T0-c = 1, `iad` equation
  = 1.** All four ✓.
* **§5.3's stability argument and §5.5's stop conditions.** Untouched by this review and, given that
  Tier 2 now falls away, *more* binding rather than less: Tier 1 alone must carry the eigenvalue risk.
