# FINDINGS — the §1.-91 harness improvements: verdict

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..91 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Per `DECISION_RULE_harness.md` (pre-registered). **Verdict: `HARNESS §1.-91: PASS —
battery content-identical + control fires`.**

* **Change 1 (pe_* list factored)**: `dd_twin/pe_eval_names.m` is the one copy;
  `pilot_gate.m` and `twin_baseline.m` read it. `PILOT GATE: ALL PASS`;
  pilot_gate/monetary_irf/govt_shock/cutover reports **identical to the §1.-90
  restore run except run stamps** (diff-verified against
  `research/model_build/dd_twin_port/dd_twin_state_port_2026-08-22/before/`).
* **Change 2 (tot_parking shocked-path solvability)**: the shocked simulation now
  runs the same step-down ladder as the baseline; walls read the SOLVED horizon;
  T2/T3 go UNAVAILABLE instead of the script crashing. On the green state
  **T_shk = 346 = the requested horizon (no step-down)** and every wall verdict is
  unchanged — `PARITY 2: ALL WALLS PASS`, T_valid Q400, drift control fires. The
  tot_parking report differs from the reference ONLY by the new §1.-91 lines.
* **The new negative control FIRES**: a ×100 commodity shock at the full horizon
  Q346 reads `solved = false` — the §1.-90 Newton-death class is now demonstrably
  caught by the ladder rather than crashing through Dynare 7.0's broken
  failure-reporting path.
