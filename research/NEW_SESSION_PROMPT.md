# ⭐⭐⭐ **G10 IS DECLARED MET** (§1.-254, the principal's word). THE ONE JOB LEFT IS THE **`AU_PQ` SPLIT** — AND IT IS **FULLY SPECIFIED AND BUILD-READY**, WITH ITS OWN SEQUENCE CORRECTED: IT IS **ONE STRUCTURAL STAGE**, NOT THREE.

<!-- repo-head: 5e0be743 (tree CLEAN, pushed)
     twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30
     REGIME=0 | COVERAGE 133/377 = 35.3 % | written: 2026-09-01 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

---

# §A THE AUTHORIZATION

**The standing one, 2026-09-01, verbatim:**

> *"write a promt.md file for a new session that goes as far as possible in making the twin
> version production ready. write into the instructions that it should implement as it
> recommends, without pausing for review, the workflow should be super long and detailed"*

It has not been withdrawn. **Implement as you recommend, without pausing for review.**

## A.1 THE STANDING FENCES, UNCHANGED

- **⛔ `dynare/` IS READ-ONLY.** A finding *about* production is a finding; an edit is out of scope.
- **Closed items stay closed** (register §5). `theta_dem` is LOCKED. `alpha_c_r=0` is load-bearing.
- **NEVER TUNE INTO A COMPARATOR BAND.** Comparators oblige you to re-verify and disclose; gate
  **walls** block. Test: does a gate script compute a pass/fail flag from it?
- **NEVER impose a stylised fact against a significant estimate**, and never the reverse.
- **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder CONTINUES.**
  ⛔ The one case that ends the session: **the revert does not restore the green state.**
- ⭐ **G10 IS DECLARED MET (§1.-254).** ⛔ **It is NOT a claim the port is finished** — coverage is
  **133/377 = 35.3 %** against a ruled ceiling, and quoting the declaration as completeness is the
  most misleading thing available. Keep the pack true.
- ⛔ **`ln_Leff_cyc` IS REFUSED (§1.-254(3)).** Do not build it: the twin already has `AU_ELS_L`,
  and two disagreeing labour aggregates is worse than the SUBST row it would close.

## A.2 ⭐⭐⭐ THE FIVE HABITS THAT PAID OFF ON 2026-09-01 — USE ALL FIVE

1. **CHECK THE DRIVER'S PREMISES BEFORE EXECUTING THEM.** The last driver's §C was **fully true**
   (a first), and checking it cost ten minutes. **This file's §C is stated the same way. Check it.**
2. **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.** §1.-253 ran a
   configuration probe **in a cold clone**, so there was nothing to revert *at all*.
3. **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT.** Twice on 2026-09-01 a control refuted the
   agent's own first reading — including one of mine (§1.-251(10) was **wrong** and is kept visible).
4. **REASON OVER ALL THE LEGS, NOT THE ONE THAT SUGGESTED THE HYPOTHESIS.**
5. ⭐⭐ **SOME "ONE RUN" QUESTIONS ARE ARITHMETIC.** §1.-253's confound was settled by summing four
   compiled parameters. **Ask whether the measurement needs a solve before you spend a battery.**

---

# §B VERIFY THE STATE BEFORE YOU TOUCH ANYTHING

| | value | re-verify with |
|---|---|---|
| head | **`5e0be743`**, tree CLEAN, pushed. §1.-249 … §1.-255. Last full battery **`E1A`, 0 aborts** | `git status && git log --oneline -9` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30`; **COVERAGE 133/377 = 35.3 %** | `check_repoint_readiness` · `check_coverage` |
| guards | **17. SIXTEEN CLEAN.** 13 PASS + **A** GREEN + **H** + **Q** + **U** PASS + **W** PASS. Only **X** 1 OPEN (`beta_ct`, pinned with its arithmetic) and **Z** FAIL 33 (all pinned OPEN by design, ratchet at ZERO) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| walls | **0.0004 / 0.0072 / 0.0066** vs 0.013 / 0.022 / 0.020 — PASS. PILOT ALL PASS. TOTALGAP/INSIDE **99 / 12**, at pin | `E1A.done` |
| ⭐ PF | **`PF PHASE-2 PROBE: PASS`**. Last full battery **`E1A`: 0 ABORTS** | `dd_twin/E1A.done` |
| G10 | ⭐ **DECLARED MET** (§1.-254) — E1-E5 + E7 + E8 MET, **E6 MET AS CAPPED**. ⛔ *not* a claim the port is finished | `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` |
| last entries | **§1.-249** … **§1.-255**. ⚖ **§1.-254 is the principal's three rulings** | `research/open project issues.md` |

**Read before planning:** the pack's **§4** (how E4's count moved *by reclassification*) and
**§10** (the E6 question). Then `research/deflator_2026-09-01/FINDINGS_PHASE3_THE_SPLIT.md` —
**that is the whole background for §C.**

---

# §C THE LADDER — **BUILD THE `AU_PQ` SPLIT.** IT IS SPECIFIED; THE JOB IS EXECUTION.

⛔ **READ `research/deflator_2026-09-01/DESIGN_AU_PQ_SPLIT.md` FIRST.** It is the full
specification and it supersedes every earlier sequencing of this work, **including §1.-254(2)'s**.

## C.1 WHAT IS ALREADY DONE — DO NOT REDO IT

- ✅ **The series exists.** `AU_PQ_NM` (ABS 5206 DFD IPD, the §1.-245(7) ruled substitute) is in
  the dbase and **inert** — `diff_legs` 136 IDENTICAL on its landing commit, so the data
  introduction is already excluded from anything the swap moves.
- ✅ **The reader adjudication is complete, and it MEASURED a surprise.** Only **three** readers
  move — the price PAC equation (`:2096`), `AU_RW_L` (`:2153`) and `AU_W_O` (`:2156`, and that one
  is **reporting-only**). ⭐ **`AU_HH_DIR` (`:2561`) STAYS ON `AU_PQ`** — production deflates the
  real wage bill by **`pi_c`**, so the CPI is the right object there. `AU_PIBAR` and `AU_PI_GAP`
  stay too.

## C.2 ⛔⛔ THE SEQUENCE THAT WAS WRITTEN FOR THIS IS WRONG. HERE IS WHY.

Earlier drivers said *"move `AU_RW_L` alone first — it is not a PAC re-hosting."* **It is not
viable.** `AU_RW_L` cannot deflate by `AU_PQ_NM` until `AU_PQ_NM` **has a law**, and making it
exogenous leaves **a wage block whose deflator cannot respond to a shock.**

⭐⭐⭐ **AND THE MEASUREMENT THAT SETTLES THE SHAPE** (`au_pac.mod:3063`): production's **CPI RIDES
the VA deflator** — `pi_c` reads `pQ_level_nm − pQ_level_nm(-1)`. **`pQ_level_nm` is UPSTREAM and
`pi_c` is DOWNSTREAM. The twin has that INVERTED**: its CPI *is* the PAC host and it has no VA
deflator at all. ⇒ **the split is the insertion of the missing upstream object PLUS a new
downstream CPI law — ONE stage, not three.**

## C.3 THE STAGE

| # | change |
|---|---|
| 1 | `AU_PQ_NM` **endogenous**, hosted by the **existing** price PAC equation (`:2096` re-pointed) |
| 2 | **NEW** law for `AU_PQ`: production's `pi_c` form, riding `AU_PQ_NM` + `AU_PI_M` |
| 3 | `AU_RW_L`, `AU_W_O` re-pointed to `AU_PQ_NM` |
| 4 | belief layer for the re-hosted block: h-vector, `kappa_*_gn`, **Tier-3 Leg A** — the expensive part |
| 5 | histories — **already done**, nothing to do |

**Debts to DISCLOSE, not close:** `b_ECM_pc`'s anchor needs `p_M_ne_level`, which the twin does
**not** have ⇒ the leg is **dropped and the row lands PARTIAL, not PORT** (trap 11: drop only when
an object *cannot* exist, and say so). `AU_PI_M` is a **frozen varexo**. The
expenditure-vs-value-added wedge on `dfd_ipd` stays open by ruling.

⛔ **Expect Check Q, Z, U, M, B and F to fire. Each is right to.** Adjudicate in the pin **with a
reason**; never silence. ⚠ And **RETIRE, do not re-hash**, the `SCOPED` line in
`twin_claims_pin.txt` for `build_dbase.m|AU_PQ` — it carries a **stated expiry**, and the moment
`AU_PQ_NM` has readers the claim it guards becomes FALSE.

⭐ **Prereg it, with a prediction on the DIRECTION of the price-block legs and a control that can
fail.** Essentially every leg will move; that is expected, and it must be *adjudicated*, not
absorbed.

## C.4 ✅ CLOSED THIS SESSION — DO NOT RE-OPEN

1. ✅ **`AUSPAC_S7G_G24_PERLEG` is BUILT and RUN** (§1.-255). The G24 separation is **complete**:
   the explosion **reproduces** on today's model (`tot_parking`'s no-shock baseline unsolvable —
   *verbatim* the 2026-08-29 symptom), so STAGE 8a's contribution is **NIL by both arithmetic and
   measurement**. ⛔ But **`S4:beta_ct` STAYS OPEN AND AT ZERO** — what is settled is *why the
   probe exploded*, not whether `beta_ct` can be carried, and its other named substitute
   (`AU_HH_OCOR_L` for de-drifted `ln_QN_cyc`) is untouched. **Check X's 1 OPEN is the CORRECT
   state and should not be tidied away.**
2. ✅ **`ln_Leff_cyc` is REFUSED** by principal ruling (§1.-254(3)). The row stays **SUBST
   permanently, by ruling rather than by absence.** **Do not build it.**

## C.5 IF THE SPLIT IS NOT ATTEMPTED — THE HONEST ALTERNATIVE

**Stop.** Coverage stays **35.3 %**, the cap is already ruled and priced, and **G10 is already
declared**. ⛔ **The port does NOT converge to 100 %** — 53.3 % at eight objects, 59.4 % at twelve,
**~36 rows unlocked by no object at all**. There is no version of this work that "finishes".

---

# §D PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ full battery + coherence
probe + `diff_legs` against a **BEFORE** snapshot + the full guard sweep.

⚠ **Trap 63 and its other half (§1.-252):** `dbase_updated.mat` can be **truncated** by a
single-block check *and* **absent entirely** in a fresh clone. `run_block_check.sh` now refuses
with a named reason and exit 2 when it is missing. **After ANY single-block check, run a full
`run_pilot`.**

**Preserve at every landed commit:** PILOT ALL PASS; the three walls; TOTALGAP/INSIDE **at or
better than** 99 / 12; the guard sweep with every failure adjudicated; Z's set not growing
unadjudicated; `X` justified.

**Every new document** opens with a `model-sha1` stamp (`python3 dynare/aux/model_facts.py --stamp`).

**Commit + push per LANDED stage**, on the green state, register entry in the same commit.

**At budget end:** rewrite this driver from the state you actually leave, update the evidence pack,
update MEMORY, commit, push. ⭐ **Leave the next session a driver whose §B is true.**

---

# §E COMMANDS + TRAPS

```
zsh dd_twin/aux/run_guard_sweep.sh              # 17 guards, list in CODE
zsh dd_twin/run_step.sh <TAG>                   # full battery + coherence probe + guard sweep
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
python3 dd_twin/aux/diff_legs.py <before.csv>   # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/check_pin_freshness.py --selftest     # Check Q's five controls
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'   # ⚠ unseal, freeze, re-seal
python3 dynare/aux/model_facts.py --stamp       # front matter for a new doc
```

**Traps** — `research/TRAPS_dd_twin.md`, **1-66**, plus three earned on 2026-09-01:

- ⭐⭐⭐ **A GUARD COMPARING PROSE TO A GENERATED REPORT IS BLIND WHILE THAT REPORT'S GENERATOR IS
  BLOCKED.** Check U was PASS for four batteries because it compared a **stale claim against a
  stale report** and found agreement (§1.-249(8)).
- ⭐⭐⭐ **A RUNNER THAT PRINTS A TOKEN WITHOUT ITS MTIME REPORTS GIT'S ANSWER AS ITS OWN.**
  `run_block_check.sh` did exactly that in a cold clone — block ABORTED, exit 0, summary green
  (§1.-252). **Both are trap 43's family.**
- ⭐⭐ **A FIX APPLIED TO ONE FILE IN A FAMILY IS NOT APPLIED TO THE FAMILY** — and
  `run_block_check.sh` has now been the straggler **twice**. The family is `run_step.sh`,
  `run_guard_sweep.sh`, `run_block_check.sh`: **enumerate it in the commit.**
- ⚠ **56** build regexes by concatenation. **35/41** a block compiles against its OWN `.mod`.
  **40** two unit classes, every bridge visible. **54/55** freeze from ONE battery set.
  **58** a guard that refuses your port is the finding.
- ⚠ **A SHADOWED VARIABLE IN A 1,250-LINE BUILDER IS INVISIBLE IN A DIFF OF THE LINES YOU ADDED**
  (§1.-251(7): `P` was nearly clobbered in `build_dbase.m`).

---

# §F NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence it. ⛔ **And never weaken a safety assert to obtain a number you have
already predicted** (§1.-253(5)).

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01 include **two refuted readings of my own** (§1.-249(10), §1.-252(4)) and an
**over-count corrected in the evidence pack's own headline** (§1.-250(9)).

⭐⭐ **AND THE CURE FOR AN OVER-STRICT GUARD IS A NAMED PURPOSE, NOT A RELAXED GUARD** (§1.-255):
when a probe needs a configuration an assert forbids, add a **named switch that declares it** and
give it **its own, stricter control** — never defeat the assert. Two guards fired on that switch's
first two runs and **both were right; the switch was incomplete, not the guards.**

**The one thing that would waste the next session:** starting the split as if it were wiring, or
re-deriving a specification that already exists. **Read `DESIGN_AU_PQ_SPLIT.md` first — it is one
stage, and `AU_HH_DIR` does NOT move.**
