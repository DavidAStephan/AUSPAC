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
