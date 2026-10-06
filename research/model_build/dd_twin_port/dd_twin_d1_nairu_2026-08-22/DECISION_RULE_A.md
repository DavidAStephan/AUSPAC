# DECISION RULE — D1 step 2, probe A: death quarter, divergence-vs-marginality, fixed NAIRU sweep

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..93 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Executes the principal's
"A then B" ruling (2026-08-22) on §1.-92's options. The §1.-90 port is re-applied by
`apply_port.py` (this folder) for the measurement and reverted after. Production
untouched; R6 holds. Probe `dd_twin/probes/nairu_probe_A.m`, CWD = dd_twin/model.

## Three legs, all on the +10% permanent commodity shocked path at T = T_ec = 346

* **LEG A1 — the EXACT death quarter.** The backward Newton's failing iteration is
  printed by Dynare (`Newton failed on iteration i = N`) before its broken reporting
  path throws; captured via `diary` and parsed. Death quarter D = N (the §1.-92 rung
  ladder only bounded it: 300 < D ≤ 312).
* **LEG A2 — divergence vs marginality.** (i) NUMERICAL legs: re-solve the same path
  with `options_.simul.maxit` 200 → 1000, with `dynatol.f` 1e-9 → 1e-8 (the floor is
  far below either: the relative residual, not the absolute wall, is the correctness
  test — §1.-81), and with both; record D each. (ii) TRAJECTORY read: on the longest
  solvable path, for `AU_I_GAP`, `AU_PI_GAP`, `AU_Y_GAP`, `AU_U_GAP`, `AU_S_GAP`,
  `AU_I10Y_GAP`, `AU_YH_RATIO`, `AU_PIBAR` and log(`AU_HH_COR`/`AU_YER`): the value at
  the last solved quarter and the 20-quarter growth ratio |x(end)|/|x(end−20)|.
  Geometric growth = ratio > 2 on a gap variable (a doubling inside 20 quarters).
* **LEG A3 — fixed-size NAIRU sweep.** `AU_UBAR` lowered FLAT by δ ∈
  {0.05, 0.10, 0.25, 0.50} pp from Q1; record D (or 346), max|ΔU_GAP| vs the
  no-shock base, terminal Y_GAP.

## Verdicts (pre-stated)

* `PROBE A: MARGINAL` — a numerical leg (maxit and/or tolerance) moves D by ≥ 20
  quarters or reaches 346. The death is a solver knife-edge; the economics of the
  path are bounded. Consequence for B: the pay design's FIRST candidate is the
  solver (a line search / the derived relative wall in the backward Newton), not a
  NAIRU law; option C (re-rule K6 with graceful walls) becomes legitimate.
* `PROBE A: DIVERGENT` — numerical legs leave D within ±2 quarters AND at least one
  gap variable shows geometric growth before D. The economics diverge; B's NAIRU law
  targets the diverging object (named in the report).
* `PROBE A: MIXED` — anything else; reported with all three legs, and B proceeds on
  the A3 sweep's map (the smallest δ that reaches 346 is the target size).

**Control (must be visible)**: LEG A1's parsed D must equal the §1.-92 rung bracket
(300 < D ≤ 312) — the parser is demonstrated on a known answer. A3 at δ = 0 must
reproduce D exactly.

## Scope

No law is built in probe A. B is the next pre-registered change, shaped by A's
verdict; its design memo must FLAG that a NAIRU tracking actual unemployment is
hysteresis-class economics, and production's `lambda_hyst = 0` is a CLOSED item —
the twin's design must be argued from its own measured need, never by re-litigating
that closure.
