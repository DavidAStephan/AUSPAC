# FINDINGS P20 — ⭑⭑⭑ **the per-equation stopping rule DELIVERS the ruled convention.** Five of five predictions held.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115/-116) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P20.md` (pre-registered, **not edited after**). Probe
`dd_twin/probes/pf_pereq2_probe.m`. ⚠⚠ **PROTOTYPE — nothing in the battery calls the new solver.**
`pf_solve_twin.m`, `pf_solve_ramp.m` and every battery item are untouched. No default moved.

## §1 The result

All four `pf_phase2_probe` solves under **`res_carry='hosts'`, `res_window=12`**, via
`pf_solve_ramp_pereq` with `mid_pereq = 0`:

| solve | ∞-norm rule @`TOL_REL`=1e-13 | per-equation rule | |
|---|---|---|---|
| T=200 no shock | CONVERGED 4.417e-16 | **CONVERGED** 4.417e-16 | |
| T=200 **shocked** | **NON-CONVERGED** (201 iter) | **CONVERGED** 5.528e-16 | ⭑ *the solve that killed the ruled flip* |
| T=400 no shock | CONVERGED 5.641e-13 | **CONVERGED** 5.641e-13 | recovered exactly |
| T=400 shocked | **NON-CONVERGED** | **CONVERGED** 5.720e-13 | |
| **LEG C** | **NaN** | **7.539e-05** (wall 1e-3) ✅ | |

**LEG C = 7.539e-05 is §1.-107 PASS 4's exact recorded value** for `hosts`/12 — measured there under
the ∞-norm rule at `TOL_REL` = 1e-12, recovered here under a per-equation rule at 1e-13. Two
different stopping rules, two different tolerances, the same answer: **that is the point.** A
stopping rule should change *where Newton lands*, not *what the model says*.

**And it changes nothing where the old rule worked**: under `none`, all four converge and LEG C reads
**1.177e-04 — a 0.00 % move** from the shipped value.

## §2 The correction that made the difference, and it was my own defect

P19's `pf_solve_ramp_pereq` applied the 1e-10 target at **every** rung, so each intermediate rung
stopped as soon as it was merely good enough and handed the next a **worse warm start**; by rung
T = 250 the `hosts` T = 400 solves stalled at 2.357e-10 — **worse than the ∞-norm rule's 5.641e-13**.
`mid_pereq = 0` runs intermediate rungs to their **stall** instead. **P-FF4 confirms the option was
not inert**: every intermediate rung reports `STALLED` (three for the T = 200 solves, seven for the
T = 400 solves), i.e. each ran past the point P19's code stopped at.

**P-FF2 holds**: the T = 400 solves land at 5.641e-13 / 5.720e-13, below 1e-10. **The 2.357e-10 stall
was the warm start, not the horizon** — the §1 diagnosis was right and it was pre-registered before
the re-run.

⚠ This is §1.-111's mechanism running backwards, in code written one pass earlier: *a better warm
start under a loose wall gives a worse answer* → *a looser per-rung target gives a worse warm start*.
`pf_solve_ramp` already encoded the fix — `opt.maxit` applies to the **final rung only** — and P19's
copy carried that convention for `outer_max` and **not** for the target itself.

## §3 The negative control fired, and this time it reached its object

P19's leg D applied 1e-30 at every rung, so it died at the **first** rung (T = 50) and never tested
the final-rung path it was meant to control. Restated as **P-FF5**: `mid_pereq = 0` so the ramp
reaches the final rung, `pereq = 1e-30` there so that rung cannot pass. Result: **STALLED at outer 4,
`RAMP DIED AT RUNG T = 200`** — the final rung, not the first. **The control fires, at its object.**

## §4 Predictions scored — five of five

| | outcome |
|---|---|
| **P-FF1** ⭑ all four CONVERGED, LEG C finite and < 1e-3 | **HOLDS** — 7.539e-05 |
| **P-FF2** T = 400 `relres` below 1e-10 | **HOLDS** — 5.641e-13 / 5.720e-13 |
| **P-FF3** `none` LEG C within 5 % of 1.177e-04 | **HOLDS** — **0.00 %** |
| **P-FF4** intermediate rungs STALL and are continued from | **HOLDS** — 3 and 7 stalls respectively |
| **P-FF5** the restated control fires at the final rung | **HOLDS** — died at T = 200, not T = 50 |

## §5 ⛔ What this does and does not license

**Does:** §1.-95's debt — *"a per-equation stopping rule is the principled answer and
`options_.dynatol.f` cannot express one"*, recorded 20 passes ago as **named, not fixed** — is
**demonstrably payable**, with a working instrument, on the exact object that blocked the principal's
ruling. Course (a) of `NEXT_SESSION_dd_twin_stopping_rule.md` has a measured path.

**Does not:** ship anything. Adoption replaces the stopping rule of **every** PF solve in the twin,
which is a **re-pinning pass**: rule N's clauses **restated** (⚠ clause 6 **cannot** import — a
stopping-rule change *redefines* the staged-attribution rows exactly as §1.-112's tolerance change
did, and §1.-112 answered it with the dimensionless LEG C column; the same device applies here), its
own pre-registration with a reproduction clause, a visibly-failing negative control, the full battery
in ladder order diff-read against a git-clean record, and the business-investment IRF re-published
(**14.9 %**, measured at `res_window` = 12 — *not* the memo's 23.3 %, which was window 1).

⚠ **And it would be TWO defaults at once** — the solver *and* the convention — which this chain has
never done and which "one change at a time" forbids without a ruling. The staging question (solver
first under `none`, then the convention; or both together) is itself a decision.

## §6 Stated limits

* A **prototype**. `pf_solve_pereq` / `pf_solve_ramp_pereq` are new files nothing calls, and LEG C
  here is `pf_phase2_probe`'s statistic **recomputed**, not that probe re-run. **The full battery
  under a per-equation rule is UNMEASURED** — eleven tokens, `T_valid`, the eight twin-PF IRF peaks,
  the pilot gate and the parity sign walls have not been through it.
* The stall detector is a **heuristic** (relative move in `relres` below 1e-3 over a burst), not a
  proof that the iterate is at a fixed point.
* `outer_max` = 60 throughout; every NON-CONVERGED verdict is relative to that budget.
* The inner Dynare wall is deliberately held loose so it is not the binding stop inside a burst —
  the device, and a named confound.
* Two conventions, one horizon pair. `hosts_real`'s own `PESTAR` obstruction (2.204e-10, rule P18)
  is **UNMEASURED** under the per-equation rule and course (b) is **not** reopened by this.
