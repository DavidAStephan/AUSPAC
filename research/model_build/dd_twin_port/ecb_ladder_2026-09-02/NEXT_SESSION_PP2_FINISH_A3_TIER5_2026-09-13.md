<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: 93aef530 (origin/main level) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# NEXT SESSION — FINISH ROW PP2, THEN A(iii)'s MEASUREMENT, THEN THE TIER 5 QUESTION

**Read `research/open project issues.md` §1.-390..§1.-399 first, then this.** Landing page for the FX chain's state is
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/EXIT_BELIEF_STATES_2026-09-12.md` (§5 and §5b are current).

## 0. HOW TO WORK — binding
- **Finish it yourself; do not pause for review.** Rulings the work needs are yours to take as §5(4) provisional rulings
  (options · taken · falsifier · reversal) appended to `PROVISIONAL_RULINGS.md`, which is **APPEND-ONLY** — a reversed
  ruling is struck, never edited. Highest id today is **R38a**; next free is **R39**. Next register entry is **§1.-400**.
- **Row cycle, every row:** PREREG `research/model_build/dd_twin_port/lean/ROW_<id>.md` (**≤ 60 lines**; predictions WITH BANDS; at least one
  control that can be **SEEN TO FAIL**) → BUILD → `python3 dd_twin/aux/check_stage.py <id>` must **PASS** → RUN →
  VERDICT → **one `ladder-verifier` call on `opus`** (a second only when a STOP changes a conclusion) → FILE + COMMIT.
- **Commit once per row** (row file, evidence, snapshot, register entry, ledger row where one is owed, in that commit).
  ⚖ **PUSHING IS AUTHORISED** for this line of work by the principal's instruction of 2026-09-12 (`git push origin main`,
  verify by ref, never force). This overrides CLAUDE.md's default and the earlier drivers' "never push".
- The prereg is **immutable once a run starts** — correct it in the verdict, never in place. Edit files by exact unique
  strings. Revert is a **file copy** from the row's snapshot; **never** `git checkout/restore/stash`. `dynare/` is read-only.
- **Before any battery:** the cheap dry run, `zsh dd_twin/probes/clause3_dryrun.sh [--watch …] [--probe FILE]`. Batteries
  run in the background, **one MATLAB process at a time** (`until ! pgrep -f MATLAB_maca64; do sleep 20; done` first —
  the principal's own MCT-PCE job shares the machine).

## 1. THE TREE IS DIRTY — ROW PP2 IS UNCOMMITTED AND HAS FOUR KNOWN-WRONG LINES
`HEAD = 93aef530`, level with `origin/main`. Uncommitted: `research/model_build/dd_twin_port/lean/ROW_PP2.md`, `research/model_build/dd_twin_port/lean/snap_PP2/`,
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_PP2_evidence/`, and modifications to `PROVISIONAL_RULINGS.md` (appended **R38a**) and
`research/open project issues.md` (**§1.-399**). **Nothing under `dd_twin/` or `dynare/` is modified — keep it that way.**

PP2's finding is sound and must not be re-opened: Check PP's `:25` OPEN finding stands, on a **corrected basis** — no
*measuring run* writes `equivalence_pin.txt`; its one writer is `apply_0_7.py` (`:16`, `:279`), a one-shot patcher with
hand-transcribed literals and **no provenance stamp**, so `check_stage` S4's demand is still unsatisfiable. **Its census
was wrong four times**, each caught by the verifier, and the fourth correction is **not yet applied**:

| # | fix | detail |
|---|---|---|
| 1 | **the census script** `ROW_PP2_evidence/pin_write_census.py` | add a **fifth idiom**: a pin path bound at the CALL SITE and written through a parameter (`fopen(pinfile,'w')`) — that is how `repin_hy_row.m:175` and `repin_ruled_row.m:171` write the live FX pins, handed in from `monetary_irf.m:398/:475`, `hyb_monetary_irf.m:621/:695`, `pf_monetary_irf.m:339`. **Exclude fixture-only writers**: `repin_hy_row_control.m` writes `tempname` dirs (`:27`, `:38-40`), never a live pin, and is wrongly included today. Re-run, regenerate `pin_write_census_output.txt`. |
| 2 | **`ROW_PP2.md` lines 18 and 33-34** | `other` bucket → **12 pairs / 8 scripts**, total → **24 pairs / 17 scripts** (patcher split 12/9 is verified and unchanged). Name `repin_hy_row.m`/`repin_ruled_row.m` as the repo's **only stamped** writers (`# RE-PIN … \| dir NO-GROW`); delete the claim that `repin_hy_row_control.m` writes the FX pins. Disclose this as the **fourth** census error, caught by the verifier. |
| 3 | **§1.-399** | its **headline** still says "TEN `apply_*` WRITE-PATHS ACROSS FIVE LIVE PIN FILES", its closing "all ten write-paths", its C2 line "found the ten patchers" — all three contradict the same entry's 12/9 and R38a's "scope by the artefact, not that list". Fix all three to **12 patcher pairs / 9 scripts** and artefact-scoping. |
| 4 | **R38a** | its total **22/16 → 24/17**. Amend the row you appended (still uncommitted, so this is not an append-only breach); keep it amending **ground (2) only**, with R38 byte-unchanged. |

Then: ROW_PP2 **≤ 60 lines**; `check_stage.py PP2` PASS; `check_pin_provenance.py` PASS; its control **9/9 True**;
`check_workflow_status.py` PASS; `git diff HEAD -- dd_twin/ dynare/` **empty**; figures agree across ROW_PP2 / §1.-399 /
R38a. **Then one verifier read** (the census has been wrong four times — it must be re-derived, not assumed), commit, push.

## 2. ROW A3 — WHAT A MAGNITUDE-AWARE RATCHET WOULD HAVE SCORED (the live queue's top item)
A(iii) is **FILED** at §1.-398 and cannot be ruled on without this. **Archived artefacts only — no MATLAB, no battery.**
- **The motivating measurement, already taken:** under row 3.7 `tiers_missed` **FELL 3587 → 3251** while the count ratchet
  ROSE (TOTALGAP 103→105, INSIDE 22→20); under 3.8C it **ROSE to 4110**. The two measures **disagree in sign on both rows**.
- **Do:** for each of the seven reverted rows, score `tiers_missed` (and the INSIDE/TOTALGAP counts) from its own committed
  `equivalence_legs.csv` — the T2.1 replay pattern (`dd_twin/aux/revert_replay.py` is the precedent, `L55A_evidence/`,
  `ROW_3_7_evidence/dryrun_clause3/`, `L34A`/`L35B` archives). Report **which verdicts a magnitude-aware ratchet would
  change**, and **name the legs** that drive each change.
- **Pre-register the honest failure mode:** if it exonerates nothing, A(iii) is inert for the historical set and the count
  ratchet is vindicated — say so plainly rather than re-scoping. Controls: the replay must reproduce each row's **recorded**
  clause-2 numbers before any new metric is quoted (else the reader is a different object), and one control seen to fail.
- ⛔ **It rules nothing.** A(iii) stays the principal's; this row only supplies the evidence.

## 3. THE TIER 5 QUESTION — for the principal, not to be answered by a row
`WORKFLOW_dd_twin_COMPLETION_2026-09-08.md` orders Tier 5 (39 ABSENT/DEFERRED, 71 PARTIAL) **after** Tiers 3–4, because
those equations' inputs are SUBST. Tier 3 has now failed twice and is **re-parked with no authorised attempt**. So either
the ordering stands and the port is finished for now, or Tier 5 becomes the live queue. **File it; do not start T5.**

## 4. STANDING OWED, none of it authorised here
- **R36's falsifier limb two** (zero-level NFA histories) — needs a 3.7-shaped dry run, which R32's spent attempt forbids.
- **HY `fx_q1` and `fx_phase` tightenings** — owed to an armed landing battery; both HY pins *shrank* under 3.7.
- **A real fix for the patcher write-paths** — a **ruling-scoped armed writer** (the `repin_ruled_row.m` pattern) or a
  **format change** moving ratchet baselines out of value-position rows, **scoped by the census artefact**. The principal's.
- **§1.-374 and `pin_provenance_pin.txt:25`** carry the stale "no writer at all / all ten referencing scripts only read it".
  Correcting `:25` needs a run-written stamp S4 has no path for — that is the finding, not a task.

## 5. NOT AUTHORISED
- Re-opening **R14(iii)** (refused §1.-343, confirmed §1.-346, re-affirmed §1.-398 R14(iii)-b). It is the class that kills
  row 3.7 and the class that adds 2 of 3.8C's 7 re-scored kills. **Only the principal may move it.**
- Setting **R37a**'s tolerance above **zero**, or setting it after a run that it would decide.
- Re-attempting **3.7** or building **3.2c** (R32's one attempt is spent; a 3.7-shaped row reverts on clauses **1, 2 and 3**).
- Writing `TOTALGAP`/`INSIDE` outside a 3.7-shaped **landing commit** (R38), or hand-editing **any** live pin row.
- Adding a **fourth PIN-CLASS**, giving `equivalence_pin.txt` a **routine** writer, or widening any guard, wall, tolerance
  or ratchet to make a stage pass. **Weakening a kill clause so a parked stage can pass is clause 4's forbidden move one
  level up** — and in this row's case it would be to suit the author's own landing.
- Any CLAUDE.md closed item; re-opening the `AU_G_GAP` freeze or §1.-368's cross-model FX-Q1 comparison.

## 6. STOP CONDITIONS
Stop and write the finding (register entry + ledger row where owed) if: PP2's four fixes reveal a **fifth** census error
(then fix the *instrument*, not the prose, and say so); A3's replay cannot reproduce a row's recorded clause-2 numbers; or
any row would need a ruling on §5's NOT-AUTHORISED list. **A stop with a measured reason is a valid outcome — never soften
a clause to avoid one.**

## 7. TRAPS THIS SESSION PAID FOR — read before writing any claim
1. **A census that cannot be re-run is a claim, not a measurement.** Four wrong censuses in one row; the fix was committing
   the sweep as a script that prints its own scope limit. Any "X does not exist" claim needs a re-runnable artefact.
2. **A guard's exemption does not transfer between guards.** Check PP exempts ADJUDICATED rows; `check_stage` S4 does not —
   S4 failed my hand edit of an adjudicated verdict line, correctly.
3. **Describe what the run PRINTED, not what the patch intended.** Two STOPs came from sentences about my own build that
   its own log contradicted (a range "cut" that was not cut; comparators that did not move).
4. **A delegation to implement your recommendations is not a licence to re-open a closed one** (§1.-397: my own filed item
   was R14(iii)). Grep the register and `PROVISIONAL_RULINGS.md` for the **class** before implementing any recommendation.
5. **Don't state a generalisation a run did not measure** — "unsatisfiable by any vintage" was struck twice; R0 is the
   counterexample (pin 0.000000, measured 0.000000, HOLDS).

## 8. REPORT AT THE END
Per row: the **commit**, the **verdict**, the **verifier's STOPs and what changed**. Then what is left, and which rulings
(if any) are the principal's. State plainly whether anything was pushed.
