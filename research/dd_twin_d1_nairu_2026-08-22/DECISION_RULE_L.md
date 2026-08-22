# DECISION RULE L — PASS 3: the §1.-106 kill's ATTRIBUTION is in doubt. Diagnose before designing.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44b54e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-107. Successor to `DECISION_RULE_K.md`. Probe `dd_twin/probes/pf_seed_convention_probe.m`.
**Report-only.** Under the *"keep implementing"* delegation.

## ⚠ Why this is a diagnostic and not the split design the driver scoped

`FINDINGS_F` attributed the §1.-106 kill to *"a PF seed needs a SOLVABLE trajectory, not a
data-faithful one"* and scoped PASS 3 as **splitting the baseline** — carry in the backward model,
seed the PF exhibits from `'none'`. **Reading the code says that attribution is probably wrong**,
and building the split on a wrong diagnosis would be the expensive mistake:

* The abort was at `pf_phase2_probe.m:271`, on `dPH`. **The asserts at `:250` (`dP`, the LIVE
  trend-ON seed) and `:258` (`dPS`, the LIVE fixed point) execute first and therefore PASSED.**
  MATLAB is sequential, so the live PF seed *took the carried residuals*.
* What failed is `aH` — built at `:128` from `twin_baseline(2*T, struct('trend', false))`, whose own
  comment reads: *"kept SOLELY for the pinned staged attribution (§1.-88): the attribution
  reproduces the §1.-80/-84 record, which is a TREND-OFF fact — **the §1.-87 default flip must not
  silently re-baseline a pinned record**."*
* That leg was pinned against **`trend`**'s default flip and **was not re-pinned against
  `res_carry`'s**. So §1.-106 did to it precisely what §1.-88 wrote that comment to prevent.
* And the mechanism fits: the live seed uses **`pf_solve_ramp`** because *"a cold flat guess at
  T = 200 DIVERGES under trend-ON"* (§1.-88), while the historical leg uses a **cold**
  `pf_solve_twin` because *"cold seed converges there; the historical behaviour IS the record being
  reproduced"* (§1.-85). Carried residuals plausibly cost the cold seed the same convergence
  trend-ON already cost it.

**None of that is measured yet, and inference from execution order is not a measurement.** So this
pass measures it and designs nothing.

## The legs — `pf_solve_twin(T = 200, ·, struct('tolmode','relative','auxinit',true))`, exactly the failing call

| leg | baseline |
|---|---|
| **M0** | `trend = false`, `res_carry = 'none'` — the pinned historical leg as it stands today (CONTROL) |
| **M1** | `trend = false`, `res_carry = 'hosts'`, `res_window = 12` — the §1.-106 kill, reproduced |
| **M2** | `trend = true`, `res_carry = 'hosts'`, `res_window = 12` — the LIVE leg's baseline, **cold seed** |
| **M3** | `trend = true`, `res_carry = 'none'` — the live baseline today, **cold seed** (the second control) |

M2 and M3 are run **cold** on purpose: the live probe ramps, so a cold M2 is a *harder* test than
the live leg actually faces. If cold M2 solves, the live leg's tolerance of the convention is not in
question at all. If cold M2 diverges but cold M3 also diverges, the divergence is the **cold seed**,
not the convention — which is exactly the confound the pair exists to break.

## Predictions — stated before the run

* **P-M1** M0 solves, `relres < 1e-10` (the wall the failing assert used). Otherwise VOID.
* **P-M2** M1 diverges — the §1.-106 kill reproduces from a standalone call site.
* **P-M3** M2 solves.
* **P-M4** M3 solves — so M1's divergence is not "cold seeds do not like this model".

## The rule

1. **P-M2 ∧ P-M3 ∧ P-M4** → the `FINDINGS_F` attribution is **WRONG and is corrected**: what the
   §1.-106 kill caught was a **PINNED RECORD leg silently re-baselined by a default flip**, not a PF
   seed rejecting the convention. **The split design is dropped.** PASS 4 becomes: re-pin
   `res_carry = 'none'` at every pinned-record call site (as `trend` already is), re-flip the
   default, re-run the full battery — with rule K's kill clauses carried over **unchanged**, plus a
   new one: **the pinned attribution rows must come out bit-identical to the pre-flip record**,
   because reproducing that record is the whole reason the leg exists.
2. **P-M3 fails (M2 diverges) while P-M4 holds** → the live PF seed genuinely cannot take the
   convention. `FINDINGS_F`'s attribution stands, the split design is back on the table, and it goes
   to the principal as a ruling rather than being built.
3. **P-M3 ∧ P-M4 both fail** → the cold seed is the confound, the probe cannot separate the
   hypotheses, and a ramped variant is needed before anything is designed.
4. **P-M1 fails** → VOID.

## What this pass will NOT do

Not re-flip the default. Not touch `pf_phase2_probe`. Not use `pf_solve_ramp` on the historical
leg — that leg's own doctrine forbids redefining its modes (*"re-defining their modes would silently
re-baseline it"*), so "ramp it until it converges" is **not** an available fix and is named here so
it is not quietly reached for later.

## Hard rules carried in

Production untouched. Nothing committed until the pass is written up. `res_carry` default stays
`'none'`. Judged by the report token.
