<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | flags:  | written: 2026-10-07 -->
# Next session: the deployment-blockers programme (phases DB0–DB9)

**Invoke with (one line):**

> read and implement research/model_build/programmes/deployment_blockers_workflow_2026-10-07/WORKFLOW_DEPLOYMENT_BLOCKERS.md, starting at the first ledger row not LANDED/RULED

Each session executes ONE phase (or one live row of a phase) and stops with a report. The first session does DB0 in full: folder and
ledger block, the baseline read, the six rulings of DB0.3 (asked with `AskUserQuestion`, recommended option first), then the three
lean-battery rows DB0.4–DB0.6 as far as one session allows (DB0.5 first: it removes about 110 minutes from every landing).

**Read first, in this order:** the workflow (all of it, including §0 and §13); `auspac/BATTERY_TIERS.md`; the review it answers,
`research/audits_reviews/rba_deployment_readiness_review_2026-10-07/REVIEW.md` §0 and §3; `CLAUDE.md`.

**Before the first battery:** `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh X` (is one owed at all?), and
`python3 auspac/aux/battery_key.py` (the key and the three newest recorded batteries). No earlier battery recorded a key, so the first
battery of this programme always runs; from then on an identical key is refused and the tag to cite is printed.

**Rules that bite here (CLAUDE.md is authoritative):** never commit, push, branch or stash unless the principal asks; run every script
yourself; judge every run by its report token and mtime, never the exit code; batteries per PHASE not per row, overnight, one MATLAB
at a time, nothing else open; pre-register every reachable shock; a bar is calibrated on its control before the measurement; a
delegated session cannot re-judge a result or reopen a closed item; describe what the run printed.

**State at writing (2026-10-07):** model 3ccc44b8f675, record battery IR6 (= L169A), guard sweep 26/26, tree clean except the review
folder, this folder, `auspac/BATTERY_TIERS.md`, `auspac/aux/battery_key.py`, the sentinel pair under
`research/comparators/comparator_overlays_2026-09-29/`, and the two runner edits (`run_step_fast.sh`, `run_mini.sh`), all uncommitted.
Commit them before the session or tell the session they are uncommitted.

**State at 2026-10-08 (after the overnight run and the DB1.4 landing):** model 8234b53d3a93, record battery **DB1L1** (§1.-754;
DB1.4 LANDED, B1 fixed on three hosts and disclosed on business investment), DB0 and DB7.1 LANDED, DB2.1/2.3, DB3.1/3.2/3.5,
DB4.2/4.4/4.6/4.7/4.8, DB5.1/5.2/5.4, DB6.1/6.3/6.4/6.6/6.7 RULED or done, rulings R189–R199 taken. **The next live row is DB5.6**
(R198, the real-wage leg from the employment hat to the employment target; it re-mints the employment hat under the same HOLD_N as
DB1.4, so its prereg must hold the two coefficients the same way and REPORT C-Q1). Still OPEN: DB2.2/2.4/2.5/2.6, DB4.1/4.3, DB5.3
(rule at DB5.5), DB6.2/6.5, DB7.2/7.3/7.5, DB8, DB9. Nothing is committed since 2e55f7e1 (the night's work plus the landing).

