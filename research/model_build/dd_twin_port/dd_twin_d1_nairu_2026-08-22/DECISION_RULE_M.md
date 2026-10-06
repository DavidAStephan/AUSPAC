# DECISION RULE M — PASS 3 (second pass): the RAMPED variant rule L's clause 3 called for

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44b54e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-107. Successor to `DECISION_RULE_L.md`, which returned **INCONCLUSIVE** by its own
clause 3. Probe `dd_twin/probes/pf_ramp_convention_probe.m`. **Report-only.**

## What rule L settled, and what it could not

Cold `pf_solve_twin(T = 200, ·, tolmode 'relative', auxinit)`:

| leg | baseline | relres | solves |
|---|---|---|---|
| M0 | `trend=false`, `res_carry='none'` (the pinned leg today) | 5.646e-16 (8 iter) | **yes** |
| M1 | `trend=false`, `res_carry='hosts'/12` (the §1.-106 kill) | Inf (201 iter) | no |
| M2 | `trend=true`, `res_carry='hosts'/12` | Inf | no |
| M3 | `trend=true`, `res_carry='none'` — **today's live baseline** | Inf | no |

**M3 is the informative failure.** Today's shipped live baseline *also* diverges cold — which is
not news, it is §1.-88's measured fact (*"a cold flat guess at T = 200 puts the stacked Newton
OUTSIDE ITS BASIN"* under trend-ON) and exactly why the live probe uses `pf_solve_ramp`. So the
M2/M3 pair could not separate "the convention breaks the seed" from "cold trend-ON breaks the
seed", and clause 3 fired: **a ramped variant is needed before anything is designed.**

**M0 vs M1 is clean and unconfounded**, and it is a real result: **under trend-OFF, where the cold
seed does converge, adding the carried residuals costs it that convergence.** That is the pinned
leg's problem and it is genuine.

## The legs — `pf_solve_ramp`, the live probe's own call

| leg | baseline | call |
|---|---|---|
| **N0** | `trend=true`, `res_carry='none'` | `pf_solve_ramp(2T=400, ·)` — **exactly today's live seed. CONTROL.** |
| **N1** | `trend=true`, `res_carry='hosts'/12` | `pf_solve_ramp(2T=400, ·)` — **the live question** |
| **N2** | `trend=false`, `res_carry='hosts'/12` | `pf_solve_ramp(T=200, ·)` — informative only |

⚠ **N2 is informative and is NOT a proposed fix.** Even if ramping rescues the trend-OFF carried
case, the pinned historical leg may not be ramped: its own doctrine forbids redefining its modes
(*"re-defining their modes would silently re-baseline it"*). It is measured so that the fact is on
record, not so that it can be used.

## Predictions

* **P-N1** N0 solves, `relres < 1e-10` — the control. Otherwise VOID.
* **P-N2** N1 solves — the LIVE PF path takes the convention, as the §1.-106 abort's execution
  position already implied (`:250` and `:258` passed before `:271` failed).
* **P-N3** N2 solves — M1's divergence is a **seed-basin** problem, not a model one.

## The rule

1. **P-N2 holds** → the live PF path takes the convention. `FINDINGS_F`'s attribution is
   **corrected**: what §1.-106 killed was the **pinned historical leg**, whose cold-seed convergence
   the convention costs, and it was left unpinned against a default flip its own comment warned
   about. **The split design is dropped.** PASS 4 = pin `res_carry = 'none'` at the pinned-record
   call site (as `trend` already is), re-flip the default, re-run the full battery, with rule K's
   kill clauses **unchanged** plus: **the pinned attribution rows must be bit-identical to the
   pre-flip record.**
2. **P-N2 fails** → the live PF path cannot take the convention even ramped. `FINDINGS_F`'s
   attribution **stands**, and the split design goes to the principal as a ruling, not a build.
3. **P-N1 fails** → VOID.

⚠ Whatever the outcome, **the trend-OFF cold-seed result stands on its own**: the convention costs
that seed its convergence, so any future work that needs a cold trend-OFF PF solve must pin
`res_carry = 'none'` explicitly. That is a finding of rule L and is not contingent on this pass.

## Hard rules carried in

Production untouched. `res_carry` default stays `'none'`. `pf_phase2_probe` not touched. Judged by
the report token.
