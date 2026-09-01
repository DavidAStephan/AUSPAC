# next_session.md — THE AUSPAC ENTRY POINT AND THE NEXT SESSION

<!-- repo-head: 73a40b69 + this file's own docs commit (tree CLEAN, pushed) | written: 2026-09-01
     twin: endo 330 (aux 65) | exo 115 | param 683 | mod_sha1 ef004854ab30
     REGIME=0 | COVERAGE 133/377 = 35.3 % -->

**Invoke in a NEW session:** *"read and implement research/next_session.md"*

> ⛔ **THIS FILE SUPERSEDES `research/NEW_SESSION_PROMPT.md`**, which is now a pointer to it.
> There is exactly **one** driver, deliberately: two prose drivers is how a ruling silently
> disappears (§1.-244).
>
> ⚠ **THE PREVIOUS CONTENT OF THIS FILE WAS A 2026-06-09 ENTRY POINT AND WAS THREE MONTHS
> STALE** — it described the three-regime result as "current state", quoted pre-restructure
> paths (`dynare/check_bk_var.m`, now `dynare/gates/`), and predated the entire dd-twin
> programme. It is in git history (last touched `eb2cf60c`). Replaced rather than appended to,
> because a stale orientation at the top of an entry point is read as current.

---

# §0 ORIENTATION — READ IF YOU ARE NEW TO THIS REPO

**AUSPAC** is an Australian replication of the **FR-BDF / ECB-MC** family of semi-structural
**polynomial adjustment cost (PAC)** macro models, multi-industry, with a belief/expectations
layer. **MATLAB R2026a + Dynare 7.0. There is no R here.** Full conventions: `CLAUDE.md`.

**There are two codebases and they are not the same thing:**

| | what it is | status |
|---|---|---|
| `dynare/` | **PRODUCTION.** The monolith `au_pac.mod`, three expectation regimes, the RDP | ⛔ **READ-ONLY in dd-twin work.** A finding *about* it is a finding; an edit is out of scope |
| `dd_twin/` | the **TWIN** — production ported into an ECB-familiar `dd`/perfect-foresight block structure | the active programme |

**Where truth lives** (`CLAUDE.md` has the full table, and it is load-bearing):
- **Model state** (parameter values, wiring) — **the compiled model, never prose.** Use
  `python3 dynare/aux/model_facts.py <name>`; it refuses when its object is stale.
- **Measurements** — the artefact the claim cites. No artefact ⇒ mark `[unverified]`.
- **Rulings** — **`research/open project issues.md`**, and nowhere else. Read it for verdicts,
  **never for values.**

⚠ **Staleness is this project's dominant failure mode.** Every lesson below is a variant of it.

---

# §1 WHERE THINGS STAND — VERIFY BEFORE YOU TOUCH ANYTHING

⭐ **CHECK THIS TABLE FIRST. It costs ten minutes and it is the work.** Three of one earlier
driver's premises were false; the last two drivers' were fully true *because they were checked*.

| | value | re-verify with |
|---|---|---|
| head | last **substantive** commit **`73a40b69`**; expect HEAD to be **one ahead of it by this file's own docs commit alone**, tree CLEAN and pushed. ⭐ Phrased this way on purpose — a driver that names its own hash is stale the moment it is committed | `git status && git log --oneline -10` |
| twin | `endo 330 (aux 65) \| exo 115 \| param 683 \| mod_sha1 ef004854ab30` | `python3 dd_twin/aux/check_repoint_readiness.py` |
| coverage | **133/377 = 35.3 %** | `python3 dd_twin/aux/check_coverage.py` |
| guards | **17 guards, SIXTEEN CLEAN.** Only **X** 1 OPEN (`S4:beta_ct`, pinned with its arithmetic) and **Z** FAIL 33 (all pinned OPEN by design; the ratchet is at ZERO) | `zsh dd_twin/aux/run_guard_sweep.sh` |
| battery | **`E1A`, 0 ABORTS.** PILOT ALL PASS; walls **0.0004 / 0.0072 / 0.0066** vs 0.013/0.022/0.020; TOTALGAP/INSIDE **99 / 12** | `dd_twin/E1A.done` |
| PF | **`PF PHASE-2 PROBE: PASS`** | `dd_twin/probes/pf_phase2_report.txt` |
| **G10** | ⭐ **DECLARED MET** (§1.-254) — E1-E5 + E7 + E8 met, **E6 met as CAPPED** | `research/g10_2026-09-01/G10_EVIDENCE_PACK.md` |
| register | latest **§1.-255**; ⚖ **§1.-254 carries the principal's three rulings** | `research/open project issues.md` |

## 1.1 ⛔⛔ WHAT "G10 DECLARED" DOES AND DOES NOT MEAN

It means the twin is **fit for the uses it states, with its ceiling written down rather than
pending** — the project's own doctrine that *"a ruled cap is a production-ready property; an
unruled one is a hole"*.

⛔ **IT IS NOT A CLAIM THAT THE PORT IS FINISHED, AND QUOTING IT THAT WAY IS THE MOST MISLEADING
SENTENCE AVAILABLE.** Coverage is **35.3 %** against a **ruled** ceiling of **53.3 % at eight
objects, 59.4 % at twelve, and ~36 rows unlocked by no object at all. THE PORT DOES NOT CONVERGE
TO 100 %.**

⚠ **Still true and disclosed at every read:** `pf_monetary_irf`'s **DIRECTION leg fails**; **X**
carries 1 OPEN; **Z** carries 33 OPEN by design; and **R6 stands — a PF path certifies EXISTENCE
only, never parity or uniqueness.** No pin, battery item or conformance verdict may cite a PF path
where a stochastic object exists.

---

# §2 THE AUTHORIZATION

**Standing, 2026-09-01, verbatim:**

> *"write a promt.md file for a new session that goes as far as possible in making the twin
> version production ready. write into the instructions that it should implement as it
> recommends, without pausing for review, the workflow should be super long and detailed"*

**And the ruling that set the current job (§1.-254), verbatim:** presented with three decisions,
the principal answered **"implement what you recommend"** — adopting: **G10 declared**, **the
`AU_PQ` split bought**, **`ln_Leff_cyc` refused**.

**Implement as you recommend, without pausing for review.**

## 2.1 THE FENCES — NON-NEGOTIABLE

- ⛔ **`dynare/` IS READ-ONLY.**
- ⛔ **Closed items stay closed** (register §5). `theta_dem` LOCKED. `alpha_c_r=0` load-bearing.
- ⛔ **`ln_Leff_cyc` IS REFUSED** (§1.-254(3)). Do not build it: the twin already carries
  `AU_ELS_L`, so production's would put **two disagreeing labour aggregates in one model** — worse
  than the SUBST row it would close. **The refusal is the deliverable.**
- ⛔ **NEVER TUNE INTO A COMPARATOR BAND.** Comparators oblige you to **re-verify and disclose**;
  gate **walls** block. **Test: does a gate script compute a pass/fail flag from it?** If it is
  only *printed beside* a number, it is a comparator.
- ⛔ **Never impose a stylised fact against a significant estimate** — and never the reverse.
- ⛔ **A stage that trips a stopping condition is REVERTED, NOT SHIPPED — and the ladder
  CONTINUES.** The one case that ends the session: **the revert does not restore the green state.**
- ⛔ **Never commit, push, branch or stash unless asked** — except that this programme's standing
  practice is **commit + push per LANDED stage, on the green state, register entry in the same
  commit.** Subagents leave the tree dirty and report.

---

# §3 THE JOB — **BUILD THE `AU_PQ` SPLIT**

⛔ **READ `research/deflator_2026-09-01/DESIGN_AU_PQ_SPLIT.md` FIRST.** It is the full
specification and **supersedes every earlier sequencing of this work, including §1.-254(2)'s.**
**Do not re-derive it.**

## 3.1 WHY — AND IT IS FIDELITY, NOT A COVERAGE NUMBER

The twin's price PAC equation (`consumption_joint.mod:2096`) **already IS** production's
`pQ_level_nm` equation (`au_pac.mod:2211`), ported term for term — including `gamma_ulc_nm`
(`au_pq_ulc_sr`), `gamma_uck_nm` (`au_pq_uck_sr`) and `b2_pQ` (`au_pq_ygap_sr`) — **but hosted on
`AU_PQ`, which is `au_cpi`.** ⭐ And those coefficients are the ones the 2026-06-02 retest rescued
**by switching the deflator to `dfd_ipd`** (σ 0.1175 → 0.5451, GATE-1a PASS).

⇒ **The twin applies coefficients identified against `dfd_ipd` to a CPI.** That is a live object
mismatch in the price block. The **~+24 rows (35.3 % → ~41.6 %) are a side effect of fixing it.**

## 3.2 WHAT IS ALREADY DONE — DO NOT REDO IT

- ✅ **The series exists and is INERT.** `AU_PQ_NM` (ABS 5206 Table 5 DFD IPD `A2303726A`, the
  §1.-245(7) **ruled** substitute) is built in `build_dbase.m` and carried in the dbase.
  **`diff_legs` was 136 legs IDENTICAL on its landing commit**, so the data introduction is
  already excluded from anything the swap moves. ⭐ **That was deliberate: it makes the swap
  attributable.**
- ✅ **The reader adjudication is complete, and it MEASURED a surprise.**

| `AU_PQ` reader | line | ruling |
|---|---|---|
| `AU_PIBAR` | 1817 | ✅ **stays** — CPI, and production's `pibar_au` reads the CPI composite |
| `AU_PI_GAP` | 1820 | ✅ **stays** — CPI |
| `AU_HH_DIR` | 2561 | ⭐ **STAYS** — production's `alpha_c_wb` leg is `(pi_w − **pi_c**)/100 + diff(ln_n_level)`, i.e. real wage-bill growth on the **CONSUMPTION** deflator |
| the price PAC equation | 2096 | ⛔ **MOVES** to `AU_PQ_NM` |
| `AU_RW_L` | 2153 | ⛔ **MOVES** — `au_pac.mod:3192` is `rw_gap = pi_w − **piQ_dom** − dln_prod`, the real **PRODUCT** wage |
| `AU_W_O` | 2156 | ⛔ **MOVES** — `au_w_hom = au_w_prod_tr = 1` exactly, so it *is* `AU_RW_L`'s target. ⚠ **read by NO equation — reporting-only**, so it cannot move a solve |

## 3.3 ⛔⛔ THE SEQUENCE EARLIER DRIVERS WROTE IS **WRONG**

They said *"move `AU_RW_L` alone first — it is not a PAC re-hosting, so the smallest real move."*
**It is not viable.** `AU_RW_L` cannot deflate by `AU_PQ_NM` until `AU_PQ_NM` **has a law**, and
making it exogenous leaves **a wage block whose deflator cannot respond to a shock.**

⭐⭐⭐ **AND THE MEASUREMENT THAT SETTLES THE SHAPE** — `au_pac.mod:3063`:

```
pi_c = rho_pc*pi_c(-1)
     + (1-rho_pc)*( (1-omega_pc)*( w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g )
                    + omega_pc*pi_m_ne )
     + b_ECM_pc*(p_C_star_level(-1) - p_C_level(-1)) + alpha_GST*tau_GST_gap + eps_pc
```

**In production the CPI RIDES the VA deflator: `pQ_level_nm` is UPSTREAM, `pi_c` DOWNSTREAM.
The twin has that INVERTED** — its CPI *is* the PAC host and it has no VA deflator at all.

⇒ **The split is the INSERTION OF THE MISSING UPSTREAM OBJECT plus a NEW DOWNSTREAM CPI LAW the
twin does not have. It is ONE stage, not three.**

## 3.4 THE STAGE

| # | change |
|---|---|
| 1 | `AU_PQ_NM` becomes **endogenous**, hosted by the **existing** price PAC equation (`:2096` re-pointed), with its own target |
| 2 | **NEW** law for `AU_PQ`: production's `pi_c` form, riding `AU_PQ_NM` + `AU_PI_M` |
| 3 | `AU_RW_L` and `AU_W_O` re-pointed to `AU_PQ_NM` |
| 4 | belief layer for the re-hosted block: **h-vector, `kappa_*_gn`, Tier-3 Leg A** — the expensive part |
| 5 | histories — ✅ **already done.** `AU_PQ_NM` ← `dfd_ipd`, `AU_PQ` ← `au_cpi`. Nothing to do |

**Debts to DISCLOSE, not close:**
- `b_ECM_pc`'s anchor is `p_C_star_level = (1−omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level`, and
  the twin has **no `p_M_ne_level`** ⇒ the leg is **DROPPED and the row lands PARTIAL, not PORT**
  (trap 11: drop only when an object *cannot* exist — and say so).
- `AU_PI_M` is a **frozen varexo** (one of Check F's remaining two).
- The **expenditure-vs-value-added wedge** on `dfd_ipd` stays open **by ruling** (§1.-245(7)).

## 3.5 HOW TO RUN IT

⭐ **PREREG IT FIRST, BEFORE ANY EDIT** — `research/<topic>_<date>/PREREG_*.md`, with a
`model-sha1` stamp, **predictions with bands in the units the instrument reports**, explicit
**kill clauses**, and **at least one control that can be SEEN TO FAIL**. Include a prediction on
the **DIRECTION** of the price-block legs.

⚠ **Essentially every leg will move. That is expected — and it must be ADJUDICATED, not absorbed.**
Snapshot `equivalence_legs.csv` **before** any edit and diff against it.

⛔ **Expect Checks Q, Z, U, M, B and F to fire. Each is right to.** Adjudicate in the pin **with a
reason**; **never silence one.** ⚠ And **RETIRE, do not re-hash**, the `SCOPED` line in
`twin_claims_pin.txt` for `build_dbase.m|AU_PQ` — it carries a **stated expiry**, and the moment
`AU_PQ_NM` has readers the claim it guards becomes **FALSE**.

## 3.6 ✅ CLOSED — DO NOT RE-OPEN

1. **`AUSPAC_S7G_G24_PERLEG` is built and run** (§1.-255). The G24 separation is **complete**: the
   explosion **reproduces** on today's model (`tot_parking: the no-shock baseline does not solve at
   any probe horizon` — *verbatim* the 2026-08-29 symptom), so STAGE 8a's contribution is **NIL by
   both arithmetic and measurement**. ⛔ **`S4:beta_ct` STAYS OPEN AND AT ZERO** — what is settled
   is *why the probe exploded*, not whether the leg can be carried, and its other named substitute
   (`AU_HH_OCOR_L` for de-drifted `ln_QN_cyc`) is untouched. **Check X's 1 OPEN is the CORRECT
   state; do not tidy it away.**
2. **`ln_Leff_cyc` is REFUSED** by ruling (§1.-254(3)). The row stays **SUBST permanently.**

## 3.7 IF THE SPLIT IS NOT ATTEMPTED — THE HONEST ALTERNATIVE

**Stop, and say so.** Coverage stays 35.3 %, the cap is already ruled and priced, and **G10 is
already declared.** There is no version of this work that "finishes" — and a plan implying
otherwise is wrong.

---

# §4 PROTOCOL

**One stage at a time. ONE MATLAB AT A TIME.** Batteries in the background, polling the `.done`
token — **ABORT lines first, then the `[mm-dd HH:MM]` STAMPS.**

**Any edit to `blocks/`, `data/`, `simulation/` or `twin_baseline`** ⇒ **full battery + coherence
probe + `diff_legs` against a BEFORE snapshot + the full guard sweep.**

⚠ **Trap 63 and its other half:** `dd_twin/data/dbase_updated.mat` can be **TRUNCATED** by a
single-block check (`consumption.m` loads the BASE `dbase.mat` and re-saves, discarding ten
blocks' contributions — and it is **gitignored**, so `git status` stays clean) **and ABSENT
ENTIRELY** in a fresh clone. `run_block_check.sh` now refuses with a named reason and exit 2 when
it is missing. **After ANY single-block check, run a full `run_pilot`.**

**Preserve at every landed commit:** PILOT ALL PASS · the three walls · TOTALGAP/INSIDE **at or
better than 99 / 12** · the guard sweep with **every failure adjudicated** · Z's set not growing
unadjudicated · `X` justified.

**Every new document** opens with a `model-sha1` stamp: `python3 dynare/aux/model_facts.py --stamp`.

**At budget end:** rewrite **this file** from the state you actually leave, update the evidence
pack, update MEMORY, commit, push. ⭐ **Leave the next session a file whose §1 is true.**

---

# §5 COMMANDS

```
zsh dd_twin/aux/run_guard_sweep.sh                        # 17 guards, the list is in CODE
zsh dd_twin/run_step.sh <TAG>                             # full battery + coherence probe + sweep
matlab -batch "run('dd_twin/probes/run_pf_battery.m')"    # the PF half alone (~15 min)
zsh dd_twin/run_block_check.sh <block> <TAG>              # ⚠ then run a full run_pilot (trap 63)
python3 dd_twin/aux/diff_legs.py <before.csv>             # snapshot equivalence_legs.csv FIRST
python3 dd_twin/aux/check_pin_freshness.py --selftest     # Check Q's five controls
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'   # ⚠ unseal -> freeze -> --seal
python3 dynare/aux/model_facts.py --stamp                 # front matter for a new doc
```

⚠ **MATLAB is not on PATH:** `/Applications/MATLAB_R2026a.app/bin/matlab`. Runs are slow — use
generous timeouts or background them. ⚠ **MATLAB segfaults at TEARDOWN after a PF run** (§1.-66) —
**the exit code is not the verdict; the report token is.**

---

# §6 TRAPS THAT WILL BITE — `research/TRAPS_dd_twin.md` 1-66, PLUS THESE

- ⭐⭐⭐ **A GUARD COMPARING PROSE TO A GENERATED REPORT IS BLIND WHILE THAT REPORT'S GENERATOR IS
  BLOCKED.** Check U was PASS for four batteries because it compared a **stale claim against a
  stale report** and found agreement (§1.-249(8)).
- ⭐⭐⭐ **A RUNNER THAT PRINTS A TOKEN WITHOUT ITS MTIME REPORTS GIT'S ANSWER AS ITS OWN.**
  `run_block_check.sh` did exactly that in a cold clone: block **ABORTED**, exit **0**, summary
  green, token read from the committed file (§1.-252). **Both are trap 43's family.**
- ⭐⭐ **A FIX APPLIED TO ONE FILE IN A FAMILY IS NOT APPLIED TO THE FAMILY** — and
  `run_block_check.sh` has been the straggler **twice**. The family is `run_step.sh`,
  `run_guard_sweep.sh`, `run_block_check.sh`: **enumerate it in the commit.**
- ⭐⭐ **THE CURE FOR AN OVER-STRICT GUARD IS A NAMED PURPOSE, NOT A RELAXED GUARD** (§1.-255).
  When a probe needs a configuration an assert forbids, add a **named switch that declares it** and
  give it **its own, stricter control**. **Never defeat the assert** — least of all to obtain a
  result you have already predicted.
- ⭐⭐ **SOME "ONE RUN" QUESTIONS ARE ARITHMETIC.** §1.-253's confound was settled by summing four
  compiled parameters. **Ask whether the measurement needs a solve before you spend a battery.**
- ⚠ **A SHADOWED VARIABLE IN A 1,250-LINE BUILDER IS INVISIBLE IN A DIFF OF THE LINES YOU ADDED**
  (`P` was nearly clobbered in `build_dbase.m`, §1.-251(7)).
- ⚠ **56** build regexes by **concatenation**, never `sprintf` — and a **Python heredoc halves
  backslashes**, so write MATLAB through a *quoted shell* heredoc.
- ⚠ **35/41** a block compiles against its OWN `.mod`. **40** two unit classes (percent vs
  fraction), every bridge **visible**. **54/55** freeze from **ONE** battery set. **58** a guard
  that refuses your port **is the finding**.

---

# §7 NON-NEGOTIABLES

Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`, and **do not let an inference wear
a measurement's confidence.**

⭐ **A guard firing on your change is the guard WORKING.** Adjudicate it in the pin **with a
reason**; never silence it. ⚠ **And read it sceptically** — a probe once printed *"the spiral
healed silently"* while its own numbers said the opposite.

⭐ **Correct your own errors in place and keep the wrong version visible.** The most useful records
of 2026-09-01 are **three refuted readings** and an **over-count corrected in the evidence pack's
own headline**.

⭐⭐ **RUN THE CONTROL BEFORE YOU BELIEVE THE RESULT**, and **reason over ALL the legs you
measured, not the one that suggested the hypothesis** — a `beta_ct` retry once looked like a 7.8×
win on its motivating leg while the full battery showed **+10 sign misses and two broken ratchets**.

⭐⭐ **PREFER A PROBE SWITCH TO AN EDIT — AND A CLONE TO A PROBE SWITCH.** A switch has nothing to
revert; a cold clone has nothing to revert *at all*.

**The one thing that would waste the next session:** starting the split as if it were wiring, or
re-deriving a specification that already exists. **Read `DESIGN_AU_PQ_SPLIT.md` first — it is ONE
stage, and `AU_HH_DIR` does NOT move.**
