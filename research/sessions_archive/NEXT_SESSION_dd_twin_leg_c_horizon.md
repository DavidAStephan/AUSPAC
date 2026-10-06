# NEXT SESSION — dd-twin: LEG C at a reachable horizon, after §1.-84 landed the common trend

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c (WORKING TREE DIRTY — §1.-81/§1.-82/§1.-83/§1.-84 all uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Read first, in order:** register §1.-84 (and §1.-81(6)-(8) for LEG C's history);
`dd_twin/README.md` §1.-84 bullet; `research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/FINDINGS.md`
+ its three decision rules. Memory: `project_dd_twin_step_ii_2026_08_21`.

⚠ The tree is DIRTY across four uncommitted sessions. Leave it dirty; the human commits.

## Where things stand

* The twin's forward baseline is on a common trend (trend-ON and trend-OFF both;
  worst differential ~0.0015 %/q). The I/K closure is paid by measurement. The PF
  terminal-condition problem dissolved (PE* ≈ 0 correct trend-OFF).
* **LEG C still fails (8.369e-03 vs 1e-3) and its cause is now cleanly isolated:**
  truncation of slow-EC forward sums (`AU_G` ec = 0.0284 needs ~141 quarters). The
  §1.-84 prompt's conjecture that the BGP repair would fix it is REFUTED, recorded.
* **The arithmetic changed**: `T_valid` (coarse, trend-OFF) = 520, so T ≈ 141 is
  reachable with ~370 quarters of headroom — §1.-81 had 28.

## THE JOB: extend the PF ladder to a horizon that covers the sums

1. **Attribute the 80→100 monotonicity blip first** (step 4.3406e-04 then
   8.1529e-04, identical shape at §1.-81 and §1.-84 — a property of those two solves,
   not of the baseline). Until it is attributed, a longer ladder cannot be trusted.
2. Then raise `pf_phase2_probe`'s T from 80/160 toward ~200/400 (T_valid 520 bounds
   2T), pre-registered rule first: LEG C's wall stays 1e-3, NOT widened; the ladder's
   monotone+geometric restatement stays as §1.-81 wrote it.
3. If LEG C passes at the longer horizon, §6.2/§6.3 and the PF half of §6.5 unblock —
   but R6 stands: PF certifies existence only, never parity.

## Stacked principal decisions (do NOT take under a working delegation without noting it)

* **`opts.trend` default**: the recorded blocker (nominal spiral) is GONE; flipping
  re-baselines every gate and parity wall at once. If ruled ON, re-run the full twin
  battery and re-read every wall, one deliberate pass.
* **The fine-partition wall redesign**: tot_parking's report-only section publishes
  the before/after (fine Q59 vs coarse Q520; T2/T3 would re-open UNAVAILABLE; the
  exit is a SETTLED 2.01× transition the 2× band grazes). A transition-aware
  criterion (band on the PARKED share / exit-without-settling) is a wall redesign.
* The named debts, unchanged: non-structural NAIRU (§1.-76, T6's live symptom), weak
  rate channels (§1.-79), nominal-level unit root, EH joint-expectation, `AU_COE`
  scale hygiene, `au_pac.mod:2489` vs `:2147` comment contradiction (production).

## Standing traps (beyond the README's list)

* Probes compile the joint model themselves; `tot_parking` does NOT — compile
  `consumption_joint` first when invoking it standalone (pval reads live `M_`).
* The /1000 bridge: stocks $bn, flows $m — the ik probe's first run is the recorded
  instance; write the bridge VISIBLY.
* Predictions are subject to the launch-share trap too (§1.-84's REST prediction):
  never score a late-window measurement against launch-share arithmetic.
* Battery tokens to re-verify before reading baselines: `PILOT GATE: ALL PASS`,
  `PARITY 2 ... ALL WALLS PASS`, `CUTOVER ... ALL WALLS PASS`, `TRADE DRIFT PROBE:
  MEASURED`, `YGAP CARRIER PROBE: MEASURED`, `IK CLOSURE PROBE: MEASURED`,
  `BGP PROBE: MEASURED`, `EFF REGIME PROBE: MEASURED`, `PF PHASE-2 PROBE: FAIL`
  (expected — the token flips only if the horizon work succeeds).

## Hard rules — unchanged

Production untouched; R6 holds. NEVER commit/push/branch/stash. One change at a time,
measured, decision rule pre-registered in `research/<topic>_<date>/` before the run.
Every new wall needs a visible-failing negative control. Register entry per session,
memory updated, claims marked `[stated]`/`[inferred]`/`[assumed-absent]`.
