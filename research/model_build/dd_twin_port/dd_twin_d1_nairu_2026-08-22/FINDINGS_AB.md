# FINDINGS — D1 steps 2–3: probe A (MARGINAL) and B1 (the derived backward wall — REFUTED by its own correctness test)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..93 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-93. Executes the principal's "A then B" ruling on §1.-92. Rules
pre-registered (`DECISION_RULE_A.md`, `DECISION_RULE_B.md`); the §1.-90 port re-applied
by `apply_port.py` for the measurements and REVERTED after; production untouched; R6
holds; the green battery re-verified (table at the end).

## §1 — Probe A: `PROBE A: MARGINAL` (`nairu_probe_A_report.txt`)

| leg | result |
|---|---|
| A1 exact death quarter (typed 1e-9, maxit 200) | **D = 312** (control: inside the §1.-92 rung bracket ✓) |
| A2(i) maxit 200 → 1000 | D = 312 — unchanged |
| A2(i) dynatol.f 1e-9 → 1e-8 | **D = 347 = solves the full T_ec** |
| A2(i) both | D = 347 |
| A2(ii) 20q growth ratios on Q1..Q311 | every gap 0.95–1.02 — **no geometric growth**; bounded state: Y_GAP +6.0%, U_GAP −4.77pp, I_GAP +3.48 %/q, S_GAP −10.4%, I10Y_GAP +1.79 |
| A3 flat NAIRU shift δ = 0 / 0.05 / 0.10 / 0.25 / 0.50 pp | D = 312 / 321 / 347 / 347 / 347; max\|ΔU_GAP\| 0.25 → 0.18pp; terminal Y_GAP ≈ +0.057 unmoved (δ = 0 reproduces D ✓) |

**Reading `[stated]`**: the §1.-90 "kill" is the §1.-73/§1.-81 ABSOLUTE-TOLERANCE
class on the backward Newton — not economic divergence. By Q312 the trended levels
(`AU_N` ~1.2e8 persons, `AU_COE` ~1e9) put the double-precision floor above the typed
1e-9; the port merely moved the §1.-88 rounding coin. The economics under the port are
a LARGE but BOUNDED permanent boom (a +6% output gap and −4.8pp slack from a +10%
commodity level — an order of magnitude larger than the unported twin's, itself a
stage-3 comparator finding for when the port returns). The NAIRU sweep "rescues"
solvability because any ≥0.1pp perturbation shifts the floor luck, not because the
slack closes (it barely moves). **The §1.-92 `[inferred]` substrate link is
WITHDRAWN**: the unanchored NAIRU is an economic debt (D1 stands), but it is NOT what
killed the path.

## §2 — B1: the derived backward wall, measured and REFUTED (`b1_ported/`)

Under `dynatol.f = max(1e-9, 8·eps(S_max·e^{0.012T}))` the ported twin's shocked path
**solves the full T_ec = 346 with no step-down, T2 EVALUATED and inside its wall
(9.066e-09 < 1e-6), T3 = 0.994900 = theta_ibm exactly** — K6's substance is green,
as probe A predicted. But the new correctness test WALL R (`bw_resid_twin`, every
equation's residual over the scale of its own variables) FAILS, and the diagnostic
(`bw_resid_diag_T20.txt`, no-shock path, T = 20) shows why — and why it must:

* the per-quarter backward Newton stops at the ∞-norm tolerance for EVERY equation, so
  with the wall loosened to 2.4e-7 (T = 20) the O(1)-scale `AU_PI_GAP` carries a
  4.1e-7 absolute = **5.6e-7 relative** residual (it carried ≤1e-9 under the typed
  wall); at T = 346 the derived wall is ~1.5e-5, i.e. ~2e-5 relative on a percent-class
  gap and **~10% on a 1e-4-scale PAC auxiliary** — the §1.-80 trap, exactly;
* equations whose variables are ≈0 on the projection (`AU_PIW_GAP`, scale 5.8e-9) read
  relres ≈ 1 by construction — a scale-floor caveat for `bw_resid_twin` (floor the
  scale at a unit-class minimum), recorded; it does not rescue B1.

**The contradiction, stated**: the twin's Newton vector spans `AU_N` ~1e8 (→ ~8e9 at
Q346) down to PAC auxiliaries ~1e-4. The floor requires `dynatol.f` ≥ 8·eps(8e9) ≈
1.5e-5; 1e-6 relative accuracy on the auxiliaries requires `dynatol.f` ≤ 1e-10. **No
single absolute tolerance satisfies both over a T_ec horizon.** `B1 HARNESS: STOPPED`
— the harness edits are reverted (twin_baseline/pilot_gate/tot_parking back to the
§1.-91 state; `bw_resid_twin.m` kept as a diagnostic with its caveat).

## §3 — What this settles for D1 and for stage 3

* **The pay for the §1.-90 kill is SCALE HYGIENE, generalised** — D5 was right about
  the object and too narrow about the list: not `AU_COE` alone but every level in
  the vector above ~1e5 at launch (`AU_N` in persons ~1.2e8 is the largest; the cvm
  flows at $m ~1e5–1e7; `AU_COE`, `AU_ABS`). Rescaling them to $bn / millions brings
  `S_max` to ~1e4–1e5 at launch (~1e6 at Q346): floor 8·eps(1e6) ≈ 1e-9 — the typed
  wall becomes valid across the whole vector for the first time, and the port's
  shocked path solves T_ec without any loosening (probe A's dynatol 1e-8 leg is the
  proof of concept). This is a data/estimation change (constants move, elasticities
  are scale-invariant) and is its own pre-registered pass with the standing
  "visible /1000 bridge" doctrine.
* **D1 (the NAIRU) is decoupled from the kill**: it remains the economic debt
  (slack −4.8pp persisting under the port; `eps_ustar` sign flip; T6), but the pay
  design B (a NAIRU law) is NOT the path to un-killing stage 3 and need not carry the
  hysteresis-class tension flagged in `DECISION_RULE_A.md` — it returns to the stage-5
  queue as an economics item, measured on a scale-hygienic twin.
* **Option C (re-rule K6 with graceful UNAVAILABLE) is now the cheap interim**: under
  the §1.-91 harness the ported twin reads T_shk = 300, T2/T3 UNAVAILABLE-by-criterion
  but already parked at Q300 (6.8e-08 / 4.6e-07) — the economics the walls test are
  right; only the tolerance class withholds them.

## §4 — Options for the principal (presented, not ruled)

* **S (recommended)**: the scale-hygiene pass as the next pre-registered change —
  rescale the large levels at the bridge (`AU_N` → millions; cvm flows, `AU_COE`,
  `AU_ABS` → $bn) with visible bridges, full re-estimation, battery diff-read (every
  elasticity/speed must reproduce; constants move by the log of the scale), then
  re-apply the port and read K6 under the UNCHANGED typed wall. Success criterion
  pre-stated: D ≥ 347 at 1e-9 and all §1.-88 walls content-identical in their
  scale-invariant numbers.
* **C**: re-rule K6 now (UNAVAILABLE-by-criterion accepted during stage 3) and ship
  the port at 84.79% while S is done in parallel.
* **B-NAIRU**: deferred to after S, as an economics item with its own memo.

Recommendation: **S, then re-read K6; C only if S is refused.**

## Restore verification (appended after the re-run)

Full pipeline re-run after reverting the port AND the B1 harness edits (twin_baseline /
pilot_gate / tot_parking at their §1.-91 state; `bw_resid_twin.m` kept, unused by any
wall): `PILOT GATE: ALL PASS` · parity 1 MISS-expected (cons 71.55%) · parity 2
`ALL WALLS PASS` (T_shk = 346, no step-down; T_valid Q400; controls fire) · parity 3
`WALLS PASS` · cutover `ALL WALLS PASS`; pilot_gate / monetary_irf / govt_shock /
cutover reports **identical to the §1.-88 reference except run stamps** (diff-verified
against `research/model_build/dd_twin_port/dd_twin_state_port_2026-08-22/before/`). Tree left dirty for the
human: the research folders, register/roadmap edits, the §1.-91 harness files, the new
probe/diagnostic scripts, and restore-run stamp drift.

## §5 — A late finding, caught by Check G at commit time (recorded, not quietly fixed)

The §1.-90 pre-registered rule justified omitting a direct `AU_Y_GAP` target
loading with "`a_c_y = 0` per production" [superseded]. **Check G blocked the commit**: the
compiled model has `a_c_y = 1` (`au_pac.mod:3994`). Both numbers are real and the
mislabel is the §1.-90 object-mismatch class recurring **inside the rule written to
avoid it** — `a_c_y = 0` [superseded] belongs to the AUX COMPANION (deliberate, adjudicated
§1.-55: a gap-space belief VAR must not wire a mean-reverting demand gap where the
live model has a permanent income LEVEL), while the live `a_c_y = 1` multiplies
de-drifted POTENTIAL output. The port decision stands on the corrected reason.
**NEW SCOPE ITEM**: production's belief VAR *cannot* carry that income base (it has
no potential-output state — the aux file says so explicitly), but the twin CAN
since §1.-76 gave it `AU_YSTAR_L`. The next port attempt should read the live
base's own object and decide whether the twin carries it — a place where the twin
can be *better* than the companion it is porting from. Carried into the
scale-hygiene driver's stage-3 section. The rule's line is marked `[superseded]`
with the correction beside it.

## RULING (principal, 2026-08-22): **S** — the scale-hygiene pass, then re-read K6, then stage 3.
Driver for the next session: `research/sessions_archive/NEXT_SESSION_dd_twin_scale_hygiene.md`.
