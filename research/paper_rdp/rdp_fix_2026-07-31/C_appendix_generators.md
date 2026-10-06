# C — Appendix Generator Design (Appendices C and D)

**Role** Appendix generator designer · audit Items 9–13 · **Date** 2026-07-27
**Base** tree CLEAN at `cf435f0` on `main`.
**This is a design document. I wrote no generator code, edited no `.tex`, and touched no `.mod`.**
No `git` state-mutating command was run. No Dynare run was launched.

## Authorities used (in the brief's order of precedence)

| # | source | how it was read | freshness evidence |
|---|---|---|---|
| A1 | `M_.endo_names` / `M_.exo_names` / `M_.param_names` / `M_.params` / `M_.aux_vars` | parsed first-hand out of `dynare/+au_pac/driver.m` (the compiled model object; `mtime 2026-07-27 15:36`) | see below |
| A2 | `dynare/au_pac.mod` | read at the cited definition lines | tree clean at HEAD, so file content == committed content |
| A3 | `documentation/rdp/appendix/{C_variables,D_parameters}.tex` | parsed cell-by-cell | — |
| A4 | `documentation/rdp/_inventory/{variables_db,parameters_db}.md` | parsed | self-stamped "Generated 2026-07-19" |

**Freshness of A1 verified, not assumed.** `driver.m` predates the `.mod` mtime, so I cross-checked
12 parameters spanning the file (`alpha_s_uip`, `kappa_w`, `lambda_rw_lvl`, `alpha_s_nfa`,
`theta_nfa`, `beta_s_tot`, `nfa_reval`, `rho_s`, `lambda_pcom`, `rho_pop`, `b0_c`, `sigma_nm`)
against their `au_pac.mod` assignment lines. **12 of 12 agree exactly.** `eps_u_meas` (the
2026-07-28 addition) is present in `driver.m`'s `M_.exo_names`. `[stated]` A1 is therefore treated
as current for this pass — but §2.1 below makes that check a permanent, automated one rather than
something an agent re-does by hand.

**Evidence discipline** `[stated]` = measured first-hand in this pass · `[inferred]` = a reasoned
read · `[assumed-absent]` = nothing in the repo addresses it. **Every number in §1 was re-derived in
this pass from A1–A4. Nothing is copied from `PAPER_CONSISTENCY_AUDIT.md`, and one figure in that
audit is corrected below (§1.3, footnote on line numbering).**

---

## 1. Measurements — the case for generation

### 1.1 Live dimensions, and the fact that decides the whole design

```
M_.exo_nbr       =  93
M_.endo_nbr      = 410
M_.orig_endo_nbr = 363          (block-declared)
auxiliaries      =  47          (indices 364..410; M_.aux_vars(1..47))
M_.param_nbr     = 663
```
`[stated]` Auxiliary type breakdown from `M_.aux_vars(i).type`: **4** type-8 (diff operator),
**9** type-9 (lagged diff), **34** type-1 (endogenous lag ≥ 2). Total 47.

**The decisive fact: `M_` carries no descriptive metadata whatsoever.** `[stated]`

| field | entries | entries where the long/tex form differs from the bare code name |
|---|---|---|
| `M_.endo_names_long` / `M_.endo_names_tex` | 410 | **0** |
| `M_.exo_names_long` / `M_.exo_names_tex` | 93 | **0** |
| `M_.param_names_long` / `M_.param_names_tex` | 663 | **0** |

`au_pac.mod` uses **no** Dynare `(long_name='…')` annotations and **no** `$tex$` declarations
anywhere. So a generator can obtain, for free and with certainty, **every name and every parameter
value** — and **zero descriptions, zero LaTeX symbols, zero units, zero identification statuses**.
Everything in §2 follows from that asymmetry: *names and values are generated; the four
human-authored columns must be sourced and completeness-checked.*

### 1.2 Appendix C — measured, `appendix/C_variables.tex`

The file contains 392 `\texttt{}` occurrences. One is prose (`\texttt{dynare/au\_pac.mod}` in the
intro paragraph), leaving **391 table rows carrying 389 distinct names**. `[stated]`

| defect | count | detail |
|---|---|---|
| declared endogenous absent (of 363) | **74** | includes `pi_au`, `piQ`, `i_au`, `dln_c`, `dln_ib`, `dln_n`, `ln_n_level`, `ln_QN`, and all six `pac_expectation_pac_*` |
| exogenous absent (of 93) | **6** | `eps_10y`, `eps_u_meas`, `eps_var_n`, `eps_var_pQ`, `eps_var_rKB`, `eps_var_yh` |
| auxiliary endogenous absent (of 47) | **47** | none is listed; the appendix does not acknowledge the class |
| rows whose name is in **no** part of `M_` | **13** | listed in full in §5.3 |
| **duplicated rows** (same code name, twice, different symbol) | **2** | `dln_h_star` at `C:91` **and** `C:92`; `dy_bar_gap` at `C:116` **and** `C:342` |

**95 name-level defects.** (The audit reported 80; that figure is `74 + 6` and excludes the phantom
and duplicate classes. The two duplicated rows are a finding of this pass and are new.)

Arithmetic closes: 289 covered endo + 87 covered exo + 13 phantoms = 389 distinct; +2 duplicates =
391 rows. `[stated]`

Of the 13 phantoms, **12 occur zero times in `au_pac.mod`**. The thirteenth, `iad_ne`, occurs
exactly once — at `au_pac.mod:3298`, as an **equation** name (`[blockname='',name='iad_ne']`). It
is published in the variable glossary as though it were a variable. `[stated]`

The appendix's own opening sentence (`C_variables.tex:10–12`) claims it "lists **every** endogenous
and exogenous variable declared in `dynare/au_pac.mod`". It lists 79.6 % of the endogenous and
93.5 % of the exogenous, and 13 things that are not variables.

### 1.3 Appendix D — measured, `appendix/D_parameters.tex`

**295 data rows** (four-cell `&` rows, excluding the two repeated header rows) against **663** live
parameters. `[stated]`

**The structural defect that explains why D has never been swept: Appendix D contains no code
names.** The entire file has exactly one `\texttt{}` and it is in the intro prose
(`results\_*.mat`). Every row is keyed on a hand-written LaTeX symbol. **There is no join key
between Appendix D and `M_.params`,** so no mechanical check of D has ever been possible, and none
of the four columns can be validated. This is the root cause, not the individual wrong values.

Measured row-level facts:

| fact | measurement |
|---|---|
| rows printing `---` in the Value column | **91** (plus one row whose *Status* cell is `--- (wrong-signed; zeroed, see text)`) → **92 / 295 = 31 %** of published rows publish no number |
| status tokens in use | `Cal` 153 · `Est` 134 · `Cmp` 3 · `Imp` 2 · `Cal-D` 1 · 2 free-text |
| coverage ceiling | ≤ 295 / 663 = **44.5 %**; ≥ **368** live parameters are unpublished |

Confirmed value/status defects, each re-derived from `M_.params` **and** the `.mod` definition line:

| D row | published | live | source |
|---|---|---|---|
| `D:349` `$\alpha_{s,uip}$` | `0.150` · **Est** | **0.0185** · not estimated | `M_.params(147)`; `au_pac.mod:1401` |
| `D:184` `$\kappa_w$` | `17.0` · **Est** | — | duplicate, see below |
| `D:235` `$\kappa_{w}$` | `351.7` · **Cal-D** | **351.7** | `M_.params(406)`; `au_pac.mod:1235` |
| `D:187` `$\lambda_{rw,lvl}$` | `0.850` · Cal · "AR" | **0.055**, an EC speed | `M_.params(434)`; `au_pac.mod:1339` |
| `D:348` `$\rho_s$` | `---` · Est | **0.775** | `M_.params(487)`; `au_pac.mod:1399` |
| `D:351` `$\lambda_{pcom}$` | `---` · Est | **0.10** | `M_.params(76)`; `au_pac.mod:1691` |
| `D:357` `$nfa_{reval}$` | `---` · Cal | **0.45** | `M_.params(488)`; `au_pac.mod:1446` |
| `D:358` `$\theta_{nfa}$` | `---` · Cal | **0.05** | `M_.params(489)`; `au_pac.mod:1452` |
| — | **absent** | `alpha_s_nfa` = **0.002** | `M_.params(444)`; `au_pac.mod:1475` |
| — | **absent** | `beta_s_tot` = **0.0003** | `M_.params(149)`; `au_pac.mod:1406` |

`alpha_s_uip`'s published `0.150` is `0.150 / 0.0185 = 8.108×` its live value. `[stated]`

> **Correction to the audit.** `PAPER_CONSISTENCY_AUDIT.md` item 10 cites `alpha_s_uip` at
> `D_parameters.tex:348`. Line 348 is `$\rho_s$`; `alpha_s_uip` is at **line 349**. Cited here so
> the next agent patches the right line. This is precisely the failure mode the standing lesson
> names, and it is the third reason the fix must be generation rather than another hand pass.

**New defect class, not found by the audit's spot-check: Appendix D publishes parameters that do
not exist in the model.** Four are provable despite the missing join key, because
`_inventory/parameters_db.md` names them and their D symbols are unambiguous: `[stated]`

| D row | symbol | published | occurrences in `au_pac.mod` | in `M_.params`? |
|---|---|---|---|---|
| `D:49` | `$g_{gi}$` | `0.75` · Cal | **0** | no |
| `D:185` | `$\lambda_{wm}$` | `0.700` · Cal | **0** | no |
| `D:186` | `$\lambda_{wnmk}$` | `0.800` · Cal | **0** | no |
| `D:359` | `$\alpha_{s,pcom}$` | `---` · Cal | **0** | no |

An exhaustive phantom sweep of D is *impossible today* — there is no key to sweep on. That is the
argument for §2.3 in one line.

### 1.4 Where descriptions can actually come from — measured yield

**Harvesting the inline `.mod` declaration comment does not work for variables.** Measured over the
declaration blocks (`var` at 113 lines; `varexo` block at `au_pac.mod:1923`; `parameters` blocks at
`:400`, `:1284`, `:1292`, `:1300`, `:1477`, `:2107`): `[stated]`

| class | name sits alone on its line **and** the line has a `//` comment | shares a comment with other names | no comment at all |
|---|---|---|---|
| endogenous (363) | **25** | 15 | 323 |
| exogenous (93) | **1** | 0 | 92 |
| parameters (663 at the time of writing; **642 after the 2026-07-28 dead-parameter removal**) | **3** | 30 | 630 |

**Under 7 % of names have a usable one-to-one declaration comment.** A "harvest the inline comment"
contract, taken alone, would produce an appendix that is 93 % `[undescribed]`. It must be a
*fallback*, not the primary source.

**For parameters, the assignment line is far richer than the declaration line.** `[stated]`
- **655 / 663** parameters have a single-line `name = value;  // comment` assignment.
- **363 / 663** carry a non-empty inline comment on that line.
- **8** have no single-line assignment: `o_cst_c`, `o_cst_g`, `o_cst_ib`, `o_cst_x`, `o_gds_c`,
  `o_gds_g`, `o_gds_ib`, `o_gds_x` — all assigned several-per-line at `au_pac.mod:1642`.
- **1** is assigned twice on separate single lines: `alpha_i_live` (`:1173` = `1.04`, `:1175` =
  `alpha_i`). Last-write-wins; `M_.params` is the arbiter.

*Any future tagging convention that assumes one assignment per line will silently miss these 9.*

**Existing curated corpora, measured against `M_`:** `[stated]`

Counted on **table row keys** — the name in the row's key column, i.e. a row that actually carries a
description — **not** on backtick mentions anywhere in the file: `[stated]`

| corpus | covers | phantom rows | duplicated names |
|---|---|---|---|
| `_inventory/variables_db.md` | 292/363 endo · 88/93 exo · **0/47 aux** | 13 (the same 13 as Appendix C) | 36 endo · 0 exo |
| `_inventory/parameters_db.md` | **292**/663 params (308 distinct row keys, 16 of them phantom) | **16** (incl. `pibar_au`, which is an *endogenous variable*, not a parameter) | 12 |

> **Measurement trap, recorded because I fell into it in this pass.** A backtick-scan of
> `parameters_db.md` returns 301 names; the row-key count is **292**. The nine-name difference is
> parameter names mentioned in *other rows' Notes and Description cells*. A mention is not a
> description, and seeding a side-file from mentions would carry nine names across with an empty
> description column while the completeness check reported them as covered. **Seed and count on row
> keys only.**

**Union coverage → the true curation debt:** `[stated]`

| class | best available union | still undescribed |
|---|---|---|
| endogenous (363) | App C ∪ `variables_db` = 292 | **71** |
| exogenous (93) | App C ∪ `variables_db` = 88 | **5** |
| auxiliary (47) | 0 curated — but **all 47 derive mechanically** (§2.2 R2) | **0** |
| parameters (663) | `parameters_db` ∪ `.mod` assignment comment = **438**; plus 135 `h_pac_*` and 10 `b_covid_*` rule-describable = **583** | **80** |

**Total needing a human sentence: 156 names.** Listed in full in §5.2.

### 1.5 Where identification status can come from — measured, and the answer is "nowhere yet"

Scanning every parameter's assignment-line comment for a classification keyword: `[stated]`

| keyword class found in the comment | parameters |
|---|---|
| estimate marker only (`t=`, `se`, `HAC`, `estimat`, `OLS`, `R2`, `2SLS`, `N=`, `IV`) | 41 |
| `CALIBRAT*` only | 17 |
| `IMPOSED` / `NORMALISAT*` only | 4 |
| `PINNED` / `DISCLOSED` only | 2 |
| **two or more, conflicting** | 8 |
| **none** | **591** |

**Status is derivable for 64 of 663 parameters, and ambiguous for 8 of those.** It cannot be
harvested. `[stated]`

**Reusing the Leg-E `@prov` machinery for status: assessed and REJECTED.** Two independent reasons,
both measured:
1. **Coverage.** `au_pac.mod` contains exactly **one** `@prov` tag (`:1799`,
   `data/io_bridge_coefficients.csv`) and **zero** `@prov-exempt` tags. `[stated]` A status source
   with 1/663 = 0.15 % coverage is not a source.
2. **Semantics.** `@prov` answers *"does a tracked artefact reproduce this literal?"*. Status
   answers *"was this estimated, calibrated, imposed, computed, or pinned-because-unidentified?"*.
   These are orthogonal: a calibrated parameter has no artefact *by construction* and would never
   carry a `@prov` tag, yet it has a perfectly well-defined status. Overloading `@prov` would
   corrupt a guard that currently works (Leg E, falsification-tested 2026-07-27) in order to serve
   a different question. **Leave Leg E alone.**

---

## 2. Architecture

### 2.0 Shape: three stages, and only the first needs MATLAB

```
  [1] export_model_object.m   MATLAB, serialised, gate-owned
        au_pac.mod  --dynare-->  M_  -->  dynare/aux/model_object.json     (TRACKED artefact)
                                                    |
  [2] make_appendix_tables.py  python3, MATLAB-free, runs on a doc build
        model_object.json + _inventory/*.tsv  -->  appendix/gen/*.tex + *.tsv + completeness report
                                                    |
  [3] check_appendix_tables.sh  python3, read-only, no compile — Tier-3 leg candidate
        re-derives everything and asserts §4
```

Rationale, and it is the same rationale that made `check_gn_residuals` and `repin_irf` work:
**the expensive authoritative step is separated from the cheap repeatable one, and the cheap one is
what runs on every build.** Stage 1 costs a Dynare compile and inherits the shared-`dynare/au_pac/`
serialisation hazard, so it runs only when the model changes. Stages 2 and 3 are pure functions of
tracked files and can run on a dirty tree with no clean-tree precondition (the Leg-E precedent).

### 2.1 Stage 1 — `dynare/export_model_object.m`

Run from the **repo root**, matching `check_gn_residuals`'s convention:

```
matlab -batch "addpath('dynare'); export_model_object"
```

It compiles `au_pac.mod` at the **production flag set** and writes `dynare/aux/model_object.json`
(tracked; add a `!dynare/aux/model_object.json` negation to `.gitignore` as
`provenance_backlog.txt` already does). Contents:

```jsonc
{
  "stamp": {
    "generated":   "2026-07-31T09:14:22+10:00",
    "mod_sha1":    "<git hash-object dynare/au_pac.mod>",
    "repo_head":   "<git rev-parse HEAD>",
    "dynare_ver":  "7.0",
    "flags":       {"REGIME": 0, "BEVERIDGE": 2, "COMFX": 0, "OPS": 0}
  },
  "counts": {"endo": 410, "orig_endo": 363, "aux": 47, "exo": 93, "param": 663},
  "endo":  [{"i": 1, "name": "...", "aux": false}, ...],           // all 410, in M_ index order
  "aux":   [{"i": 364, "type": 8, "orig_index": 135,
             "orig_lead_lag": 0, "orig_expr": "diff(ln_c_level)"}, ...],   // all 47
  "exo":   [{"i": 1, "name": "eps_10y"}, ...],                     // all 93
  "param": [{"i": 1, "name": "a_c_i", "value": -0.48}, ...]        // all 663, %.17g round-trip
}
```

Three non-obvious requirements:

- **`flags` is mandatory and is printed in the appendix.** Parameter *declarations* are gated only
  by `COMFX` and `BEVERIDGE`, so `param_nbr` is regime-invariant — but the appendix must still state
  which build it publishes, because a reader cannot otherwise tell whether `eps_v`/`xi_match` are in
  or out. The generator refuses to emit if `flags` is absent.
- **`%.17g`, not `%.4f`.** The JSON is the value authority; rounding is a *presentation* decision
  taken in stage 2. Storing rounded values would make check §4.4 vacuous.
- **`mod_sha1` is the staleness key**, not an mtime. mtimes lie after a checkout — that is exactly
  why I had to hand-verify 12 parameters at the top of this document. Stage 3 turns that hand check
  into an assertion.

**MATLAB-free cross-check (recommended, cheap).** Stage 3 re-parses `dynare/+au_pac/driver.m`
directly and asserts it reproduces the JSON name-for-name and value-for-value to `1e-12`. That is
the check I performed by hand on 12 parameters; automated, it covers all 663 and removes the
"is `driver.m` stale?" question from every future pass. Cost: ~0.5 s of python.

### 2.2 Stage 2a — Appendix C generator

Iterates `for i = 1:410` over `M_.endo_names` then `for i = 1:93` over `M_.exo_names`. **It never
iterates over a hand-written list.** Duplicates and phantoms are therefore impossible by
construction, which is the whole point.

Description resolution, highest precedence first:

- **R1 — `M_` native `long_name`.** Currently 0/503, so inert. Supported anyway, at the top, so that
  if `au_pac.mod` ever adopts `var pi_au (long_name='Headline CPI inflation, %/quarter')` the
  generator switches to the single-source form with no code change and no side-file entry. **This is
  the recommended long-run destination**; it is barred this pass because it edits the `.mod`.
- **R2 — derived rule, auxiliaries.** All 47 auxiliaries carry `orig_expr`, `orig_index` and
  `orig_lead_lag` in `M_.aux_vars` `[stated]`, so:
  - type 8 / 9 → `Dynare auxiliary: \texttt{diff(ln\_c\_level)}` (from `orig_expr`)
  - type 1 → `Dynare auxiliary: lag k of \texttt{<M_.endo_names{orig_index}>}` (from
    `orig_lead_lag`)

  Units are inherited from the parent variable's side-file row. These 47 require **no curation**.
- **R3 — derived rule, `pac_expectation_pac_*` (6 names).** Mechanical from the block suffix:
  `PAC expectation term for the <block> block`. No curation.
- **R4 — curated side-file** `documentation/rdp/_inventory/var_glossary.tsv` (§2.4).
- **R5 — inline `.mod` declaration comment**, used **only** where the declaration line carries
  exactly one name (25 endo + 1 exo). Emitted with a trailing marker so a reader and a reviewer can
  see it was auto-harvested rather than authored. Shared-line comments (15 endo) are **never**
  harvested: a comment describing four variables is not a description of any one of them, and
  silently attributing it to all four is a manufactured fact.
- **R5b — trailing comment on the `[name='X']`-tagged equation** *(added 2026-07-28)*. Ranks below
  R5, above R6, and carries the same auto-harvested dagger.

  *Why it was added.* R5's single-name restriction is right for shared declaration lines, but it
  also excludes 27 endogenous names declared in grouped `var(log_deflator = LT_YEN) ln_YEN ln_XN
  ln_MN …;` lines — where the grouping encodes a shared deflator and carries real meaning, so
  splitting it apart merely to expose a comment would damage the source to serve the generator.
  Measured: 11 of those 27 already carried a good description on their own equation line
  (`ln_CN = ln_C + p_C_level/100;   // nominal consumption`) that R5 structurally could not reach.
  Unlike a shared-line comment, an equation comment attaches to exactly one name, so there is no
  manufactured-fact problem.

  *Why it is filtered.* An equation comment explains the EQUATION, which is not always a
  description of the VARIABLE. The first unfiltered pass described 22 names, and ~6 were unusable:
  a dated changelog note (`P2 (2026-06-25): …`), a cryptic fragment (`adding-up trap: == 0`, emitted
  identically for two different variables), pure preprocessor mechanics (`+pi_ss_au offset cancels
  the detrend => dynamics unchanged`), and one comment that discussed a *different* variable. A
  wrong description in the paper is worse than `[undescribed]`, so `r5b_usable()` rejects those
  shapes and the name stays in the ratchet where it remains visible. Net yield after filtering:
  **15 names**. Note the filter is deliberately blunt and will produce false negatives — `ln_N_eff`
  has a usable comment but its first candidate line is rejected and the scan stops there. That is
  the intended bias.

  Harvested rows are **debt, not finished prose**: the dagger marks them for replacement by curated
  `var_glossary.tsv` entries, which outrank them.
- **R6 — `UNDESCRIBED`.** The row is **still emitted**, with the Description cell rendered
  `\textsc{[undescribed]}` and the name recorded in the completeness report.

**The answer to "how does a new variable get a description".** The generator maintains
`documentation/rdp/_inventory/undescribed_backlog.txt` — a **set-pinned, shrink-only ratchet**, the
exact E2 mechanism from `check_provenance.sh`, chosen because it is already in production here and
has been falsification-tested:

| condition | outcome |
|---|---|
| an R6 name is **not** in the pin | **FAIL (exit 1)** — a new undescribed name has appeared |
| the R6 set **equals** the pin | **WARN (exit 2)** — known debt, build proceeds, rows print `[undescribed]` |
| the R6 set is a **strict subset** | **PASS + ratchet notice** — run `--repin` |
| `--repin` when the set is **not** a subset of the pin | **REFUSED** — closes the fix-one-add-one loophole |

Add `eps_u_meas` to `varexo` and the very next generator run exits 1 naming it. It cannot reach a
published table silently, and it cannot silently *fail* to reach one either — the two failure modes
that produced Item 9. **A missing description degrades a cell; it never removes a row.**

### 2.3 Stage 2b — Appendix D generator

Iterates `for i = 1:663` over `M_.param_names`. Value comes from `M_.params(i)` and from nowhere
else. `---` is not a representable output: every parameter has a live scalar, so all 92 `---` cells
disappear by construction, and `kappa_w`-twice and `g_gi`-which-does-not-exist become
unrepresentable.

Three columns still need sourcing:

**Description.** Precedence: R1 (`param_names_long`, currently inert) → **P2 curated side-file** →
**P3 rule-derived** for the two large mechanical families → **P4 assignment-line comment**, cleaned
→ **P5 `[undescribed]`** + ratchet.

P3 covers 145 of the 225 otherwise-undescribed parameters `[stated]`:
- **135 `h_pac_*`** — the name is a complete specification. `h_pac_c_var_s_gap_lag_1` →
  `Belief-VAR h-vector weight: consumption block, regressor \texttt{s\_gap}, lag 1`;
  `h_pac_c_constant` → `Belief-VAR h-vector constant, consumption block`. These are written back by
  `regen_hpac` under Tier-3 Leg A, so their *values* are already machine-maintained; only the prose
  was missing.
- ~~**10 `b_covid_{crash,bounce}_{c,ib,ih,n,pQ}`**~~ — these 10 parameters were **REMOVED from
  au_pac.mod on 2026-07-28** (declared, set to 0, referenced by no equation). The P3 branch that
  described them is now unreachable and can be deleted at the next touch of this generator.

**Layout consequence.** 135 `h_pac_*` rows would swamp a 528-row appendix. Emit **two** longtables
in the same section: **D.1** the 528 non-`h_pac_*` parameters under the existing 22 group headings,
and **D.2** the 135 h-vector weights, grouped by PAC block. Appendix D today publishes only a
"Belief-VAR h-vector parameters (summary)" heading; D.2 replaces it with the complete listing at no
curation cost. The §4 bijection is checked over **D.1 ∪ D.2 = 663**, not over either alone.

**Identification status.** §1.5 shows it is not derivable. Three options were assessed:

| option | verdict |
|---|---|
| reuse `@prov` | **REJECT** — 1/663 coverage; and it answers a different question (§1.5) |
| new `// @class <code>` tag on the assignment line | **RIGHT long-run answer, barred this pass.** One token beside the value, dies when the parameter dies, no side-file to drift. Requires editing `au_pac.mod` — out of scope by instruction. |
| curated side-file keyed on parameter name, with a completeness check | **ADOPT NOW** |

Design them to compose rather than compete: the generator reads `@class` at **higher** precedence
than the side-file, so `au_pac.mod` can adopt tags **incrementally** — every tag added deletes one
side-file row, and the day coverage reaches 663 the side-file's status column is deleted outright.
The side-file is scaffolding with a defined demolition path, not a permanent second source.

**Status vocabulary — unchanged.** Reuse D's existing preamble codes verbatim: `Est`, `Cal`, `Imp`,
`Cmp`, `Cal-D`. The status field is free text with a **required leading code token**, which
preserves the two free-text rows already in the file (e.g. `Est ($t_{NW}=13.98$, ABS 5206, fix-fleet
B9)`) while keeping the field machine-checkable. The generator validates the leading token against
the closed set and **FAILs** on an unknown one — so a new status class forces a conscious edit to
D's preamble paragraph, which is where the codes are defined for the reader.

> Note for whoever curates the status file: D's preamble currently asserts `kappa_w` is "the only
> such [Cal-D] parameter at present". Measured, `Cal-D` occurs on exactly 1 row `[stated]`, so the
> sentence is *currently* true — but the moment the sweep classifies a second one it becomes false.
> Make the count generated (`\newcommand{\NcalD}{…}` written by stage 2), or drop the clause. This
> is the "correction survives on one surface while its consequence lives on elsewhere" pattern; do
> not seed a fresh instance of it.

### 2.4 The side-files

Two TSV files, in `documentation/rdp/_inventory/`, tab-separated (LaTeX contains commas and
semicolons; TSV avoids quoting entirely), one header row, `#` comments allowed:

```
var_glossary.tsv
  name  kind  symbol_tex  description  units  note
  # kind ∈ {endo, exo}; aux rows are NOT curated (rule R2 supplies them)

param_glossary.tsv
  name  group  symbol_tex  description  status  fmt  note
  # group must be one of D's 22 existing headings, or a new one added deliberately
  # fmt: optional printf spec; blank = the default rule (§3)
```

**Keyed on the `M_` code name — the join key Appendix D has never had.** This single change is what
makes every check in §4 possible.

Seeding, with measured yields:
- `var_glossary.tsv` ← Appendix C's 289 + 87 surviving rows (they already carry
  `symbol_tex`/`description`/`units`, and 13 phantoms + 2 duplicates are dropped on the way in),
  union `variables_db.md`'s extra rows. **380 of 456 non-auxiliary names seeded; 76 blank.**
- `param_glossary.tsv` ← `parameters_db.md` (292 usable row keys, 16 phantoms dropped), union the
  363 assignment-line comments, union the 145 rule-described. **583 of 663 seeded; 80 blank.**

Appendix D's own 295 rows are **not** a usable seed for the name-keyed file: they have no names, so
migrating them means a human matching 295 LaTeX symbols to 663 identifiers. The right move is to
seed from `parameters_db.md`, generate, and then **diff the generated table against the old D once,
by eye, to harvest any better wording** — with the standing understanding that D's *values and
statuses* are known-untrustworthy and only its *prose* may be carried across.

### 2.5 Completeness report

Stage 2 always writes `research/paper_rdp/rdp_fix_2026-07-31/appendix_completeness.txt` (and re-writes it on
every run): counts by class, the full `[undescribed]` name list, the ratchet verdict, the stamp
block, and any side-file rows that are not in `M_`. It is the artefact a reviewer reads instead of
diffing a 1 000-line `.tex`.

---

## 3. LaTeX output contract — drop-in, no restyling

**Split each appendix into a hand-owned wrapper and a machine-owned body.** A generator that
rewrites the whole file would clobber the intro prose, which is genuine authored content and is
where the completeness claim and the status-code definitions live.

```
appendix/C_variables.tex        HAND-OWNED: \section, \label, intro paragraph,
                                            \input{appendix/gen/C_variables_body}
appendix/D_parameters.tex       HAND-OWNED: \section, \label, status-code paragraph,
                                            \input{appendix/gen/D1_parameters_body}
                                            \input{appendix/gen/D2_hvectors_body}
appendix/gen/*.tex              MACHINE-OWNED: never hand-edit
appendix/gen/*_values.tsv       MACHINE-OWNED sidecar (§4.4)
```

`main.tex:69–70` keeps `\input{appendix/C_variables}` / `\input{appendix/D_parameters}` unchanged.

**The body files reproduce the existing skeleton verbatim.** Column specs stay exactly as they are —
`L{2.5cm}L{3.2cm}L{6.0cm}L{2.0cm}` for C, `L{2.8cm}L{6.2cm}L{1.6cm}L{2.8cm}` for D — as do the
`\begingroup\small`, the `\caption`/`\label` (`tab:variables`, `tab:parameters`), the
`\endfirsthead`/`\endhead`/`\endfoot`/`\endlastfoot` blocks and the booktabs rules. **No new
packages.** The generator uses only `booktabs`, `longtable` and the `L{}` `newcolumntype` already
declared at `preamble.tex:24`, `:25`, `:27`. `[stated]` Any cross-reference to
`\ref{tab:variables}` or `\ref{tab:parameters}` elsewhere in the document keeps resolving.

**Group headings** reuse the existing forms byte-for-byte:
`\multicolumn{4}{l}{\textbf{Endogenous variables}}\\[2pt]` in C (plus a new
`\textbf{Auxiliary variables (Dynare-generated)}` third block), and
`\multicolumn{4}{l}{\textit{<group>}}\\[2pt]` in D, drawing `<group>` from the side-file's `group`
column, emitted in the file's current heading order.

**Row emission**

```latex
<symbol_tex> & \texttt{<name, _ escaped as \_>} & <description> & <units> \\
```

- Ordering: alphabetical by code name within each block — the convention C already states in its
  intro. Sort with a fixed C-locale byte order so the output is reproducible across machines.
- Escaping: `_` → `\_` inside `\texttt{}` only. `symbol_tex` and `description` are passed through as
  authored LaTeX (they contain intentional math), but the generator **validates balanced `$` and
  braces per cell and FAILs on an imbalance** — a broken cell must not become a broken PDF build.
- Undescribed: `\textsc{[undescribed]}`. Auto-harvested (R5/P4): description followed by
  `\,\textsuperscript{\dag}`, with the dagger explained once in the hand-owned wrapper.
- Value formatting (D): default `%.4g`, with two overrides — trailing-zero preservation where the
  source literal carries it (`0.700`, not `0.7`), and the side-file `fmt` column for anything
  needing more digits. `beta_s_tot = 0.0003` and `alpha_s_nfa = 0.002` render correctly under
  `%.4g` and need no override; `rho_pcom = 0.3839` needs `%.4f`. Check §4.4 makes any formatting
  error a hard failure rather than a silent rounding.

**Provenance header**, first lines of every generated file, so no future agent hand-patches it:

```latex
% GENERATED FILE — DO NOT EDIT. Regenerate: dynare/aux/make_appendix_tables.py
% Source: dynare/aux/model_object.json  (mod_sha1 3f9a…, HEAD cf435f0,
%         flags REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0, exported 2026-07-31T09:14)
% Descriptions: documentation/rdp/_inventory/{var,param}_glossary.tsv
% Checks: dynare/aux/check_appendix_tables.sh  (see research/paper_rdp/rdp_fix_2026-07-31/C_appendix_generators.md §4)
```

The wrapper prose must also state the build flags in the text — a reader of Appendix C cannot
otherwise know whether the 7 Beveridge variables and `eps_v` are in scope. And the false "lists
**every** … variable" sentence (`C_variables.tex:10–12`) is replaced by a **generated** count
sentence, so it can never again claim more than it delivers.

---

## 4. Acceptance checks — `dynare/aux/check_appendix_tables.sh`

Read-only, python3, no Dynare compile, no clean-tree precondition. Exit `0` PASS / `2` WARN / `1`
FAIL, matching `check_provenance.sh`. A viable **Tier-3 Leg F**.

**4.1 Bijection, Appendix C.** The set of code names emitted in `gen/C_variables_body.tex` equals
`set(endo) ∪ set(exo)`, cardinality **503** (410 + 93). Any emitted name absent from `M_` → FAIL,
naming it. Any `M_` name not emitted → FAIL, naming it. *This is the check that catches the 74, the
6, the 47 and the 13.*

**4.2 Bijection, Appendix D.** Names emitted across `D1 ∪ D2` equal `set(M_.param_names)`,
cardinality **663**. Same two-sided failure. *This catches the ≥368 missing and the 4 phantoms.*

**4.3 Uniqueness.** Emitted row count equals distinct name count, per table and in total.
*Structurally this cannot fail* — the generator iterates the `M_` index — so a failure here means
someone hand-edited a generated file, which is exactly what the check is for. *This is the check
that makes `kappa_w`-twice and `dln_h_star`-twice permanently impossible.*

**4.4 Value fidelity, two-sided.** The generator writes a machine sidecar
`gen/D_parameters_values.tsv` (`name`, `%.17g` value, printed literal). The checker asserts:
(a) sidecar value == `model_object.json` value **bit-for-bit**; and (b) the *printed literal*,
parsed back as a double, equals the sidecar value to within the declared print precision.
Checking only the printed literal would let a formatting bug through; checking only the sidecar
would let a rendering bug through. Both, or neither.

**4.5 Description completeness.** The `[undescribed]` set is a subset of
`undescribed_backlog.txt`; any name outside it → FAIL. Shrink-only ratchet, `--repin` refuses a
non-subset.

**4.6 Side-file hygiene.** Every `name` in either `.tsv` exists in `M_`. **This is the check that
would have caught `pv_c_aux`, `ln_MEN`, `g_gi` and the 16 phantom `parameters_db` rows.** Also: no
duplicate `name` within a side-file; every `group` in `param_glossary.tsv` is a declared heading;
every `status` starts with a code from the closed set.

**4.7 Staleness.** `model_object.json`'s `mod_sha1` equals `git hash-object dynare/au_pac.mod`
today. Mismatch → WARN on a doc build, **FAIL** in Tier-3. This is the hand check at the top of this
document, automated.

**4.8 Compiled-object cross-check.** Re-parse `dynare/+au_pac/driver.m` and assert it reproduces
`model_object.json` exactly: all 410 / 93 / 663 names, and all 663 values to `1e-12`. Catches both a
stale JSON and a stale `driver.m`.

**4.9 Falsification tests — required before the guard is trusted.** The repo's own standard
(`check_tier3_sync.sh`'s legs, `check_provenance.sh`) is that a guard is proven to fail before it is
believed. Minimum set, each expected to exit 1 and to *name the offending item*:

| # | perturbation | must trip |
|---|---|---|
| F1 | delete one row from `param_glossary.tsv` | 4.5 |
| F2 | hand-edit one value in `gen/D1_parameters_body.tex` | 4.4(b) |
| F3 | add `eps_test` to a scratch copy of `varexo` and re-export | 4.1 **and** 4.5 |
| F4 | add a row to `var_glossary.tsv` for a name not in `M_` | 4.6 |
| F5 | touch `au_pac.mod` without re-exporting | 4.7 |
| F6 | duplicate one row in a generated body file | 4.3 |
| F7 | edit one value in `model_object.json` only | 4.8 |

Follow `check_provenance.sh`'s `--check-file` precedent: perturbations run against a **scratch copy**
so no falsification test ever mutates `au_pac.mod`.

---

## 5. What this pass delivers vs. what needs curation

### 5.1 Deliverable boundary — stated plainly

**This pass delivers this design document and the measurements in §1. It delivers no code and no
`.tex` edit.**

A subsequent build pass can deliver, **mechanically and with no human judgement**:

| | |
|---|---|
| every name in Appendices C and D | 410 endo + 93 exo + 663 params = **1 166 rows, 100 % coverage** |
| every published parameter value | **663 / 663**, sourced from `M_.params`, `---` unrepresentable |
| auxiliary-variable descriptions | **47 / 47** from `M_.aux_vars` |
| `pac_expectation_pac_*` descriptions | **6 / 6** |
| `h_pac_*` descriptions | **135 / 135** |
| `b_covid_*` descriptions | **10 / 10** |
| deletion of every phantom row | 13 in App C, ≥4 in App D, 16 in `parameters_db.md` |
| deletion of every duplicate row | 2 in App C, 1 in App D (`kappa_w`) |

**Full, correct descriptions for all 363 endogenous variables are not achievable in one pass, and
this design does not pretend otherwise.** The honest deliverable is: *generator + completeness
report + the explicit list of names needing a human sentence, with every one of those names still
appearing in the published table marked `[undescribed]`.* A table that silently omits them is the
defect being fixed, not an acceptable interim.

**Sequencing recommendation.** Ship stages 1–3 with the 156 blanks marked and pinned, and rebuild.
That is strictly better than today's appendix on every measurable axis — 95 name defects in C and
≥368 unpublished parameters in D become 0 and 0, and 156 honest `[undescribed]` cells replace them.
Curating the 156 is then a separate, reviewable, un-urgent pass against a stable target, and the
ratchet guarantees the number can only fall.

### 5.2 The 156 names needing a human description

**71 endogenous** `[stated]`
`b_s_gap_lag` `cf_ibm_gap` `dln_Q_m` `dln_Q_nmk` `dln_c` `dln_ib` `dln_ih` `dln_k` `dln_k_g`
`dln_k_m` `dln_n` `i_au` `ln_CN` `ln_G` `ln_GN` `ln_IBN` `ln_IHN` `ln_K_g` `ln_K_m` `ln_MN`
`ln_N_eff` `ln_N_m` `ln_QN` `ln_QN_g` `ln_Q_m` `ln_Q_nmk` `ln_XN` `ln_ib_level` `ln_ib_m_cyc`
`ln_ib_m_level` `ln_n_level` `ln_nmk_resid` `ln_pot_trend` `ln_q_cst_rep` `ln_q_gds_rep`
`ln_q_nm_real` `ln_q_svc_rep` `ln_wdr_dd` `nmk_trend` `pQ_level` `p_C_level` `p_C_star_level`
`p_IB_level` `p_IB_star_level` `p_IH_level` `p_IH_star_level` `p_M_level` `p_Qg_level` `p_Qm_level`
`p_oil_aud_level` `pac_expectation_pac_c` `pac_expectation_pac_ib_m` `pac_expectation_pac_ib_nm`
`pac_expectation_pac_ih` `pac_expectation_pac_n_nm` `pac_expectation_pac_pQ_nm` `pcost_nm_rel`
`piQ` `pi_Q_m` `pi_au` `pi_us` `pi_w_m` `pi_w_nmk` `rKB_hat` `tilt_cst` `tilt_gds` `tilt_svc`
`yhat_cst_rep` `yhat_gds_rep` `yhat_sat_sum_rep` `yhat_svc_rep`

> Rule R3 covers the six `pac_expectation_pac_*` mechanically, so the true endogenous curation load
> is **65**. They are listed here because they are absent from every current surface and a curator
> should confirm the generated wording rather than assume it.
>
> Note what is on this list: `pi_au`, `piQ`, `i_au`, `dln_c`, `dln_ib`, `dln_n`. **Six of the
> model's most-cited variables — several of them named in the abstract's own IRF sentences — have
> never been described in the paper's own glossary.** Curate these first.

**5 exogenous** `[stated]`
`eps_u_meas` `eps_var_n` `eps_var_pQ` `eps_var_rKB` `eps_var_yh`

> `eps_10y` is missing from Appendix C but *is* described in `_inventory/variables_db.md`, so the
> seed supplies it. These 5 are described nowhere in the repository. `eps_u_meas` is the 2026-07-28
> addition; it is the reason §2.2's ratchet FAILs rather than WARNs on a new name.

**80 parameters** `[stated]` (`h_pac_*` and `b_covid_*` excluded — rule-described)
`a_c_PAYG` `a_ib_CIT` `a_n_pop` `a_n_rw` `a_pQ_GST` `b2_ih` `b4_ib` `b4_ih` `beta_c` `beta_nmk_c`
`beta_nmk_xed` `beta_uip` `beta_w` `gamma_reval` `kappa_10` `kappa_ib_y` `kappa_ih_inc` `kappa_mort`
`kappa_pi_us` `kappa_wacc` `kappa_xq` `lambda_dom` `lambda_hyst` `lambda_ibar` `lambda_pi_us`
`lambda_pibar` `lambda_pibar_us` `lambda_q_us` `m_ib` `m_ih` `m_xnr` `o_cst_c` `o_cst_g` `o_cst_ib`
`o_cst_x` `o_gds_c` `o_gds_g` `o_gds_ib` `o_gds_x` `o_svc_g` `o_svc_ib` `o_svc_x` `omega_c`
`omega_ib` `omega_ih` `omega_pQ` `rho_L` `rho_abs` `rho_lambdaN` `rho_pc` `rho_stab_2` `rho_wacc`
`s_BBB_ss` `s_COE_ss` `s_LB_firms_ss` `spread_ss` `w_BBB` `w_COE` `w_LB_firms` `w_iad_e_c`
`w_iad_e_g` `w_iad_e_ib` `w_iad_e_ih` `w_iad_e_x` `w_okun_m` `w_okun_nm` `w_okun_nmk`
`w_ttb4` `w_ttb5` `w_ttb6` `w_ttb7` `w_ttb8` `w_ttb9` `w_ttb10` `w_ttb11` `w_ttb12` `w_ttb13`
`w_ttb14` `w_ttb15` `w_ttb16`

> Note `lambda_hyst` — memory records it as removed-and-off with "DO NOT restore". It is **live in
> `M_.params`** and will therefore be published with its live value. That is correct behaviour: an
> appendix that silently omits a zeroed parameter is how a reader loses the ability to verify it is
> zeroed. Its side-file row needs a status and a one-line note, not an exemption.
>
> **All 663 parameters additionally need a status**, independent of description. §1.5 measured 64
> derivable and 8 ambiguous, so **~599 status assignments are the larger curation task** — larger
> than the description debt, and the one that carries the Item 10–12 defects. Curate status by
> group, using D's existing 22 headings as the work unit.

### 5.3 Rows that must be DELETED, not migrated

**Appendix C, 13 phantom rows** (12 occur zero times in `au_pac.mod`; `iad_ne` occurs once, as an
equation name at `:3298`) `[stated]`
`dln_Q_dw` `dln_lambdaN_LR` `iad_ne` `ln_MEN` `ln_N_nm` `ln_Q_nm` `ln_XEN` `pv_c_aux` `pv_ib_aux`
`pv_ih_aux` `pv_n_aux` `pv_piQ_aux` `pv_rKB_aux`

**Appendix C, 2 duplicate rows** — drop `C:92` (`dln_h_star`) and `C:342` (`dy_bar_gap`); keep one
row each, reconciling the two competing `symbol_tex` values by hand.

**Appendix D, ≥4 phantom rows** `[stated]` — `D:49` `$g_{gi}$`, `D:185` `$\lambda_{wm}$`, `D:186`
`$\lambda_{wnmk}$`, `D:359` `$\alpha_{s,pcom}$`. **This list is not exhaustive and cannot be made
exhaustive today**, because D carries no code names. It becomes exhaustive the moment check 4.2
runs.

**Appendix D, 1 duplicate** — `D:184` `$\kappa_w$` `17.0` `Est` is the retired 2026-06 AENA-switch
vintage; `D:235` at `351.7` `Cal-D` is live. Delete `D:184`.

**`_inventory/parameters_db.md`, 16 phantom rows** (drop on seeding) `[stated]`
`a_ib_pi` `a_ib_u` `a_ib_y` `a_rKB_i` `alpha_s_pcom` `alpha_tp_us` `b_PAC_c` `eta_match` `g_gi`
`kappa_d2y_ph` `kappa_w_okun` `lambda_wm` `lambda_wnmk` `phi_tp_cp` `pibar_au` `rho_LB`

> Four of these (`a_ib_y`, `a_ib_pi`, `a_ib_u`, `a_rKB_i`) are named at `au_pac.mod:2909` as
> **"Exclusive dead params … pruned"** — the `.mod` records their deletion and the paper kept
> publishing them. `pibar_au` is not a parameter at all: it is an **endogenous variable** (present
> in `M_.endo_names`, 41 occurrences in the `.mod`), mis-filed in the parameter database.

---

## 6. Explicitly out of scope

- **`alpha_s_nfa = 0.002` and `theta_nfa = 0.05` stay.** This design *publishes* them — the first is
  absent from Appendix D entirely and the second prints `---` — which is the disclosure the pass is
  asked for. **It does not decide them, sweep them, or move them.** Their side-file rows carry their
  live values, an honest status, and a `note` pointing at the limitations discussion. They remain
  undecided and must be decided together.
- **`phi_pc`** is not identifiable and is not a live remedy; nothing here touches it.
- **`COMFX` stays dead.** It appears in this design only as a build flag recorded in the JSON
  `stamp`, so a reader knows which gating produced the published counts.
- **No parameter, equation, stderr or `.mod` change of any kind.** The `@class` tag convention in
  §2.3 is a *recommendation for a later pass* and is deliberately designed so the generator works
  fully without it.
- **The dimension-convention question (audit Item 1) is not resolved here.** These generators do,
  however, remove the ambiguity's source: `model_object.json` records all four counts under named
  flags, so whichever convention the principal settles on can be quoted from one artefact at all six
  sites, and check 4.7 keeps it honest.

## 7. Traps a builder will hit — all measured, none hypothetical

1. **`driver.m` mtime is not a freshness signal.** It is older than `au_pac.mod` right now and is
   nevertheless correct. Use `mod_sha1` (check 4.7). `[stated]`
2. **Nine parameters break the one-assignment-per-line assumption**: the 8 `o_cst_*`/`o_gds_*`
   assigned several-per-line at `:1642`, and `alpha_i_live` assigned twice at `:1173`/`:1175`. Any
   comment-harvest or `@class` extractor must handle both, or it will silently skip them — the same
   class of extractor bug that inflated the Leg-E backlog 2.24× in July. `[stated]`
3. **Never harvest a shared-line comment.** 15 endogenous and 30 parameters share one comment across
   several names. Attributing it to each is manufacturing a fact.
4. **Two `M_` name spaces overlap in prose but not in `M_`**: `pibar_au` is an endogenous variable
   that `parameters_db.md` files as a parameter. Check 4.6 must be run against the *correct* class
   list per side-file, not against a merged pool.
5. **`M_.aux_vars` is indexed 1..47 but `endo_index` runs 364..410.** Off-by-one here silently
   mislabels every auxiliary. `[stated]`
6. **Do not "fix" the `.mod` because a table disagrees with it.** The paper is wrong; the model is
   right. Every value in Appendix D comes from `M_.params` and from nowhere else, in both
   directions.
