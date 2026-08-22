# DECISION RULE P20 — the prototype's OWN defect: per-rung early stopping degrades the ramp's warm start.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-115. Successor to `DECISION_RULE_P19.md`, whose **clause 4** fired (P-EE3 held, P-EE5
failed). Probe `dd_twin/probes/pf_pereq2_probe.m`. ⚠⚠ **PROTOTYPE ONLY**, same scope as P19: nothing
in the battery calls the per-equation solver, no default moves, the 1e-10 wall is untouched.

## What P19 measured, and the defect it exposes in P19's own code

| | ∞-norm rule @1e-13 | per-equation rule (P19) |
|---|---|---|
| `hosts` T=200 **shocked** (the kill) | **NON-CONVERGED**, 201 iter | ⭑ **CONVERGED**, 5.528e-16 |
| `hosts` T=400 no shock | CONVERGED, 5.641e-13 | ⚠ **STALLED** at rung T=250, 2.357e-10 |
| `hosts` T=400 shocked | **NON-CONVERGED** | ⚠ **STALLED** at rung T=250, 2.381e-10 |
| `none` LEG C | 1.177e-04 | **1.177e-04**, 0.00 % move |

⭑ **The rule fixes the leg that killed the flip.** ⚠ **And it BREAKS a T=400 solve the ∞-norm rule
got right** (5.641e-13 → a stall at 2.357e-10). That is not the per-equation idea failing; it is
`pf_solve_ramp_pereq` applying the **1e-10 target at EVERY rung**, so each intermediate rung stops
as soon as it is merely good enough and hands the next rung a **worse warm start**. By rung T=250
the accumulated slack puts the Newton in a basin whose fixed point sits **outside** the wall.

⚠⚠⚠ **This is §1.-111's mechanism running in the opposite direction, and it is my own construction
that did it.** §1.-111: *a better warm start under a loose absolute wall gives a worse answer.* Here:
*a looser per-rung target gives a worse warm start and the ramp degrades.* `pf_solve_ramp` already
knew this — it applies `opt.maxit` to the **final rung only**, precisely so intermediate rungs are
never stopped short. `pf_solve_ramp_pereq` copied that convention for `outer_max` and **not** for
the target itself.

## The change — one option, in the prototype only

`pf_solve_ramp_pereq` gains `opt.mid_pereq`: the target applied at **intermediate** rungs
(default = `opt.pereq`, i.e. today's behaviour, so the option is inert unless set). With
`mid_pereq = 0` an intermediate rung runs until it **STALLS** — its own best achievable iterate —
and a `STALLED` intermediate rung is **accepted and continued from**, because a stall *is* that
rung's fixed point, not a failure. The **final** rung is unchanged and still judged against `pereq`.

`pf_solve_pereq.m` is **untouched**. `pf_solve_twin.m` / `pf_solve_ramp.m` / every battery item are
untouched.

## Predictions — stated before the run, never edited after

* **P-FF1** ⭑ with `mid_pereq = 0`, **all four** `hosts`/12 solves reach **D-PEREQ CONVERGED**, and
  **LEG C is finite and < 1e-3**. This is P19's P-EE5 re-run against the corrected prototype.
* **P-FF2** the T=400 `hosts` solves' `relres` lands **below 1e-10** — the 2.357e-10 stall was the
  warm start, not the horizon. ⚠ If they stall at ~2.36e-10 again, the obstruction is **real and at
  rung T=250**, the diagnosis in §1 is wrong, and that is the finding.
* **P-FF3** the `none` control still gives **LEG C within 5 % of 1.177e-04** (P-EE6's band and its
  warrant, referred to, not restated).
* **P-FF4** intermediate rungs report **STALLED** and are continued from — i.e. `mid_pereq = 0`
  genuinely runs them past the point today's code stops at. ⚠ If no intermediate rung stalls, the
  option changed nothing and P-FF1's result is uninterpretable.
* **P-FF5** the negative control (`pereq = 1e-30` at the FINAL rung, `mid_pereq = 0`) still fails
  visibly. ⚠ **P19's leg D failed at the FIRST rung**, so it never tested the final-rung path; this
  restates the control so it reaches the object it is supposed to control.

## The rule

1. **P-FF1 holds** → the per-equation stopping rule **delivers the ruled convention**, and §1.-95's
   debt is demonstrably payable. ⛔ Still ships nothing: adoption is a re-pinning pass across every
   PF solve, with rule N's clauses RESTATED, and it goes to the principal with the measurement.
2. **P-FF1 fails with P-FF2 stalling again** → there is a **second, real obstruction at rung T=250
   in `AU_PQ_O`**, independent of the stopping rule, and it is named as the next object.
3. **P-FF4 fails** → the option is inert, the run is uninterpretable, and nothing is concluded.

## Hard rules carried in

Production untouched. Prototype-only. Nothing committed. Judged by the report token. A prediction
that turns out wrong is recorded in the SUCCESSOR, never edited here.
