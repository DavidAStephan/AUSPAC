# C — Forecast Publication/Fan Separation (Implementer)

**Author:** forecast-publication implementer subagent
**Date:** 2026-07-27 (deliverable dir dated 2026-07-30 per orchestrator spec)
**Repo state at start:** HEAD `66d4aed` on `main`, tree carries uncommitted work from prior sessions
(`.gitignore`, `research/open project issues.md`, `documentation/rdp/main.pdf` modified by a
concurrent workflow, not by this agent). No commits made. No `.mod` file touched.

**Paths owned by the concurrent workflow and NOT touched:** `research/open project issues.md`,
`documentation/rdp/**`, `dynare/au_pac.mod`. All three verified untouched by `git status` after the
change (see §4).

---

## 1. Problem, as found

`dynare/run_forecast.m` (committed, HEAD, no prior local edits) contained two hard `assert()`s inside
the density-fan section, both of which threw a fatal MATLAB error and halted the entire script before
`forecast_round.txt` was (re)written:

- **STOP-8** (was line 219): `assert(gdpg_raw_w1 <= 11.63, ...)` — raw GDP-growth ensemble 80% width
  at T+1 vs an 11.63pp external falsification bound (RBA H1 `GGDPCVGDP`, full sample).
- **STOP-7 aggregate** (was line 192): `assert(n_stop7_fail < 2, ...)` — halted if 2 of {CPI, cash,
  URATE} failed the `[0.67,1.50]` width/yardstick band.

**Reproduced the halt** by running `matlab -sd dynare -batch "run_forecast"` before any edit:
```
{Error using assert
STOP-8: raw GDPg 80% width at T+1 = 13.18 pp > 11.63 pp external falsification
bound (h=1/4/8 evidence: GDPg_raw=[13.18 20.46 21.83] URATE_raw=[1.90 4.13
7.31] URATE_cal(c=1.1221)=[2.13 4.64 8.20]).
Error in run_forecast (line 219)
```
Confirmed `dynare/forecast_round.txt` on disk (`Jul 26 20:39`) was a **stale pre-assert artefact**:
its content (GDP FAN SUPPRESSED text, STOP-8 marked `FAIL` as if diagnostic-only) reflects a version
of the report logic that predates the current hard-stop code — i.e. the file the repo shipped with
was never actually produced by the code path that currently exists on disk; it could only have been
written before STOP-8 was restored as a fatal assert.

## 2. Fix applied (dynare/run_forecast.m only)

Changed the **consequence** of a failing fan test, not the test itself:

1. STOP-7 aggregate assert → `warning()`. Per-series `stop7_fail(kk)` suppression (already present,
   unchanged) still gates each of CPI/cash/URATE independently in Section 3.
2. STOP-8 assert → `stop8_fail = gdpg_raw_w1 > 11.63;` + `warning()` on failure. The 11.63pp bound
   and its formula are byte-identical to before.
3. Added an unmissable front-matter block (`!!!!! FAN PUBLICATION STATUS !!!!!`, printed right after
   the anchors line, before Section 1/the baseline table) naming every suppressed fan and its
   measured ratio/width vs bound, and stating explicitly when *all four* candidate fans (GDP + CPI +
   cash + URATE) fail — `NO DENSITY FAN IS PUBLISHED THIS ROUND` — vs. the normal case where the
   baseline plus surviving fans publish.
4. Left untouched: STOP-5b (MC-vs-analytic s.d. cross-check — implementation-correctness invariant,
   not a data-dependent fan-acceptance test), the SS-residual assert, and the `eps_u_meas` clean-
   instrument asserts (all structural/implementation checks, not publication gates).

Diff size: `dynare/run_forecast.m | 57 +++++++++++++++++++++++++++++++++++++++++++++++----` (53
insertions, 4 deletions — the 4 deletions are the two removed `assert(...)` lines, replaced by
guarded `warning()`s).

## 3. Verification (measured, this session, 2026-07-27)

Ran `matlab -sd dynare -batch "run_forecast"` after the fix. **Exit code 0** (previously nonzero /
fatal). `dynare/forecast_round.txt` timestamp advanced to the run time (`Jul 27 14:11`), confirming
it is now genuinely written by the current code path, not a stale artefact.

**What published this round** (values will drift with vintage/RNG seed; the *structure* is the point):
- Section (1) baseline (GDP growth, CPI, wage growth, unemployment, cash, 10y) — published, all
  horizons, unaffected by any suppression.
- Section (2) conditional scenario — published, unaffected.
- Section (3) density fan: **CPI inflation** and **cash rate** fans published (STOP-7 ratios in-band
  at all of h=1,2,4,8). **Real GDP growth** and **unemployment rate** fans suppressed.

**Suppression notices, verbatim** (front matter):
```
!!!!! FAN PUBLICATION STATUS -- READ BEFORE THE TABLES BELOW !!!!!
  SUPPRESSED: Real GDP growth fan -- raw 80% width 13.18 pp > 11.63 pp external
    falsification bound (STOP-8); this series also has no OOS calibration row.
  SUPPRESSED: Unemployment rate fan -- width/yardstick ratio [1.17 0.84 0.87 2.47 ] outside [0.67,1.50]
    at h in {1,2,4,8} (STOP-7).
  Every fan NOT listed above passed its acceptance test and IS published in Section (3).
  The baseline path (Section 1) is unaffected by any suppression and is always published.
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
```
Section (3) repeats the same two notices individually at the point each suppressed fan's table would
otherwise appear (unchanged mechanism for GDP; unchanged existing mechanism for URATE — this fix did
not need to alter that per-series text, only stop the whole script from dying before reaching it).

Section (3b) `[STOP-7]` table, this run: CPI `[0.73 0.91 1.11 1.30] PASS`; Cash
`[1.33 1.08 0.86 0.93] PASS`; Unemployment `[1.17 0.84 0.87 2.47] FAIL` — matches the front-matter
notice exactly (same numbers, same source computation).

**Requirement-4 case (all fans fail) was not naturally observed this run** (2 of 4 failed, not 4 of
4) but the code path is symmetric and was read/traced: `stop8_fail && all(stop7_fail)` is the sole
gate on the "NO DENSITY FAN IS PUBLISHED THIS ROUND" branch, and it does not depend on how many fans
failed beyond that — the same `if` fires identically whether 2, 3, or 4 fail, as long as all four do.

## 4. Scope check

```
$ git status --porcelain -- dynare/au_pac.mod "research/open project issues.md" documentation/rdp
 M documentation/rdp/main.pdf
 M "research/open project issues.md"
```
Both modifications pre-date this agent's work (present in `git status` before any edit was made this
session) and are attributable to the concurrent workflow described in the task's hard rules; this
agent made no edits to either path or to `dynare/au_pac.mod`. `git diff --stat -- dynare/run_forecast.m`
is the only content change made by this agent. No commits were made (per hard rule).

## 5. Files touched by this agent

- `dynare/run_forecast.m` — the fix (see §2).
- `data/FORECASTING_DATA_UPDATE_GUIDE.md` — new section "Forecast mode 1c: publication is separated
  from fan acceptance (2026-07-27)" documenting the behaviour change.
- `research/audits_reviews/provenance_2026-07-30/C_forecast_publication_separation.md` — this file.
- `dynare/forecast_round.txt` — regenerated as a side effect of running the (now-passing) driver;
  not hand-edited.
