# DECISION RULE — PASS 33 (dd-twin driver STAGE 2: GUARD PARITY)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or run.** ⛔ **NOT EDITED AFTER THE RUN** (driver §0
non-negotiable 5). Stage 1 closed at §1.-125; this is Stage 2.

---

## §0 BASELINE, RE-VERIFIED AFTER AN UNEXPECTED MACHINE SHUTDOWN

The session's host shut down between Stage 1's write-up and this rule. **Re-verified before
anything was touched**: eleven battery tokens verbatim against driver §7, Checks **T/U/V/W** all
PASS, every Stage-1 artefact intact on disk (`phase_probe.m` 40,923 bytes, report token
`2 SPEED-EXPLAINED (S-3), 0 FORCING-BOUNDED, 2 STAY RED, 0 VOID`, register §1.-125 present, ledger
row updated, README trap present and the file's tail not truncated). **No S-1.** Recorded because a
crashed write is exactly how a truncated artefact enters a repo looking finished.

## §1 WHAT DONE(4) ASKS, AND THE HONEST FOURTH VERDICT

Driver §1(4): *every guard protecting the production model either (a) has a twin analogue running,
(b) is re-pointed at the twin, or (c) has a recorded retirement verdict naming what stops existing.*

⚠⚠ **THREE VERDICTS ARE NOT ENOUGH TO BE HONEST, AND FORCING A GUARD INTO ONE OF THEM WOULD BE THE
DEFECT THIS DRIVER EXISTS TO PREVENT.** Some production guards protect a question that **still
applies to the twin** and for which **no analogue exists and none is built this pass** — the C21
fragility register is the obvious case. Calling that a "retirement" would be a false claim about
what stops existing; calling it an "analogue" would be a lie. So this pass adds:

* **(d) OPEN** — the question survives the migration, no analogue exists, and one is **not built
  here**. Each (d) is **sized** and named.

**If any (d) remains at the end, STAGE 2 IS REPORTED PARTIAL**, and the ledger names exactly what
is outstanding. Driver §0 non-negotiable 1's principle — *a stage that cannot pass its wall is
reported failing, not helped* — read across to a stage that cannot fully pass its exit.

## §2 THE LEDGER IS DERIVED, NOT TYPED

⚠ **CLAUDE.md's battery list is PROSE and prose goes stale — that is this repo's own dominant
failure mode, and §1.-119 spent a whole pass on an attribution paragraph two rulings out of date.**
The guard inventory is therefore built from **three mechanical sources**, and any disagreement
between them is itself reported:

1. `.githooks/pre-commit` — the checks that actually **block** (`core.hooksPath` is
   `/Users/davidstephan/Documents/AUSPAC/.githooks`, so `.git/hooks/` is inert — verified).
2. `ls dynare/aux/check_*.py`, `ls dynare/gates/*.m`, `dynare/aux/check_tier3_sync.sh`'s LEG
   headers.
3. CLAUDE.md's battery list, used **only** as a cross-check — never as the source.

**A guard present in one source and absent from another is a finding and is printed as one.**

## §3 WHAT GETS BUILT THIS PASS

Already settled by the driver §4 STAGE 2 and **not redone**: Checks **T/U/V/W** exist and run;
Check **N** retires at cutover; **Tier-3 Leg A** and the **frozen-literal drift class** retire for
the same reason (the splice they guard stops existing).

**BUILD: `dd_twin/aux/check_twin_structure.py` — CHECK X**, three sections, MATLAB-free, ratcheted:

* **X-S1 AUTONOMOUS COMPOSITE-TARGET COMPONENTS.** A component whose own equation reads no other
  endogenous can never respond to any shock, however live its weight. ⭑ This closes **the blind
  spot `CLAUDE.md` names for Check J in its own words** — *"catches 'the coefficient is orders of
  magnitude too small' and NOT 'the coefficient is fine but the state never moves'"* — and it has
  **already found a real one**, `AU_PIW_GAP` (§1.-125). **Ratchet**, not threshold: a verdict file
  carries an `EXPECTED`/`OPEN` adjudication per component so the guard fires on the *next* case
  rather than restating the known one, exactly as Check J's own design does.
* **X-S2 DECLARED-BUT-UNREAD NAMES**, the twin's `find_dead_names` equivalent — recomputing
  **Dynare's** question ("does an equation read it?") from the `.mod`, not the tool's weaker
  question ("is it mentioned anywhere?"). This is Check N S3's doctrine, which CLAUDE.md records
  as the fix for `find_dead_names` reporting 0 dead against Dynare's ~99. Ratcheted.
* **X-S3 PERCEIVED-STATE COMPLETION.** Every companion member that is *not* the block's own
  O-target must receive a **realized** law from another block at cherrypick, or be listed as a
  deliberate exception. ⭑ This generalises the §1.-125 finding: six such states are completed and
  **`AU_PIW_GAP` alone is not**. Ratcheted.

**EVERY SECTION NEEDS A VISIBLE-FAILING CONTROL** (driver §0 non-negotiable 6), and **preferably
RETROSPECTIVE** — run against a real historical defect rather than one written for it. X-S1 has one
for free: `AU_PIW_GAP` is a **live, unfixed** instance, so the guard must report it on the current
tree, and the ratchet must be what silences it, not the detector.

## §4 PREDICTIONS

* **P-1** X-S1 finds **exactly one** autonomous component on the current tree, `AU_PIW_GAP`, across
  **seven** composite targets. (Measured at §1.-125 by the phase probe's SECTION 3b; this predicts
  a **standalone re-implementation** reproduces it, which is not the same statement.)
* **P-2** X-S2 finds **more than zero** declared-but-unread names in the twin. ⭑ Genuinely open —
  production's count is ~99 by Dynare's question and 0 by `find_dead_names`', and I do not know the
  twin's.
* **P-3** X-S3 finds `AU_PIW_GAP` and **nothing else** incomplete.
* **P-4** The three inventory sources **disagree** in at least one place. ⭑ Genuinely open. Already
  one candidate: `check_zero_loaded.py` (Check J) is in CLAUDE.md's battery and its cheap-check
  list but appears **nowhere in the hook** — so it is a guard nothing runs automatically.
* **P-5** At least one guard ends at **(d) OPEN**, so Stage 2 reports **PARTIAL**. Named candidate:
  the C21 fragility register.
* **P-6** No battery token moves and Checks T/U/V/W stay green — this pass adds a guard and a
  ledger and touches no model.

## §5 KILL CLAUSES

* **K1** A new section of Check X has **no visible-failing control** → that section does not ship.
* **K2** Any of the eleven battery tokens moves → **S-1**: revert, halt, report.
* **K3** Check T, U, V or W goes red → revert, halt, report.
* **K4** Check X reports a "finding" that turns out to be **already disclosed** in the register,
  `dd_twin/README.md` or the block reports → it is **downgraded to a re-statement and said to be
  one** (the K8 discipline from P32, which fired partially and was worth having).
* **K5** Anything is written outside `dd_twin/aux/`, `dd_twin/probes/` and
  `research/dd_twin_finish_2026-08-23/`, plus the three record files (`research/open project
  issues.md`, `research/NEXT_SESSION_dd_twin_FINISH.md`, `dd_twin/README.md`) → revert.
  ⚠ **This clause is written deliberately wider than P30/P31/P32's**, whose letter I violated with
  five gitignored console logs; the record files and `dd_twin/*.log` are named here rather than
  discovered afterwards.
* **K6** ⭑ **NO GUARD MAY BE SILENCED BY ITS OWN RATCHET IN THE SAME PASS THAT INTRODUCES IT
  WITHOUT THE ADJUDICATION BEING WRITTEN OUT.** A ratchet whose seed file is generated from
  "whatever is there today" is a guard that has never fired — the vacuous-control class of §1.-121.
  Each `EXPECTED` entry must carry a **reason**, and `AU_PIW_GAP` must be seeded **`OPEN`**, not
  `EXPECTED`, because it is an unpaid debt and not an accepted design.
* **K7** No criterion may be a typed absolute tolerance on a quantity whose achievable floor has not
  been measured (carried from P31/P32, where it caught two of my own clauses).

## §6 WHAT THIS PASS MAY AND MAY NOT CHANGE

**MAY**: create `dd_twin/aux/check_twin_structure.py` and its pin/verdict files; write
`research/dd_twin_finish_2026-08-23/GUARD_PARITY_LEDGER.md` and memos; update the three record files.

**MAY NOT**: **fix `AU_PIW_GAP`** — it is a Stage 5 debt with a ruling of its own, and wiring a dead
channel inside a guard-building pass is exactly the "one change at a time" violation §1.-78 records;
touch production; touch `dd_twin/model/`, `dd_twin/blocks/`, `dd_twin/gates/`, `dd_twin/parity/`,
any tolerance, default, wall or ratchet pin of an existing guard; commit, push, branch or stash.
