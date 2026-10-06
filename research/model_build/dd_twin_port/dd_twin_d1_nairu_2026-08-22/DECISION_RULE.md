# DECISION RULE — D1 (the NAIRU debt) pay session, step 1: the re-anchoring probe

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..92 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**Pre-registered BEFORE any run and not edited after.** Executes R-S5a (ratified
2026-08-22): the D1 pay session opens with the measurement the stage-5 memo named —
does a NAIRU that absorbs the commodity boom's labour-market shift rescue the
§1.-90-killed configuration's shocked path? Production untouched; R6 holds. This is a
MEASUREMENT on a temporarily re-applied configuration, not a model change: the
§1.-90 attempt-2 port (PV-anchored consumption channel, fully specified in
`research/model_build/dd_twin_port/dd_twin_state_port_2026-08-22/`) is re-applied verbatim for the probe and
reverted afterwards unless a later rule says otherwise.

## The probe (`dd_twin/probes/nairu_reanchor_probe.m`, CWD = dd_twin/model)

Shocked path = the tot_parking convention (+10% permanent commodity LOG level on
`res_AU_PCOM` at Q1), horizon `T_ec` = ceil(20 + log(1e-5)/log(1−ec_mining)) = 346.

* **LEG 1 — reproduce the kill**: the ported twin's shocked path, no override, must
  FAIL to solve the full 346 (the §1.-90 Q312 death). If it solves, the premise is
  gone and the probe stops as `PREMISE ABSENT`.
* **LEG 2 — the re-anchored NAIRU**: `AU_UBAR` is an EXOGENOUS column of the
  projection (held flat at its terminal value by `twin_baseline`). Override it on the
  shocked path by damped fixed-point iteration so the slack gap RE-CLOSES:
  `UBAR_{k+1}(t) = UBAR_k(t) + λ·(U_GAP_shk,k(t) − U_GAP_base(t))`, λ = 0.7, at
  most 12 passes; where a pass dies before T the available ΔU_GAP is padded flat to
  T. A lower NAIRU raises trend labour → potential → closes Y_GAP → U_GAP rises
  toward base (sign: negative ΔU_GAP lowers UBAR). Convergence: the pass solves the
  full T AND max|U_GAP_shk − U_GAP_base| < 0.01 pp.
* **Reported per pass**: solvable horizon, max|ΔU_GAP| over the solved range, the
  terminal UBAR override (pp), the terminal Y_GAP.

## Verdicts (pre-stated)

* `NAIRU RE-ANCHOR PROBE: SUBSTRATE STATED` — LEG 1 dies < 346 AND LEG 2 converges
  (solves 346 with slack re-closed). The §1.-90 `[inferred]` link becomes `[stated]`:
  the channel is the marginal cause, the unanchored NAIRU is the substrate, and the
  pay design's target is a NAIRU law that absorbs permanent labour-market shifts.
  The converged override PATH is the measured size of what such a law must deliver.
* `NAIRU RE-ANCHOR PROBE: SUBSTRATE REFUTED` — LEG 1 dies AND LEG 2 either converges
  in slack but STILL dies < 346, or the override drives the slack gap closed without
  extending solvability. Then the channel alone kills and the pay design must address
  the channel (D1's pay-first sequencing is overturned by measurement; back to the
  principal).
* `NAIRU RE-ANCHOR PROBE: INCONCLUSIVE` — LEG 2 does not converge in 12 passes but the
  solvable horizon rises monotonically; reported with the trajectory, no ruling.

**Control (must be visible)**: LEG 2's max|ΔU_GAP| must FALL across passes (the
override machinery demonstrably closes the slack it targets); if it does not fall on
the first three passes the iteration is defective and the run does not stand.

## Scope discipline

No NAIRU LAW is built this session — the probe measures the target; the law is the
next pre-registered change. D5 (`AU_COE` /1000) is NOT bundled into this pass (one
change at a time). After the probe the port is REVERTED and the green battery
re-verified, exactly as §1.-90 did.
