# ⛔⛔ STANDING WORKFLOW — the FULL-FIDELITY PORT: recreate production, equation for equation, in the dd/PF container

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 6bedf259de8e | repo-head: df5b4594 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->

**SUPERSEDES `research/model_build/dd_twin_port/WORKFLOW_dd_twin_IRF_ALIGNMENT.md`** and every driver built on it. That
document optimised the wrong objective: it treated the IRF gap as the work-list and asked, per leg,
whether a difference was *licensed*. **The mandate is not to license differences. It is to have
none.**

## §0 THE MANDATE, AND WHAT WENT WRONG

**Register §1.-136 (2026-08-24), the principal's own words:**

> *"a properly working model in the new dd form/PF solver that recreated production model first,
> then we re-estimated as we go. otherwise it will be hard to know if what we changed was correct."*

**Ruled: FULL FIDELITY FIRST — the twin is to RECREATE PRODUCTION in the dd/PF container.**

⛔ **WHAT HAPPENED INSTEAD.** `research/model_build/dd_twin_port/dd_twin_fidelity_2026-08-23/COVERAGE_PORT_PLAN.md` §4 —
written the day **before** that ruling — recommended **"⚖ never ports"** for five structural items.
Those recommendations were carried into `dd_twin/aux/equivalence_ledger.txt` as **RATIFIED** rows on
2026-08-24, under a ledger ruling the register records as *"the principal ruled the ledger and the
band **by delegation**"*. **No session flagged that a delegated ledger ruling was ratifying permanent
absences one day after full recreation was ordered.**

Two aggravating facts, both `[stated]`:
1. ⛔ **`PD-1`'s justification is CIRCULAR.** Its ground is *"the twin's charter (S02)"*. **S02 is the
   RDP section a session wrote to describe the twin.** The artefact describing the omission was cited
   as the authority permitting it.
2. ⛔ **Its cost/benefit has since been MEASURED WRONG.** `PD-1` was ratified as a bounded magnitude
   effect — *"≤ 6 pp of any one companion's weight"*, licensing **tier 3 only**. §1.-168(5) then
   measured the same aggregate-for-non-mining substitution producing a **TIER-1 SIGN INVERSION** on
   `eps_tot_perm`. **The principal's "we will never replicate IRFs without it" is not a preference —
   it is already in the measurements.**

⭑ **THE DOCTRINE THAT REPLACES THE COST/BENEFIT, and it is the whole reason this document exists:**

> **A LEDGER ROW MAY RECORD ONLY AN IMPOSSIBILITY, NEVER A PREFERENCE.**
> The only admissible grounds are **DATA-BLOCKED** (the series does not exist and cannot be built)
> and **REGIME-GATED** (production itself does not carry it in the REGIME=0 build). *"Expensive"*,
> *"low weight"*, *"the charter says so"* and *"cost/benefit"* are **not grounds**. A row that cannot
> name a series that does not exist is not a licence, it is a to-do.

---

## §1 THE MEASURED STARTING POINT — where the twin actually is

> ⛔⛔ **THIS TABLE WAS WRONG TWICE AND IS CORRECTED FROM THE M1 MEASUREMENT (§1.-171).** The
> published *"85 of 382 tagged equations ⇒ a hard bound of ≤22 % coverage"* failed on both numbers:
> the parser **silently dropped 18 twin equations** whose tag carries a `rename=` clause (the twin
> has **103**, not 85), and **5 production equations live only in non-`REGIME=0` preprocessor
> branches** (**377**, not 382). And 103/377 = 27 % was only ever an **UPPER BOUND** that assumed
> every twin equation is a faithful port of a distinct production equation. **The adjudicated
> mapping says 26 of them are.**

| | production | twin | |
|---|---|---|---|
| **tagged equations (REGIME=0 build)** | **377** | **103** | |
| **⭑ COVERAGE — `relation = PORT`** | | **26** | **6.9 %** |
| counterpart present, fidelity NOT achieved | | SUBST **15** + PARTIAL **12** | ⛔ **not coverage** |
| no counterpart adjudicated | | | **324 UNADJUDICATED** |
| endogenous | 430 | 152 | |
| parameters | 735 | 300 | |

⭑ **6.9 % is the honest starting point**, and the gap between it and the 27 % upper bound is the
whole content of the `relation` column: an equation being *present* and production being
*reproduced* are different claims, and conflating them is how this project came to describe a
one-quarter model as a port.

**Twin parameter provenance (Check V, 300 live):**

| class | n | meaning for fidelity |
|---|---|---|
| **MINTED** | **137** | the twin's **own diagonal AR(1) belief companions**. Production's is an **estimated 23–24-state gap-space VAR**, and §1.-97 measured **every cross-state h in the twin is exactly zero.** ⛔ **46 % of the twin's parameters are a structurally different object.** |
| PORTED | 74 | carry production's values |
| IMPOSED | 30 | theory targets, production's loadings |
| DERIVED | 25 | arithmetic on ported values |
| ESTIMATED | 20 | **native per-block fits — different from production BY DESIGN** |
| UNTAGGED | 14 | provenance debt |

**Where the missing equations are** (first-cut section profile; the *shape* is reliable, the counts
are an upper bound because the name match is crude — Phase 1 replaces it):

```
  non-farm measures / reporting        58     labour / wages / unemployment      39
  supply / CES / potential             51     TRADE: exports/imports/IAD         38
  household income & wealth            23     FX / deflator / commodity chain    22
  non-mining-market PAC clones         18     financial / FX / term structure    17
  fiscal / govt / taxes                17     nominal P*Q overlay                15
  INSULATED BELIEF VAR                 12     DWELLINGS quasi-industry           12
  ECB-MC App E/F gap closure            9     AGRICULTURE quasi-industry          7
  NON-MARKET public VA                  3
```

### 1.1 ⭑⭑⭑ WHAT IS ALREADY PROVEN AND MUST NOT BE REBUILT

This is not a restart. The genuinely hard container work is **done and verified**, and the hardest
phase below is **de-risked by an existing measurement**:

- **the dd form and the PF solver** — the twin solves under perfect foresight **without a steady
  state** (§1.-80), with the residual convention, horizon, stopping-rule and per-equation
  convergence questions all settled (§1.-105/-110/-111/-115/-117/-118);
- **Design II**, the composite-target encoding, bit-identical in both encodings (§1.-71);
- **the block → cherrypick → `aggregate()` pipeline**, per-block `.mod` + `.m`;
- ⭑⭑⭑ **THE MINTING MACHINERY IS PROVEN AGAINST PRODUCTION'S OWN LITERALS.** `pilot_gate` **WALL 5**:
  fed production's companion, the twin's dd mint reproduces production's frozen `h_pac_c_*` vector
  **24 of 24, worst |diff| 4.716e-17**. **WALL 5b**: five more companions —
  `business_inv_nm` 23/23, `housing_inv` 21/21, `employment_nm` 22/22 — all at ~5e-17.
  ⭑ **So Phase 3 (the 137 MINTED parameters) is a WIRING change, not a research problem: the machine
  already returns production's numbers when fed production's inputs. It is being fed the twin's.**
- the certified shock battery, `shock_legs`/`shock_defs`/`shock_base_of`, and the guard set
  V/T/X/L/R/S/Z with their controls;
- **P56–P67's ported speeds** — every one of them is a full-fidelity payment already made.

---

## §2 THE NEW ACCEPTANCE CRITERION — and this is the reframe that matters most

⭑⭑⭑ **IF THE PORT IS EXACT, THE IRFs MUST AGREE TO NUMERICAL TOLERANCE, NOT TO A BAND.**
Production REGIME=0's expectations are **frozen `h_pac_*` literals** — a deterministic linear
function of lagged states. There is no stochastic content to average over. **A perfect-foresight
solve of the same equations, with the same coefficients, must return the same paths up to solver
error.** ⛔ **The existence of a 7 % band is itself evidence that the port is incomplete.** The band
was calibrated to a model that is 22 % of production; it measured the *substitution*, not the *port*.

**So the target changes:**

| | OLD (retired) | NEW |
|---|---|---|
| unit of work | a certified leg | **a production EQUATION** |
| work-list source | the IRF residual | **production's equation list** |
| success | leg inside a 7 % band, or *licensed* | **equation present, coefficients identical, IRF inside the SOLVER FLOOR** |
| ledger's role | licences differences | **records IMPOSSIBILITIES only (§0)** |
| headline metric | `TOTALGAP` | **`COVERAGE` = ported / (382 − regime-gated)**, with `TOTALGAP` kept as a regression check |

### 2.1 ✅ THE SOLVER FLOOR — **MEASURED 2026-08-25 (register §1.-172); the clause did NOT trigger**

> ⭑ **RESULT: median floor 0.00768, 90th pct 0.03463, MAX 0.05800, against the band ln(1.07) =
> 0.06766. 0 of 54 legs exceed it.** The falsification clause is **NOT** triggered: the solution
> concept alone does not stop an exact port landing inside the band, so **the residual IRF gap is
> the MODEL, not the solver.** Phase 2 proceeds. Full memo: `FINDINGS_SOLVER_FLOOR.md`.
>
> ⛔ **THIS DOCUMENT'S ORIGINAL §2.1 INSTRUMENT WAS IMPOSSIBLE AND IS WITHDRAWN.** It asked to
> *"construct the smallest closed sub-system that PRODUCTION also solves standalone"* — but
> production is **READ-ONLY and never re-run**, so there is no production-side run to compare
> against. The design asked for something the project's own rules forbid.
> ⭑ **The measurement needed no production run:** every certified path is a FIRST-ORDER decision-rule
> IRF (`dr.ghu*u`, then `dr.ghx*Y(-1)`, `standard_shocks_run.m:55-56`) — **linear, exactly
> scale-invariant by construction** — while the twin's battery differences two **nonlinear**
> `simul_backward_model` runs launched from history. So running the twin at a ladder of shock sizes
> and comparing the certified size against the small-size (linear) limit measures the gap directly:
> **production IS that linear limit.**
>
> ⚠⚠ **AND THE HEADROOM IS THIN EXACTLY WHERE THE WORK IS.** The floor is **3–6× larger on the
> PERMANENT shocks**: `eps_pibar_au` reaches **0.0580 (86 % of the band)** and `eps_tot_perm`
> **0.0495 (73 %)** — and those two shocks carry **8 of the 25 DEFECTs**. On them an exact port must
> land within ≈ **1.7 %**, not 7 %.
> ⭑⭑⭑ **SO THE ACCEPTANCE TEST APPLIES THE FLOOR *PER LEG*, NEVER AS ONE NUMBER.** A single median
> would license a leg whose own floor is 0.058; a single max would excuse 52 legs that deserve 0.008.
> Both err in the direction that hides a gap.
>
> ⚠ STATED LIMITS, carried from the memo: this is a **LOWER BOUND**. It does **not** measure the
> linearisation-point difference (steady state vs 2026Q1 launch) or PF-vs-backward, and it covers
> six of the ten certified shocks.

## §3 PHASE 0 — RESET THE CHARTER  ✅ **EXECUTED 2026-08-25 (register §1.-170)**

> ⭑ **RULED BY THE PRINCIPAL:** *"just make it so that we are trying to port the entire production
> model in full."* All four steps below are **DONE**. Measured result, disclosed not softened:
> **DEFECT 24 → 25, UNPORTED 75 → 74, TOTALGAP unchanged at 99**, `ATTRIBUTED-LEDGER` **0**, and the
> ledger now carries **ZERO RATIFIED rows** — so DONE has no residue escape hatch. Twin `.mod`
> unchanged; battery re-run so the numbers are measured.
>
> ⚠ **Withdrawing `PD-1` moved no number, and the reason matters:** its cap **0.06** sat **below**
> the tier-3 threshold `ln(1.07) = 0.06766`, so it could never license a leg — **0 legs cited it,
> ever.** The charter that "permitted" the industry disaggregation to be absent was doing nothing to
> the score; **its entire effect was on DONE.**
>
> ⚠⚠ **AN ERROR CAUGHT BY MEASURING, RECORDED:** the first restatement pass widened `UP-fiscal`'s
> legs from `govt_consumption_pct,gdp_pct` to `*` inside an edit meant to narrow. It surfaced only
> because the re-run moved `fiscal` 10→**12** and `employment` 15→**13** — the wrong direction for a
> narrowing. Reverted. ⭑ **Re-run and read the DIRECTION of every count: a widening edit looks
> identical to a narrowing one until a number moves.**


**P0.1 ✅ Withdraw the five "never ports" recommendations** of `COVERAGE_PORT_PLAN.md` §4 and the ledger
rows built on them: **`PD-1`** (five-way industry disaggregation), **`PD-4`** (resource-fiscal
satellite), **`PD-5`** (forecast/optimal-control modes), the **housing-credit/leverage satellite**
row, and the **insulated belief-VAR architecture** row. Mark each `WITHDRAWN`, with the reason —
`WITHDRAWN` already exists as a status and licenses nothing (RULING R4-3 set the precedent).
⚠ **`PD-5` is the one plausible survivor**: operational modes are tooling, not model content. It
should survive **only** if it can be restated as REGIME-GATED, i.e. production's REGIME=0 build does
not carry them either.

**P0.2 ✅ Restate the ledger's admissible grounds** in its header, per §0's doctrine. Every surviving
row must name **a series that does not exist** or **a preprocessor branch production does not
compile**. Anything else becomes a to-do in the coverage inventory.

**P0.3 ✅ Re-pin the ratchets, and disclose that the score gets worse.** With the licences gone,
most of the 75 `ATTRIBUTED-UNPORTED` legs and much of the `INSIDE` 12 will re-adjudicate as DEFECT.
⭑ **§1.-167(1) already ruled that a tightening correctly shows as a worse score.**
⚠ **MEASURED, and smaller than this paragraph predicted:** only **one** leg lost its excuse
(`eps_wdr`/govt_consumption_pct, tiers `13`, now pinned OPEN) — because `ATTRIBUTED-LEDGER` was
already 0 and `PD-1` was inert. **The prediction that TOTALGAP would approach the full leg count was
WRONG and is withdrawn**: the licences that mattered were the `UP-*` PORT rows, which were already
inside TOTALGAP all along.

**P0.4 ✅ Take the `UP-fiscal` restatement** already found and evidenced (`WORKFLOW_dd_twin_IRF_ALIGNMENT.md`
W1.1): both its stated grounds are paid by P66. It folds into P0.2.

---

## §4 PHASE 1 — THE COVERAGE INVENTORY  ✅ **DONE 2026-08-25 (register §1.-171/-172)**

> Delivered: `dd_twin/aux/make_coverage_inventory.py` → `coverage_inventory.csv` (377 rows),
> `coverage_map_pin.txt` (53 adjudicated mappings), **`check_coverage.py` = CHECK C** + its ratchet,
> and the solver floor (§2.1). **COVERAGE = 26/377 = 6.9 %** with SUBST 15, PARTIAL 12, UNADJUDICATED
> 324. ⚠ **324 mappings remain unadjudicated** — adjudicating them is ongoing work that rides the
> block ports, not a separate phase: each port's rule adds its own pin lines.

**This is the artefact that does not exist and whose absence caused everything above.** Today's
ledger is a **licence list**. What is needed is a **coverage list**.

**P1.1 Generate `dd_twin/aux/coverage_inventory.csv`** — one row per production equation, **generated,
never hand-maintained** (a hand-maintained inventory is this repo's documented dominant failure mode):

| column | source | notes |
|---|---|---|
| `eq_name` | the `[name='…']` tag in `au_pac.mod` | 382 rows |
| `file_line` | the `.mod` line | the citation every later claim must carry |
| `lhs_var` | parsed | |
| `reads` | parsed RHS variable list | **this builds the dependency graph in P1.3** |
| `params` | parsed RHS parameter list | joined to Check V's provenance |
| `liveness` | **`LIVE` / `REPORTING-ONLY` / `REGIME-GATED`** | ⭑ **mechanical** — reuse `dynare/aux/check_structural_claims.py`'s transitive dynamic-closure algorithm, which already computes exactly this and is pre-commit-proven |
| `twin_eq` | the twin counterpart, or `ABSENT` | **hand-adjudicated once, then pinned** — a name match is a hypothesis, not a mapping |
| `blocker` | `NONE` / `DATA:<series>` / `UPSTREAM:<eq>` / `REGIME` | `NONE` = **portable today** |
| `coef_status` | `IDENTICAL` / `DIVERGENT` / `N/A` | from Check V + the block reports' `PORT LANDED … 1e-12` lines |

**P1.2 Classify liveness mechanically before anything is hand-touched.** ~58 of the missing equations
sit in *non-farm measures / reporting*. ⚠ **Do NOT assume they are reporting-only** — production's own
comments have been wrong about that twice (`ln_K_g`, and the 2026-07-28 case), which is why Check E
exists. **Let the algorithm decide, and let the count fall where it falls.** A `REPORTING-ONLY`
equation still ports eventually; it just sorts last.

**P1.3 Build the dependency graph and level it.** An equation is **portable now** iff every variable
in its `reads` set already exists in the twin.
⛔⛔ **AND THE "PORT ORDER IS A TOPOLOGICAL SORT" CLAIM IN THIS DOCUMENT'S FIRST DRAFT IS WRONG, AND
IS WITHDRAWN.** Measured at M1: levelling resolves only **48** equations into waves 1–3; the other
**303 fall in ONE simultaneous block.** ⭑ **A macro model is not a DAG** — it is a strongly-connected
system, and no ordering of individual equations exists. The levelling is still worth having because
its **wave 1 is a concrete 33-equation work-list that needs no new upstream object**, but the unit of
sequencing for the remaining 303 is the **BLOCK**, ordered by which block feeds which — which is what
§6's recommended order already does, and it is a judgement informed by the graph rather than derived
from it. Recorded rather than quietly amended.

**P1.4 Ship `check_coverage.py` (Check C) as a RATCHET.** Regenerates the inventory, fails when
coverage falls, when an `ABSENT` row's blocker changes without adjudication, or when a `DATA:` blocker
names a series that now exists. ⭑ **Give it a negative control that visibly fails** (§1.-56).

**P1.5 Run `solver_floor_probe.m` (§2.1).** The floor sets every later tolerance.

**Phase 1 exit:** the inventory exists, is generated, is guarded, every one of the 382 rows has an
adjudicated `blocker`, and the solver floor is a measured number.

---

## §5 PHASE 2 — THE BELIEF LAYER  *(137 of 300 parameters; do it EARLY, not last)*

⭑ **Why early:** every re-mint changes every IRF at once. Doing it after the block ports would
invalidate every acceptance test taken before it. **Do it while there is least to invalidate.**

**P2.1 Port production's belief VAR itself** — the 17 `b_*` state copies and its estimated
coefficients (`au_pac.mod:2072` onward, "INSULATED BELIEF VAR, ALL regimes since 2026-08-14").
⚠ Its states are **gap-space objects the twin does not construct** (`yh_ratio_hat`, `u_gap`, `i_gap`,
`yhat_nmk_gap`, `yhat_dw_gap`, `q_m_gap`). **Several are exactly the industry gaps `PD-1` was
withdrawn to restore**, so P2.1 and Phase 3's industry blocks are coupled — **inventory
constructibility first** (the `CONSTRUCTIBILITY_INVENTORY.md` pattern, rule P47).

**P2.2 Re-mint every companion from production's VAR** through the existing Design II machinery.
⭑ **The acceptance test already exists and is bit-level:** `pilot_gate` WALL 5/5b. Today it passes by
being *fed* production's companions; after P2.2 it must pass **on the twin's own shipped
companions**. That is the cleanest possible criterion — **`worst |diff| < 1e-12` against production's
frozen literals, on all six, with no hand-feeding.**

**P2.3 Retire the diagonal AR(1) companions** and the `_design2` scaffolding they required.

**Phase 2 exit:** `MINTED` parameters carry production's h-vectors bit-for-bit; WALL 5/5b pass
unaided; the `UP-belief` row is deleted, not restated.

---

## §6 PHASE 3 — THE BLOCK PORTS  *(the bulk: ~300 equations, BY BLOCK)*

> ⚠ **NOT "in topological order" — that claim was refuted at M1 and withdrawn (§1.-171(6)).**
> Levelling resolves 48 equations; **303 fall in ONE simultaneous block. A macro model is not a DAG.**
> The graph still earns its keep: **wave 1 is a 33-equation work-list needing no new upstream object**
> (`coverage_inventory.csv`, column `wave`). Beyond it the unit is the BLOCK, ordered by which block
> feeds which — a judgement *informed by* the graph, not derived from it.

Work the P1.3 order. For **each block**:

**P3.a Pre-register** `DECISION_RULE_B<name>.md` — the equations being added by `file:line`, the
parameters and their production values, the exogenous/series required, predictions, a falsification
clause, kill clauses K1/K2/K4/K6.
**P3.b Port equations verbatim**, transformed only by the `ll → dd` rewrite. ⛔ **No re-specification,
no simplification, no substitution.** If an object cannot be written, that is a `DATA:` blocker and
the block **stops** — it does not get a proxy. *(This rule is the entire lesson of §0.)*
**P3.c Port coefficients at production's compiled values.** ⛔ **Do NOT re-estimate.** §1.-136:
re-estimation is the **second** phase, against a known-good baseline. Every ported value asserted
equal to production's **to 1e-12** in the block report, as P56–P67 already do.
**P3.d Cherrypick and verify survival** — Check S. A block-defined equation resolved
exogenous-from-dbase is dead while every wall stays green.
**P3.e Re-mint** any companion the block touches; WALL 5/5b must still pass.
**P3.f Acceptance, per block:** the PF battery green; **coverage rises by exactly the equations the
rule named**; the legs the block owns move **inside the solver floor**, not inside a 7 % band.
**P3.g Guards** V/T/X/L/R/S/**C**/Z on one tree; record; **leave the tree dirty**.

**Recommended block order** (topological, with the reasons):
1. **supply / CES / potential** (51) — the deepest upstream dependency; almost everything reads `y_star`
2. **the industry quasi-industries**: non-market public VA (3), agriculture (7), dwellings (12) —
   these *are* `PD-1`, and they unblock `yhat_nm`, the object `UP-yhat_nm` substitutes and five
   companions read at 9–26 % weight
3. **labour / wages / unemployment** (39) — the largest DEFECT and UNPORTED block (15 legs)
4. **nominal P*Q overlay** (15) + **FX / deflator / commodity chain** (22) — brings the VA deflator,
   which unblocks `UP-pQ`'s `theta_rer` **and** §1.-169's `pQ_level_nm_cyc` half of the trade object
5. **TRADE** (38) — including `s_bar`, whose port §1.-169 measured and refused *only because its
   counterpart channels were missing*. **Under this workflow those counterparts are being built, so
   the P72 refusal is superseded by construction.**
6. **financial / FX / term structure** (17) — fixes the RER that §1.-169(6) attributes two export
   DEFECTs to
7. **fiscal / govt / taxes** (17), **household income & wealth** (23), **PAC clones** (18)
8. **ECB-MC App E/F gap closure** (9), **reporting** (58) last

---

## §7 PHASE 4 — THE DATA-BLOCKED RESIDUE

Every `DATA:` blocker becomes a scoping task in its own right, on the P69 pattern (`builders read
raw files; estimators read through get_series`; ABS for Australian series, FRED only for foreign):

| known blocker | needed for | note |
|---|---|---|
| **non-mining VA deflator** | `pQ_level_nm`, `theta_rer`, §1.-169's trade object | the twin's `AU_PQ` is `au_cpi` — the mismatch is disclosed at `build_dbase.m:57` |
| **dwelling-investment deflator** | P69's `a_ih_ph`/`a_ih_pnew` | ABS 5206.0 carries it (§1.-167(5)) |
| farm output / capacity series | the agriculture quasi-industry | |
| China IP gap (`cn_gap`) | `dln_pcom`'s estimated leg | |
| foreign block (`pibar_us`, `ibar_us`, `ustp_gap`, `pi_us`) | `UP-financial-null`, the UIP differential | |

⛔ **A `DATA:` blocker is the ONLY thing that may become a RATIFIED ledger row, and only after the
series has been looked for and not found.** Write the search down.

---

## §8 PHASE 5 — THE EQUIVALENCE PROOF, AND THEN RE-ESTIMATION

**P5.1** Run the full battery. Under complete coverage every live leg must sit **inside the solver
floor**. Any leg that does not is a **defect in the port**, and the inventory says which equation.
**P5.2** Re-freeze the parity record and re-hash it (Check W); resolve or re-rule `tot_parking`'s T7
and `rb3a`'s banner.
**P5.3** ⭑ **ONLY NOW does §1.-136's second phase open: re-estimate block by block against the
known-good baseline** — which is the whole reason the principal ordered full fidelity first.

---

## §9 RISKS, EACH WITH ITS DETECTOR

| risk | detector | response |
|---|---|---|
| **the solver floor is large** — PF vs BK, not the missing equations, is binding | §2.1's probe, **run first** | re-scope the whole workflow before Phase 2 |
| **BK/PF instability as the model grows 4×** | the gate battery each block | incremental blocks; never two at once (§1.-78) |
| **a re-mint invalidates earlier acceptance tests** | WALL 5/5b + the battery | **Phase 2 goes early, for exactly this reason** |
| **a DATA blocker is discovered mid-block** | P3.b's stop rule | stop the block, scope the series; **do not proxy** |
| **coverage rises while fidelity does not** (equations present, coefficients native) | `coef_status` column + Check V | `COVERAGE` counts an equation only when `coef_status = IDENTICAL` |
| **scope drifts again** | §0's doctrine + Check C | a licence with no named missing series **fails the guard**, not a review |
| **an equation is ported wrongly but plausibly** | ⚠ **no guard catches this** — Check R checks existence, Check S checks survival | the block report's `1e-12` coefficient assertion, and P3.f's per-block IRF test |

---

## §10 WHAT IS RETIRED, AND WHAT SURVIVES

**Retired:** `WORKFLOW_dd_twin_IRF_ALIGNMENT.md`; the DEFECT/attribution ladder as the *driver of
work*; the 7 % certificate band as the *target*; every cost/benefit ledger row; `NEXT_SESSION_dd_twin_
TOT_BUNDLE.md` and the P72/P71/P70/P69 scoping refusals **as blockers** — several were refused *only*
because their counterpart channels were absent, and this workflow builds those counterparts.
⭑ **Their measurements all stand and are reusable; it is their verdicts that are superseded.**

**Survives, and is load-bearing:** the dd/PF container and every convention ruling behind it; Design
II; the minting machinery and WALL 5/5b; the block/cherrypick/`aggregate()` pipeline; the certified
shock battery and its normalisation; the guard set; P56–P67's ported speeds; and **every measurement
in `research/` — which is now the SPECIFICATION rather than the archive.** Nothing there is
discarded: `dynare/au_pac.mod` is read-only, byte-identical to the certified anchor, and is the
source of truth this workflow ports FROM.

---

## §11 MILESTONES

| # | milestone | test |
|---|---|---|
| **M0** ✅ | charter reset — **DONE 2026-08-25, §1.-170** | 3 rows `WITHDRAWN` (the other two were `UP-*` PORT rows, already owed); ledger header restated; `UP-fiscal` tier-1 struck; DEFECT 24→25 disclosed |
| **M1** ✅ | inventory + solver floor — **DONE 2026-08-25, §1.-171/-172** | inventory generated (377 rows), Check C ratcheting, **coverage 26/377 = 6.9 %**, floor measured per leg (median 0.0077, max 0.0580) |
| **M2** | belief layer | WALL 5/5b pass **unaided** at `< 1e-12`; `MINTED` = production's h-vectors |
| **M3** | supply + industries | `PD-1`'s content live; `yhat_nm` constructed; `UP-yhat_nm` deleted |
| **M4** | labour + nominal + FX | the VA deflator live; `UP-pQ`/`UP-employment` deleted |
| **M5** | trade + financial + fiscal + household | coverage ≥ 90 % of LIVE equations |
| **M6** | full coverage | every equation ported or `DATA:`-blocked with a written search |
| **M7** | equivalence | every live leg inside the **solver floor**; parity record re-frozen |
| **M8** | re-estimation opens | §1.-136's second phase |

**Definition of done:** `COVERAGE = 100 %` of production's LIVE, non-`DATA`-blocked equations, with
`coef_status = IDENTICAL` on every one; all IRF legs inside the measured solver floor; the ledger
containing **only** rows that name a missing series or a regime gate; all guards including Check C
consistent on one tree.

## §12 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do not re-estimate during the port**
(§1.-136). **Do not substitute an object for a missing one** — that is what produced the model this
workflow is repairing. Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Record a kill as
fully as a landing. Report what got worse as prominently as what improved.** **Never commit, push,
branch or stash unless the user asks.**
