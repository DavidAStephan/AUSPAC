<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 (SKELETON — stamped pre-run; RESTAMP after any .mod pass) -->

# `w_iad_*` content-vs-share — results memo

**Status:** {{TO-FILL: PHASE-0 MEASURED ONLY / TIER-0 LANDED / TIER-1a ADOPTED / TIER-1a REVERTED (stop condition #N)}}
· audit of record: **`IAD_AUDIT_v2.md`** (this folder) — supersedes `IAD_AUDIT.md` in full (three
adversarial round-2 reviews: `REVIEW_dimensions.md`, `REVIEW_econometrics.md`,
`REVIEW_provenance-data.md`, all disposed of at v2 §1) · run date {{TO-FILL}} · committed
{{TO-FILL: sha or "tree left dirty"}}

> **Do not populate any cell below from memory, from `IAD_AUDIT_v2.md`'s worked arithmetic, or from
> a previous session's report.** Every `{{TO-FILL}}` is an instruction to read one specific
> artifact, named in the row. If the artifact does not exist, write `NOT RUN` — never a plausible
> number. Pre-filled figures marked *(designer, pre-run)* come from `model_facts.py` values at the
> stamp above via `iad_weight_algebra.py` and are `[stated, computed]`; they are the **comparators**,
> not results.
>
> ⚠ **This memo was rewritten 2026-08-04 (second pass) against `IAD_AUDIT_v2.md`.** The first
> 2026-08-04 rewrite (against `IAD_AUDIT.md`, now itself superseded) carried **six items** that a
> second round of adversarial review overturned and that this rewrite corrects throughout: the
> **"74.8%" consumption-correction headline** (retired — it was measured against a T1b target that
> itself overshoots; the honest read is **35.1% → 82.1%** of the FR-content target); the **`μ_x`
> pairing** (the `2.09×` export-content ratio belongs to `μ_x = 0.1611`, the re-exports-included
> like-for-like comparator, not `0.1396`); the **IRF-cost mechanism** (WITHDRAWN in full — there is
> no `−w_m·dln_m` term anywhere in `yhat_au`, so "imports cushion the trough" is not this model's
> wiring; the two real channels are a belief-layer path and the `alpha_s_nfa` FEER path, see §7);
> the **γ point-estimate column** (`−0.317, t 1.81` is WITHDRAWN — replicated by no alignment tried
> by any of four independent hands; the reproducible number is `−0.5408, t +3.19`, and even that is
> **not quotable as a point estimate**, only as a direction); the **D4 framing** (the file's own
> §1.7 candidate — "missing `×100` on the RER legs" — is **NOT** what "D4" means; that candidate is
> relettered **Rescue D-units** below, REFUTED, and the numeral **D4** is reserved, per the audit's
> own R-9 ruling, for the half-demeaned `iad_data` construction defect, which is real but
> **provably zero parameter footprint** in every trend-inclusive specification — see §4); and the
> **`N_iad_ne` value** (`0.2571400000`, which mixed two different readings of `μ_ib` across the two
> twins, is replaced by **RULE-NM**'s `0.2543554000` — see §3). **Do not restore any of the six.**
> The original 2026-08-03 skeleton's still-earlier errors (`0.118910`, the `Σ w_j μ_j` vs `w_m`
> trigger, `β̂ = 0.9828`, "Tier 2 live", ADF cv −3.43) also remain struck.

---

## 1. Verdicts as adjudicated

| defect | verdict (`IAD_AUDIT_v2.md` §0) | what the run can say | evidence |
|---|---|---|---|
| **D1** content-vs-share | **BUG — accounting, source-confirmed.** wp1044 Eq (106) builds a **level index** `D_MO = Σ_j μ_j D_j`, log-differenced at Eq (109); the effective growth coefficient is the self-normalising share `μ_j D_j / Σ_k μ_k D_k`. `au_pac.mod:3316` applies `μ_j` **directly to growth rates**. Needs no appeal to `omega_pc`, `w_m`, or any exhaustiveness identity. | **Nothing.** D1 is an accounting question settled against the primary source; the estimator has no power to adjudicate it (β and γ are unidentified in every specification, §4.4). The run measures *consequences* (leakage, closure, `sd_gap`), not the verdict. | `references/FR-BDF-update.pdf` pp. 82-83 `[stated, verbatim]`; `IAD_AUDIT_v2.md` §2 |
| **D2** foreign provenance | **BUG (verdict); fix DEFERRED.** The five values are wp1044 Eq (106) verbatim minus `IG`; six prose lines in four files falsely say "scaled to AU"/"AU I-O". AU contents ARE now derivable in-repo, **including the energy split** (item 11, previously wrongly said impossible) — but `μ_ih` is still not (institutional-sector GFCF columns only), there is no tracked artefact, and re-basing buys ~18% more of the correction while moving five more legs. | {{TO-FILL: `data/import_content_au.csv`, run-produced — the artefact this defers on}} | `au_pac.mod:1822-1832`; `references/wp736.pdf` Eqs (72)/(73) (all five values differ, dating the transcription to the 2026 update); `IAD_AUDIT_v2.md` §3 |
| **D3** estimator mis-specification | **BUG — of the *evidence about* the block, not of the block itself.** Real, and worse than either the brief or the first-pass audit said. `β` and `γ` cannot be estimated on this data **at all** — `ln_m`/`ln_d_iad` are not cointegrated in any specification tried (Step-2 ECM `t` on `z(-1)` = −1.98 vs a Banerjee/MacKinnon 5% cv ≈ −3.5…−3.8). It contaminates **no compiled parameter's value**, only provenance comments. The `÷100` and the TWI sign flip are D3's genuine, surviving contribution. | {{TO-FILL: does the run reproduce `corr(ln_d_iad,t)=0.9337`, the HP-absorption ≈1.66 refutation, and the non-cointegration verdict?}} | `IAD_AUDIT_v2.md` §4 |
| **D4** demeaned/raw mixing in `iad_data` | **REAL construction defect — but NOT the root, and with a provably ZERO parameter footprint** in every trend-inclusive or HP specification. `iad_raw(t) − iad(t) = 0.489666 %/q` for **every** `t` (sd of the difference 2.7e-16) ⇒ cumulated it is **exactly** a linear trend, exactly collinear with `[1,t]`. Only `δ` moves (by exactly `β̂ × 0.489666`); γ, β, `b0`, `b1`, every ADF verdict are numerically **identical** with and without the correction wherever a trend is in the specification. `IAD_AUDIT.md` §3.3's "the root defect" is **WRONG and withdrawn**; its real footprint is confined to (a) one narrative number (the "3.8%/yr" penetration claim, corrected to 1.91%/yr and to exactly 0.00%/q in the model's own basis) and (b) no-trend specifications only (the model's own case: β̂ 3.16→1.54, γ −0.191→−0.447). | {{TO-FILL: does the run's D4 invariance table (γ/β/b0/b1 identical across as-coded/corrected/model-basis, trend-inclusive) reproduce?}} | `dynare/estimation_meta.mat` `meta.demean_values`; `dynare/estimation_data.mat`; `IAD_AUDIT_v2.md` §5 |
| *Rescue D-units* (candidate, **not** "D4" — relettered per `IAD_AUDIT_v2.md` §1 item 21, `au_pac.mod:1821`'s AUDIT L7 §2.6) — missing `×100` bridge on the RER leg | **REFUTED — three times now, independently, most recently from the model's own visible bridges.** `:2942` (`kappa_spill*share_n_m*(100*(dln_ib_m − dln_k_m))`), `:2558` (`b3_ibm*(dln_pcom/100)`), `:3342`'s own `s_bar/100` all show the `100×` bridge lives at the point of use elsewhere in the block; `ln_d_iad_ne` is FRACTION class and `gamma_m_ne = −0.40` **is** an elasticity of 0.40. **Do not chase a third time.** | n/a, no run required. | `au_pac.mod:2942,2558,3342`; `IAD_AUDIT_v2.md` §2.6 Rescue D-units |

⚠ **`s_gap` is FRACTION class, not PERCENT** (`s_gap_proxy` measured this pass: sd 0.05652, max\|·\|
0.21356). A units rule that lists it PERCENT is itself wrong and inverts every reading in §4.

**Standing rulings this run may NOT overturn:** `beta_m_ne = 1.00 (imposed)` — β is unidentified in
every specification and it is wp1044's own BGP restriction (`:1834` gets no edit — T0-c is a
comment-only correction of the *stated reason*, not the value or the conclusion).
`gamma_m_ne = -0.40` stays CALIBRATED-DISCLOSED, now framed as a **stability-motivated conservative
floor**, not "AU can't identify it" — **Tier 2 (`→ −0.55`) stays WITHDRAWN**, not merely deferred.

---

## 2. The AU import-content vector — **Tier 1b only**

⚠ **Tier 1a needs none of this.** The wp1044 linearisation uses the source's own `μ` and the model's
own `w_j`; `μ_ih` never enters (§3, `s_iad_ne_ibm` and `κ_ih` below). This section is for the
deferred Tier 1b and for the artefact.

Source: `data/import_content_au.csv`, derived from `data/io_tables_australia.xlsx` via the
`M_hat·L·f_j` construction (`io_import_content_derive.py`, ported to MATLAB per §7.2, **guarding
`x > 0` explicitly** — P-5.4). A2/A3 asserts must have passed for any of it to be usable.

**Pre-run comparators, `[stated, computed]` this pass (`REVIEW_provenance` §4.1 + independent
re-derivation from `data/io_tables_australia.xlsx` with `openpyxl`):**

| j | derived **total** `μ_j` | derived **energy** `μ^e_j` | derived **non-energy** = total−energy | model's own value | provenance flag |
|---|---|---|---|---|---|
| c  | 0.1708 | 0.0029 | 0.1679 | `omega_pc = 0.2162` — **ORPHAN: no source reproduces the compiled value; four documents quote 0.23 instead**, `[unverified]` | IO-DERIVED |
| g  | 0.0557 | 0.0014 | 0.0543 | — | IO-DERIVED |
| GFCF, priv | 0.2263 | 0.0032 | 0.2231 | `1 − omega_pib = 0.322` — **removed from v2 entirely; a price-frame deflator residual, not a content, `[inferred]`. Do not use.** | IO-DERIVED |
| GFCF, govt | 0.1968 | 0.0036 | 0.1932 | — | IO-DERIVED |
| ih (dwellings) | — | — | — | — | **BLOCKER, unchanged: `io_tables_australia.xlsx` splits GFCF by INSTITUTIONAL SECTOR (private 457,042 / public corp 41,224 / general govt 108,042), not by asset type ⇒ `μ_ih` is not separable. Trigger 6 fires against Tier 1b.** `PROXY — GFCF TOTAL; ASSET SPLIT UNAVAILABLE` in the CSV. |
| x (excl. re-exports) | 0.1396 | 0.0163 | 0.1233 | — | IO-DERIVED |
| **x (incl. re-exports)** | **0.1611** | — | — | — | **the LIKE-FOR-LIKE wp1044 comparator** — wp1044 states its weights assume imports can be directly re-exported. The `2.09×` French/AU export-content ratio belongs HERE (`0.337/0.1611`), not to 0.1396 (`0.337/0.1396 = 2.41×` — the earlier pairing is withdrawn, `IAD_AUDIT_v2.md` §1 item 16). |
| mining | — | — | — | `omega_m_imp = 0.174` — **CALIBRATED, no reproducing artefact**. Sits **below** the AU private-GFCF content (0.2263), corroborating rather than contradicting the model's own routing. | MODEL |

**Energy split provenance, `[stated, computed]` this pass:** `data/io_tables_australia.xlsx` Table 2,
row 127 = `P6`, indexed **by product**; total over 115 products = **589,795**; IOIG codes
601/701/1701 (energy products) carry **65,914 = 11.18%** of the total. This directly refutes the
`.mod`'s `:1842` comment "no AU split" (item 11) and lets the T1b non-energy contents be formed as
`total − energy` above (repairing the double-counting objection at item 20/R-8).

**Reported diagnostic only:** `Σ_j w_j·μ_j` — **NOT a test and no trigger hangs on it.** wp1044's
index is defined only up to scale (Eq 108 carries a free `β0 = 4.70`), so the source never asserts
`Σ_j μ_j D_j = M`. Any "+N% FAILED" framing of this quantity is struck.

**A2 reproduction of `io_bridge_coefficients.csv`:** `w_nm_c` {{TO-FILL}}, `m_c` {{TO-FILL}},
`m_ib` {{TO-FILL}}, `n_c` {{TO-FILL}}, `w_qn_m` {{TO-FILL}} — max abs deviation {{TO-FILL}}
(assert `<1e-6`: {{TO-FILL: PASS/FAIL}}). Self-validation: `leak_C` should reproduce the committed
`w_nm_m = 0.171851`: {{TO-FILL}}.

**A3 frame residuals (REPORT only, not asserted except for `C`):** `va_j + μ_j + tax_j = 1` closes
to `<0.0011` for **`C` only**; `G`/`GFCF`/`X` residuals measured this pass: **0.052 / 0.058 / 0.030**
— single-year (2021-22) nominal basic-price I-O against chain-volume expenditure shares over
1993–2026 does not close exactly outside `C`. This is the second of Tier 1b's three disqualifying
reasons (frame); the third is provenance — `DATA_DICTIONARY.md`'s citation for the *existing* I-O
weights is a **deleted `.py` file** (`build_io_bridge.py`, ten dead citations across four files,
item 15).

---

## 3. Basis comparison (Phase 0 headline)

Sample: {{TO-FILL: YYYYQq–YYYYQq}}, `N = {{TO-FILL}}` — **identical across all bases**
(A5: {{TO-FILL: PASS/FAIL — but if a `dln_ib_m` series shortens the union mask, REPORT and
continue; A5 must NOT abort the run, E-5.3}}). ⚠ **Three live vintages exist in this folder**
(volumes to 2025Q4 in `trade_price_data.mat`'s volume block, TWI to 2026Q2 in its price block,
`data/model_data_quarterly.csv`'s `A2304114F` now to 2026Q1). No assert may compare across them;
report which one this run used.

**RULE-NM, adopted (`IAD_AUDIT_v2.md` §2.4, §1 item 3 — the one place two round-2 reviewers directly
disagreed, adjudicated for RULE-NM):** wp1044's `μ_ib = 0.276` is read as France's **non-mining**
business-investment content — France's `I_B` is essentially all non-mining, and AUSPAC already has
an independent AU mining content (`omega_m_imp`) — rather than restated as an AU aggregate. This is
the model's own reading (`au_pac.mod:3313`: *"strip it from the generic `dln_ib` term and route the
sole mining channel via `omega_m_imp`"*) and needs no restatement identity. Under RULE-NM:

```
N_iad_ne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x
         = 0.2543554000                                              [was 0.2571400000 — WITHDRAWN, mixed RULE-AGG/RULE-NM]
N_iad_e  = mue_c*w_c + mue_ib*w_ib*(1-w_ib_m) + mue_ih*w_ih + mue_g*w_gc + mue_x*w_x
         = 0.0209289000                                              [unchanged across both rules]
```

Diagnostic that the mixed (pre-v2) vector was wrong: under it the `ib_nm` leg alone sat at **0.9272**
of its content-implied target while every other leg sat at 0.813–0.850; under RULE-NM all six legs
sit at **0.821–0.859** — the uniform normaliser factor plus the energy mix, as they must.

| basis | `Σκ` recombined | coef on `dln_c` inside `w_m·dln_m` | Step-2 `b0` (t) | `b1` (t) | `R²` | ADF(z) | `sd(resid)` FRACTION |
|---|---|---|---|---|---|---|---|
| (a1) status quo, estimator-faithful | **1.001828** *(pre-run)* | **0.042481** *(pre-run)* | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| (a2) status quo, model-faithful (de-drifted, no double-subtraction) | 1.001828 | 0.042481 | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| **(c-FR / T1a) wp1044 linearisation, RULE-NM — PROMOTION CANDIDATE** | **1.000000000000** *(pre-run)* | **0.099346** *(pre-run)* | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| (c′) SEVEN-LEG, + the `dln_ig` leg (Tier 1a′) | 1.000000000000 | {{TO-FILL — every `κ` rescales by 0.968768}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| (b) `κ = μw/w_m` — **DIAGNOSTIC ONLY, not a basis** | 1.105893 | {{TO-FILL}} | n/a | n/a | n/a | n/a | n/a |
| **(c-AU / T1b) + AU re-based `μ`, total−energy split — report-only, DEFERRED** | 1.000000000000 | 0.114650 *(pre-run, R-8-corrected)* | n/a | n/a | n/a | n/a | n/a |
| **spec (e) — MODEL BASIS** (five legs demeaned by own sample means after restoring `meta.demean_values`, cumulated; `ln_m` HP1600-detrended; no trend; the ONLY spec that can move a compiled number) | n/a | n/a | **0.1100 (t −3.48)** *(pre-run)* | **0.0812** *(pre-run)* | {{TO-FILL}} | −0.95 *(pre-run)* | {{TO-FILL}} |

⚠ **A better `R²` is NOT a promotion criterion and a worse one is NOT a stop condition.** The
estimator has no power over β or γ (§4). These columns are descriptive. **Bases (b), (c′) and
(c-AU) are printed but NOT regressed** (E-5.4) — six descriptive fits on a non-cointegrated system
add nothing.

**Per-leg leakage inside `w_m·dln_m`, `[stated, computed]` pre-run under RULE-NM** — the object
entering `ln_Q_E` at `:3476`:

| leg | status quo `μ_j` | **T1a `κ_j`** | status quo leakage | **T1a leakage** | T1a/sq | FR-content target `(μ_j+μ^e_j)·w_j` | sq / target | **T1a / target** |
|---|---|---|---|---|---|---|---|---|
| c | 0.193 | **0.417329** | 0.042481 | **0.099346** | 2.34× | 0.121000 | **35.1%** | **82.1%** |
| ib (generic, non-mining) | 0.276 | **0.141062** | 0.047705 | 0.024745 | 0.52× | 0.029064 | 164.1% | 85.1% |
| ib (mining, `s_iad_ne_ibm`) | 0.174 (`omega_m_imp`) | **0.088931** | 0.007984 | 0.004081 | 0.51× | 0.004750 | 168.1% | 85.9% |
| ih | 0.161 | **0.037978** | 0.035190 | 0.008331 | **0.24×** | 0.009720 | 362.0% | 85.7% |
| g | 0.106 | **0.083348** | 0.023265 | 0.019201 | 0.83× | 0.023000 | 101.2% | 83.5% |
| x | 0.337 | **0.331229** | 0.073795 | 0.074297 | **1.01×** (≈ unchanged) | 0.087750 | 84.1% | 84.7% |
| — run reproduces? | | | | | | | | {{TO-FILL, per leg}} |

Energy twin, same construction (unchanged in shape by RULE-NM): `κ^e = (c 0.709545, ib 0.043481,
ih 0.002867, g 0.086005, x 0.167233)`, recombined **1.000000000000**. T1b energy, report-only:
`(0.246498, 0.064290, 0.029672, 0.043272, 0.629768)`, `N_e = 0.0064706`.

**Read the last column, not the 74.8%-shaped one.** After T1a every non-energy leg leaks a uniform
`w_m·w_m_ne/N_iad_ne = 0.859034` of its content-implied value and every energy leg
`w_m·w_m_e/N_iad_e = 0.549479`; the 0.821–0.859 per-leg spread is only the energy mix. **That
residual IS the object `sd_gap` measures — delivery is bounded a priori, not a shortfall to chase.**
The pre-v2 "74.8% of the total consumption correction" headline was measured against a T1b target
that itself overshoots (single-year nominal basic-price frame) and is **retired**. `T1b` would move
consumption leakage a further **18.1%** of the way (`0.099346 → 0.114650`) while moving five more
legs — that is Tier 1b's entire, deferred, delivery.

**⚠ The sequencing constraint — check this before anything else.** Status quo: non-energy
`1.051580`, energy `0.056530` (**17.69× under-response** against an imposed `beta_m_e = 1.00`),
aggregate `1.001828`. **`Σ_j w_j − w_m = 1.000000` exactly**, so the expenditure identity closes iff
the import elasticity is 1: status quo identity error **−0.042%**; non-energy fixed alone
**+1.085%** — **worse than the status quo**; both twins **0.000%**; `κ = μw/w_m` −2.435%. Both
twins moved in the same commit? {{TO-FILL: YES / NO — if NO, the change must not have landed}}.
**NE-only, if forced, still delivers 86.2%** of the consumption correction (0.091497 vs 0.099346
against 0.042481) — cheap to avoid: the energy twin needs no data to re-linearise.

**Tier 1a′ (`dln_ig` leg) — separate decision, not folded in by default.** wp1044's dropped `IG`
coefficient is 0.205 (its **second-largest**), `dln_ig` is a live model variable at `w_gi = 0.04`.
Adding it rescales **every** `κ` by **0.968768** (e.g. `κ_c` 0.417329 → 0.404296) — a new-variable-
reader change, the exact class that has twice displaced the HYBRID root. **Settle before Phase 3**;
if it lands late, sequence it alone, full battery, separate commit.

---

## 4. D3 — diagnostics

**HP-absorption diagnostic** (`HP1600(ln_m)·100` on `[1, t, ln_d_iad·100]`):
coefficient on `ln_d_iad` = **{{TO-FILL}}** (se {{TO-FILL}}), `R²` = **{{TO-FILL}}**.
**Comparator: four independent replications converge on ≈1.66 (not ≈1.0), `R² ≈ 0.974`
(not > 0.99)** — this pass 1.6635 (se 0.1273, R² 0.9743); others 1.6442 / 1.6778 / 1.6815; ≈3.14
without the trend. This is a **refutation record**: if this run reads ≈1.0 with `R² > 0.99`, the
mechanism `a₂ ≈ b0(β−1)` and `β̂ = 1 + a₂/b₀ = 0.9828 ± 0.0508` are back in play and **§4 must be
re-opened in full**. Verdict: {{TO-FILL}}.

**D4 — the half-demeaned `iad_data`. Real, but NOT the root, and with a provably zero parameter
footprint in every trend-inclusive or HP specification.** `au_pac.mod:3316` de-drifts all five
`iad` legs by the same `g_j` and `dln_ib_m`'s SS is 0, so the model side carries **zero** trend by
construction; the estimator sums **demeaned** `dln_c`/`dln_ib` (from `estimation_data.mat`) with
**raw** `dln_ih`/`dln_g`/`dln_x`.

| quantity | pre-run comparator `[stated, computed]` | this run |
|---|---|---|
| `meta.demean_values.dln_c_mean` | 0.75962572 %/q | {{TO-FILL}} |
| `meta.demean_values.dln_ib_mean` | 1.24296503 %/q | {{TO-FILL}} |
| sample mean of `E.dln_c`, `E.dln_ib` | 0 (both, exactly by construction; measured this pass mean(dln_c) = −2.7e-17) | {{TO-FILL}} |
| `iad_raw(t) − iad(t)` | **0.489666 %/q for EVERY t** (sd of the difference = **2.7e-16**) — exactly a constant, so cumulated it is exactly `[1,t]` | {{TO-FILL}} |
| `R²(ln_d_iad ~ 1, t)`, as-coded / D4-corrected | **0.8718 / 0.9702** — correcting D4 makes the β/δ collinearity WORSE, the opposite of the pre-v2 causation claim | {{TO-FILL}} |
| `corr(ln_d_iad, t)` | 0.9337 | {{TO-FILL}} |

**Invariance table — the load-bearing evidence that D4 is NOT the root** (γ = Step-1 β=1+trend;
`b0`/`b1` = Step-2 ECM; all `[stated, computed]` this pass, must reproduce to confirm §4's verdict):

| statistic | as-coded | D4-corrected | model basis (5/5 demeaned) |
|---|---|---|---|
| Step-1 γ (β=1, +trend) | **−0.5408 (t +3.19)** | **−0.5408 (t +3.19)** — identical | **−0.5408 (t +3.19)** — identical |
| Step-1 `δ` (the ONLY thing D4 moves) | +0.9669 | +0.4772 | +1.4669 |
| Step-2 `b0` / `b1` | **0.0461 / 0.0773** | **0.0461 / 0.0773** — identical | **0.0461 / 0.0773** — identical |
| β free, +trend | **+1.8351 (se 0.1272)** | **+1.8351** — identical | **+1.8351** — identical |
| β free, **no trend** (D4's real footprint, and the model's own case) | **+3.1591** | **+1.5385** | −2.3922 |
| γ, β free, no trend | **−0.1910** | **−0.4472** | −1.3862 |

If any of the "identical" cells differ in the run, **§4 is wrong — re-open it** (the invariance is
proof by construction of the exact-constant-offset property, not an argument).

**What D4 actually is, once measured (not "the root defect"):** (1) a narrative defect — the
"import-penetration: imports outgrow demand 3.8%/yr" claim becomes **1.91%/yr** corrected, and
**exactly 0.00 %/q in the model's own basis** (since `g_m = g_y`); (2) a real footprint confined to
**no-trend specifications**, which is the model's own case since `ln_m_ne_eq` (`:3342`) has no
trend; (3) a live hazard for basis (a2) of this experiment — without the `meta.demean_values`
add-back, subtracting each leg's own sample mean **double-subtracts** on 40% of the vector (assert
A8 exists for exactly this).

**β — the dispersion, not a point estimate.** No specification on this data identifies β; the
purpose of the table is to show *how much* β̂ depends on the detrending choice, spanning
**0.135 → 3.16** this pass alone.

| specification | `β̂` | se | `t(H0: β=1)` | `δ` (%/q) | `R²` | ADF(resid) |
|---|---|---|---|---|---|---|
| β free + trend | {{TO-FILL}} *(comparator +1.8351, se 0.1272)* | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} | −2.28 *(pre-run, const+trend, vs DF 5% ≈ −3.45)* |
| β free, no trend | {{TO-FILL}} *(comparator +3.1591)* | {{TO-FILL}} | {{TO-FILL}} | — | {{TO-FILL}} | {{TO-FILL}} |
| β free, spec (e) MODEL BASIS, HP-detrended | {{TO-FILL}} *(comparator β̂ = +0.1350, b₀ = 0.2884)* | {{TO-FILL}} | {{TO-FILL}} | — | {{TO-FILL}} | −0.95 *(pre-run, model-basis EC term)* |

⚠ **These t-ratios are non-standard** (I(1) residuals; `ln_m`/`ln_d_iad` are not cointegrated in
any form tested). Report them flagged; never quote one as significance. **`beta_m_ne = 1.00
(imposed)` stands either way** — it is wp1044's own BGP restriction, and the strongest reason to
keep it is not "β̂ is dispersed" but that *the cointegrating relation the estimator presupposes is
absent from the data, so β has no sampling interpretation at all.*

**γ — sign and units corrected; NO point estimate is quotable; the pre-v2 column is withdrawn.**

The `results_imports_dl.txt` annotation *"gamma WRONG-SIGNED (+) → AU cannot identify relative
price"* is **FALSE as a reporting matter** — it needed a `÷100` (percent-class LHS on a FRACTION-
class `s_gap_proxy`, `prepare_trade_price_data.m:163`) **and** a sign flip (`s_gap_proxy` up = AUD
**APPRECIATION**; model `s_gap` up = **DEPRECIATION**, `estimate_rer_commodity.m:9-12`; neither
trade estimator applies it). **Corrected, every AU estimate is right-signed.** That retraction
survived every attack in both review rounds and is D3's genuine contribution.

| specification | this-pass reproduction `[stated, computed]` | note |
|---|---|---|
| dl Step-1, β=1, trend, `s_gap` **contemporaneous** (production spec, as `estimate_trade_imports_dl.m:141` codes it) | **−0.5408 (t +3.19)** | reproduces the committed artefact `−0.548 (t 3.26)` to 1.3% |
| + mining-boom ramp | **−0.5558 (t +3.70)** | reproduces committed precovid −0.556 (t 4.11) |
| `s_gap` lagged 1q / 2q | −0.6506 / −0.6084 | **NOT** the source of the withdrawn −0.317 column — tried and does not reproduce it |
| β free + trend | −0.3985 | |
| β free, no trend | −0.1910 | |
| HAC(NW8) on the production spec | **t = +1.58** | insignificant either way |
| current run | {{TO-FILL}} | must be compared against **this table**, never against the withdrawn `IAD_AUDIT.md` `−0.317 (t 1.81)` column |

**⚠ `IAD_AUDIT.md`'s γ column (`−0.317, t 1.81`, "+boom −0.329, t 2.09") is WITHDRAWN in terms.**
Reproduced by **no** alignment tried by four independent hands (this pass, both round-2 reviewers,
the committed artefact all converge on ≈−0.54; the audit's number stands alone). The *cause* of the
discrepancy is **unresolved** `[assumed-absent]`; the *fact* that it is unsupported is settled
3-to-1.

**Cointegration — the test that actually decides.** Step-2 `t` on `z(-1)` = {{TO-FILL}}
*(comparator −1.98, N = 131)* against a **Banerjee/MacKinnon ECM-form 5% cv ≈ −3.5…−3.8**
(⚠ NOT −1.96/−2.89 — `au_pac.mod:1838`'s own cited "t=−2.01" was compared to the wrong critical
value, a newly-identified defect, T0-f): {{TO-FILL: REJECTS / DOES NOT REJECT}}. Comparator **fails
to reject no cointegration**. ADF(4) this pass, `[stated, computed]`: `100·ln_m` (const+trend)
**−2.50**; `ln_d_iad` as-coded (const+trend) **−2.28**; `penratio` (const+trend) **−1.31**;
`ln_d_iad` model basis (const) **−0.95**; `s_gap_proxy` (const) **−4.72, stationary**; DF/ECM 5% cv
as labelled above per row.

**Attenuation — the disclosure that IS supported, and the only one that is.** `ρ(s_gap) = 0.7846`
(half-life 2.4q) against an import half-life ~14q at `b0 = 0.048` gives attenuation factor
`b0ρ/(1−(1−b0)ρ) = 0.1488` (**6.7×**), so the production levels read `−0.5408` implies an
unattenuated ≈ **−3.6**. Unattenuated `a₃/b₀` reads scatter **−0.60 … −6.61** across specifications
this pass (several on statistically meaningless denominators). **Ruling: disclose direction and
attenuation, never an interval.** `−0.15 … −1.68` (pre-v2 memo/register) and `−1.1 … −4.4` (a
reviewer's own range) are **both struck**. What survives: the sign is robustly negative; the
magnitude is not pinned; every unattenuated read this pass is **larger in magnitude than 0.40**.

**Verdict on γ:** {{TO-FILL}}. The only admissible outcome given non-cointegration is
**`gamma_m_ne` stays −0.40, CALIBRATED-DISCLOSED as a stability-motivated conservative floor — not
a midpoint, and never a point estimate** — and **never a repin**. Tier 2 (`→ −0.55`) is **WITHDRAWN**,
not merely deferred: it rested on the now-struck γ column.

**Sign-convention proof:** `corr(s_gap_proxy, dln_pcom)` = {{TO-FILL}} — **printed as context only,
never asserted**; its sign flips under an alignment error (one reviewer measured −0.194 under a
different alignment against an implied +0.23), so it cannot guard anything. Units precondition
(`max|s_gap_proxy| < 0.5`, `std < 0.2`): {{TO-FILL: PASS/FAIL}} — comparator this pass **sd
0.05652, max 0.21356**. **If FAIL, every γ above is `100×` wrong and the run is void** (but note A4
cannot catch the error that actually occurred, which was the SIGN, not the scale).

**Model-vs-estimator `iad` gap:** `max|iad_a1 − iad_a2|` = {{TO-FILL}} at {{TO-FILL}};
`corr` = {{TO-FILL}}. Mining split present in a2? {{TO-FILL: YES / OMITTED — no `dln_ib_m` series}}.

**A8 — REPORT, NOT ASSERT (VINTAGE ROW, not a pass/fail).** Basis (a1) `a1` coefficient:
{{TO-FILL}}. **Comparator: the three-way disagreement is now RESOLVED** — one round-2 reviewer
reproduces the tracked artefact's `a1 = −0.2560` exactly and independently excludes `dln_ih`
alignment as a cause; the `−0.2032` replications (the original audit and another reviewer) are the
**deviant** ones. The "two faithful re-implementations disagree" framing is **withdrawn**. Separately:
`results_imports.txt` was run at N=126 (Step-1 N=131); `trade_price_data.mat` is mixed-vintage
(volumes 2025Q4, TWI 2026Q2, N=130); `data/model_data_quarterly.csv` now runs `A2304114F` to
2026Q1 (N=132, this pass). **No assert may compare across the three vintages** — record which one
this run used and move on.

---

## 5. I/O hygiene (mandatory, every run)

`git status --porcelain` diff across the Phase-0 run: {{TO-FILL: paste}}.
**Only these may appear:** `data/pac_blocks/iad_basis_experiment.m`,
`data/pac_blocks/results_iad_basis_experiment.{txt,mat}`, `data/import_content_au.csv`.
`dynare/estimation_data.mat` untouched: {{TO-FILL: CONFIRMED (mtime unchanged) / VIOLATED — STOP,
it is gitignored and unrecoverable}}.
`results_imports*.{txt,mat}` untouched: {{TO-FILL}} — **they are the evidence this audit cites;
re-running the old estimators destroys it.** `io_bridge_coefficients.csv` untouched: {{TO-FILL}}.
The hard I/O contract (`IAD_AUDIT_v2.md` §7.4) forbids writing any of: `estimation_data.mat`,
`estimation_meta.mat`, `nairu_bar.mat`, `results_imports*.{txt,mat}`,
`io_bridge_coefficients.csv`, `trade_price_data.mat`, or anything under `dynare/`.

---

## 6. Tier 0 — comment corrections (bit-identical; do these regardless)

**⚠ SEVEN blocks, not four** — v2 added three the pre-v2 memo did not carry (T0-e, T0-f, T0-g). All
fourteen `.mod` exact-substring counts (T0-a…T0-g plus the T1a-C sites, T1a-A/B and the declaration
anchor) were verified this pass at `= 1` in **both** the working tree and `git show
HEAD:dynare/au_pac.mod` (`IAD_AUDIT_v2.md` §8, table). Re-verify before applying.

| block | site | applied? | model bit-identical? |
|---|---|---|---|
| T0-a `:1821-1826` — the declaration, restated against Eq (106)'s level-index frame. **Engages, does not contradict, AUDIT L7** (`research/MODEL_HISTORY_AND_FINDINGS.md:478`) — L7 was right about the nouns ("import-content coefficients, not shares"), wrong about the slot (where wp1044 puts them). | {{TO-FILL}} | {{TO-FILL: `check_bk_var` `max\|eig\|` reproduces the committed value to every digit}} |
| T0-b `:3313-3314` — "Mining capex is import-heavy" is FALSE on the compiled parameters (`omega_m_imp = 0.174 < w_iad_ne_ib = 0.276`, so a shift toward mining LOWERS `iad`); the *netting* itself is correct | {{TO-FILL}} | {{TO-FILL}} |
| T0-c `:1835` — `gamma_m_ne`'s rationale. Retract the stated reason ("AU can't identify it" as caused by a wrong sign — that IS a reporting error, corrected). The retained conclusion is reframed as a **stability-motivated conservative floor**, supported by non-cointegration + attenuation, not by "can't identify". **Do not install a point estimate.** | {{TO-FILL}} | {{TO-FILL}} |
| T0-d `:1827-1832` — the energy weights are wp1044 Eq (107) verbatim minus `CG`; the `dln_g` mapping slip (`w_iad_e_g=0.009` is wp1044's IG column, not its CG column) recorded; same slot defect as the non-energy twin, far larger in relative terms (17.69× under-response) | {{TO-FILL}} | {{TO-FILL}} |
| **T0-e `:1842-1846` — NEW in v2. The energy ECM header's "no AU split" is FALSE (item 11); AND a sign flip: `b1_m_e = +0.38` vs wp1044 Table 3.8.7's `β1 = −0.38`, turning a damping AR(1) term into an amplifying one (cumulative energy response 1.613× vs 0.725× at the source value, a 2.2× swing). Value NOT changed here — a human ruling is a Phase-2 precondition (stop condition 2), must not bundle with the Tier-1a renormalisation commit** | {{TO-FILL}} | {{TO-FILL}} |
| **T0-f `:1838` — NEW in v2. `b0_m_ne`'s cited "t=−2.01" is the Step-2 Banerjee/Boswijk ECM statistic compared to the WRONG critical value (−1.96 instead of ≈−3.5…−3.8); it fails to reject no cointegration. `b0_m_ne` is CALIBRATED-BY-OLS, not "estimated and significant"** | {{TO-FILL}} | {{TO-FILL}} |
| **T0-g `:3318` — NEW in v2. Energy IAD equation comment: the `:3313` non-mining-content reading is deliberate and matches the non-energy twin's structure; records the RULE-NM rationale at the point of use** | {{TO-FILL}} | {{TO-FILL}} |

⚠ **`:1834` (`beta_m_ne`) gets NO EDIT — none of the seven blocks touch it.** Check E
(`check_structural_claims.py`): {{TO-FILL}}. Check G (`check_prose_staleness.py --all`, advisory):
{{TO-FILL: finding count before → after}}.

**Also flagged for the same commit (not a `.mod` edit, a literal-value correction, T3-9):**
`au_pac.mod:1714` states `m_ib (=0.670678,` against a **compiled** `m_ib = 0.660878871958`, and the
pre-v2 audit's own `phi_mcapex_dom = 0.553980` citation was that stale literal carried forward — the
**compiled** value is `0.5458859482373081`. Check-G class.

---

## 7. Tier 1a — adoption (only if the stop conditions clear AND register §1.-4 is done)

**Precondition gate — register §1.-4 root-displacement analysis complete?** {{TO-FILL: YES / NO}}.
**If NO, everything in this section must read `NOT RUN — blocked on §1.-4`.**

**The named displacement mechanism (v2, corrects the withdrawn IRF-cost story below):**
`m_gap → tb_gap (:3223) → nfa_gdp (:3231) → s_gap` through the **live**
`−alpha_s_nfa*(nfa_gdp(-1) − nfa_bar(-1))` FEER term (`alpha_s_nfa = 0.002`, present in **both**
`PVMODE_iuip` branches, `:3197`) — this runs directly into the FX/UIP block, and `check_bk.m:92-108`
guards exactly the `beta_uip` jumper root this channel can move. Name this mechanism in the §1.-4
analysis; a generic "BK gamble" write-up is not sufficient.

> **⚠ WITHDRAWN — do not restore.** The pre-v2 memo's implicit framing (and `IAD_AUDIT.md` §5.3)
> argued the fix would shrink the `eps_i` `yhat_au` trough by ~9% because "imports cushion GDP
> through `−w_m·dln_m`". **There is no such term in `yhat_au`.** Traced this pass, `[stated]`:
> `ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + w_qn_dw*ln_Q_dw +
> iv_gap + w_qn_ag*ln_Q_ag` (`:2778`, no import leg); `yhat_au = ln_Q − ln_QN` (`:2388`);
> `dln_Q_nm_dem` (`:3522`) has no import leg, by its own comment (`:3510`). The complete reader set
> of `dln_m` is `ln_m_level` (`:3194`, nominal reporting only), `yhat_dom` (`:3456`), `ln_Q_E`
> (`:3476`), `ln_Q_div` (`:3490`) — and `yhat_dom`'s only reader is `yhat_nm` (`:2398`), i.e. the
> **non-market VA/employment block**, not aggregate demand. The `+0.034 pp / ~9% shallower` figure
> has no mechanism and is deleted in terms.
>
> **The two real channels are:** (i) **belief layer** — `dln_m → yhat_dom → yhat_nm →` the frozen
> `h_pac_pQ_nm_var_yhat_nm_lag_1` / `h_pac_n_nm_var_yhat_nm_lag_1` vectors plus `v_gap`, all lagged
> and forcing VA-price/employment, not demand; the sign on `yhat_au` is **not** determinable by a
> one-line argument (a cushioned `yhat_nm` *raises* the expectation forcing). (ii) **external
> stabiliser** — `alpha_s_nfa` as named above. **(ii) is the risk story and it cuts AGAINST the
> fix.**

Promoted vector (RULE-NM, derived-in-`.mod`, not hand-typed literals — hand-typed 6-dp literals
close the recombination only to `~2.5e-07`, which a `1e-9` Check-H assert would fail):
`w_iad_ne_c` {{TO-FILL, comparator 0.417329}}, `_ib` {{TO-FILL, comparator 0.141062}},
`_ih` {{TO-FILL, comparator 0.037978}}, `_g` {{TO-FILL, comparator 0.083348}},
`_x` {{TO-FILL, comparator 0.331229}}; `s_iad_ne_ibm` {{TO-FILL, comparator 0.088931}};
**energy twin** {{TO-FILL — comparator (0.709545, 0.043481, 0.002867, 0.086005, 0.167233)}}.
`dln_ig` leg (Tier 1a′) held back to a separate commit? {{TO-FILL: YES / NO}}.
**`b1_m_e` sign ruled (stop condition 2, must precede this commit)?** {{TO-FILL: YES, ruling = … /
NO — do not proceed}}.

### Safety gates

| gate | baseline | after | verdict |
|---|---|---|---|
| BK REGIME=0 | PASS | {{TO-FILL}} | {{TO-FILL}} |
| **BK HYBRID `max\|eig\|`** | **1.087599179** (analytic `1/beta_uip = 1.086956522`; band 1.088592; slack 0.000430 = **0.0396% of level**; standing prohibition on a third widening, `check_bk.m:100`) | {{TO-FILL, 9 dp}} | **any widening required ⇒ REVERT — not negotiable by argument** |
| BK full-MCE | PASS | {{TO-FILL}} | {{TO-FILL}} |
| unit-root count, all three regimes | {{TO-FILL}} | {{TO-FILL}} | **must be UNCHANGED** |
| spectrum + H=200 component paths | {{TO-FILL}} | {{TO-FILL}} | ⚠ BK-invisible cycle failure mode — a PASS verdict alone is not sufficient |
| Check H (both normalisation invariants, at `1e-9`, plus the `μ` back-out `w_iad_ne_j·N_iad_ne/w_j = mu_iad_j` at `1e-9`) | {{TO-FILL}} | {{TO-FILL}} | label: *"normalisation invariant of the TRUNCATED wp1044 level index — and, in AUSPAC, the GDP-E closure condition, since `Σ_j w_j − w_m = 1.000000` exactly"* — never "shares of imports sum to 1" |
| Check E | 0 findings | {{TO-FILL}} | {{TO-FILL}} |
| `check_gn_residuals` (from repo root) | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| Tier-3 sync | 10/10 | {{TO-FILL}} | {{TO-FILL}} |
| C21 fragility | {{TO-FILL}} | {{TO-FILL}} | {{TO-FILL}} |
| `derive_nominal_pins` / `derive_supply_pins` | agree | {{TO-FILL}} | {{TO-FILL: any `error()` ⇒ REVERT}} |
| aggregate import elasticity under a uniform +1% | 1.001828 | {{TO-FILL}} | expect **1.000000** — AUSPAC's own closure target, **not** wp1044's (its own Eq 111 puts 1.26 on `Δd_MNRJ`; a fully faithful transcription would give `0.95·1+0.05·1.26 = 1.013`) |

### Pins moved

| pin | baseline (2026-08-03 vintage) | after | Δ |
|---|---|---|---|
| 100bp `eps_i`: `yhat_au` peak | **−0.377% @Q8** | {{TO-FILL}} | {{TO-FILL}} — **>15% of level ⇒ stop condition 4, now a BELIEF-LAYER PERTURBATION TEST (channels i+ii above), not an accounting offset — a large move means the belief/FX coupling is doing more than the accounting change warrants** |
| 100bp `eps_i`: `ln_Q` peak | −0.405% @Q9 | {{TO-FILL}} | {{TO-FILL}} |
| 100bp `eps_i`: `s_gap` peak | −0.672% @Q6 | {{TO-FILL}} | {{TO-FILL}} |
| 10% `eps_pcom`: `s_gap` peak | −4.206% @Q13 | {{TO-FILL}} | {{TO-FILL}} |

Repin vintage env var used: {{TO-FILL — `repin_irf` silently BACK-DATES if unset}}.
C18 fan: {{TO-FILL}}. Check F paper-vs-pin: {{TO-FILL: findings → RDP items}}.

### Delivery — the thing this was done for

⚠ **A composition fix does NOT primarily move `eps_m_ne`'s 16.9% share.** `eps_m_ne` enters `:3350`
at a round **calibrated** `stderr = 0.01` (`:4613`); the basis change does not alter the shock's
assumed size. The target is `sd_gap`'s **G1** group, specifically **G1c**. **Tier 1a does not touch
`G1x`** — the export leg moves 1.01×, i.e. not at all. Fill honestly; `ib`/`ih`/`g` move the other
way, so a null or adverse result is a real possibility.

| metric | baseline | after | source |
|---|---|---|---|
| `std(sd_gap)` | 2.0692 | {{TO-FILL}} — **predicted to fall, bounded by the 0.859034 normaliser residual (§3), not measured** `[inferred]` | `sd_gap_decomp_report.txt` |
| `std(sd_gap)/std(yhat_au)` | 0.839 | {{TO-FILL}} | same |
| G1 β (uncovered demand content) | 0.5324 (shut-off 1.9223) | {{TO-FILL}} | same |
| **G1c β** | **0.2782** | {{TO-FILL}} | same — *the actual target* |
| G1x β | 0.3185 | {{TO-FILL}} | same — **expected UNCHANGED under Tier 1a (κ_x/μ_x ≈ 0.98, "not at all")** |
| L1 (`w_c·d̃ln_c`) β | 0.7515 | {{TO-FILL}} | same — `sd_gap`'s largest single leg, directly hit by the consumption correction |
| `eps_m_ne` share of `var(sd_gap)` | 0.1685 | {{TO-FILL}} | same — *not the target* |
| `eps_c` share | 0.0777 | {{TO-FILL}} | same |

⚠ **Do NOT promote a re-derived `eps_m_ne` stderr.** The honest residual measures 0.0245–0.0264
FRACTION (~2.6–2.8× the compiled 0.01, since `eps_m_ne` sits on `dln_m_ne` at `w_m_ne = 0.95`), but
it is the residual of a regression with `R² ≈ 0.04` and a unit-root EC term — misspecification, not
shock. Promoting it would scale the variance contribution ~6.8× and make the `sd_gap` diagnosis
worse. Report it here: {{TO-FILL}}. Promoted? **NO.**

**Verdict on delivery:** {{TO-FILL: worth the repin / not worth it — cite the stop condition}}.

---

## 8. Tier 1b and Tier 2 — both parked

**Tier 1b (re-base `μ` to AU I-O):** {{TO-FILL: still DEFERRED / unblocked because …}}. Three
disqualifying reasons, down from four (the pre-v2 draft's fourth reason — "it buys only 25%" —
rested on the retired 74.8% arithmetic and is withdrawn; on the honest measure T1b buys a further
**18.1%**, not 25%): (1) `μ_ih` is not separable (institutional-sector GFCF columns only —
independently confirmed by a second reviewer); (2) frame — single-year nominal basic-price I-O vs
chain-volume expenditure shares, closes only for `C` (residuals 0.052/0.058/0.030 elsewhere); (3) no
tracked, regenerable artefact (`build_io_bridge.m` emits nothing; the *existing* I-O weights'
provenance citation, `build_io_bridge.py`, is a deleted file — ten dead citations across four docs).

**Tier 2 (`gamma_m_ne → −0.55`): WITHDRAWN, not deferred.** Nothing in this run may revive it — its
γ column is itself withdrawn (§4). If a future pass wants γ, it needs a different identification
strategy, not a different sample or a different alignment of `s_gap`.

---

## 9. Tier 3 — estimator + paper hygiene (five weight-vector sites; ten total hygiene items)

| # | item | done? | note |
|---|---|---|---|
| 1 | `au_pac.mod:1822-1826`/`1828-1832` | (Tier 0/1a) | the monolith |
| 2 | `estimate_trade_imports.m` — mark **SUPERSEDED**, self-asserting (abort unless `--legacy`); fix the stale header `"au_pac.mod lines 819-823"` (actual `1822-1826`); its `:135-146` recovery block is broken three ways (no `÷100`, no sign flip, `beta_m_hat=b(3)/b0_m_hat` is not an estimator of β) | {{TO-FILL}} | a superseded tool that still runs is a hazard |
| 3 | `estimate_trade_imports_dl.m` — **production**: add the `÷100` and `s_gap_model = -D.s_gap_proxy;` naming discipline; retract "gamma WRONG-SIGNED"; fix the `t=+0.00` print (true ≈+42.21); build the missing writing wrapper (`results_imports_dl.txt` currently names a generator, `run_imports_dl_withfile.m`, that does not exist) | {{TO-FILL}} | Leg-E class |
| 4 | `estimate_trade_imports_dl_precovid.m` — same corrections | {{TO-FILL}} | feeds `report_precovid_robustness.m` |
| 5 | `make_rdp_decompositions.m:506` — hardcoded weights → read from `dynare/aux/model_object.json` | {{TO-FILL}} | uncontrolled copy |
| 6 | `make_rdp_decompositions.m:497,500` — wrong date grids: `vol_dates_m` 1959Q4→**1959Q3**, `est_dates_m` 1993Q1→**1993Q2** (read `M.meta.sample_start`); `corr(iad,dln_m)` = **+0.5351** correct vs +0.2392 as-coded — the import decomposition is wrong for **three** independent reasons | {{TO-FILL}} | the paper's import decomposition |
| 7 | `estimate_trade_imports.m:145-148` — four values attributed to wp1044 (`0.06`, `1.5`, `-0.4`, `0.23`) that **do not appear in wp1044 or wp736** | {{TO-FILL}} | Leg-E class |
| 8 | prose sweep — **six** false-provenance lines across **four** files ("scaled to AU"/"AU I-O"), one **false-magnitude** line ("higher import content" for mining capex, `documentation/paper_sections/10-trade.md:150` only — the audit's earlier three-site list over-counted) | {{TO-FILL}} | Check-G class |
| 9 | the `a1` three-way replication disagreement | **RESOLVED against the audit** — `a1 = −0.2560` is the tracked artefact's value and reproduces; `−0.2032` is the deviant read, not a second faithful implementation | — |
| 10 | RDP rebuilt, **exit status checked** | {{TO-FILL}} | the paper can silently NOT BUILD; grepping for "undefined" does not detect it |
| 11 | **NEW: `build_io_bridge.m` extended** to emit `M̂ = diag(imp/x)·L` and the `mu_*` rows (guarding `x>0`) including the energy/non-energy split, into `io_bridge_coefficients.csv`; retire the **ten** dead `build_io_bridge.py` citations (not five) across `paper_redraft/4-2-supply.md` (×6), `model_spec/02-supply-potential.md`, `paper_sections/04-potential-supply.md`, `DATA_DICTIONARY.md` (×2) | {{TO-FILL}} | Tier-1b precondition (N4) |

---

## 10. Spillover opened, NOT fixed here

The missing sign flip + `÷100` contaminates the **export** estimators too. Corrected readings from
`results_exports.txt` `[stated, computed]`, **both halves**: `b3_x` = **+0.0756** (t = −1.14) —
right-signed and close to the imposed `0.10`, so `:1528`'s "wrong-signed" is FALSE and only "insig"
survives; **but** `gamma_x` = **−0.108** (t = +0.57) — **wrong-signed for the model** against the
compiled `+0.4`, so `:1548`'s "AU can't identify it" survives on sign *and* significance. **v1
quoted only the favourable (`b3_x`) half; that corroboration is withdrawn — always print both.**
Register item raised: {{TO-FILL: §1.-7}}. **Do not fold into this fix — one estimation change at a
time.**

---

## 11. Open questions this pass did not close

1. The `IG` leg — land it now (Phase 3, folded in) or defer to Phase 3′? Closure is insensitive to
   the choice, so it can be settled ahead of the run. {{TO-FILL}}
2. `b1_m_e`: transcription slip or deliberate? Must be ruled **before** the Tier-1a commit touches
   `:1828-1846`, not bundled into it. {{TO-FILL}}
3. `b0_m_ne = 0.0480` vs the model-basis 0.1100 (2.3×, spec (e)) — the only live discrepancy in a
   compiled parameter this audit surfaces, on an EC term that is itself I(1) (ADF −0.95). Measure in
   Phase 0; do not promote this cycle. {{TO-FILL}}
4. `eps_m_ne`'s stderr — report, do not promote (§7). {{TO-FILL}}
