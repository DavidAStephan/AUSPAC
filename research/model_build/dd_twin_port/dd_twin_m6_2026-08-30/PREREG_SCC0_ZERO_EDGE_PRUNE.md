# PRE-REGISTRATION — SCC0 IS NOT FIFTEEN EQUATIONS. PRUNE THE ZERO-VALUED EDGES.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 | ⚠ stamp ADDED at commit time, not at authoring: the document predates it by one session and dynare/ is READ-ONLY, so the production sha1 is unchanged and the stamp is correct -- but it was NOT verified against the twin state of its own writing -->
<!-- written: 2026-08-30, M6 STAGE 8, successor session to the DEEP PUSH -->
<!-- baseline: COVERAGE 111/377 = 29.4 % | UNADJUDICATED 150 | PORTABLE NOW 7 | tree CLEAN at d3b2bcfd -->

## §1 WHAT THE DRIVER ASKED, AND WHAT THE VALUES TEST FOUND

`research/sessions_archive/NEW_SESSION_PROMPT.md` §3 says `SCC0` is *"THE ONE SIMULTANEOUS BLOCK"* of fifteen
equations, that *"these fifteen port TOGETHER or not at all — that is what an SCC means"*, and it
orders the values test on all fifteen **before planning anything** (§3.1, on the §2(1) ground that
the `blocker` column is TEXT).

I ran the values test. It refutes the premise of the section that ordered it.

⭐⭐⭐ **`SCC0(15)` IS NOT A SIMULTANEOUS BLOCK OF FIFTEEN. IT IS A BLOCK OF FIVE AND TEN
SINGLETONS.** Two edges in the condensation are multiplied by **exactly zero**:

| edge | coefficient | value (`model_facts.py`, compiled) |
|---|---|---|
| `pi_w` ← `pi_c` | `gamma_w` | **0** |
| `pi_ib` ← `piQ` | `alpha_pib` | **0** |

`gamma_w = 0` is what put the whole wage/CPI chain inside the cycle; `alpha_pib = 0` is what put the
VA-price aggregation chain inside it. With both removed, `∂pi_w/∂pi_c = 0` exactly (measured by
differentiation, not by reading the text), and the condensation collapses to

    SIMULTANEOUS (5): pQ_level_nm  rp_k  cg_k  uc_k  dln_uc_k        <- the capital user-cost loop
    singletons (10):  pi_w  pi_w_nmk  dln_ulc  pi_g  p_Qg_level
                      pi_ib  def_p_IB_level  piQ  pi_m_ne  pi_c

⇒ **the driver's §3.1 name for the block — "the nominal price/cost core" — is wrong.** The genuine
simultaneity is narrower and different in kind: it is `pQ_level_nm → rp_k → cg_k → uc_k → dln_uc_k
→ pQ_level_nm`, the Jorgenson user cost feeding back into the VA price that defines it.

**This is `§6.1`'s dominant error class one level up.** §6.1 catalogues seven cases where the
`blocker` column read TEXT and a coefficient VALUE refuted it. `wave` and `scc` are built from the
same text, and nobody had asked the same question of them.

⚠ **The §3.1 hypothesis I was told to test is also refuted, in the other direction.** §3.1 says
`pi_c`, `pi_g`, `pi_ib` *"may already be live in the twin under other names — check with
`audit_port_claims.py`'s method against all 662 twin parameter values"*. Measured: **every non-zero
coefficient of all three is UNMATCHED** across the twin's 662 compiled parameters
(`rho_pc` 0.6609, `omega_pc` 0.2162, `w_c_nm_core` 0.8484, `w_c_nmk_core` 0.1516, `alpha_pg` 0.54,
`rho_pib` 0.4659, `beta_pib_m` 0.0927, `b_ECM_pib` 0.07). They are **genuinely absent**, not renamed.
`[stated]`

## §2 THE EDIT — mechanise the ZERO direction of §6.1 in `make_coverage_inventory.py`

The generator's `reads` / `reads_contemp` sets come from `contemp_reads()` and a regex over the RHS.
Add a differentiation pass against `dynare/aux/model_object.json`: substitute the compiled parameter
values, evaluate the RHS at two points differing in ONE variable, and **drop the edge iff the value
does not move**. The equations are linear in the variables, so the finite difference is exact.

Three parser gaps must close first, or the pass silently under-prunes:
1. Dynare's **`diff(x)`** operator — 4 equations died with `'float' object is not callable`.
2. **`@#define NAME = "value"`** macros — `pi_w`'s `@{WAGE_PV}`. `preprocess()` marks every `@#`
   line False, so the defines have to be collected under the *same* condition stack separately.
3. Lead/lag `x(-1)` must become a **distinct symbol**, or a lag edge masks a dead contemporaneous one.

⛔⛔ **THE SCOPE OF THE CLAIM, STATED BEFORE THE RESULT.** §6.1 says the error class runs in **both
directions**. Only ONE of them is mechanisable here:
- ✅ **ZERO direction** — *production's coefficient is 0, so the edge does not exist*. Mechanised.
- ⛔ **NON-ZERO direction** — *production's coefficient is live, so a twin that omits the leg is
  `PARTIAL`*. **NOT mechanisable from production alone**: it is a claim about the TWIN's equation.
  `dln_c` (`chi_csup*s_crent`) and `pi_w` (`kappa_spill*share_n_m`) stay hand-adjudicated.

This limit goes in the tool's docstring, in the form Check J and Check N state theirs.

⛔ **`blocker` IS IN SCOPE, and that is a deliberate departure from §2(2).** §2(2) rules that a LAG
must not relax `blocker`, because `AU_X(-1)` still needs `AU_X` declared. A **zero coefficient is
not a lag**: the term is not in the equation at all, so no name is needed, at any lag. Both columns
get the pruned set. `wave`/`scc` additionally drop lag edges, exactly as now.

⚠ **FAIL-SAFE, NOT FAIL-QUIET.** An equation that cannot be differentiated **keeps every text edge**
and is COUNTED in the output. A pruner that silently drops rows is worse than one that fails
(the parser lesson at `TAG_RE`, register §1.-170(8)).

## §3 CONTROLS — **all four run BEFORE this document was written** (rule 20)

| | control | result |
|---|---|---|
| **NC-E** | POSITIVE. The instrument must reproduce all **seven** hand-adjudicated §6.1 cases | ✅ **7/7**: `i_lh←i_10y`; `ph_eq` all 5 legs; `b_N←i_N`, `yf_N←i_N`; `wealth_gap←nfa_gdp(-1)`; `dln_ib_star_bar←yhat_au`; `dln_ih_star_bar←i_lh,ph_gap(-1)`; `dln_Q_nmk_dem←yhat_nmk_dem(-1)` — **including that the last one's edge is a LAG**, as §6.1 records |
| **NC-F** | NEGATIVE, STRUCTURAL. A known NON-ZERO coefficient's edge must NEVER be pruned | ✅ `pQ_level_nm←dln_uc_k` (`gamma_uck_nm`=0.1878) and `uc_k←rp_k` (`chi_rpk`=1) both survive |
| **NC-G** | BOTH DIRECTIONS (Phase A's P5 idiom). Restore the zero ⇒ the edge must COME BACK | ✅ `gamma_w:=0.3` ⇒ `pi_w←pi_c` returns; `alpha_pib:=0.2` ⇒ `pi_ib←piQ` returns |
| **NC-H** | FAIL-SAFE. An undifferentiable body must ERROR, not return "no dead edges" | ✅ after a **repair**: my first NC-H body (`1 +++ pi_c`) is **valid Python** and evaluated. Rule 20 caught it. Replaced with an unbalanced paren, an unknown macro and a headless equation; all three error |

⭐ **NC-E is the load-bearing one.** The driver's §6.1 table is seven cases a human adjudicated over
several sessions. The instrument re-derives all seven from the compiled values with no hand input.

⚠ **ONE REFINEMENT TO §6.1, recorded rather than glossed.** §6.1 case 3 reads *"`b_N`/`w_N`/`yf_N`
read `i_N`"*. Measured: **`w_N` does not read `i_N` at all** — `au_pac.mod:3278` is
`w_N = rho_wealth_smooth*w_N(-1) + (1-rho_wealth_smooth)*w_N_ss + b_N`, so it reaches `i_N` only
THROUGH `b_N`. The instrument is right and the prose was loose. The ruling is unaffected. `[stated]`

## §4 PREDICTIONS

⭐ **SAYING WHICH PARTS ARE NOT PREDICTIONS** (§10). P1 and P2 were **measured in a probe before this
document**, so inside the tool they are REPLICATIONS, not discoveries. They are written down so that
a disagreement between the probe and the tool is visible as a defect in the tool. P3–P7 are genuine.

- **P1** (replication) The pruned condensation of `SCC0(15)` is **exactly one block of 5**
  (`pQ_level_nm cg_k dln_uc_k rp_k uc_k`) plus **10 singletons**.
- **P2** (replication) Over all 377 equations: **108 dead edges in 46 equations**, of which
  **38 contemporaneous in 29 equations**. All 377 differentiate; **0** fail-safe rows.
- **P3** `COVERAGE` is **UNCHANGED at 111/377**. This edit touches no pin and no equation, only the
  scoping columns. ⛔ **KILL CLAUSE: if COVERAGE moves at all, the edit is wrong — revert.**
- **P4** `UNADJUDICATED` is **UNCHANGED at 150**, for the same reason. ⛔ Same kill clause.
- **P5** `PORTABLE NOW` **RISES from 7**. I do **not** predict the value.
- **P6** The number of distinct `SCC` blocks reported **rises from 1**, and the largest is **5**.
- **P7** Check C still **PASSES**, after regenerating the CSV (S1 compares committed vs regenerated).

**NOT PREDICTED, deliberately:** which rows become `PORTABLE NOW`; whether any of them is worth
porting; the wave numbers; and anything about IRFs — **this phase runs no MATLAB and moves no ratchet.**

## §5 KILL CLAUSES
1. `COVERAGE ≠ 111` or `UNADJUDICATED ≠ 150` ⇒ **revert**, the prune has reached the pin.
2. NC-F pruned ⇒ **revert**, the instrument prunes live edges.
3. NC-G's edge does not return ⇒ **revert**, the prune is not value-driven.
4. Any equation silently dropped from the CSV (row count ≠ 377) ⇒ **revert**.
5. The probe and the tool disagree on P1/P2 ⇒ **stop and find out why** before adjudicating anything.

## §6 WHAT THIS PHASE DOES **NOT** DO
⛔ No equation is ported. ⛔ No pin verdict is changed. ⛔ No ratchet re-pinned (G7).
⛔ `dynare/` is READ-ONLY and is only READ here. ⛔ No MATLAB, no battery, no `.mod`/`.m` edit.
⛔ **The VA-deflator impossibility is NOT resolved and no substitute is built** (§8). It is
adjudicated and its true SCOPE reported in the findings — which is the point of the pruning.

---

# ⭐⭐⭐ AMENDMENT — PHASE 2. A **FOURTH** DEFECT IN THE SAME COLUMN, AND IT IS THE BIGGEST.

<!-- written AFTER Phase 1 landed and BEFORE any Phase 2 edit, per §10 -->

## §7 WHAT PHASE 1 EXPOSED

Phase 1 landed: `SCC0(15) → SCC0(5)` + 10 singletons, COVERAGE and UNADJUDICATED unchanged, all
guards at baseline. But `PORTABLE NOW` **did not move** (P5 killed, §9), and chasing that turned up
a defect none of the three Phase-A fixes touched.

⭐⭐⭐ **THE `blocker` COLUMN CALLS `pibar_au` MISSING. `pibar_au` IS PINNED `PORT` TO `AU_PIBAR`
AND HAS BEEN LIVE IN THE TWIN SINCE `policy.mod:142`.** The existence test is `norm(name) in tnorm`,
and

    norm('pibar_au') = 'pibar_au'        norm('AU_PIBAR') = 'pibar'        -> NO MATCH

`norm()` strips the twin's `AU_` **prefix** but not production's `_au` **suffix**. `[stated]`

**MEASURED, over the whole inventory:** **92 blocker entries across 66 equations** name an upstream
that `coverage_map_pin.txt` itself asserts is present in the twin. That is larger than all three
Phase-A defects combined (nine lag-only rows, six shock-only rows).

## §8 ⛔⛔ THE SPLIT THAT MUST NOT BE COLLAPSED

**It is NOT 92 false blockers.** The pin's `relation` says what kind of counterpart exists, and the
two kinds get **different verdicts**:

| upstream `relation` | entries | equations | verdict |
|---|---|---|---|
| **PORT** (+DDFORM) | **41** | 38 | ⇒ the name is there AND faithful ⇒ **remove from `blocker`** |
| **SUBST** | 42 | 31 | ⇒ the name is there, **the object is not production's** ⇒ NOT portable, but not "absent" either |
| **PARTIAL** | 9 | 9 | ⇒ the name is there, **the equation is incomplete** ⇒ same |

⭐ **SUBST/PARTIAL upstreams get a DISTINCT PREFIX, `UPSTREAM-SUBST:`, exactly as Phase A gave
lag-only blockers `UPSTREAM-LAG:`.** This is the file's own established idiom and it exists for
precisely this reason: §2(2)'s decisive evidence was that collapsing `dln_Q_nmk_dem`'s blocker to
`NONE` *"would have replaced a true warning with a false all-clear"*. **Same trap, same answer.**

⚠ The 42 `SUBST` entries are dominated by `pQ_level_nm`/`pQ_level_nm_cyc` (21 of them) — **the
VA-deflator impossibility**. Making them visible under their own prefix is the point: it turns an
undifferentiated "blocked" into *"blocked BY THE ONE THING THE TWIN'S PANEL CANNOT SUPPLY"*.

## §9 CONTROLS — run before this amendment was written (rule 20)
| | control | result |
|---|---|---|
| **NC-J** | POSITIVE. Every pinned `twin_eq` the new test trusts must EXIST in `consumption_joint.mod` | ✅ yes, all of them (independently, this is Check C's S2) |
| **NC-K** | NEGATIVE, STRUCTURAL. **107** blocker names whose upstream is `UNADJUDICATED` must SURVIVE unchanged — the fix may only ever resolve an ADJUDICATED upstream | pre-measured at 107; asserted after |
| **NC-L** | BOTH DIRECTIONS. `present` is keyed on `relation`, so un-adjudicating `pibar_au` returns the blocker to all 22 rows | ✅ by construction, asserted after |

⛔ **NOT CIRCULAR, and here is why.** The new test trusts `coverage_map_pin.txt`, which is a
**hand-adjudicated ruling file** — CLAUDE.md's *"read the register for verdicts"* — and Check C's
**S2 independently verifies that every name it cites is real on both sides**. It does not trust a
heuristic about names, which is exactly what failed.

## §10 PREDICTIONS (Phase 2)
- **P8** `PORTABLE NOW` rises **7 → 10**: `def_p_M_level`, `dln_k_nm`, `ln_P_star` — and **only**
  those three, because every other row has a `SUBST`/`PARTIAL`/`UNADJUDICATED` upstream left.
- **P9** `UPSTREAM-SUBST:` appears on **31 + 9 = 40** equations at most (some rows carry both kinds;
  I predict the count of rows whose blocker becomes `UPSTREAM-SUBST:` **exactly**, with no plain
  `UPSTREAM:` name left, is **fewer than 40**. I do not predict the value).
- **P10** `COVERAGE` **unchanged at 111**; `UNADJUDICATED` **unchanged at 150**. ⛔ Same kill clause.
- **P11** The **107** NC-K names all survive.
- **P12** All guards return to baseline (`B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `Z` 37, `U`/`W` FAIL).

⚠ **P8 IS A REPLICATION** — measured in the probe before this was written. P9/P11 are genuine.

## §11 ⚠ CORRECTION TO P2, RECORDED RATHER THAN QUIETLY DROPPED
P2 predicted **108 dead edges in 46 equations**. The tool reports **95 in 45**, and **kill clause 5
fired**. Investigated before adjudicating anything else: **the tool is right and my prediction was
stated in the wrong unit.** My probe counted **per SYMBOL** (`x` and `x(-1)` as two dead edges) and
called a root dead if *any* occurrence was dead. The reference graph has **one edge per NAME**, and
the tool's rule is **LIVE-AT-ANY-LAG-WINS**. Re-running the probe under the tool's own rule gives
**95 in 45, and a row-by-row diff against the CSV is EMPTY.** ⇒ P2 as stated is **KILLED**; the
measurement stands at 95/45. `[stated]`
