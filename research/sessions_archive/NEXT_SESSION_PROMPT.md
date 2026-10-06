# ⛔⛔⛔ SUPERSEDED — DO NOT IMPLEMENT THIS FILE

**Replaced by `research/sessions_archive/NEW_SESSION_PROMPT.md` (2026-08-29).** This driver was written before STEPS
G2, 8a, I, J and K and then patched five times inside one session; its §0 state table, its row lists
and its batch ordering are all stale, and §3.1's recommended first batch was **measured wrong on
value** (it is almost entirely inert — see the successor's §2.2).

⭐ **Kept, not deleted, because it is the record of what those five steps were decided against** —
and because two of them refuted claims written in this file hours earlier by the same author, which
is worth being able to read back. **Everything below is history.**

---

# ⛔⛔ NEXT SESSION — **THE TEN *USEFUL* ONE-HOP ROWS, THEN STAGE 8b.** NOTHING IN HERE BLOCKS ON A RULING.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 285 (aux 64) | orig_endo 221 | exo 105 | param 648`, `mod_sha1 571953893316` | repo-head: e4cc5365 + DIRTY (STEP G2 + 8a + I + J + K uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/sessions_archive/NEXT_SESSION_PROMPT.md"*

Successor to **STEP G2 + STAGE 8a + STEPS I, J, K**. ⛔ **THE TREE IS DIRTY AND SEALED FOUR TIMES
OVER** — eight full batteries in four sealed pairs (`S7I4`/`S7I5`, `S7J6`/`S7J7`, `S7K2`/`S7K3`,
`S7L2`/`S7L3`), each pair's token blocks differing only in the tag. The human commits; **nothing in this session's work is committed**. `WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`,
`WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 and `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` remain
live, with the corrections in §2 below.

⛔ **READ §5 BEFORE TOUCHING ANYTHING** and **§3.0 before scoping anything.** Rules 21–23 and traps
34–36 are new and each was paid for this session.

---

## §0.5 ⚖ THE GATES — **EVERY ONE HAS A PRE-AUTHORISED DEFAULT. DO NOT STOP FOR ANY OF THEM.**

| # | question | ⭑ **TAKE THIS AND KEEP GOING** |
|---|---|---|
| **G19** ⚖ | BIND or DISCLOSE? | ⭑ **DISCLOSE — and it is now largely MOOT.** STEP G moved `TOTALGAP` 99→100 and `INSIDE` 12→11; **STEP G2 moved BOTH BACK TO THEIR PINS.** What remains are three per-block sub-ratchets (§2.2), which are an **accounting seam, not a regression**. |
| **G24** ⚖ | Can `beta_ct` be re-tried? | ⭑ **NO — still OPEN, still refused.** ⭐ But STEP G2 measured something that sharpens it: **the same state through the HOST as a DIFFERENCE is stable** where through the TARGET as a LEVEL it was explosive (§2.1). Re-try only when STAGE 8a's *pv chain* work replaces `pv_yh`. |
| **G10** ⚖ | `COVERAGE = 100 %` unreachable as written. | ⭑ **Report separately, as now.** ⚠ **There are now FIVE classes** — PORT, SUBST, PARTIAL, DDFORM and **MINT**. The question is unchanged; the arithmetic is not. |
| **G20** ⚖ | `tau_GST_gap`'s unit class. | ⭑ **PORT VERBATIM AND DISCLOSE.** M8. ⚠ **Still the last row of G21's shape** — spend ten minutes reading the declaration before deferring it again (trap 32). |
| **G23** ⚖ | The one-lag seam in the live consumption target. | ⭑ **DO NOT FIX INSIDE A PORT STEP.** Unchanged. |

⭐ **ANSWERED, DO NOT RE-OPEN:** **G25 — LANDED.** `ln_c_level`'s `PORT` line is now TRUE and the ⛔
indictment above it is **deleted**. **G22** — answered last session. **G21** — WITHDRAWN.

---

## §0 STATE — verify every line. **A driver in this series has been stale on arrival every single time.**

| | value | how to re-verify |
|---|---|---|
| repo head | **`e4cc5365`, tree DIRTY** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 285 (aux 64) | orig_endo 221 | exo 105 | param 648`, `mod_sha1 571953893316` | `build_joint` count line |
| Check C | **COVERAGE 103/377 = 27.3 %**; SUBST 19, PARTIAL 55, DDFORM 13, **MINT 11 + MINT-PARTIAL 1**, **UNADJUDICATED 175** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | ⭐ `TOTALGAP` **99 (AT pin)**, `INSIDE` **12 (AT pin)**, DEFECT **33**, UNPORTED **66** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** (`S4:hpac_structural`; `S4:beta_ct` **by design**); `Z`(**36**, was 40)/`U`/`W` FAIL | the sweep in §5 |
| production guards | Checks **E/I/J/M/N/P**, appendix B and 4.8 **PASS** | untouched; re-run only if you touch `dynare/` |

⭐ **`documentation/rdp/sections/S02_overview.tex` IS CURRENT, AND FOR THE SECOND CONSECUTIVE STEP
IT WAS FIXED IN THE SAME COMMIT THAT MADE IT STALE.** **Keep that streak.** ⚠ The two steps sprang
opposite halves of the same trap and the contrast is the lesson: **`orig_endo` moves when an AUTHOR
adds an equation; `aux` moves when the PREPROCESSOR needs a lag deeper than one already present.**
STEP G2 added 0 equations and 1 aux (`AU_TR_H_REAL_GAP(-2)`); STEP I added 5 equations and 0 aux
(`AU_DLN_N2(-1)` minted none — that lag already existed).

---

## §1 ⭐ THE PLAN — ordered

| # | step | rows | batteries | why here |
|---|---|---|---|---|
| **1** | ⭐⭐⭐ **THE EIGHT REMAINING *USEFUL* ONE-HOP ROWS** — one pre-registration each | **8** | 1 each | each is a LIVE wiring change and must be scored, not batched; §3.1 |
| **1b** | **THE 24 INERT ONE-HOP ROWS** — batched by block | **24** | 1 per 4–6 | pure COVERAGE at zero IRF risk; take them when MATLAB is otherwise idle |
| **2** | **STAGE 8b** — the quasi-industries | ~40 | 3–5 | `ln_N_nmk` is the best-evidenced row in the programme |
| **3** | **STAGE 8c** — nominal shares + tilt satellites | 24 | 1 | mostly reporting-only; port last within 8 |
| **4** | **STAGE 8d** — documentation and guard debt (U, W, I, X) | — | 0–1 | ⛔ **ONE JOB, not four** |
| **5** | **STAGE 8e** — the sweep, then the M7 driver | — | 2 | full battery **twice**, re-freeze the parity record |
| **6** | **STAGE 6** — trade | 36 (2 portable) | 1 | expected mostly `BLOCKED`; last for that reason |

⭐ **STAGE 8a AND STEP I ARE DONE.** 8a cost no MATLAB and removed the four belief-VAR rows from the
closure; STEP I landed five INERT rows (COVERAGE 94 → 99) at **literally zero IRF cost** — 0 of 136
legs changed verdict and **not one twin value or peak quarter moved at all**.
⭐ **AND THE FIVE UNBLOCKED THREE MORE**: `i_LB_firms` and `i_BBB` entered the closure (the corporate
credit chain, as predicted), and `dln_lfp_star` became **USEFUL** because `lfp_star_gap` landed. The
closure is now **38 rows: 10 USEFUL, 24 INERT, 4 traps.**

---

## §2 ⛔⛔ MEASURED CORRECTIONS — read before re-scoping anything

### 2.1 ⭐⭐⭐ THE SAME STATE THROUGH TWO DOORS GIVES TWO ANSWERS. **THIS IS THE SESSION'S BEST FINDING.**

STEP G refused `beta_ct` as explosive (consumption **−27.64 % @Q60**, `tot_parking` failing to
solve) and blamed the fiscal loop `consumption → b_H/b_G → tau_G → tr_H → consumption`.
**STEP G2 wired the SAME state `AU_TR_H_REAL_GAP` into the SAME block and it is stable.**

| | STEP G `beta_ct` | STEP G2's transfers leg |
|---|---|---|
| enters | the **TARGET** `c_hat` | the **HOST** `ln_c_level` |
| as | a **LEVEL** `(-1)` | a **FIRST DIFFERENCE** `(-1) − (-2)` |
| result | ⛔ TIER 1 MISS, explosive | ✅ TIER 1 PASS, every wall |

⭐ **A level entering an error-correction TARGET displaces the attractor permanently; the same
state's first difference in the HOST is a transient.** ⇒ STEP G's mechanism was right, and the
twin's instability is **specific to the level form** — a sharper statement than *"the twin cannot
carry production's coefficient"*. ⛔ **It does NOT reopen G24.**

### 2.2 ⚠ `TOTALGAP` AND THE PER-BLOCK SUB-RATCHETS DISAGREE **BY CONSTRUCTION**, AND THE DISAGREEMENT IS INFORMATIVE

`TOTALGAP` fell 100 → 99 while `unported:employment` (15→16) and `unported:wages` (5→6) **rose**.
Both are correct. A leg moving `DEFECT → ATTRIBUTED(unported:X)` **raises X's count while improving
our understanding of the leg**; `TOTALGAP` counts both buckets and is invariant to that move. So a
falling `TOTALGAP` with rising sub-ratchets means legs were **explained**, and the one-leg fall is a
leg that genuinely **left** the gap (`eps_pop_bar/dwelling_investment_pct` → `INSIDE`).
⛔ **The three failing sub-ratchets are LEFT UNRE-PINNED (G7).** Do not "fix" them by re-pinning.

### 2.3 ⛔⛔ A STANDING RULE IS MISFILED, AND IT COST A BATTERY-EQUIVALENT

§5 rule 12 — *write a difference as TWO ADDITIVE REGRESSORS sharing one parameter* — is recorded as
a **`dyn_ols`** convention. **It is a Dynare PAC-HOST GRAMMAR CONSTRAINT.** Measured (run `S7I1`):
the PAC additive-part parser accepts each non-EC term ONLY as **`<one parameter>*<one variable>`**.
**Rejected:** parameter products `p1*p2*A`, division `p*A/100`, parenthesised differences `p*(A−B)`.
Error: `Unsupported expression in PAC equation`. ⭐ The `dyn_ols` framing makes the rule look
inapplicable to a block that does not estimate its host — which is exactly the block it bit.

### 2.4 ⭐ `check_coverage.py` NOW WARNS ABOUT ITS OWN `PORTABLE NOW`
Last driver's §2.5 said the headline is 5× too low. That is now **printed by the guard itself**, in
both `check_coverage.py` and `make_coverage_inventory.py`. Scope from §3.1's closure, never from `9`.

### 2.5 ⭐⭐⭐ STEP I's MEASUREMENT — **THE CLOSURE'S BLIND SPOT, AND TWO ROWS IT MIS-SCOPES**

STEP I ported five INERT rows and **0 of 136 legs changed verdict — not one twin value or peak
quarter moved at all** — while `mod_sha1` and the dimensions both changed, proving the battery ran on
the changed model. ⭐ **A predicted nothing, verified.** Taking inert rows first has a payoff the
useful ones cannot offer: **it makes "no leg moves" a falsifiable prediction with a kill clause.** A
useful row moving legs says nothing about whether it moved them *correctly*; an inert row moving
*any* leg would have refuted the reader test outright.

⛔ **TWO ROWS THE CLOSURE OFFERS THAT MUST NOT BE TAKEN AS CHEAP:**

1. ⛔⛔ **`u_star_gap` `:2714` IS HALF OF THE DOCUMENTED D1 "CIRCULAR NAIRU" DEBT.**
   `shock_battery.m:169` states it: *"production's `u_star_gap` is AR(rho_ustar = 0.97) and
   STATIONARY; the twin's `AU_UBAR` is an exogenous LEVEL with no law at all. ARM B measures the size
   of that mismatch."* Porting it touches **13 `eps_ustar` equivalence legs** and **both arms of the
   shock battery's NAIRU definition** (`shock_defs.m:34/37`). ⭐ **It is the single most valuable row
   in the closure and it needs its own pre-registration**, including what happens to ARM A, whose
   whole definition is *"the twin's own convention for an exogenous level, and the only one available
   without importing a production parameter"* — a sentence this port makes false.
2. ⚠ **`dln_h_star` SHOWS THAT "USEFUL" DOES NOT MEAN "WIRE IT".** STEP I ported the equation and
   **deliberately did not wire it**: its production reader `ln_N_eff` maps to `AU_ELS_L`, which
   exists, but `AU_ELS_L = log(1-AU_UBAR/100) + AU_EFF_L + AU_LSUP_L` and **`AU_LSUP_L` is already
   trend labour supply in HOURS** — wiring would double-count. **Read the twin consumer's equation
   before assuming the wiring is the port.**

### 2.6 ⭐⭐⭐ STEP J — **A `DATA blocker` THAT WAS NOT ONE, AND A 100× THAT WAS NOT ONE EITHER**

1. ⛔⛔ **`coverage_map_pin.txt` held `dln_pcom` at `PARTIAL` on *"no `cn_gap` series — a DATA
   blocker"*. Production's own equation refutes it in one line:** `cn_gap = rho_cn*cn_gap(-1) +
   eps_cn` with SS = 0 (`:3088`, `:3598`) — a pure AR(1) leaf with **exactly two drivers, its lag and
   `eps_cn`, and no data at all.** ⭐ Same class as `b_yhat_nmk_gap`'s withdrawn `BLOCKED` row: a
   verdict reasoned from what the object's **name** suggests it needs, not from the equation the
   model writes. **Landing it took `dln_pcom` PARTIAL → PORT as well — two rows for one edit.**
   ⇒ **CHECK EVERY REMAINING `DATA`-BLOCKED ROW THE SAME WAY.** This is the fourth absence claim in
   this programme dissolved by reading the equation.
2. ⭐ **A ×100 against a ÷100 at an identical coefficient is NOT automatically a seam.** Production
   writes `b_us_pcom*(100*yhat_us)`; the twin writes `au_b_us_pcom*AU_YHAT_US/100` at the same
   `0.2895`. It is **correct**: `AU_DPCOM = diff(AU_PCOM_L)` is FRACTION (`build_dbase.m:869`) where
   `dln_pcom` is %/q, and `belief_core_eqns.inc:77` confirms it independently by writing
   `100*AU_DPCOM(-1)`. **Read the construction before raising a 100×** — trap 32, and G21 stood two
   weeks on exactly this shape.
3. ⚠⚠ **A LATENT DIVERGENCE IS RECORDED AND NOT FIXED.** `mining.mod` does **not** include the belief
   core; it carries ONE `AU_DPCOM` that is **both** the live law **and** an `eqtags` member of
   `esat_mining`. It already carries a US leg production's pure-AR(1) `var_dln_pcom` does not, and
   Check B still reads `ib_m` 100 % **only because the companion matrix spans member states, so a
   NON-MEMBER regressor contributes nothing to the mint.** ⛔ **The day `AU_YHAT_US` becomes a member
   of this companion, the twin's mint silently gains a leg production's lacks.** Any step that
   touches `esat_mining`'s eqtags must read this first.

### 2.7 ⭐⭐⭐ STEP K — **D1 WAS HALF-DIAGNOSED, AND THE OTHER HALF INVERTS THE FIX**

`shock_battery.m:169` recorded the NAIRU debt as *"production's `u_star_gap` is AR(0.97) and
STATIONARY; the twin's `AU_UBAR` is an exogenous LEVEL with no law at all."* True, and **half** the
story.

⭐⭐ **Production's NAIRU reaches activity through exactly one channel —
`dln_emprate = −(Δu_star_gap)/(100 − u_star_ss)` (`:2717`) — and the twin's `log(1 − AU_UBAR/100)`
IS that channel.** Measured (control U3, computed in `supply.m`, not asserted): the exact derivative
and production's linearised constant differ by **6.65e-10** relative. **Production linearises the
log; the twin takes the exact one.**

⇒ ⛔ **THE TRANSMISSION WAS NEVER THE GAP; THE PROCESS WAS — and the obvious fix would have been
wrong twice.** *"Replace the twin's level form with production's growth form"* would have **discarded
a measured data trend** AND **swapped an exact log for a linearisation**, in the name of fidelity.
What landed instead is **additive**: `AU_UBAR_EFF = AU_UBAR + AU_USTAR_GAP`, one definition read by
all three NAIRU consumers, gap identically zero on history.

⛔⛔ **THE SHOCK ARMS ARE STILL UNCHANGED, DELIBERATELY.** `shock_defs.m:34/37` shock `AU_UBAR` as a
permanent level (ARM A) and its 0.97 decay (ARM B). **ARM A's stated justification is now false** —
*"the only convention available without importing a production parameter"* — but changing the arms
changes **what the twin is scored on** for 13 `eps_ustar` legs, and improving a score by changing the
test is ruled against at P67D. ⇒ **THIS IS THE NEXT NAIRU STEP AND IT NEEDS THE PRINCIPAL SIGHTED:**
re-define ARM A on `res_AU_USTAR`, measure the mismatch ARM B was standing in for, and score it.
⛔ The **circularity** half of D1 is untouched and cannot be fixed in the twin — it is
*"production's defect as much as the twin's"*.

⚠ **AND CHECK T CAUGHT A PREMISE THE EDIT INVALIDATED, INCLUDING ONE IN THE PARITY HARNESS.**
Three standing comments called `AU_ELS_L`/`AU_NSTAR_L` *"exogenous"*; they now reach an endogenous
state. `phase_attribution.m` justified `dns == 0` on that exogeneity — **the harness is unaffected
only because its author computed `dns` explicitly anyway**, writing *"a term dropped for being zero
in THIS experiment is a term nobody checks in the next."* ⭐ **That is the single best-vindicated
sentence in this codebase.** All three corrected; four detections pinned `SUPERSEDED`.

---

## §3 THE WORK

### 3.0 ⛔⛔⛔ THE PRE-FLIGHT — now FIVE items. All five have cost this programme real time.

1. **READ THE COEFFICIENT, NOT THE TEXT.** `python3 dynare/aux/model_facts.py <param>`. Six measured
   cases, both directions (§4).
2. **COUNT READERS *NOW*.** `grep -c` in `dd_twin/model/consumption_joint.mod`. ⭐ **STEP G2's own
   pre-registration got this wrong for `AU_TR_H_REAL_GAP` three hours after trap 31 was written
   about that same state** — STEP G had just added a reader. A port changes the graph.
3. **CHECK SUBSTRING SHADOWING IN BOTH DIRECTIONS** against `twin_model_object.json` before typing a
   name. ⭐ STEP G2 rejected **two** candidate names this way before any compile.
4. **PER-LEG SWITCH FROM THE START** if the step wires more than one leg. `AUSPAC_S7G_OFF` and
   `AUSPAC_S7G2_OFF` in `consumption.m` are the two working precedents.
5. ⭐ **NEW — IF THE EQUATION IS A PAC HOST, WRITE EVERY NEW TERM AS `param*var`.** §2.3. And if a
   coefficient needs a `/100` or a product, **fold it in the `.m` by READING production**, print the
   inputs beside the folded value in the block report, and assert the fold equals them.

### 3.1 ⭐⭐⭐ STEP 1 — **THE TEN USEFUL ROWS.** The closure is 38; the ORDER is what matters.

⛔⛔⛔ **THE ONE-HOP CLOSURE ANSWERS "IS IT PORTABLE", NEVER "IS IT USEFUL", AND THOSE ARE DIFFERENT
QUESTIONS.** Applying trap 25's reader test — *does an equation that exists in the twin **today** read
this row?* — splits the 34 non-trap rows into **10 USEFUL** and **24 INERT ON ARRIVAL**. STEP I
measured this and it **refuted the previous driver's own batch ordering**, which recommended starting
with a batch that is almost entirely inert. Reproduce it before scoping:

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
separate decision with IRF consequences — see `dln_h_star` in §2.5.

**THE EIGHT REMAINING USEFUL ROWS — one pre-registration each, scored on the legs they move:**
⭐ `u_star_gap` `:2714` **LANDED at STEP K** — see §2.7. `dln_c` is now the most-read row left.
⭐ `cn_gap` `:3088` was the tenth and **LANDED at STEP J** — see §2.6.

| production | `:line` | live twin readers | note |
|---|---|---|---|
| `pQ_level_nm_cyc` | `:2220` | `AU_PQ`, `AU_X_O` | ⚠ check against the **spine** block (§3.2) first |
| `dln_c` | `:2353` | `AU_B_H`, `AU_IAD`, `AU_IAD_E`, `AU_Q_NM_DEM_L`, `AU_XDD`, `AU_YHAT_DOM` | ⭐ **the most-read row in the closure**; the `(dln_c − g_c)` cancellation that refuted G21 |
| `dln_k` | `:2366` | `AU_K` | |
| `ln_QN_cyc` | `:2371` | `AU_HH_TARGET` | reaches the consumption target |
| `cf_ibm_gap` | `:2387` | `AU_IB_M_O` | |
| `ln_IB_star` | `:2593` | `AU_IB` | |
| `dln_lfp_star` | `:2723` | `AU_ELS_L`, `AU_NSTAR_L` | ⭐ **NEW — unblocked by STEP I's `lfp_star_gap`** |
| `x_gap` | `:2964` | `AU_X` | |

**THE 24 INERT ROWS — batch them by block, one battery per 4–6, when MATLAB is otherwise idle:**
`def_p_IB_star_level` `def_p_IH_star_level` `ln_K_m` `pi_w_m` `pi_w_nmk` `ln_pot_trend`
`ln_nmk_resid` `ln_K_dw` `dln_y_star_dw_rep` `ln_P_star` `pcm_f_level` `dln_G_rep` `g_dem_gap`
`p_oil_usd_level` `p_fuel_usd_level` `rp_k` `i_LB_firms` `i_BBB` `ln_MN` `ln_IBN` `ln_IHN`
`ln_d_iad_e` `sup_rec_E` `yhat_nonfarm`

⭐ **`i_LB_firms` and `i_BBB` ARE NEW — STEP I's two spreads unblocked them.** ⛔ **They will land
`PARTIAL`, not `PORT`**: both read the `i_10y` **LEVEL**, the closed R-B3 ruling. Scope them that way
from the start.
⛔ **`ln_pot_trend` / `ln_nmk_resid` STILL BELONG TO STAGE 8b**, and the reason is a unit class, not a
dependency: production's `g_y = 0.75` is **%/q** (`supply.mod:342`) while the twin's log-levels are
**plain logs** (`supply.mod:503`). **Their only readers are 8b's quasi-industries, so there is nothing
to check a 100× choice against until 8b lands.** Choosing blind manufactures exactly the seam that
cost eight factors at STEP G4.
⛔ **`rp_k` is spine-blocked and R-B3-blocked** (§3.2) — it will be `PARTIAL` too.

⛔ **FOUR TRAPS REMAIN IN THE CLOSURE:**
- `dln_lambdaN` `:2673` / `ln_lambdaN_LR` `:2667` — **add SUBST, not COVERAGE.** The twin's
  `AU_PROD_TR` is *measured trend labour productivity*; production's is *labour-augmenting technical
  progress*. Porting re-litigates a settled substitution.
- `dln_pop_bar` `:3333` — **already correctly present** (§1.-199), pinned with a proof from both files.
- `dln_wdr` `:2956` — **already REFUSED as a coverage row** (Check C S2, §1.-190).

### 3.2 ⛔ WHAT STAYS BLOCKED — do not re-open

| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (74.94 %) | `uc_k`, `rp_k`, `cg_k`, `uc_k_gap`, `dln_uc_k` | ⛔ **CLOSED RULING** (R-B3); `PARTIAL` permanently |
| `pv_yh` / `pv_r_lh_gap` | `dln_c_star_bar`, `ln_C_star`, `ln_C`, `dln_ih_star_bar`; and `c_hat` stays `PARTIAL` | **the pv chain** — ⭐ **STAGE 8a did NOT touch this.** 8a adjudicated the belief VAR's *coverage rows*; the twin's collapsed 7-state pv reduced form is a **separate, still-open** substitution and is one of the two named reasons `beta_ct` could not be carried. |
| `pQ_level_nm` / `p_IB_level` + seven absent deflator LEVELs | `rp_k`, `pi_c` | ⛔ **spine-blocked** (§1.-193) |

### 3.3 STEPS 2–6 — read `M6_STAGES_6_TO_8.md` §3.2/§3.3, **and last driver's §2.3 before trusting its 8d table** (it quotes dead numbers).

⭐⭐⭐ **`ln_N_nmk` IS THE BEST-EVIDENCED ROW IN THE REMAINING PROGRAMME** (§1.-192). Production's
`ln_n_level` (`:2196`) is a four-sector composite whose non-market leg carries `share_n_nmk = 0.31`.
The twin's aggregate employment host has no non-market leg, and that is the **measured** reason a
spending increase RAISES unemployment in the twin (`eps_g/unemployment_*`: certified −0.385, twin
+0.142). ⛔ **G12 still holds — expect Tier C `BLOCKED`** — land Tier A/B and score it on those legs.
⚠ **STEP G2 moved both of those legs from `DEFECT` to `ATTRIBUTED(unported:employment)`**, so the
attribution now names the block this row would fix. That is corroboration, not a result.

**8d is ONE JOB, not four.** ⛔ **Re-freeze Check W's parity record only with an adjudication of all
three regressions** (`pf_monetary_irf`, `tot_parking`, `PF BATTERY: ABORTED`) — STEPS E, F, H, G and
now G2 have each confirmed the three unchanged and added none. **Five consecutive confirmations is
itself the argument for adjudicating them.**

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS, MEASURED SIX TIMES — READ BEFORE SCOPING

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

---

## §5 ⛔ HOW TO RUN

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~22 min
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
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first and check the after-image's mtime beats the run's **start time**.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** Evidence only if **newer than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **`pgrep -x MATLAB_maca64` IS NOT A "IS IT FINISHED" TEST** — `run_step.sh` launches MATLAB **seven times sequentially**. **FRESH TAG per launch.**
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. ⭐ **`consumption` is the exception**: `consumption.m` loads the COLD `dbase.mat`, so its block check is genuinely cold.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps and adjudication are MATLAB-free and belong **off** the critical path. ⭐ STEP G2 built all of STAGE 8a inside a running battery.
7. ⭑ **Judge by report tokens, not exit codes** — and **diff the whole token block against the previous run's `.done`**. ⭐ That diff isolated STEP G2's entire IRF cost to **one line**.
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every stage boundary.** Two token blocks differing only in the tag is the **seal** — ⚠ **and verify the second run's artefact mtimes, or the seal is indistinguishable from an echo** (trap 33).
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`.** Build histories **ABOVE every `dyn_ols` call** in that file.
12. ⛔⛔ **WRITE A DIFFERENCE AS TWO ADDITIVE REGRESSORS SHARING ONE PARAMETER — AND THIS IS A PAC-HOST GRAMMAR CONSTRAINT, NOT A `dyn_ols` ONE.** §2.3.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** Verify a launch by its **artefact**.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** §4.
15. ⛔⛔ **THE PORTABILITY CLOSURE NEEDS THREE CORRECTIONS:** (a) collapse SCCs first; (b) measure twin availability for **NON-SHOCK** exogenous names only; (c) **normalise underscores**. §3.1 has the code.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`.
17. ⛔⛔⛔ **A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.**
18. ⛔⛔⛔ **A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY.** The two files are **TWO ENCODINGS OF ONE EQUATION SET.** `fiscal.m`'s E1/E1b and `consumption.m`'s D4 are the two precedents — write the equivalent for any block you touch.
19. ⛔⛔⛔ **RULE 2's REAL FAILURE MODE IS A PROBE THAT ABORTS *AFTER* THE BLOCK HAS WRITTEN ITS ARTEFACTS.** Compute a control's quantities **outside** any switch that can disable it.
20. ⛔⛔⛔ **A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT CAN BE EXPLOSIVE IN THE TWIN, AND ONLY A PER-LEG PROBE TELLS YOU WHICH LEG.** Use `run_pilot` alone (~3 min) as the probe; the battery is not the diagnostic tool.
21. ⛔⛔⛔ **THE ABORT COUNTER IS LINE 2 OF THE BLOCK-CHECK SUMMARY, AND IT IS THE ONLY LINE THAT CANNOT LIE.** `run_block_check.sh` prints `grep -c "BLOCK ABORTED\|JOINT ABORTED"` **before** the report tokens. When a block aborts, the report token is the **previous** run's and Check B rescores the **previous** wiring, so four green lines sit under one true `:1`. **Read line 2 first, every time.**
22. ⭑⭑ **NEW — A CONTROL MUST BE MEASURED ON CODE, NOT ON THE PROSE THAT DESCRIBES IT.** STEP G2's D4 counted `diff(` across a whole `.mod` and fired on **eighteen comment occurrences explaining why the legs are not written with `diff()`**. Strip comment lines before counting anything in a source file.
23. ⭑⭑ **A COUNT IN A STANDING COMMENT IS A CLAIM AND DECAYS LIKE ANY OTHER.** *"This host already carries two `diff()`"* was **false** — the LHS `diff(log(...))` is one and had never been counted. Re-measure a count before you assert on it.
24. ⛔⛔⛔ **NEW — A MATLAB ANONYMOUS FUNCTION CAPTURES ITS WORKSPACE BY VALUE.** `financial.m` reused STEP H's helper `h7s = @(nm) std(dbase.(nm)...)` on two series added ~60 lines later and aborted with `dseries::subsref: Unknown public method` **on names demonstrably present in `dbase`**. A closure is a SNAPSHOT, not a reference — a helper defined near the top of a block file cannot see anything a later step adds.
25. ⭑⭑ **NEW — MEASURE USEFULNESS, NOT JUST PORTABILITY, BEFORE ORDERING A TRANCHE.** §3.1's reader test. And take INERT rows *deliberately* when you want a step whose acceptance test is falsifiable.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — **none of these blocks this session**

1. **G19 / G24 / G10 / G20 / G23** — see §0.5. All have defaults.
2. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY** — three unattributed regressions, now confirmed unchanged for a **fifth** consecutive step (STAGE 8d).
3. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap` (`:2833`) where the twin's object is the analogue of `pv_i` alone. A genuine fidelity gain **and** a LIVE change with IRF consequences. ⚠ `AU_CP_GAP` is downstream of `AU_B_G`, which STEP G made live. ⛔ Does **not** unblock `alpha_s_rlong` (closed R-B3).
4. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach. **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**
5. ⚠ **THE PER-BLOCK `UNPORTED` SUB-RATCHETS PENALISE UNDERSTANDING** (§2.2). Three now fail because legs moved `DEFECT → ATTRIBUTED`. Worth a ruling on whether that transition should count against a monotone-downward ratchet at all. ⛔ **Not re-pinned** (G7).

---

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–33 are binding. **34–36 are new.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE AND A TEXT-LEVEL SCAN CANNOT SEE IT.** §4.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING.** The five-minute reader grep belongs in every pre-registration.
26. ⛔⛔⛔ **A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** A negative control must fail for a **STRUCTURAL** reason, never a numerical one.
27. ⛔⛔ **A NAME MATCH IS THE MOST EXPENSIVE MISTAKE AVAILABLE.** Assume every plausible existing name is a different object until you have read its equation.
28. ⛔⛔ **WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL**, the counterpart is the EC gap against the block's own O-target — and you must measure how well it de-trends.
29. ⛔⛔ **WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* IT, NEVER TO RELAX IT** — but only when the zero is derived from independently adjudicated zeros upstream.
30. ⛔⛔⛔ **RULE 2 IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.**
31. ⛔⛔⛔ **THE READER GRAPH MUST BE RE-MEASURED AFTER EVERY STEP THAT ADDS A READER.** ⭐ **STEP G2's own pre-registration broke this trap three hours after it was written, for the same state (`AU_TR_H_REAL_GAP`) and the same cause.** A sink is a property of a graph and a port changes the graph.
32. ⛔⛔ **A GATE ROW RAISED OFF AN INFERENCE IS NOT EVIDENCE.** Before deferring a seam to M8, spend five minutes reading the object's declaration. **G20 is the remaining row of this shape.**
33. ⛔⛔ **"BIT-IDENTICAL TO THE PREVIOUS RUN" IS A STALENESS SIGNAL BEFORE IT IS A FINDING** — ⭐ **including when it is the SEAL you wanted.** Verify artefact mtimes and abort counts before calling token equality evidence.
34. ⛔⛔⛔ **NEW — AN ABORTED BLOCK LEAVES FOUR GREEN TOKENS AND ONE TRUE NUMBER.** Rule 21. STEP G2's first run printed `CONSUMPTION BLOCK: PORTED + MINTED`, `CHECK B: PASS`, `MEAN(LIVE) 100.0 %` and a compiled joint model — **all from the previous run** — over a preprocessor rejection.
35. ⛔⛔ **NEW — A JOINT-MODEL ARTEFACT DOES NOT TELL YOU WHAT A BLOCK FILE DECLARES.** An amendment was written, acted on and withdrawn in one session because `au_w_sav_t`/`au_w_sav_l` are visible in `consumption_joint.mod` and declared in **`fiscal.mod`**. A block compiles against its own `.mod`, not the joint.
37. ⛔⛔⛔ **NEW — TRAP 22 WAS HIT A SECOND TIME IN THE SAME SESSION THAT WROTE IT.** `supply.m`'s control I-C3 asserts a shadowed spelling never returns to `supply.mod`; it **aborted the block on the comment explaining why that spelling was rejected**. Knowing the rule is demonstrably not the same as applying it — **strip comment lines before measuring anything in a source file, every time.**
36. ⛔⛔ **A REPORT LINE CAN ASSERT A PROVENANCE THAT DOES NOT EXIST.** A block report printed `au_c_dsr <- production au_c_dsr`; **production has no such parameter.** Caught only by reading the generated report. **Read the artefact your code writes, not just the code.**

---

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`,
`theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **and check the proposed test CAN
move before you pre-register it.**
**Record a kill as fully as a landing**, and **amend a kill clause the moment you find it
mis-specified — before the result, in the document, saying why.** ⭐ STEP G2 wrote three amendments
and **withdrew one of them**, all before the result; that is the standard.
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself — WITHDRAW IT IN
THE RECORD.**
⭑ **Commit at every landable step.** ⛔ **The human commits — do not commit, push, branch or stash
unless asked.** ⛔ **THE TREE IS ALREADY DIRTY WITH SEALED, PASSING WORK — get it committed before
adding to it.**
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
