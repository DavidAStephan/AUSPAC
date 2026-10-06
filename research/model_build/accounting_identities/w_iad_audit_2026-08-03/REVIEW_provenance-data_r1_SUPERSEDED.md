<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# ADVERSARIAL REVIEW — lens: PROVENANCE / DATA

**Subject:** `research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md` (designer verdicts D1=BUG, D2=BUG,
D3=BUG). **Role:** refute. **Constraints honoured:** no MATLAB/dynare run; `dynare/au_pac.mod`
not edited (not even opened for write); no git mutation; every parameter value via
`python3 dynare/aux/model_facts.py`.

**New reproducing artefact written by this review:**
`research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py` — measurement only, reads
`data/io_tables_australia.xlsx`, writes nothing. Its output is quoted throughout and is
self-validating against the committed `data/io_bridge_coefficients.csv`.

---

## 0. Verdict

**REVISE.** I could not break the *headline* — the composition of the `iad` weight vector is
wrong and the consumption leg is understated by ~2.7× — and it now stands on stronger evidence
than the audit had. But I broke the audit's **evidentiary basis for D2**, three of its
**supporting arguments for D1**, its **AU anchor number**, its **blast-radius count**, and one
of its own **kill criteria**. The document cannot go to the human in this state, because its
central provenance claim is not merely unproven, it is **false**, and it was falsifiable with a
single `pdftotext` on a file the audit itself listed.

| audit claim | my verdict |
|---|---|
| D1 = BUG (content vector in a share slot) | **SURVIVES — and is now confirmed against the primary source.** Two of its four supporting arguments must be withdrawn. |
| D2 = BUG (foreign, never re-based) | **CONCLUSION SURVIVES; ARGUMENT DESTROYED.** `wp1044` **IS on disk**, at `references/FR-BDF-update.pdf`. The audit listed that file and still wrote "`wp1044` is absent `[stated]`". |
| D3 = BUG | out of lens; its **provenance-class** sub-claims (missing generator, non-writing job) I verified independently and they hold. |
| "exports happen to be nearly right" | **REFUTED on AU data** — the export leg is the *second* largest correction (0.67×), not a near-identity. |
| "`Σ w_j·μ_j` = +21.0% overshoot ⇒ trigger 4 risk" | **REFUTED** — on AU contents the gap is **−14.7%**, the opposite sign; and the statistic has no bearing on basis (c) anyway. |
| "μ_ih, μ_g, μ_x do not exist in the repo" | **half-refuted.** Not *stored*, but **fully derivable in-repo, today, without MATLAB and without a new ABS pull.** I derived them. `μ_ih` alone is genuinely blocked (below). |

---

## 1. THE BREAK: `wp1044` is in `references/`. The audit listed it and did not open it.

`references/FR-BDF-update.pdf`, page 1 `[stated]`:

> Re-estimated FR-BDF: New Features and an Assessment of Monetary Policy Tightening in France
> Ugo Dubois, Bruno Ducoudré, Raphaël Martin, Anna Petronevich, Caterina Seghini, Camille
> Thubin and Harri Turunen — **May 2026, WP #1044**

`documentation/_provenance/STYLE_GUIDE.md:125` already says so in as many words: *"**wp1044** =
Dubois et al. (2026), BdF WP 1044 (**the FR-BDF update**)"* `[stated]`. The audit's §2.1 opens
by enumerating `references/` — *"contains exactly: `FR-BDF-update.pdf`, … `wp736.pdf`"* — and
concludes from that same list *"`wp1044` is absent `[stated]`"*. It matched on filename.

This is not a technicality. Register **§1.-6 states the resolution criterion verbatim**:
*"Resolve deliberate-vs-bug **against the wp1044 Eq-107 recipe**"* (`research/open project
issues.md:390`) `[stated]`. The audit declared that recipe `[assumed-absent]`, built §2 on its
absence, and wrote *"I do not speculate about it, and no argument in this document rests on
it."* The register asked for exactly one thing and it was on the shelf.

*(Caveat in the audit's favour, stated for fairness: `references/` is gitignored —
`.gitignore:211` — so `wp1044` is on the developer's disk, not in tracked history `[stated]`.
That would be a defensible narrow claim. It is not the claim the audit made, and it did not
stop the audit from enumerating the directory.)*

### 1.1 What Eq (106)/(107) actually say

`references/FR-BDF-update.pdf` p.82 `[stated, verbatim]`:

> As in the initial specifications, import intensity-adjusted measures of aggregate demand
> (IAD) for non-energy and energy imports play an important role in the equations. **They are
> computed with weights based on INSEE input-output tables assuming imports can be directly
> re-exported**, as shown in equations (106) and (107).
>
> `D_MO,t   = 0.193 C_t + 0.106 CG_t + 0.276 IB_t + 0.205 IG_t + 0.161 IH_t + 0.337 X_t` (106)
> `D_MNRJ,t = 0.027 C_t + 0.008 CG_t + 0.007 IB_t + 0.009 IG_t + 0.001 IH_t + 0.014 X_t` (107)

and p.82, Eq (109):  `Δm_O,t = Δd_MO,t + β1(m_O,t−1 − m*_O,t−1) + ε_t`, with `d = log(D)` per the
paper's own case convention (Table 3.8.1 lists `C_t`, `I_B,t`, `X_t` as **volumes**; lower-case
symbols are logs, cf. Eq 104 `x*_t = β0 + wd_t + …`) `[stated]`.

**Five findings follow immediately, none of which are in the audit.**

**(a) D1 is confirmed by the source, and by a cleaner argument than the audit's.**
wp1044 forms a **level index** `D_MO = Σ_j μ_j D_j` and then takes `Δ log` of it. Its effective
coefficient on `Δln D_j` is therefore the *endogenous* share `μ_j D_j / Σ_k μ_k D_k`, which sums
to 1 **by construction of the index**. `au_pac.mod:3316` instead applies the same `μ_j` directly
to `(dln_j − g_j)`. That is `Σ_j μ_j Δln D_j` where the source has `Δ ln(Σ_j μ_j D_j)`. Those
are different objects unless all `μ_j` are equal. **The defect is a level-index-vs-growth-sum
transcription error, and it is visible against the primary source without any appeal to
`omega_pc`, to `w_m`, or to the "shares sum to 1" accounting argument.** D1 survives.

**(b) The audit's §1.1 derivation is wrong in a way that matters downstream.** It writes
`s_j = μ_j w_j / w_m` and asserts `Σ_j s_j = 1` *exactly*, "because `Σ_j μ_j D_j = M`". wp1044
makes **no such exhaustiveness claim** — `D_MO` is an *index*, not an imports identity, and the
level mismatch is absorbed by the free constant `β0` in its target (Eq 108, `β0 = 4.70`,
s.e. 2.34) `[stated]`. Normalising by `Σ_k μ_k D_k` (the source's construction) rather than by
`M` is what makes the weights sum to 1. Consequently:
* **§1.3 "internal consistency test 1" (content-exhaustiveness, `Σ w_j μ_j = 0.278` vs `w_m =
  0.23`, "+21.0%, FAILED") is not a failure of anything.** It tests a property the source never
  asserts and the model never needs — AUSPAC is a gap model, so a level constant is identically
  irrelevant.
* **§5.5 kill-trigger 4 ("gap > ~20% ⇒ normalisation is carrying the result ⇒ defer") is
  testing the wrong statistic**, and it directly contradicts the audit's own §4.4(c), which
  says basis (c) "is frame-robust: normalisation cancels any common scale". Both cannot be
  true. Trigger 4 as written would kill the fix for a non-defect.

**(c) `IG` (0.205) was dropped.** wp1044's non-energy vector has **six** legs; AUSPAC has five.
The missing one is government investment at **0.205 — the second-largest coefficient in the
source**. AUSPAC has a live `dln_ig` (`au_pac.mod:3456`, `:3472`, weight `w_gi = 0.04`
`[stated]`), so the leg exists and is simply not read. The audit's §1.3 test 2 noticed a missing
`dln_ig` leg but recorded it as "silently assigned zero"; the sharper fact is that **the source
supplies the number and it was discarded**. Note also `1.278 − 1.073 = 0.205` exactly — i.e. the
whole of the audit's "`Σ = 1.073 ≈ 1`" coincidence is the arithmetic of the dropped leg.

**(d) The energy twin's government leg is mis-mapped.** wp1044 Eq (107) gives `CG = 0.008` and
`IG = 0.009`. AUSPAC's non-energy `w_iad_ne_g = 0.106` is wp1044's **CG** coefficient (correct
mapping), but the energy `w_iad_e_g = 0.009` is wp1044's **IG** coefficient, not CG's 0.008
`[stated]`. The two twins map the same model variable `dln_g` (government **consumption**,
`au_pac.mod:3439` `[stated]`) to two different source columns. Immaterial in magnitude, material
as evidence: it is a transcription slip, which is the signature of a copy that was never checked
against the source.

**(e) "wp1044 values scaled to AU" is FALSE — twice, in-repo.** The values are the French
numbers *verbatim*, unscaled. Two prose artefacts claim otherwise:
`documentation/_provenance/paper_redraft/4-8-trade.md:76` — *"0.193 | **wp1044 values scaled to
AU**"* — and `research/MODEL_HISTORY_AND_FINDINGS.md:478` — *"`w_iad_ne_c = 0.193` etc. —
**wp1044 values scaled to AU**"* `[stated]`. This is a Check-G-class prose defect the audit did
not find, and it is the *strongest* single piece of evidence for D2's substance: the repo
believes these were re-based, and they were not.

### 1.2 The prior ruling the audit does not cite

`research/MODEL_HISTORY_AND_FINDINGS.md:478` `[stated]`:

> **AUDIT L7 (2026-06-11)**: these are IMPORT-CONTENT coefficients per demand component
> (wp1044 Eq 106), NOT shares of imports — they need not (and do not) sum to 1 (here 1.073;
> **wp1044's own sum is 1.278**). The audit's sum-to-1 expectation was mistaken.

This is the *deliberate* reading, adjudicated on 2026-06-11 by someone who had read Eq 106 and
knew the source's full sum. It is the direct antagonist of D1 and the audit never engages it.
Two consequences: (i) the audit must show **why L7 was wrong** — the answer is available and
decisive (L7 correctly identified the numbers as *contents*, and then failed to notice that
contents belong on a **level index**, not on a growth rate) — and (ii) whoever wrote the
`:1821` "NOT shares" comment was recording L7's ruling, so the comment is not careless, it is a
**faithful record of a wrong ruling**. The Tier-0 rewrite should say that, or the same reasoning
will come back.

`research/MODEL_HISTORY_AND_FINDINGS.md:1066` (AUDIT H2, 2026-06-10) adds a second AU
cross-check the audit missed: *"`w_iad_ne_g=0.106` = wp1044's TOTAL-G import content …
the I-O facts: non-mining VA 0.886 + import/tax ~0.106 + mining 0.006 ≈ 1"* `[stated]`. My own
derivation puts AU government total non-VA leakage at `1 − 0.8920 = 0.108` (§2) — so H2's
number reproduces, but it is **imports + product taxes**, not imports. The pure AU import
content of G is **0.0557**. H2 is a frame conflation, and it is currently the only in-repo
"evidence" that the French `g` weight suits Australia.

---

## 2. THE AUDIT'S AU ANCHOR IS THE WEAKEST NUMBER IN ITS OWN ARGUMENT

The audit's quantitative headline — *"implemented `0.042481` vs content-consistent
`0.118910`"*, its Rescue-B refutation, and the `:1821` Tier-0 comment text — all rest on
`omega_pc = 0.2162` being an **ABS-measured AU consumption import content**. Three problems.

**(i) It has no reproducing artefact.** Every in-repo mention *reads* it
(`estimate_phi_pc_narrowing.m:35` "au_pac.mod:1551 — READ"; `results_phi_pc_narrowing*.txt`
"omega_pc = 0.2162 (READ)") `[stated]`. No builder emits `0.2162`. `data/build_io_bridge.m` —
the only script that touches `io_tables_australia.xlsx` — does not compute it. This is precisely
the Tier-3 Leg-E provenance class the audit invokes against `results_imports_dl.txt`.

**(ii) Its provenance is internally contradicted, and one version is *also wp1044*.**

| source | claim about `omega_pc` |
|---|---|
| `au_pac.mod:1549` | `0.2162` — "ABS 5209 I-O, direct+indirect" |
| `documentation/_provenance/model_spec/11-deflators-prices.md:241` | "ESTIMATED/IMPOSED (AU free Step-1 import weight 0.20 ≈ FR-BDF 0.23; ABS 5209 I-O)" |
| `documentation/_provenance/paper_redraft/4-12-choices.md:95` | listed under **"Parameters imported from FR-BDF (wp736/wp1044) rather than AU-estimated"**, value `0.23`, source "wp1044 §3.6" |
| `data/pac_blocks/estimate_consumption_deflator_ecm.m:4,19` | `omega_pc = 0.23` "= FR-BDF Eq 79 import weight" |
| `data/pac_blocks/results_consumption_deflator_ecm.txt` | free AU Step-1 `a_m = 0.2038 (t = 4.61)`, run **at `omega_pc = 0.23`** |

`[all stated]`. So the audit's ABS anchor is a number that one part of the repo classifies as a
**wp1044 import**. Using it to convict `w_iad_ne_c` of being un-re-based French is, at best,
circular.

**(iii) It is a PRICE-frame weight, and the audit applies its own frame objection
selectively.** `omega_pc` multiplies `p_M_ne_level` inside `p_C_star_level`
(`au_pac.mod:1549` + the `pi_c` equation) — a deflator weight. The audit flags exactly this
objection for `omega_pib` (§4.3: *"`1 − omega_pib = 0.322` is an `[inferred]` import content …
it lives in a price frame while `w_ib` is a chain-volume expenditure share … the same
frame-splice that sank the marginal-content design"*) and then, two paragraphs later, uses
`omega_pc` as the `MODEL`-flagged **headline** basis for consumption. Same frame, opposite
treatment. The `[stated]` mark on `0.118910` is not earned; it is `[inferred]` at best.

**The repo's one *actually derived* AU consumption leakage is `w_nm_m = 0.171851`**
(`data/io_bridge_coefficients.csv`, emitted by `data/build_io_bridge.m:130,170` as
`leak_C = 1 − Σ(B·f_C)/Σf_C` = imports **+ product taxes** per $ of HFCE) `[stated]`. It is
**below** the French `0.193`. The register itself flags it (§1.-6 bullet 2, "reconcile
`omega_pc` … vs `w_nm_m = 0.171851`") `[stated]` — and the audit, which cites that register
entry, never mentions the number.

---

## 3. I DERIVED THE AU IMPORT CONTENTS. NO NEW ABS PULL IS NEEDED.

The audit schedules `iad_basis_experiment.m` §4.3 (MATLAB, main session) to derive `μ_c, μ_i,
μ_g, μ_x, μ_inv` and states that `μ_ih, μ_g, μ_x` "**do not exist in the repo**". They are not
*stored*; they are **derivable now**. The missing ingredient is not data, it is a sheet nobody
read: `io_tables_australia.xlsx` contains **`Table 3` — "Imports - supply by product group and
inputs by industry and final use category"** — which `data/build_io_bridge.m` never opens
(it reads `code`, `Table 2`, `Table 7`, `Table 17`) `[stated]`.

`research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py` (this review; Python only,
no writes) rebuilds `build_io_bridge`'s own machinery and adds the imports analogue
`M = diag(imp_i/x_i)·L`. **Validation, the equivalent of the audit's assert A2:** it reproduces
`w_nm_m = 0.171851` to 6 dp `[stated]`. Output:

```
AU import contents, direct+indirect (ABS 5209 2021-22, nominal basic prices)
  C             mu=0.1708  va=0.8281  resid(tax/other)=+0.0011  direct=0.1415
  G             mu=0.0557  va=0.8920  resid(tax/other)=+0.0522  direct=0.0155
  GFCF_priv     mu=0.2263  va=0.7154  resid(tax/other)=+0.0582  direct=0.1720
  GFCF_pubcorp  mu=0.1509  va=0.7021  resid(tax/other)=+0.1471  direct=0.0908
  GFCF_govt     mu=0.1968  va=0.6977  resid(tax/other)=+0.1055  direct=0.1343
  GFCF_total    mu=0.2160  va=0.7113  resid(tax/other)=+0.0727  direct=0.1598
  INV           mu=0.7795  va=0.4059  resid(tax/other)=-0.1854  direct=0.7380
  X             mu=0.1396  va=0.8300  resid(tax/other)=+0.0304  direct=0.0000
  X+re-export   mu=0.1611
```

The `C` column closes to `va + μ + resid = 1` with residual `+0.0011` — the decomposition is
sound where it matters most. `[stated, computed]`

### 3.1 The disagreement, quantified

| leg | implemented (wp1044, verbatim) | **AU I-O derived `μ`** | France ÷ Australia |
|---|---|---|---|
| c  | 0.193 | **0.1708** | 1.13× |
| ib | 0.276 | **0.2263** (private GFCF) | 1.22× |
| ih | 0.161 | **0.2263** (private GFCF — cannot be separated, §3.3) | 0.71× |
| g  | 0.106 | **0.0557** | **1.90×** |
| x  | 0.337 | **0.1611** (incl. re-exports) | **2.09×** |
| ig | 0.205 *(dropped)* | **0.1968** | 1.04× |
| mining capex `omega_m_imp` | 0.174 | (≤ private GFCF 0.2263) | — |

`[stated, computed]`. **The exports row is the story.** wp1044 says its weights assume *"imports
can be directly re-exported"* — a European integrated-supply-chain premise. Australia's exports
are resource volumes with an import content of **0.14–0.16**, less than half France's 0.337.
Transcribing 0.337 onto AU exports is the single largest provenance error in the vector, and the
audit's §1.4 calls that leg *"nearly right"*.

Note also `omega_m_imp = 0.174` for mining capex sits **below** the all-private-GFCF average of
0.2263 `[stated, computed]` — corroborating the audit's §1.5 "the comment asserts the opposite"
finding from AU data rather than from the French comparator, and noting that `0.174` is itself
`CALIBRATED` with no artefact (`documentation/_provenance/model_spec/10-trade.md:165`,
"**CALIBRATED** (I-O ≈0.16–0.18)") `[stated]`.

### 3.2 What basis (c) actually is, on AU data — and what it does to the audit's numbers

Normalised shares `κ_j = μ_j w_j / Σ_k μ_k w_k` (`w` from `model_facts`; `μ` from §3):

```
Sum_j w_j*mu_j = 0.18834 vs w_m = 0.23  ->  -18.1%   (adding the ig leg: 0.19621, -14.7%)

  j    kappa(basis c, AU)   status quo   ratio    w_m*kappa   w_m*status quo
  c        0.4987            0.1847      2.70x    0.114694     0.042481
  ib       0.1562            0.2626      0.60x    0.035934     0.060387
  ih       0.0721            0.1530      0.47x    0.016585     0.035190
  g        0.0592            0.1012      0.58x    0.013608     0.023265
  x        0.2138            0.3208      0.67x    0.049178     0.073795
```

`[stated, computed]`. Read against the audit:

* **The consumption headline SURVIVES, and is robust to my objection in §2.** The audit's
  "content-consistent `0.118910`" (built on the unreproducible `omega_pc`) versus my
  normalised-AU `0.114694` — a 3.5% difference. Normalisation cancels the level of `μ`, so
  attacking the anchor does *not* rescue the status quo. **2.70× vs the audit's 2.80×.** This is
  the finding that survived every attempt I made to break it.
* **"Exports nearly right" is REFUTED.** The audit derives it from `w_x/w_m = 1.087 ≈ 1`, an
  argument that silently assumes `μ_x` is the French 0.337 on *both* sides of the ratio. On AU
  contents the export leg is cut by a third (0.67×) and is the second-largest correction. Every
  downstream narrative that leans on it — §1.4's "signature", and §5.4's `sd_gap` reasoning,
  where `G1x = 0.3185` is the second-largest uncovered-demand group — has to be rewritten.
* **`ib` moves the *other* way from the audit's claim.** The audit says business investment
  "over-responds by 1.44×" and that basis (c) takes it to "1.00×". On AU contents it goes to
  **0.60×**, i.e. a 40% cut, not a normalisation to unity.
* **Trigger 4 flips sign.** The audit predicts `+21.0%` overshoot. AU contents give **−14.7%**
  (seven-leg) to **−18.1%** (five-leg) — an *undershoot*, and inside the audit's own ~20% bar.
  So the trigger does not fire; but it does not fire for reasons that have nothing to do with
  the audit's reasoning, and per §1.1(b) it should not have been a trigger at all.

### 3.3 The one thing that genuinely cannot be derived: `μ_ih`

`io_tables_australia.xlsx` splits GFCF into **three institutional-sector columns** — private
(457,042), public corporations (41,224), general government (108,042) — **not by asset type**
`[stated, computed; column identity inferred from the totals, no text headers exist in the
workbook]`. **Dwellings cannot be separated from business investment.** Both `μ_ib` and `μ_ih`
must ride private GFCF at 0.2263.

This is the audit's own §5.5 **trigger 6**, and it **fires**: the weakest number in the new
vector would be `ih` — the leg the audit identifies as the *second* worst offender (implied
content 58.7% under the share reading). The audit says landing such a fix "is not an improvement
worth a repin". On the repo's data, that condition is met. **Either the trigger is honoured
(Tier 1 does not land on this data), or the trigger is withdrawn with a reason.** It cannot be
left as an open question — the answer is now known.

**Feasibility verdict, plainly:** an AU re-derivation of `μ_c, μ_ib(=μ_ih), μ_g, μ_ig, μ_x,
μ_inv` **needs no new ABS pull and no MATLAB** — it is done, above, from tracked data. An
asset-type split for dwellings **does** need a new ABS pull (ABS 5209 Table 8/Table 43-class
GFCF-by-asset, or the ABS capital-formation-by-asset supplementary tables), and no in-repo
artefact can substitute.

### 3.4 Frame caveats on my own numbers, stated so they are not over-read

Nominal, basic prices, **single year 2021-22** (`data/closure_shares.csv` note "ABS 5209
2021-22") against a model whose `w_j` are chain-volume expenditure shares over 1993–2026. The
`G`, `GFCF` and `X` columns carry non-trivial `va + μ ≠ 1` residuals (0.052 / 0.058 / 0.030)
from the product-vs-industry mismatch inherited from `build_io_bridge`'s `v_i/x_i`
construction; only the `C` column closes cleanly (+0.0011). These are **Tier-2-quality
measurements suitable for adjudicating the audit's claims**, not Tier-1 promotion values. The
register's §1.-6 `s_c`-decomposition precondition is exactly the right instrument and remains
un-discharged.

---

## 4. BLAST RADIUS: FIVE COPIES, NOT THREE

The audit's §2.1 counts the `.mod`, `estimate_trade_imports.m:22`, and
`make_rdp_decompositions.m:506` ("a **third**, uncontrolled copy"). Exact-token search
`grep -rn "w_iad" --include=*.m --include=*.py --include=*.csv` `[stated]`:

| # | site | provenance comment |
|---|---|---|
| 1 | `dynare/au_pac.mod:1822-1826` | none (non-energy); `:1827` cites wp1044 Eq 107 for the **energy** twin only |
| 2 | `data/pac_blocks/estimate_trade_imports.m:23-27` | `% wp1044 iad weights (from au_pac.mod lines 819-823)` — stale by ~1003 lines |
| 3 | `data/pac_blocks/estimate_trade_imports_dl.m:23-27` | **same comment, verbatim** — this is the **production** estimator for `b0_m_ne`/`b1_m_ne` |
| 4 | `data/pac_blocks/estimate_trade_imports_dl_precovid.m:21-25` | same comment, verbatim |
| 5 | `data/make_rdp_decompositions.m:506` | none |

The audit's §5.1 Tier-3 hygiene list names sites 2, 3 and 5 but not site 4, and its §2.1
narrative under-counts by two. A values change therefore has to touch **five** files, and
`estimate_trade_imports_dl_precovid.m` feeds `report_precovid_robustness.m`, so the pre-COVID
robustness column silently decouples if it is missed.

Verified independently, since these are provenance-class and the audit's D3 rests on them
`[all stated]`: `data/pac_blocks/results_imports_dl.txt:2` names generator
`run_imports_dl_withfile.m`, which **does not exist anywhere in the tree**;
`estimate_trade_imports_dl.m` contains **no `fopen`, no `fprintf(fid`, no `save(`**;
`data/check_estimation_vintage.m:64` registers the pair
`'estimate_trade_imports_dl' → 'results_imports_dl.txt'`. The production `b0_m_ne = 0.0480` /
`b1_m_ne = 0.0804` artefact is not reproducible by any in-repo script. Confirmed as written.

---

## 5. WHAT SURVIVED

Stated separately, as required.

1. **D1's core verdict: BUG.** Not merely survived — *upgraded*. wp1044 builds a **level** IAD
   index and log-differences it (Eq 106 + Eq 109); AUSPAC applies the same content coefficients
   to growth rates. The audit reached the right answer by an argument that is partly wrong; the
   source gives a shorter, unassailable one.
2. **The audit's arithmetic.** Every figure I re-derived independently checks out:
   `Σ w_iad_ne = 1.073`; `Σ_j w_j(w_iad_ne_j + w_iad_e_j) = 0.27826`; implemented `c` coefficient
   inside `w_m·dln_m` `= 0.042481`; `omega_pc·w_c = 0.118910`; Rescue-B implied contents
   `μ_c = 0.0772`, `μ_ib = 0.4645`, `μ_ih = 0.5865`; `w_ib_m(omega_m_imp − w_iad_ne_ib) =
   −0.02142`; `+omega_m_imp·w_ib_m = +0.0365`. `[stated, computed]`
3. **Rescue A (the "`iad` is a contribution" reading) is correctly refuted**, and the source
   independently agrees: Eq 109 puts `Δd_MO` at a hard unit coefficient beside `Δm_O`.
4. **Rescue B (the "the weights already are shares" reading) is correctly refuted**, and my
   independent AU derivation is a third refutation: a 58.7% import content for Australian
   dwelling investment is not 0.2263.
5. **The consumption magnitude.** 2.70× (AU I-O, normalised) vs the audit's 2.80× (`omega_pc`).
   The finding is robust to the anchor being wrong, because normalisation cancels the level.
6. **D2's *conclusion*** — foreign values, never re-based, disclosed falsely. Now provable
   rather than inferred: the numbers are wp1044's verbatim; two in-repo artefacts claim they
   were "scaled to AU" and they were not; and the AU contents disagree materially (`g` by 1.9×,
   `x` by 2.1×).
7. **§1.5's mining-capex finding**, corroborated on AU data (`omega_m_imp = 0.174` < AU private
   GFCF 0.2263), and extended: the same false "higher import content" wording is in
   `documentation/_provenance/paper_redraft/4-8-trade.md:61` and
   `documentation/_provenance/model_spec/10-trade.md:116`, and
   `documentation/paper_sections/10-trade.md:150` says "its own, **higher** import content".
8. **§1.6's D4 refutation** (no missing `×100` on the RER leg) — I re-read
   `au_pac.mod:3342`, `:3223`, `:3206` and the shocks-block doctrine and agree; `ln_d_iad_ne`
   is fraction-class. No units defect there.
9. **The D3 provenance-class sub-claims** (§4 above): all three verified.
10. **Tier 0 is right and should proceed regardless.** Comment corrections carry no stability
    risk and three separate `.mod` claims are falsified. The register's own doctrine —
    a "`X feeds nothing live`"-class comment is a falsifiable claim — applies here.

---

## 6. BLOCKING — must be fixed before this goes to the human

**B1. Rewrite §2 on the source.** `references/FR-BDF-update.pdf` **is** wp1044. Delete every
`[assumed-absent]` about Eq 106/107, quote the two equations, and discharge the register's
§1.-6 criterion. The `[stated]` claim "`wp1044` is absent" must be retracted in terms — an audit
whose central provenance finding is a filename mismatch will not survive its own doctrine.

**B2. Withdraw §1.1's exhaustiveness derivation, §1.3 test 1, and §5.5 trigger 4.** Replace with
the source's index construction (`s_j = μ_j D_j / Σ_k μ_k D_k`, self-normalising, level mismatch
absorbed by `β0`). Basis (c) is then **the source's own form linearised at base-year shares**,
which is a far stronger case for it than "the accounting requirement".

**B3. Re-anchor every AU comparison.** `omega_pc = 0.2162` is unreproducible, frame-mismatched
and classified by one part of the repo as a wp1044 import. Use the derived `μ` vector of §3
(and disclose its frame caveats), with `w_nm_m = 0.171851` as the cross-check the register
already asked for. The Tier-0 comment block T0-a currently hardcodes `omega_pc = 0.2162` as
"the model's own ABS-measured" number — that text must change or it becomes the next stale
claim.

**B4. Withdraw "exports happen to be nearly right".** On AU contents the export leg falls 33%.
§1.4's signature paragraph and §5.4's `sd_gap`/IRF reasoning both depend on it.

**B5. Correct the blast radius to five sites** and add `estimate_trade_imports_dl_precovid.m` to
the Tier-3 list.

**B6. Engage AUDIT L7 (2026-06-11) explicitly.** It is the standing contrary ruling, it was made
with the source in hand, and D1 cannot be promoted over it silently.

**B7. Adjudicate trigger 6 rather than leaving it open.** The GFCF split in
`io_tables_australia.xlsx` is by institutional sector; `μ_ih` cannot be separated from `μ_ib`
without a new ABS pull. By the audit's own stated criterion that is a defer. Say so, or say why
the criterion is withdrawn.

---

## 7. NON-BLOCKING, but should land

**N1. Add the `IG` leg.** wp1044 has it at 0.205, AU I-O gives `μ_ig = 0.1968`, `dln_ig` is live,
`w_gi = 0.04`. The cheapest single accuracy gain in the whole vector, and it closes §1.3 test 2.

**N2. Fix the energy `_g` mapping** (0.009 is wp1044's `IG`; `CG` is 0.008) — or, better, re-base
the twin on AU data. My derivation cannot split energy imports from the P6 aggregate, so if the
twin is left alone the `.mod` comment must **say** the workbook cannot separate energy imports.
The audit's instruction ("or explicitly left alone with that stated") is right; this review
supplies the reason it will have to be left alone.

**N3. Two false "scaled to AU" prose claims** (`paper_redraft/4-8-trade.md:76`,
`MODEL_HISTORY_AND_FINDINGS.md:478`) and the "higher import content" wording in three
documentation files. Check-G class.

**N4. `data/build_io_bridge.m` should emit the import row.** It already reads `P6`
(`:113-114`) and the whole `L`/`V_hat` chain; adding `M = diag(imp/x)·L` and five `mu_*` rows to
`io_bridge_coefficients.csv` is a few lines, makes the contents a **tracked, regenerable
artefact** instead of a one-off, and discharges the register's `s_c`-decomposition precondition
in the same pass. This is the "make it self-asserting" move the project's staleness doctrine
asks for. `research/model_build/accounting_identities/w_iad_audit_2026-08-03/io_import_content_derive.py` is the specification.

**N5. `omega_pc` and `omega_m_imp` both need a provenance ruling** (Tier-3 Leg-E class). Neither
has a reproducing artefact; `omega_pc` has three mutually inconsistent stories. Out of scope for
the fix, but this audit is the natural place to open the register item.

---

## 8. My reading of the cost/benefit, given the above

Unchanged in direction from the audit, but the case is now *more* about accounting hygiene and
*less* about a measurable win:

* The **composition** defect is real, source-confirmed, and large on consumption (2.70×) and
  exports (0.67×).
* The **promotion values** are not ready. `μ_ih` is unobtainable in-repo (B7/trigger 6); the
  frame is single-year nominal basic-price against chain-volume `w_j`; and `Σ w_j μ_j` misses
  `w_m` by 15–18%.
* The **stability gate** is untouched by anything I found: 0.0396% of level remaining,
  `check_bk.m:100`'s prohibition standing, §1.-4 undischarged. Nothing in this review moves that
  wall, and my §3.2 numbers make the change *larger* than the audit assumed (four legs move, not
  two), which raises rather than lowers the root-displacement risk.

**Recommendation: Tier 0 now (corrected per B1–B4), N1/N4 next, Tier 1 deferred behind the
§1.-4 root-displacement analysis and an asset-split source for `μ_ih`.** Tier 2 (`gamma_m_ne`)
is outside my lens.
