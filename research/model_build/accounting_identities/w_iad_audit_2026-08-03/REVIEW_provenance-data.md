<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-04 -->

# Adversarial review — lens: PROVENANCE / DATA — round 2, against `IAD_AUDIT.md` (v2)

**Role:** adversarial reviewer. Instruction was to **refute** D1 = BUG, D2 = BUG, D3 = BUG, and to work
every derivation myself. I tried. On the load-bearing claims I failed, and I say so in §2 before I say
anything else.

**Round-1 note.** The round-1 review that `IAD_AUDIT.md` §A cites was at this same path. It is preserved
verbatim at **`REVIEW_provenance-data_r1_SUPERSEDED.md`**; the audit's §A citations remain valid against
that file. This document is round 2 and reviews v2, not v1.

**Constraints honoured.** No MATLAB/Dynare run. `dynare/au_pac.mod` not edited (not even opened for
write). Nothing committed, branched, stashed or pushed. Every parameter value via
`python3 dynare/aux/model_facts.py` (`--check`: **FRESH**, `mod_sha1=83f4a59f…`, `head=98e6558`). All
other numbers are my own Python, run read-only against `references/*.pdf`, `data/io_tables_australia.xlsx`
and the committed `data/pac_blocks/results_*.txt`. I did not re-use `iad_weight_algebra.py`; §2.2's
arithmetic is a from-scratch exact-rational re-derivation.

**Verdict: REVISE.** The audit's three verdicts survive. Six items must change before Tier 0 is applied,
one of which is a **falsehood the audit proposes to write into `au_pac.mod`**.

---

## 1. Blocking items

| # | item | class | where |
|---|---|---|---|
| **P1** | **T0-d's new comment asserts something false.** It says the workbook *"cannot separate energy from total imports (single P6 row), so this twin cannot be re-based on AU data"*. I separated it, in-repo, in one pass. | **BLOCKING — false `.mod` claim** | §4.1 |
| **P2** | The false-provenance prose sweep (§5.4 item 5) is **under-counted 3×**: 6 lines across 4 files, not 2. The two the audit misses are **paper-bound** and make the *stronger* claim — "**AU I-O**", not "scaled to AU". | **BLOCKING — Check-G scope** | §4.2 |
| **P3** | **A third energy-twin transcription defect the audit missed: a sign flip.** `b1_m_e = +0.38` against wp1044 Table 3.8.7 `β1 = −0.38`. §5.5 trigger 4 requires this block to move in the same commit; T0-d does not mention it. | **BLOCKING for T0-d / Tier 1a** | §4.3 |
| **P4** | **`omega_pc` is worse than "no reproducing artefact": it is an orphan.** 0.2162 matches **none** of its claimed sources, and four documents circulate a different value. §2.3 and T3-6 understate it. | **BLOCKING for the T3-6 wording** | §4.4 |
| **P5** | **`data/build_io_bridge.py` does not exist** yet is cited as the provenance record for the I-O weights in 4 documentation files and in `DATA_DICTIONARY.md`. Tier-1b's precondition (§5.4 6(b)) must include retiring the citations. | **BLOCKING for Tier 1b's precondition** | §4.5 |
| **P6** | The **T1b vector silently uses `μ_x = 0.1611`** (re-export-inclusive) while §2.4's table column shows `0.1396`. The like-for-like comparator against wp1044 is 0.1611 and the `2.09×` headline belongs to *it*. The main-session brief has already mis-paired these. | **BLOCKING for the memo/register wording** | §4.6 |

Non-blocking, recorded: §5.1 (truncated-basket normalisation), §5.2 (`w_m_e = 0.05` vs AU I-O 11.2%),
§5.3 (the audit's aggregate-elasticity target departs from the source it invokes), §5.4 (numerical
warnings in the I-O script), §5.5 (stamp wording).

---

## 2. WHAT SURVIVED — my failed refutations, stated first

### 2.1 D1's premise. I attacked it at the only point where it can break, and it held.

D1 lives or dies on one reading: is wp1044's `D_MO` a **level index of volumes**, whose log is then
differenced (⇒ self-normalising growth weights, AUSPAC wrong), or is `d_MO` a **weighted sum of log
levels** (⇒ `Δd_MO = Σ μ_j Δln D_j`, exactly what `au_pac.mod:3316` writes, AUSPAC right and the whole
audit void)? That was my best shot. It fails, four ways, and I established each before reading §1.1.

1. **The source's own variable table.** `references/FR-BDF-update.pdf` Table 3.8.1 `[stated, verbatim]`
   defines `Ct` = *"Household consumption, **volume**"*, `IB,t` = *"Investment, **volume**"*,
   `Xt` = *"Exports (**volume**)"*, and `DM O,t` = *"Import intensity-adjusted measure of aggregate
   demand (IAD)"*. Eq (106) is written entirely in these upper-case volume symbols. Eq (108) —
   `m*_O,t = β0 + d_MO,t + β1(p_X,t − p_MO,t) + β2(ws_t − q_N,t)` — is written entirely in lower case
   alongside log prices and log value added. The only definition of the IAD in the paper is Eq (106).
   So `d_MO,t = log(D_MO,t)` `[inferred — neither paper writes the operator, but there is no
   alternative referent]`.
2. **The predecessor paper settles the notation.** `references/wp736.pdf` Eq (70) writes the export
   target as `x*_t = β0 + d_W,t + β1(p_X − p_CX) + β2 ω_t`, where `d_W,t` is world demand — and Figure
   4.6.4's own legend labels that series *"**Log of** world demand for French goods"* `[stated,
   verbatim]`. Lower case is the log of the upper-case volume, and the `d`-prefixed object is the log of
   the `D`-prefixed index. This corroboration is not in the audit.
3. **The BGP restriction is only coherent under the level-index reading.** wp1044 Eq (109) constrains
   the coefficient on `Δd_MO` to one *"in order to satisfy the balanced growth path condition"*
   `[stated, verbatim]`. `Σ_j μ_j = 1.278`. If `d_MO` were `Σ_j μ_j log D_j`, then on a balanced growth
   path `Δd_MO = 1.278 Δȳ`, and a unit coefficient would deliver `Δm_O = 1.278 Δȳ` — violating the very
   condition the paper says the restriction imposes. Under `d_MO = log(Σ μ_j D_j)`, `Δd_MO = Δȳ` and the
   restriction does what it says. **The source's stated rationale is itself proof of the reading.** This
   argument appears nowhere in v2 and is the strongest single item in the audit's favour.
4. **The energy twin closes the same way.** Eq (110)'s target puts a *literal* unit coefficient on
   `d_MNRJ` even though `Σ μ^e_j = 0.066`; the level mismatch is absorbed by the free constant
   `β1 = 0.31` (Table 3.8.6). Eq (111) then reads `(1 − β0 − β1)Δȳ + β0 Δd_MNRJ + β1 Δm_NRJ(-1) + …`,
   which returns exactly `Δȳ` on a BGP `[stated, verbatim + arithmetic]`. Both twins are internally
   consistent only if `d` is the log of the index.

**D1's premise SURVIVES.** I could not construct a reading of wp1044 or wp736 under which
`au_pac.mod:3316` is a faithful transcription.

### 2.2 D1's arithmetic. I re-derived it in exact rationals. It survives — and two of my three apparent hits were my errors, not the audit's.

Reproduced to the last printed digit, from `model_facts` values and my own reading of `:3316`/`:3320`
`[stated, computed]`:

| quantity | audit | this pass |
|---|---|---|
| `iad` under a uniform +1% (mining recombined) | 1.051580 | **1.051580** |
| `iad_e` under a uniform +1% | 0.056530 | **0.056530** |
| recombined `dln_m` elasticity | 1.001828 | **1.001828** |
| non-energy fixed alone | 0.952826 | **0.9528265** |
| energy under-response | 17.7× | **17.6897×** |
| `μ_ib_nm` | 0.3031139 | **0.3031139241** |
| `N_iad_ne` | 0.2571400000 | **0.2571400000 exactly** — and the split and unsplit forms are **bit-equal in exact rationals**, so the audit's §A item-5 identity is not an approximation |
| T1a `κ` (c, ib, ih, g, x, ib_m) | .412810 .153243 .037567 .082445 .327643 .087968 | **identical** |
| recombined `Σκ` | 1 | **exactly 1** in rationals (the `2.5e-07` the audit reports is the *hand-typed-literal* variant, and its argument for the derived form is right) |
| leakage, status quo (c, ih, g, x) | .042481 .035190 .023265 .073795 | **identical** |

Three figures initially disagreed. **All three were mine.**

* `N_iad_e`: I got 0.02112 using the full `w_ib`. `au_pac.mod:3320` gives the energy `ib` leg
  `((dln_ib − g_ib) − w_ib_m·dln_ib_m)` with **no mining reinjection term**, so its basket carries
  `w_ib(1 − w_ib_m)`. Redone: **0.0209289000**, and `κ_e = (0.709545, 0.043481, 0.002867, 0.086005,
  0.167233)` — the audit's numbers exactly, and its energy Check-H invariant
  `κ_c + κ_ib(1−w_ib_m) + κ_ih + κ_g + κ_x` closes to 1.
* the two `ib` leakage rows: I normalised per 1% of `dln_ib`; the audit normalises **per 1% of the leg's
  own volume**, which is the right object for an `sd_gap` argument. Redone on that definition:
  `ib_nm = w_m·[w_m_ne·μ_ib + w_m_e·μ^e_ib]·(1−w_ib_m) = 0.047705` and
  `ib_m = w_m·w_m_ne·ω_m_imp·w_ib_m = 0.007984`. **The audit's table is right.**
* T1a consumption leakage and the 74.8%: both inherited my `N_iad_e` error. Corrected they are
  **0.098359** and **74.85%**.

**D1's arithmetic SURVIVES a from-scratch exact-rational audit.** I record my own three errors so the
main session does not "re-find" them as discrepancies.

### 2.3 A cross-check the audit does not have: the defect is not an Australian artefact

Using France's own approximate expenditure shares (C .53, CG .235, IB .13, IG .035, IH .06, X .32) with
wp1044's own six contents, `N^FR = 0.28775` and `κ^FR_c = 0.3555` against a content of `0.193` — the same
**1.84×** understatement of consumption `[stated, computed; the French shares are [assumed] from
national-accounts orders of magnitude, so treat 1.84 as indicative]`. The level-vs-growth slot error is
intrinsic to the transcription, not a consequence of Australia's larger consumption share. That closes
off the last rescue I could think of ("the AU weights only look wrong because AU is different").

### 2.4 D2's factual core survives, and I can now date the transcription

* **The values are wp1044's, and specifically *not* wp736's.** `references/wp736.pdf` Eqs (72)/(73)
  give **0.194 / 0.094 / 0.252 / 0.197 / 0.150 / 0.305** and **0.037 / 0.012 / 0.013 / 0.014 / 0.016 /
  0.026** `[stated, verbatim]` — every one different from the compiled values. `au_pac.mod:1822-1826`
  and `:1828-1832` are wp1044 Eq (106)/(107) verbatim. This pins the transcription to the 2026 update
  and kills the defence "these came from the older paper and were adapted". **New; not in v2.**
* **No in-repo artefact derives them.** `grep -rn "w_iad"` over `*.m *.py *.csv *.mod *.json *.sh`
  returns the declaration list, the two assignment blocks, the two equations, and three estimator
  copies — every one a *reader*. No builder, no derivation, no CSV. `[stated]`
* **Blast radius = exactly 5 code sites**, as v2 says: `au_pac.mod` (decl `:579-588`, assign
  `:1822-1826`/`:1828-1832`, use `:3316`/`:3320`), `estimate_trade_imports.m:23-27`,
  `estimate_trade_imports_dl.m:23-27` (production), `estimate_trade_imports_dl_precovid.m:21-25`, and
  `make_rdp_decompositions.m:506` (`w_c=0.193; w_ib=0.276; w_ih=0.161; w_g=0.106; w_x=0.337;`, no
  citation). Verified at each line. `data/pac_blocks/vintage_snapshots/` holds **no** copy. `[stated]`
* **The IG omission and the CG/IG swap are real.** `1.278 − 1.073 = 0.205` exactly; energy
  `0.066 − 0.008 = 0.058` exactly, i.e. CG dropped and IG kept. `[stated, computed]`

### 2.5 D2's DEFER survives — I verified the `μ_ih` blocker from the workbook, not from the audit

`data/io_tables_australia.xlsx` `Table 2` carries **no final-demand column headers** (row 0, columns
116-124, are empty). The mapping is positional. I validated it independently of the audit and of
`leak_C`, by an additive identity `[stated, computed]`:

```
col 117  1,271,426   col 118    593,327   col 119  457,042
col 120     41,224   col 121    108,042   col 122    6,409   col 123  644,329
col 124  3,121,799  =  Σ(117..123)  exactly            col 125  =  col 116 + col 124  exactly
```

The same indices are the tracked ones in `data/build_io_bridge.m:17-26` (`COL_I = [120,121,122]` MATLAB
= 119/120/121 python) and are documented at `data/DATA_DICTIONARY.md:104`, which itself warns *"Fixed
final-demand col indices NOT individually header-asserted (Table-2 FD cols lack per-col descriptors)"*
`[stated]`. Columns 119/120/121 are **private / public-corporation / general-government** GFCF —
institutional sector. There is **no asset-type split**, so `μ_ih` cannot be separated from `μ_ib`.
**Designer open question 4 is CONFIRMED independently. Tier 1b is genuinely blocked in-repo and the
defer is correct.**

`io_import_content_derive.py` re-runs clean and self-validates (`leak_C = 0.171851` = the committed
`w_nm_m` to 6 dp), and every AU content in §2.4 of the audit reproduces: `μ_c 0.1708`, `μ_g 0.0557`,
`μ_GFCF_priv 0.2263`, `μ_GFCF_govt 0.1968`, `μ_x 0.1396 / 0.1611`, `μ_INV 0.7795`. `[stated, computed]`

### 2.6 D3's provenance-facing claims survive

`data/pac_blocks/run_imports_dl_withfile.m` **does not exist**; `results_imports_dl.txt:2` names it as
generator; `data/check_estimation_vintage.m:64` registers `'estimate_trade_imports_dl' →
'results_imports_dl.txt'`; `estimate_trade_imports_dl.m` has no `fopen`/`save(`. `[stated]` The artefact
prints `trend +0.9489 (t=+0.00)` inside a regression reported at `R² = 0.931`. `[stated]` Two compiled
parameters (`b0_m_ne = 0.0480`, `b1_m_ne = 0.0804`) rest on it. All confirmed at source.

The four `wp1044` attributions at `estimate_trade_imports.m:145-148` (`0.06`, `1.5`, `-0.4`, `0.23`)
appear in **neither** wp1044 **nor** wp736: wp1044 gives EC `−0.12`, a literal 1 on `d_MO`, LR
`β0 4.70 / β1 1.05 / β2 0.56`, and **no AR(1) term at all**; wp736 gives SR `β0 1.91 / β1 −0.19` and LR
`2.79 / 1.11 / 0.39`. `[stated, verbatim]` **The audit checked only wp1044; extending to wp736 closes
the escape route.** Note also that wp1044's relative-price leg is `+1.05` on `(p_X − p_MO)`, and FR-BDF
has **no RER term at all** in the import target — so `−0.4` is not a mis-transcription of anything, it is
unsourced.

### 2.7 The `.mod` edit blocks are correctly counted, and robust to the dirty tree

`dynare/au_pac.mod` is **modified in the working tree** (comment-only, the `sd_gap` / `ln_Q_E` block;
blob `97c796fb → 83f4a59f`). I ran `str.count` for every OLD block in v2 §5.2 against **both** the
working tree and `git show HEAD:dynare/au_pac.mod`:

| block | worktree | HEAD |
|---|---|---|
| T0-a (declaration comment + 5 assignments, em-dash) | **1** | **1** |
| T0-b (mining "import-heavy" comment, two leading tabs) | **1** | **1** |
| T0-c (`gamma_m_ne` line) | **1** | **1** |
| T0-d (energy comment + 5 assignments) | **1** | **1** |
| T1a `iad` equation (leading tab) | **1** | **1** |
| declaration anchor `"\tomega_m_imp\n"` | **1** | **1** |

`[stated, computed]` **All six unique either way.** The audit's counts hold and are insensitive to whether
the working-tree comment edits are committed first.

---

## 3. Where I could not break it, stated plainly

I could not refute **D1** (premise or arithmetic), **D2** (the values are foreign, verbatim, falsely
disclosed, and the AU replacement is not promotion-grade), or **D3**'s provenance-facing claims. The one
place where an adversarial reading might still bite — that AUSPAC *deliberately* reinterpreted the `μ_j`
as free growth elasticities — is refuted by the audit's rescue C and, independently, by the observation
that the repo's own prose has **never once** described them that way: all six prose sites call them
"import content", and `AUDIT L7` explicitly re-affirms *"IMPORT-CONTENT coefficients … wp1044 Eq 106"*.
There is no in-repo trace of an intent to reinterpret. **D1 / D2 / D3 = BUG, all three, upheld.**

---

## 4. Blocking findings

### 4.1 P1 — T0-d would write a falsehood into `au_pac.mod`

T0-d's NEW text ends:

> `// The workbook data/io_tables_australia.xlsx cannot separate energy from total imports (single P6 row), so`
> `// this twin cannot be re-based on AU data; it CAN be re-linearised, which needs no AU data at all.`

**Both clauses of the first sentence are false.** The `P6` row is indexed **by product**, not by using
industry — that is how `io_import_content_derive.py:20` reads it (*"imp_i = Table 2 'P6' imports of
product i, col i"*), and it is why its total, **589,795**, equals the `Table 3` grand total over all uses.
Products carry IOIG codes, and the energy products are identifiable: **601 coal mining, 701 oil & gas
extraction, 1701 petroleum & coal product manufacturing**. Restricting the import vector to those rows and
re-running the same `M̂ = diag(imp_i / x_i)·L` chain gives, this pass `[stated, computed]`:

| leg | AU energy content `μ^e` | wp1044 Eq (107) | ratio |
|---|---|---|---|
| C | **0.0029** | 0.027 | 9.3× smaller |
| G | **0.0014** | 0.008 (CG) | 5.7× smaller |
| GFCF private | **0.0032** | 0.007 | 2.2× smaller |
| GFCF government | **0.0036** | 0.009 (IG) | 2.5× smaller |
| X | **0.0163** | 0.014 | 1.16× larger |

and **energy = 65,914 / 589,795 = 11.18% of total imports**.

Same frame caveats as the audit's §2.4 apply (single-year, nominal, basic-price; the same
institutional-sector limitation still blocks `μ^e_ih`). These are **not** promotion candidates and I do
not propose them. But the audit's claim is a statement about what the workbook can do, and it is wrong.

**Why blocking rather than a nitpick.** Per `CLAUDE.md`, a comment in `au_pac.mod` asserting a factual
claim about the repo is falsifiable and is mechanically policed (Check E). T0-d is a *comment-only*,
"zero risk, do it now" tier whose entire justification is that it replaces false statements with true
ones. Landing a new false statement in the same edit is the exact failure that tier exists to prevent.

**Required:** delete the clause, or replace it with — *"an energy/non-energy content split IS derivable
from Table 2's P6 product row restricted to IOIG 601/701/1701 (first cut 2026-08-04: mu_e_c ~ 0.003,
energy = 11.2% of imports), but is subject to the same frame and mu_ih limits as the non-energy re-basing
and is not promotion-grade."* In the same Tier-0 pass, `au_pac.mod:1845`'s `// Energy import ECM (5% of
imports; no AU split)` is false for the same reason.

Designer open question 3 is therefore answered: **the energy twin CAN be re-based in-repo, without a new
ABS pull**, for the contents. It remains blocked on the same asset-split issue as Tier 1b.

### 4.2 P2 — the false-provenance sweep is under-counted 3×, and it misses the paper

§5.4 item 5 lists two sites. There are **six lines across four files** `[stated, verified at each line]`:

| file:line | text | in v2? |
|---|---|---|
| `documentation/_provenance/paper_redraft/4-8-trade.md:76` | "wp1044 values scaled to AU" | yes |
| `documentation/_provenance/paper_redraft/4-8-trade.md:78` | "wp1044 / AU" | **missed** |
| `documentation/_provenance/paper_redraft/4-8-trade.md:79` | "wp1044 / AU" | **missed** |
| `documentation/_provenance/paper_redraft/4-8-trade.md:80` | "wp1044 / AU" | **missed** |
| `documentation/_provenance/model_spec/10-trade.md:175` | "**CALIBRATED (wp1044/AU I-O)**", cites `au_pac.mod:1439-1443` | **missed**; also a stale line pointer (actual `:1822-1826`) |
| `documentation/paper_sections/10-trade.md:204` | "**Calibrated (wp1044 / AU I-O)**" | **missed — this is a paper section** |
| `research/MODEL_HISTORY_AND_FINDINGS.md:478` | "wp1044 values scaled to AU" | yes |

The two missed `_provenance` / `paper_sections` sites make a **materially stronger and more specific
claim** than the one v2 caught: "**AU I-O**" asserts that Australian input-output tables entered these
five numbers. They did not — the numbers are INSEE tables verbatim, and the repo's own AU I-O machinery,
re-run this pass, gives materially different contents (`g` 1.90×, `x` 2.09×). And one of them is
`documentation/paper_sections/10-trade.md`, i.e. it is **in the RDP**, not merely in provenance
scaffolding, so Phase 4 inherits it.

For completeness, the same table at `documentation/rdp/_inventory/mod_chunk_03_L1441-1961.md:697-701`
describes the parameters as "import content", which is *correct about the nouns* on AUDIT L7's reading
and needs no change.

**Required:** §5.4 item 5 must list all six lines and separate the two distinct falsehoods ("scaled to
AU" vs "AU I-O"). The stale `au_pac.mod:1439-1443` pointer goes in the same fix.

### 4.3 P3 — a third energy-twin transcription defect: a sign flip on `b1_m_e`

v2 records two energy defects (the slot error and the CG/IG column swap). There is a third.

* wp1044 Eq (111): `∆m_NRJ,t = (1 − β0 − β1)∆ȳ + β0 ∆d_MNRJ,t + `**`β1 ∆m_NRJ,t−1`**` + β2[m − m*]_{t−1} + …`
  with Table 3.8.7 `β1 = `**`−0.38`** `[stated, verbatim]`.
* `au_pac.mod:1846` `b1_m_e = 0.38;`, used at `:3370` as `+ b1_m_e * dln_m_e(-1)` `[stated]`.
* `data/pac_blocks/estimate_trade_imports.m:8` attributes it: *"Energy block keeps wp1044 calibration
  (b0_m_e=0.11, b1_m_e=0.38, beta_m_e=1.0, gamma_m_e=-0.19)"* `[stated]`.

The other three attributions **do** check out — `b0_m_e = 0.11` is Table 3.8.7's `β2 = −0.11` under
AUSPAC's `m_e_gap = ln_m_e_eq − ln_m_e_level` sign convention (correct); `gamma_m_e = −0.19` is Table
3.8.6's `β0 = −0.19`; `beta_m_e = 1.00` is Eq (110)'s literal unit coefficient on `d_MNRJ`. Only the
AR(1) is flipped, and it turns a **damping** term into an **amplifying** one.

**Why blocking.** §5.5 trigger 4 — the audit's own "strictest stop condition" — requires the energy twin
to move in the same commit as the non-energy twin. That commit re-derives the energy `κ` and touches
`:1828-1846`. Landing a renormalisation on top of an undisclosed sign error, in the block being moved
*for stability reasons* against 0.0396% of band, is not acceptable. At minimum T0-d must record it;
whether to change the value is an estimation decision for the human, not a Tier-0 edit.

I have not modelled its dynamic consequence and make no claim about it. `[the two source readings are
[stated]; the consequence is [assumed-absent] from this pass]`

### 4.4 P4 — `omega_pc` is an orphan, not merely unreproduced

v2 §2.3 says *"no reproducing artefact … provenance contradicted three ways"*. It is worse, and it is
cheap to state exactly. `omega_pc = 0.2162` `[model_facts]`. Its claimed sources, all `[stated]`:

| source | what it says | value implied |
|---|---|---|
| `au_pac.mod:1549` | "import content of HFCE … ABS 5209 I-O, direct+indirect" | AU I-O `μ_c` = **0.1708** (this pass) |
| `documentation/_provenance/model_spec/11-deflators-prices.md:241` | "ESTIMATED/IMPOSED (AU free Step-1 import weight 0.20 ≈ FR-BDF 0.23; ABS 5209 I-O)"; artefact `results_consumption_deflator_ecm.txt`; cites `au_pac.mod:1247` | see next rows; the line pointer is stale (actual `:1549`) |
| `data/pac_blocks/results_consumption_deflator_ecm.txt` | header `omega_pc=0.23`; free Step 1 `a_m = `**`0.2038`**` (t=4.61)`; **`Engle-Granger ADF t on resid(-1) = −1.542 [cointegrated if < ~−3.4]`** | **0.23 imposed / 0.2038 free — and Step 1 is NOT cointegrated** |
| `data/pac_blocks/estimate_consumption_deflator_ecm.m:19` | `omega_pc = 0.23;` hardcoded | **0.23** |
| `documentation/_provenance/paper_redraft/4-12-choices.md:95` | listed under "wp1044 §3.6" | **0.23** |
| `documentation/_provenance/paper_redraft/appendix-ABE.md:474` | "0.23 … (AU 0.20 ≈ FR-BDF 0.23)" | **0.23** |
| `documentation/rdp/_inventory/parameters_db.md:180` | "Estimated \| Estimated" | — |
| `documentation/paper_sections/24-appendix-E-parameters.md:322` | "IMP/EST" | — |
| `documentation/paper_sections/09-prices-deflators.md:338` | "0.2162 (free 0.20, t = 4.6) … imposed (ABS 5209 I-O, direct+indirect)" | — |

**The compiled 0.2162 equals none of them**: not the artefact's imposed 0.23, not its free 0.2038, not
wp1044's 0.23, not AU I-O's 0.1708 (a **+26.6%** gap against the source the `.mod` itself names). Four
documents circulate **0.23** as the model's value while the model runs **0.2162**. And the single artefact
that is supposed to support it reports its own Step 1 as not cointegrated — the same failure mode the
audit documents for `gamma_m_ne`.

(Curiosity, not a claim: AU I-O total GFCF gives `μ = 0.2160`, three digits from `omega_pc`. I have no
mechanism and offer none.)

**Required:** T3-6's wording must be raised from "needs a provenance ruling" to "**no source reproduces
the compiled value; four documents quote a different one**". v2 is right not to use it as an anchor; the
finding is that it is worse than §2.3 says and is a live *paper* defect independent of this audit.

### 4.5 P5 — the I-O provenance record is a deleted file

`data/build_io_bridge.py` **does not exist** (removed in the Python elimination; `build_io_bridge.m` is
the live builder, and its own header says *"See build_io_bridge.py for full provenance/notes"*). It is
still cited as the source of the I-O-derived weights at
`documentation/_provenance/paper_redraft/4-2-supply.md:16` and `:122`,
`documentation/_provenance/model_spec/02-supply-potential.md:118`,
`documentation/paper_sections/04-potential-supply.md:46`, and — decisively for this audit —
`data/DATA_DICTIONARY.md:104`, whose *provenance-record* column reads
`"build_io_bridge.py header (Source: io_tables_austr…"`. `[stated]`

The numbers remain regenerable (the `.m` port is byte-identical by its own header), so this is not a
correctness defect. It is a **provenance defect at exactly the point v2's Tier-1b precondition (§5.4
6(b)) touches**: that item plans to extend `build_io_bridge.m` to emit the import row and make the AU
contents a tracked artefact. The extension must also (i) retire the five `.py` citations and (ii) put the
workbook's vintage attribution on something that exists. The workbook itself carries **no year label**
anywhere I could find; "2021-22" rests on `DATA_DICTIONARY.md:104-107` and `build_io_division_rows.m:21`
(*"ABS 5209.0.55.001 2021-22"*), which is adequate `[stated]` — but the record `DATA_DICTIONARY` names as
authoritative is the deleted `.py`.

### 4.6 P6 — the T1b vector uses a different `μ_x` from the one §2.4 displays

Backing out the audit's own T1b coefficients: `κ_x = 0.2138` with `N = 0.188352` and `w_x = 0.25` implies
`μ_x = 0.16106` — i.e. **`μ_x` including re-exports (0.1611)**, not the `0.1396` shown as the headline in
§2.4's table. Same for `N`: rebuilding it with 0.1396 gives **0.182979**, not 0.188352; with 0.1611 it
gives **0.188354** `[stated, computed]`.

The choice is **correct** — wp1044 states its weights are computed *"assuming imports can be directly
re-exported"* `[stated, verbatim]`, so 0.1611 is the like-for-like comparator — but it is **undisclosed**,
and the ratio it produces is the one the audit quotes: `0.337 / 0.1611 = 2.09×`, whereas
`0.337 / 0.1396 = 2.41×`. The main session's scouting brief has already mis-paired them (*"AU I-O gives
mu_x = 0.1396 (0.1611 incl. re-exports), 2.09x smaller"*).

**Required:** §2.4 must state that the re-export-inclusive figure is the comparator and is what T1b uses,
and that `2.09×` belongs to 0.1611. Same correction in `IAD_MEMO.md` and `register_entry_draft.md`.

---

## 5. Non-blocking, recorded

**5.1 Tier 1a normalises over a *truncated* basket, and the comment should say so.** wp1044's index has
six legs; AUSPAC's has five (`IG` absent, inventories absent). "`Σκ = 1` **by construction of the index**"
is true of wp1044's index; of AUSPAC's it is truncate-then-renormalise, which is a *choice* that
re-attributes the missing legs' weight across the survivors. Sizing it: including `IG`
(`μ = 0.205`, `w_gi = 0.04`) gives `N = 0.265340` and `κ_c = 0.400053` against T1a's `0.412810` — a
**3.2%** shift `[stated, computed]`. So Tier 1a′ is **not** additive: it moves every other `κ`.
Recommend the Check-H label read *"normalisation invariant of the **truncated** wp1044 level index"*, and
that §5.1's Tier-1a′ row record the 3.2% re-shift so an eigenvalue change after 1a′ is not misattributed
to the new `dln_ig` reader alone.

**5.2 `w_m_e = 0.05` disagrees with the repo's own I-O by ~2×.** `au_pac.mod:1818` asserts *"AU energy
imports ~5% of total"*; `MODEL_HISTORY_AND_FINDINGS.md:478` sources that to ABS 5368. The 2021-22 I-O
puts energy products (601/701/1701) at **11.18%** of total imports `[stated, computed]`. The concepts
differ (basic-price I-O content including intermediate use, vs merchandise-trade shares), so this is
**not** a claim that 0.05 is wrong — but §1.4's headline `1.001828`, §5.5 trigger 4's `0.952826` and the
whole "two errors cancelling" framing are all linear in `w_m_e`. A stop condition that strict should not
rest on an unexamined weight. Recommend a register item alongside T3-6.

**5.3 The audit's acceptance criterion departs from the source it invokes.** §6 Phase 3 requires the
post-fix aggregate elasticity to print `1.000000`. wp1044's energy short run puts **1.26** (Table 3.8.7
`β0`) on `Δd_MNRJ`, not 1, so a fully faithful transcription gives `0.95·1 + 0.05·1.26 = 1.013`. v2 notes
the 1.26 divergence at §5.4 6(c) but then adopts an exactly-1 target without saying it is AUSPAC's choice
rather than wp1044's. Say so, or the criterion reads as sourced when it is not.

**5.4 `io_import_content_derive.py` emits `divide by zero` / `overflow` / `invalid value` warnings** from
the `matmul`s at `:92`, `:102`, `:103` (zero-output products in `x`). `leak_C` still validates to 6 dp, so
the result stands, but the MATLAB port specified at §4.3 should guard `x > 0` explicitly rather than
inherit a NaN-tolerant path. My own energy calculation hit the same warnings.

**5.5 Stamp wording.** §5.2 says the counts were verified *"against `dynare/au_pac.mod` at repo-head
`98e6558`"*. They were verified against the **dirty working tree** (blob `83f4a59f`, which is what
`model_facts --stamp` reports and what §-1 stamps). I checked both; all counts are 1 either way, so there
is no consequence — but the sentence should read "working tree at `model-sha1 83f4a59f`, also verified
against `HEAD`".

---

## 6. Designer's open questions — this lens's answers

1. **Three-way `a1` disagreement (−0.2560 vs −0.2032 ×2).** The framing "two faithful re-implementations
   disagree" is incomplete: **the committed artefact says `a1 = −0.2560` (t −4.68), `a3 = +18.8560`,
   `N = 126`** `[stated, `data/pac_blocks/results_imports.txt`]`, i.e. `REVIEW_dimensions` **reproduced
   the tracked file exactly** and the audit + `REVIEW_econometrics` did not. That asymmetry points at the
   −0.2032 replication as the deviant, not at vintage drift alone; four added quarters moving an EC speed
   26% is possible but must not be assumed. Also, the file's mtime (28-Jul) post-dates its own
   `Generated 23-Jul 14:48` header, consistent with a `git checkout` restore rather than a re-run — which
   supports "stale vintage" for the *content* but undercuts "the file has drifted since". **A8-as-REPORT
   is right; §8 item 1 should record which replication matches the artefact.**
2. **Register §1.-4 root displacement is a hard precondition.** Nothing in this lens touches it. Agreed,
   unconditionally.
3. **Both twins in one commit.** Agreed as a design constraint — but see §4.3: the energy twin carries an
   undisclosed sign error, so "move both" now also means "rule on `b1_m_e` first".
4. **`μ_ih` cannot be separated.** **CONFIRMED independently** (§2.5). Needs an ABS 5209 GFCF-by-asset-type
   pull. No in-repo substitute exists.
5. **`omega_pc` needs its own provenance ruling.** **CONFIRMED and escalated** (§4.4): it is an orphan,
   and four documents quote a different value than the model runs.
6. **Four unsourced `wp1044` attributions at `estimate_trade_imports.m:145-148`.** **CONFIRMED, and
   extended**: they appear in neither wp1044 nor wp736 (§2.6). Leg-E.
7. **`results_imports_dl.txt`'s missing generator.** **CONFIRMED at source** (§2.6).
8. **The `gni_gap` / `inc_out_gap` ×100 observations.** Out of scope; I did not look and take no position.
9. **Unmeasured `std(sd_gap)` delivery.** Agreed — do not promise a win. Nothing here changes that.

**And the brief's own question — is an AU re-derivation feasible in-repo, or does it need a new ABS pull?**
Split answer `[stated, computed this pass]`:

| quantity | in-repo today? |
|---|---|
| `μ_c`, `μ_g`, `μ_ib` (private GFCF), `μ_ig` (govt GFCF), `μ_x` (± re-exports), `μ_INV` | **YES** — `Table 2` / `Table 3` / `Table 7`, tracked column map, self-validating against `w_nm_m` |
| **energy / non-energy split of all of the above** | **YES** — `P6` restricted to IOIG 601/701/1701 (§4.1). The audit says no; the audit is wrong |
| `μ_ih` (dwellings, separate from business investment) | **NO** — needs a new **ABS 5209 GFCF-by-asset-type** pull. This is the only genuine external dependency, and it is exactly the leg the audit's own trigger 6 was worried about |
| a tracked, regenerable artefact for any of it | **NO today** — requires the `build_io_bridge.m` extension at §5.4 6(b), plus retiring the dead `.py` citations (§4.5) |

**Judged against the ABS-for-all-Australian-data doctrine**, transcribed French contents are defensible
**only** as a disclosed placeholder, and they are not currently disclosed as such — six prose lines say
the opposite (§4.2). The doctrine does not by itself force Tier 1b: the audit's own §1.3 result is that
the *normalisation* is where 74.8% of the correction lives and it needs no Australian content at all.
That is the right reading of the doctrine here — fix the slot with no new data, disclose the contents as
foreign, and defer the re-basing until `μ_ih` and a tracked artefact exist.

---

## 7. Provenance of every number in this review

| number | source |
|---|---|
| all parameter values | `python3 dynare/aux/model_facts.py <name>`, `--check` **FRESH**, `mod_sha1 83f4a59f…`, `head 98e6558` `[stated]` |
| wp1044 Table 3.8.1, Eqs (104)–(111), Tables 3.8.2–3.8.7, the BGP sentence | `references/FR-BDF-update.pdf` (sha1 `8078ec7c…`) pp. 78-85 via `pdftotext -layout` `[stated, verbatim]` |
| wp736 Table 4.6.19, Eqs (70)–(75), Tables 4.6.20/4.6.21, Fig 4.6.4 legend | `references/wp736.pdf` `[stated, verbatim]` |
| `1.051580`, `0.056530`, `1.001828`, `0.9528265`, `17.6897×`, `0.3031139241`, `0.2571400000`, `0.0209289000`, the T1a `κ` vector, the leakage table, `74.85%`, the IG-truncation `0.400053` | my own exact-rational (`fractions.Fraction`) re-derivation from `model_facts` values and `au_pac.mod:3316` / `:3320` `[stated, computed]` |
| French `N^FR 0.28775`, `κ^FR_c 0.3555`, `1.84×` | same, with French expenditure shares `[assumed]` — indicative only |
| AU contents `μ_c 0.1708` … `μ_x 0.1396/0.1611`; the `col 124 = Σ(117..123)` identity; the institutional-sector GFCF split | `io_import_content_derive.py` re-run + my own `openpyxl` read of `data/io_tables_australia.xlsx` `[stated, computed]` |
| AU energy contents `0.0029 / 0.0014 / 0.0032 / 0.0036 / 0.0163`; energy = **11.18%** of imports | my own `M̂_e = diag(imp^e_i / x_i)·L` on `P6` product rows 601/701/1701 `[stated, computed]` — first cut, same frame caveats as the audit's §2.4, **not** promotion candidates |
| substring counts (all 1, worktree and HEAD) | `python3` `str.count` against `dynare/au_pac.mod` and `git show HEAD:dynare/au_pac.mod` `[stated, computed]` |
| `results_imports.txt` `a1 −0.2560 / a3 18.8560 / N 126`; `results_imports_dl.txt` `trend +0.9489 (t=+0.00)`; missing `run_imports_dl_withfile.m` | committed artefacts + `ls` `[stated]` |
| the `omega_pc` source table; `results_consumption_deflator_ecm.txt` `a_m 0.2038 (t 4.61)`, `ADF −1.542`, `omega_pc=0.23` | the artefact and the nine cited files, read directly `[stated]` |
| the six false-provenance prose lines; the five dead `build_io_bridge.py` citations | `grep -rn`, each line opened and read `[stated]` |
| the dynamic consequence of the `b1_m_e` sign flip | **not measured** `[assumed-absent]` |

---

**Files.** This review: `/Users/davidstephan/Documents/AUSPAC/research/model_build/accounting_identities/w_iad_audit_2026-08-03/REVIEW_provenance-data.md`.
Round 1 preserved at `/Users/davidstephan/Documents/AUSPAC/research/model_build/accounting_identities/w_iad_audit_2026-08-03/REVIEW_provenance-data_r1_SUPERSEDED.md`.
Nothing else written. No `.mod` edited. No MATLAB/Dynare run. Tree left dirty; nothing committed.
