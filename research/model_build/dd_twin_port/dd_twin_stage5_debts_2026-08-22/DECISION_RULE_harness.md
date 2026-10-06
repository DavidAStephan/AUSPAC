# DECISION RULE — the two §1.-90 harness improvements (ruled-either-way, model untouched)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89/§1.-90 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Implements the two harness
items §1.-90 §4 recorded as worth doing before any next state-port attempt — both are
GATE/HARNESS machinery, no model equation or parameter moves, and both are required
under either branch of the pending sequencing ruling (FINDINGS §6 options A and B).

## Change 1 — factor the `pe_*` evaluate list

`pilot_gate.m:103` and `twin_baseline.m:80` carry the SAME hardcoded
`equation.evaluate` list of composite-target auxiliaries; §1.-90's grown component
set died at `calibrateresiduals` because the list did not track the model's component
set. New `dd_twin/pe_eval_names.m` is the ONE list; both callers read it. Pure
refactor: the returned list is verbatim today's.

## Change 2 — `tot_parking` shocked-path solvability

The script probes SOLVABILITY on the no-shock baseline only (the `[520 400 300 240]`
ladder) and then assumes the SHOCKED path solves the derived horizon — §1.-90
measured the failure mode: a shocked-path Newton death crashes the script through
Dynare 7.0's broken failure-reporting path instead of degrading. Extension, the
§1.-77 doctrine applied to the other path: the shocked simulation gets the same
step-down ladder; the walls read the SOLVED horizon; T2/T3 go UNAVAILABLE (not
false, not crashed) when `T_ec` exceeds it; the shocked-path solvable horizon is
printed. **NEW VISIBLE-FAILING CONTROL (must fire)**: the same ladder under a ×100
commodity shock (+1000% level) must FAIL to solve at the full horizon — the
UNAVAILABLE machinery demonstrated firing, per the §1.-56 doctrine (and the §1.-88
lesson that warm maxit controls can't fail: the control varies the SHOCK, not the
iteration cap).

## What must hold (else revert the harness change and report)

* On the CURRENT green state the shocked path solves the full `min(T_ec, T_valid)`,
  so **every wall verdict, every number and the final token must be CONTENT-IDENTICAL
  to the §1.-90 restore run** — the only report differences allowed are the new
  shocked-path-horizon lines, the new control lines, and the run stamp.
* `PILOT GATE: ALL PASS` unchanged after the refactor; parity 1/3 + cutover
  content-identical.
* The new control FIRES (the ×100 shock does not solve to the full horizon).

## Verdict

`HARNESS §1.-91: PASS — battery content-identical + control fires` or revert.
