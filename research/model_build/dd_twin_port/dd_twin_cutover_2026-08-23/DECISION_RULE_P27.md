# DECISION RULE P27 — successor to P26, whose K1 was UNSATISFIABLE BY CONSTRUCTION

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + P24/P25/P26 working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23, BEFORE the re-run -->

**Pre-registered. P26 is NOT edited** — a clause that turns out wrong is recorded in its
successor (the chain's own method, §1.-115/-117).

## §0 ⛔ WHAT HAPPENED TO P26, stated before anything else

P26's **K1** required `pf_legb_probe`'s leg A to reproduce §1.-107's `5.153e-10` at its pinned
`tolrel = 1e-12`. It read **4.417e-16**, and the probe's own token went `VOID`.

**⚠⚠⚠ K1 CANNOT BE SATISFIED, AND NOT BECAUSE ANYTHING IS BROKEN.** `pf_solve_pereq.m:74` reads:

```matlab
o.tolrel = 1e-15;   % unconditional: a caller's own tolrel must not re-loosen the inner wall
```

§1.-117 adopted the per-equation rule on `pf_solve_ramp` and **deliberately overrides any
caller's `tolrel`** — that override is the fix that made the adoption work (§1.-117's third
instance of "a device meant to remove a wall's influence re-creating it elsewhere"). Leg A pins a
tolerance the solver no longer honours, so its `dynatol.f` came back **1000× tighter**
(2.582e-08 → 2.582e-11) and the §1.-107 stopping-rule failure it exists to reproduce **cannot
occur on the ramped path any more.**

**⚠⚠⚠ THE TRANSFERABLE LESSON: A REPRODUCTION CONTROL THAT PINS A TOLERANCE IS RETIRED BY AN
ADOPTION THAT OVERRIDES THAT TOLERANCE.** `pf_legb_probe`'s `VOID` token will now fire forever, and
it reads like a failure while being a consequence of a documented, intended change. This is the
**9th instance** of the §1.-111/§1.-116 D-FLOOR pattern — a predicate that cannot be satisfied by
the thing it names — and **P26's K1 imported it, which makes 10.** I wrote a control whose
satisfiability I had not checked against the adopted solver, in a chain whose standing rule is
exactly *"check a quoted threshold was measured in THIS configuration"*.

## §1 THE REPLACEMENT CONTROLS, and an honest disclosure about how they were chosen

⚠ **DISCLOSED: I have already seen P26's run output.** Controls chosen after seeing the data are
weaker than controls chosen before it, and saying so is the point. Both below are therefore
stated as *mechanism* tests that the data could still fail on a fresh run, not as re-assertions
of numbers I have read.

* **C1 — DETERMINISM / REPRODUCTION.** Leg **D** must come back **bit-identical to §1.-114's
  record**: `relres` 4.322e-11, `iter` 201, worst equation `AU_HH_OCOR_L` @Q200, `ok = false`.
  Leg D is the leg the adoption did *not* change, so it is the reproduction anchor leg A can no
  longer be. If it moves, the harness is not measuring the same object and **nothing is
  concluded.**
* **C2 — IS LEG C's CONVERGENCE REAL, OR A STOPPING ARTEFACT?** This is the substantive test and
  it is the §1.-111 diagnostic the report already prints. A solve that genuinely converged sits
  at **its own floor**, with `absres/dynatol.f` **well below 1** (Newton overshot the wall). A
  solve merely *stopped* sits **at the wall**, ratio **near or above 1** — which is exactly what
  leg D shows (2.483). **Leg C counts as converged only if BOTH: `relres` at the machine floor
  (< 1e-14) AND `absres/dynatol.f` < 0.5.** If leg C is at the floor but wall-bound, the
  "neighbourhood is thin" caveat is **NOT** retired for it.
* **C3 — NO ADOPTION.** Unchanged from P26 K2. Whatever the legs return, nothing is configured on
  the strength of it. This updates a **caveat**, not a configuration.
* **C4 — SCOPE.** No battery token moves. `pf_legb_probe` is not a battery item.

## §2 PREDICTIONS

* **P-A** C1 holds — leg D is bit-identical. *(Falsifiable: a non-deterministic harness fails it.)*
* **P-B** ⭑ **WITHHELD on C2's outcome for leg C**, carried over from P26's P-C and for the same
  reason: legs C and D fail for a *terminal-condition* reason, and §1.-116/-117 measured the
  per-equation rule curing a *stopping-rule* stall. Those are different objects. I will not
  predict whether leg C's convergence is genuine — **C2 is written to be able to say NO.**
* **P-C** The probe's token stays `VOID` and **that is now the correct reading of a retired
  control, not of a failed run.** Its five `P-AA*` predictions are §1.-114 predicates evaluated
  against a solver that postdates them; they are stale predicates and are read as such.

## §3 EXIT

C1 holds and C2 is applied to legs C and D, with the caveat retired **only** for a leg that
passes both limbs of C2 — and shipping unchanged for any leg that does not.
