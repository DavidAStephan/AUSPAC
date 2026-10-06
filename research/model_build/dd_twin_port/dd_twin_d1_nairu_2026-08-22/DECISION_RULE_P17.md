# DECISION RULE P17 — PASS 16's successor: IS THERE A TOLERANCE WINDOW WHERE `hosts` BOTH CONVERGES AND IS CORRECT?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (clean; P16's flip REVERTED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-115 (PASS 16). Successor to `DECISION_RULE_P16.md`, whose **K5 fired**. Probe
`dd_twin/probes/pf_convention_window_probe.m` (a NINTH successor; `pf_convention_solve_probe.m` and
its report are UNTOUCHED). **DIAGNOSE ONLY — no default moves, no battery item is re-run, the 1e-10
wall is untouched, nothing is adopted.**

## What PASS 16 measured, and why one number is now missing

PASS 16 ran the ruled flip and K5 fired. `pf_convention_solve_probe` then located the kill in a 2×2:

| | `tolrel` 1e-13 (shipped) | `tolrel` 1e-12 (pre-§1.-112) |
|---|---|---|
| **`hosts`/12** | **NON-CONVERGED** at solve 2 | LEG C **7.539e-05** ✅ |
| **`none`** (shipped) | LEG C 1.177e-04 ✅ | LEG C 1.177e-04 ✅ |

**The two changes do not commute**, and the reason is now visible per solve:

| `tolrel` | LEG B = T=200 **no shock** | T=200 **shocked** |
|---|---|---|
| 1e-12 | CONVERGED, `relres` **5.153e-10** — ❌ **fails the 1e-10 correctness wall** (§1.-107's kill) | CONVERGED, 4.904e-10 |
| 1e-13 | CONVERGED, `relres` **4.417e-16** — ✅ (§1.-114's cure) | **NON-CONVERGED**, `absres` 2.047e-09 vs `tolf` 1.526e-09 at ramp rung T = 100 |

⚠⚠⚠ **§1.-114 measured only the UNSHOCKED solve.** Its LEG B is `pf_solve_ramp(T, a, fullb)`, and
all five of its legs varied tolerance, `PESTAR` and convention on **that one solve**.
`pf_phase2_probe` needs **four**. So "LEG B is VOID" was true, is still true, and **was never
sufficient** — the chain cured the leg it was looking at and never looked at its shocked twin.

⚠ **And the non-convergence is a STOPPING-RULE failure, not a correctness failure.** The stalled
solve's `relres` is **1.346e-11**, comfortably **inside** the 1e-10 correctness wall, while its
`absres` 2.047e-09 never gets under `dynatol.f` = 1.526e-09. That is **§1.-95's own named debt**
biting for the first time: the stopping rule normalises by `max|endo|` while the correctness test
normalises per equation, and `options_.dynatol.f` cannot express a per-equation rule.

**So the missing number is whether the two windows overlap anywhere.** §1.-112 established the
usable `TOL_REL` range as **[1e-12, 1e-14]**; only its two endpoints have been measured under
`hosts`, and they fail for opposite reasons.

## The legs — `res_carry='hosts'`, `res_window=12` throughout, tolrel swept

| leg | `tolrel` | why this rung |
|---|---|---|
| W1 | 1e-12 | the §1.-107 anchor, re-run here so the ladder has its own control |
| W2 | 5e-13 | first interior rung |
| W3 | 3e-13 | interior |
| W4 | 2e-13 | interior, nearest the failing end |
| W5 | 1e-13 | the PASS 16 kill, re-run as this ladder's other control |
| W6 | 1e-14 | §1.-112's ruled floor of the usable window |

Each leg runs the **same four solves** `pf_phase2_probe` needs, with `PESTAR` derived once at
2T = 400 under `hosts` (its `pf_exhibit_setup` doctrine), and reports per solve: the **D-LEGFAIL**
name (ERRORED / DIVERGED / NON-CONVERGED / CONVERGED — rule P16 §2, referred to, not restated),
`d.ok`, `d.iter`, `d.tolf`, `d.absres`, `d.relres`, worst equation/period, and the ramp rung if the
ramp died. Then LEG C, and LEG B's correctness `relres` against the **unchanged** 1e-10 wall.

## DEFINITIONS — stated once (rule P16 §2 carries over verbatim; these are the two new ones)

**D-WINDOW** — a `tolrel` is *in the window* iff **all four** solves are **CONVERGED** **AND** LEG B's
`relres` **< 1e-10** **AND** LEG C is finite and **< 1e-3**. All three, at that same `tolrel`.

**D-LADDER** — the six rungs W1…W6 above, and nothing else. Every predicate below ranges over
**D-LADDER**, never over "every tolerance" (§1.-111's P-W3 defect, the third instance).

## Predicate provenance

| threshold | source | measured in THIS configuration (`hosts`/12)? |
|---|---|---|
| correctness wall **1e-10** | §1.-81 derived relative wall | ✅ configuration-free; and both its `hosts` endpoints are now measured (5.153e-10, 4.417e-16) |
| LEG C wall **1e-3** | production's gate G3, ported §1.-81 | ✅ configuration-free |
| usable range **[1e-12, 1e-14]** | §1.-112 PASS 12 | ⚠ measured under **`none`**, NOT under `hosts`. W6 is therefore a **probe of that range's transferability**, not an assumption of it. |
| `maxit` 201 | `pf_solve_twin` default | ✅ unchanged across all legs |

## Predictions — stated before the run, never edited after

* **P-CC1** W6 (1e-14) is **not** in D-WINDOW, and fails the same way W5 does — `tolf = tolrel·max|endo|`
  shrinks monotonically in `tolrel`, so 1e-14 is strictly harder to satisfy than the 1e-13 that
  already stalled.
* **P-CC2** ⭑ **the starred one: D-WINDOW is EMPTY over D-LADDER** — the same tightening that buys
  LEG B its correctness is what costs the shocked solve its convergence, so the two requirements are
  anti-correlated in `tolrel` and no rung satisfies both. ⚠ Stated as a prediction, not a
  conclusion: §1.-111 and §1.-114 refuted three of my mechanistic priors including a starred one, so
  this is exactly the kind of claim this chain has a record of getting wrong.
* **P-CC3** wherever a leg fails, the failing solve is **solve 2 (T = 200 shocked)**, the ramp dies
  at rung **T = 100**, and the worst relative equation is **`AU_PQ_O`**. (If the T = 400 shocked
  solve fails, it fails *identically*, because `pf_solve_ramp` shares its lower rungs.)
* **P-CC4** LEG B's correctness `relres` is **monotone non-increasing** as `tolrel` falls across
  D-LADDER, and crosses 1e-10 **between W1 and W5**.
* **P-CC5** every leg's `PESTAR` fixed point reads **6.945e-11** — it is derived at 2T = 400 where
  §1.-110/§1.-114 measured it, and the derivation's own solves converge at both endpoints, so the
  terminal condition is **not** what varies across this ladder.

## The rule

1. **D-WINDOW non-empty** → the convention has a shippable configuration, and it is a **`TOL_REL`
   re-pin PLUS a convention flip** — two defaults, so it goes back to the principal with the ladder,
   not adopted here. ⚠ It would also mean §1.-112's selection rule (*loosest that clears*) needs
   restating for a second criterion it was never asked to serve.
2. **D-WINDOW empty** → **`hosts` is not shippable under the current ∞-norm stopping rule**, and the
   blocker is **§1.-95's named per-equation-stopping-rule debt**, promoted from "named, not fixed"
   to the thing actually standing between the twin and a level exhibit that is not an artefact.
   That is the finding, and the ruling menu changes shape: it is no longer (a)/(b)/(c) but *pay
   §1.-95's debt, or take course (c)*.
3. **Any leg ERRORS** (as opposed to diverging or not converging) → report it by name, exclude that
   rung from D-LADDER, and say so; do not read an error as evidence either way.

## Hard rules carried in

Production untouched. No default moved — `res_carry` and `tolrel` are passed per call at their
documented purposes. `TOL_REL` stays 1e-13 in the file. No battery item re-run. Nothing committed.
Judged by the report token. A prediction that turns out wrong is recorded in the **successor**,
never edited here.
