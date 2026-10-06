# DECISION RULE P6 — PASS 6: is the PF degradation CONDITIONING, or a NORMALISATION ARTEFACT?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a43c62c0 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-109. Probe `dd_twin/probes/pf_fixedpoint_probe.m`. **Report-only.** Successor to
`DECISION_RULE_O.md`, whose verdict was recorded and **not accepted** (its device omitted `termPE`
and so did not reproduce the failure — its own P-P2 said so).

## The target, confirmed by two independent probes

Carried residuals cost the PF solve **4–5 orders of accuracy**, and both §1.-107 and §1.-108 locate
it at the **terminal-condition fixed point**, which every downstream leg inherits through `PESTAR`:

| leg | `none` | `hosts`/12 |
|---|---|---|
| seed solve, ramped, **no `termPE`** | 6.978e-16 | 6.590e-16 — **unchanged** |
| **terminal-condition fixed point** | 9.692e-16 | **8.913e-12** |
| LEG B (consumes `PESTAR`) | 7.114e-16 | 6.033e-11 |
| LEG C (consumes `PESTAR`) | 1.510e-03 | 1.240e-02 |

⚠ And the **economics is invariant to three decimals** (§1.-108's E3 ladder), which already says the
problem is numerical. This pass asks *which kind of numerical*.

## The hypothesis this pass exists to test — and it is falsifiable

`pf_resid_twin.m` defines the correctness test as the worst residual **divided by its own
equation's scale**, where that scale is
`S(e,t) = max |value|` over the endogenous variables appearing in equation `e`, across `t−1, t, t+1`
(read from the compiled sparse Jacobian). The only guard is `S(S == 0 | ~isfinite(S)) = 1` — an
**exact**-zero guard, with no floor for a **near**-zero.

**The convention's entire effect is to move gap variables toward zero**: window means go
`Y_GAP` +0.0633 → −0.0051, `I_GAP` +3.834 → −0.068 %/q, `U_GAP` −5.17 → +0.38 pp,
`PI_GAP` +0.582 → −0.018 %/q. A mean-reverting gap that no longer sits far from zero **crosses**
zero, and at the crossing period `S` for any equation written purely in gaps collapses. The same
absolute residual then reads as an enormous *relative* one — **with no loss of actual solution
accuracy.**

If that is what is happening, the degradation is a **normalisation artefact of the correctness
test**, of exactly the class `dynatol`'s `max(1e-9, ·)` floor already guards against elsewhere — and
the convention is **not** blocked on accuracy at all.

⚠ **The honest alternative**, and it is why this is a measurement: the carried residuals are a
persistent forcing over 400 quarters and may genuinely worsen the stacked system's conditioning, in
which case the absolute residual itself rises and the convention is blocked for real.

## The legs

`pf_solve_fp(2T = 400, ·, pstarOpt, binfo, FP_TOL, FP_MAX)` — the fixed-point call itself, **with
`termPE` in the loop**, which is what rule O's device omitted — under `res_carry = 'none'` (CONTROL)
and `res_carry = 'hosts'`/12. For each: `relres`, `absres`, the worst-relative **equation** and
**period**, and — the point of the pass — that equation-period's **scale `S`** and **raw residual
`|R|`**, plus the five worst `(equation, period, |R|, S, ratio)` rows and a count of equation-periods
above the 1e-10 wall.

## Predictions — stated before the run

* **P-R1** the CONTROL reproduces a fixed-point `relres` in the 1e-16 class. Otherwise VOID.
* **P-R2** the convention leg reproduces the degradation — `relres` ≥ 1e-12.
* **P-R3** the worst-relative **equation** under the convention is one written in **gap** variables
  (or otherwise differs from the control's).
* **P-R4** **the degradation is dominated by the SCALE**: at the convention's worst point, `S` is
  smaller than the control's worst-point `S` by **more than 100×**, while `|R|` rises by **less than
  10×**.

## The rule

1. **P-R4 holds** → **NORMALISATION ARTEFACT.** The correctness test divides by a per-equation scale
   that collapses precisely where the convention does its work. The fix is a **scale floor** in
   `pf_resid_twin` — the same class as `dynatol`'s existing `max(1e-9, ·)` — and it is **NOT built
   here**: it changes the correctness test that gates every PF wall in the twin, so it is a
   pre-registered pass of its own with its own negative control. ⚠ **A floor on a correctness test
   is a wall change and must be treated as one**: it needs a control that visibly fails, it must
   apply to every leg, and the shipped numbers must be re-published.
2. **P-R4 fails, `|R|` rises ≥ 10×** → **CONDITIONING.** The carried residuals genuinely worsen the
   stacked system. The convention is blocked on accuracy, that is a real property, and the ship
   question goes to the principal with it.
3. **P-R4 fails ambiguously** (both move by comparable factors) → report the decomposition and take
   no verdict; a mixed cause needs a different instrument.
4. **P-R2 fails** → the degradation does not reproduce from this call site; that is a finding about
   the harness, not the model.
5. **P-R1 fails** → VOID.

## What this pass will NOT do

Not change `pf_resid_twin`. Not flip any default. Not re-run the battery. **Diagnose only** — the
last three passes each earned their keep by refusing to build on an unmeasured attribution, and this
one is the direct consequence of rule O's device not reproducing its own failure.

## Hard rules carried in

Production untouched. `res_carry` default `'none'`. Judged by the report token.
