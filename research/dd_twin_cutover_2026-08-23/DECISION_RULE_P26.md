# DECISION RULE P26 — is the passing point's neighbourhood still thin under the per-equation rule?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 + P24/P25 working tree | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23, BEFORE the run -->

**Pre-registered. Not edited after the run.** Driver `NEXT_SESSION_dd_twin_cutover.md` §3(5).
Successor to P25 (§1.-120).

## §0 THE QUESTION, and why it is worth a run

**Caveat 2 of the four that ship with every twin level exhibit** (§1.-114(6), restated at
§1.-118(5)): *"the passing point's neighbourhood is THIN — `pf_legb_probe` legs C and D are small
perturbations of the shipped configuration and NEITHER CONVERGES."*

Leg C derives `PESTAR` at 2T = 520 instead of 400; leg D solves LEG B against its **own** fixed
point at T = 200. Both were measured **under the ∞-norm stopping rule**. §1.-117 replaced that on
the ramped path with the per-equation rule, and `pf_legb_probe` calls `pf_solve_ramp` — so the
measurement is **stale by two adopted changes** and has never been redone.

**If the per-equation rule cures them, a caveat that currently travels with every cutover exhibit
can be RETIRED. If it does not, the caveat is confirmed under the shipped solver** and stops being
an inherited claim. Either answer is worth having; that is why it is one probe and not a project.

## §0.1 ⚠ PROVENANCE CHECK ON THE QUOTED THRESHOLD (rule P16 §0.3, §1.-111 ×8)

The "neither converges" verdict was measured at `TOL_REL` = 1e-13 under the **∞-norm** rule, on a
`hosts` baseline, at §1.-114. The live configuration differs in the **solver** only. So the probe
re-run is like-for-like on convention and tolerance and differs on exactly the thing being tested.
**No threshold is imported.**

## §0.2 ⛔ A DEFECT FOUND WHILE PREPARING THIS RUN, AND FIXED BEFORE IT

`pf_legb_probe`'s `NONE` arm read `struct('trend', true)` — **it inherited `res_carry`, and
§1.-118 made that `'hosts'`.** The probe's `none`-vs-`hosts` comparison had silently become
`hosts`-vs-`hosts`. **Running it unfixed would have produced a vacuous control reporting a
difference of zero as a finding.** Thirteen further probes carried the same omission; all
fourteen are pinned at §1.-121 and **Check U section 4** now enforces it. This is the eighth
instance of "PINNING IS NOT A ONE-TIME ACT" and the largest.

## §1 THE RUN

`pf_legb_probe` re-run **unchanged except for the §0.2 pin**, at the shipped defaults. Nothing
adopted, no default moved, no wall touched, no battery item re-run.

## §2 KILL CLAUSES

* **K1 CONTROL.** Leg A must reproduce §1.-107's `5.153e-10` at its pinned `tolrel` = 1e-12, and
  leg E must reproduce the shipped `none` value **now that `none` actually means `none`**. If leg
  A does not reproduce, the probe is not measuring what it measured and **nothing is concluded**.
* **K2 NO ADOPTION.** Whatever legs C and D return, nothing is changed on the strength of this
  run. It updates a **caveat**, not a configuration.
* **K3 SCOPE.** No battery token may move; the probe is not a battery item.
* **K4 A DIVERGED RAMP IS A MEASUREMENT** — guard on non-finite `relres`, and report `d.ok`,
  `d.iter`, `d.tolf`, `d.absres`, `d.fp` for **every** solve the item needs, not only the one that
  has failed before (§1.-115's lesson: `pf_phase2_probe` needed four solves and printed one).

## §3 PREDICTIONS

* **P-A** Leg A reproduces 5.153e-10 to three digits. *(If not, K1 fires.)*
* **P-B** ⚠ **Leg E will NOT reproduce its pre-§1.-121 recorded value**, because that value was
  measured with `NONE` silently meaning `hosts`. A change here is the **fix working**, not a
  regression — recorded now so it cannot be read the other way after the fact.
* **P-C** ⭑ **WITHHELD on legs C and D.** §1.-116/-117 measured the per-equation rule curing a
  *stopping-rule* stall; legs C and D fail for a **terminal-condition** reason (a `PESTAR` derived
  at the wrong horizon, and a per-run fixed point). Those are different objects and §1.-115's
  whole lesson is that a measurement on one does not license another. **I do not predict the
  direction.** What I do commit to in advance: **if either converges, the caveat is retired only
  for that leg and the other still ships.**
