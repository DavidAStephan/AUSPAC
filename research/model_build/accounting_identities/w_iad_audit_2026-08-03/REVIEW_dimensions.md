<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# ADVERSARIAL REVIEW (round 2) — lens: DIMENSIONS AND ACCOUNTING

**Target:** `IAD_AUDIT.md` (the post-review revision of 2026-08-04, "the audit of record").
**Role:** adversarial reviewer. Brief: *refute* D1 = BUG, D2 = BUG, D3 = BUG. Every derivation
re-worked from the model and from the primary source; nothing taken from the audit, from the round-1
reviews, or from memory.
**Verdict: REVISE.** I could not break D1, D2 or D3 — all three survive, and D1 survives in a
stronger form than the audit states. But four items must change **before** the Tier-1a blocks are
applied: one because a load-bearing claim about *how the fix reaches the model* is structurally
false, one because the energy vector to be installed is arithmetically wrong by 0.9%, one because
three `.mod` comments become false, and one because the delivery headline is measured against the
wrong target.

**Round-1 note.** The previous `REVIEW_dimensions.md` (2026-08-03) is preserved verbatim as
`REVIEW_dimensions_r1_SUPERSEDED.md`; `IAD_AUDIT.md` §A and §8 cite it and those citations still
resolve. This file supersedes it and is written against v2, not v1. Where the two disagree — the
normaliser `w_m` vs `N` — I rule against round 1 and **for** the audit, in §4.

**Constraints honoured.** No MATLAB/Dynare run. `dynare/au_pac.mod` not edited — the one `.mod`
change I add is specified below as a MAIN-SESSION-ONLY exact block with its verified substring count.
Nothing committed. All parameter values via `python3 dynare/aux/model_facts.py` (`--check`: FRESH at
the stamp above). Arithmetic reproducible: `review_dimensions_check.py` (this folder, python only,
writes nothing).

---

## 0. Findings

| # | finding | class | status |
|---|---|---|---|
| **R-1** | **§5.3's IRF-cost mechanism is false.** `dln_m` has **no path into `ln_Q`/`yhat_au`**. `−w_m·dln_m` appears in `yhat_dom` (`:3456`, which forces the *belief* proxy `yhat_nm`) and in `ln_Q_E`/`ln_Q_div` (`:3476`, `:3490`, report-only). The pinned `−0.377% @Q8` is `yhat_au`. "`−w_m·dln_m` cushions GDP so the `eps_i` trough gets shallower" is not the model's wiring, and the `+0.034 pp` / "~9% shallower" arithmetic has no mechanism | **BLOCKING** | new |
| **R-2** | **The normaliser choice `N` vs `w_m` is undisclosed, and its residual is exactly the object `sd_gap` measures.** `N` is the right choice (I confirm it) but it buys identity closure at the price of a *uniform* per-leg level error: after T1a every non-energy leg leaks **0.8497×** its content-implied value and every energy leg **0.5495×**; under T1b the sign flips to **1.16–1.25×**. "74.8% of the total consumption correction" is measured against a T1b target that itself overshoots AU's own contents by **24.7%** | **BLOCKING (disclosure)** | new |
| **R-3** | **The energy `κ` vector to be installed is wrong by 0.905%.** `N_iad_e = 0.0209289` uses `μ^e_ib` **unrestated** while the non-energy twin restates `μ_ib_nm`. It destroys 21.0% of `I_B`'s energy import content instead of reallocating it. Consistent value: `N_iad_e = 0.0211200` | **BLOCKING (arithmetic)** | new |
| **R-4** | **The `.mod` blast radius is one site larger.** The C4 comment at `:1711`/`:1720` asserts *"net mining leakage into `iad` stays exactly `omega_m_imp`, unchanged"* and `:3517` repeats it. The T1a equation edit makes all three **false** (`0.174 → 0.087968`). Check-E / Check-G class; must move in the same commit | **BLOCKING** | new |
| **R-5** | **Trigger 4 ("both twins or nothing") has the right conclusion and the wrong reason.** Stated as "the aggregate elasticity degrades", it appeals to the very aggregate the audit calls an accident. The rigorous form is the **GDP-E closure**: `Σ_j w_j − w_m = 1.000000` exactly, so the identity closes iff the import elasticity is 1. Identity error: status quo **−0.042%**, NE-only **+1.085%**, both twins **0.000%**. Also record that NE-only still delivers **86.0%** of the consumption correction | recommended | new |
| **R-6** | **T1a's `κ` are knowingly 3.090% provisional.** Adding the `IG` leg at Phase 3′ rescales every one of them by `0.969096` (`κ_c 0.412810 → 0.400053`). Two BK gambles and two repins for one accounting correction, against a 0.0396% band — and the aggregate closure is *insensitive* to the choice, so it can be settled now | recommended | new |
| **R-7** | `b1_m_e = +0.38` (`:1846`) is cited as wp1044 calibration; **wp1044 Table 3.8.7 gives `β1 = −0.38`** on `Δm_NRJ,t−1`. Read first-hand. Sign, not scale: it changes the energy block's cumulative response to `iad_e` by `1.613` vs `0.725` — **2.2×**, on the very leg T1a moves | report (do **not** fix in this pass) | new |
| **R-8** | **T1b's frame double-counts energy.** `io_import_content_derive.py`'s AU contents come from a single `P6` imports row, i.e. **total** import content, and T1b installs them in the **non-energy** twin while the French energy twin stays live | recommended | new |
| **R-9** | **`"D4 does not exist"` (§1.7) collides with the brief's and the register's `D4`** (= the demeaned/raw `iad_data` defect, which the audit *adopts* as the root defect at §3.3) | editorial, register-facing | new |
| **R-10** | Minor: T1b's table uses `μ_x = 0.1611` (re-export-inclusive) unlabelled; T0-d's `iad_e = 0.056530` *"(mining recombination included)"* is wrong wording — the energy twin has a strip and **no** add-back | minor | new |

Nothing in D1, D2 or D3 is refuted. §11 lists what survived and how hard I pushed on it.

---

## 1. The index, from first principles

Let the demand components be `D_j` (real volumes) with GDP shares `w_j = D_j/Y`, and let `μ_j` be
the import content of a unit of `D_j`. Imports of the modelled kind are `M = Σ_j μ_j D_j`.
Differentiating the identity:

```
dM     = Σ_j μ_j dD_j                                                         (levels)
Δln M  = Σ_j [ μ_j D_j / Σ_k μ_k D_k ] · Δln D_j ≡ Σ_j κ_j Δln D_j ,  Σ_j κ_j = 1      (†)
κ_j    = μ_j w_j / N ,      N ≡ Σ_k μ_k w_k
```

Two properties are not optional, and both are load-bearing below:

* **`Σ κ_j = 1` is a property of the construction**, not a claim about the level of `M`. It holds for
  any `μ` whatever. This is why the correction needs no import-content measurement.
* **The status-quo distortion is `μ_j / κ_j = N / w_j`, which is free of `μ_j`.** Any common
  rescaling of the contents cancels. So the *form* verdict cannot be attacked through `omega_pc`,
  through `w_m`, or through the AU-vs-France content dispute. I tried all three (§3); none works.

`au_pac.mod:3316` implements `Σ_j μ_j (Δln D_j − g_j)`, i.e. contents applied to growth rates.
`Σ_j μ_j Δln D_j = Δln(Σ_j μ_j D_j)` iff all `μ_j` are equal. They span `0.106 … 0.337` (3.2×).

**Confirmed against the source, read first-hand** (`references/FR-BDF-update.pdf`, printed pp. 82–85,
via `pdftotext -layout -f 84 -l 88`) `[stated, verbatim]`:

> `D_MO,t = 0.193C_t + 0.106CG_t + 0.276I_B,t + 0.205I_G,t + 0.161I_H,t + 0.337X_t` (106)
> `m*_O,t = β0 + d_MO,t + β1(p_X,t − p_MO,t) + β2(ws_t − q_N,t)` (108), Table 3.8.4 `β0 = 4.70 (2.34)`
> `Δm_O,t = Δd_MO,t + β1(m_O,t−1 − m*_O,t−1) + ε_t` (109)
> *"The coefficient of the import intensity-adjusted measure of aggregate demand … **is constrained
> to one in order to satisfy the balanced growth path condition**."*

Table 3.8.1 defines `C_t`, `I_B,t`, `CG_t`, `I_G,t`, `I_H,t`, `X_t` as **volumes**, and the paper's
own lower-case convention (Eq 104, `x*_t = β0 + wd_t + …`) makes `d_MO = log D_MO`. So Eq (106) is a
**level index** and Eq (109) log-differences it. The audit's §1.1 transcription is verbatim-accurate
and its §1.2 derivation is (†). **D1 is a level-index-vs-growth-sum transcription error.**

### 1.1 The two use sites want the same object — no escape hatch

The brief asks specifically whether one usage can be right while the other is wrong.

* **Site A, `:3328 → :3342`.** `ln_d_iad_ne` accumulates `iad`; `ln_m_ne_eq = beta_m_ne·ln_d_iad_ne
  + …` with `beta_m_ne = 1`; `m_ne_gap = ln_m_ne_eq − ln_m_ne_level` and `ln_m_ne_level` accumulates
  `dln_m_ne` (`:3326`). So `ln_d_iad_ne` **must** carry the units of an import log-level ⇒ `iad`
  must be `Δln` of a demand index ⇒ weights `κ`, `Σκ = 1`.
* **Site B, `:3350`.** `dln_m_ne = … + iad + eps_m_ne` — literal unit coefficient beside a growth
  rate. Same object, same weights. Eq (109) agrees and imposes it for the same BGP reason.

There is no configuration in which one site is right and the other wrong, and the *required* weights
are identical at the two sites. `Σκ = 1` at site A is what `beta_m_ne = 1` already asserts; `Σκ = 1`
at site B is the BGP restriction. **The status quo violates its own `beta_m_ne` by +5.16% and its own
`beta_m_e` by 17.7×** `[stated, computed]`.

### 1.2 The mining leg is exact, and it is *not* a second defect

`(dln_ib − g_ib) − w_ib_m·dln_ib_m` is not an approximation. `au_pac.mod:1722` states the model's own
aggregation identity `ln_ib_level = w_ib_nm·ln_ib_level_nm + w_ib_m·ln_ib_m_cyc` with
`diff(ln_ib_m_cyc) ≡ dln_ib_m` (`:2562`), so the bracket is **exactly** `(1−w_ib_m)·Δln ib_nm`
`[stated]`. Hence the status-quo distortion factor is `N/w_ib` for **both** `ib` legs — uniform, no
extra error. Two further checks:

* `dln_ib_m` is a pure deviation (`:2562`, de-drifted companion, SS = 0), so `iad` has SS = 0 and
  `ln_d_iad_ne` carries **zero trend by construction**. The model side of the de-drifting is clean.
* The audit's item-5 restatement `μ_ib_nm = (μ_ib − w_ib_m·μ_ib_m)/(1−w_ib_m)` preserves
  `μ_ib_nm·w_ib(1−w_ib_m) + μ_ib_m·w_ib·w_ib_m = μ_ib·w_ib` exactly — reproduced to 10 dp
  (`N_iad_ne = 0.2571400000` computed both ways) `[stated, computed]`.

### 1.3 The energy twin is the same defect at 17.7×

`iad_e` recombined = `0.027 + 0.007·0.79 + 0.001 + 0.009 + 0.014 = 0.056530`, against
`beta_m_e = 1.00` imposed at `:1843` and `iad_e` entering `:3370` at a literal unit coefficient
`[stated, computed]`. The "`Σ ≈ 1` so it hides" excuse is unavailable here: `Σ w_iad_e = 0.058`.

---

## 2. Every designer figure, reproduced independently

`review_dimensions_check.py`, run at the stamp above.

| quantity | mine | audit | agree |
|---|---|---|---|
| `iad` uniform +1% (mining recombined) | 1.051580 | 1.051580 | ✓ |
| `iad_e` uniform +1% | 0.056530 | 0.056530 | ✓ (`1/x = 17.69×`) |
| aggregate `dln_m` elasticity | 1.001828 | 1.001828 | ✓ |
| NE-only fix | 0.952826 | 0.952826 | ✓ |
| `μ_ib_nm` | 0.3031139241 | 0.3031139 | ✓ |
| `N_iad_ne` | 0.2571400000 | 0.2571400000 | ✓ |
| `κ` c / ib / ih / g / x / ibm | 0.412810 / 0.153243 / 0.037567 / 0.082445 / 0.327643 / 0.087968 | identical | ✓ (max diff 4.7e-07 = rounding) |
| recombined `Σ` | 1.000000000000 | 1 | ✓ |
| `N_iad_ne`(T1b) / `κ_c`(T1b) | 0.188352 / 0.498747 | 0.188352 / 0.4987 | ✓ (implies `μ_x = 0.1611`; R-10) |
| consumption leakage sq / T1a / T1b | 0.042481 / 0.098359 / 0.117136 | identical | ✓ (`2.315×`; audit "2.32×") |
| "74.8% of the total correction" | 74.8% | 74.8% | ✓ as arithmetic (see R-2 on the target) |
| exact-substring counts: T0-a, T0-b, T0-d, `iad` eq, `gamma_m_ne` line, `iad_e` eq | **1, 1, 1, 1, 1, 1** | all 1 | ✓ verified by `str.count` |

The brief's own scouting numbers also reproduce: `0.23·(0.95·0.193 + 0.05·0.027) = 0.042481`;
`0.2162·0.55/0.23 = 0.5170`; `Σ_j w_j μ_j = 0.25714` against `w_m = 0.23`.

**The `×100` family is refuted, and I re-derived the refutation rather than adopting it.** The
decisive evidence is not the units comment block at `:4551-4556` — a comment is not authoritative —
but two *visible bridges* in live equations that only make sense if `dln_*` deviations are FRACTION
class: `:2942` `kappa_spill*share_n_m*(100*(dln_ib_m − dln_k_m))` inside the PERCENT-class wage
equation, and `:2558` `b3_ibm*(dln_pcom/100)` bringing PERCENT-class price growth into a
FRACTION-class equation `[stated]`. `s_bar/100` at `:3342` is the third. Note also that the `iad`
weights are pure growth-on-growth coefficients and are the **one object in this block with no
unit-class exposure at all** — which is why the `×100` hypothesis was always going to fail, and why
the defect is a *basis* error rather than a *units* error.

---

## 3. Five attempts to break D1. All fail

1. **"The `μ_j` already are shares; only the values are foreign."** Inverting `κ_j = μ_j w_j/N` at
   the status-quo numbers implies contents of 58.7% for Australian dwelling investment and 7.7% for
   consumption. Refuted. Independently: the numbers *are* Eq (106) verbatim, applied there to
   volumes.
2. **"wp1044's `D_j` are normalised indices, so its own growth weights are `μ_j/Σμ_k` and AUSPAC is
   only off by the scalar 1.073."** This is the strongest available defence — it would reduce D1 to
   a 7% rescale and destroy the composition argument entirely. It fails at the source: Table 3.8.1
   defines every argument as a **volume** (`C_t` "Household consumption, volume"), not an index, and
   Eq (108)'s free `β0 = 4.70 (s.e. 2.34)` exists precisely to absorb the level mismatch between
   `Σ μ_j D_j` and `M`. If the arguments were unit-normalised indices, `β0` would have nothing to
   absorb and the reported `s.e. 2.34` on it would be inexplicable.
3. **"`iad` is a pp-of-GDP contribution, not a growth rate."** Refuted at both use sites (§1.1).
4. **"`iad` is `Δln` of a geometric index `Π_j D_j^{κ_j}`, so the `κ` are free elasticities."**
   (Round-1's rescue C.) Refuted at site A: with `beta_m_ne = 1`, `κ_c = 0.193` says a permanent +1%
   in consumption raises the long-run import *target* by 0.193%, so consumption's import intensity
   falls permanently and without bound — inconsistent with stable contents and with `:1834`'s own
   stated meaning.
5. **"The mining stripping is a second, independent error."** Refuted — it is exact (§1.2). Credit
   where due: the audit says so too.

**D1 = BUG, confirmed, and stronger than the audit states** — because the aggregate that hid it is
not merely "near unit-elastic": it sits inside a GDP-E closure identity that holds to 0.042% (§5).

---

## 4. R-2 — the normaliser is a substantive accounting choice, and its residual is the audit's own target

The audit adopts `κ_j = μ_j w_j / N` and strikes the `Σ_j μ_j w_j = w_m` test as "a property the
source never asserts" (item 14, ADOPT IN FULL). **That is right about wp1044 and incomplete about
AUSPAC**, and the gap lands on the exact quantity this audit exists to move.

**Why AUSPAC is not indifferent.** In the expenditure identity the import term is
`−w_m·(dln_m − g_m)` (`:3456`, `:3476`, `:3490`). If `M = Σ_j μ_j D_j`, the GDP-share leakage from
component `j` is `μ_j w_j` — with **no reference to `w_m` or `N`**. The model delivers `w_m·κ_j`.
Equality requires `N = w_m`. wp1044 can be indifferent because its `β0` is free; AUSPAC cannot say
so, because `w_m = 0.23` is hard-wired in three identities.

**Why `N` is nevertheless right — I checked the alternative and it loses.** With `κ_j = μ_j w_j/w_m`
(content-consistent leakage; the brief's original D1 formula and round-1's `s_j`) the uniform-shock
import elasticity becomes `N/w_m = 1.118` and the GDP-E identity mis-closes by **−2.714%** (§5).
With `κ_j = μ_j w_j/N` it closes exactly. **The audit's normaliser is correct and round 1's is not.**
But the trade-off is not free and is nowhere stated:

| leg | status quo | **T1a** | **T1b** | FR-content target `μ_j w_j` | AU-content target | T1a/FR | T1b/AU |
|---|---|---|---|---|---|---|---|
| c | 0.042481 | 0.098359 | 0.117136 | 0.121000 | 0.093940 | **0.813** | **1.247** |
| ib_nm | 0.047705 | 0.026847 | 0.029012 | 0.031849 | 0.024669 | 0.843 | 1.176 |
| ib_m | 0.007984 | 0.004036 | 0.005511 | 0.004750 | 0.004750 | 0.850 | 1.160 |
| ih | 0.035190 | 0.008241 | 0.015784 | 0.009720 | 0.013578 | 0.848 | 1.162 |
| g | 0.023265 | 0.019003 | 0.013912 | 0.023000 | 0.011140 | 0.826 | 1.249 |
| x | 0.073795 | 0.073513 | 0.048645 | 0.087750 | 0.040275 | 0.838 | 1.208 |
| **TOTAL** | 0.230420 | **0.230000** | **0.230000** | **0.278069** | **0.188352** | | |

pp of GDP per +1% of the leg's own volume `[stated, computed]`. Read the last two columns:

* After T1a **every** non-energy leg leaks a uniform `w_m·w_m_ne/N = 0.8497` of its content-implied
  value; energy legs leak `w_m·w_m_e/N_e = 0.5495`, which is why consumption (the most
  energy-intensive leg) sits lowest at 0.813.
* The residual is **D2 reappearing as a level error**: French contents on Australian expenditure
  weights imply an import share of **27.8% of GDP**; Australia's is 23%; AU's own contents imply
  **18.8%**. The self-normalisation absorbs a ±20% frame inconsistency into a single scalar.
* Therefore **T1b does not fix the level — it inverts its sign.** T1b's consumption leakage is
  **1.247×** AU's own content-implied value. The audit's headline *"the linearisation delivers 74.8%
  of the total consumption correction"* is measured against a target that overshoots by a quarter.
  Against the FR-content target the honest statement is: status quo **35.1%**, T1a **81.3%**.

**Required changes.** (a) State the normaliser as a choice between two *incompatible* targets —
GDP-E closure vs content-consistent leakage — and record the −2.714% closure error the alternative
causes; that is the argument that settles it, and it is much stronger than "the source does it this
way". (b) Publish the `0.8497 / 0.5495` residual and say that it is the object `sd_gap` measures, so
the delivery is bounded a priori. (c) Re-express "74.8%" against the FR-content target, or drop the
fraction and quote both levels. (d) §5.5 may keep trigger 4's deletion, but the retained diagnostic
(`Σ w_j μ_j` vs `w_m`) should be relabelled: it is not a test of the source, it is the
**frame-consistency residual of the AUSPAC fix**, and it does not go to zero under either tier.

*Corroborating, weak:* `omega_pc = 0.2162` is within 1.8% of `μ^FR_c + μ^{FR,e}_c = 0.220`
`[inferred]`. Consistent with the T3-6 suspicion that `omega_pc` is a wp1044 import rather than an
ABS derivation (AU I-O gives 0.1708). One line in T3-6; not evidence on its own.

---

## 5. R-5 — the "both twins" trigger, rebuilt on the closure identity

The audit's strictest stop condition is argued from the aggregate elasticity (`1.001828 → 0.952826`,
"worse"). That is an appeal to the aggregate the same document calls an accident, and a reader can
answer "but the non-energy block — 95% of imports — becomes exactly right". The rigorous version:

```
Σ_j w_j − w_m = 0.55 + 0.13 + 0.06 + 0.20 + 0.04 + 0.25 − 0.23 = 1.000000     [stated, computed]
```

so under a uniform +1% in every demand component the expenditure identity closes **iff** the import
elasticity is exactly 1:

| configuration | import elasticity | `Δln_Q_E` | identity error |
|---|---|---|---|
| status quo | 1.001828 | +0.999580 | **−0.042%** |
| non-energy fixed alone | 0.952826 | +1.010850 | **+1.085%** |
| both twins fixed | 1.000000 | +1.000000 | **0.000%** |
| `κ = μw/w_m` (content normaliser) | 1.118000 | +0.972860 | −2.714% |

This is the expenditure-side twin of the `S = w_qn_nm` closure the head commit installed on the VA
side (`:1599-1606`); it is the reason the fix must be *exactly* normalised rather than approximately;
and it is a better Check-H label than "normalisation invariant of the wp1044 level index" — the
invariant **does** have an accounting referent in AUSPAC even though it has none in wp1044. It also
disposes of the `μw/w_m` alternative in one line.

**Record the cost of honouring the trigger the wrong way.** NE-only delivers **86.0%** of T1a's
consumption correction (`0.090510` vs `0.098359` against `0.042481`) `[stated, computed]`. So "do
nothing if the energy twin cannot move" forgoes 86% of the benefit to avoid a 1.085% identity error.
That is still the right call — the energy twin needs **no data** to re-linearise, so the trigger is
free to honour — but the memo should say *why it is cheap* rather than implying NE-only is worthless.

---

## 6. R-1 — the transmission path is not the one §5.3 uses

This is the finding I did not expect to make, and it is blocking.

**Traced from the model** `[stated]`. `iad → dln_m_ne (:3350) → dln_m (:3309)`. Readers of `dln_m`:

| reader | line | status |
|---|---|---|
| `yhat_dom` | 3456 | feeds **only** `yhat_nm` (`:2398`) |
| `ln_Q_E` | 3476 | report-only (`:3458`, `:3469`) → `yhat_E` → `sd_gap` |
| `ln_Q_div` | 3490 | report-only |
| `ln_m_level` | 3194 | nominal reporting (`ln_MN`, `tbn_gdp`) |

and `yhat_nm`'s live readers are `h_pac_pQ_nm_var_yhat_nm_lag_1*yhat_nm(-1)` (`:2313`),
`h_pac_n_nm_var_yhat_nm_lag_1*yhat_nm(-1)` (`:2360`) and `v_gap` (`:3032`) — all **lagged**, all in
the belief/expectation layer. **`ln_Q` is built bottom-up from VA** (`:2774-2777`), and the live
market VA gap `dln_Q_nm_dem` (`:3522`) has **no import leg at all** — its own comment says so at
`:3510`: *"m_i = MARKET VA content per $; no `-w_m` import leg (netted inside `m_i`)"*.

Therefore:

* **`yhat_au` contains no `−w_m·dln_m` term.** §5.3's *"so `−w_m·dln_m` cushions GDP and the `eps_i`
  trough gets shallower"* describes `ln_Q_E`, which is report-only, not `ln_Q`. The pinned
  `−0.377% @Q8` is `yhat_au` (`CURRENT_IRF_PINS.txt:9`) `[stated]`. The `+0.034 pp` / "~9% shallower"
  arithmetic therefore has no mechanism and must be **withdrawn**, not softened with `[inferred]`.
* **The two channels that do exist**: (i) `dln_m → yhat_dom → yhat_nm(-1) →` the two frozen `h_pac`
  vectors — which force the **VA-price** and **employment** equations, not demand — plus `v_gap(-1)`;
  and (ii) `m_ne_gap`/`m_e_gap → tb_gap (:3223) → nfa_gdp (:3230) → s_gap` through the live
  `−alpha_s_nfa·(nfa_gdp(-1) − nfa_bar(-1))` FEER stabiliser, `alpha_s_nfa = 0.002` `[stated]`. Both
  are indirect and lagged, and the sign of the net effect on `yhat_au` is **not** determinable by the
  audit's one-line argument: a cushioned `yhat_nm` *raises* the expectation forcing in the price and
  employment blocks.
* **Document consequences.** §5.3's "IRF cost — first-order, stated up front" is neither first-order
  nor the stated mechanism. §5.5 trigger 3 (`|Δ|/0.377 > 0.15`) remains a fine empirical tripwire but
  its rationale must be rewritten: it is a belief-layer perturbation test, not an accounting offset.
* **Risk consequence — this one cuts the audit's way.** Channel (ii) runs into `s_gap`, i.e. into the
  FX/UIP block, and the HYBRID root `check_bk.m:92-108` guards is the `beta_uip` jumper. So there is
  a concrete, nameable mechanism by which a `w_iad_*` change can displace that root. That is better
  than a generic "BK gamble" and gives Phase 3 something specific to watch; name it in stop
  condition 1 and in the Phase-3 criteria.
* **Delivery consequence — also the audit's way.** `sd_gap = yhat_E − yhat_au` (`:3496`), `yhat_E`
  reads `−w_m·dln_m` **directly** and `yhat_au` does not. So the correction lands close to
  one-for-one on the target and only second-order on the pins. That is a *better* story than §5.3
  tells, and the audit should tell it.

---

## 7. R-3 — the energy `κ` vector is inconsistent with its own twin

The audit publishes `N_iad_e = 0.0209289000` and
`c 0.709545, ib 0.043481, ih 0.002867, g 0.086005, x 0.167233`. I reproduce it exactly — and the way
it reproduces is the defect `[stated, computed]`:

```
N_iad_e (as published)  = 0.027·w_c + 0.007·w_ib·(1−w_ib_m) + 0.001·w_ih + 0.009·w_gc + 0.014·w_x
                        = 0.0209289000
N_iad_e (consistent)    = same, with mu^e_ib_nm = (0.007 − w_ib_m·0)/(1−w_ib_m) = 0.0088608
                        = 0.0211200000
```

The non-energy twin **restates** `μ_ib_nm` so that
`μ_ib_nm·w_ib(1−w_ib_m) + μ_ib_m·w_ib·w_ib_m` reproduces `μ_ib·w_ib` exactly (the audit's own item-5
ruling, which I verified in §1.2). The energy twin applies wp1044's `μ^e_ib = 0.007` to the
**non-mining bracket only**, with no add-back — so the energy import content of business investment
silently becomes `0.007·0.79 = 0.00553`, **21.0% of it written off** rather than reallocated to the
non-mining part. Effect: every energy `κ` is **0.905%** off.

Either restate (`N_iad_e = 0.0211200`, `κ^e_c = 0.703125`, …), or state explicitly that mining capex
is asserted to have *zero* energy import content **and** that the content is destroyed rather than
reallocated — and then justify why the two twins use different rules. As drafted, the block installs
an instance of the defect it is fixing, inside the fixing commit. This is a numbers change, not a
comment change, so it must be settled before §5.2's block is composed.

*(Related, R-10:* T0-d's `iad_e = 0.056530` "(mining recombination included)" — the energy twin has a
strip and no add-back, so there is nothing to recombine. Reword.*)*

---

## 8. R-4 — one more `.mod` site, and it is a falsifiable claim

The T1a equation edit replaces `omega_m_imp` with `s_iad_ne_ibm` at `:3316`. Three comments in the
monolith then assert something false — exactly the "falsifiable claim about the reference graph"
class CLAUDE.md and Check E govern.

**MAIN-SESSION-ONLY. Exact-substring counts verified with `python3 … str.count` against
`dynare/au_pac.mod` at repo-head `98e6558`: all three = 1.**

Fragment A — **count = 1** ✓ (`:1711`)
```
// contribution to exactly zero (only the import leg omega_m_imp*w_ib_m*dln_ib_m in `iad` survived). The 115-product
```
Fragment B — **count = 1** ✓ (`:1720`)
```
// partially offsets; net mining leakage into `iad` stays exactly omega_m_imp, unchanged). NB the sign nets out
```
Fragment C — **count = 1** ✓ (`:3517`)
```
	// offsets -- no double-count, and the `iad` import leg (omega_m_imp*w_ib_m*dln_ib_m) is untouched. dln_ib_m's
```

I am deliberately **not** drafting replacement text — the audit owns T0-b's wording and these must
read consistently with it. The requirement is: after T1a the mining leg is
`s_iad_ne_ibm*w_ib_m*dln_ib_m` with `s_iad_ne_ibm = omega_m_imp*w_ib/N_iad_ne = 0.087968`; the
implied GDP leakage per +1% of `dln_ib_m` goes `0.007984 → 0.004036`, i.e. an **implied import
content of 0.1479 against `omega_m_imp = 0.174`** `[stated, computed]`. So the C4 decomposition
("a mining-capex dollar leaks `omega_m_imp` abroad and `(1−omega_m_imp)·m_ib` to domestic
suppliers") is no longer reproduced jointly by the two blocks, and `phi_mcapex_dom`'s justification
must say so. The status quo is *worse* on this measure — it implies **0.2925**, a 68% over-leak — so
T1a improves it; the comment simply must stop claiming exactness. Check H (d) is unaffected:
`omega_m_imp` keeps its value and `phi_mcapex_dom = (1−omega_m_imp)*m_ib` is untouched
(`check_weight_closure.py:237`) `[stated]`.

---

## 9. R-6 — the `IG` sequencing costs a second battery for numbers already known

Adding the `IG` leg (`μ^FR_ig = 0.205`, `w_gi = 0.04`) takes `N_iad_ne` from `0.2571400000` to
`0.2653400000`, so **every** T1a coefficient rescales by `0.969096`: `κ_c 0.412810 → 0.400053`,
consumption leakage `0.098359 → 0.095571`, new `κ_ig = 0.030904` `[stated, computed]`. The derived
form in §5.2 handles the recomputation automatically (a real virtue), but the *decision* does not:
Phase 3 promotes a vector, runs the full battery and repins; Phase 3′ changes all six numbers again
and repeats. Against `0.000430 = 0.0396% of level` of HYBRID slack and a standing prohibition on a
third widening (`check_bk.m:100`), two BK gambles for one accounting correction is a real cost.

The aggregate closure is **insensitive** to the choice (`Σκ = 1` either way, so §5's identity closes
with or without `IG`) — this is purely a composition decision and can therefore be settled *now*, on
the numbers above. Recommendation: put open question 2 to the human **before** Phase 3 and land one
vector. If it must be split, §5.2 must say that T1a's published `κ` are provisional by −3.090%.

---

## 10. R-7, R-8, R-9 — three smaller items

**R-7 — `b1_m_e`.** `estimate_trade_imports.m:9` and `au_pac.mod:1846` attribute `b1_m_e = 0.38` to
wp1044. Read first-hand, wp1044 Table 3.8.7 gives `β1 = −0.38 (0.06)` on `Δm_NRJ,t−1` in Eq (111)
`[stated, verbatim]`. The EC sign is a convention flip and checks out (`b0_m_e = +0.11` against
`β2 = −0.11`, because `m_e_gap = target − level`); `gamma_m_e = −0.19` matches Eq (110) `β0` exactly;
the omitted `(1−β0−β1)Δȳ` BGP term is coherent in AUSPAC's deviation form. The AR has no such
convention. If it is a transcription slip it is material to the block T1a moves: the cumulative
response of `dln_m_e` to `iad_e` is `1/(1−0.38) = 1.613` as compiled vs `1/(1+0.38) = 0.725` at the
source value — **2.2×**, on the same leg. **Do not fix it in this pass and do not bundle it**: it is
an estimation change of its own and would make an eigenvalue move un-attributable. Report as a
Tier-3 Leg-E item alongside the four unsourced attributions at `:145-148` — which I confirm
independently: Tables 3.8.4/3.8.5 give `4.70 / 1.05 / 0.56` and `−0.12`, and there is no `0.06`,
`1.5`, `−0.4` or `0.23` anywhere in the import block.

*Bonus for T0-c:* wp1044's own non-energy relative-price elasticity is `β1 = 1.05` with **s.e. 1.16**
— insignificant in France too `[stated]`. It is a different regressor (`p_X − p_MO`, not the RER) so
it cannot be quoted as a value for `gamma_m_ne`, but it is a clean corroboration of T0-c's
*conclusion* that the compiled `−0.40` is a calibration and not a measurement.

**R-8 — T1b's frame.** `io_import_content_derive.py` reads a single `P6` imports row, so the AU
contents (`μ_c = 0.1708`, …) are **total** import content. T1b installs them in the **non-energy**
twin while the French energy twin (`0.027` on consumption) stays live, so the model's total
consumption content would become `0.1708 + 0.027 = 0.1978` — energy counted twice. The audit records
"the workbook cannot split energy" as a reason the *energy* twin cannot be re-based; it is equally a
reason the *non-energy* twin cannot be re-based from that source without a split. Add to §2.4 and to
the Tier-1b preconditions.

**R-9 — the `D4` collision.** §1.7 ends *"There is no missing `×100`. D4 does not exist."* The brief,
`IAD_MEMO.md` and the register use **D4** for the demeaned/raw `iad_data` defect, which the audit
itself adopts as the root defect at §3.3. The §1.7 list is already lettered A/B/C/D — drop the
numeral before the register entry is appended, or the register will carry a sentence that denies its
own finding.

---

## 11. WHAT SURVIVED

I pushed hardest on D1's form (five rescues, §3), on the `×100` family (re-derived from the model's
own visible bridges rather than from a comment, §2), and on the normaliser (§4, where I expected to
find the audit's choice wrong and instead found it right and under-argued). The following stand, and
stand independently of me:

* **D1 = BUG.** Level-index-vs-growth-sum. Confirmed against `references/FR-BDF-update.pdf`
  Eqs (106)/(108)/(109), Table 3.8.1's volume definitions and Table 3.8.4's free `β0`, all read
  first-hand. Immune to `omega_pc`, to `w_m` and to the AU-vs-FR content dispute, because the
  distortion factor `N/w_j` is `μ`-free.
* **D2 = BUG**, and the deferral of Tier 1b is right — reinforced by R-8, not weakened.
* **D3 = BUG**, and "the root defect of the *evidence about* the block, not of the block" is the
  correct framing. I verified the D4 mechanism first-hand from the artefacts, not from the audit:
  `estimation_meta.mat` `demean_values.dln_c_mean = 0.7596257227`, `dln_ib_mean = 1.2429650307`;
  `estimation_data.mat` `dln_c` and `dln_ib` both have sample mean `0.00000000` over n = 132;
  `dln_ih`/`dln_g`/`dln_x` are **absent from that file entirely** and reach the estimator raw
  `[stated]`. `iad_data` is a three-basis object.
* **The de-drifting asymmetry the brief asked about is real and is worse than "the estimator uses
  raw `dln_c`".** The model de-drifts all five legs by the **same** constant
  (`g_c = g_ib = g_ih = g_g = g_x = g_y = 0.75`); the estimator de-drifts `c`/`ib` by their **own
  sample means** and `ih`/`g`/`x` **not at all**. And the two conventions cannot be reconciled by
  cleaning the estimator alone: the model's `g_ib = 0.75 %/q` is a BGP imposition the data reject at
  `dln_ib_mean = 1.243 %/q` `[stated]`. Any future re-estimation of this block must choose, and
  disclose, which drift it removes.
* **The mining netting is exact** (identity at `:1722`; `dln_ib_m` SS = 0 at `:2562`), the model side
  of `iad` carries zero trend by construction, and the distortion factor is uniform across both `ib`
  legs. A genuine "not a bug", called correctly.
* **Every published number reproduces** (§2) — `1.001828`, `0.952826`, `0.2571400000`, the whole `κ`
  vector, the leakage table, "74.8%" as arithmetic — and all six exact-substring counts are 1,
  verified independently.
* **`beta_m_ne = 1.00 (imposed)` gets no edit** — correct, and it is the source's own BGP
  restriction, quoted verbatim.
* **T1a needs no AU data.** The `μ_ih` deadlock genuinely does not touch it.
* **"No new graph edge"** — verified: `w_iad_*` appear only at the declarations `:579-588`, the
  assignments `:1822-1832` and the two equations `:3316`/`:3320`, and the T1a edit reads the same
  variables `[stated]`.
* **Tier 2 stays withdrawn and `:1834` stays unedited.** Nothing in my lens disturbs either.

---

## 12. Verdict

**REVISE.** D1/D2/D3 survive an adversarial dimensional attack — I could not break any of them, and
D1 is stronger than the audit claims once the GDP-E closure identity is stated (§5). But:

* **R-1** must be fixed before the memo or the register entry is written: the promotion-facing
  document explains the fix's cost through a term that is not in the equation the pin measures.
* **R-3** must be fixed before the Tier-1a block is composed: the energy vector as published is
  0.905% wrong and internally inconsistent with its own twin.
* **R-4** must move in the same commit as the equation edit: three `.mod` comments become false.
* **R-2** must be disclosed before the delivery claim is quoted anywhere.

R-5…R-10 are recommended; none blocks. **Do not apply Tier 1a until R-3 and R-4 are folded into the
block and Phase 2 (register §1.-4) exists.** That precondition is unchanged, and I have nothing to
add to it except the specific channel — `m_gap → tb_gap → nfa_gdp → s_gap`, §6 — that makes it a live
rather than a theoretical worry.
