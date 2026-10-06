<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 0 — the LEAN ladder's own tooling (no model change, no battery)

Tag: (none — no battery)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/STANDING_CLAUSES.md, dd_twin/aux/check_stage.py
Snapshot: research/model_build/dd_twin_port/lean/snap_0/

## Object
The previous workflow spent 55 KB of prose on a 36-line code change. Two artefacts remove most of
that: clause 3 pasted ONCE and cited by sha, and a SCRIPT doing the four mechanical checks a
fresh-context agent was doing before every battery.

## Edits
1. `dd_twin/aux/STANDING_CLAUSES.md` (NEW) — clause 3's two sentences verbatim from
   `PREREG_1_9_T20_TARGET_LAG.md:40-41` (diff-verified identical), the R8-EMPTY status, the
   §1.-299 refinement, and the other four clauses in one line each. APPEND-ONLY.
2. `dd_twin/aux/check_stage.py` (NEW) — S1 declared-file scope (bookkeeping paths allowed and
   printed), S2 clause-sha citation, S3 snapshot == HEAD blobs, S4 no LIVE pin row edited at
   build time, S5 `dynare/` clean.

## Predictions
| # | prediction | band | what else would produce this |
|---|---|---|---|
| P1 | clause 3 in the new file is byte-identical to `PREREG_1_9_T20_TARGET_LAG.md:40-41` | exact | a re-typed clause would differ in whitespace — `diff` is the test, and it passed |
| P2 | `check_stage.py` FAILS on a missing row file and on an unmatched clause sha | exit 1 both | a script that only ever passes is not a gate |
| P3 | nothing under `dynare/`, no `.mod`, no pin row, no battery | exact | — |
