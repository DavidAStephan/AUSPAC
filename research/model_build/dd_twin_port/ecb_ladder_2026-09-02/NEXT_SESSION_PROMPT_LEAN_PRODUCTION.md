<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# NEXT SESSION — the LEAN ladder to a production-ready dd-twin

**Read this file only.** It carries the workflow, the state and the queue. Do not read the old
`NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md`, the SYNTHESIS body, or any prior adjudication
unless a row you are working sends you there.

---

## §0 WHY THIS WORKFLOW CHANGED — read this before you write anything

The previous workflow produced **55 KB of prose for one row whose code change was 36 lines**
(`ADJUDICATION_4C_H5_L41A.md` 28 KB + `DIGEST_4C_H5_L41A.md` 18 KB + prereg 9 KB). Four documents
said the same thing in different words: a digest restating a machine-written report, an
adjudication restating the digest, a register entry restating the adjudication, a SYNTHESIS
paragraph restating the register entry. **That is what fills a context window, and it bought
nothing** — every real defect last session was caught by a *pre-registered prediction firing* or a
*verifier read*, never by the restating.

**The rule that replaces it: THE MACHINE WRITES THE EVIDENCE, YOU WRITE ONLY THE VERDICT.**
The battery/probe report already carries every number with a line reference. Never retype it.

### Hard budgets — these are walls, not guidance
| artefact | cap | note |
|---|---|---|
| `ROW_<id>.md` (prereg + verdict, ONE file, appended) | **60 lines total** | the row's only new prose |
| register entry | **8 lines** | links `ROW_<id>.md`; never restates it |
| subagent brief | **15 lines** | |
| subagent return | **25 lines** | say so in the brief |
| SYNTHESIS | **one paragraph per SESSION**, not per row | |
| session report | **only if a phase closes** | |

**ABOLISHED:** the per-row digest, the per-row adjudication, the per-row SYNTHESIS addendum, the
per-row session report, and re-pasting clause 3. If you feel one is needed, you are wrong — the
report is on disk and the register entry links it.

**Context discipline:** never `cat` a report into the conversation — `grep` the lines you need.
Never read a full digest. Never paste a diff you have already summarised. At most **2 subagent
calls per row** (build, verify).

---

## §1 THE LEAN LADDER — one row, start to finish

1. **PREREG** — you write `research/model_build/dd_twin_port/lean/ROW_<id>.md`, ≤ 30 lines, first line the output of
   `python3 dynare/aux/model_facts.py --stamp` (pre-commit Check G asks for it): object (3 lines), the edit list
   with `file:line` anchors, a prediction table (≤ 8 rows, each with a band and "what else would
   produce this number"), the tag, and the line
   `Clauses: dd_twin/aux/STANDING_CLAUSES.md @ <sha>` — **cite, never paste**.
2. **BUILD** — one `ladder-coder` call. Snapshot the files it will touch to
   `research/model_build/dd_twin_port/lean/snap_<id>/` with a `HASHES.txt` of their HEAD blobs.
3. **PRE-BATTERY CHECK** — `python3 dd_twin/aux/check_stage.py <id>` (build it in row 0). It is a
   SCRIPT, not an agent: anchors occur exactly once, the diff touches only the declared files,
   the clause citation's sha matches, snapshot hashes equal HEAD, no pin ROW edited, `dynare/`
   clean. **This replaces last session's pre-battery verifier read.**
4. **RUN** — `zsh dd_twin/run_step.sh <TAG>` for a LIVE stage; the probe's own runner for a probe.
   ONE MATLAB at a time, always.
5. **VERDICT** — you append to `ROW_<id>.md`, ≤ 30 lines: the prediction table with MET/MISSED and
   a `report:line` each, one clause line, `LAND` or `REVERT`, pins moved, what stays open.
6. **VERIFY** — one `ladder-verifier` call, **after** the run, on `ROW_<id>.md` + the report.
   ≤ 25 lines back. It caught a 100× unit mislabel and three false narrative claims last session;
   it stays.
7. **FILE + COMMIT** — register entry (≤ 8 lines), ledger cell, commit. One commit per row.

**On a REVERT:** restore from `snap_<id>/` by file copy, print hash-equality to HEAD, and say so
in the verdict. Never `git checkout`.

---

## §2 STATE (verify, do not trust)

- HEAD **`a7b7011d`**, tree clean, `origin/main` in sync.
- Twin: **endo 373 (aux 66) | exo 122 | param 738 | `mod_sha1 737d70bf9331`**. Battery of record
  **`L42A`**. Register head **§1.-342** (next entry **§1.-343**). Next battery tags **`L43A`** on.
- Guards: all PASS except **Check Z FAIL (41)** — every one a deliberately-pinned OPEN defect —
  and **Check BR FAIL (1)**, backlog by design. Both unchanged for several sessions.
- ⛔ **Never commit** `dd_twin/L35A.done`, `L37A.done`, `L37B.done`, `L38A.done`, `L38B.done` —
  aborted battery tokens, permanently untracked.
- `dynare/` is **READ-ONLY**. A production defect becomes a ticket, never an edit.
- MATLAB: `/Applications/MATLAB_R2026a.app/bin/matlab`, **one at a time**, background, poll.

---

## §3 THE QUEUE — in order. Everything is blocked on rulings, so ruling comes first.

### ROW 0 — ✅ ALREADY DONE (2026-09-07, committed with this prompt). Verify, do not rebuild.
`dd_twin/aux/STANDING_CLAUSES.md` — clause 3's two sentences pasted **once**, `diff`-verified
byte-identical to `PREREG_1_9_T20_TARGET_LAG.md:40-41`, plus the R8-EMPTY status, the §1.-299
refinement and the other four clauses in one line each. **APPEND-ONLY**; sha `10cca76e`.
`dd_twin/aux/check_stage.py` — S1 scope · S2 clause-sha · S3 snapshot==HEAD · S4 no live pin row
edited at build time · S5 `dynare/` clean. Demonstrated to FAIL on a wrong clause sha and on a
missing row file. ⚠ It is **per-row and takes an argument**, so it is NOT in `run_guard_sweep.sh`
— run it at §1 step 3. `research/model_build/dd_twin_port/lean/ROW_0.md` is the worked example of the row-file format;
copy it. **First real row is ROW 1.**

### ROW 1 — THE RULINGS SWEEP (one row, one register entry, no battery)
Eleven rulings block everything. Take them **provisionally** under the standing no-pause
authorisation, each with a one-line reversal path, in **one** `ROW_rulings.md` ≤ 60 lines.
Recommended dispositions — change any you can justify from the model:

| ruling | take | why |
|---|---|---|
| **R21** | **(i) CLOSED NEGATIVE** | measured: costs the twin nothing today; ρ=0.90 would be a second deliberate divergence from production |
| **R22** | **(a) as INTERIM, (β) filed as row `3.8C`** | (β) is the only faithful repair and is a large stage; (a) unblocks the ladder now |
| **R2, R14, R16, R17** | scoring/pin mechanics — take the reading already used in practice | each is a convention the ladder has been applying implicitly; write it down |
| **R6** | Check W re-freeze scope as R12-P named it | mechanical |
| **R1, R4, R5** | the evidence is filed; take the cheapest option that keeps the row moving | R5 is a **production ticket**, not a twin change |

**Do not** take a ruling that changes a model coefficient without a measurement behind it.

### ROW 2+ — the ladder, once ROW 1 unblocks it
**Phase 3 (the parked FX/rlong cluster) — the largest remaining gap:** `3.3b` → `3.7` → `3.4` →
`3.5` → `3.6`. Phase 3 is PARKED at §1.-324; ROW 1 must un-park it explicitly or say why not.
**Phase 4 remainder:** `4b-M1` → `4b-M2` → `4b-M3`.
**Phase 5 (needs Phase 3 landed):** `5.1` → `5.2` → `5.3` → `5.4`.
**Phase 6:** re-estimate speeds/short-run, then the cutover memo.
**Standing, any time, cheap:** drive **Check Z's 41** down (each is an adjudicated OPEN defect —
some are now stale and closable); **Check BR's 1**; **C-H8's structural negative** (perturb
`build_joint_mce.m`'s own anchor, ~10 lines); **row `3.8C`** if R22 takes (β).

---

## §4 WHAT "PRODUCTION READY" MEANS HERE — the acceptance list

G10 was declared MET for its stated scope at §1.-254 with coverage **CAPPED and ruled**. The twin
is production-ready for the RDP when **all** of these hold, and the session's job is to close them:

1. Phase 3 LANDED with findings, or each of its rows closed-negative with a measured reason.
2. Every Phase 4 row LANDED, RULED or measured-omission.
3. Phase 5's exhibits built, every OUTSIDE band carrying a named cause.
4. Phase 6 estimation landed under its cutover memo, or the phase PARKED with the finding.
5. At every landed commit: PILOT ALL PASS · BGP walls · PF every host OWN · `fx_ok` R0+PF+HY ·
   the three `fx_phase` ratchets · TOTALGAP/INSIDE at pin or re-pinned with a reason ·
   Check Z's set all pinned · **C T U Q H O MJ MF BR** PASS.
6. No open ruling blocking a row, and every provisional ruling carrying its reversal path.

---

## §5 THE FIVE TRAPS THAT COST TIME LAST SESSION — do not re-pay them

1. ⭐ **The half-pair trap.** A decomposition printing a term's two halves side by side gets read as
   one half. Three documents quoted a `net*` coefficient as the model's behaviour and built a
   repair on it that would have moved the leg **away**. **When a printed pair cancels, print the
   residue.**
2. ⭐ **Offer the refusal.** Every scoping brief must say *"NOT PORTABLE is an acceptable answer and
   I will act on it."* That sentence prevented a wrong stage.
3. **Derive a comparison wall from the precision of the source you compare against.** Never type
   one. Two batteries and one probe run died on walls finer than the print they compared to.
4. **Boundary is not object.** Splitting a statistic at a window boundary is not splitting it into
   its objects. Print each object at its own identifying coordinate.
5. **Units travel as a word.** A number transcribed from a probe into a memo loses its unit class.
   A 100× mislabel reached a ruling memo's own table last session.

---

## §6 HOW TO WORK

Autonomous, no pause for review. Provisional rulings under the standing authorisation, each with
a reversal path. Commit per landed/reverted/ruled row. Never `git checkout`/`restore`/`stash`.
Comparator bands are WARNINGS — re-verify and disclose, never tune. Gate walls BLOCK.
Closed items are never re-litigated. If a row's premise turns out to be false, **say so and stop
the row** — that is a result, and last session it was the most valuable one.
