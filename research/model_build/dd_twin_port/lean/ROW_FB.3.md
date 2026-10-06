# ROW FB.3 — warm-start instead of ramping — CLOSED NEGATIVE BEFORE ANY BUILD

Opened by §1.-463 as "the only remaining lever" after FB.2's premise was refuted. **Closed the same day, on measurement, without a
line of code changed.** The ramp is not overhead. It is a continuation method, and it is *cheaper* than the warm start that was
supposed to replace it.

## The comparison (both T = 400, both forward-regime, both on the model of record)

**Ramped** — the LR probe leg of battery `L104R`: 1,034 solver calls, 1,435 Newton iterations, 294.6 s of reported iteration time,
over 14 arms × {MCE, HY} + 2 no-shock references = **30 forward paths** (the R0 column is `simul_backward_model` and runs no PF
solve at all).

> **≈ 48 Newton iterations and ≈ 9.8 s per path.**

**Warm-started, ramp-free** — `n13_mce_paths.m`, which solves the MCE shocked path at T = 400 in a single `pf_solve_twin` seeded
with the converged no-shock path (`b1.guess = oo0.endo_simul`):

| arm | solver calls | Newton iterations | reported iteration time |
|---|---|---|---|
| `eps_c`  | 41 | 72 | 18.47 s |
| `eps_tp` | 31 | 61 | 17.64 s |
| `eps_s`  | 41 | 63 | 12.85 s |

> **≈ 65 Newton iterations and ≈ 16.3 s per path.**

## The finding
**The warm start is ~1.35× the iterations and ~1.7× the wall clock of the ramp it was meant to replace.** `[inferred]` on the
per-path averaging — the LR probe's 30 paths are not all as expensive as these three — but the direction is not close enough to
be an artefact of the averaging.

**Why, and it should have been obvious from the design.** The ramp's early rungs solve a *smaller problem*: T = 50 is one eighth of
the unknowns of T = 400, and stacked-Newton cost scales with the horizon. The ramp spends its iterations where they are cheap and
hands each rung a guess good enough that the next needs only a handful — rungs 50…400 sum to 1,800 horizon-quarters against 400 for
a direct solve, but the *iteration count* falls by more than the horizon sum rises. A warm start from the no-shock path is a worse
guess than it looks: the shock genuinely moves the path, so all ~65 iterations are paid at full T = 400 size.

⇒ **`pf_solve_ramp:52` deleting the caller's guess is not the defect §1.-463 took it for.** The ramp supplies a *better* guess than
the caller has.

## What this closes and what it leaves
- ⛔ **FB.3 is CLOSED NEGATIVE.** Do not re-propose replacing the ramp with a warm start. If it is ever re-opened, the thing to
  measure first is this table, not the `rmfield` on line 52.
- ⭐ **The battery's Newton work is intrinsic.** ~250 nonlinear solves of a 391-equation × 400-period stacked system, ~50 iterations
  each, by the cheapest continuation the repo has. FB.1's 126 → 64 min came from skipping *legs*, not from making solves cheaper —
  and on this evidence that remains the only lever that has ever worked.
- 📐 **A third finding, measured on the way and NOT worth a row.** 28 solver calls in `L104R` run to the `maxit = 200` cap
  (`pf_solve_twin.m:109`) — 5,600 iterations, **33 % of the battery's total**. They are provably null: the error is *bit-identical*
  from iteration 2 to iteration 200 (2.60889e-09, traced in the `pf` log at line 80892), Dynare's sqrt(eps) zero-step dead zone,
  which `pf_solve_pereq` exists to escape and which the exhibits' direct `pf_solve_twin` calls never got. ⚠ **But a null step is
  ~7.5 ms, not 0.22 s** — each of those solves costs ~1.5 s and all 28 together cost **~40 s of a 73-minute battery.** Real waste,
  negligible money. Recorded so the next reader who finds "33 % of iterations are null" does not build a row on it, as this session
  did twice.
