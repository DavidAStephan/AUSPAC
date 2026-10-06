# ⛔⛔ WORKFLOW — M5 STEP E: SPEND `yhat_nm`. THE FIRST STEP THAT IS *MEANT* TO MOVE EVERY IRF.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: 48dfb77d8976 | repo-head: c005a98e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M5E_YHAT_NM_REPOINT.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT FIRST.**
Then, in `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`:
**`FINDINGS_M5_STEP_D.md`** (what was built, and the container constraint it hit),
`DECISION_RULE_M5D.md` (the pre-registration to imitate — §0 has the weight table),
`FINDINGS_M5_STEP_BC.md` (the step before, and the 100× claim withdrawn in it).

---

## §0 STATE — verify every line before trusting it

- Repo head **`c005a98e`**, tree **CLEAN**. M5 STEP B+C (§1.-186, `00289825`) and STEP D
  (§1.-187, `bb57192d`) are landed and pushed.
- Twin joint model: **`endo 196 (aux 61) | exo 67 | param 509 | mod_sha1 48dfb77d8976`**.
- Check B **MEAN(LIVE) 98.4 % / REPRODUCED 98.3 %**, **sign 32/32**.
- Check C **COVERAGE 47/377 = 12.5 %** (SUBST 12, PARTIAL 20). Check F: **2** frozen
  (`AU_G_GAP`, `AU_PI_M`), SHARE `ih` **0.91** · `pQ_nm` **0.75** · `c` **0.45**.
- `TOTALGAP` **102** (DEFECT **31** + UNPORTED **71**), `INSIDE` **9** — ⛔ **left failing for the
  principal since §1.-176 and re-pinned by nobody. Do not re-pin them as a side effect.**
- **Guards: `B/S/V/C/L/R/T/F` PASS** — ⭑ **`C` PASSES for the first time in this series** (`c005a98e`
  fixed a set-ordered 2-cycle that made its S1 unsatisfiable). `X` **2 OPEN**
  (`S3:AU_DPOP_BAR`, `S4:hpac_structural`), `U`/`W`/`Y`/`Z` FAIL — **all pre-existing.**
- ⚠ **Verify all of the above yourself.** Every driver in this series has had a §0 line stale by
  the time it was read.

---

## §1 ⭑⭑⭑ WHAT THIS STEP IS, AND WHY IT IS DIFFERENT FROM EVERY M5 STEP SO FAR

STEP A built `AU_QN_NM_L` inert. STEP B+C made it read. STEP D built `AU_YHAT_NM` inert — **at
literally zero IRF cost** (`diff_legs.py`: *"no leg changed — verdict, peak quarter or value.
IDENTICAL"*, on both passes). **STEP E spends it.**

`UP-yhat_nm` is the **largest single substitution left in the twin**. Production's LIVE `yhat_nm`
(`au_pac.mod:2278`) fills `h_pac_*_var_yhat_nm_lag_1` in **three** `pac_expectation_*` equations
(`:2127` `pac_c`, `:2207` `pac_pQ_nm`, `:2395` `pac_ib_m`). The twin fills that slot with
**`AU_Y_GAP`**, its **AGGREGATE** gap. Weight, from production's frozen literals `[stated]`:

| block | `sum\|h\|` | `h[yhat_nm]` | **share** |
|---|---:|---:|---:|
| `pQ_nm` | 0.29927 | +0.078815 | ⭑ **26.34 %** |
| `ih` | 0.25878 | +0.064574 | ⭑ **24.95 %** |
| `n_nm` | 1.07462 | +0.160350 | **14.92 %** |
| `ib_nm` | 0.12828 | +0.013740 | **10.71 %** |
| `c` | 0.18272 | +0.016344 | **8.94 %** |

⭑⭑ **And the substitute is genuinely a different series**, which the weights alone cannot tell you:
`corr(AU_YHAT_NM, AU_Y_GAP) = +0.34` (sd 0.011966 vs 0.010046). *A weight says how much a slot
matters; it does not say whether the substitute belongs in it.*

⛔ **SO THIS STEP IS EXPECTED TO MOVE EVERY IRF, AND THAT IS THE POINT.** Do **not** pre-register
IRF-neutrality. Pre-register **what moves, in which direction, and why** — and be prepared for
`TOTALGAP` to go **up**. §1.-167(1) already ruled that a tightening correctly shows as a worse
score. **A step that pays a real substitution and scores worse is still the right step; a step that
scores better by keeping a substitution is not.**

---

## §2 THE WORK — and the mechanism is already established in the twin

### 2.1 ⭑ THE REPOINT IS A ZIMIC SPLIT, AND THE TWIN ALREADY DOES ONE

**Verified `[stated]`, do not re-derive but DO re-verify:**
- `consumption_joint.mod:1591` defines `AU_Y_GAP = log(AU_YER) − AU_YSTAR_L + res_AU_Y_GAP` —
  production's LIVE `yhat_au` identity. **The belief core's own `AU_Y_GAP` law
  (`belief_core_eqns.inc:32-33`, which is production's `b_yhat_nm` law `:2075`) is NOT
  cherrypicked.** ⇒ **one twin name is doing two jobs.**
- `AU_Y_GAP` is a **companion member** in the `var_model` eqtag lists of at least
  `business_inv.mod:168`, `dwelling.mod:185`, `employment.mod:173` (and the `_design2` variants).
  **The expectation equation's state name IS the companion member name** — Dynare generates
  `…*AU_Y_GAP(-1)` from it.
- ⭑ **The precedent is `AU_YHAT_US`**, and Check X's S3 pin already describes it in full: *"the
  joint model carries the REALIZED law (cherrypicked from `mining.mod`) while the SHARED CORE
  supplies the perceived law to prices' MINT ONLY, uncherrypicked as every core equation must be."*
  **Read that pin before designing anything.**

### 2.2 ⛔⛔ THE HARD PART, AND IT IS NOT THE REPOINT ITSELF

`AU_Y_GAP` has **genuine aggregate readers that must NOT move**: `supply.mod`'s Okun
(`AU_U_GAP`), and others across `consumption`/`prices`/`business_inv`/`employment`/`dwelling`
(9–23 occurrences per block). ⛔ **A global rename would be a category error.** The split must be
**inside the belief/companion layer only**, leaving every live aggregate reader on `AU_Y_GAP`.
⭑ **Enumerate every `AU_Y_GAP` reader and adjudicate it one at a time against what production's
counterpart equation actually reads.** That enumeration *is* most of the step.

### 2.3 ⭑⭑⭑ A SECOND REPOINT IS AVAILABLE — AND IT POINTS AT A **DIFFERENT** OBJECT

`au_pac.mod:3008`, production's import ECM:
```
ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_pne*(...) + chi_m_cyc*(yhat_nm_dem(-1)/w_qn_nm);
```
The twin's `imports.mod` reads **`chi_m_cyc_w*AU_Y_GAP`** with `chi_m_cyc_w = 0.857633`
= `chi_m_cyc/w_qn_nm` = `0.5/0.583` `[stated]`. ⇒ **the coefficient fold is right and the OBJECT is
wrong** — and the right object is **`AU_YHAT_NM_DEM`** (STEP B+C's), *not* `AU_YHAT_NM`.
⚠ **Also note production takes it at `(-1)`; the twin reads it contemporaneously.**

⛔⛔ **THE TWO REPOINTS TARGET DIFFERENT OBJECTS AND CONFUSING THEM WOULD BE THIS PROJECT'S
SIGNATURE ERROR:** the h-slot wants **`yhat_nm`** (`:2278`, the *damped proxy*), the import ECM
wants **`yhat_nm_dem`** (`:3156`, the *demand gap*). They are different equations with different
laws. ⭑ **Consider landing them as SEPARATE sub-steps** so each has its own attribution — the
import one is small and isolated, the h-slot one moves everything.

### 2.4 ⚠ CHECK B WILL NEED ITS STATE MAP UPDATED, AND THAT IS NOT A FORMALITY
`check_belief_fidelity.py` maps the twin's `AU_Y_GAP` to production's `yhat_nm`. After the split it
must map **`AU_YHAT_NM` → `yhat_nm`**, and whatever remains on `AU_Y_GAP` must be adjudicated
explicitly. ⛔ **Editing the guard to keep the score is exactly the failure this project catches;
editing it because the object genuinely changed is required.** Say which one you are doing, in the
guard's own comment.

---

## §3 SMALLER ITEMS, EACH INDEPENDENT
1. ⛔⛔ **CHECKS U AND W, AND CHECK I, ARE ONE JOB** (`S02_overview.tex` claims 300 parameters
   against a live **509**). **Carried since §1.-179; still nobody's.** Fixing one alone makes the
   section look current when it is not.
2. ⚠ **`eps_i/imports_pct` became a DEFECT at STEP B+C** and the cause is `[inferred]` to the `ig`
   un-fold, **never verified leg-by-leg**. A control run would settle it. **My debt, unpaid.**
3. **Check X S4 `hpac_structural`** (n=100 h_pac zeros) and **S3 `AU_DPOP_BAR`** — carried.
4. **Check Y's `fiscal.m:36`** — carried, unadjudicated, eight sessions.
5. **`tau_GST_gap`** — `pQ_nm`'s only remaining MISSING state, **4.84 %**. Never scoped.
6. ⚠ **`au_yhat_nmdem_const` and `au_ig_tar_const` are DECLARED NORMALISATIONS**, which is why
   `yhat_nm_dem`'s coverage row is still `PARTIAL`. Whether production's own level can be
   recovered is unscoped.
7. ⚠ **No guard reads a HISTORY'S SCALE** (§1.-186(5)). The gap that nearly cost two live channels
   a 100× error is still open.

## §4 WHAT IS **NOT** IN THIS MILESTONE
⛔ **No re-estimation** (§1.-136; that is M8). ⛔ **Neither `TOTALGAP` nor `INSIDE` is re-pinned** —
**including if they get worse, which they may.** ⛔ **Check F's SHARE lines are a DOWNWARD ratchet.**
⛔ **Production is never run and never written.** ⛔ **Tier C of the non-market block stays out**
(§1.-186(3)).

## §5 HOW TO RUN IT
```
zsh dd_twin/run_block_check.sh <block> <tag>       # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                      # the full battery, ~15 min
python3 dd_twin/aux/check_frozen_states.py         # CHECK F
python3 dd_twin/aux/diff_legs.py <before.csv>      # LEG VERDICTS, never the totals
```
⛔⛔ **`run_block_check.sh` LOADS `dbase_updated.mat`, WHICH IS WRITTEN BY THE PREVIOUS BLOCK IN THE
CHAIN.** A change to `build_dbase.m` therefore does **not** reach a single-block check — it needs the
**FULL pilot**. §1.-186 lost a run to exactly this. ⭑ **Snapshot
`dd_twin/parity/equivalence_legs.csv` BEFORE the battery** so `diff_legs.py` has a before-image.
⭑ **`run_step.sh` detaches** — wait on `dd_twin/<TAG>.done`, and **judge aborts PER LOG**; the
`M5*_pilot.log` always carries **one** abort, the intentional preprocessor-bug probe (§1.-73).
⭑ **Run the whole tree TWICE.**

## §6 ⭑⭑⭑ TRAPS THIS MILESTONE HAS ALREADY PAID FOR — read before touching anything
1. ⛔⛔⛔ **A BLOCK-WIDE COMMON FACTOR LOOKS EXACTLY LIKE A PER-STATE SIGNAL.** At STEP B+C I
   derived — correctly — that production's states are PERCENT and the twin's FRACTION, and
   concluded the belief channels were 100× too weak. **WRONG: I read the STATE's scale and never
   checked the CONSUMERS.** `belief_core_eqns.inc:67-68` sums the state beside FRACTION
   `AU_Y_GAP`, so the twin is production/100 *consistently* and every coefficient ports 1:1.
   ⭑ **Before acting on any scale finding, check what READS the object.**
2. ⛔⛔ **THE EQUATION AND THE HISTORY MUST AGREE.** New laws shipped with old proxy histories made
   WALL 1 fail at 1.969e-04. **Twice now** (STEP A's `au_g_world`, STEP B+C's belief histories).
3. ⛔⛔ **THE dd/PF CONTAINER FORBIDS ONE RESIDUAL IN TWO EQUATIONS** — `calibrateresiduals` aborts.
   Production, solved backward with `varexo`, has no such rule. **The next shared shock hits this
   wall**; the answer is a one-line carrier (`AU_EPS_Q = res_AU_EPS_Q`), read at production's
   loadings — the structure expressed **exactly**, not approximated.
4. ⛔ **READ THE VALUE, NOT THE COMMENT.** `chi_ivmcap = 1` in the compiled model while
   production's own comment on that line calls 0 the default.
5. ⛔ **AN ABSENCE CAN BE CORRECT AND STILL IRRELEVANT.** GATE 1's *"the energy-import volume series
   is not in the repo"* was **true** — and `iad_e` reads no volume. ⭑ *Read the equation, not the
   series name.*
6. ⚠ **GUARDS `V`/`C`/`R`/`T` BREAK ON EVERY STEP OF THIS SHAPE** — any step adding parameters,
   coverage rows, prose names and a falsifiable comment. **Budget for fixing all four.**
7. ⚠ **CHECK R'S FIX IS TO REPHRASE, NOT TO PIN.** It twice caught my own documents naming objects
   I never built.
8. ⚠ **A PIN WITH A WRITTEN EXPIRY MUST BE RE-ADJUDICATED, NOT CARRIED.** `AU_QN_NM_L`'s expired on
   schedule at STEP B+C. ⛔ **`AU_YHAT_NM`'s expires at THIS STEP** — the claim *"nothing reads
   AU_YHAT_NM"* becomes FALSE the moment you repoint.
9. ⚠ **A GUARD THAT CAN NEVER GO GREEN TRAINS YOU TO IGNORE IT.** Check C's S1 was unsatisfiable
   for weeks (set-ordered 2-cycle, `c005a98e`); Check F once failed on its own rounding
   (§1.-181(8)). **If a guard is permanently red, diagnose it — do not route around it.**
10. ⚠ **CHECK YOUR PRE-REGISTRATION AGAINST ITSELF.** STEP D's P1 missed (+7/+2 against +6/+1
    predicted) and P6 conflated *"equation complete"* with *"port complete"*.

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY, never run, never written**. **Do NOT re-estimate during the
port** (§1.-136; that is M8). **Do NOT substitute an object for a missing one** — this step exists
to *remove* a substitution, so introducing one would be self-defeating. **Pre-register before
editing** (P3.a), with predictions, kill clauses, and a control shown to FAIL on a negative control.
Comparator bands are WARNINGS; gate walls BLOCK. Mark claims `[stated]` / `[inferred]` /
`[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE as prominently
as what improved — this step in particular may score worse and still be right. When a measurement
refutes something you published, WITHDRAW IT IN THE RECORD.**
**Never commit, push, branch or stash unless the principal asks.**
