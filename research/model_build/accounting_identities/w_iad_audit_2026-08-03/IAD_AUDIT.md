<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# `w_iad_*` content-vs-share audit — FINAL

> **This file is the audit of record.** It is `IAD_AUDIT.md` (the post-review revision) promoted
> in place, with the independent verification pass of 2026-08-04 recorded in §-1 below. The
> pre-review draft is retained as `IAD_AUDIT_v1_SUPERSEDED.md`; **every number and every
> recommendation in v1 is overridden** — see §A.

---

## -1. Independent verification pass, 2026-08-04

A second designer re-derived the load-bearing facts from the model and the primary source **without
reading v1, v2 or the reviews first**, then reconciled. Recorded so the agreements are known to be
independent and the one disagreement is known to be closed.

**Constraints honoured:** no MATLAB/Dynare run; `dynare/au_pac.mod` not edited; nothing committed;
all parameter values via `python3 dynare/aux/model_facts.py` (`--check` = FRESH at the stamp above).
Reproducible arithmetic: `iad_weight_algebra.py` (python only, this folder).

### Independently CONFIRMED

| fact | how it was re-derived |
|---|---|
| wp1044 is `references/FR-BDF-update.pdf`; Eq (106) is a **level index**, Eq (109) log-differences it, Eq (109)'s IAD coefficient is *"constrained to one in order to satisfy the balanced growth path condition"* | `pdftotext -layout`, pp. 82–83, read verbatim `[stated]` |
| the growth weights are therefore the self-normalising shares `μ_j D_j / Σ_k μ_k D_k` | derived from the identity before the PDF was opened; matches the source |
| the distortion factor is `N / w_j` and is **μ-free** — so D1's verdict is immune to the contested `omega_pc` provenance | `implemented_j / correct_j = μ_j / (μ_j w_j / N) = N / w_j`; verified numerically leg-by-leg |
| the `IG` leg (μ = 0.205, the source's second-largest) is absent from `iad`, while `dln_ig` is a live model variable | `au_pac.mod:3316` has no `dln_ig` term; `dln_ig` defined `:3443`, `ln_IG` `:3445`, `w_gi = 0.04` read at `:3456` and `:3476` `[stated]` |
| the two twins took **opposite government columns** — non-energy kept `CG = 0.106`, energy kept `IG = 0.009` and dropped `CG = 0.008` | Eq (106)/(107) against `au_pac.mod:1825` and `:1831` `[stated]` |
| the energy twin violates the BGP restriction by ~17× | `Σ w_iad_e = 0.058` against an imposed `beta_m_e = 1.00` |
| both `iad` use sites demand the **same** object, so the "iad as a contribution" rescue has no escape hatch | `:3350` unit coefficient alongside `dln_m_ne`; `:3328` accumulates into `ln_m_ne_level` units |
| `estimation_meta.mat` demeans `dln_c` (0.75962572) and `dln_ib` (1.24296503) while `dln_ih`/`dln_g`/`dln_x` stay raw | read with `scipy.io`; both series have sample mean 0 in `estimation_data.mat` `[stated]` |
| the TWI sign convention is documented in-repo and applied by **exactly one** estimator | `estimate_rer_commodity.m:9-12` vs the seven trade estimators that read `D.s_gap_proxy` raw `[stated]` |
| `s_gap_proxy` is FRACTION class | measured: n = 225, mean 0.00000, **sd 0.05640**, range [−0.2136, +0.1436] |

**New arithmetic contributed by this pass — the D4 mechanism closes numerically.** With leg means
over the last 126 quarters (`dln_ih = 0.4560`, `dln_g = 0.9054`, `dln_x = 0.9091`, `dln_m = 1.4191`
%/q; `dln_c`/`dln_ib` demeaned to 0), the drift injected into `iad_data` by the raw legs is
`0.161·0.4560 + 0.106·0.9054 + 0.337·0.9091 = 0.4757 %/q`, so the dependent variable of the `dl`
Step-1 regression should drift at `1.4191 − 0.4757 = 0.9434 %/q`. The committed artefact reports
**`trend = +0.9489 %/q`** (`results_imports_dl.txt`). **Agreement to 0.0055 %/q (0.6%).** The
"import penetration, imports outgrow demand 3.8%/yr" annotation is, to first order, the D4 basis
inconsistency — and it has no counterpart in the model at all, which imposes `g_m = g_y` and builds
both `ln_m_ne_level` and `ln_d_iad_ne` from deviation-form growths, so `m_ne_gap` carries **zero**
trend by construction. This is a sharper closure of §3.3 than the `corr(ln_d_iad, t) = 0.9337` and
51.5%-artefact figures already recorded there, and it is consistent with them.

### Independently DISAGREED, then CLOSED against this pass

**The `×100` on the `ln_m_ne_eq` relative-price legs.** This pass re-derived the v1 §1.6 candidate
from scratch — reasoning that `g_c = g_y = 0.75` forces `dln_*` and hence `ln_d_iad_ne`,
`ln_m_ne_level` and `ln_m_ne_eq` into the PERCENT class, so that `gamma_m_ne·(s_bar/100 + s_gap)`
and `gamma_m_pne·((p_M_ne_level − p_M_ne_star_level)/100)` would be **1/100 of their declared
elasticities** — and reached it independently for the `p_M` leg, which is `s_gap`-free and therefore
looked unrescuable.

**It is wrong, and the refutation at §1.6 holds.** Verified directly at source rather than taken from
the prior report: `au_pac.mod:4551-4556` `[stated, verbatim]` —

> `FRACTION : real-quantity log-deviations & growth deviations (yhat_*, q_m_gap, dln_c/ib/ih/x/m/g/n
> deviations, s_gap, ph_gap, ln_*-levels) — display x100.`

— corroborated by `dynare/pins/CURRENT_IRF_PINS.txt`'s header (*"fraction-class printed x100 (%)"*).
`ln_m_ne_eq` is FRACTION class, the two bracketed regressors are FRACTION class, and
`gamma_m_ne = −0.40` **is** an elasticity of 0.40. There is no missing bridge, `tb_gap`'s `×100`
at `:3223` is a correct fraction→pp-of-GDP bridge, and the `g_* = 0.75` drift constants are the
reporting seam the doctrine says they are. **Recorded so it is not chased a third time.**

The consequence for the estimator numbers is the one already in §3.4: the recovered coefficients
need **both** a `÷100` and the sign flip, so `dl` Step-1's `+54.82` becomes **−0.548**, not −54.8 —
which is why it *brackets* the compiled −0.40 rather than exposing a 100× defect, and why §3.4's
disclosure (range, non-cointegration, CALIBRATED-DISCLOSED) is the right one and Tier 2 is correctly
withdrawn.

### Not re-verified by this pass

The Monte-Carlo attenuation results (§3.4), the ADF/EG test statistics, the three-way replication
disagreement on `a1` (§A item 6, reviewer disagreement 2), and the AU I-O content derivation (§2.4)
were taken as recorded. They are review-sourced measurements with named artefacts; this pass neither
reproduced nor challenged them.

---

**Supersedes** the pre-review draft in full — retained as `IAD_AUDIT_v1_SUPERSEDED.md`; **every
number and every recommendation in this file overrides it**. Three adversarial reviews returned
REVISE (`REVIEW_dimensions.md`, `REVIEW_econometrics.md`, `REVIEW_provenance-data.md`); §A below
disposes of all 19 blocking items.

**Register:** opens §1.-6 (first bullet). **Related rulings:** §5.44 (marginal-VA-content REJECTED),
§1.-4 (HYBRID root-displacement, open — a **hard gate** for anything in Tier 1), §1.-5 (sd_gap).
**Standing contrary ruling engaged:** AUDIT L7, `research/MODEL_HISTORY_AND_FINDINGS.md:478` (§1.6).

**Role:** DESIGNER (revision). No MATLAB/Dynare was run. No `.mod` file was edited. Every model-state
value came from `python3 dynare/aux/model_facts.py <name>` at model-sha1 `83f4a59f…` (`--check`:
FRESH). Every regression figure attributed to "this pass" was produced by an independent Python
re-implementation reading `data/trade_price_data.mat`, `dynare/estimation_data.mat`,
`dynare/estimation_meta.mat`, `data/model_data_quarterly.csv` **read-only**; nothing was written
outside this folder and the session scratchpad.

---

## 0. Verdict summary

| defect | verdict | one line |
|---|---|---|
| **D1 content-vs-share** | **BUG — upgraded to source-confirmed** | wp1044 (**found on disk**, `references/FR-BDF-update.pdf`) builds a **level index** `D_MO = Σ_j μ_j D_j` (Eq 106) and log-differences it (Eq 109). Its effective coefficient on `Δln D_j` is the self-normalising share `μ_j D_j / Σ_k μ_k D_k`. `au_pac.mod:3316` applies the same `μ_j` **directly to growth rates**. `Σ_j μ_j Δln D_j ≠ Δ ln(Σ_j μ_j D_j)` unless all `μ_j` are equal. The defect is a **level-index-vs-growth-sum transcription error** and needs no appeal to `omega_pc`, to `w_m`, or to any "shares sum to 1" accounting claim. |
| **D2 foreign provenance** | **BUG — conclusion stands, evidence rebuilt; fix DEFERRED** | The values are wp1044 Eq (106) **verbatim** minus the `IG` leg. Two in-repo artefacts assert they were "**wp1044 values scaled to AU**" — `documentation/_provenance/paper_redraft/4-8-trade.md:76` and `research/MODEL_HISTORY_AND_FINDINGS.md:478` — and they were not `[stated]`. AU I-O contents are derivable in-repo today and disagree by **1.9×** on `g` and **2.09×** on `x`. **But** the replacement values are not promotion-grade (§2.4): `μ_ih` cannot be separated from `μ_ib` in `io_tables_australia.xlsx` (institutional-sector split, not asset-type), the frame is single-year nominal basic-price, and `μ` re-basing delivers only ~25% of the total correction. |
| **D3 estimator detrending** | **BUG in premise; v1's diagnosis WITHDRAWN; not the root defect** | The mismatch is real and worse than the brief said — but v1's re-diagnosis (`a₂ ≈ b0(β−1)`, `β̂ = 0.983 ± 0.051`) is **refuted by its own pre-registered test** and is withdrawn (§3.2). The genuine root is that the estimator's `iad_data` mixes **demeaned** `dln_c`/`dln_ib` with **raw** `dln_ih`/`dln_g`/`dln_x`, making `ln_d_iad` a trend in disguise (`corr(ln_d_iad, t) = 0.9337`, this pass). **β is unidentified in every specification tested** ⇒ `beta_m_ne = 1.00 (imposed)` is **correct as written** and is *also* wp1044's own BGP restriction. The `÷100` and the TWI sign flip survive; **Tier 2 (`gamma_m_ne → −0.55`) is WITHDRAWN**. |

### The one-paragraph headline

The status quo's **aggregate** import elasticity is `1.001828` — **within 0.18% of unit-elastic**,
tighter than any of the four prior documents computed, because all of them omitted the mining
recombination (§1.4). That accident is **two errors cancelling**: the non-energy block over-responds
at `1.05158` and the energy block under-responds at `0.05653` against an imposed `beta_m_e = 1.00`
— a **17.7×** under-response nobody had recorded. Composition is wrong throughout. The correction
splits cleanly: applying the **linearisation** (wp1044's own construction, using the model's own AU
expenditure weights and **no new data**) delivers **74.8%** of the consumption correction and moves
exports **not at all**; re-basing the contents to AU I-O delivers the remaining 25% and is where the
export leg (0.66×) and the `μ_ih` blocker live. That split is the whole design: **D1 is fixable now;
D2 is not.**

---

## A. Review resolutions

Every item disposed of. "ADOPT" = the reviewer is right and v2 changes; "REBUT" = v2 declines, with
the algebra; "ADOPT IN PART" = the objection is right, the remedy is not.

| # | reviewer item | disposition | where / why |
|---|---|---|---|
| **1** | D3 headline REFUTED — designer's own HP-absorption test gives **+1.6442**, not ≈1; `β̂ = 1 + a₂/b₀ = 0.9828 ± 0.0508` is VOID; §3.4's "supported, not merely imposed" must go | **ADOPT IN FULL** | §3.2. **Third independent replication, this pass: coefficient = +1.6815 (se 0.1326), R² = 0.9732, N = 130; without the trend +3.1700, R² = 0.9426.** Three replications (1.6442 / 1.6778 / 1.6815) agree with each other and none is ≈1. v1 §0, §3.3, §3.4 withdrawn in terms. |
| **2** | TIER 2 (`gamma_m_ne −0.40 → −0.55`) NOT SUPPORTED — four genuinely different specs give −0.553 / −0.409 / −0.189 / −1.684; v1's "±3% across four specifications" is one regression measured four times | **ADOPT IN FULL** | §3.4. **This pass, current vintage:** β=1+trend −0.317 (t 1.81, *insignificant*); +boom −0.329 (t 2.09); β-free+trend −0.246 (t 1.63); β-free no trend −0.146 (t 0.70); one-step HP-broken −1.207. Range **−0.15 … −1.68** across the three replications. Tier 2 **WITHDRAWN**; T0-c rewritten to retract the *rationale* and disclose the *range*, never a point estimate. |
| **3** | ROOT DEFECT MISSED — `iad_data` mixes DEMEANED `dln_c`/`dln_ib` with RAW `dln_ih`/`dln_g`/`dln_x`; v1 §3.5 item 1 is factually wrong; the penetration trend is ~50% demeaning artefact; basis (a2) would double-subtract | **ADOPT IN FULL** | §3.3. Verified directly: `estimation_meta.mat`'s `meta.demean_values.dln_c_mean = 0.75962572`, `dln_ib_mean = 1.24296503` %/q; both series have sample mean `-0.00000000` / `0.00000000` in `estimation_data.mat`. This pass: leg means over the estimation window `dln_c +0.0015`, `dln_ib +0.0266`, `dln_ih +0.5299`, `dln_g +0.8879`, `dln_x +0.9568`; `mean dln_m − mean iad_data = +0.9513`, of which `0.193×0.7596 + 0.276×1.2430 = 0.4897` is pure artefact ⇒ **51.5%**. `corr(ln_d_iad, t) = 0.9337`. v1's forward quote of "3.8 %/yr import penetration" is retracted. Basis (a2) respecified in §4.4. |
| **4** | TIER 1 GUARD ASSERTS A FALSE IDENTITY — `abs(Σ w_iad_ne + mining − 1) < 1e-9` is wrong; `Σ_j s_j = 1` holds over ALL final-demand columns and `iad` omits `w_gi` and inventories; correct closure ≈0.965 | **ADOPT IN PART — objection right, remedy wrong** | §1.2, §5.2. The reviewer is right that the *justification* was false: `Σ = 1` does **not** follow from import exhaustiveness, and v1's §1.3 test 1 and §5.5 trigger 4 both rested on that and are withdrawn (item 14). But the *assert* is correct once the vector is defined the way the source defines it: wp1044's index is **self-normalising** (`μ_j D_j / Σ_k μ_k D_k`), so `Σκ = 1` is a property **of the construction**, not a claim about imports. It is therefore a legitimate tautology-guard against future hand-editing — and §5.2 makes it airtight by deriving the `κ_j` in the `.mod` rather than typing literals (hand-typed 6-dp literals close only to `2.5e-07`, which a `1e-9` assert would fail — a decisive argument for the derived form). The assert must use the **recombined** closure including mining, and be labelled "normalisation invariant", never "the accounting requirement". |
| **5** | §4.3 MAPPING DOUBLE-COUNTS MINING — the generic `ib` leg strips mining, so it needs `μ_ib_nm`, not aggregate `μ_ib` | **ADOPT IN FULL** | §1.5, §4.3, §5.2. Confirmed by construction: with `μ_ib_nm = (μ_ib − w_ib_m·μ_ib_m)/(1 − w_ib_m)`, the recombination `μ_ib_nm·w_ib(1−w_ib_m) + μ_ib_m·w_ib·w_ib_m = μ_ib·w_ib` **exactly** — this pass, `N_iad_ne = 0.2571400000` computed the split way equals `Σ_j μ_j w_j = 0.25714` to 10 dp. On wp1044 contents `μ_ib_nm = 0.3031139`; on AU contents `μ_ib_nm = 0.2402`. The reviewer's `0.3613` uses `μ_ib = 0.322` (`1 − omega_pib`), which §2.4 downgrades to `[inferred]`. The reviewer's note that `s_iad_ne_ibm = μ_ib_m·w_ib/N` **is** dimensionally correct is confirmed. |
| **6** | ASSERT A8 WILL ABORT PHASE 0 — the artefact is a stale vintage (N=126 vs ~130); reviewer matched `a1` exactly but `a3` 18.7765 vs 18.8560 | **ADOPT (demote to REPORT)** | §4.7. And **strengthened**: this pass's independent replication lands at `a1 = −0.2032 (t −4.41)`, `a2 = −0.0034`, `a3 = +24.5287`, `a4 = +0.0514`, `R² 0.2936`, `N = 130` — matching `REVIEW_econometrics` to 4 dp on every coefficient and **not** matching `REVIEW_dimensions`' `a1 = −0.2560`. **Two faithful re-implementations of the same estimator on the same files disagree by 26% on the EC speed.** That is a third, independent reason A8 cannot be an assert — and it is itself a Tier-3 Leg-E finding (§3.6). |
| **7** | T0-c must NOT be applied as drafted — it installs "AU identifies γ at −0.55, t 3.3–4.1"; residual has a unit root (ADF −1.22); current vintage gives −0.317 (t 1.81); MC shows 10–35× attenuation; `:1835` "AU can't identify it" is VINDICATED | **ADOPT IN FULL** | §3.4, §5.2 T0-c. Independently reproduced this pass, to 2 dp on every statistic: **ADF(4) `z` (const) = −1.22**; `s_gap_proxy` = **−3.86**; `penratio` (c+t) = **−1.32**; `ln_m·100` (c+t) = **−1.54**; `ln_d_iad` (c+t) = **−2.18**; Step-2 `t` on `z(-1)` = **−2.24** against a Banerjee/MacKinnon ECM 5% cv near **−3.8**. Step 1 regresses an I(1) LHS on a stationary regressor plus a trend — the textbook spurious configuration. `:1835`'s *conclusion* is vindicated; only its *stated reason* ("wrong-signed") is a reporting error, and T0-c now retracts exactly that and nothing more. |
| **8** | IAD_AUDIT 3.2/3.3 must be rewritten — "the regression identifies `b0(β−1)`" is wrong in sign and ~11× in slope; `β̂ = 1 + a₂/b₀` is degenerate (plim ≈1 for every β); the 95% indirect-inference set is the whole grid; cause: HP removes `β·τ`, not `1·τ` | **ADOPT IN FULL** | §3.2. The mechanism is confirmed directly rather than only by MC: the HP-absorption diagnostic **tracks β**, reading 1.68 on real data — so the projection coefficient is *not* 1 and v1's substitution step is invalid. v1 §3.2 and §3.3 are struck and replaced. |
| **9** | The §3.4 reframe of `:1834` must be dropped — β spans 0.29 → 2.91 purely as a function of the detrending choice; not cointegrated in any form; "imposed" is correct | **ADOPT IN FULL — and reinforced from the source** | §3.5. This pass: β-free+trend **1.8638** (`t(H0: β=1) = +6.72`), β-free no-trend **3.1610** (`t = +33.85`); `1.8638 × 0.4905 + 0.6155 ≈ 1.53` vs `mean dln_m = 1.46` — β and δ are splitting one common drift. **New**: wp1044 Eq (108) puts a *literal* unit coefficient on `d_MO` and Eq (109) says the short-run coefficient "**is constrained to one in order to satisfy the balanced growth path condition**". So `beta_m_ne = 1.00 (imposed)` is not merely defensible — it is the **source's own imposed restriction**. **`:1834` gets NO EDIT.** |
| **10** | A8 will fire (vintage drift; `m_vol` differs in 46 quarters from 2013Q1); demote to REPORT | **ADOPT** — merged with item 6 | §4.7. |
| **11** | §4.5 Step-1b as drafted returns β̂ ≈ 2.1–2.9 rejecting β=1 at t>4 in a regression whose residual is I(1) — a confident spurious verdict presented as "the clean answer"; must be gated or dropped | **ADOPT IN FULL** | §4.5. Step-1b is **demoted to a labelled diagnostic**, gated on the cointegration verdict, its t-ratios flagged non-standard, and the sentence "the clean answer to *was `beta_m_ne` imposed against the data*" is deleted. §4.5 now states up front that **no specification on this data identifies β**, so Step-1b measures the *dispersion* of β̂ across detrending choices, which is the finding. |
| **12** | §4.6's ADF cv −3.43 is the univariate DF value, too permissive for an EG residual with an estimated vector; split into imposed-β and estimated-β (MacKinnon EG ≈ −3.8…−4.2) | **ADOPT IN FULL** | §4.6. Three labelled critical values now: DF (univariate, for the raw series), EG imposed-β, EG estimated-β; plus the Banerjee/MacKinnon **ECM-form** cv (≈ −3.8) for the Step-2 `t` on `z(-1)`, which is the test that actually matters and which the current data **fails** (−2.24). |
| **13** | **B1** — D2's evidentiary basis is FALSE. wp1044 **IS** on disk at `references/FR-BDF-update.pdf`; `STYLE_GUIDE.md:125` already identifies it; the register's §1.-6 criterion was satisfiable with one `pdftotext` | **ADOPT IN FULL — this is the most serious item** | §1.1, §2. Verified: page 1 reads *"Re-estimated FR-BDF … Ugo Dubois, Bruno Ducoudré, Raphaël Martin, Anna Petronevich, Caterina Seghini, Camille Thubin and Harri Turunen — **May 2026, WP #1044**"* `[stated]`. Eqs (106)–(109) and Tables 3.8.4/3.8.5 are transcribed verbatim in §1.1. **Every `[assumed-absent]` about wp1044 in v1 is retracted in terms**, and the register's §1.-6 resolution criterion ("resolve deliberate-vs-bug against the wp1044 Eq-107 recipe") is **DISCHARGED** in §1.1. v1 §2.1's `[stated]` claim "wp1044 is absent" was a filename match and is withdrawn. |
| **14** | **B2** — withdraw §1.1's exhaustiveness derivation, §1.3 test 1, §5.5 trigger 4. Eq 106 builds a LEVEL index and Eq 109 log-differences it ⇒ self-normalising weights, level mismatch absorbed by the free `β0`; the source never asserts `Σ μ_j D_j = M`; AUSPAC is a gap model | **ADOPT IN FULL** | §1.2, §1.3, §5.5. Confirmed at the source: Table 3.8.4 gives `β0 = 4.70 (s.e. 2.34)` in Eq (108) — a free level constant, exactly as the reviewer says. `Σ_j w_j μ_j = 0.25714` vs `w_m = 0.23` is therefore **not a test of anything** and v1's "+21.0% FAILED" is struck. Trigger 4 is **deleted**, not weakened: the reviewer is also right that it contradicted v1's own §4.4(c). |
| **15** | **B3** — re-anchor off `omega_pc = 0.2162`: no reproducing artefact, provenance contradicted three ways (one of them classifies it as a wp1044 import), and it is a PRICE-frame deflator weight | **ADOPT IN FULL** | §2.3. The `0.118910` headline and T0-a's comment text are **rebuilt without `omega_pc`**. The new headline is frame-clean: it comes from the **normalisation** (§1.3), which cancels the level of `μ` entirely, so no AU content anchor is needed for D1 at all. `omega_pc` now appears only as a cross-check, marked `[inferred]`, alongside the repo's one actually-derived AU consumption leakage `w_nm_m = 0.171851`. A provenance ruling on `omega_pc` is opened as a register item (§5.4 T3-6). |
| **16** | **B4** — withdraw "exports happen to be nearly right"; AU `μ_x = 0.1396` (0.1611 incl. re-exports) vs France 0.337 = 2.09×; under basis (c) the export leg falls to 0.67× | **ADOPT IN PART — the claim is true of D1 and false of D2** | §1.4. Computed both ways this pass: under the **linearisation alone** (wp1044 contents, AU expenditure weights) the export coefficient goes `0.337 → 0.3276`, i.e. **1.00×** — v1's claim is *correct as a statement about D1*, and for the right reason once restated (`w_x/N_iad_ne = 0.25/0.25714 = 0.972`, not `w_x/w_m`). Under **AU re-basing** it goes to `0.2138`, **0.66×** — the reviewer is correct that it is then the second-largest correction. v1's error was attributing the whole correction to one cause. The claim is now stated with its scope, and §5.3's `sd_gap`/IRF reasoning is rewritten accordingly: **Tier 1a does not touch `G1x = 0.3185`; only Tier 1b would.** |
| **17** | **B5** — blast radius is FIVE sites, not three: `au_pac.mod:1822-1826`, `estimate_trade_imports.m:23-27`, `estimate_trade_imports_dl.m:23-27` (the PRODUCTION estimator), `estimate_trade_imports_dl_precovid.m:21-25` (missing entirely), `make_rdp_decompositions.m:506` | **ADOPT IN FULL** | §5.4. Verified by `grep -rn "w_iad" --include="*.m" --include="*.py" --include="*.csv" --include="*.mod"` — exactly those five, plus the `.mod` declaration list at `:579-588`. `estimate_trade_imports_dl_precovid.m` feeds `report_precovid_robustness.m` and is now Tier-3 item 3. |
| **18** | **B6** — engage AUDIT L7 (2026-06-11), the standing contrary ruling, made WITH the source in hand: *"these are IMPORT-CONTENT coefficients … NOT shares … wp1044's own sum is 1.278. The audit's sum-to-1 expectation was mistaken."* | **ADOPT IN FULL** | §1.6. Verified verbatim at `research/MODEL_HISTORY_AND_FINDINGS.md:478`. **L7 is half right and it is the half it got right that matters for the `.mod` comment.** They *are* contents; `Σμ_j` need not be 1; the 2026-06 audit's sum-to-1 expectation *was* mistaken **in the level frame**. What L7 missed is that wp1044 never puts the contents on a growth rate — Eq (106) is a level index and Eq (109) log-differences it. So `:1821`'s comment is a **faithful record of a ruling that was correct about the nouns and wrong about the slot**, and T0-a says exactly that rather than calling the comment careless. |
| **19** | **B7** — adjudicate trigger 6: `io_tables_australia.xlsx` splits GFCF by INSTITUTIONAL SECTOR (private 457,042 / public corp 41,224 / govt 108,042), not asset type, so `μ_ih` cannot be separated; by the audit's own criterion that is a defer — say so, or withdraw the criterion | **ADOPT — and the deadlock is DISSOLVED** | §2.4, §5.1. Re-ran `io_import_content_derive.py`: it self-validates (`leak_C = 0.171851` = the committed `w_nm_m`) and the GFCF columns are indeed institutional-sector. **Trigger 6 FIRES — and it fires only against Tier 1b.** The decisive new result (§1.3): the **linearisation** correction requires no `μ` re-basing at all — it uses wp1044's own contents and the model's own `w_j` — so Tier 1a's `ih` coefficient (`0.161 → 0.037567`) is exactly as well-founded as every other element of the vector. Trigger 6 is honoured by **deferring Tier 1b**, and it does **not** block Tier 1a. The criterion stands, unwithdrawn. |

**Reviewer disagreements adjudicated.**

1. **γ point estimate.** `REVIEW_dimensions` says the β-free spec returns **−0.409** ("the compiled −0.40 to 2 dp") and treats it as the spec the data prefer; `REVIEW_econometrics` says the current-vintage range is **−0.317 … −0.514** and that no spec is preferred because none is cointegrated. **This pass reproduces the econometrics column exactly** (β=1+trend: `s_gap +31.7306`, t +1.81 ⇒ γ = −0.3173) and gets **−0.2457 (t −1.63)** for β-free+trend, not −0.409 — while reproducing `REVIEW_dimensions`' own §3.3 β-free coefficients (`β = 1.8638` vs its 1.8262, `δ = 0.6155` vs 0.6303, `R² 0.9742` vs 0.9752). So the two reviews' γ tables are on different effective vintages, and `REVIEW_dimensions`' §3.4 "β free, trend → −0.409" is not reproducible from its own §3.3 regression. **Ruling: neither point estimate may be quoted. The disclosure is the range and the non-cointegration, which both reviews and this pass agree on.** `REVIEW_econometrics` is upheld on the substantive point ("the data prefer" is not established when the residual has a unit root).
2. **Replication of `results_imports.txt`.** `REVIEW_dimensions` reports `a1 = −0.2560` (exact match); `REVIEW_econometrics` and this pass both get `−0.2032`. **Unresolved as to cause** (candidate: the `dln_ih` alignment — this pass's `mean dln_ih = 0.5299` vs the reviewer's 0.5383). Recorded as an open question; it does not change any verdict, and it makes A8-as-assert indefensible three times over.
3. **Aggregate elasticity.** v1 says 1.073; both reviewers say 1.0222. **Both are wrong** — all three omit the mining recombination. The correct figure is **1.001828** (§1.4).
4. **`ib` content.** `REVIEW_dimensions` builds `μ_ib_nm = 0.3613` off `1 − omega_pib = 0.322`; `REVIEW_provenance` derives `μ_ib = 0.2263` from AU I-O and shows `omega_pib` is a price-frame deflator weight. **Provenance is upheld**: `1 − omega_pib` is `[inferred]` and is not used as a content anywhere in v2. The dimensions reviewer's *algebra* is adopted; its *input* is replaced.

---

## 1. D1 — the transcription error, against the primary source

### 1.1 What wp1044 actually says — `references/FR-BDF-update.pdf`, p. 82 `[stated, verbatim]`

> As in the initial specifications, import intensity-adjusted measures of aggregate demand (IAD) for
> non-energy and energy imports play an important role in the equations. **They are computed with
> weights based on INSEE input-output tables assuming imports can be directly re-exported**, as
> shown in equations (106) and (107).
>
> `D_MO,t   = 0.193 C_t + 0.106 CG_t + 0.276 I_B,t + 0.205 I_G,t + 0.161 I_H,t + 0.337 X_t`   (106)
> `D_MNRJ,t = 0.027 C_t + 0.008 CG_t + 0.007 I_B,t + 0.009 I_G,t + 0.001 I_H,t + 0.014 X_t`   (107)

Target and short-run equation, same page:

> `m*_O,t = β0 + d_MO,t + β1 (p_X,t − p_MO,t) + β2 (ws_t − q_N,t)`   (108)
> `Δm_O,t = Δd_MO,t + β1 (m_O,t−1 − m*_O,t−1) + ε_t`   (109)
>
> Table 3.8.4 (long run): `β0 = 4.70 (2.34)`, `β1 = 1.05 (1.16)`, `β2 = 0.56 (0.28)`, `R² = 0.87`.
> Table 3.8.5 (short run): `β1 = −0.12 (0.04)`, `R² = 0.87`.
>
> *"The coefficient of the import intensity-adjusted measure of aggregate demand for imports other
> than energy **is constrained to one in order to satisfy the balanced growth path condition**."*

Upper-case `C, CG, I_B, I_G, I_H, X` are **volumes**; lower-case are their logs (the paper's own
convention, e.g. Eq 104). So `d_MO = log(D_MO) = log(Σ_j μ_j D_j)`.

**The register's §1.-6 resolution criterion — *"resolve deliberate-vs-bug against the wp1044 Eq-107
recipe"* — is hereby DISCHARGED.** `[stated]`

### 1.2 The defect, derived from the source

wp1044 forms a **level** index and takes its log-difference. Linearising,

```
Δ d_MO,t  =  Δ log( Σ_j μ_j D_j )  =  Σ_j [ μ_j D_j / Σ_k μ_k D_k ] · Δln D_j        (SOURCE)
```

The effective coefficient on `Δln D_j` is `κ_j ≡ μ_j D_j / Σ_k μ_k D_k` — **self-normalising**,
`Σ_j κ_j = 1` **by construction of the index**, and **not** an assertion that `Σ_j μ_j D_j = M`
(the level mismatch is absorbed by the free constant `β0 = 4.70` in Eq 108).

`au_pac.mod:3316` writes instead

```
iad  =  Σ_j μ_j · (dln D_j − g_j)                                                     (AUSPAC)
```

i.e. `Σ_j μ_j Δln D_j`, which equals `Δ log(Σ_j μ_j D_j)` **only if all `μ_j` are equal**. They are
not: they span `0.106 … 0.337`, a factor of 3.2. **That is the defect, and it is visible against the
source without any appeal to `omega_pc`, to `w_m`, or to an exhaustiveness identity.**

**What this retracts from v1** (per review item 14): v1's `s_j = μ_j w_j / w_m` with `Σ s_j = 1`
"exactly, because `Σ_j μ_j D_j = M`" is **wrong**. The correct normaliser is `Σ_k μ_k D_k`, i.e.
`N ≡ Σ_k μ_k w_k`, **not** `w_m`. v1's §1.3 "content-exhaustiveness test" (`Σ w_j μ_j = 0.278` vs
`w_m = 0.23`, "+21.0% FAILED") tested a property the source never asserts and AUSPAC — a gap model
with no level constant — never needs. **Struck.** So is v1 §5.5 trigger 4.

### 1.3 The correction, and its two separable halves

Because `κ_j = μ_j w_j / N` with `N = Σ_k μ_k w_k`, **the normalisation cancels any common scale in
`μ`.** Two consequences, and they are the design:

* **The linearisation (D1) needs no import-content data.** Using wp1044's own `μ` and the model's own
  AU expenditure weights `w_j` gives a fully specified vector. No `omega_pc`, no AU I-O, no `μ_ih`.
* **Re-basing `μ` to Australia (D2) is a strictly separate, smaller move** — it changes the *relative*
  contents only.

Computed this pass `[stated, computed]`, with the mining leg handled per §1.5
(`μ_ib_nm = (μ_ib − w_ib_m·μ_ib_m)/(1 − w_ib_m)`, `μ_ib_m = omega_m_imp = 0.174`):

| leg | status quo `μ_j` | **T1a — linearisation only**<br>(wp1044 `μ`, AU `w`) | **T1b — + AU re-based `μ`** | T1a / sq | T1b / sq |
|---|---|---|---|---|---|
| c | 0.193 | **0.412810** | 0.4987 | **2.14×** | 2.58× |
| ib (generic, non-mining) | 0.276 | **0.153243** | 0.1658 | 0.56× | 0.60× |
| ih | 0.161 | **0.037567** | 0.0721 | **0.23×** | 0.45× |
| g | 0.106 | **0.082445** | 0.0591 | 0.78× | 0.56× |
| x | 0.337 | **0.327643** | 0.2138 | **0.97×** | 0.63× |
| ib (mining, new `s_iad_ne_ibm`) | 0.174 (`omega_m_imp`) | **0.087968** | 0.1201 | 0.51× | 0.69× |
| **recombined uniform-shock elasticity** | **1.05158** | **1.000000000** | **1.000000000** | | |

`N_iad_ne = 0.2571400000` (T1a) / `0.188352` (T1b).

**Leakage inside `w_m·dln_m`** — pp of GDP per 1% of the leg's *own* volume, i.e. the object that
enters `ln_Q_E` at `:3472` `[stated, computed]`:

| leg | status quo | T1a | T1b |
|---|---|---|---|
| **c** | **0.042481** | **0.098359** (2.32×) | 0.117136 (2.76×) |
| ib_nm | 0.047705 | 0.026847 (0.56×) | 0.029012 (0.61×) |
| ib_m | 0.007984 | 0.004036 (0.51×) | 0.005511 (0.69×) |
| ih | 0.035190 | 0.008241 (0.23×) | 0.015784 (0.45×) |
| g | 0.023265 | 0.019003 (0.82×) | 0.013912 (0.60×) |
| x | 0.073795 | 0.073513 (**1.00×**) | 0.048645 (0.66×) |

> **The linearisation delivers `(0.098359 − 0.042481)/(0.117136 − 0.042481) = 74.8%` of the total
> consumption correction, and requires no new data.** `[stated, computed]`

### 1.4 Why it hid — the *correct* arithmetic, and the two-error cancellation

All four prior documents (v1 and all three reviews) computed the aggregate elasticity from
`Σ w_iad_ne = 1.073` and `Σ w_iad_e = 0.058`, giving `0.95×1.073 + 0.05×0.058 = 1.02225`. **All four
omit the mining recombination.** Under a uniform +1% in every component *including* `dln_ib_m`:

```
iad    = 0.193 + 0.276·(1−0.21) + 0.161 + 0.106 + 0.337 + 0.174·0.21 = 1.051580
iad_e  = 0.027 + 0.007·(1−0.21) + 0.001 + 0.009 + 0.014               = 0.056530
dln_m  = 0.95 × 1.051580 + 0.05 × 0.056530                            = 1.001828
```

`[stated, computed]`. **The aggregate is within 0.18% of unit-elastic.** The accident is *tighter*
than anyone claimed — and it is **two errors cancelling**:

* the non-energy block over-responds by **+5.16%** against `beta_m_ne = 1.00`;
* the energy block under-responds by **17.7×** (`0.056530` against `beta_m_e = 1.00`, imposed at
  `:1843`, with `iad_e` entering `:3370` at a literal unit coefficient) `[stated]`.

This is exactly the pattern register §5.44 records for the marginal-content design, and it has a
**hard sequencing consequence**:

> **Fixing the non-energy twin alone takes the aggregate elasticity from `1.001828` to
> `0.95×1 + 0.05×0.056530 = 0.952826` — a 4.7% *degradation*, worse than the 0.18% it started with.
> The two twins must move in the same commit.** `[stated, computed]`

Nothing in v1 or in the three reviews contains this. It is the single most important design
constraint in the document.

### 1.5 The mining leg

`:3313` asserts *"Mining capex is import-heavy: strip it from the generic `dln_ib` term…"*.
`omega_m_imp = 0.174` against `w_iad_ne_ib = 0.276` `[stated]`: on the compiled parameters mining
capex is **less** import-intensive than generic business investment. Holding total `dln_ib` fixed and
shifting composition toward mining changes `iad` by `w_ib_m·(0.174 − 0.276) = −0.02142` per 1%
`[stated, computed]`. The **netting is correct** (a rise in `dln_ib_m` with non-mining unchanged
still raises `iad` by `+omega_m_imp·w_ib_m = +0.0365`); the falsified claim is the *relative* content.
Corroborated on AU data: `omega_m_imp = 0.174` sits below AU private-GFCF `μ = 0.2263`
(`io_import_content_derive.py`) `[stated, computed]`. The same false "higher import content" wording
appears in three documentation files (§5.4 T3-5).

`omega_m_imp` is **not free to rescale** — `:1727` uses it as a genuine content in
`phi_mcapex_dom = (1 − omega_m_imp)·m_ib = 0.553980` `[stated]`. The fix therefore introduces a
separate share parameter at the `iad` use site (§5.2), and the generic leg carries `μ_ib_nm`
(review item 5), which preserves the total: `μ_ib_nm·w_ib(1−w_ib_m) + μ_ib_m·w_ib·w_ib_m = μ_ib·w_ib`
exactly.

### 1.6 AUDIT L7 (2026-06-11) — the standing contrary ruling, engaged

`research/MODEL_HISTORY_AND_FINDINGS.md:478` `[stated, verbatim]`:

> **AUDIT L7 (2026-06-11)**: these are IMPORT-CONTENT coefficients per demand component (wp1044
> Eq 106), NOT shares of imports — they need not (and do not) sum to 1 (here 1.073; wp1044's own sum
> is 1.278). The audit's sum-to-1 expectation was mistaken.

**L7 is right on every clause it states, and incomplete on the one it does not.** They *are*
contents; `Σ_j μ_j` is 1.278 in the source and has no accounting referent; and a 2026-06 expectation
that *contents* sum to 1 *was* mistaken. What L7 did not check is **where wp1044 puts them** — Eq
(106) is a level index, log-differenced at Eq (109), so the growth coefficients are `μ_j D_j/Σ_k μ_k D_k`
and *those* do sum to 1. `au_pac.mod:1821`'s "NOT shares — need not sum to 1" is therefore a
**faithful record of a ruling that was correct about the nouns and wrong about the slot**, not a
careless comment. T0-a says so in terms, so the reasoning does not come back.

Note also `1.278 − 1.073 = 0.205` **exactly** — the whole of the `Σ ≈ 1` coincidence in the
non-energy vector is the arithmetic of the dropped `IG` leg (§2.2).

### 1.7 Rescues tested — four, all refuted

* **A — `iad` is a pp-of-GDP contribution.** Refuted at `:3350` (literal unit coefficient beside
  `dln_m_ne`) and independently at `:3328`/`:3342`/`:3346` (`ln_d_iad_ne` must be an import
  log-level, since `m_ne_gap = ln_m_ne_eq − ln_m_ne_level` and `ln_m_ne_level` accumulates
  `dln_m_ne`). The source agrees: Eq (109) puts `Δd_MO` at a hard unit coefficient beside `Δm_O`.
* **B — the weights already *are* shares, only the values are foreign.** Inverting,
  `μ_j = κ_j·w_m/w_j` implies **58.7%** import content for Australian dwelling investment and
  **7.7%** for consumption `[stated, computed]`. Refuted, and independently by AU I-O
  (`μ_ih ≤ 0.2263`, `μ_c = 0.1708`).
* **C — `iad` is `Δln` of a *geometric* index `Π_j D_j^{κ_j}`, so `κ` are free elasticities.**
  (`REVIEW_dimensions` §1.5.) Refuted at site B: `κ_c = 0.193` with `beta_m_ne = 1` says a permanent
  +1% in consumption raises the **long-run** import target by 0.193%, so consumption's import
  intensity falls permanently and without bound — inconsistent with `M = Σ μ_j D_j` at stable `μ`.
* **D — a missing `×100` bridge on the RER leg of `ln_m_ne_eq`.** Chased in v1 and **REFUTED**;
  confirmed here and by both technical reviewers. `ln_d_iad_ne` is FRACTION-class, per the
  shocks-block units doctrine at `:4551-4556`, the `×100` bridge at `:3223`
  (`tb_gap = 100*(…)`), `:3206` (`ln_XN = ln_x_level + p_X_level/100`), and — decisively —
  `:3342`'s own `s_bar/100`, which would be incoherent if its leg were percent-class `[stated]`.
  **There is no missing `×100`. D4 does not exist.** The `100×` in the estimator's γ recovery lives
  in the estimator, not the model (§3.4).

**D1 = BUG.**

---

## 2. D2 — foreign provenance, never re-based

### 2.1 The values are wp1044's, verbatim

Compare Eq (106) with `au_pac.mod:1822-1826` `[stated]`: `0.193 / 0.276 / 0.161 / 0.106 / 0.337`
against `C / I_B / I_H / CG / X` — identical, unscaled. Two in-repo artefacts assert otherwise:

* `documentation/_provenance/paper_redraft/4-8-trade.md:76` — *"0.193 | **wp1044 values scaled to AU**"*
* `research/MODEL_HISTORY_AND_FINDINGS.md:478` — *"`w_iad_ne_c = 0.193` etc. — **wp1044 values scaled to AU**"*

`[stated]`. **Both are false.** This is the strongest single piece of evidence for D2's substance:
the repo believes these were re-based, and they were not. Check-G class.

Provenance in the `.mod` itself: `wp1044` appears at `:1827` (the **energy** twin) and `:4540`
(business investment). **The non-energy weights at `:1822-1826` carry no citation at all** `[stated]`.

### 2.2 Two transcription slips, both now checkable against the source

* **`IG` (0.205) was dropped from the non-energy vector.** wp1044 has six legs; AUSPAC has five. The
  missing one is the source's **second-largest** coefficient. AUSPAC has a live `dln_ig` (`:3456`,
  `:3472`, `w_gi = 0.04`) `[stated]`, so the leg exists and is simply not read.
* **The energy twin's `_g` is mis-mapped.** Eq (107) gives `CG = 0.008` and `IG = 0.009`.
  `w_iad_ne_g = 0.106` is correctly wp1044's **CG**; but `w_iad_e_g = 0.009` is wp1044's **IG**,
  not CG's 0.008 `[stated]`. The two twins map the same model variable `dln_g` (government
  *consumption*, `:3439`) to two different source columns. Immaterial in magnitude, material as
  evidence of a copy never checked against the source. (Arithmetic check: `Σ` energy = 0.066 in the
  source; AUSPAC's 0.058 = 0.066 − 0.008, i.e. CG dropped and IG kept.)

**Also new, and outside the weight vector** `[stated]`: `estimate_trade_imports.m:145-148` cites
`wp1044 0.06` for the EC speed, `wp1044 1.5` for the LR income elasticity, `wp1044 -0.4` for the RER
elasticity and `wp1044 0.23` for the AR(1). **None of the four appears in wp1044's import block.**
Eq (108) puts a *literal 1* on `d_MO` (not 1.5) with `β0 = 4.70`, `β1 = 1.05`, `β2 = 0.56`; Eq (109)
gives `β1 = −0.12` (not 0.06) and has **no AR(1) term at all**. Four unsourced attributions in the
production estimator's own header. Register item, not a fix in this pass.

### 2.3 The AU comparison, re-anchored off `omega_pc` (review item 15)

`omega_pc = 0.2162` (`:1549`, *"import content of HFCE … ABS 5209 I-O, direct+indirect"*) has **no
reproducing artefact** — every in-repo mention reads it, and `data/build_io_bridge.m`, the only
script that opens `io_tables_australia.xlsx`, does not emit it. Its provenance is contradicted three
ways, including `documentation/_provenance/paper_redraft/4-12-choices.md:95`, which lists it under
*"Parameters imported from FR-BDF (wp736/wp1044)"* `[stated]`. And it is a **price-frame** deflator
weight (`:2427` `p_C_star_level = (1 − omega_pc)·pQ_level_nm + omega_pc·p_M_ne_level`), the exact
frame objection v1 levelled at `1 − omega_pib` and then waived for `omega_pc`.

**v2 does not use it as an anchor.** The `0.118910` headline is retired. Because the fix is a
*normalisation* (§1.3), no AU content anchor is required for D1 at all — which is why the reviewer's
attack on the anchor does not rescue the status quo: `REVIEW_provenance`'s independently derived,
normalisation-based consumption leakage is `0.114694`, within 3.5% of v1's `omega_pc`-based
`0.118910`, and this pass's T1b figure is `0.117136`. The finding survives the anchor's collapse.

Cross-checks, all `[inferred]` or `[stated]` as marked: `w_nm_m = 0.171851`
(`data/io_bridge_coefficients.csv`, emitted by `build_io_bridge.m:130,170` as
`leak_C = 1 − Σ(B·f_C)/Σf_C` = imports **plus product taxes**) `[stated]`; `1 − omega_pib = 0.322`
`[inferred]`, a price-frame residual, **not used anywhere in v2**.

### 2.4 The AU contents, and why they are not promotion-grade

`research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py` (written by `REVIEW_provenance`) was
re-run this pass. It self-validates against the committed artefact — `leak_C = 0.171851` reproduces
`io_bridge_coefficients.csv`'s `w_nm_m` to 6 dp `[stated]` — and returns:

| column | `μ` | `va` | resid (tax/other) |
|---|---|---|---|
| C | **0.1708** | 0.8281 | +0.0011 |
| G | **0.0557** | 0.8920 | +0.0522 |
| GFCF private | **0.2263** | 0.7154 | +0.0582 |
| GFCF govt | **0.1968** | 0.6977 | +0.1055 |
| X | **0.1396** (0.1611 incl. re-exports) | 0.8300 | +0.0304 |
| INV | 0.7795 | 0.4059 | −0.1854 |

vs wp1044: `c` 1.13×, `ib` 1.22×, `ih` 0.71×, `g` **1.90×**, `x` **2.09×**, `ig` 1.04×
`[stated, computed]`. The export row is the story and it is structural: wp1044 says its weights
assume *"imports can be directly re-exported"* — a European integrated-supply-chain premise, against
Australian exports that are bulk iron ore, coal, LNG and agriculture.

**Why this is not yet a promotion basis** — four reasons, all disqualifying on their own:

1. **`μ_ih` is unobtainable in-repo.** The workbook splits GFCF by **institutional sector** (private
   457,042 / public corporations 41,224 / general government 108,042), **not by asset type**
   `[stated]`. Dwellings cannot be separated from business investment; both would ride private GFCF
   at 0.2263. This is v1's own §5.5 trigger 6 and it **fires**. An asset-type split needs a new ABS
   pull (5209 GFCF-by-asset class); no in-repo artefact substitutes.
2. **Frame.** Single-year (2021-22) nominal basic-price I-O against `w_j` that are chain-volume
   expenditure shares over 1993-2026. Only the `C` column closes (`va + μ + resid = 1` to +0.0011);
   `G`, `GFCF` and `X` carry residuals of 0.052 / 0.058 / 0.030 from the product-vs-industry
   mismatch inherited from `build_io_bridge`'s `v_i/x_i` construction.
3. **No tracked, regenerable artefact.** The derivation lives in a review script, not in
   `build_io_bridge.m`, and emits nothing to `io_bridge_coefficients.csv`. Promoting values from an
   untracked one-off is precisely the staleness failure mode.
4. **It buys only 25%** of the consumption correction (§1.3) — while moving four more legs and
   therefore raising, not lowering, the root-displacement risk against a 0.0396%-of-level band.

**D2 = BUG (verdict); DEFER (fix).** It is real, provable, and falsely disclosed — and it is *not*
ready to land. §5.4 T3-6 opens the register items; §5.4 N4 specifies the `build_io_bridge.m`
extension that would make it ready.

---

## 3. D3 — estimator mis-specification

### 3.1 Which estimator is production

| file | writes | status |
|---|---|---|
| `estimate_trade_imports.m` | `results_imports.{mat,txt}` (23-Jul-2026) | one-step; the D3-broken spec. Supplies **nothing** to the `.mod`, but `results_imports.mat` is read by `make_rdp_decompositions.m:492`, so it drives the paper's import decomposition `[stated]` |
| `estimate_trade_imports_dl.m` | **nothing** — 162 lines, no `fopen`, no `save(` `[stated]` | **production**: `b0_m_ne = 0.0480`, `b1_m_ne = 0.0804` (promoted 2026-07-24) |
| `estimate_trade_imports_dl_precovid.m` | — | feeds `report_precovid_robustness.m`; **absent from v1 entirely** |

So the D3 mis-specification does **not** contaminate `b0_m_ne`/`b1_m_ne`. It contaminates the RDP
figure and the `.mod` provenance comments that rest on mis-read output.

### 3.2 v1's re-diagnosis is WITHDRAWN (review items 1, 8)

v1 claimed the HP substitution makes the regression identify `b0·(β−1)` rather than `b0·β`, so
`a₂ = −0.0044 (t = −0.34)` *confirms* `β = 1` and `β̂ = 1 + a₂/b₀ = 0.9828 ± 0.0508`.

**The step that fails** is v1's `ln_m_trend ≈ ln_d_iad + δ·t + const`. HP1600 extracts `ln_m`'s
**own** trend, which under the long-run relation is `β·τ`, not `1·τ`. Assuming it is `1·τ` to
conclude `β̂ ≈ 1` is circular. v1 pre-registered the test and it **fails on the real data**:

| HP-absorption regression `HP1600(ln_m)·100 ~ …` | v1's prediction | REVIEW_dim | REVIEW_econ | **this pass** |
|---|---|---|---|---|
| coefficient on `ln_d_iad·100`, with trend | ≈ 1.0 | 1.6442 | 1.6778 | **+1.6815 (se 0.1326)** |
| `R²` | > 0.99 | 0.9738 | 0.97325 | **0.9732** |
| coefficient, no trend | — | 3.1325 | 3.1656 | **+3.1700** (R² 0.9426) |

`[stated, computed]`, N = 130. Three independent replications, none ≈1, none R² > 0.99. By v1's own
adjudication rule the derivation is not established. `REVIEW_econometrics`' Monte Carlo shows the
proposed recovery is **degenerate** — it maps a true β ∈ [0.25, 3.00] into a reported [0.93, 1.07],
so it cannot fail to "confirm" 1 — and the 95% indirect-inference set for β at the observed `a₂` is
the entire grid.

> **v1 §0 row 3, §3.2, §3.3 and §3.4's "supported, not merely imposed" are withdrawn in terms.
> `β̂ = 0.9828 ± 0.0508` is void. The scouting note's `β̂ = −0.0173` is equally void — it reads ≈0 as
> an elasticity where v1 read ≈0 as a confirmation. The regression is silent about β.**

### 3.3 The root defect: half-demeaned `iad_data` (review item 3)

`estimate_trade_imports*.m:81-83` (and `_dl.m:91-93`, `_dl_precovid.m:95-97`) build

```matlab
iad_data = w_iad_ne_c*dln_c_full + w_iad_ne_ib*dln_ib_full + w_iad_ne_ih*dln_ih_aligned
         + w_iad_ne_g*dln_g + w_iad_ne_x*dln_x;
```

`dln_c_full`/`dln_ib_full` come from `dynare/estimation_data.mat`; the other three come raw from ABS.
**The two `estimation_data` series are DEMEANED and the three ABS series are RAW** `[stated]`:
`estimation_meta.mat`'s `meta.demean_values` records `dln_c_mean = 0.75962572` and
`dln_ib_mean = 1.24296503` %/q, and both series have sample mean exactly 0 in the file — verified
directly this pass. Leg means over the estimation window `[stated, computed]`:

| leg | mean %/q | source | de-drifted? |
|---|---|---|---|
| `dln_c` | **+0.0015** | `estimation_data.mat` | **YES (0.7596 removed)** |
| `dln_ib` | **+0.0266** | `estimation_data.mat` | **YES (1.2430 removed)** |
| `dln_ih` | +0.5299 | raw ABS `A2304098T` | no |
| `dln_g` | +0.8879 | raw ABS `A2304080V` | no |
| `dln_x` | +0.9568 | raw ABS `A2304114F` | no |
| `dln_m` (LHS) | +1.4608 | raw ABS `A2304115J` | no |

> `mean dln_m − mean iad_data = +0.9513 %/q` — the entire "import-penetration trend" — of which
> `0.193×0.75962572 + 0.276×1.24296503 = 0.489666` is a **pure demeaning artefact: 51.5%**.
> `[stated, computed]`

**v1 §3.5 item 1 ("the estimator uses raw `dln_j`") is factually wrong for 2 of 5 legs and is
retracted**, and with it v1's forward quotation of `results_imports_dl.txt`'s *"import-penetration:
imports outgrow demand 3.8%/yr"*, which is ~2× overstated.

The consequence is the real identification failure: `ln_d_iad` becomes **a deterministic trend in
disguise**, `corr(ln_d_iad, t) = 0.9337` `[stated, computed]`, so β and δ are collinear. Freeing β:

```
ln_m·100 ~ 1 + β·(ln_d_iad·100) + t + s_gap    β = +1.8638 (se 0.1286)  δ = +0.6155  R² 0.9742  t(H0 β=1) = +6.72
ln_m·100 ~ 1 + β·(ln_d_iad·100)     + s_gap    β = +3.1610 (se 0.0638)                R² 0.9505  t(H0 β=1) = +33.85
```

`1.8638 × 0.4905 + 0.6155 ≈ 1.53` against `mean dln_m = 1.46` — **β and δ are splitting one common
drift.** Dropping the trend nearly doubles β̂.

### 3.4 β and γ: what the data can and cannot say

**β — not identified, in any specification.** Across the three replications β̂ spans **0.29 → 3.16**
purely as a function of the detrending choice, each confidence interval excluding others, and `ln_m`
and `ln_d_iad` are **not cointegrated** in any form tested. ADF(4), this pass `[stated, computed]`:

| series | deterministics | ADF t | reference cv |
|---|---|---|---|
| `100·ln_m` | const + trend | −1.54 | DF 5% ≈ −3.45 |
| `ln_d_iad` | const + trend | −2.18 | DF 5% ≈ −3.45 |
| `penratio = 100·ln_m − ln_d_iad·100` | const + trend | −1.32 | DF 5% ≈ −3.45 |
| **`z` (Step-1 residual, β imposed)** | const | **−1.22** | **EG imposed-β ≈ −3.4** |
| `s_gap_proxy` | const | **−3.86** | DF 5% −2.89 — **stationary ✓** |
| Step-2 `t` on `z(-1)` | — | **−2.24** | **Banerjee/MacKinnon ECM 5% ≈ −3.8** |

> **`beta_m_ne = 1.00 (imposed)` is correct as written — and it is wp1044's own restriction**
> (Eq 108's literal unit coefficient; Eq 109 *"constrained to one in order to satisfy the balanced
> growth path condition"*). **`:1834` gets NO EDIT.**

**γ — the two corrections stand; the point estimate does not.**

*Units.* `s_gap_proxy = ln_twi − HP1600(ln_twi)`, `prepare_trade_price_data.m:163`, *"units: log
points (small)"* → FRACTION `[stated]`; measured this pass **sd 0.0564, max |·| 0.2136**. The
estimator's LHS and `ln_m_centered` are PERCENT. `gamma_m_ne` multiplies a fraction inside a
fraction-class gap (§1.7 D), so it is dimensionless. **`÷100` required.**

*Sign.* `s_gap_proxy` is built from the RBA TWI, **up = APPRECIATION**; the model's `s_gap` is **up =
DEPRECIATION** (`:1376`, `:1408`). The required flip is written down in the same folder —
`estimate_rer_commodity.m:9-12` — **and the two trade estimators never apply it** `[stated]`.

⇒ `results_imports_dl.txt`'s annotation *"gamma WRONG-SIGNED (+) → AU cannot identify relative
price"* **is false**, and that retraction is D3's genuine contribution.

**But the replacement number is not available.** γ in model convention, across every specification
run by anyone `[stated, computed]`:

| specification | this pass | REVIEW_econ | REVIEW_dim | committed artefact |
|---|---|---|---|---|
| dl Step-1, β imposed = 1, trend (**production spec**) | **−0.317 (t 1.81)** | −0.317 (t 1.81) | −0.553 (t 3.27) | −0.548 (t 3.26) |
| + mining-boom ramp | −0.329 (t 2.09) | −0.329 (t 2.09) | — | −0.556 (t 4.11) |
| β free + trend | −0.246 (t 1.63) | — | −0.409 (t 2.75) | — |
| β free, no trend | −0.146 (t 0.70) | — | −0.189 (t 0.91) | — |
| pre-COVID | — | −0.372 (t 2.58) | — | −0.541 (t 3.87) |
| post-2000 | — | −0.514 (t 2.55) | — | — |
| correctly-specified levels one-step ECM | — | — | −1.684 (t 2.34) | — |
| the D3-broken one-step (HP `ln_m`) | **−1.207** | — | −0.733 | −0.737 |

**Range −0.15 … −1.68, a factor of eleven; the production spec is *insignificant* on the current
vintage; and every t-ratio above is non-standard because the Step-1 residual has a unit root.**
`REVIEW_econometrics`' Monte Carlo adds that the estimator attenuates a true γ = −0.55 to
−0.02…−0.07 (10–35×), for a transparent reason: with an EC half-life ≈ 14 quarters, imports never
approach their RER-implied long run while `s_gap_proxy` is a fast HP gap that has already reverted.

> **`au_pac.mod:1835`'s conclusion — "AU can't identify it" — is VINDICATED. Only its stated reason
> is wrong. TIER 2 IS WITHDRAWN. T0-c retracts the rationale, discloses the range, and keeps
> `−0.40` as CALIBRATED-DISCLOSED.**

*Balance, per `REVIEW_econometrics` §5.2(v):* v1 applied the flip to the export block's `b3_x`
(`−7.5603 → +0.0756`, "close to the imposed 0.10") but not to `gamma_x`, which flips to **−0.108**
against a compiled `+0.4` — **wrong-signed after the flip**. Both export coefficients are
insignificant (t = −1.14, +0.57). v1's selective export "corroboration" is **withdrawn**; the export
block is a register item (§5.4 T3-7), not evidence here.

### 3.5 Everything else wrong with `iad_data` vs the model's `iad`

The model side is **clean**: all five `iad` legs are de-drifted (`g_c = g_ib = g_ih = g_g = g_x =
g_m = g_y = 0.75`), `dln_ib_m` is SS = 0 by construction (`:2562`), so `iad` has SS = 0 and
`ln_d_iad_ne` is comparable term-by-term with `ln_m_ne_level` `[stated]`. The defects are all in
the estimated object:

1. **Half-demeaned drift** (§3.3) — the root.
2. **No mining-capex split.** Offset from the model's `iad` = `w_ib_m·(w_iad_ne_ib − omega_m_imp)·dln_ib_m
   = 0.02142·dln_ib_m`, and `dln_ib_m` swings by tens of percent through 2005-2013 `[stated, computed]`.
3. **Aggregate `dln_m` regressed with non-energy weights** (documented; 95% share).
4. **NaN carry-forward** (`:97-101`): `ln_d_iad(t) = ln_d_iad(t-1)` on a missing `iad` — a silent
   level break that further reduces the accumulator's drift.
5. **The model has no import-penetration trend at all** (`g_m = g_y`) while every estimator fits a
   `δ`. Any coefficient estimated conditional on `δ` is being promoted across a basis change
   (`REVIEW_dimensions` §1.2). Disclosure, not a defect.

### 3.6 Artefact-provenance defects (Tier-3 Leg-E class)

* `results_imports_dl.txt:2` names generator `run_imports_dl_withfile.m`, **which does not exist in
  the tree**; `estimate_trade_imports_dl.m` contains no `fopen`/`save(`; and
  `data/check_estimation_vintage.m:64` registers the pair `'estimate_trade_imports_dl' →
  'results_imports_dl.txt'` `[stated]`. **The artefact behind two compiled parameters has no in-repo
  generator.**
* That artefact **prints an impossible statistic**: Step 1 reads `trend +0.9489 (t=+0.00)` for a
  coefficient in a regression with `R² = 0.931`. This pass's replication of the same regression
  gives **t = +40.95** (`REVIEW_dimensions`: +42.03) `[stated, computed]`. v1 quotes this file four
  times.
* `results_imports.txt` is **not reproducible on the current data**, and worse: **two faithful
  re-implementations disagree with each other** (§A, adjudication 2). The artefact must be
  regenerated by a script that exists before anything is quoted from it again.
* `make_rdp_decompositions.m:497,500` uses **wrong date grids** — `vol_dates_m = datetime(1959,10,1)`
  (1959**Q4**, true 1959Q3) and `est_dates_m = datetime(1993,1,1)` (1993**Q1**, true 1993Q2, which
  `estimate_trade_imports.m:40` reads properly from `M.meta.sample_start`) `[stated]`. The two errors
  compound into a **two-quarter relative misalignment** between `dln_c`/`dln_ib` and `dln_m`.
  `REVIEW_econometrics` measures `corr(iad, dln_m)` = +0.5351 correct vs +0.2392 as-coded;
  `REVIEW_dimensions` measures the mis-aligned regression at `a1 = −0.2160`, `a3 = +27.40`. The RDP
  import decomposition is therefore wrong for **three** independent reasons (this, the hardcoded
  weight copy at `:506`, and the D3-broken `results_imports.mat` at `:492`).

**D3 = BUG** — the estimator is mis-specified in more ways than the brief listed. It is **not** the
root defect of the *import block*; it is the root defect of the *evidence about* the import block,
and its correct consequence is that **β and γ cannot be estimated here at all**.

---

## 4. W2 — the experiment, revised

**Purpose has changed.** Because no specification on this data identifies β (§3.4), the experiment
**cannot adjudicate the weight basis**. That is settled by wp1044's construction (§1.2) and by AU
I-O. The experiment's job is now: (i) **measure** what the change does to fit, residual size and
sample; (ii) **produce** a tracked AU content artefact for the deferred Tier 1b; (iii) **document**
the vintage drift that makes the committed artefacts unquotable. v1's §5.5 triggers 2 and 3 ("basis
(c) must fit better") are **deleted** as decision criteria — see §5.5.

**New file: `data/pac_blocks/iad_basis_experiment.m`** — implementers write it; the **main session**
runs it. It is a MEASUREMENT script: asserts confined to data-integrity preconditions.

### 4.1 Hard I/O contract (unchanged from v1, and it was right)

* **MAY write, and only these:** `data/pac_blocks/results_iad_basis_experiment.{txt,mat}`,
  `data/import_content_au.csv`.
* **MUST NOT write** `results_imports.{txt,mat}`, `results_imports_dl*.{txt,mat}`,
  `io_bridge_coefficients.csv`, `trade_price_data.mat`, or **anything under `dynare/`**.
* **MUST NEVER touch `dynare/estimation_data.mat`** — gitignored and unrecoverable.
* Enforce in code (v1's guard, retained verbatim):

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

Open the `.mat` inputs read-only (`load`, never `save` to those paths).

### 4.2 Sample discipline

One sample for all bases: build the aligned panel, form the union-of-NaN mask across **every** series
any basis uses (all five `dln_j`, `dln_ib_m` if available, `ln_m`, `s_gap_proxy`, and their lags),
apply it everywhere. Report span and `N` once; **assert `N` identical across bases** (A5).

### 4.3 Deriving the AU import contents — for the ARTEFACT, not for promotion

Port `research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py` to MATLAB (it is the
specification; it already self-validates against `w_nm_m = 0.171851`). Reuse `build_io_bridge.m`'s
local helpers **without editing it or its tracked CSV**; add the imports analogue
`M̂ = diag(imp_i/x_i)`, `μ_j = Σ(M̂·L·f_j)/Σf_j` using the `P6` row.

Emit `data/import_content_au.csv` with, per column, `μ_j`, `va_j`, `tax/other residual`, direct
content, and a **provenance flag**. Mandatory flags:

| leg | source | flag |
|---|---|---|
| c | derived `μ_c` (headline); `omega_pc = 0.2162` and `w_nm_m = 0.171851` as cross-checks | `IO-DERIVED` / both cross-checks `[inferred]` |
| ib | derived private-GFCF `μ` | `IO-DERIVED (private GFCF)` |
| ih | derived private-GFCF `μ` | **`PROXY — GFCF total; ASSET SPLIT UNAVAILABLE (institutional-sector columns only)`** |
| g | derived `μ_g` | `IO-DERIVED` |
| x | derived `μ_x`, **and** `μ_x` incl. re-exports | `IO-DERIVED` — print both |
| ig | derived `μ_ig` | `IO-DERIVED` |
| ib (mining) | `omega_m_imp = 0.174` | `MODEL — CALIBRATED, no artefact` |

⚠ **Do not use `1 − omega_pib = 0.322`.** It is a price-frame deflator residual (`:1559`), `[inferred]`,
and its complement includes net taxes and other-sector content. Removed from v2 entirely.

### 4.4 The bases

Coefficient vector `κ_j` applied to `dln D_j`, with the mining leg always split per §1.5:

* **(a) STATUS QUO**, two variants so §3.3/§3.5 are measured, not confounded:
  * **a1 `estimator-faithful`** — exactly `estimate_trade_imports.m`'s `iad_data`: `dln_c`/`dln_ib`
    **as they come (demeaned)**, `dln_ih`/`dln_g`/`dln_x` raw, no mining split, NaN carry-forward.
    Report deviation from `results_imports.txt` (**REPORT, not assert** — A8, §4.7).
  * **a2 `model-faithful`** — **first add back** `meta.demean_values.dln_c_mean` and
    `dln_ib_mean` to those two legs, **then** subtract each leg's sample mean `ĝ_j`; plus the mining
    split. Without the add-back it double-subtracts on 40% of the vector (review item 3). If no
    `dln_ib_m` series is available, print `MINING SPLIT OMITTED — no dln_ib_m series`.
* **(b) RAW-CONTENT SHARE, `κ_j = μ_j w_j / w_m`** — **DIAGNOSTIC ONLY, not a promotion candidate.**
  This is v1's basis (b) and it is *not* the source's object (§1.2). Its only value is that
  `Σκ_j` measures the frame gap between nominal basic-price I-O and chain-volume expenditure shares:
  report `Σ_j w_j μ_j` vs `w_m` and label it **"frame gap — a measurement, not a test"**.
* **(c) NORMALISED — `κ_j = μ_j w_j / Σ_k μ_k w_k`** — the source's own linearisation (§1.2). Run in
  **two variants**, which is the design's core:
  * **c-FR (= Tier 1a)** — `μ` = wp1044's Eq (106)/(107) contents, `w` = the model's. **The promotion
    candidate.** Needs no AU content data.
  * **c-AU (= Tier 1b)** — `μ` re-based to §4.3. Report only.
* **(c′) SEVEN-LEG** — add `dln_ig` (`w_gi = 0.04`, `μ^FR_ig = 0.205` / `μ^AU_ig = 0.1968`) and, if an
  inventories series exists, the inventories leg. Report-only; sizes the coverage gap.
* **(d) D3-FIXED SPECIFICATION** — §4.5, run for (a1), (c-FR) and (c-AU).

Every basis prints its **energy twin** alongside, normalised the same way, and the **recombined
aggregate** `w_m_ne·iad + w_m_e·iad_e` under a uniform +1% — the statistic §1.4 shows everyone got
wrong.

### 4.5 Specification (d): levels Engle-Granger, with the identification caveat up front

The choice of levels-EG over "HP both sides" **survives** and is now empirically justified:
`REVIEW_econometrics` §6.1 shows HP-both-sides returns `β̂ = 1.47`, CI [1.07, 1.87] — a *confident*
answer that is a two-sided-filter artefact.

The report must **open** with the finding, not bury it:

```
IDENTIFICATION NOTE: beta is NOT identified on this data. Across detrending choices beta_hat
spans 0.29-3.16, ln_m and ln_d_iad are not cointegrated in any form tested (Step-2 t on z(-1)
= -2.24 vs a Banerjee/MacKinnon ECM 5% cv near -3.8), and corr(ln_d_iad, t) = 0.93. Steps 1b
below measure the DISPERSION of beta_hat across specifications. They do NOT test beta = 1.
All t-ratios in Step 1 and Step 1b are NON-STANDARD under no cointegration.
```

* **Step 1 (β imposed = 1)** — `penratio = (ln_m − ln_d_iad)·100 = c + δ·t + γ_p·s_gap_proxy + z`.
  Report `δ`, `γ_p`, `t`, `R²`, `N`.
* **Step 1b (β free) — GATED DIAGNOSTIC.** Run it, but print `β̂`, `se`, `t(H0: β=1)` **only
  alongside** the EG residual ADF verdict and the flag `NON-STANDARD t — residual I(1)`. If the ADF
  fails to reject a unit root, print `NO COINTEGRATION — beta_hat is a descriptive statistic, not an
  estimate.` v1's sentence *"the clean answer to 'was `beta_m_ne = 1.00` imposed against the data or
  supported by it?'"* is **deleted**.
* **Step 2 (ECM)** — `(dln_m − iad_data) = c + a·z(-1) + b·dln_m(-1)`; report `b0 = −a`, `b1`, `R²`,
  `N`, and the `t` on `z(-1)` **against the ECM-form critical value**, which is the cointegration
  test that matters.
* **One-step D3-broken control**, basis (a1) only, printing both the as-coded recoveries and the
  corrected ones (`÷100` + sign flip), with the corrected numbers labelled
  `NOT AN ESTIMATE OF gamma — see the identification note`.

### 4.6 What every basis prints

```
BASIS <id> : <name>                                  [sample YYYYQq-YYYYQq, N=<n>]
  kappa (non-energy)      c=<> ib=<> ih=<> g=<> x=<>   ib_m=<>     RECOMBINED=<>
  kappa (energy)          c=<> ib=<> ih=<> g=<> x=<>               RECOMBINED=<>
  AGGREGATE dln_m elasticity to a uniform +1% = <>     [status quo 1.001828; target 1.000000]
  content provenance      c=<flag> ib=<flag> ih=<flag> g=<flag> x=<flag> ib_m=<flag>
  LEAKAGE inside w_m*dln_m (pp of GDP per 1% of the leg's OWN volume):
      c=<> ib_nm=<> ib_m=<> ih=<> g=<> x=<>
    -- consumption headline: <>   [status quo 0.042481; T1a 0.098359; T1b 0.117136]
  FRAME GAP (diagnostic)  Sum_j w_j*mu_j = <>  vs w_m = 0.23  (<>%)   -- a measurement, not a test
  STEP 1  (beta imposed 1)  delta=<> %/q  gamma_p=<> (t=<>)  R2=<>
      gamma DIMENSIONLESS = gamma_p/100 = <>
      gamma MODEL CONVENTION (sign-flipped) = <>   [compiled -0.40; audit range -0.15..-1.68]
  STEP 1b (beta free, GATED)  beta_hat=<> (se <>)  t(H0 b=1)=<>  [NON-STANDARD]
                              cointegration verdict: <REJECT / FAIL TO REJECT>
  STEP 2  (ECM)  b0=<> (t=<> vs ECM 5% cv -3.8)  b1=<>  R2=<>   [compiled b0=0.0480 b1=0.0804]
  RESIDUALS  sd = <> %/q = <> FRACTION   [compiled eps_m_ne stderr 0.01]
             DW=<>  LjungBox(4) p=<>  JarqueBera p=<>
             ADF(z): stat=<>   cv: DF(univariate) -2.89 | EG imposed-beta -3.4 | EG estimated-beta -3.9
             max|resid| = <> at <YYYYQq>
  VINTAGE ROW  vs the 2026-07-23 artefact: max abs coefficient deviation = <>, N now/then = <>/<>
```

Three standalone diagnostics, printed once:

* **HP-absorption (now a REFUTATION record, not a proof).** Regress `HP1600(ln_m)·100` on
  `[1, t, ln_d_iad·100]`. Print the coefficient, `se`, `R²`, and the fixed line:
  `PRE-REGISTERED PREDICTION (IAD_AUDIT v1 §4.6) WAS ~1.0 with R2>0.99. IT FAILED (three
  independent replications: 1.6442 / 1.6778 / 1.6815, R2 ~0.973). The v1 recovery beta_hat =
  1 + a2/b0 is VOID. This line is a regression test that the refutation still holds.`
* **Demeaning audit.** Print `meta.demean_values.dln_c_mean`, `dln_ib_mean`, each leg's sample mean,
  `mean dln_m − mean iad_data`, and the artefact share (this pass: 51.5%).
* **Sign-convention record.** Print `corr(s_gap_proxy, dln_pcom)` (expect >0: commodity currency) and
  verbatim: `NOTE: s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION; every
  model-convention gamma below carries the sign flip (estimate_rer_commodity.m:9-12).`
* **Model-vs-estimator `iad` gap.** `max|iad_a1 − iad_a2|`, its date, `corr(iad_a1, iad_a2)`.

### 4.7 Assert-vs-report discipline

**ASSERT — data-integrity preconditions only. Eight, and no more.**

| # | assert | why it is a precondition, not a result |
|---|---|---|
| A1 | all inputs exist and load (`trade_price_data.mat`, `dynare/estimation_data.mat`, `dynare/estimation_meta.mat`, `io_tables_australia.xlsx`, `get_series('A2304098T')` non-empty) | a missing input silently yields an empty sample |
| A2 | the re-derived I-O machinery reproduces the **committed** `io_bridge_coefficients.csv` — `w_nm_c`, `m_c`, `m_ib`, `n_c`, `w_qn_m`, **and `w_nm_m = 0.171851`** to `<1e-6` | proves the copied reader is faithful **before** any new number is trusted |
| A3 | per FD column, `va_j + μ_j + tax_j = 1` to `<1e-6` **for the `C` column**; for `G`/`GFCF`/`X`, **REPORT** the residual (measured 0.052 / 0.058 / 0.030) | closure holds where it is clean; asserting it where the product-vs-industry mismatch is known would abort on a documented artefact |
| A4 | `max abs(s_gap_proxy) < 0.5` and `std(s_gap_proxy) < 0.2` | **units precondition** — confirms FRACTION class. Measured 0.2136 / 0.0564; passes comfortably. If it fires, every γ is 100× wrong |
| A5 | `N` identical across all bases and specifications | a comparison on different samples is not a comparison |
| A6 | output-path guard of §4.1 | prevents the unrecoverable-file accident |
| A7 | every normalised basis satisfies `abs(RECOMBINED − 1) < 1e-12` | the normalisation actually normalised — a tautology check on arithmetic, not a claim about imports |
| A8 | **`meta.demean_values` exists and `abs(mean(E.dln_c)) < 1e-6` and `abs(mean(E.dln_ib)) < 1e-6`** | replaces v1's A8. This is the §3.3 root defect's precondition: if `estimation_data.mat` ever stops being demeaned, basis (a2)'s add-back becomes a *double-add* and every number moves. A genuine integrity check on a file that has already been revised once |

**v1's A8 ("basis (a1) reproduces `results_imports.txt` to `<1e-4`") is DELETED as an assert and
becomes the VINTAGE ROW of §4.6** (review items 6, 10). It cannot pass: the artefact was generated on
a shorter panel (`N = 126` vs 130), `trade_price_data.mat` is a 2025Q4-vintage file against a 2026Q1
panel, and — decisively — **two faithful re-implementations disagree with each other** (§A,
adjudication 2). As an assert it also violated v1 §4.7's own doctrine.

**REPORT — everything else**, including fit, elasticities, t-stats, residual diagnostics, the frame
gap, `Σκ` for basis (b), the cointegration verdicts, and the vintage deviations. None may `error()`.

**Never assert** that any basis beats any other. And note (§5.5) that the fit comparison is **no
longer a decision criterion** — it is context.

---

## 5. W3 — what a fix costs and what it delivers

### 5.1 The change set — five tiers, sharply separated

| tier | what | data needed | risk | recommendation |
|---|---|---|---|---|
| **0** | Four comment corrections (T0-a…T0-d). Values unchanged | none | **zero** — must be bit-identical | **DO NOW**, regardless of everything else |
| **1a** | **The D1 fix.** Both twins re-expressed as wp1044's own normalised linearisation, using the model's `w_j`. `Σ` recombined = 1 by construction | **none** — wp1044 contents + model parameters | model change; BK gamble | **PROMOTION CANDIDATE**, behind the §1.-4 gate |
| **1a′** | Add the `dln_ig` leg (`μ^FR_ig = 0.205`, `w_gi = 0.04`) | none | **new variable reader** in `iad` — the exact class that twice displaced the HYBRID root | **SEQUENCE SEPARATELY** after 1a, never bundled |
| **1b** | **The D2 fix.** Re-base `μ` to AU I-O | `μ_ih` (**unobtainable in-repo**), tracked artefact, frame work | larger — four more legs move | **DEFER.** Trigger 6 fires (§2.4) |
| **2** | `gamma_m_ne → −0.55` | — | — | **WITHDRAWN** (§3.4) |
| **3** | Estimator + paper hygiene, five sites | none | none (not the monolith) | **DO** — a designer may direct these |

**Why 1a and 1b split this way, and why it matters more than anything else in the document:** the
normalisation cancels the level of `μ`, so **74.8% of the consumption correction comes from the
linearisation alone**, and the linearisation needs no import-content measurement. `μ_ih` — the number
v1's trigger 6 was rightly worried about — **does not enter Tier 1a at all**: the `ih` coefficient
under 1a is `μ^FR_ih·w_ih/N = 0.161×0.06/0.25714 = 0.037567`, in which the only AU-specific input is
`w_ih = 0.06`, a compiled model parameter. The `REVIEW_provenance` deadlock is therefore real for 1b
and **irrelevant to 1a**.

### 5.2 The `.mod` blocks — MAIN-SESSION-ONLY

**An agent NEVER edits `au_pac.mod`.** Every OLD block below was verified by exact-substring count
(`python3`, `str.count`) against `dynare/au_pac.mod` at repo-head `98e6558`; counts printed inline
and **all are 1**.

---

#### TIER 0 — comment corrections. Zero model risk; the model must be bit-identical afterwards.

**Block T0-a — the falsified declaration.** **exact-substring count = 1** ✓

OLD (verbatim; note the em-dash):
```
// Non-energy import IAD weights (import-CONTENT coefficients, NOT shares — need not sum to 1).
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```
NEW (values UNCHANGED):
```
// Non-energy import IAD weights = wp1044 (Dubois et al. 2026, references/FR-BDF-update.pdf) Eq (106)
// contents, VERBATIM, minus the IG leg (0.205) which AUSPAC does not read. They ARE import contents;
// the previous comment here ("import-CONTENT coefficients, NOT shares -- need not sum to 1") recorded
// AUDIT L7 (2026-06-11, research/MODEL_HISTORY_AND_FINDINGS.md:478) and was correct about the NOUNS.
// It is wrong about the SLOT. wp1044 builds a LEVEL index D_MO = Sum_j mu_j*D_j (Eq 106) and takes its
// LOG-DIFFERENCE (Eq 109), so its effective coefficient on dln D_j is the self-normalising share
// mu_j*D_j / Sum_k mu_k*D_k, which sums to 1 BY CONSTRUCTION OF THE INDEX (not by any claim that
// Sum_j mu_j*D_j = M -- the level mismatch is absorbed by the free constant beta0 = 4.70 in Eq 108).
// `iad` at :3316 instead applies mu_j DIRECTLY to (dln_j - g_j), i.e. Sum_j mu_j*dln D_j, which equals
// dln(Sum_j mu_j*D_j) only if all mu_j are equal. They span 0.106-0.337. AUDIT 2026-08-03,
// research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md sec 1.
// MEASURED CONSEQUENCE: under a uniform +1% in every demand component (mining recombination included)
// `iad` = 1.051580 against beta_m_ne = 1.00, while the energy twin gives 0.056530 against beta_m_e = 1.00
// (a 17.7x UNDER-response). The two errors cancel to a total dln_m elasticity of 1.001828, which is why
// this survived every aggregate check. COMPOSITION is wrong: the implemented consumption leakage inside
// w_m*dln_m is 0.042481 pp of GDP per 1% of C, against 0.098359 under wp1044's own linearisation.
// VALUES BELOW ARE UNCHANGED pending the basis experiment (data/pac_blocks/iad_basis_experiment.m).
// ANY FIX MUST MOVE BOTH TWINS IN THE SAME COMMIT: correcting non-energy alone takes the aggregate
// elasticity from 1.001828 to 0.952826, i.e. WORSE.
w_iad_ne_c  = 0.193;
w_iad_ne_ib = 0.276;
w_iad_ne_ih = 0.161;
w_iad_ne_g  = 0.106;
w_iad_ne_x  = 0.337;
```

**Block T0-b — the mining "import-heavy" claim.** **count = 1** ✓

OLD (verbatim; the two leading tabs are real):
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
	// total dln_ib fixed a shift toward mining LOWERS iad by w_ib_m*(0.174-0.276) = -0.02142 per 1%. Corroborated
	// on AU data: omega_m_imp = 0.174 sits BELOW the AU private-GFCF import content 0.2263 (ABS 5209 I-O, derived
	// 2026-08-03). (A rise in dln_ib_m with non-mining unchanged still raises iad by +omega_m_imp*w_ib_m = +0.0365
	// -- the netting is CORRECT; the falsified claim is the RELATIVE content.) omega_m_imp itself is CALIBRATED
	// with no reproducing artefact and is load-bearing at :1727 (phi_mcapex_dom), so it must not be rescaled here.
	// AUDIT 2026-08-03, research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md sec 1.5.
```

**Block T0-c — the `gamma_m_ne` rationale.** **count = 1** ✓ **Value unchanged.**
*(Rewritten from v1 per review items 2 and 7: it now retracts only the stated reason, and discloses a
range, never a point estimate.)*

OLD (verbatim, one line):
```
gamma_m_ne = -0.40;     // relative-price elasticity (calibrated; AU can't identify it)
```
NEW:
```
gamma_m_ne = -0.40;     // relative-price elasticity. CALIBRATED-DISCLOSED. The CONCLUSION "AU can't identify
                        // it" is CORRECT and is retained; its stated GROUNDS elsewhere in the repo are not.
                        // (i) results_imports_dl.txt's annotation "gamma WRONG-SIGNED (+) -> AU cannot identify
                        // relative price" is FALSE: it is a REPORTING error, not a sign. The recovery needs a
                        // /100 (percent-class LHS on a FRACTION-class s_gap_proxy, prepare_trade_price_data.m:163)
                        // and a SIGN FLIP (s_gap_proxy up = AUD APPRECIATION; model s_gap up = DEPRECIATION -- the
                        // convention is written down at estimate_rer_commodity.m:9-12 and the trade estimators
                        // never apply it). Corrected, every estimate is RIGHT-signed.
                        // (ii) Identification nonetheless FAILS, for a better reason: the Step-1 residual has a
                        // unit root (ADF -1.22, const) and the Step-2 ECM t on z(-1) is -2.24 against a
                        // Banerjee/MacKinnon 5% cv near -3.8, so ln_m and ln_d_iad are NOT cointegrated and every
                        // Step-1 t-ratio is non-standard. Corrected point estimates span -0.15 to -1.68 across
                        // specifications, samples, data vintages and independent replications, with the production
                        // spec INSIGNIFICANT on the current vintage (-0.317, t=1.81); Monte Carlo shows the
                        // estimator attenuates a true -0.55 by 10-35x. NO POINT ESTIMATE IS QUOTABLE. -0.40 sits
                        // inside the range and STAYS. See research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md sec 3.4.
```

**Block T0-d — the energy twin's under-response (NEW in v2).** **count = 1** ✓ **Values unchanged.**

OLD (verbatim):
```
// Energy import IAD weights (wp1044 Eq 107 — small for AU)
w_iad_e_c   = 0.027;
w_iad_e_ib  = 0.007;
w_iad_e_ih  = 0.001;
w_iad_e_g   = 0.009;
w_iad_e_x   = 0.014;
```
NEW:
```
// Energy import IAD weights = wp1044 Eq (107) contents, VERBATIM, minus the CG leg (0.008). NB the value
// mapped to dln_g below (0.009) is wp1044's IG coefficient, not its CG coefficient (0.008) -- the non-energy
// twin maps the same model variable dln_g to CG (0.106) correctly, so the two twins read two different source
// columns. Immaterial in magnitude; recorded because it is a transcription slip.
// SAME SLOT DEFECT AS THE NON-ENERGY TWIN (see :1821 and IAD_AUDIT.md sec 1.2), AND FAR LARGER HERE:
// under a uniform +1% in every demand component, iad_e = 0.056530 (mining recombination included) against
// beta_m_e = 1.00 imposed at :1843, and iad_e enters dln_m_e at :3370 with a LITERAL UNIT COEFFICIENT --
// a 17.7x UNDER-response, i.e. beta_m_e's imposed unit elasticity is nullified. This partly cancels the
// non-energy twin's +5.2% OVER-response, which is why the aggregate dln_m elasticity is 1.001828 and no
// aggregate check ever caught either. THE TWO TWINS MUST BE CORRECTED IN THE SAME COMMIT.
// The workbook data/io_tables_australia.xlsx cannot separate energy from total imports (single P6 row), so
// this twin cannot be re-based on AU data; it CAN be re-linearised, which needs no AU data at all.
w_iad_e_c   = 0.027;
w_iad_e_ib  = 0.007;
w_iad_e_ih  = 0.001;
w_iad_e_g   = 0.009;
w_iad_e_x   = 0.014;
```

**`beta_m_ne` at `:1834` — NO EDIT.** v1's proposed reframe is withdrawn (review items 1, 9).
`"theory unit demand elasticity (imposed)"` is correct, and is *also* wp1044's own BGP restriction.

---

#### TIER 1a — the D1 fix (promotion candidate)

**Design: derive the `κ_j` in the `.mod`, do not type literals.** This follows the head commit's own
closure doctrine ("weight-system closure by construction") and it is **required**, not stylistic:
hand-typed 6-dp literals close the recombination only to `2.50e-07`, which a `1e-9` Check-H assert
would fail. Derived, it closes to `1.0000000000` `[stated, computed]`.

Ordering is feasible: `w_c … w_m` are assigned at `:1588-1598` and `w_ib_m` at `:1728`, all **before**
`:1822`.

The shape (values shown for reference; **the main session composes the final block, and the derived
form means only the six `mu_iad_*` literals are typed**):

```
// Contents (wp1044 Eq 106/107, verbatim); the KAPPA below are DERIVED, never typed.
mu_iad_c = 0.193; mu_iad_ib = 0.276; mu_iad_ih = 0.161; mu_iad_g = 0.106; mu_iad_x = 0.337;
mu_iad_ib_nm = (mu_iad_ib - w_ib_m*omega_m_imp)/(1 - w_ib_m);            // = 0.3031139241
N_iad_ne = mu_iad_c*w_c + mu_iad_ib_nm*w_ib*(1-w_ib_m) + omega_m_imp*w_ib*w_ib_m
         + mu_iad_ih*w_ih + mu_iad_g*w_gc + mu_iad_x*w_x;                // = 0.2571400000
w_iad_ne_c   = mu_iad_c*w_c/N_iad_ne;          // 0.412810
w_iad_ne_ib  = mu_iad_ib_nm*w_ib/N_iad_ne;     // 0.153243
w_iad_ne_ih  = mu_iad_ih*w_ih/N_iad_ne;        // 0.037567
w_iad_ne_g   = mu_iad_g*w_gc/N_iad_ne;         // 0.082445
w_iad_ne_x   = mu_iad_x*w_x/N_iad_ne;          // 0.327643
s_iad_ne_ibm = omega_m_imp*w_ib/N_iad_ne;      // 0.087968
```

and the energy twin identically with `N_iad_e = 0.0209289000` giving
`c 0.709545, ib 0.043481, ih 0.002867, g 0.086005, x 0.167233` `[stated, computed]`.

**The one equation edit.** **count = 1** ✓ — same variables read, so **no new graph edge**:

OLD (verbatim; leading tab is real):
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + omega_m_imp * w_ib_m * dln_ib_m;
```
NEW:
```
	iad =  w_iad_ne_c * (dln_c - g_c) + w_iad_ne_ib * ((dln_ib - g_ib) - w_ib_m * dln_ib_m) + w_iad_ne_ih * (dln_ih - g_ih) + w_iad_ne_g * (dln_g - g_g) + w_iad_ne_x * (dln_x - g_x) + s_iad_ne_ibm * w_ib_m * dln_ib_m;
```

`s_iad_ne_ibm` (and `mu_iad_*`, `N_iad_ne`, `N_iad_e`) must be added to the declaration list. The
anchor `"\tomega_m_imp\n"` has **count = 1** ✓ (`:449`), and the `w_iad_*` names occupy `:579-588`.
`omega_m_imp` **keeps its value** — it is load-bearing at `:1727`.

**Mechanical guard — Check H sub-check.** Assert the **recombined normalisation invariant**, on both
twins, at `1e-9`:

```
| w_iad_ne_c + w_iad_ne_ib*(1-w_ib_m) + s_iad_ne_ibm*w_ib_m + w_iad_ne_ih + w_iad_ne_g + w_iad_ne_x - 1 | < 1e-9
| w_iad_e_c  + w_iad_e_ib *(1-w_ib_m)                       + w_iad_e_ih  + w_iad_e_g  + w_iad_e_x  - 1 | < 1e-9
```

plus a back-out assert that `w_iad_ne_j·N_iad_ne/w_j` reproduces the recorded `mu_iad_j` to `1e-9`.
**Label it "normalisation invariant of the wp1044 level index", NOT "shares of imports sum to 1"**
(review item 4). Bumps Check H's sentinel count.

**Tier 1a′ (the `IG` leg) is a separate commit.** It adds `dln_ig` as a new reader of `iad` — the
exact change class that displaced the HYBRID root twice on 2026-08-02. Bundling it would make an
eigenvalue failure un-attributable.

### 5.3 What the fix delivers — and what it does not

**`sd_gap`.** The brief's framing ("`eps_m_ne` is 16.9% of `var(sd_gap)`") is **not what a composition
fix moves**, and the memo must not promise it. `eps_m_ne` enters `:3350` with a unit coefficient at a
round, **calibrated** `stderr 0.01` (`:4613`); the basis change does not alter the shock's assumed
size. What it moves is `sd_gap`'s **G1 group** ("uncovered demand content", β = 53.2%, shut-off
1.9223) `[stated, SD_GAP_MEMO §4]`. Within G1, `G1c = 0.2782` and `G1x = 0.3185` dominate. So:

* **Tier 1a raises the consumption import leakage 2.32× (`0.042481 → 0.098359`)** — directly against
  `G1c`, and `L1` (`w_c·d̃ln_c`, β = 0.7515) is `sd_gap`'s largest single leg. **Predicted sign:
  `std(sd_gap)` falls.**
* **Tier 1a does NOT touch `G1x`.** The export leg moves 1.00× under the linearisation (§1.3). Only
  Tier 1b (0.66×) would reach the second-largest uncovered-demand component. **v1's §5.4 claim that
  the fix addresses the export leg is withdrawn** (review item 16).
* `ib`/`ih`/`g` all move the **other** way (0.56× / 0.23× / 0.82×), so the net is a genuine
  measurement, not a guaranteed win. `G2` (the imports leg itself) already has shut-off 2.2750
  **above** the 2.0692 baseline — it is net *stabilising* against `sd_gap` `[stated]` — which is
  consistent with strengthening it helping, but is not proof.
* **Do not re-derive `eps_m_ne`'s stderr in this pass.** `REVIEW_econometrics` §7.4 measures the
  honest residual at **0.0253–0.0260 FRACTION**, ~2.6× the compiled 0.01 — but it is the residual of
  a regression with `R² ≈ 0.05` and a unit root, i.e. misspecification, not shock. Promoting it would
  scale `eps_m_ne`'s variance contribution ~6.8× and make the `sd_gap` diagnosis *worse* while fixing
  nothing. Report it; do not promote it.

**IRF cost — first-order, stated up front.** A monetary contraction is ~90% a consumption shock.
More than doubling the consumption import leakage means more of the demand fall leaks abroad, so
`−w_m·dln_m` cushions GDP and **the `eps_i` trough gets shallower**. Order of magnitude: a 1%
permanent fall in `C` moves the GDP offset `+0.042481 → +0.098359 pp`; at a `C` response of ~0.6%
that is roughly `+0.034 pp` on a pinned trough of **`−0.377% @Q8`** (`CURRENT_IRF_PINS.txt`,
2026-08-03) — **~9% shallower**, *partly offset* by the smaller `ib`/`ih`/`g` leakages, which under
Tier 1a are large cuts (0.56× / 0.23× / 0.82×). `[inferred, order-of-magnitude only — not a
prediction to quote]`. Every RDP monetary figure and every pin reprices.

**What it does NOT deliver.** Not a better fit (§5.5), not a smaller `eps_m_ne`, not the export leg,
and not an answer about β or γ.

### 5.4 Tier 3 — estimator and paper hygiene (five sites; a designer may direct these)

**The weight vector lives in five files, not three** (review item 17):

| # | site | note |
|---|---|---|
| 1 | `dynare/au_pac.mod:1822-1826` (+ `:1828-1832`, decl `:579-588`) | the monolith |
| 2 | `data/pac_blocks/estimate_trade_imports.m:23-27` | header cites `% wp1044 iad weights (from au_pac.mod lines 819-823)` — stale by ~1003 lines |
| 3 | `data/pac_blocks/estimate_trade_imports_dl.m:23-27` | **the PRODUCTION estimator**, same comment verbatim |
| 4 | `data/pac_blocks/estimate_trade_imports_dl_precovid.m:21-25` | **absent from v1**; feeds `report_precovid_robustness.m` |
| 5 | `data/make_rdp_decompositions.m:506` | `w_c=0.193; w_ib=0.276; …` — no citation at all |

1. **`estimate_trade_imports.m`** — mark **SUPERSEDED** at the top and make it self-asserting (abort
   unless run with an explicit `--legacy` flag); move live measurement to `iad_basis_experiment.m`.
   Its recovery block at `:135-146` is broken three ways (no `÷100`, no sign flip, and
   `beta_m_hat = b(3)/b0_m_hat` is not an estimator of β at all — §3.2). Its four `wp1044` citations
   at `:145-148` do not appear in wp1044 (§2.2) — correct or delete them.
2. **`estimate_trade_imports_dl.m`** — add the `÷100` and the sign flip to its Step-1 print, retract
   the `"gamma WRONG-SIGNED (+) → AU cannot identify relative price"` annotation, and **fix the
   `t = +0.00` print** for the trend (true `t ≈ +41`). Build the missing writing wrapper (or add
   `fopen` here) so `results_imports_dl.txt` has an in-repo generator, then **regenerate it** — two
   compiled parameters currently rest on an artefact that is unreproducible and prints an impossible
   statistic (§3.6).
3. **`estimate_trade_imports_dl_precovid.m`** — same corrections; it is the pre-COVID robustness
   column and silently decouples if missed.
4. **`make_rdp_decompositions.m`** — three independent defects in Block 8: `:497` `vol_dates_m`
   should be **1959Q3** not 1959Q4; `:500` `est_dates_m` should be **1993Q2** (read
   `M.meta.sample_start`, as `estimate_trade_imports.m:40` does) not 1993Q1 — together a **two-quarter
   relative misalignment**; and `:506`'s five hardcoded literals should be read from
   `dynare/aux/model_object.json`. It also loads the D3-broken `results_imports.mat` at `:492`, so
   the import decomposition must be regenerated afterwards and **Check F will fire**.
5. **Prose (Check-G class).** *"wp1044 values scaled to AU"* is FALSE at
   `documentation/_provenance/paper_redraft/4-8-trade.md:76` and
   `research/MODEL_HISTORY_AND_FINDINGS.md:478`. *"higher import content"* for mining capex is false
   at `documentation/_provenance/paper_redraft/4-8-trade.md:61`,
   `documentation/_provenance/model_spec/10-trade.md:116`, and
   `documentation/paper_sections/10-trade.md:150`.
6. **New register items (open; do not fix in this pass).**
   (a) `omega_pc = 0.2162` and `omega_m_imp = 0.174` both need a **provenance ruling** — neither has a
   reproducing artefact and `omega_pc` has three mutually inconsistent stories, one of which
   classifies it as a wp1044 import (§2.3). Tier-3 Leg-E.
   (b) `data/build_io_bridge.m` should **emit the import row** — it already reads `P6` at `:113-114`
   and has the whole `L`/`V̂` chain; adding `M̂ = diag(imp/x)·L` and the `mu_*` rows to
   `io_bridge_coefficients.csv` makes the AU contents a *tracked, regenerable* artefact and
   discharges the register's `s_c`-decomposition precondition in the same pass.
   `io_import_content_derive.py` is the specification. **This is the precondition for Tier 1b.**
   (c) AUSPAC's `dln_m_e` at `:3370` gives `iad_e` a unit coefficient; wp1044 Eq (111) estimates that
   coefficient at **1.26** with an explicit `(1 − β0 − β1)Δȳ` BGP-restoring term. Divergence noted,
   not chased.
7. **Export block (out of scope, open it).** The same sign/units omission is in
   `estimate_trade_exports.m`. Corrected, `b3_x` reads **+0.0756** against an imposed `0.10` (v1's
   finding), **but** `gamma_x` reads **−0.108** against a compiled `+0.4` — wrong-signed after the
   flip. Both are insignificant (t = −1.14, +0.57). Neither establishes anything; **v1 quoted only
   the favourable half and that is withdrawn.**

### 5.5 What would make Tier 1a NOT worth doing — restated

v1's triggers 2 and 3 ("basis (c) must fit better than basis (a1)") are **DELETED**. `REVIEW_econometrics`
established that the estimator has no power to discriminate: the regression is silent about β, the
Step-1 residual is I(1), and the estimator attenuates γ by 10–35×. **A specification that cannot
identify the parameters cannot adjudicate the basis.** D1 is an accounting question, settled against
wp1044's construction (§1.2). Requiring a fit improvement as a condition would be requiring evidence
from an instrument known to be blind.

Trigger 4 (`Σ w_j μ_j` vs `w_m`) is **DELETED** per review item 14 — it tested a property the source
never asserts, and it contradicted v1's own frame-robustness claim. The statistic is retained as a
**reported diagnostic** (§4.4 basis b).

**The surviving stop conditions:**

1. **HYBRID fails and register §1.-4 is not done.** `check_bk.m:92-108`: the committed HYBRID
   `max|eig| = 1.087599179` sits `+0.000642657` above the analytic `1/beta_uip = 1.086956522`,
   consuming 59.1% of the headroom; remaining band-based slack after the two 2026-08-02 widenings is
   `0.000430 = 0.0396% of level`, and the file carries a standing prohibition on a third widening
   `[stated]`. **Hard blocker, not negotiable by argument.** The §1.-4 root-displacement analysis is
   a **precondition** for Tier 1a, not a follow-up.
2. **Unit-root count changes in any regime.** A weight-vector renormalisation must not alter the
   cointegration count.
3. **The `eps_i` `yhat_au` trough moves by more than ~15% of level** (from `−0.377% @Q8`). Then this
   is a transmission re-specification, not accounting hygiene, and must be sequenced with the other
   pending estimation changes (the parked `share_iv_nom` equations, the owed RDP refresh) — one
   repin, not three.
4. **The energy twin cannot be moved in the same commit.** Then do nothing: fixing non-energy alone
   takes the aggregate elasticity from `1.001828` to `0.952826` (§1.4). This trigger is **new in v2**
   and it is the strictest one.

**And for Tier 1b, separately: trigger 6 FIRES.** `μ_ih` cannot be separated from `μ_ib` in
`io_tables_australia.xlsx` (institutional-sector columns) `[stated]`. By v1's own criterion —
*"landing a fix whose weakest number is the one that most needed fixing is not an improvement worth a
repin"* — that is a **defer**, and v2 defers it. **The criterion stands, unwithdrawn** (review item
19). It does **not** apply to Tier 1a, where `μ_ih` never enters.

---

## 6. W4 — verification protocol for the main session

**Serial. Never concurrent** — the gate scripts share `dynare/au_pac/`.

### Phase 0 — measurement only (no model change; safe now)

```
matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/iad_basis_experiment.m')"
```

Expected artefacts: `data/pac_blocks/results_iad_basis_experiment.{txt,mat}`,
`data/import_content_au.csv`. Expected **unchanged**: `results_imports*`, `io_bridge_coefficients.csv`,
`trade_price_data.mat`, everything under `dynare/`. Verify with `git status --porcelain` before and
after — only the three new paths may appear.

| check | expectation | if it fails |
|---|---|---|
| A1–A8 pass | yes | STOP; the harness is wrong |
| A4 (`s_gap_proxy` units) | passes comfortably (0.2136 / 0.0564) | every γ is 100× wrong — abort |
| A8 (`estimation_data` still demeaned) | passes | basis (a2)'s add-back is now a double-add — respecify before anything else |
| HP-absorption regression-test | reproduces ≈1.65–1.68, R² ≈0.973 | if it now returns ≈1.0 with R² > 0.99, §3.2's refutation has been overturned by a data change — **re-open the whole of §3** |
| every normalised basis `RECOMBINED = 1` | to 1e-12 | arithmetic error |
| **vintage row** | `results_imports.txt` **will not** reproduce | REPORT it; this is a result, not a failure |

**Rollback trigger:** any write outside the three permitted paths ⇒ `git checkout --` the file and
void the run. `dynare/estimation_data.mat` is **unrecoverable** — if it is touched, stop everything.

### Phase 1 — Tier 0 (T0-a…T0-d), values unchanged

```
python3 dynare/aux/check_structural_claims.py
python3 dynare/aux/check_prose_staleness.py --all
matlab -sd dynare -batch "check_bk_var"
```

**Adjudication: the model must be bit-identical.** `check_bk_var_report.txt` must reproduce the
committed `max|eig|` to every printed digit. **Rollback:** any eigenvalue change ⇒ a comment edit
touched code; revert and re-diff.

### Phase 2 — register §1.-4 root-displacement analysis — **HARD GATE**

Not part of this audit's scope; it is a precondition. Until it exists, Tier 1a must not be applied.

### Phase 3 — Tier 1a, iff Phase 0 is clean and Phase 2 is done

Apply the derived-`κ` block for **both twins**, the `iad` equation edit, the `s_iad_ne_ibm` /
`mu_iad_*` / `N_iad_*` declarations, and the Check-H sub-checks. Then, in this order:

```
matlab -sd dynare -batch "check_bk_var"
matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"
python3 dynare/aux/check_weight_closure.py
python3 dynare/aux/check_structural_claims.py
matlab -batch "addpath('dynare/paper'); export_model_object"      # AFTER a compile
matlab -sd dynare -batch "check_gn_residuals"                      # from repo root per its own requirement
matlab -batch "run('research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_run.m')"
bash dynare/aux/check_tier3_sync.sh                                # clean tree required
matlab -sd dynare -batch "repin_irf"                               # SET THE VINTAGE ENV VAR
matlab -sd dynare -batch "derive_nominal_pins"
matlab -sd dynare -batch "derive_supply_pins"
matlab -sd dynare -batch "irf_uncertainty_bands"
```

| criterion | pass |
|---|---|
| REGIME=0 BK | PASS; unit-root count unchanged vs baseline |
| HYBRID BK | PASS **without widening the band**; report `max\|eig\|` to 9 dp and the displacement as % of level |
| full-MCE BK | PASS |
| Check H | all sub-checks, including the two new normalisation invariants and the `mu` back-out |
| Check E | no new findings |
| `check_gn_residuals` | GN identity holds |
| Tier-3 sync | 10/10 |
| `derive_nominal_pins` / `derive_supply_pins` | no `error()` |
| aggregate elasticity | print it: must be `1.000000` (was `1.001828`) |
| `eps_i` `yhat_au` trough | record; compare to `−0.377% @Q8`; if `\|Δ\|/0.377 > 0.15`, invoke §5.5 trigger 3 |

**Rollback triggers:** HYBRID displacement `> +0.04%` of level ⇒ revert immediately, do not widen
(`check_bk.m:100`); unit-root count changes ⇒ revert; `derive_*_pins` `error()`s ⇒ revert; Check H
fails ⇒ the derivation is arithmetically wrong; Tier-3 < 10/10 ⇒ revert and diagnose first.

### Phase 3′ — Tier 1a′ (`IG` leg), separate commit, full battery again

Only after Phase 3 lands and its displacement is recorded. It adds a variable reader; its
eigenvalue effect must be attributable on its own.

### Phase 4 — paper

Check F will fire (28/37 comparable blocks were already calibration-drifted). Fix
`make_rdp_decompositions.m`'s three Block-8 defects (§5.4 item 4) **first**, then regenerate, then
rebuild with `documentation/rdp/build.sh` and **check the exit status** — the paper can silently fail
to build and grepping for "undefined" does not detect it.

### Phase 5 — record

Update `IAD_MEMO.md` against **this file, not v1**; append `register_entry_draft.md` (also revised
against v2) into `research/open project issues.md` §1.-6 / §5. **Leave the tree dirty. The human
commits.**

---

## 7. Provenance of every number

| number | source |
|---|---|
| all parameter values | `python3 dynare/aux/model_facts.py <name>` at model-sha1 `83f4a59f…`, `--check` FRESH `[stated]` |
| wp1044 Eqs (106)–(109), Tables 3.8.4/3.8.5/3.8.6/3.8.7, the BGP quote | `references/FR-BDF-update.pdf` pp. 82-85 via `pdftotext` `[stated, verbatim]` |
| `1.051580`, `0.056530`, **`1.001828`**, `0.952826`, `0.2571400000`, `0.0209289000`, the T1a/T1b `κ` vectors and leakage tables, `74.8%` | arithmetic on `model_facts` values, this pass `[stated, computed]` |
| `0.042481`, `0.118910`, `0.5170`, `0.0772`, `0.4645`, `0.5865`, `0.25714`, `−0.02142`, `+0.0365` | v1, reproduced independently by both technical reviewers `[stated, computed]` |
| AU contents `μ_c 0.1708`, `μ_g 0.0557`, `μ_GFCFpriv 0.2263`, `μ_x 0.1396/0.1611`, `μ_ig 0.1968`; the GFCF institutional-sector split | `research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py`, re-run this pass; self-validates `leak_C = 0.171851` against `io_bridge_coefficients.csv` `[stated, computed]` |
| `dln_c_mean 0.75962572`, `dln_ib_mean 1.24296503`, both series mean 0 | `dynare/estimation_meta.mat` / `estimation_data.mat`, read directly this pass `[stated]` |
| leg means, `mean dln_m − mean iad = 0.9513`, artefact `0.489666` = **51.5%**, `corr(ln_d_iad,t)=0.9337` | this pass's replication `[stated, computed]` |
| one-step `a1 −0.2032`, `a2 −0.0034`, `a3 +24.5287`, `a4 +0.0514`, `R² 0.2936`, `N 130` | this pass; matches `REVIEW_econometrics` to 4 dp, **not** `REVIEW_dimensions` `[stated, computed]` |
| HP-absorption `+1.6815 (se 0.1326), R² 0.9732` / `+3.1700, R² 0.9426` | this pass `[stated, computed]`; corroborated 1.6442 / 1.6778 |
| γ specs `−0.317 (t 1.81) / −0.329 (t 2.09) / −0.246 (t 1.63) / −0.146 (t 0.70) / −1.207` | this pass `[stated, computed]` |
| β-free `1.8638 (se 0.1286)`, `3.1610 (se 0.0638)`, `δ 0.6155` | this pass `[stated, computed]` |
| ADF `z −1.22`, `s_gap_proxy −3.86`, `penratio −1.32`, `ln_m −1.54`, `ln_d_iad −2.18`, Step-2 `t −2.24` | this pass `[stated, computed]`; identical to `REVIEW_econometrics` |
| MC results (degenerate `β̂`, 10–35× γ attenuation, `b0` bias, indirect inference) | `REVIEW_econometrics` §3–§6 `[stated]` — not re-run here |
| `results_imports_dl.txt` `t = +0.00` vs true `t ≈ +41` | committed artefact vs this pass `[stated, computed]` |
| `std(sd_gap) 2.0692`, `eps_m_ne 16.9%`, `eps_pcom 23.5%`, G1 β 53.2%, `G1c 0.2782`, `G1x 0.3185`, G2 shut-off 2.2750, L1 β 0.7515 | `research/model_build/accounting_identities/sd_gap_2026-08-03/SD_GAP_MEMO.md` §1, §4 `[stated]` |
| HYBRID slack `0.0396%`, `max\|eig\| 1.087599179`, the standing prohibition | `dynare/gates/check_bk.m:92-108` `[stated]` |
| `eps_i yhat_au −0.377% @Q8` | `dynare/pins/CURRENT_IRF_PINS.txt` (2026-08-03) `[stated]` |
| `~9% shallower trough` | order-of-magnitude arithmetic **`[inferred]`** — not a prediction to quote |
| `μ_ih` for Australia | **does not exist and is not derivable in-repo** — institutional-sector GFCF split only `[stated]` |

---

## 8. Open questions

1. **Why do two faithful re-implementations of `estimate_trade_imports.m` disagree?**
   `REVIEW_dimensions` reproduces `a1 = −0.2560` exactly; `REVIEW_econometrics` and this pass both get
   `−0.2032` on the same files. Candidate: the `dln_ih` alignment (this pass `mean = 0.5299`, the
   reviewer 0.5383). Unresolved; it changes no verdict but it is the third reason A8 cannot be an
   assert, and it must be settled before any number is quoted from `results_imports.txt` again.
2. **Should the `IG` leg be added at all?** wp1044 has it at 0.205 (its second-largest coefficient),
   AU I-O gives `μ_ig = 0.1968`, and `dln_ig` is live at `w_gi = 0.04`. Accuracy says yes; the
   root-displacement risk of a new `iad` reader says sequence it alone. v2 recommends Tier 1a′,
   separate. The human should rule on whether it lands at all this cycle.
3. **Can the energy twin be re-based at all?** The workbook has one `P6` imports row and cannot split
   energy. Tier 1a re-linearises it (which needs no AU data) but leaves its *composition* French. Is
   an ABS energy-import pull worth opening?
4. **Is `1.001828 → 1.000000` on the aggregate elasticity actually desirable?** The status quo's
   aggregate is right by cancellation. Tier 1a makes it right by construction. That is better
   epistemically, but it is a 0.18% aggregate change bought with a large compositional change — and
   the composition is what carries the BK risk. Worth the human's explicit ruling.
5. **`eps_m_ne`'s stderr.** Measured honest residual 0.0253–0.0260 FRACTION vs a compiled 0.01, but
   from a regression with `R² ≈ 0.05` and a unit root. v2 says report, do not promote. If the human
   wants the `sd_gap` variance decomposition to mean anything, this has to be resolved — but not by
   this estimator.
6. **Is Tier 1b ever going to be affordable?** It needs an ABS asset-split pull for `μ_ih`, a
   `build_io_bridge.m` extension, a frame reconciliation (register §1.-6 bullet 2), and it delivers
   ~25% of the consumption correction while moving four more legs against a 0.0396% band. The honest
   answer may be "not on its own merits — only as part of a wider I-O refresh."
