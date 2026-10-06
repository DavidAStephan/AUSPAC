# FINDINGS — `SCC0` IS NOT A WALL. IT IS AN IMPOSSIBILITY PLUS A QUEUE.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30 | ⚠ stamp ADDED at commit time, not at authoring: same caveat as its pre-registration -->
<!-- model-sha1 stamp: production READ-ONLY and untouched; see model_facts.py --check -->
<!-- session: 2026-08-30, successor to the M6 STAGE 8 DEEP PUSH. MATLAB-FREE. No .mod/.m edited. -->
<!-- pre-registration: PREREG_SCC0_ZERO_EDGE_PRUNE.md (Phase 1 + the Phase 2 amendment) -->

## 1. WHAT THE DRIVER SAID, AND WHAT IS TRUE

`NEW_SESSION_PROMPT.md` §3: *"`SCC0` FIRST. IT IS THE ONLY THING STANDING BETWEEN HERE AND THE
TAIL"*; *"these fifteen port TOGETHER or not at all — that is what an SCC means"*; and it names the
block *"the nominal price/cost core"*. It ordered the values test on all fifteen **before planning
anything**, on the §2(1) ground that the `blocker` column reads TEXT.

**The values test refuted the premise of the section that ordered it.** `[stated]`

| | driver | measured |
|---|---|---|
| the simultaneous block | **15 equations** | ⭐⭐⭐ **5** |
| what it is | "the nominal price/cost core" | **the capital user-cost loop** |
| the other ten | inside the block | **a topological queue, waves 1–11** |

Two edges in the condensation are multiplied by **exactly zero**:

| edge | coefficient | value | what it was doing |
|---|---|---|---|
| `pi_w` ← `pi_c` | `gamma_w` | **0** | put the whole **wage/CPI** chain inside the cycle |
| `pi_ib` ← `piQ` | `alpha_pib` | **0** | put the whole **VA-price aggregation** chain inside it |

`∂pi_w/∂pi_c = 0` exactly, by differentiation of the compiled equation — not by reading the text.

    SIMULTANEOUS SCC0(5): pQ_level_nm  rp_k  cg_k  uc_k  dln_uc_k
    freed to singletons : pi_ib(w1) def_p_IB_level(w2) pi_w(w5) dln_ulc(w6) pi_w_nmk(w6)
                          pi_g(w7) p_Qg_level(w8) piQ(w9) pi_m_ne(w10) pi_c(w11)

⭐ **This is §6.1's dominant error class one level up.** §6.1 catalogues seven cases where `blocker`
read TEXT and a VALUE refuted it. `wave` and `scc` are built from the same text and **nobody had
asked them the same question.**

⚠ **The §3.1 hypothesis is refuted in the other direction too.** §3.1 says `pi_c`, `pi_g`, `pi_ib`
*"may already be live in the twin under other names"*. Measured against all **662** compiled twin
parameters by `audit_port_claims.py`'s method: **every non-zero coefficient of all three is
UNMATCHED** (`rho_pc` 0.6609, `omega_pc` 0.2162, `w_c_nm_core` 0.8484, `w_c_nmk_core` 0.1516,
`alpha_pg` 0.54, `rho_pib` 0.4659, `beta_pib_m` 0.0927, `b_ECM_pib` 0.07). **Genuinely absent, not
renamed.** `[stated]`

## 2. ⭐⭐⭐ AND `SCC0(5)` IS NOT PORTABLE EITHER — IT IS AN IMPOSSIBILITY, AND THE SCC DISSOLVES WITH IT

§3.1 asked: *"it may make the whole SCC a PARTIAL block. **Say so if it does.**"* It does, and the
consequence is stronger than the question anticipated.

`rp_k = p_IB_level − pQ_level_nm` (`au_pac.mod:2777`) is a **pure difference of two price levels**,
one of which the twin's panel does not contain. `AU_PQ` is `au_cpi` (`build_dbase.m:57`); there is no
VA deflator. Writing `rp_k` against CPI would make it the relative price of business investment **to
consumption** — a different economic object. **§8: no object may be substituted for a missing one; a
row may record only an impossibility, never a preference.** ⇒ **`rp_k` is IMPOSSIBLE**, the same
class as `pQ_level_nm_cyc` and `ln_QN_cyc`. `cg_k` reads *only* `rp_k`, so it goes with it.

⭐⭐⭐ **AND THAT DISSOLVES THE SIMULTANEITY.** The cycle is
`pQ_level_nm → rp_k → uc_k → dln_uc_k → pQ_level_nm`. With `rp_k` and `cg_k` impossible, their legs
must be **dropped** from `uc_k` (trap 11's boundary: *drop* only when one object cannot exist, and a
dropped leg makes the row `PARTIAL`). `uc_k` then reads neither, and

> **THERE IS NO SIMULTANEOUS BLOCK IN THE TWIN AT ALL. The "last structural wall" is not a wall.**

⛔ **AND THE COST OF THAT IS REAL AND IS NOT GLOSSED.** The dropped legs are the **entire Jorgenson
relative-price-of-capital channel**: `chi_rpk*(uc_k_ss/100) = 0.024739` on `rp_k` and
`−(1−delta_k) = −0.9866` on the smoothed capital gain `cg_k`. A `PARTIAL` `uc_k` keeps only
`(wacc − pibar_au) + 100*delta_k + alpha_CIT*tau_CIT_gap`. **That is a substantive fidelity loss, and
it is the price of the panel, not a modelling choice.**

**What `uc_k` still needs:** `wacc = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB`, which is
UNADJUDICATED and hangs off `i_BBB`/`i_LB_firms` (both `UPSTREAM-SUBST:i_10y`) and `i_COE` (PARTIAL).
`tau_CIT_gap` is **already PORT** (`AU_TAU_CIT_GAP`). `dln_uc_k = uc_k − uc_k(-1)` follows for free.

**The scale of what sits behind SCC0(5):** its transitive requirement closure, stopping at every
adjudicated upstream, is **79 equations — 43 of them UNADJUDICATED.** The VA deflator is required at
**four independent points** (`rp_k`; `p_IB_star_level`→`pi_ib`; `p_M_ne_star_level`/`p_M_e_star_level`
→`pi_m`; `piQ` and all five `share_Q*_nom`). It is **the numéraire of production's whole nominal
block**, not a peripheral input. `[stated]`

## 3. ⭐⭐⭐ A FOURTH DEFECT IN `blocker`, AND IT IS BIGGER THAN THE THREE PHASE A FIXED

Chasing why `PORTABLE NOW` did not move found it. The existence test is `norm(name) in tnorm`:

    norm('pibar_au') = 'pibar_au'      norm('AU_PIBAR') = 'pibar'      -> NO MATCH

`norm()` strips the twin's `AU_` **prefix** but not production's `_au` **suffix**. `pibar_au` has
been pinned **`PORT`** to `AU_PIBAR` and live at `policy.mod:142` throughout, and the column called
it missing on **22 rows**. `[stated]`

**MEASURED: 92 blocker entries across 66 equations** named an upstream that `coverage_map_pin.txt`
itself asserts is present — **larger than all three Phase-A defects combined** (nine lag-only rows,
six shock-only rows).

⛔⛔ **BUT IT IS NOT "92 FALSE BLOCKERS", AND COLLAPSING THEM WOULD HAVE BEEN THE PHASE-A TRAP AGAIN:**

| upstream `relation` | entries | verdict |
|---|---|---|
| **PORT** (+DDFORM) | **41** | name present AND faithful ⇒ **removed from `blocker`** |
| **SUBST** | 42 | name present, **object is not production's** ⇒ new prefix `UPSTREAM-SUBST:` |
| **PARTIAL** | 9 | name present, **equation incomplete** ⇒ same |

§2(2)'s decisive case was that collapsing `dln_Q_nmk_dem`'s blocker to `NONE` *"would have replaced
a true warning with a false all-clear"*. **Same trap, same answer, same idiom as `UPSTREAM-LAG:`.**
⭐ 21 of the 42 `SUBST` entries are `pQ_level_nm`/`pQ_level_nm_cyc` — so the column now says not
*"blocked"* but *"blocked by the one thing the twin's panel cannot supply"*.

## 4. RESULTS

| | before | after |
|---|---|---|
| simultaneous blocks | `SCC0(15)` | **`SCC0(5)`** |
| waves | 0–13 | **0–16** |
| zero-valued edges pruned | — | **95 in 45 equations** |
| equations that could not be differentiated | — | **0** |
| `blocker` entries naming a present upstream | 92 | **0 plain; 12 rows under `UPSTREAM-SUBST:`** |
| `PORTABLE NOW` | 7 | **10** (`def_p_M_level`, `dln_k_nm`, `ln_P_star`) |
| **COVERAGE** | **111/377** | **111/377 — UNCHANGED, and that is the point** |
| **UNADJUDICATED** | **150** | **150 — UNCHANGED** |
| guards | baseline | **baseline** (`B/C/D/F/L/R/S/T/V/Y` PASS, `X` 2 OPEN, `Z` 37, `U`/`W` FAIL) |

⭐ **COVERAGE unmoved is the proof this is not an inflation.** A scoping fix that moved it would have
reached the pin, which is what kill clause 1 existed to catch.

## 5. PREDICTIONS — TWO KILLED, RECORDED AS FULLY AS THE HITS

- ✅ **P1** `SCC0(5)` + 10 singletons, exactly. (Declared a REPLICATION in advance, not a discovery.)
- ⛔ **P2 KILLED AS STATED.** Predicted 108 dead edges in 46 equations; the tool reports **95 in 45**,
  and **kill clause 5 fired.** Investigated before adjudicating anything else: **the tool is right
  and my prediction was in the wrong unit.** My probe counted **per SYMBOL** (`x` and `x(-1)` as two
  edges) and called a root dead if *any* occurrence was; the reference graph has **one edge per
  NAME** and the tool's rule is **LIVE-AT-ANY-LAG-WINS**. Re-running the probe under the tool's own
  rule gives **95 in 45 and a row-by-row diff against the CSV that is EMPTY.** `[stated]`
- ✅ **P3/P4** COVERAGE 111 and UNADJUDICATED 150, both unmoved.
- ⛔ **P5 KILLED.** I predicted `PORTABLE NOW` would rise from the prune. It did **not** — it stayed
  at 7. ⭐ **The kill is the finding that produced §3:** the zero-edge prune is a **graph-structure**
  fix, not a **portability** fix, and chasing the null is what exposed the `_au` suffix defect that
  then moved it 7 → 10. `blocker` changed on only **4** rows from the prune alone.
- ✅ **P6** blocks reported ≥1, largest 5. ✅ **P7/P12** Check C PASS; all guards at baseline.
- ✅ **P8** `PORTABLE NOW` 7 → **10**, and exactly the three named rows.
- ✅ **P9** rows whose blocker is `UPSTREAM-SUBST:` = **12** (predicted < 40).
- ✅ **P11** all **107** NC-K names whose upstream is UNADJUDICATED survived unchanged.

## 6. CONTROLS
**NC-E** (positive, load-bearing) — the instrument re-derives **all seven** of §6.1's hand-adjudicated
cases with no hand input: `i_lh←i_10y`; `ph_eq`'s five legs; `b_N←i_N`, `yf_N←i_N`;
`wealth_gap←nfa_gdp(-1)`; `dln_ib_star_bar←yhat_au`; `dln_ih_star_bar←i_lh,ph_gap(-1)`;
`dln_Q_nmk_dem←yhat_nmk_dem(-1)` — **including that the last one's edge is a LAG**, as §6.1 records.
**NC-F** (negative, structural) — `gamma_uck_nm`=0.1878 and `chi_rpk`=1 edges survive.
**NC-G** (both directions) — `gamma_w:=0.3` and `alpha_pib:=0.2` and **the edges return**.
**NC-H** (fail-safe) — an undifferentiable body errors and the caller keeps every text edge.
**NC-J/K/L** — every pinned `twin_eq` exists; **107** UNADJUDICATED-upstream names survive; `present`
is keyed on `relation`, so un-adjudicating an upstream restores its blocker.

⚠ **NC-H FAILED FIRST AND WAS REPAIRED BEFORE BEING WRITTEN DOWN.** My first undifferentiable body
was `1 +++ pi_c`, which is **valid Python** and evaluated cleanly. **Rule 20 caught it** — run a
negative control's count before putting it in the pre-registration.

## 7. ⚠ CORRECTIONS TO EXISTING PROSE, RECORDED NOT GLOSSED
1. **§6.1 case 3** reads *"`b_N`/`w_N`/`yf_N` read `i_N`"*. **`w_N` does not read `i_N` at all** —
   `au_pac.mod:3278` reads `b_N`, reaching `i_N` only through it. Instrument right, prose loose;
   the ruling is unaffected. `[stated]`
2. **§2(1) of `NEW_SESSION_PROMPT.md`** says the `blocker` column's value defect is *"Not
   mechanisable: the generator never reads a parameter value."* **The ZERO direction is now
   mechanised.** ⛔ **The NON-ZERO direction is not, and cannot be from here** — *"a non-zero
   coefficient proves a leg MISSING"* is a claim about the **twin's** equation, not production's.
   `dln_c`'s `chi_csup*s_crent` and `pi_w`'s `kappa_spill*share_n_m` stay hand-adjudicated. **That
   limit is now in the tool's docstring**, in the form Check J and Check N state theirs.

## 8. WHAT THIS SESSION DID **NOT** DO
⛔ No equation ported, no pin verdict changed, no ratchet re-pinned (G7), no MATLAB run, no battery.
⛔ `dynare/` READ-ONLY and only read. ⛔ **The VA-deflator impossibility is NOT resolved and no
substitute was built** — it is adjudicated and its true scope reported, which is what §3.1 asked for.
