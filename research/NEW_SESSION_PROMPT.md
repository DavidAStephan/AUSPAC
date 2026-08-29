# ⛔⛔ NEXT SESSION — **GET THE TREE COMMITTED, THEN THE EIGHT USEFUL ROWS, THEN STAGE 8b.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 285 (aux 64) | orig_endo 221 | exo 105 | param 648`, `mod_sha1 571953893316` | repo-head: e4cc5365 + DIRTY (105 paths: STEPS G2, 8a, I, J, K) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THIS FILE SUPERSEDES `research/NEXT_SESSION_PROMPT.md`**, which was patched five times in one
session and should be read only for its history. Live workflows: `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`,
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6, `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` — **with the
corrections in §2 below, which refute parts of all three.**

⛔ **READ §5 BEFORE RUNNING ANYTHING** and **§3.0 BEFORE SCOPING ANYTHING.** Rules 21–26 and traps
34–39 were each paid for with an aborted block, a wasted battery, or a false conclusion.

---

## §0 ⛔ FIRST — THE TREE IS DIRTY WITH FIVE SEALED, PASSING STEPS

**105 paths, uncommitted, spanning STEP G2 → STAGE 8a → STEP I → STEP J → STEP K.** Every one is
independently landable and every one is sealed (two batteries, token blocks identical apart from the
tag). ⛔ **The human commits — do not commit, push, branch or stash unless asked** — but **say so
first, before adding a sixth step to the pile.** If the principal wants them split, the natural
seams are the five findings documents in `research/dd_twin_m6_2026-08-29/`.

---

## §0.5 ⚖ THE GATES — **EVERY ONE HAS A PRE-AUTHORISED DEFAULT. DO NOT STOP FOR ANY OF THEM.**

| # | question | ⭑ **TAKE THIS AND KEEP GOING** |
|---|---|---|
| **G19** ⚖ | Do the ratchets BIND or DISCLOSE? | ⭑ **DISCLOSE — and it is now MOOT for its original cause.** STEP G moved `TOTALGAP` 99→100 and `INSIDE` 12→11; **STEP G2 moved both back to their pins and four steps have held them there.** Residue is three per-block sub-ratchets (§2.3), an accounting seam. |
| **G24** ⚖ | Can `beta_ct` be re-tried? | ⭑ **NO — still OPEN, still refused.** STEP G2 sharpened *why* (§2.1) without reopening it. Re-try only when the `pv_yh` chain replaces the twin's 7-state reduced form. |
| **G10** ⚖ | `COVERAGE = 100 %` is unreachable as written. | ⭑ **Report the classes separately, as now.** There are **five**: PORT, SUBST, PARTIAL, DDFORM, MINT. Changes no work. |
| **G20** ⚖ | `tau_GST_gap`'s unit class (six FRACTION readings to two PERCENT). | ⭑ **PORT VERBATIM AND DISCLOSE.** M8. ⚠ **It is the last row of G21's shape** — and STEP J proved that class is still live (§2.4). **Spend ten minutes reading the declaration before deferring it again.** |
| **G23** ⚖ | The one-lag seam in the live consumption target. | ⭑ **DO NOT FIX INSIDE A PORT STEP.** Unchanged. |
| **G26** ⚖ **NEW** | STEP K made ARM A's justification false. Re-define the NAIRU shock on `res_AU_USTAR`? | ⭑ **NOT IN A PORT STEP — RAISE IT.** §6.3. It changes **what the twin is scored on** for 13 legs, and that needs the principal, not a default. |

⭐ **ANSWERED, DO NOT RE-OPEN:** **G25** (`ln_c_level`'s `PORT` line is now true, indictment deleted),
**G22** (no second consumption pass), **G21** (WITHDRAWN — no 100× inside production's `b_H`).

---

## §1 STATE — **verify every line. Every driver in this series has had one stale by the time it was read.**

| | value | how to re-verify |
|---|---|---|
| repo head | **`662c0e94`; tree DIRTY with STEPS L3 / L4a / STAGE 8b TRANCHE 1** | `git log --oneline -1; git status --porcelain` |
| twin joint model | **`endo 296 (aux 64) | orig_endo 232 | exo 105 | param 650`, `mod_sha1 81c2819b66fc`** (STAGE 8b tranche 1) | `build_joint` count line |
| Check C | **COVERAGE 112/377 = 29.7 %**; SUBST 24, PARTIAL 57, DDFORM 13, **MINT 11 + MINT-PARTIAL 1**, **UNADJUDICATED 159** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **99 (AT pin)**, `INSIDE` **12 (AT pin)**, DEFECT **33**, UNPORTED **66** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS** (R and T were BROKEN by STEP L1 and re-adjudicated); `X` **2 OPEN** (`S4:hpac_structural`; `S4:beta_ct` **by design**); `Z`(36)/`U`/`W` **FAIL** | the sweep in §5 |
| production guards | Checks **E/I/J/M/N/P**, appendix B and 4.8 **PASS** | untouched; re-run only if you touch `dynare/` |
| one-hop closure | **32 rows: 8 USEFUL, 24 INERT** — re-measured after STEP L1 (trap 31). ⭐ **4 of the 8 USEFUL are §3.2's traps**, so the genuinely useful remainder is exactly `dln_k`, `dln_c`, `pQ_level_nm_cyc`, `ln_QN_cyc` | the code in §3.1 |

⭐ **`documentation/rdp/sections/S02_overview.tex` IS CURRENT, FOR THE FOURTH CONSECUTIVE STEP.**
Before that the gate caught five consecutive stale vintages. **Keep the streak: every step that
changes a variable, shock or parameter count fixes that sentence in the same commit.**
⚠ The four steps together taught the distinction the file now records: **`orig_endo` moves when an
AUTHOR adds an equation; `aux` moves when the PREPROCESSOR needs a lag deeper than one already
present.** A two-period lag is a dimension change; a one-period lag on a state that already has one
is not.

---

## §2 ⛔⛔ MEASURED CORRECTIONS — **read before re-scoping anything**

### 2.1 ⭐⭐⭐ THE SAME STATE THROUGH TWO DOORS GIVES OPPOSITE ANSWERS

STEP G refused `beta_ct` as explosive (consumption −27.64 % @Q60, `tot_parking` failing to solve) and
blamed the fiscal loop `consumption → b_H/b_G → tau_G → tr_H → consumption`. **STEP G2 wired the SAME
state `AU_TR_H_REAL_GAP` into the SAME block and it passed every wall.**

| | `beta_ct` (STEP G) | STEP G2's transfers leg |
|---|---|---|
| enters | the **TARGET** `c_hat` | the **HOST** `ln_c_level` |
| as | a **LEVEL** `(-1)` | a **FIRST DIFFERENCE** `(-1) − (-2)` |
| result | ⛔ TIER 1 MISS, explosive | ✅ TIER 1 PASS |

⭐ **A level entering an error-correction TARGET displaces the attractor permanently; the same
state's first difference in the HOST is a transient.** STEP G's mechanism was right; the instability
is **specific to the level form**. ⛔ Does not reopen G24.

### 2.2 ⭐⭐⭐ THE ONE-HOP CLOSURE ANSWERS "IS IT PORTABLE", NEVER "IS IT USEFUL"

Applying trap 25's reader test — *does an equation that exists in the twin **today** read this row?* —
splits the closure **8 USEFUL / 24 INERT**. This **refuted the previous driver's own batch ordering**,
which recommended starting with a batch that is almost entirely inert.

⛔ **INERT IS NOT A REASON TO REFUSE.** The charter is *port production in full*, and
`coverage_map_pin.txt` carries ~20 rows disclosed `INERT` and ported anyway. It is a reason to
**order** and **disclose**.
⭐ **AND TAKING INERT ROWS DELIBERATELY BUYS SOMETHING USEFUL ONES CANNOT: it makes "no leg moves" a
FALSIFIABLE PREDICTION with a kill clause.** A useful row moving legs says nothing about whether it
moved them *correctly*; an inert row moving *any* leg refutes the reader test outright. **Three steps
predicted zero movement and got zero movement, on 136 legs, while `mod_sha1` changed each time.**

### 2.3 ⚠ `TOTALGAP` AND THE PER-BLOCK SUB-RATCHETS DISAGREE **BY CONSTRUCTION**

`TOTALGAP` fell 100 → 99 while `unported:employment` (15→16) and `unported:wages` (5→6) **rose**. Both
are correct: a leg moving `DEFECT → ATTRIBUTED(unported:X)` **raises X's count while improving our
understanding of it**, and `TOTALGAP` counts both buckets. ⛔ **The three failing sub-ratchets are
LEFT UNRE-PINNED (G7).** ⚖ Whether that transition should count against a monotone-downward ratchet
at all is §6.5.

### 2.4 ⛔⛔ A `DATA blocker` THAT WAS NOT ONE — **AND THE CLASS IS STILL LIVE**

The pin held `dln_pcom` at `PARTIAL` on *"no `cn_gap` series — a DATA blocker"*. Production's own
equation refutes it in one line: `cn_gap = rho_cn*cn_gap(-1) + eps_cn`, SS = 0, **exactly two drivers
and no data at all**. Landing it took `dln_pcom` `PARTIAL → PORT` as well — **two rows for one edit**.

⭐ **That is the FOURTH absence claim in this programme dissolved by reading the equation**, after
`b_yhat_nmk_gap`, `q_market_exag` and the government-investment "hard blocker".
⇒ **CHECK EVERY REMAINING `DATA`-BLOCKED AND `BLOCKED`-CLASSED ROW THE SAME WAY, BEFORE SCOPING
ANYTHING AS IMPOSSIBLE.** *Classify from the equation the instrument reads.*

### 2.5 ⭐⭐⭐ D1 WAS HALF-DIAGNOSED, AND THE OTHER HALF INVERTED THE FIX

`shock_battery.m:169` recorded the NAIRU debt as *"production's `u_star_gap` is AR(0.97) and
STATIONARY; the twin's `AU_UBAR` is an exogenous LEVEL with no law at all."* True — and half the story.

**Production's NAIRU reaches activity through exactly one channel**,
`dln_emprate = −(Δu_star_gap)/(100 − u_star_ss)` (`:2717`), **and the twin's `log(1 − AU_UBAR/100)` IS
that channel** — measured, 6.65e-10 relative difference. **Production linearises the log; the twin
takes the exact one.**

⇒ ⛔ **THE TRANSMISSION WAS NEVER THE GAP; THE PROCESS WAS.** The obvious fix — *"replace the level
form with production's growth form"* — **would have been wrong twice**: it discards a measured data
trend AND swaps an exact log for a linearisation, in the name of fidelity.
⭐ **GENERALISE THIS.** When production and the twin write a channel in different FORMS, measure
whether the forms are equivalent **before** deciding which is the fidelity gap. Two of this session's
five steps turned on that question and both answers were counter-intuitive.

### 2.6 ⛔ TWO LATENT PROBLEMS RECORDED AND NOT FIXED

1. **The mining companion carries a leg production's does not.** `mining.mod` does **not** include the
   belief core; it has ONE `AU_DPCOM` that is **both** the live law **and** an `eqtags` member of
   `esat_mining`. It carries a US leg production's pure-AR(1) `var_dln_pcom` lacks. Check B reads
   `ib_m` 100 % **only because the companion matrix spans member states, so a NON-MEMBER regressor
   contributes nothing to the mint.** ⛔ **The day `AU_YHAT_US` becomes a member of that companion,
   the twin's mint silently gains a leg production's lacks.** Any step touching `esat_mining`'s
   eqtags must read this first.
2. **`phase_attribution.m`'s `dns == 0` now holds NUMERICALLY, not STRUCTURALLY** (§2.5's step made
   `AU_NSTAR_L` endogenous). The harness is safe **only because its author computed the term anyway**
   — *"a term dropped for being zero in THIS experiment is a term nobody checks in the next."*
   The day a NAIRU shock joins the certified set, that term stops being zero.

---

## §3 THE WORK

### 3.0 ⛔⛔⛔ THE PRE-FLIGHT — five items, each paid for

1. **READ THE COEFFICIENT, NOT THE TEXT.** `python3 dynare/aux/model_facts.py <param>` for every
   coefficient in the row. **Six measured cases, both directions** (§4).
2. **COUNT READERS *NOW*, AND MEASURE USEFULNESS SEPARATELY FROM PORTABILITY** (§2.2, §3.1's code).
   ⭐ A sink is a property of a graph and **a port changes the graph** — STEP G2's own
   pre-registration broke this three hours after the trap was written, for the same state.
3. **CHECK SUBSTRING SHADOWING IN BOTH DIRECTIONS** against `twin_model_object.json` before typing a
   name. ⚠ **Check D is about PARAMETER names only** — variable containment is harmless (`AU_U_GAP`
   already contains `AU_U`). **Four parameter names were rejected this way this session, all before a
   compile**; `au_rho_lfpstar` (shadowed by `au_rho_lfp`) would have crashed a `dyn_ols` block.
4. **PER-LEG SWITCH FROM THE START** if the step wires more than one leg into one equation.
   `AUSPAC_S7G_OFF` and `AUSPAC_S7G2_OFF` in `consumption.m` are the working precedents.
5. ⭐ **IF THE EQUATION IS A PAC HOST, EVERY NEW TERM MUST BE `param*var`.** §2 of rule 12. Fold any
   `/100` or product in the `.m` by **READING** production, print the inputs beside the folded value
   in the block report, and **assert the fold equals them**.

### 3.1 ⭐⭐⭐ STEP 1 — THE EIGHT USEFUL ROWS. **One pre-registration each; score each on the legs it moves.**

Reproduce the split (do not re-derive it — rule 15):

```python
import csv, re
src = open('dynare/au_pac.mod').read().split('\n')
eqs = {}; i = 0
while i < len(src):
    m = re.search(r"\[[^\]]*?\bname='([^']+)'", src[i].split('//')[0])
    if m:
        nm = m.group(1); body = []; j = i + 1
        while j < len(src):
            code = src[j].split('//')[0]
            if code.strip(): body.append(code)
            if ';' in code: break
            j += 1
        eqs[nm] = '\n'.join(body); i = j
    i += 1
rows = list(csv.DictReader(open('dd_twin/aux/coverage_inventory.csv')))
byname = {r['eq_name']: r for r in rows}
twin = set()
for raw in open('dd_twin/model/consumption_joint.mod'):
    for m in re.finditer(r"\[[^\]]*?\bname='([^']+)'", raw.split('//')[0]): twin.add(m.group(1))
names = {r['eq_name'] for r in rows}
done  = {r['eq_name'] for r in rows if r['relation'] in ('PORT','PARTIAL','SUBST','DDFORM')}
for r in rows:
    if r['relation'] != 'UNADJUDICATED': continue
    if [x for x in r['reads'].split() if x in names and x not in done]: continue
    rd = [n for n, b in eqs.items() if n != r['eq_name'] and re.search(r'\b'+re.escape(r['eq_name'])+r'\b', b)]
    lr = sorted({byname[n]['twin_eq'] for n in rd if byname.get(n) and byname[n]['twin_eq'] in twin})
    print(('USEFUL ' if lr else 'INERT  '), r['line'], r['eq_name'], lr)
```
⚠ **`done` must NOT include `MINT`** — a MINT row is reproduced in the *belief* namespace and is not
available as a *live* read. Including it manufactures false portability.
⚠ **"USEFUL" means a live twin consumer EXISTS, not that the port includes the wiring.** Wiring is a
separate decision with IRF consequences — see `dln_h_star`, which was ported and deliberately **not**
wired because `AU_ELS_L` already carries hours.
⛔⛔ **THE CODE PRINTS 12 USEFUL, NOT 8, AND THE FOUR EXTRA ARE EXACTLY THE FOUR TRAPS IN §3.2.**
Verified by running the block above: `ln_lambdaN_LR`, `dln_lambdaN`, `dln_wdr` and `dln_pop_bar` all
score **USEFUL**. ⭐ **That makes the trap list MORE important, not less — the reader test ranks the
four rows you must not take among the most attractive in the closure**, and `dln_pop_bar` has **five**
live twin readers, more than any row in the table below. **Subtract the traps by hand; the code does
not know about them.**

| production | `:line` | live twin readers | note |
|---|---|---|---|
| `pQ_level_nm_cyc` | `:2220` | `AU_PQ`, `AU_X_O` | ⚠ check against the **spine** block (§3.3) first |
| `dln_c` | `:2353` | `AU_B_H`, `AU_IAD`, `AU_IAD_E`, `AU_Q_NM_DEM_L`, `AU_XDD`, `AU_YHAT_DOM` | ⭐⭐ **the most-read row left, six live consumers.** Its `(dln_c − g_c)` cancellation is what refuted G21 — port it *with* that measurement in hand |
| `dln_k` | `:2366` | `AU_K` | PIM identity |
| `ln_QN_cyc` | `:2371` | `AU_HH_TARGET` | ⭐ **reaches the consumption target, and is ONE OF THE TWO NAMED REASONS `beta_ct` was refused** (the twin runs an estimated dd-trend `AU_HH_OCOR_L` where production has the de-drifted `ln_QN_cyc`). High value, and high risk — this is the equation `beta_ct` exploded in |
| `cf_ibm_gap` | `:2387` | `AU_IB_M_O` | one-line identity |
| `ln_IB_star` | `:2593` | `AU_IB` | accumulator; its `dln_ib_star_bar` input is identically zero (`lambda_hyst = 0`) |
| `dln_lfp_star` | `:2723` | `AU_ELS_L`, `AU_NSTAR_L` | ⭐ unblocked by STEP I. ⚠ **Read `dln_h_star`'s disclosure first — the same double-count question applies** |
| `x_gap` | `:2964` | `AU_X` | `ln_x_eq − ln_x_level` |

⭐ **SUGGESTED ORDER: `cf_ibm_gap` → `x_gap` → `dln_k` → `ln_IB_star` → `dln_lfp_star` → `dln_c` →
`pQ_level_nm_cyc` → `ln_QN_cyc`.**

⭐⭐⭐ **STEP L1 (2026-08-29) LANDED FOUR OF THE EIGHT AND IS SEALED** — `cf_ibm_gap` (PORT),
`x_gap` (**PARTIAL**, upstream SUBST propagates), `ln_IB_star` (PORT, inert) and `dln_lfp_star`
(PORT, inert). COVERAGE 103 → 106; **zero leg verdicts, zero peak quarters, zero sign flips on 136
legs**; two batteries, token blocks identical apart from the tag. See
`research/dd_twin_m6_2026-08-29/{PREREG,FINDINGS}_M6_S7L1_CLOSURE_EXACT.md`.
⛔ **`dln_k` WAS DELIBERATELY HELD BACK and the reason is §2.5's own generalisation.** It is the one
"small" row that is NOT an identity: production writes a **log-linearised** PIM at BGP weights
`(1 − delta_k − g_y/100)`; the twin writes the **exact level** PIM `AU_KB = (1 − au_delta_k)*AU_KB(-1)
+ (AU_IB_M + AU_IB_NM)`, **two-stock**, with a **state-dependent I/K** where production fixes it at
`delta_k + g_y/100`. **Production linearises, the twin is exact — trap 39's exact shape.** MEASURE
the two forms against each other before deciding which is the fidelity gap; the honest verdict may
be **DDFORM**, not PORT. ⇒ ⭐⭐⭐ **THE CLOSURE IS CLOSED.** STEP L3 REFUSED both remaining rows and the ground is
IMPOSSIBILITY, not preference: `pQ_level_nm_cyc` needs a **VA deflator the twin's panel does not
have** and `ln_QN_cyc` needs the **five-way VA potential** the twin does not carry. Both adjudicated
**SUBST**, no model change, no battery (rule 10). Building either would have breached §8's *"no object
substituted for a missing one"*. ⭐ Re-measured closure: **33 rows, 8 USEFUL — and all four remaining
USEFUL rows are §3.2's traps.**

⭐⭐ **STEP L2 LANDED `dln_k` AND `dln_c` AND IS SEALED.** `dln_k` → `AU_DLN_KAGG` (**PORT**, unwired)
and `dln_c` → `AU_DLN_C` (**PARTIAL**). COVERAGE 106 → 107; **zero leg verdicts, zero peaks, zero
sign flips, worst relative move 1.5e-10**; the whole token block differs from the previous sealed
battery in ONE line, the dimensions.
⛔⛔ **THE `dln_k` MEASUREMENT REFUTED THE EASY READING:** production's linearised recursion and the
twin's exact level PIM correlate only **+0.6904** with `mean|diff| = 0.472 %/q` against an sd of
0.36–0.41, and their means differ **in sign** ⇒ **NOT `DDFORM`**. The mechanism is a **BGP
assumption**: production fixes `I/K` at 0.020900 while the twin's runs **0.012527–0.029594**.
⚠⚠ **NAMED HAZARD FOR 8b: it must CHOOSE between `AU_DLN_KAGG` and `AU_KB_NM` and must not leave
both live.**
⭐⭐⭐ **AND `dln_c` FOUND A LIVE MISSING CHANNEL:** production's `dln_c` carries a rent leg
`chi_csup*s_crent*(yhat_dw_gap − yhat_dw_gap(-1))` with **`chi_csup = 1`, `s_crent = 0.217552`,
NEITHER ZERO**, and the twin's consumption growth has no such term — while `AU_YHAT_DW_GAP` is a live
twin state and both parameters are live and used elsewhere. **Portable, live, absent, and invisible
until the object had a name.** ⚠ It also puts `yhat_dom → AU_YHAT_DOM PORT` in question (production's
`yhat_dom` reads the FULL `dln_c`) — **recorded with evidence, deliberately not re-pinned** (trap 32). Small and attributable first; the two that touch the consumption
target and the price spine last, each with its own battery.

### 3.2 THE 24 INERT ROWS — batch by block, one battery per 4–6, when MATLAB is otherwise idle

`def_p_IB_star_level` `def_p_IH_star_level` `ln_K_m` `pi_w_m` `pi_w_nmk` `ln_pot_trend`
`ln_nmk_resid` `ln_K_dw` `dln_y_star_dw_rep` `ln_P_star` `pcm_f_level` `dln_G_rep` `g_dem_gap`
`p_oil_usd_level` `p_fuel_usd_level` `rp_k` `i_LB_firms` `i_BBB` `ln_MN` `ln_IBN` `ln_IHN`
`ln_d_iad_e` `sup_rec_E` `yhat_nonfarm`

⭐ **`i_LB_firms` / `i_BBB` were unblocked by STEP I's two spreads.** ⛔ **They will land `PARTIAL`,
not `PORT`** — both read the `i_10y` **LEVEL**, the closed R-B3 ruling. Scope them that way from the
start; the same is true of `rp_k`.
⛔ **`ln_pot_trend` / `ln_nmk_resid` STILL BELONG TO STAGE 8b**, and the reason is a **unit class**,
not a dependency: production's `g_y = 0.75` is **%/q** (`supply.mod:342`) while the twin's log-levels
are **plain logs** (`supply.mod:503`). **Their only readers are 8b's quasi-industries, so there is
nothing to check a 100× choice against until 8b lands.**
⛔ **`g_dem_gap` carries the `AU_G_GAP` 100× question**, settled as *no faithful choice exists*
(§1.-176). Read that ruling before touching it.

⛔ **FOUR TRAPS REMAIN IN THE CLOSURE:**
- `dln_lambdaN` `:2673` / `ln_lambdaN_LR` `:2667` — **add SUBST, not COVERAGE.** The twin's
  `AU_PROD_TR` is *measured trend labour productivity*; production's is *labour-augmenting technical
  progress*. Porting re-litigates a settled substitution.
- `dln_pop_bar` `:3333` — **already correctly present**, pinned with a proof from both files.
- `dln_wdr` `:2956` — **already REFUSED as a coverage row** (Check C S2, §1.-190).

### 3.3 ⛔ WHAT STAYS BLOCKED — do not re-open

| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (74.94 %) | `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k`, `i_LB_firms`, `i_BBB` | ⛔ **CLOSED RULING** (R-B3); `PARTIAL` permanently |
| `pv_yh` / `pv_r_lh_gap` | `dln_c_star_bar`, `ln_C_star`, `ln_C`, `dln_ih_star_bar`; and `c_hat` stays `PARTIAL` | **the pv chain** — ⭐ STAGE 8a adjudicated the belief VAR's *coverage rows*; the twin's collapsed **7-state pv reduced form** is a **separate, still-open** substitution and one of the two named reasons `beta_ct` could not be carried |
| `pQ_level_nm` / `p_IB_level` + seven absent deflator LEVELs | `rp_k`, `pi_c` | ⛔ **spine-blocked** (§1.-193) |

### 3.4 STEPS 2–6 — after the closure

| # | step | rows | batteries |
|---|---|---|---|
| **2** | **STAGE 8b** — the quasi-industries. ⭐ **TRANCHE 1 LANDED (5 rows, COVERAGE 107→112) and 8b IS NOW SCOPED:** 44 unadjudicated → **30 reachable in 6 waves, 14 blocked, and 11 of those hang off ONE simultaneous cycle** (`yhat_nmk_dem` ↔ `ln_Q_nmk_dem` ↔ `dln_Q_nmk_dem`). ⛔⛔ **AND THE SCOPING'S REAL RESULT: 8b IS MOSTLY NOT A PORTING JOB** — 8 of wave 0's 13 rows need **sector VA objects the twin does not have** (agriculture, non-market, dwellings VA; sector wage inflation). | ~25 left | 2–4 |
| **3** | **STAGE 8c** — nominal shares + tilt satellites | 24 | 1 |
| **4** | **STAGE 8d** — documentation and guard debt (U, W, I, X) | — | 0–1 |
| **5** | **STAGE 8e** — the sweep, then the M7 driver | — | 2 |
| **6** | **STAGE 6** — trade | 36 (2 portable) | 1 |

⭐⭐⭐ **`ln_N_nmk` IS THE BEST-EVIDENCED ROW IN THE REMAINING PROGRAMME** (§1.-192). Production's
`ln_n_level` (`:2196`) is a four-sector composite whose non-market leg carries `share_n_nmk = 0.31`.
The twin's aggregate employment host has no non-market leg, and that is the **measured** reason a
spending increase RAISES unemployment in the twin (`eps_g/unemployment_*`: certified −0.385, twin
+0.142). ⛔ **G12 holds — expect Tier C `BLOCKED`**; land Tier A/B and score it on those two legs.
⚠ **STEP G2 moved both of those legs from `DEFECT` to `ATTRIBUTED(unported:employment)`**, so the
attribution now names the block this row would fix. Corroboration, not a result.

**8d is ONE JOB, not four.** ⛔ **Re-freeze Check W's parity record only together with an
adjudication of all three of its regressions** (`pf_monetary_irf`, `tot_parking`,
`PF BATTERY: ABORTED`). **STEPS E, F, H, G, G2, I, J and K have each confirmed the three unchanged
and added none — eight consecutive confirmations is itself the argument for adjudicating them.**

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS — READ BEFORE SCOPING

> **`coverage_inventory.csv`'s `blocker` column is parsed from equation TEXT and does not read
> coefficient VALUES. It fails in BOTH directions.**

| # | case | text says | the VALUE says |
|---|---|---|---|
| 1 | `i_lh` | blocked by `i_10y` | `omega_lh = 1` ⇒ the leg is ×0 |
| 2 | `ph_eq` | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` |
| 3 | STEP E's own P1 | `b_N`/`w_N`/`yf_N` read `i_N` ⇒ PARTIAL | `w_N_ss = 0` ⇒ PORT |
| 4 | driver §3.3 | `nfa_gdp` blocks `wealth_gap` | `kappa_nfa = 0` |
| 5 | `dln_ib_star_bar` | reads `yhat_au` | `lambda_hyst = 0` |
| 6 | `dln_ih_star_bar` | 3 legs blocked | `lambda_hyst = 0` kills 2 |

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
⭑ **Trap 11's boundary:** write a structural zero **OUT** when both objects exist; **DROP** it only
when one cannot — and a dropped leg makes the row `PARTIAL`.
⭐ **§2.4 is the same class one level up:** a `DATA` blocker is also a TEXT claim, and four have now
been dissolved by reading the equation.

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~21 min
matlab -batch "run('dd_twin/run_pilot.m')"     # PILOT ONLY, ~3 min — the PROBE tool (rule 20)
python3 dd_twin/aux/check_frozen_states.py --negative     # NOTE: --negative, not --neg
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED.** Poll for `dd_twin/<TAG>.done` — the token, not the exit code.
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first; check the after-image's mtime beats the run's **start time**.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** Evidence only if **newer than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **`pgrep -x MATLAB_maca64` IS NOT A "IS IT FINISHED" TEST** — `run_step.sh` launches MATLAB **seven times sequentially**. **FRESH TAG per launch.**
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. ⭐ **`consumption` is the exception**: `consumption.m` loads the COLD `dbase.mat`, so its block check is genuinely cold.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps, adjudication and pin edits are MATLAB-free and belong **off** the critical path. ⭐ STAGE 8a was built entirely inside a running battery.
7. ⭑ **Judge by report tokens, not exit codes — and DIFF THE WHOLE TOKEN BLOCK against the previous run's `.done`.** ⭐ That diff isolated the entire IRF cost of four consecutive steps to **one line each**.
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every landing and record both.** Two token blocks differing only in the tag is the **seal** — ⚠ **and verify the second run's artefact mtimes and abort counts, or the seal is indistinguishable from an echo** (trap 33).
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`.** Build histories **ABOVE every `dyn_ols` call** in that file.
12. ⛔⛔ **WRITE A DIFFERENCE AS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER — AND THIS IS A PAC-HOST GRAMMAR CONSTRAINT, NOT A `dyn_ols` ONE.** Dynare's PAC additive-part parser takes each non-EC term ONLY as `<one parameter>*<one variable>`; `p1*p2*A`, `p*A/100` and `p*(A−B)` are all rejected with `Unsupported expression in PAC equation`.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** Verify a launch by its **artefact**.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** §4.
15. ⛔⛔ **THE PORTABILITY CLOSURE NEEDS THREE CORRECTIONS:** (a) collapse SCCs first; (b) measure twin availability for **NON-SHOCK** exogenous names only; (c) **normalise underscores**. §3.1 has the code.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`.
17. ⛔⛔⛔ **A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.**
18. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** The two files are **TWO ENCODINGS OF ONE EQUATION SET.** `fiscal.m`'s E1/E1b, `consumption.m`'s D4 and `mining.m`'s J3 are the precedents — write the equivalent for any block you touch.
19. ⛔⛔⛔ **RULE 2's REAL FAILURE MODE IS A PROBE THAT ABORTS *AFTER* THE BLOCK HAS WRITTEN ITS ARTEFACTS.** Compute a control's quantities **outside** any switch that can disable it.
20. ⛔⛔⛔ **A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT CAN BE EXPLOSIVE IN THE TWIN, AND ONLY A PER-LEG PROBE TELLS YOU WHICH LEG.** Use `run_pilot` alone (~3 min); the battery is not the diagnostic tool.
21. ⛔⛔⛔ **THE ABORT COUNTER IS LINE 2 OF THE BLOCK-CHECK SUMMARY, AND IT IS THE ONLY LINE THAT CANNOT LIE.** When a block aborts, the report token is the **previous** run's and Check B rescores the **previous** wiring, so four green lines sit under one true `:1`. **Three aborts this session, all four-green.** Read line 2 first, every time.
22. ⭑⭑⭑ **A CONTROL MUST BE MEASURED ON CODE, NOT ON THE PROSE THAT DESCRIBES IT.** **Paid FOUR times in one session.** Strip comment lines before counting anything in a source file — `splitlines` + `~startsWith(strtrim(x),'//')`.
23. ⭑⭑ **A COUNT IN A STANDING COMMENT IS A CLAIM AND DECAYS LIKE ANY OTHER.** *"This host already carries two `diff()`"* was false — the LHS is one and had never been counted. Re-measure before asserting.
24. ⛔⛔⛔ **A MATLAB ANONYMOUS FUNCTION CAPTURES ITS WORKSPACE BY VALUE.** A helper defined near the top of a block file **cannot see anything a later step adds to `dbase`** — it aborts with `dseries::subsref: Unknown public method` on a name that is demonstrably present.
25. ⭑⭑ **MEASURE USEFULNESS, NOT JUST PORTABILITY, BEFORE ORDERING A TRANCHE** (§2.2).
27. ⛔⛔⛔ **NEW — A PORTED EQUATION CAN REACH THE JOINT MODEL AS A `varexo` AND EVERY GUARD PASSES.** `aggregate()` carries only the equations named in that block's `cherrypick(...)` list. Omit the name and the block still compiles, `build_joint` still succeeds, the block report still says `PORTED` and Check B still reads 100.0 % — while the joint model simulates the ported state as an **exogenous zero**. Measured 2026-08-29 on `AU_CF_IBM_GAP`: Checks **F, X, V and D all passed and none named it**. ⭐ **CLOSED by Check F Section F3**, which asserts every block-determined variable is endogenous in the joint model (224 today, 0 leaked), ratcheted for the deliberately-unshipped ones, with a **synthetic negative control that runs on every invocation**. ⭑ **Still add the name to the cherrypick list in the same edit as the equation** — the guard is the backstop, not the method.
28. ⛔⛔ **NEW — A PORT CAN *REMOVE* A LIVE NAME.** Unfolding mining's `theta_ibm` left its only reader in the **uncherrypicked belief law**, so it vanished from the joint model: parameters went **+2 −1 = 649**, not the pre-registered 650. Two artefacts called `pval('theta_ibm')` — including **WALL T3 in `tot_parking.m`** — and the cold `run_pilot` probe crashed there. ⭑ **Check V catches an untagged LIVE parameter; nothing catches a parameter that STOPPED being live while artefacts still read it.** Grep `pval('<name>')` call sites before retiring a name from a live equation.
29. ⛔⛔⛔ **NEW — A HISTORY MUST BE READ *BELOW* WHERE IT IS WRITTEN, not merely somewhere in the same file.** Run-rule 17's warm/cold split has a specific mechanism: `run_block_check.sh` loads the PREVIOUS run's `dbase_updated`, so a read placed above its own write **passes the block check and dies in the cold pilot** on `dseries::subsref: Unknown public method`. Hit on `AU_DLN_IB_STAR_BAR`; the audit that followed found the same defect waiting on `AU_X_O`, which **is not in `build_dbase.m` at all** and does not exist until its `dyn_ols` writes it back.
30. ⛔⛔ **NEW — RE-USING A TAG THAT A *BLOCK CHECK* USED POISONS THE BATTERY'S TOKEN BLOCK.** `run_step.sh` ends with `grep "ABORTED" dd_twin/${S}_*.log`, which globs the stale `${S}_block.log` / `_checkB.log` / `_joint.log` too. Run-rule 4 is about more than concurrent MATLAB.

26. ⭑⭑ **NEW — RUN A NEGATIVE CONTROL AS A MEASUREMENT *BEFORE* WRITING ITS NUMBER INTO THE PRE-REGISTRATION.** STEP K's U4 was drafted as *"returns exactly 2"*; run pre-edit it returned **3**, and on code lines the object had **three** consumers, not two. Written from the draft number, the rewire would have missed one and produced a silent half-port.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — **none of these blocks the next session**

1. ⛔ **COMMIT THE TREE.** 105 paths, five sealed steps. §0.
2. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY** — three unattributed regressions, now confirmed unchanged for **eight** consecutive steps (STAGE 8d).
3. ⚖ **G26 — THE NAIRU SHOCK ARMS.** STEP K gave the twin production's stationary `u_star_gap`, which makes ARM A's stated justification (*"the only convention available without importing a production parameter"*) **false**. Re-defining ARM A on `res_AU_USTAR` would make the twin's NAIRU shock **the same shock as production's** — a real fidelity gain in the *comparison itself* — but it changes **what the twin is scored on** for 13 legs, and improving a score by changing the test is ruled against at P67D. ⭐ **This needs a ruling, not a default.**
4. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap` (`:2833`) where the twin's object is the analogue of `pv_i` alone. A genuine fidelity gain **and** a LIVE change with IRF consequences. ⚠ `AU_CP_GAP` is downstream of `AU_B_G`, which STEP G made live. ⛔ Does **not** unblock `alpha_s_rlong` (closed R-B3).
5. ⚠ **THE PER-BLOCK `UNPORTED` SUB-RATCHETS PENALISE UNDERSTANDING** (§2.3). Three now fail because legs moved `DEFECT → ATTRIBUTED`. Worth a ruling on whether that transition should count against a monotone-downward ratchet. ⛔ **Not re-pinned** (G7).
6. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach. **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**

---

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–23 are binding. **24–39 below.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE AND A TEXT-LEVEL SCAN CANNOT SEE IT.** §4.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING.** The five-minute reader grep belongs in every pre-registration — ⭐ **and §2.2 turns that from a caveat into an instrument.**
26. ⛔⛔⛔ **A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** A negative control must fail for a **STRUCTURAL** reason, never a numerical one.
27. ⛔⛔ **A NAME MATCH IS THE MOST EXPENSIVE MISTAKE AVAILABLE.** Assume every plausible existing name is a different object until you have read its equation. ⭐ This session: `lfp_star_gap` ≠ `lfp_gap`, one word apart.
28. ⛔⛔ **WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL**, the counterpart is the EC gap against the block's own O-target — and you must measure how well it de-trends.
29. ⛔⛔ **WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* IT, NEVER TO RELAX IT** — but only when the zero is derived from independently adjudicated zeros upstream. ⭐ Applied **in advance** three times this session (`AU_LFP_STAR_GAP`, `AU_CN_GAP`, `AU_USTAR_GAP` all take the `== 0` form).
30. ⛔⛔⛔ **RULE 2 IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.**
31. ⛔⛔⛔ **THE READER GRAPH MUST BE RE-MEASURED AFTER EVERY STEP THAT ADDS A READER.** A sink is a property of a graph and a port changes the graph.
32. ⛔⛔ **A GATE ROW RAISED OFF AN INFERENCE IS NOT EVIDENCE.** Read the object's declaration before deferring a seam to M8. **G20 is the remaining row of this shape.**
33. ⛔⛔ **"BIT-IDENTICAL TO THE PREVIOUS RUN" IS A STALENESS SIGNAL BEFORE IT IS A FINDING** — ⭐ **including when it is the SEAL you wanted.** Verify artefact mtimes and abort counts.
34. ⛔⛔⛔ **AN ABORTED BLOCK LEAVES FOUR GREEN TOKENS AND ONE TRUE NUMBER.** Rule 21.
35. ⛔⛔ **A JOINT-MODEL ARTEFACT DOES NOT TELL YOU WHAT A BLOCK FILE DECLARES.** An amendment was written, acted on and withdrawn in one session because two parameters visible in `consumption_joint.mod` are declared in **`fiscal.mod`**. A block compiles against its own `.mod`.
36. ⛔⛔ **A REPORT LINE CAN ASSERT A PROVENANCE THAT DOES NOT EXIST.** A block report printed `au_c_dsr <- production au_c_dsr`; production has no such parameter. **Read the artefact your code writes, not just the code.**
37. ⛔⛔⛔ **KNOWING A TRAP IS NOT APPLYING IT.** Trap 22 was written into a driver and then hit **three more times in the same session**, twice aborting a block. Put the code-line strip in the control the first time.
38. ⛔⛔ **NEW — A `×100` AGAINST A `÷100` AT AN IDENTICAL COEFFICIENT IS NOT AUTOMATICALLY A SEAM.** It was correct in `dln_pcom`, and the check was two lines of construction-reading. **Read the declaration before raising a 100×** — G21 stood two weeks on exactly this shape.
40. ⛔⛔ **NEW — A COUNT-BASED CONTROL ENCODES A FILE'S LAYOUT, NOT THE CLAIM YOU ARE MAKING.** STEP L1's C6 asserted `count(AU_DLN_LFP_STAR) == 2` and **aborted the block on a correct port**: the true unwired count is THREE (declaration, `[name=]` tag, LHS). ⭐ **The fix was not to re-number it but to make it STRUCTURAL** — every code line mentioning the name must be one of the three shapes an unwired port has. A reformat cannot break that and a wiring cannot slip past it. **Rule 26 has a corollary: if you find yourself hardcoding a bookkeeping count, ask what the control actually claims.**
41. ⭑⭑ **NEW — AN ABSENCE CLAIM CAN BE FALSE BECAUSE THE OBJECT IS *ALREADY LIVE*.** The FIFTH dissolved absence claim, `tau_CIT_gap`: pinned as a `DATA:` blocker, its production law is `rho*lag + alpha_tau*yhat_au(-1) + eps` with **no data**, its two siblings were already ported at the same `alpha_tau` — and **`AU_TAU_CIT_GAP` had been live in `fiscal.mod` since STEP E** at production's exact coefficients. ⇒ **Before scoping a blocker, grep the twin for the object as well as reading production's equation.** What was actually missing was **belief-core membership** (0.49 % of `ib_nm`'s |h|), a different question with a different owner.

39. ⛔⛔⛔ **NEW — WHEN PRODUCTION AND THE TWIN WRITE A CHANNEL IN DIFFERENT FORMS, MEASURE WHETHER THE FORMS ARE EQUIVALENT BEFORE DECIDING WHICH IS THE GAP.** Production's linearised `dln_emprate` and the twin's exact `log(1−u/100)` differ by 6.65e-10 — the "obvious" fidelity fix would have made the twin *worse* twice over (§2.5).

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ **No change to `shock_defs.m`
or the parity harness's shock definitions without a ruling** (G26). ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`,
`theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **check the proposed test CAN move
before you pre-register it, and RUN a negative control's count before you write its number down**
(rule 26).
**Record a kill as fully as a landing**, and **amend a mis-specified clause the moment you find it —
before the result, in the document, saying why.** ⭐ This session wrote four amendments across three
pre-registrations and **withdrew one of them outright**; that is the standard.
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself — WITHDRAW IT IN
THE RECORD.** ⭐ Two of this session's five steps refuted a claim in the driver that had been written
hours earlier by the same author.
⭑ **Commit at every landable step.** ⛔ **The human commits — do not commit, push, branch or stash
unless asked.** ⛔ **THE TREE IS ALREADY DIRTY WITH FIVE SEALED, PASSING STEPS — raise that before
adding a sixth.**
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
