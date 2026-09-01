# next_session.md — THE AUSPAC ENTRY POINT AND THE NEXT SESSION

<!-- repo-head: 92bae7c0 (tree CLEAN, pushed) | written: 2026-09-01
     twin: endo 333 (aux 67) | exo 116 | param 688 | mod_sha1 37693375f9ac
     REGIME=0 | COVERAGE 133/377 = 35.3 % -->

**Invoke in a NEW session:** *"read and implement research/next_session.md"*

> ⛔ **THIS FILE SUPERSEDES `research/NEW_SESSION_PROMPT.md`**, which is a pointer to it. There is
> exactly **one** driver, deliberately: two prose drivers is how a ruling silently disappears
> (§1.-244).

---

# §0 ORIENTATION — READ IF YOU ARE NEW TO THIS REPO

**AUSPAC** is an Australian replication of the **FR-BDF / ECB-MC** family of semi-structural
**polynomial adjustment cost (PAC)** macro models, multi-industry, with a belief/expectations
layer. **MATLAB R2026a + Dynare 7.0. There is no R here.** Full conventions: `CLAUDE.md`.

| | what it is | status |
|---|---|---|
| `dynare/` | **PRODUCTION.** The monolith `au_pac.mod`, three regimes, the RDP | ⛔ **READ-ONLY in dd-twin work.** A finding *about* it is a finding; an edit is out of scope |
| `dd_twin/` | the **TWIN** — production ported into an ECB-familiar `dd`/perfect-foresight structure | the active programme |

**Where truth lives:** model state ⇒ the **compiled model** (`python3 dynare/aux/model_facts.py`),
measurements ⇒ **the artefact the claim cites**, rulings ⇒ **`research/open project issues.md`**.
⚠ **Staleness is this project's dominant failure mode.** Every lesson below is a variant of it.

---

# §1 WHERE THINGS STAND — VERIFY BEFORE YOU TOUCH ANYTHING

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it is the work.**

| | value | re-verify with |
|---|---|---|
| head | last substantive commit is the **PQ1** commit; tree CLEAN and pushed | `git status && git log --oneline -8` |
| twin | `endo 333 (aux 67) \| exo 116 \| param 688 \| mod_sha1 37693375f9ac` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **133/377 = 35.3 %** — ⛔ **UNCHANGED by PQ1, and that is a RULING, not a slip (§1.-256(6))** | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards, SIXTEEN CLEAN.** `X` 1 OPEN (`S4:beta_ct`, correct) and `Z` FAIL **28** (all pinned OPEN by design, **down from 33**). ⭐ `W` is **PASS** — the record was re-frozen against `PQ1F` by principal decision (§1.-257) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`PQ1F`, 0 ABORTS.** PILOT ALL PASS; BGP walls **0.013 / 0.022 / 0.020** ALL THREE pairs | `dd_twin/PQ1F.done` |
| PF | **PHASE-2 PASS**; ⭐ **`pf_monetary_irf` TIER 1 STRUCTURAL WALLS PASS** and **`pf_e2_e3` ALL WALLS PASS** | `dd_twin/parity/pf_*_report.txt` |
| ratchets | ⚠ **TOTALGAP 100, INSIDE 11** — **BELOW** the old 99/12 bar, landed on a stated judgement | `python3 dd_twin/aux/check_equivalence.py` |
| register | latest **§1.-257**; ⚖ §1.-254 carries the principal's three standing rulings | `research/open project issues.md` |

## 1.1 ⛔⛔ WHAT IS AND IS NOT TRUE NOW

**G10 remains DECLARED MET** for its stated scope (§1.-254(1)), with its ceiling ruled, **not**
a claim that the port is finished — coverage is **35.3 %** against a ruled ceiling of 53.3 % at
eight objects / 59.4 % at twelve. **THE PORT DOES NOT CONVERGE TO 100 %.**

⭐ **TWO DISCLOSED FAILURES THAT EARLIER DRIVERS LISTED AS STANDING ARE NOW CLOSED** (§1.-256):
`pf_monetary_irf`'s **DIRECTION leg** and `pf_e2_e3`'s walls. **Do not copy the old sentence
saying they fail.** ⚠ Still true: `X` carries 1 OPEN; `Z` carries 28 OPEN by design; **R6 stands —
a PF path certifies EXISTENCE only, never parity or uniqueness.**

⛔ **AND ONE REAL REGRESSION IS OPEN:** `eps_pibar_au/policy_rate_ann_pp`, tiers 23 → 123, because
the CPI is now downstream at `rho_pc = 0.6609` with **21.62 % of its core weight on the FROZEN
`AU_PI_M`**. It ends when the twin gains an import-price block, not before.

---

# §2 THE AUTHORIZATION — AND NOTHING IS PENDING

⭐ **THERE IS NO OPEN DECISION WAITING ON THE PRINCIPAL.** The one item §1.-256 referred up — the
SEALED parity record, which PQ1 had *improved* two tokens of — was **decided and executed at
§1.-257**: re-frozen against `PQ1F`, Check W **PASS**, the §1.-232 cutover vintage still
recoverable by `git show` because all 12 files are git-tracked.
⚠ **The seal is LIVE again**, so `freeze_parity_record.py` will refuse the next re-take too. If a
further stage improves a token, that is another register decision — **do not unseal on your own
initiative.**

**Standing authorization, 2026-09-01, verbatim:** *"write a promt.md file for a new session that
goes as far as possible in making the twin version production ready. write into the instructions
that it should implement as it recommends, without pausing for review, the workflow should be
super long and detailed"* — and, presented with three decisions, **"implement what you recommend"**.
**Implement as you recommend, without pausing for review.**

## 2.1 THE FENCES — NON-NEGOTIABLE

- ⛔ **`dynare/` IS READ-ONLY.** ⛔ **Closed items stay closed** (register §5). `theta_dem` LOCKED.
  `alpha_c_r = 0` load-bearing. ⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)) — the refusal is the
  deliverable.
- ⛔ **NEVER TUNE INTO A COMPARATOR BAND.** Comparators oblige you to re-verify and disclose; gate
  **walls** block. **Test: does a gate script compute a pass/fail flag from it?**
- ⛔ **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder
  CONTINUES.** The one case that ends the session: **the revert does not restore the green state.**
- ⛔ **Never commit, push, branch or stash unless asked** — except this programme's standing
  practice: **commit + push per LANDED stage, on the green state, register entry in the same
  commit.** Subagents leave the tree dirty and report.

---

# §3 THE JOB — PICK ONE, EACH IS SELF-CONTAINED

⭐ **PQ1 built the VA deflator, and that unblocked work it deliberately did NOT do.** All three
below were IMPOSSIBLE before this stage and are now merely unwritten (§1.-256(11)).

**(A) `pi_ib` / `pi_ih`'s DROPPED ECM LEGS — the cheapest real fidelity left.**
`p_IB_star_level = omega_pib*pQ_level_nm + (1-omega_pib)*p_M_level` (`au_pac.mod:2313`) and
`p_IH_star_level` (`:2319`). `coverage_map_pin.txt:556` records `AU_P_M_L` paying **HALF** that
debt, the other half being the VA deflator the twin never had. **It has one now.** `b_ECM_pib =
0.07`, NOT zero, so this is a real dropped leg. ⚠ Both rows can only reach **PARTIAL** — the
deflator is a ruled-permanent substitute — so **do not price this in coverage.**

**(B) `pQ_level_nm_cyc`, the de-drifted companion.** Needs only `pQ_level_nm`, which now exists.
It is what `theta_rer` and the §1.-169 trade object were refused for. ⚠ Check whether the *other*
inputs (`pcm_aud_level`) are present before scoping — **read `coverage_inventory.csv`'s blocker
column, do not assume.**

**(C) THE FROZEN `AU_PI_M` — the largest single disclosed cost in the model right now.**
It is a varexo carrying **21.62 %** of the CPI's core weight, and it is the named cause of both
the `eps_pibar_au` regression and the small magnitude of the fixed `eps_s` CPI leg. An
import-price block would close both. ⚠ **This is the biggest item and the least scoped** — treat
a scoping pass as the deliverable, not a port.

## 3.1 HOW TO RUN ANY OF THEM

⭐ **PREREG FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md`, `model-sha1` stamp,
predictions with bands **in the units the instrument reports**, explicit kill clauses, and **at
least one control that can be SEEN TO FAIL**. ⚠⚠ **AND CHECK YOUR CONTROL CAN ACTUALLY SEE THE
THING IT TESTS** — PQ1's CONTROL A named an instrument that does not read the quantity it was
controlling (§1.-256(8)), and reading the code refuted it in a minute.

Snapshot `dd_twin/parity/equivalence_legs.csv` **before any edit** and `diff_legs.py` against it.
⛔ Expect guards to fire. **Each is right to. Adjudicate in the pin WITH A REASON; never silence one.**

---

# §4 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.** ⚠⚠ **A `.done` FILE IS NOT PROOF
THIS RUN PRODUCED IT** — PQ1 read a stale token from a previous aborted pass and briefly believed
the baseline did not solve. **Check the mtime against `date` before you read a token.**

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.**

⚠ **Trap 63:** `dd_twin/data/dbase_updated.mat` can be TRUNCATED by a single-block check and is
**gitignored**, so `git status` stays clean. **After ANY single-block check, run a full `run_pilot`.**

**Preserve at every landed commit:** PILOT ALL PASS · the three BGP walls · the guard sweep with
**every failure adjudicated** · `Z`'s set not growing unadjudicated · `X` justified.
⚠ **TOTALGAP/INSIDE is now 100/11, not 99/12** — PQ1 moved it backwards deliberately and made the
case in `equivalence_pin.txt`. **Hold the NEW numbers; do not quietly re-pin again.**

**Every new document** opens with `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update MEMORY, commit,
push. ⭐ **Leave the next session a file whose §1 is true.**

---

# §5 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence probe + sweep
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then run a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`. Runs are slow (a full
`run_step.sh` is ~50 min) — background them. ⚠ **MATLAB segfaults at TEARDOWN after a PF run**
(§1.-66) — **the exit code is not the verdict; the report token is.**

---

# §6 TRAPS THAT WILL BITE — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

- ⭐⭐⭐ **MOVING A PAC HOST SILENTLY INVALIDATES EVERY INSTRUMENT THAT NAMES IT, AND MOST DO NOT
  CRASH.** PQ1 moved the price host and found three (§1.-256(7)): `build_joint_mce.m:140` aborted
  loudly; **`check_belief_fidelity.py` returned a BELIEVABLE "88.55 % → 0.00 %"** because its
  `diff(log(<host>))` parse still matched a *different* equation; `tot_parking`'s WALL T6 **passed
  while measuring the wrong deflator.** ⛔ **A guard that resolves to the wrong object and returns
  a plausible number is worse than one that crashes.** **After moving a host, grep every guard,
  wall and probe for the OLD name.**
- ⭐⭐⭐ **THE LHS OF ANY EQUATION BOUND FOR THE JOINT MODEL MUST BE A BARE VARIABLE OR A BARE
  `diff`/`log` OF ONE.** `aggregate.m:348` splits the LHS on `{'diff','log','(',')','+','-','*','/'}`
  and demands one token, so `100*diff(log(X))` yields `{'100','X'}`. **The block compiles and
  cherrypicks cleanly first** — the failure is at `build_joint`, one equation short.
- ⭐⭐ **RETIRE A RENAMED NAME, DO NOT RECYCLE IT.** `res_AU_PQ` moved to the new host; giving the
  CPI that name would have left six call sites silently pointing at a different object. Retiring
  it makes a missed site fail loudly. ⚠ And **fix the FAMILY** — `twin_baseline`, `tot_parking`,
  the probe mirrors and the delete lists all carry the same list.
- ⭐⭐ **A HISTORY STATISTIC DOES NOT BOUND AN IRF** — confirmed a second time. PQ1's anchor trend
  was 4.7× worse on the sample (+13.87 pp) and moved the battery by ~3e-5.
- ⭐⭐ **SOME "ONE RUN" QUESTIONS ARE ARITHMETIC.** PQ1's steady state, its residual mean and the
  refutation of its own control were all settled without a solve.
- ⚠ **CHECK NEW NAMES AGAINST EACH OTHER, NOT ONLY AGAINST WHAT EXISTS.** Check D caught
  `au_pc_w_nm` inside `au_pc_w_nmk` — both introduced in the same edit.
- ⚠ **A REPORT-WRITING BLOCK MUST SIT INSIDE ITS `fopen`/`fclose` WINDOW**, and a `set_param_value`
  loop must run **after** `dynare()`. Both cost a 50-minute battery in PQ1.
- ⚠ **56** build regexes by concatenation, never `sprintf`. **35/41** a block compiles against its
  OWN `.mod`. **40** two unit classes, every bridge **visible**. **58** a guard that refuses your
  port **is the finding**.

---

# §7 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⭐ **A guard firing on your change is the guard WORKING.** In PQ1, Checks B, V, T and D each caught
a real defect in the stage's own work. Adjudicate in the pin **with a reason**; never silence one.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of PQ1 are a **refuted prediction** (the "+24 rows"), a **refuted control** (CONTROL A) and three
build failures, all left in the source.

⭐⭐ **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT**, and **reason over ALL the legs you measured,
not the one that suggested the hypothesis.** PQ1 closed two walled PF failures *and* opened a real
sign regression; both are in §1.-256.

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.**
