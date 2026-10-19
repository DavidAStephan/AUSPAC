<!-- model-sha1: 664db2d23bafd6fde66fcd6f23e7b97bff96e02c | repo-head: f00364f | flags:  | written: 2026-10-19 -->
# PREREG LS1 — build and control the ROW SCREEN (R284: "Build it, then adopt")

Written 2026-10-19 before any run. Design: `DESIGN_LEAN_ROW_SCREEN.md`. Instruments (no model change; no wall added or removed):
- `apply_LEAN_SCREEN.py`: class_table_probe.m gains CT_REGIMES=R0 (the R0 column only, to `probes/class_table_r0_screen.txt`; the record's report is never
  opened; returns before any PF/HY solve); pf_gates_auspac.m prints the W3E-R witness per host (a report line; the wall and verdict unchanged).
- `auspac/aux/class_table_diff.py` (the R0 panel's scorer: SIGN / BAND / MOVE > 10 % against the record's R0 column; a report, not a wall).
- `auspac/probes/run_pf_gates_only.m` (pf_gates_auspac alone; its phase-2 precondition reads the record's report from disk — disclosed in the token).
- `auspac/run_screen.sh <label>` (S1 pilot, S3 recalibration + RC, S4 R0 panel, S5 R0 LR mini, S6 export + gates alone + Check MF; token `ROW SCREEN … PASS`).

## Controls (fixed now; run on a scratch copy of the RECORD, SPH2AL1, after the H5 clone frees MATLAB)
- **C-LS1 (S4 null):** on the unchanged record the R0 panel reads `R0 SCREEN DIFF: 0 sign, 0 band (0 in / 0 out), 0 move` — the R0 column reproduces the
  record's report (the same function, same T).
- **C-LS2 (S6 reproduction):** gates alone on the record give `ALL WALLS PASS`, the witness 9.08e-3 and the same six per-host lines as the record's full
  battery run (`evidence/sp_h2/w3e_exam/witness_prints.txt`, ## RECORD) to the printed digits.
- **C-LS3 (S5):** the R0 mini's FAIL rows are a subset of `auspac/aux/lr_pin.txt`'s R0 open rows.
- **C-LS4 (cost):** wall time of S3–S6 measured and reported against the 15-min target; if S6 alone exceeds 15 min the design's cost table is corrected.
- **C-LS5 (no record artefact touched):** after the screen the record's `class_table_report.txt` is byte-identical.
Pass → the instruments land (commit), BATTERY_TIERS.md gains tier S and the batch rule; the next row uses the screen.
