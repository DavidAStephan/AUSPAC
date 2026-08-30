# ⛔⛔ NEXT SESSION — **BREAK THE ONE SIMULTANEOUS BLOCK. IT IS THE LAST STRUCTURAL WALL.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: see §1 (the counts moved twice this session) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-30, M6 STAGE 8 DEEP PUSH -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

⛔ **THIS FILE REPLACES ITS OWN PREVIOUS VERSION** ("fix the lag-blind scoping tool, then take the 8b
tail"). **That tool is now FIXED and its work-list was wrong by a factor of ~15** — read §2 before
scoping anything. `research/DEEP_PUSH_dd_twin_M6_STAGE8.md` is the deep-push driver this session
ran; **everything factual in its §5 (how to run), §6 (guard repairs) and §7 (recovery) still holds
and is not repeated here in full.** Its §4 Phases A and B are DONE.

---

## §0 ⛔⛔⛔ THE TREE IS DIRTY AND **NOTHING IS COMMITTED**. READ THIS FIRST.

The deep-push session was told to *"commit at every landable step"*. **The harness refused every
`git commit`**, and `CLAUDE.md`'s own hard rule agrees with the refusal (*"Never commit, push,
branch, or stash unless the user asks. The human commits."*). No workaround was attempted.

⇒ **There are FOUR landable checkpoints sitting in one dirty tree.** They are **file-disjoint** and
can be committed separately, oldest first. `research/dd_twin_m6_2026-08-30/DEEP_PUSH_LOG.md` names
the exact file set and the finding for each.

| # | what | files |
|---|---|---|
| 1 | **Phase A1+A2** — the scoping tool | `dd_twin/aux/make_coverage_inventory.py`, `dd_twin/aux/coverage_inventory.csv`, `PREREG_DEEP_PUSH_PHASE_A.md` |
| 2 | **Phase A3** — the `PORT` audit | `dd_twin/aux/audit_port_claims.py`, `PREREG_DEEP_PUSH_A3_PORT_AUDIT.md`, two pin notes |
| 3 | **Tranche B1** — 7 inert ports | `blocks/fiscal.{mod,m}`, `blocks/mining.{mod,m}`, `aux/coverage_map_pin.txt`, `documentation/rdp/sections/S02_overview.tex`, `PREREG_DEEP_PUSH_B1_INERT.md` |
| 4 | **D1** — the accelerator's capital object | `blocks/business_inv.{mod,m}`, `PREREG_DEEP_PUSH_D1_KACC.md` |

Plus `research/open project issues.md` (§1.-208, §1.-209, §1.-210), `DEEP_PUSH_LOG.md` and this file.

### ⛔⛔ BUT THE FOUR ARE **NOT** CLEANLY SEPARABLE, AND HERE IS THE HONEST PICTURE
Only the **source** files split four ways. The tree also carries **~50 REGENERATED ARTEFACTS** —
every `blocks/*_block_report.txt`, `simulation/estimation/*/*.inc`, `model/consumption_joint*.mod`,
`parity/*`, `gates/pilot_gate_report.txt`, `aux/twin_model_object.json` — and **those reflect the
state after ALL FOUR checkpoints**, because they are written by the batteries, not by the edits.
⇒ **Committing checkpoint 1 alone would pair its source with checkpoint 4's artefacts.**

⭐ **RECOMMENDED: ONE COMMIT for the whole session.** It is sealed as a unit (two batteries at
`mod_sha1 739c32df9895` with identical token blocks), the log names every finding separately, and
the register carries three entries. **If you want four commits anyway**, commit the four source sets
in order and put **every regenerated artefact in the last one** — do not try to split them.

⚠ **`coverage_inventory.csv` is touched by checkpoints 1, 2 and 3.** Check C's S1 freshness leg
compares committed against regenerated, so **regenerate before committing**
(`python3 dd_twin/aux/make_coverage_inventory.py`) or let Check C do it and commit what it writes.
⚠ **Four `.done` tokens and four `.blockcheck` files are untracked** (`DPX1/DPX2/DPY1/DPY2`,
`DPb1/DPb2/DPb3/DPb7`). The repo **tracks 161 of these already**, so they are evidence, not
detritus — `DPX1`/`DPX2` are Tranche B1's seal and `DPY1`/`DPY2` are D1's. ⛔ `DPb1.blockcheck` is
the **aborted** first fiscal check (my control killing a correct port); keep it or drop it, but do
not mistake it for a failure of the port.

---

## §1 STATE — **verify every line before trusting it**

| | value | how to re-verify |
|---|---|---|
| tree | ⛔ **DIRTY, 4 checkpoints uncommitted** | `git status --porcelain` |
| twin joint model | `endo 304 (aux 64) \| orig_endo 240 \| exo 108 \| param 662`, `mod_sha1 739c32df9895` | `build_joint` count line |
| Check C | **COVERAGE 111/377 = 29.4 %**; UNADJUDICATED **150**; PORTABLE NOW 7 | `check_coverage.py` |
| Check B | MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0 | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **99 (AT pin, 11 steps)**, `INSIDE` **12 (AT pin)**, DEFECT 33, UNPORTED 66 | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` PASS; `X` **2 OPEN** by design; `U`/`W` FAIL; **`Z` FAIL at 37, not 36** | the §5 sweep |
| ⚠ Check Z's 37th | `unported:exports ROSE 4 → 5` — `eps_tot_perm/gdp_pct` **re-attributed** off `mining` (which fell 1 → 0) at D1. UNPORTED total unchanged at 66. **Disclosed and kept under default 3.4.** ⛔ **Do not re-pin it** (G7) | §1.-210(6) |
| RDP | `S02_overview.tex` current at 304/240/64/108/662 | `check_paper_dims.py` |

---

## §2 ⭐⭐⭐ THE SCOPING TOOL IS FIXED, AND WHAT IT NOW SAYS CHANGES THE PLAN

`make_coverage_inventory.py` had **three** defects, all in the columns every scoping decision is made
from. Two are fixed mechanically; **the first cannot be and you must still check it by hand.**

1. ⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SEVEN MEASURED CASES, BOTH DIRECTIONS.** Not
   mechanisable: the generator never reads a parameter value. **Adjudicate from `model_facts.py`.**
   ⭐ And the inverse is also an error class: a **non-zero** coefficient can prove a leg MISSING.
2. ✅ **LAG-BLINDNESS — FIXED, but NOT where the old driver said.** New `reads_contemp` column;
   **`wave` computed from it, `blocker` deliberately NOT.** `wave` asks *"must these port together?"*
   (a lag **is** a relaxation); `blocker` asks *"does the twin carry the name?"* (a lag is **not** —
   `AU_X(-1)` needs `AU_X` declared). ⭐ Nine rows are lag-only blockers and the old prescription
   would have called them all `PORTABLE NOW`; **five are the `pv_*` rows blocked on `b_*` belief
   states**, already ruled correctly excluded at §1.-206(3). They now read `UPSTREAM-LAG:`.
3. ✅ **SHOCK-BLINDNESS — FIXED.** A production `eps_*` maps to a twin `res_*` and is never a blocker.

### ⭐⭐⭐ AND `CYCLE` WAS THREE VERDICTS UNDER ONE NAME — THIS IS THE PLAN-CHANGING PART
Levelling alone cannot separate *(a)* genuinely inside a simultaneous block, *(b)* **merely queued
behind** one, *(c)* reading a name nothing defines. The tool now condenses the strongly-connected
components and levels the **condensation**, with a new `scc` column and an honest `BLOCKED`.

| | before | after |
|---|---|---|
| rows called `CYCLE` / blocked | **221** | **BLOCKED 0** |
| genuine simultaneous blocks | not computed | ⭐ **ONE, of 15 equations** |
| waves | 0–3, then a 221-row wall | **0–13, no wall** |

⇒ **THE REMAINDER IS NOT A TANGLE. IT IS A QUEUE BEHIND ONE BLOCK.**

---

## §3 ⭐⭐⭐ THE WORK — **`SCC0` FIRST. IT IS THE ONLY THING STANDING BETWEEN HERE AND THE TAIL.**

### 3.1 THE ONE SIMULTANEOUS BLOCK — the nominal price/cost core, at wave 6

`cg_k` `def_p_IB_level` `dln_uc_k` `dln_ulc` `pQ_level_nm` `p_Qg_level` `piQ` `pi_c` `pi_g` `pi_ib`
`pi_m_ne` `pi_w` `pi_w_nmk` `rp_k` `uc_k` — **13 UNADJUDICATED, 1 SUBST (`pQ_level_nm`), 1 PARTIAL
(`pi_w`)**. Find them with `awk -F, '$NF!=""' dd_twin/aux/coverage_inventory.csv` (the `scc` column).

**These fifteen port TOGETHER or not at all** — that is what an SCC means, and it is the one place in
the remainder where the driver's *"never batch two IRF-moving changes"* rule collides with the
graph. ⭐ **The resolution is the `AU_Q_NMK_DEM_L` precedent: land the block, then attribute with
`run_pilot` and per-leg switches, not with another battery.**

⛔ **BEFORE PLANNING IT, RUN THE VALUES TEST ON ALL FIFTEEN.** §2(1): the `blocker` column is text.
Three of the fifteen (`pi_c`, `pi_g`, `pi_ib`) are deflator-inflation rows whose production
coefficients may already be live in the twin under other names — **check with
`audit_port_claims.py`'s method against all 662 twin parameter values, never by name** (§6.2).
⚠ `pQ_level_nm` is **SUBST for a reason that is a real impossibility** — the twin's panel has no VA
deflator, `AU_PQ` is `au_cpi` (`build_dbase.m:57`). **That is a §3.1 impossibility, not a preference,
and it may make the whole SCC a PARTIAL block.** Say so if it does; do not build a substitute (§8).

### 3.2 IF `SCC0` IS TOO BIG FOR ONE SESSION — the ready alternatives, in value order
| | what | why it is ready |
|---|---|---|
| **D2** | `pi_w`'s mining-wage spillover, `kappa_spill*share_n_m` at 0.3908 × 0.02 | closes the `pi_w` PARTIAL; ⛔ `pi_w` **IS a PAC host** ⇒ rule 14, every new term must be `param*var` |
| **D3** | the consumption rent leg, `chi_csup*s_crent` at 1 × 0.217552 | closes `dln_c`'s PARTIAL, and `dln_c` feeds five other rows |
| **C** | the `nmk` chain (`ln_QN_nmk` → `ln_Q_nmk` → `dln_Q_nmk` + `sup_rec_E`) | ⭐ `AU_Q_NMK_DEM_L` already landed; **`yhat_nmk_dem`, `yhat_nmk_gap` and `sup_rec_E` share `eps_nmk`** ⇒ do all three in one tranche |
| **B2** | `tilt_cst` / `tilt_gds` / `tilt_svc` | inert, but ~15 new `o_*` I-O parameters each |

### 3.3 ⭐⭐ A CARRIER MAY NOT BE NEEDED — CHECK FOR AN ACCUMULATOR FIRST
Tranche B1's `eps_tot_perm` case is the pattern: two equations shared a production shock, the twin's
container forbids that, and the answer was **not** a carrier. `AU_PCOM_BAR` is a driftless RW ported
as *"the eps_tot_perm carrier"*, so `eps_tot_perm ≡ AU_PCOM_BAR − AU_PCOM_BAR(-1)` **identically**.
⭐ **Before building a carrier for `eps_nmk` in Phase C, look for an equation the twin already
carries whose innovation IS that shock.** A carrier is a new residual that must be tied by hand and
can drift; an accumulator's difference cannot. ⛔ **If you do use one, guard it structurally** —
`mining.m`'s CONTROL B1-C1 asserts the RW is still a RW, because the day it gains a drift the
readers **silently stop reading production's shock and no gate would catch it.**

---

## §4 ⚠ THREE THINGS RECORDED THIS SESSION THAT ARE SOMEONE'S NEXT STEP

1. ⭐⭐ **`AU_IAD` AND `AU_IAD_E` ARE STRUCTURALLY EXOGENOUS.** Both are declared endogenous but are
   exact functions of `varexo` data indices (`AU_IAD_E = diff(AU_IAD_E_L) − au_g_iad_e`,
   `supply.mod:824`), where production's `iad`/`iad_e` are **equations driven by live demand
   components**. That is **Check F's class one level down** — *the coefficient is right and the state
   cannot move* — and **Check F does not see it because both are endogenous BY DECLARATION.**
   ⇒ it also blocks `ln_d_iad_e`, which the deep-push driver listed as a free inert port.
   **This is worth its own step and possibly a new Check F leg.**
2. ⚠ **`read_pin()` IS LAST-WRITER-WINS AND `ln_QN_gc_target` IS PINNED TWICE** (pin L119 against
   `AU_G_O`, L157 against `AU_QN_GC_TARGET`). Both `PORT` today, so COVERAGE is unaffected — but the
   file would adjudicate by line order if they ever disagreed. **Now printed as an advisory by the
   generator; deliberately NOT made blocking in the session that found it**, because a new failing
   leg must be validated against a clean baseline first. **Make it blocking, from a clean tree.**
3. ⚠ **PRODUCTION'S `pcm_f_level` MAY CARRY A LATENT 100×.** `beta_pcmf_us*(pibar_us(-1) −
   pi_ss_us)/100` is a **fraction-scaled** term added to a **percent-class** level beside a
   percent-class commodity leg. **Ported verbatim** — `dynare/` is READ-ONLY and a twin that "fixed"
   it would stop reproducing production. **It is the principal's call, and it is now written down.**

---

## §5 ⛔ HOW TO RUN, AND THE FOUR TRAPS THIS SESSION ADDED

**`research/DEEP_PUSH_dd_twin_M6_STAGE8.md` §5/§6/§7 remain the reference and are still accurate.**
Four additions, each measured this session:

1. ⛔⛔⛔ **NEVER WRITE THE WORD `ABORTED` INTO A BLOCK REPORT.** `run_step.sh`'s abort summary is
   literally `grep -h "ABORTED\|UNREGENERATED" <TAG>_*.log`, and block reports are `type`d into the
   pilot log. A sentence *describing* an abort adds a **permanent false abort to the token block that
   IS the seal** (rules 9/10). Caught by grepping my own pilot log and finding exactly one hit: my
   own sentence. ⭐ **Prose in a report is not inert; it is an input to a mechanical check.**
2. ⛔⛔ **NEVER USE MATLAB `contains` FOR A NAME CONTROL. USE A NON-WORD LOOKAROUND.**
   `(?<![A-Za-z0-9_])NAME(?![A-Za-z0-9_])`. Measured: `contains(code,'AU_G_GAP')` hits
   **`AU_TAU_G_GAP` seven times**; `contains(code,'AU_P_FUEL_USD_L')` hits the equation's **own
   residual**; and `AU_KB` is a **prefix of `AU_KB_NM`**, which would make a swap control
   self-contradictory. **Three separate misfires in one session, all caught by running the count
   first** (rule 20).
3. ⛔⛔ ***"IT MUST MOVE" IS THE WRONG CONTROL FOR ANYTHING WHOSE ONLY DRIVER IS AN UNFIRED SHOCK.***
   B1's C1 killed the block on a **correct** port because `AU_NMK_TREND` is identically zero on
   history by construction. ⭐ **The fix is to INVERT the control, not weaken it** — assert the zero
   **and** the upstream reason, so the guard fires when the upstream gains a history. This file
   already had the idiom (`AU_DY_BAR_GAP`, `AU_PIBAR_US`); it is now the fourth occurrence.
4. ⭐ **A TAG THAT DIFFERS FROM AN EARLIER ONE ONLY IN CASE IS NOT A FRESH TAG.** macOS is
   case-insensitive, so `DPB1_*.log` would glob `DPb1_*.log` and inherit its aborts. Use a
   different **letter**, not a different case.

---

## §6 NON-NEGOTIABLES — unchanged
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing**, with
predictions, kill clauses and **a control shown to FAIL** — and **run a negative control's count
before writing it into the pre-registration**. **Record a kill as fully as a landing.** **Amend a
mis-specified clause the moment you find it — before the result, in the document, saying why.**
⛔ **`dynare/` is READ-ONLY.** ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **The STOP LIST** (`DEEP_PUSH_dd_twin_M6_STAGE8.md` §3.9) stands: the NAIRU shock arms,
`shock_defs.m`, any write or run in `dynare/`, and the closed items.
