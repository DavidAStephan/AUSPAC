# DECISION RULE — R-S2: the PF harness's absolute wall (pre-registered)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 99aaa25d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any code change.** Executes the principal's ruling on R-S2
(`DECISION_MEMO.md`). Production untouched; R6 holds.

## §1 — The defect, restated in one line

`pf_solve_twin`'s wall `max(1e-9, TOL_ULP·eps(scale))` **was already a relative wall all along** —
`8·eps(S) ≈ 1.78e-15·S` — and it only ever passed because the twin's units were 1000× too big, so
the same relative demand bought a 1000× larger absolute budget. §1.-94 measured that the stacked
PF Newton reaches ≈ **2.7e-13 of `max|endo|`** on this model, not 1.78e-15, and the achieved
absolute residual **does not move with the units** (3.725e-09 → 3.9788e-09 across the rescale).

So the wall was never reachable on its own terms; the unhygienic scale was hiding that.
**Dropping the `max(1e-9, …)` floor is therefore MEASURED WRONG and is not the fix**: at the
failing rung `8·eps(1.497e4)` = 2.66e-11, tighter than the 1e-9 that already fails.

## §2 — The change

**One conceptual separation, and it is the whole fix: `dynatol.f` is a STOPPING rule, `relres` is
the CORRECTNESS test.** Conflating them is the defect; `pf_solve_twin`'s own header already
states the doctrine ("the correctness assertion is the RELATIVE residual `d.relres`") and only
the gate had not been moved onto it.

1. **New `opt.tolmode = 'relative'`** in `pf_solve_twin`: `options_.dynatol.f = TOL_REL · scale`
   with `scale` READ off the guess path and **`TOL_REL = 1e-12`** — a stated safety factor,
   framed exactly as `TOL_ULP = 8` already is, and **not what does the work**. It is ~3.8× above
   the measured floor (2.66e-13 of `max|endo|` at the worst rung), and it is stated here before
   the runs rather than tuned to them.
2. ⚠ **`'derived'` and `'absolute'` are NOT touched.** `pf_phase2_probe`'s staged-attribution
   table is a PINNED historical record (§1.-85 row 5 = 8.137e-03, §1.-88) whose rows 1 and 2 are
   *defined* by those two modes. Redefining `'derived'` would silently re-baseline a pinned
   record — the §1.-88 prohibition. The staged table keeps running on `'derived'`.
3. **`pf_phase2_probe`'s live gate moves from `dP.ok` to the relative wall.** The seed/fixed-point
   asserts become: the solve must reach `d.relres < RELWALL` (= **1e-10**, the probe's existing,
   unchanged wall), with `d.ok`, `d.absres` and `d.tolf` all still REPORTED beside it. A solve
   that misses the stopping rule but meets the correctness wall is a PASS and says so; a solve
   that misses the correctness wall is a FAIL regardless of `d.ok`.

## §3 — What must hold (pre-registered pass criteria)

1. `pf_phase0_probe` reads `PF PHASE-0 PROBE: PASS` — unaffected, it is the control that the
   change did not touch the backward/PF equivalence.
2. `pf_phase2_probe` completes and reads `PF PHASE-2 PROBE: PASS`, with **LEG C under its
   UNWIDENED 1e-3 wall**.
3. **LEG C is within 5 % of its §1.-88 value of 1.151e-04**, or the difference is attributed. LEG C
   is a horizon-insensitivity measure, not a residual measure, so the stopping rule should barely
   touch it — and if it moves a lot, that is a finding about the change, not a success.
4. **The relative residual is REPORTED at every live solve and is < 1e-10.**
5. ⚠ **The negative control must still fire**: the identical solve stopped at 3 Newton iterations
   must read `relres ≥ 1e-10`. A gate moved onto a new quantity is worthless until that quantity
   has been seen failing (§1.-56).
6. The **staged attribution row 5 must still reproduce 8.137e-03** — the pinned record, proof
   that `'derived'` was not disturbed.
7. §6.2 / §6.3 / §6.5 complete; §6.3 reads `ALL WALLS PASS`; §6.2's misses stay the measured
   pre-stage-3 record **or improve under the now-live consumption state port** (§1.-90's
   prediction **P-B**: the twin-PF consumption share rises from ~37.5 % — **direction only**).

## §4 — Disclosure, stated before the runs

**This is a LOOSENING of the absolute stopping rule and it is published as one.** At the failing
rung it takes the wall from 1.000e-09 to ≈1.5e-08. What makes it legitimate is not the number but
the separation: the quantity that GATES becomes the relative residual, which is unchanged at
1e-10, is computed independently by `pf_resid_twin` from the compiled sparse Jacobian, and has a
control that can be seen failing. If criterion 5 does not hold, the change is reverted.

**Kill clause**: if `pf_phase2_probe` still cannot reach `relres < 1e-10`, the diagnosis in
§1.-94 §4 is wrong — the problem is not the wall — and the change is reverted with that recorded.
