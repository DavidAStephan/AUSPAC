# ⭐⭐⭐ G10 IS SIX-OF-EIGHT AND **ONE RULING** FROM SEVEN. THIS SESSION'S JOB IS TO GET THE RULING TAKEN, THEN SPEND THE REST OF THE BUDGET ON THE **ONLY COVERAGE MOVE THAT IS BOTH RULED AND BUILDABLE** — THE `dfd_ipd` DEFLATOR. IMPLEMENT YOUR OWN RECOMMENDATIONS AS YOU GO, WITHOUT PAUSING FOR REVIEW.

<!-- repo-head: 6ff000cd + this driver's own docs commit (tree CLEAN, pushed) | twin: endo 330 (aux 65) | exo 115 | param 683
     mod_sha1 ef004854ab30 | REGIME=0 | COVERAGE 133/377 = 35.3 % | written: 2026-09-01 -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

---

# §A THE STANDING AUTHORIZATION

**The principal, 2026-09-01, verbatim:**

> *"write a promt.md file for a new session that goes as far as possible in making the twin
> version production ready. write into the instructions that it should implement as it
> recommends, without pausing for review, the workflow should be super long and detailed"*

That authorization **has not been consumed** and continues to govern. §A.1-§A.4 of the previous
driver stand unchanged and are restated here in short form, because they were load-bearing twice
in the last session:

1. **Decide and execute your own recommendations.** Where the evidence beats the recommendation,
   **follow the evidence and record the divergence with its ground.** ⭐ This happened three times
   on 2026-09-01 and each time the driver was wrong: S1.1's premise (the 33 rows were *already*
   adjudicated), S3.1's premise (the ABS series it told you to build **does not exist**), and
   S1.2's premise (the refusal's mechanism is **refuted**). **Check the driver's premises before
   executing them; that IS the work.**
2. **⛔ `dynare/` IS READ-ONLY.** Closed items stay closed. **Never tune into a comparator band.**
   Never impose a stylised fact against a significant estimate — and **never the reverse either**:
   a significant native estimate does not license overwriting a ported value (§1.-136 FULL
   FIDELITY FIRST; ruled again at §1.-245(10)).
3. **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder CONTINUES.**
   ⛔ The one case that still ends the session: **the revert does not restore the green state.**
4. **⭐⭐⭐ PREFER A PROBE SWITCH TO AN EDIT.** S1.2 tested a refused coefficient through an
   *additive environment switch* (`AUSPAC_S7G_RETRY_BETA_CT`) rather than by editing and
   reverting. **A probe switch has nothing to revert**, so there is no window in which a bad
   configuration exists on disk, and the restore was verifiable as **BIT-IDENTICAL**. Use this
   shape for every "what if we un-refused X" question.
5. **⭐⭐⭐ REASON OVER ALL THE LEGS, NOT THE ONE THAT SUGGESTED THE HYPOTHESIS.** This is now the
   single most expensive lesson in the repository. On `monetary_irf` alone the `beta_ct` retry
   looked like a large, clean win — **magnitude 7.8× closer and reversion restored** — and the
   full battery showed **+10 sign misses and two broken ratchets**. **Judging on the motivating
   exercise would have shipped a regression.**
6. **A prereg before any model edit**, with bands in the units the instrument reports, kill
   clauses, and **a control that must be shown to FAIL**. ⭐ **Prefer a control that RE-DERIVES.**
   ⭐⭐ **BLOCK-CHECK BEFORE YOU SPEND A BATTERY** — but see trap 63 below, because on 2026-09-01
   that habit itself had a cost nobody had recorded.

---

# §B WHERE G10 STANDS — SIX OF EIGHT, AND **ONE RULING** FROM SEVEN

The eight-part exit test is defined in `research/g10_2026-09-01/G10_EVIDENCE_PACK.md`, which is
the deliverable of 2026-09-01 and **the first thing to read**. Summary:

| # | criterion | status | what closes it |
|---|---|---|---|
| **E1** | GUARDS CLEAN | ✅ **MET** | — (17 guards; the 3 non-passing all carry reasons in their own pins; the automation gap is closed) |
| **E2** | BATTERY CLEAN (0 aborts) | ⛔ **NOT MET** | **§D PHASE 1 — one ruling** |
| **E3** | WALLS PASS | ✅ **MET** | — (0.0004 / 0.0072 / 0.0066 vs 0.013 / 0.022 / 0.020) |
| **E4** | EVERY LEG ATTRIBUTED | ⚠ **substance met, count not** | 3 instrument changes move 16 of 19 — §D PHASE 3 |
| **E5** | DEFECTS RULED | ✅ **MET** | — (33 rows, all true as of Check Q) |
| **E6** | COVERAGE BOUNDED | ⚠ **partial** | the `dfd_ipd` build — §D PHASE 2 |
| **E7** | REPRODUCIBLE | ✅ **MET** | — (cold clone, 28/28 tokens, byte-identical artefacts) |
| **E8** | DOCUMENTED | ✅ **MET** | — (Checks I/P/G/U all PASS) |

⛔ **DO NOT DECLARE G10 MET.** §1.-234 made it PROVISIONAL and only the principal promotes it.
Your job is to keep the evidence pack true and to reduce the unmet list.

---

# §C VERIFY THE STATE BEFORE YOU TOUCH ANYTHING

| | value | re-verify with |
|---|---|---|
| head | **`6ff000cd`** (the coherence probe wired into the battery) **plus this driver's own docs commit** — so expect HEAD to be one ahead of the hash printed here, and nothing else. Tree CLEAN, pushed. Substantive commits: `9b732ed8` (§1.-247 E7 + the pack) · `e44e6a8d` (§1.-246 the G24 kill) · `58bef9e3` (§1.-245 PHASE 0-3) | `git status && git log --oneline -5` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30`; **COVERAGE 133/377 = 35.3 %** | `check_coverage`, `twin_model_object.json` |
| guards | **17.** 13 PASS + **A** GREEN + **H** PASS + **Q** PASS; **X** 1 OPEN (`beta_ct`); **Z** FAIL 33 (all pinned OPEN by design); **U** PASS; **W** FAIL (mechanically impossible — §D S1.2) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| walls | triple **0.0004 / 0.0072 / 0.0066** vs 0.013 / 0.022 / 0.020 — **PASS, re-run on the final 2026-09-01 state**. ⭐ The probe is now **wired INTO `run_step.sh`** (it was in no automated path at all, the §1.-244 class), so the walls refresh with every battery. ⚠ **Your battery is the first to exercise that** — check `<TAG>_coherence.log` | `matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"` |
| ⚠ PF | **1 abort**, `PF PHASE-2 PROBE: FAIL`, and it **blocks three further exhibits from running at all** | `dd_twin/probes/pf_phase2_report.txt` |
| batteries | `G0A` (PHASE 0, landed) · `G24A` (the G24 probe — killed and reverted) · `CLEAN2` (cold clone, E7) | `dd_twin/*.done` |
| last three entries | **§1.-245** (PHASE 0-3) · **§1.-246** (the G24 kill) · **§1.-247** (E7 + the pack) | `research/open project issues.md` |

**Read before planning, in this order:** `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` (the
whole state) · `FINDINGS_S1_2_G24_RETRY.md` (the kill, and the lesson that matters most) ·
`FINDINGS_S3_1_NM_VA_DEFLATOR.md` (the ruling PHASE 2 executes).

---

# §D THE LADDER — FOUR PHASES, IN VALUE ORDER

## PHASE 1 — ⭐⭐⭐ THE ONE RULING (E2, and W, and three exhibits)

### S1.1 ADJUDICATE `pf_termpe`'s `AU_PQ` MARGIN

**The measurement, already made and now printed by the probe itself.** `pf_termpe` classifies each
PAC host on the **binary** test `min(|gObs−gR|, |gObs−gN|) < 0.45·|gN−gR|` ⇒ boundary
**2.8125e-03**. `AU_PQ`'s trend-off drift went **2.8205e-03 (distance 1.0028, refused) →
2.7981e-03 (distance 0.9949, accepted)**. **The drift moved 0.79 % and the threshold sits inside
that move.** The spiral did not heal; a binary verdict crossed a knife-edge (trap 62). All five
other hosts sit at **~0.0** on that path, so the ambiguity is `AU_PQ`'s alone.

**The recommendation, with its reasons, so you can overturn it:** **adjudicate the margin at its
measured distance**, recording the arithmetic as the reason. Then `allpass` can go true, and:

- **E2 clears** (0 aborts);
- **Check W becomes re-freezable** — the three PF exhibits regenerate, so the eleven-file manifest
  can be frozen from **ONE** battery set (traps 54/55). Re-freeze with `--register=`, ⚠ flipping
  `SEALED: yes → no`, freezing, then `--seal`;
- **`pf_monetary_irf`, `pf_e2_e3` and `pf_gates_twin` run again** — three exhibits that have not
  been measured since 01:18 on 2026-09-01 and whose tokens describe a **pre-T16** model. ⚠ Expect
  them to have MOVED: `pf_monetary_irf`'s standing *"DIRECTION leg failed, which is a REGRESSION"*
  is a claim about a model that has since moved 115 of 136 legs. **Re-read it before quoting it.**

⚠ **If you would rather fix the instrument than adjudicate the margin**, the better instrument is
a **continuous** test of the spiral (the normalised position of `AU_PQ`'s drift between `gR` and
`gN`) in place of catching an exception. **That changes a control's pass/fail logic**, so prereg it
with a control that must fail, and say plainly that you are replacing a proxy with the thing it
proxies.

⛔ **What you may NOT do:** re-freeze Check W "with a disclosure" while phase-2 fails. Three of the
eleven files cannot regenerate, so the set would be mixed-vintage — the defect the seal exists to
prevent. `MANIFEST.txt` says this at the site.

## PHASE 2 — ⭐⭐ THE ONLY COVERAGE MOVE THAT IS BOTH RULED AND BUILDABLE (E6)

### S2.1 BUILD THE `dfd_ipd` NON-MINING VA DEFLATOR OBSERVABLE

**The data decision is RULED (§1.-245(7)) and the series is already in the repo** —
`data/au_domestic_deflators_q.csv:dfd_ipd`, ABS 5206 Table 5 `A2303726A`, 267 rows 1959Q3-2025Q4,
built by `data/build_domestic_deflators.m`. Its grounds: a controlled test in which **only the
deflator changes** scores it **σ 0.5451 / t 12.88 / R² 0.6145 — GATE-1a PASS**, against the
GDP-IPD's **0.1175 / DW 0.321 — FAIL** (`data/pac_blocks/results_ces_nm_deflator_retest.txt`), and
**production's own `gamma_ulc_nm` / `gamma_uck_nm` were identified against it**, so this is the
§1.-136 FULL FIDELITY direction rather than against it.

⛔⛔ **IT IS A NEW OBSERVABLE, NOT A REPLACEMENT OF `AU_PQ`.** `AU_PQ` is the twin's CPI and is
*correct* where production uses a CPI. What steps 2/5/8 need is a series used where production uses
**`pQ_level_nm`**. The two-way framing of the original question invites exactly this category
error — do not make it.

**Prereg it properly.** It is a `data/` change on a **live** channel most blocks read, so nearly
every leg will move ⇒ full battery + coherence probe + `diff_legs` against a snapshot taken
**BEFORE** + the guard sweep. Predict the **direction** of the price-block legs and give it a
control that can fail. ⚠ **And expect Check Q to fire** — it will, correctly, because
`equivalence_pin.txt`'s notes describe today's legs. Re-measure them; do not silence it.

**Ceiling, stated honestly:** unlock is the packet's **~+24 rows** (steps 2/5/8). The packet reaches
**53.3 % at eight objects** and **59.4 % at twelve**, and **~36 rows are unlocked by no object at
all**. The port does **not** converge to 100 %.

### S2.2 IF S2.1 LANDS, `e_level` BECOMES REACHABLE (+10)
Its PPP leg reads `pQ_level_nm_cyc` — a **SUBST** today, which is why the row sits behind the
deflator blocker. With a real deflator the **PARTIAL** compromise (drop the PPP leg, and with it
production's only level anchor on a random-walk accumulator) may no longer be necessary. **Re-scope
before building** — `research/t16_2026-09-01/FINDINGS_T18_E_LEVEL_SCOPING.md`.

## PHASE 3 — E4's COUNT, WHICH IS INSTRUMENT WORK AND TOUCHES NO MODEL

All three re-baseline a published number, so each needs its own note; none needs a battery.

1. **A read-only Check Z cross-reference in the shock battery** — print *"a Check Z verdict exists
   for this (shock, leg)"* beside an UNATTRIBUTED line. **9 legs.** ⛔ Do NOT copy text into `ATTR`:
   K6 forbids it and it would be a third copy of the same facts.
2. **Collapse duplicate legs.** `unemployment_gap_pp` duplicates `unemployment_rate_pp` on the twin
   side unless the shock moves the NAIRU (`AU_U = AU_UBAR_EFF + AU_U_GAP`, `:2399`), and
   `policy_rate_qtr_pp` is `policy_rate_ann_pp`/4 to 4.0000 ± 0.0003 on both sides in all six
   shocks. **6 legs.**
3. **Gate `tot.unattr` on `sh.primary`**, matching the report's own banner. **1 leg.**

## PHASE 4 — THE STANDING BACKLOG, IF THE BUDGET REACHES IT

- **`ln_Leff_cyc` (+8, the largest single object) NEEDS A RULING BEFORE CODE.** It is an
  adjudicated **SUBST**: the twin already has `AU_ELS_L`, a *different* object, so building
  production's version puts **two disagreeing labour aggregates in one model** — the shape that
  made `supply.m`'s CONTROL L2-C1 refuse `dln_k_nm`. **Expect a guard to refuse it; that refusal is
  the deliverable.**
- **The `beta_ct` / G24 attribution is UNSEPARATED.** §1.-246 measured that the retry does not
  explode and still fails the battery, but **STAGE 8a's contribution and the probe-design
  correction are confounded**. Re-running the **original per-leg probe** on today's model separates
  them — one run, with `AUSPAC_S7G_OFF`.
- **One block check in a fresh clone**, to exercise the path `CLEAN2` did not (§1.-247(3)).

---

# §E PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS**, which are new and which caught a
three-battery-old stale token on their first run.

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ full battery + coherence
probe + `diff_legs` against a **BEFORE** snapshot + the full guard sweep. Measurement-only stages
get a findings memo and no battery.

**Preserve at every landed commit:** PILOT ALL PASS; the three walls; TOTALGAP/INSIDE **at or
better than** pin (99 / 12); the guard sweep with every failure adjudicated; Z's set not growing
unadjudicated; `X` justified.

**Every new document** opens with a `model-sha1` stamp (`python3 dynare/aux/model_facts.py --stamp`).

**At budget end:** rewrite this driver from the state you actually leave, update the evidence pack,
update MEMORY, commit, push. ⭐ **Leave the next session a driver whose §C is true.**

---

# §F COMMANDS + TRAPS

```
zsh dd_twin/aux/run_guard_sweep.sh              # ⭐ THE canonical sweep — 17 guards, list in CODE
zsh dd_twin/run_block_check.sh <block> <TAG>    # ~2 min. DO THIS FIRST — but see trap 63.
zsh dd_twin/run_step.sh <TAG>                   # full battery ~25 min; runs the coherence probe
#                                                 AND the guard sweep INTO <TAG>.done (29 tokens)
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"   # walls 0.013/0.022/0.020
python3 dd_twin/aux/check_pin_freshness.py --selftest    # ⭐ Check Q's five controls
python3 dd_twin/aux/diff_legs.py <before.csv>   # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'
#   ⚠ SEALED: flip MANIFEST's `SEALED: yes` to `no`, freeze, then re-run --seal
python3 dynare/aux/check_paper_dims.py          # Check I after ANY dims move — it WILL fire
```

**Traps** — `research/TRAPS_dd_twin.md`, **1-62**, plus the four earned on 2026-09-01:

- ⭐⭐⭐ **63 — A SINGLE-BLOCK CHECK TRUNCATES A SHARED, GITIGNORED DATABASE.**
  `dd_twin/data/dbase_updated.mat` is built **incrementally by every block in sequence**, but
  `consumption.m:45` loads **`dbase.mat`, the BASE database**, and `:1141` saves `dbase_updated` —
  and consumption runs **FIRST**. So `run_block_check.sh consumption` **resets the shared database
  to base+consumption and discards ten blocks' contributions**. The file is **gitignored**, so
  `git status` stays clean and nothing shows; the next parity exercise dies inside Dynare as
  `dseries::plus: wrong inputs`, naming nothing. **AFTER ANY SINGLE-BLOCK CHECK, RUN A FULL
  `run_pilot` BEFORE ANY EXERCISE THAT READS THE DATABASE.** `run_parity.m` now asserts it by name.
- ⭐⭐⭐ **64 — A RESTRICTION CANNOT BE TESTED ONE ELEMENT AT A TIME.** The 2026-08-29 `beta_ct`
  refusal rested on a per-leg probe that zeroed the other three tilts — breaking the **same
  adding-up restriction** in the opposite direction (aggregate loading −0.2735 against
  production's −1). The explosion it recorded is **not reproducible**. The per-leg method that
  cleanly cleared the other three was the **wrong instrument for the fourth**, because the other
  three are small and that one is not.
- ⭐⭐ **65 — A FIX APPLIED TO ONE FILE IN A FAMILY IS NOT APPLIED TO THE FAMILY.** T1 fixed
  `run_step.sh`'s hardcoded repo root; `run_block_check.sh` carried the identical line for a further
  session, and `BOOTSTRAP.md` had already written the rule it broke.
- ⭐⭐ **66 — A PIN'S VERDICT CAN BE TRUE WHILE ITS NOTE IS FALSE.** Check Z reads that a pin LINE
  exists with a VERDICT and never reads the NOTE. Nine of twenty notes described legs the model no
  longer had, two DENYING the defect they now carry. **Check Q** closes it; brackets are the
  superseded-quote channel.
- **62** a binary guard near its threshold reports a CAUSE it cannot see. **61** a REFUSED leg's LAW
  can still be load-bearing. **60** `wave` relaxes lag edges, `blocker` does not. **59** `diff_legs`
  prints the AFTER verdict, not a transition. **58** a guard that refuses your port **is** the
  finding. **56** build regexes by CONCATENATION. **43** report mtimes are the only proof a gate ran
  — **now printed beside every token**. **54/55** freeze from ONE battery set.

---

# §G NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence it. ⚠ **And read it sceptically** — a probe printed *"the spiral healed
silently"* while its own numbers said the opposite.

⭐ **Correct your own errors in place and keep the wrong version visible.** The three most useful
records of 2026-09-01 are a refuted mechanism, a refuted diagnosis of my own, and a backwards
arm-mapping — each kept with its refutation beside it.

⭐⭐ **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT.** On 2026-09-01 a control refuted my
attribution of an abort (it happened identically without the change), and the full battery refuted
a single-exercise "win". **Both times the control cost minutes and saved a wrong record.**

**The one thing that would waste this session:** shipping a coverage number, or a G10 claim, that a
re-run does not reproduce. E7 now says a re-run *does* reproduce today's numbers — **keep it that
way.**
