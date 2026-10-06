# DECISION RULE P28 — the two stopping rules coexist: is the mixture harmless, and is `TOL_REL` still load-bearing?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23, BEFORE the run -->

**Pre-registered. Not edited after the run.** Driver `NEXT_SESSION_dd_twin_cutover.md` §3(2)
and §3(3). Successor to P27 (§1.-121).

## §0 THE TWO QUESTIONS, and why they are one object

§1.-117 adopted the per-equation rule on `pf_solve_ramp` — **three** call sites — and deliberately
left `pf_solve_twin`'s ~20 direct call sites on the ∞-norm rule. The driver records the
consequence: *"the battery passes with the mixture — which is a fact about this battery, not a
proof the mixture is harmless."* And §3(3): `opt.maxit` routes every negative control to the
legacy path **by design**, so **no control has ever fired under the per-equation rule.**

Both are questions about **the legacy path's stopping rule**, so they are measured together.

## §0.1 ⚠ THE FRAMING THAT MAKES THIS ANSWERABLE WITHOUT A REWRITE

"Extend the per-equation rule to sixteen call sites" is a re-pinning pass and is **not** what this
does. The answerable question is narrower and decides the same thing:

> **Is `options_.dynatol.f` — i.e. `TOL_REL` — actually BINDING at any live legacy solve?**

If Newton reaches its own floor at every shipped solve, the ∞-norm wall is not determining any
published number, extending the rule would be a no-op there, and `TOL_REL` is not load-bearing.
If some live solve is **wall-bound**, the mixture is deciding a shipped number and that is a
finding.

**The discriminator is `absres / dynatol.f`** — the §1.-111 diagnostic, validated at §1.-121 where
it separated `pf_legb_probe` leg C (**1.098**, wall-bound, cured by the per-equation rule) from
leg D (**2.483**, never reached the wall, not cured). Ratio **near or above 1** = the wall
decided when Newton stopped. Ratio **far below 1** = Newton overshot the wall and landed at its
own floor.

## §0.2 PROVENANCE OF EVERY QUOTED THRESHOLD (rule P16 §0.3; §1.-111 ×10)

* The **0.5** cut between BINDING and FLOOR is **declared here, not imported** — it is a round
  number chosen so that leg C (1.098) and leg D (2.483) sit above it and legs A/B/E (0.140) sit
  below, i.e. it separates the two behaviours §1.-121 already measured. It is a *label*, not a
  wall: no verdict in this pass turns on a solve landing at 0.49 vs 0.51, and the ratios are
  printed so a reader can re-cut them.
* The **1e-10** correctness wall and **`TOL_REL` = 1e-13** are the live shipped values, untouched.
* ⚠ **AND THE SOLVER IS CHECKED, NOT ONLY THE CONVENTION AND THE TOLERANCE** — §1.-121's own
  lesson, where a control pinned a tolerance the adopted solver overrides unconditionally
  (`pf_solve_pereq.m:74`). Every leg below states which solver it runs through.

## §1 THE LEGS

* **LEG 1 — IS THE WALL BINDING ANYWHERE LIVE?** Run the shipped legacy solves reachable through
  `pf_exhibit_setup` (no-shock and shocked at T = 200; the T = 100 gate solve; a permanent-shock
  leg) through `pf_solve_twin`, and print **`ok`, `iter`, `tolf`, `absres`, `relres`, `fp`, and
  the ratio** for **every** one — §1.-115's rule, not only for the one that has failed before.
* **LEG 2 — DOES THE PER-EQUATION RULE MOVE THEM?** The same solves through `pf_solve_pereq`
  (`pereq = 0`, run to the fixed point — what the live ramped path passes). **CLAUSE 10 applies**:
  any solve whose `relres` is worse than its LEG 1 value by more than one order is a regression
  and is reported as one.
* **LEG 3 — THE CONTROL COVERAGE GAP.** (a) the shipped `maxit = 3` control on the legacy path
  must FIRE (`relres` ≥ 1e-10). (b) a **per-equation analogue** — `pf_solve_pereq` with
  `outer_max = 1` — must ALSO fire. ⚠ **If (b) cannot be made to fire, the coverage gap is
  CONFIRMED and named, not explained away.**

## §2 KILL CLAUSES

* **K1 REPRODUCTION.** LEG 1's no-shock solve must reproduce the shipped §6.2 value
  (`5.026e-15`, `pf_monetary_irf_report.txt`). If it does not, the probe is not running the
  shipped configuration and **nothing is concluded**. ⚠ Checked against the *solver* as well:
  LEG 1 runs `pf_solve_twin` directly, which is the same object the exhibit runs.
* **K2 NO ADOPTION.** Nothing is changed on the strength of this run. It is a measurement that
  informs a **future** ruling on extending the rule and retiring `TOL_REL`; the staging is
  itself a ruling (§1.-116) and stays with the principal.
* **K3 SCOPE.** No default, wall, tolerance or call site moves. No battery token may change.
* **K4 A DIVERGED SOLVE IS A MEASUREMENT** — guard on non-finite `relres` and report it.

## §3 PREDICTIONS

* **P-A** LEG 1 reproduces the no-shock `5.026e-15`.
* **P-B** ⭑ **WITHHELD on how many live solves are wall-bound.** §1.-121 measured the ratio on
  *perturbed* configurations (legs C/D of `pf_legb_probe`), and the shipped legs are a different
  object — §1.-115's lesson, which has now paid four passes running. I will not predict the count.
  What I commit to in advance: **if any live solve is wall-bound, `TOL_REL` is load-bearing and
  the mixture is deciding a shipped number** — that reading is fixed now, before the answer.
* **P-C** LEG 3(a) fires. *(If the shipped control does not fire, that is a regression and
  outranks everything else in this pass.)*
* **P-D** ⚠ I predict LEG 3(b) **CAN** be made to fire with `outer_max = 1`, because one burst of
  one Newton step from a cold guess cannot reach a 1e-10 per-equation residual. **If it does
  fire, the coverage gap is closable and I will say what it would cost; if it does not, the gap
  is confirmed.** Recorded now so the outcome cannot be re-read after the fact.
