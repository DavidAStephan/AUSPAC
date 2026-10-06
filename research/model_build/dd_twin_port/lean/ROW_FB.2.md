# ROW FB.2 — the battery's cost is invocation count, not Newton work — PRE-REGISTRATION

Status: **DESIGN + PREDICTION, WRITTEN BEFORE ANY BUILD.** Harness row: it cannot move an IRF number, and the test of that claim is
the equality run. Opened by the principal in session 2026-09-18. Driver `research/model_build/programmes/dd_form_production_2026-09-16/DRIVER.md`.
Model of record `consumption_joint.mod` `f45848fc0eca` (= `L103A`). Precedent for the form: **FB.1** (§1.-457), validated by an
equality run against the record battery before any verdict relied on it.

## 1. The measurement that opens it (battery `L104R`, 73 min)

| leg | wall | solver invocations | Newton iters | reported iter time | outside |
|---|---|---|---|---|---|
| `pf` | 31 min | 7,839 | 11,508 | 8.5 min | **22.5 min (73 %)** |
| `classtab` | 8 min | 1,477 | 4,231 | 2.4 min | 5.6 min |
| `lr` | 14 min | 1,034 | 1,435 | 4.9 min | 9 min |
| **total** | | **10,350** | **17,174** | **15.8 min** | **~37 min** |

Newton iterations per invocation, `pf` leg: **7,505 × 1**, 189 × 2, 95 × 3, 30 × 4, 4 × 5, 16 × 200 (the legacy `maxit` path).
**96 % of all solver calls carry exactly one Newton step.** Median step 7 ms; implied per-invocation overhead ~0.17 s, ≈ 24× the
step it wraps.

Cause, read from the code: `pf_solve_pereq` sets `o.maxit = inner` with `inner = 1` (`:53-57`) and disables Dynare's own
convergence test unconditionally (`:73-74`, `o.tolrel = 1e-15`, "it must NEVER be satisfied"), so the outer MATLAB loop drives
Newton one step at a time and pays `perfect_foresight_solver`'s setup per step. That is deliberate — §1.-117 needed a
**per-equation** stopping rule because Dynare exposes only a single infinity-norm scalar — but the rule needs a per-equation test
*at all*, not one *between every step*.

## 2. Leg (b) — `inner > 1`. THE ONE THIS ROW LANDS.

**Change.** `pf_solve_ramp` gains an opt-in `opt.inner` (default 1) passed to `pf_solve_pereq`, settable without touching call sites
by the environment variable `PF_INNER`. `pf_solve_pereq`'s `d.iter` stops being `k * inner` (which overstates whenever a burst
returns short) and becomes the **true sum of per-burst Newton counts**.

**Why it is safe, stated before the run.** `inner` does not change the starting guess, the Jacobian, the Newton direction or the
fixed point. Burst `k` with `inner = 4` takes exactly the iterates that bursts `4k-3 … 4k` take with `inner = 1`. The only thing
that moves is **how often the outer per-equation test is evaluated** — so the converged path is the same fixed point, reached by the
same sequence, with the stopping decision taken up to `inner - 1` steps late.

**What that costs.** Both stall rules are burst-counted: the 0.1 %-band rule needs `k >= 3` (`:104`) and the floor rule needs 3
consecutive sub-1e-14 bursts (`:115`). At `inner = 4` those cost up to `3 × 4 = 12` Newton steps instead of 3 — ~84 ms of extra
Newton against ~1.0 s of saved invocation overhead per rung. ⛔ **Neither rule is re-tuned**: 3 observations is the rule's
statistical content and re-tuning it to claw back 9 Newton steps is exactly the "loosen a wall so it won't matter" trap that killed
§1.-117 PASS 21.

**`PF_INNER = 4`** for the landing run. Grounds: rungs converge in 7–8 steps, so `inner = 4` reaches the floor in 2–3 bursts;
`inner = 8` saves one further burst and pays 24 floor steps for it (measured arithmetic above, `[inferred]` until the run).

### Predictions (pre-registered)
| # | prediction | kill if |
|---|---|---|
| P1 | every report token identical to `L104R` **except** lines carrying a residual at the double-precision floor or a Newton-iteration count | any *verdict*, wall, PASS/FAIL, band count or IRF number differs |
| P2 | solver invocations fall by **≥ 40 %** (10,350 → ≤ 6,200) | fall < 20 % |
| P3 | total Newton iterations rise by **≤ 3×** (17,174 → ≤ 52,000) | more than 3× |
| P4 | battery wall clock falls to **50–62 min** (from 73) | ≥ 70 min |
| P5 | no new `rampfail`, no `pereq_mode` changing from CONVERGED/STALLED to NON-CONVERGED/DIVERGED on any leg | any such change |
| P6 | D0/D1/D2′/D3/D4/D5 scoreboard lines identical to `L104R` | any difference |

**Controls.** (i) With `PF_INNER` unset the code path is byte-identical — asserted by reading the diff, and by a smoke solve whose
`d.hist` matches the pre-change run exactly. (ii) The negative control at `pf_phase2_probe:791` (`maxit = 3`, the relative-residual
wall made to fire) uses the LEGACY path and must still fire — it is the proof the wall means anything (§1.-56).

**Kill clauses.** Any of P1–P6 failing ⇒ REVERT, no adjudication. `PF_INNER` is not "tuned" to recover a failed prediction.

## 3. Leg (a) — skipping the ramp on a warm start. SCOPED, NOT LANDED.

`pf_solve_ramp:52` **deletes** any guess handed to it (`if isfield(opt,'guess'), opt = rmfield(opt,'guess'); end`), so the shocked
solve at `pf_phase2_probe:759` re-climbs from a cold T = 50 although the converged same-horizon baseline `fooT0` is in memory.
Evidence it is unnecessary: `research/model_build/programmes/dd_form_production_2026-09-16/N1_3_evidence/n13_mce_paths.m` warm-starts the shocked MCE solve
from the base path at T = 400 with no ramp and reaches **relres 1.17e-15 / 1.70e-15 / 1.27e-15** on `eps_c` / `eps_tp` / `eps_s`.

⛔ **Deferred, and the reason is not caution for its own sake.** Leg (b) cannot change which fixed point is reached; leg (a) changes
the **basin**, and in a nonlinear model a different basin is a different answer. The instrument that would license it is **W1**, the
guess-independence wall (`pf_gates_twin.m:44`), which is run at ONE gate and not at every solve. Landing leg (a) therefore needs its
own row: W1 evidence per call site, not a global flag. Filed as **FB.3**.

⛔ The baseline's ramp is NOT removable and this row does not propose to: a flat guess at T = 200 under trend-ON **diverges**
(residual Inf at maxit 500) because the trended solution is ~2.7× the launch level by Q200 and `sim1` is pure Newton with no line
search; the same guess at T = 50 converges in 7 iterations (`pf_solve_ramp.m:6-14`).

## 4. Exit
Equality run `FB2A` against `L104R` on the same model. P1–P6 all met ⇒ LAND, `PF_INNER=4` becomes the default in
`run_step_fast.sh` only. `run_step.sh` (the RECORD battery) keeps `inner = 1` — FB.1's precedent: the fast tier may skip work, the
record tier never does.

---

# ADJUDICATION (2026-09-18) — **REVERTED. THE PREMISE IS REFUTED.**

No battery was spent. The smoke killed it, which is what the smoke is for.

## Smoke 1 — the same ramp, T = 100, `pf_exhibit_setup` cached, `tic/toc` around `pf_solve_ramp` ONLY

| | `inner = 1` | `inner = 4` |
|---|---|---|
| `pereq_mode` | STALLED · STALLED | STALLED · STALLED |
| relres | 9.865e-16 | 1.973e-15 |
| **ramp elapsed** | **5.2 s** | **20.7 s** |
| max abs path difference | — | 1.046e-10 (rel 8.18e-15) |

**`inner = 4` is 4× SLOWER.** P4 predicted 50–62 min against 73; the direction is wrong, not the size. Pre-registered kill clause:
REVERT, no adjudication, no tuning of `PF_INNER` to recover it. Done — both files restored surgically (the tree carries N1.2b's
uncommitted `accept_relres` work in `pf_solve_ramp.m`, so `git checkout` would have destroyed it; `git diff` now shows exactly
N1.2b's 7 lines and nothing else).

## Smoke 2 — why. `fb2_cost.m`: one model, one guess, one horizon, only Dynare's `maxit` moves

```
FB2COST  maxit |  elapsed s | dynare iters | s per iter
FB2COST      1 |    14.486 |            2 |    7.2428     <- cold: JIT + model-function warm-up
FB2COST      2 |     0.438 |            2 |    0.2189
FB2COST      4 |     0.437 |            2 |    0.2185
FB2COST      8 |     0.428 |            2 |    0.2139
```

If the cost were **per call**, raising `maxit` would be free. It is flat here only because all three later trials start from the
same converged path and `sim1` stops after 2 steps whatever the budget — so the measured quantity is **0.22 s per Newton
iteration**, against the **7 ms** Dynare prints as `time =` on its `Iter:` line.

⭐ **Dynare's printed iteration time is ~3 % of what an iteration costs.** `time =` is the linear solve; Jacobian assembly,
residual evaluation and `oo_`/`M_` marshalling are not in it. **The "~0.17 s of per-invocation overhead" in this row's §1 was that
missing per-step work, misattributed to the call.** There is no packaging waste to recover: `inner = 4` takes 4× the Newton steps
and therefore 4× the time.

## What is now established
1. **The battery's cost IS Newton work.** 17,174 iterations × ~0.22 s ≈ 63 min — essentially the whole of `L104R`'s 73 minutes.
   The `inner = 1` design costs nothing; it is not the reason the battery is slow.
2. ⇒ **The only lever is fewer Newton steps, not cheaper ones** — i.e. better warm starts. That is leg (a) / **FB.3**, whose value
   this negative result raises rather than lowers.
3. ⚠ **A latent reporting defect, found and NOT fixed here.** `pf_solve_pereq:102` sets `d.iter = k * inner`, but smoke 1's final
   rung reported `outer = 3` with `iter = 6` — bursts take **2** Newton steps at `inner = 1`, not 1. So every `iterations = N`
   printed from this path **understates the real count, by about half**. Fixing it changes numbers in committed reports, so it
   needs its own row and its own equality run. Filed as **FB.4**. ⛔ Do not quote an `iterations =` figure from a pereq path until
   FB.4 lands.

## Cost of the row
Two smoke runs (~1 min of MATLAB) and no battery, against a 64-minute battery and a wrong conclusion. The pre-registration is what
made the refutation legible: P4 named the direction *and* the size before the run, so a 4× slowdown could not be re-read as a
partial success.
