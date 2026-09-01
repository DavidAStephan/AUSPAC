# ⭐⭐⭐ SEVEN OF EIGHT. E2 CLEARED **ON THE MERITS**, CHECK W IS RE-FROZEN, E4's COUNT IS 19 → 3, AND **E6 IS NOW THE ONLY CRITERION SHORT OF MET** — WITH A CORRECTED PRICE ATTACHED TO CLOSING IT. THE NEXT SESSION'S JOB IS TO DECIDE WHAT OF E6 IS WORTH BUYING, AND TO BUILD IT.

<!-- repo-head: 7a7e983c (tree CLEAN, pushed)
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
- ⛔ **DO NOT DECLARE G10.** §1.-234 made it PROVISIONAL and the word is the principal's. Your job
  is to keep the pack true and move E6.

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
| head | **`7a7e983c`**, tree CLEAN, pushed. Six landed stages: `b7e55738` §1.-249 · `4b676e24` the cascade · `1e2c7da8` §1.-250 · `ca38206f` §1.-251 · `e9b43947` §1.-252 · `7a7e983c` §1.-253 | `git status && git log --oneline -7` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30`; **COVERAGE 133/377 = 35.3 %** | `check_repoint_readiness` · `check_coverage` |
| guards | **17. SIXTEEN CLEAN.** 13 PASS + **A** GREEN + **H** + **Q** + **U** PASS + **W** PASS. Only **X** 1 OPEN (`beta_ct`, pinned with its arithmetic) and **Z** FAIL 33 (all pinned OPEN by design, ratchet at ZERO) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| walls | **0.0004 / 0.0072 / 0.0066** vs 0.013 / 0.022 / 0.020 — PASS. PILOT ALL PASS. TOTALGAP/INSIDE **99 / 12**, at pin | `D1A.done` |
| ⭐ PF | **`PF PHASE-2 PROBE: PASS`**. Last full battery **`D1A`: 0 ABORTS** | `dd_twin/D1A.done` |
| G10 | **E1 ✅ · E2 ✅ · E3 ✅ · E4 ✅ · E5 ✅ · E6 ⚠ PARTIAL · E7 ✅ · E8 ✅ — SEVEN of eight** | `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` |
| last entries | **§1.-249** … **§1.-253** | `research/open project issues.md` |

**Read before planning:** the pack's **§4** (how E4's count moved *by reclassification*) and
**§10** (the E6 question). Then `research/deflator_2026-09-01/FINDINGS_PHASE3_THE_SPLIT.md` —
**that is the whole background for §C.**

---

# §C THE LADDER — E6 IS THE JOB

## PHASE 1 — ⭐⭐⭐ THE `AU_PQ` SPLIT (the largest move on the board, and it is bigger than it was priced)

**The ruled substitute is already built and inert.** §1.-251 landed **`AU_PQ_NM`** — ABS 5206
Table 5 Domestic Final Demand IPD (`A2303726A`), aligned onto the panel and carried in the dbase —
and proved the introduction inert: **`diff_legs` 136 legs IDENTICAL**, every token unchanged,
**Check W still PASS**. Nothing reads it. **That was deliberate: it makes the swap attributable.**

### C1.1 ⛔ WHAT THE MEASUREMENT SAYS, AND IT IS NOT WHAT THE PREVIOUS DRIVER SAID

Production's price PAC host is **`pac_expectation_pac_p`**, used in exactly one equation —
`au_pac.mod:2211`, `pQ_level_nm`. **The twin's counterpart is `au_ecm_pac_pq`**, host equation
`consumption_joint.mod:2096`, hosted on **`AU_PQ` = `au_cpi`**. ⇒ **the twin's price PAC equation
already IS production's `pQ_level_nm` equation, ported term for term — including `gamma_ulc_nm`,
`gamma_uck_nm` and `b2_pQ` — but on the wrong object.** And those are the very coefficients the
2026-06-02 retest rescued **by switching to `dfd_ipd`** (σ 0.1175 → 0.5451).

**`AU_PQ` has six readers and they are not one object:**

| reader | line | verdict |
|---|---|---|
| `AU_PIBAR` | 1817 | ✅ **CPI — correct, leave it** |
| `AU_PI_GAP` | 1820 | ✅ **CPI — correct, leave it** |
| the **price PAC equation** | 2096 | ⛔ **VA-deflator duty — move it** |
| `AU_RW_L` | 2153 | ⛔ **VA-deflator duty** — `au_pac.mod:3192` reads `rw_gap = pi_w − piQ_dom − dln_prod`, the real **PRODUCT** wage |
| `AU_W_O`'s homogeneity term | 2156 | ⚠ **adjudicate — follows the wage block's deflator** |
| `AU_HH_DIR` | 2561 | ⚠ **adjudicate — already disclosed PILOT-ONLY** |

### C1.2 ⚠⚠ THE PRICE, CORRECTED — READ THIS BEFORE PLANNING A DAY AROUND IT

Moving reader 3 **RE-HOSTS A PAC BLOCK**, and that drags: a belief satellite, a **frozen
h-vector**, a `kappa_*_gn` term, a **Tier-3 Leg A** obligation, Check B/F belief-vector fidelity,
and **Check M Section 1's `_hat` ↔ six-PAC-block bijection, asserted in BOTH directions**
(`check_target_convention.py:30`). ⇒ **this is a Tier-2/Tier-3 belief-layer stage, not wiring.**
Its **~+24 rows** stand; only the quoted price was wrong.

⭐ **Sequence it, do not race it.** Suggested order, each landable alone:
1. **Adjudicate readers 5 and 6** against production. No code. Cheap, and it fixes the scope.
2. **Move `AU_RW_L` (reader 4) alone** — it is *not* a PAC re-hosting, so it is the smallest real
   move and it tests the observable end to end. Full battery; expect legs to move; adjudicate them.
3. **Then the PAC re-hosting** (reader 3), with its own prereg, h-vector regeneration and Leg A.

⛔ **Expect Check Q, Check Z, Check U and Check M to fire.** Each is right to. Adjudicate in the
pin **with a reason**; never silence. ⚠ And **retire, do not re-hash**, the `SCOPED` line in
`twin_claims_pin.txt` for `build_dbase.m|AU_PQ` — it carries a **stated expiry** and the moment
`AU_PQ_NM` has readers the claim it guards becomes FALSE.

## PHASE 2 — THE REST OF E6, PRICED HONESTLY

⛔ **The port does NOT converge to 100 %, and any plan implying it does is wrong.** Ceiling:
**53.3 % at eight objects, 59.4 % at twelve, and ~36 rows unlocked by no object at all.** The
decision is *which objects to buy*, not *whether to finish*. `research/t9_2026-08-31/FINDINGS_T14_THE_OBJECTS_PACKET.md`.

## PHASE 3 — THE TWO NAMED SMALL ITEMS

1. **`AUSPAC_S7G_G24_PERLEG`** — a third, explicitly named switch for the historical per-leg
   configuration. §1.-253 established the confound's *cause* is unchanged by arithmetic but could
   not test whether the *consequence* still follows, because the two existing switches are
   **mutually exclusive by an assert I declined to defeat**. ⛔ **Do not weaken that assert** —
   add the named switch, with its own prereg.
2. **`ln_Leff_cyc` (+8) NEEDS A RULING BEFORE CODE** — adjudicated SUBST; the twin already has
   `AU_ELS_L`, a *different* object, so building production's puts **two disagreeing labour
   aggregates in one model**. **Expect a guard to refuse it; that refusal is the deliverable.**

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

**The one thing that would waste the next session:** starting the PAC re-hosting as if it were
wiring. **Read `FINDINGS_PHASE3_THE_SPLIT.md` first, and sequence it.**
