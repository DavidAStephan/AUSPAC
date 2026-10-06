# FINDINGS — D1 (the NAIRU debt) pay session, step 1: the re-anchoring probe — **INCONCLUSIVE by the rule; the trajectory is the finding**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4a473631 (WORKING TREE DIRTY — §1.-89..92 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-92. Executes R-S5a (ratified 2026-08-22) under `DECISION_RULE.md` (this
folder, pre-registered). Production untouched; R6 holds. The §1.-90 attempt-2 port
was re-applied verbatim for the measurement and REVERTED after it; the green state
re-verified by diff (table at the end).

**Verdict: `NAIRU RE-ANCHOR PROBE: INCONCLUSIVE`** (`nairu_reanchor_report.txt`,
this folder) — the pre-stated convergence criterion (full horizon AND slack gap
< 0.01 pp) was not met within 12 passes and solvability was not monotone, so no
ruling is taken. What IS `[stated]` from the run:

## §1 — The re-applied port reproduces §1.-90 exactly, and the §1.-91 harness held live

`CONSUMPTION BLOCK: ESTIMATED`, `PILOT GATE: ALL PASS`, parity-1 consumption
**84.79% of certified** (−0.6170%, bit-identical to §1.-90 attempt 2), and — the
first live use of the §1.-91 machinery on the real case — `tot_parking` **stepped
down to T_shk = 300 and reported T2/T3 UNAVAILABLE instead of crashing** (at Q300
the mining transition already reads parked: T2 6.797e-08, T3 |diff| 4.588e-07 —
both far inside their walls, withheld by criterion, not by failure). Token
`ALL WALLS PASS` on the available walls. (`ported_state/`.)

## §2 — The probe (T = T_ec = 346, +10% permanent commodity shock)

| pass | solved to | max\|ΔU_GAP\| (pp) | terminal UBAR override (pp) | terminal Y_GAP |
|---|---|---|---|---|
| LEG 1 (no override) | **Q300** | — | 0 | — |
| 1 | Q300 | 0.2775 | +0.0000 | +0.0619 |
| 2 | **Q346** | 0.2062 | **−0.0719** | +0.0579 |
| 3 | Q346 | 0.1667 | −0.1368 | +0.0578 |
| 4–6 | Q346 | 0.1546 → 0.1285 | −0.197 → −0.295 | +0.0577 → +0.0574 |
| 7 | Q330 | 0.1143 | −0.3305 | +0.0573 |
| 8–11 | Q346 | 0.1012 → 0.0719 | −0.360 → −0.432 | +0.0572 → +0.0571 |
| 12 | Q300 | 0.0645 | −0.4552 | +0.0611 |

* **Premise holds**: the ported shocked path does not solve the full horizon (largest
  solving rung Q300; §1.-90 saw the death at Q312).
* **A NAIRU shift of only −0.07 pp restores full-horizon solvability** (pass 2) — and
  it stays restored for nine of the next ten passes while the override grows to
  −0.43 pp. The slack gap closes **monotonically** (0.2775 → 0.0645 pp; the control
  fires) but slowly — λ = 0.7 on a small Okun/CES gain — and had not reached the
  0.01 pp criterion by pass 12.
* **Solvability is NOT monotone** in the override (passes 7 and 12 regress to
  Q330/Q300 at overrides of −0.33 and −0.46 pp) while the terminal Y_GAP is nearly
  unmoved throughout (+0.062 → +0.057): the override closes the SLACK gap but the
  boom's permanent OUTPUT gap persists — lowering the NAIRU raises potential only
  through the (1−u*/100) labour margin, a small lever against a +6% output gap.

## §3 — What this says, and what it does not

* **`[stated]`**: the killed path is MARGINALLY unsolvable — perturbations of 0.07 pp
  in the NAIRU tip it either way. The §1.-90 `[inferred]` link ("the NAIRU divergence
  is the substrate") is **consistent with but not established by** this run: a tiny
  re-anchoring rescues solvability, which is what the substrate story predicts, but
  the same marginality means the rescue could be numerical knife-edge rather than
  economic. The rule's INCONCLUSIVE verdict is the honest reading.
* **The pay target is sharpened**: whatever NAIRU law the pay design adopts, the
  object it must deliver is NOT a large NAIRU shift — it is the closing of the slack
  gap under a permanent output gap that the labour margin alone cannot close. The
  persistent +5.7% terminal Y_GAP under a +10% commodity boom (with the state port
  on) is the quantity the §1.-76 "no supply→demand channel" debt is made of; the
  NAIRU is its labour-market face.
* **Harness lesson recorded**: a damped fixed-point on a padded-flat override is a
  blunt instrument near a knife-edge — the next probe should (i) locate the death
  QUARTER exactly (the Newton's failing iteration, not a rung ladder), and (ii)
  characterise the death as divergence vs marginality (the §1.-90 dump showed
  `AU_I_GAP` 3.27 %/q heating — a nominal-side signature worth a direct read).

## §4 — Options for the principal (presented, not ruled)

* **A**: a second, sharper probe before any law — exact death quarter + divergence-vs-
  marginality characterisation + a one-parameter NAIRU-shift sweep at fixed sizes
  (0.05/0.1/0.25/0.5 pp) to map the solvable region; cheap (minutes).
* **B**: proceed to the pay design on this evidence — a slow NAIRU error-correction
  toward a permanent-shock-absorbing anchor (circularity constraint binding: the
  anchor must not read the output gap), piloted with kill criteria.
* **C**: re-rule K6 for stage 3 (the §1.-90 option B) now that T2/T3 degrade
  gracefully and read parked at Q300 — the state port would ship with the
  permanent-shock walls UNAVAILABLE-by-criterion, disclosed.

Recommendation: **A, then B** — one more cheap measurement turns INCONCLUSIVE into a
design target; C is a legitimate fallback if A shows marginality rather than
divergence.

## Restore verification (appended after the re-run)

Full pipeline re-run on the reverted sources (harness files kept at their §1.-91
state): `PILOT GATE: ALL PASS` · parity 1 MISS-expected (cons 71.55%) · parity 2
`ALL WALLS PASS` (T_shk = 346 = requested, no step-down; T_valid Q400; controls fire)
· parity 3 `WALLS PASS` · cutover `ALL WALLS PASS`. pilot_gate / monetary_irf /
govt_shock / cutover reports **identical to the §1.-88 reference except run stamps**
(diff-verified against `research/model_build/dd_twin_port/dd_twin_state_port_2026-08-22/before/`). PF
probe/exhibit reports never invalidated (PF/MCE joints not regenerated this session).
Tree left dirty for the human: research evidence folders, register/roadmap edits, the
§1.-91 harness files, the new probe scripts, and restore-run stamp drift.
