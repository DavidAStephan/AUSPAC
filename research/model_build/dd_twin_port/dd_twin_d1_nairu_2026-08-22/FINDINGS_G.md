# FINDINGS G — §1.-107: the §1.-106 kill was MIS-ATTRIBUTED. The pin works, the flip delivers, and it dies on LEG B — whose cause is the TERMINAL-CONDITION FIXED POINT

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: e44b54e3 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register **§1.-107**. Rules `DECISION_RULE_{L,M,N,O}.md`, each pre-registered, none edited after its
run. Probes `pf_seed_convention_probe`, `pf_ramp_convention_probe`, `pf_legb_tol_probe`.
Production untouched. **Shipped default is `res_carry = 'none'`.**

## 1. `FINDINGS_F`'s attribution was WRONG, and this is the correction

`FINDINGS_F` said the §1.-106 kill showed *"a PF seed needs a SOLVABLE trajectory, not a
data-faithful one"* and scoped PASS 3 as **splitting the baseline**. Measured (rule M, on the
machinery that ships — `pf_solve_ramp` at 2T = 400):

| leg | baseline | relres | solves |
|---|---|---|---|
| N0 | `trend=true`, `res_carry='none'` — today's live seed | 5.737e-16 | yes |
| **N1** | `trend=true`, `res_carry='hosts'/12` | **1.268e-11** | **yes** |
| N2 | `trend=false`, `res_carry='hosts'/12` | 2.837e-11 | yes |

**The live PF path takes the convention.** The split design is **dropped**.

What §1.-106 actually killed was `pf_phase2_probe.m:128`'s **pinned trend-OFF historical leg**,
pinned with `struct('trend', false)` against `trend`'s §1.-87 default flip under a comment reading
*"the §1.-87 default flip must not silently re-baseline a pinned record"* — and **never re-pinned
when `res_carry` gained a default.** ⚠⚠⚠ **PINNING IS NOT A ONE-TIME ACT.** A leg pinned against one
option's default flip must be re-pinned against every option that gains a default afterwards. That
is the reusable finding of this session.

Rule L's clean unconfounded pair stands on its own: cold, trend-OFF, where the seed *does* converge
(**5.646e-16 in 8 iterations**), the carried residuals cost it that convergence (**Inf**). Rule L
also caught its own confound — cold trend-ON diverges under *today's shipped baseline* too (§1.-88's
measured fact), which is why clause 3 fired and sent the question to the ramped variant instead of
letting an inference from execution order stand as a measurement.

## 2. PASS 4 — the pin works, and the flip delivers

Two lines: pin `res_carry = 'none'` at `pf_phase2_probe.m:128`; flip the default to
`'hosts'`/`res_window = 12`. Every other battery call site is a live leg (verified by grep).

* ✅ **The pin worked**: the historical leg solved, and its **staged-attribution rows came out
  bit-identical** to the pre-flip record — which is the whole reason that leg exists.
* ✅ `WALL T7 −0.00507 : true`; `Q21-40` mean **+0.00043**; `PARITY 2: ALL WALLS PASS`.
* ✅ `CUTOVER: ALL WALLS PASS` · `PILOT GATE: ALL PASS` · `PF PHASE-0: PASS` · `PF E2/E3: ALL WALLS PASS`.
* ✅ No parity-1 sign wall moved; `T_valid` 520 ≥ `T_ec` 346.
* ✅ **PF LEG C improved**: 1.177e-04 → **7.539e-05**.
* ⛔ **`PF PHASE-2 PROBE: FAIL` on LEG B** — PF solution accuracy, `relres 5.153e-10` against the
  `1e-10` correctness wall (the **absolute** residual passes comfortably: 3.607e-09 vs a derived
  2.582e-08). Kill clause 7 fires; the default is reverted.

## 3. ⚠ PASS 5's verdict is NOT ACCEPTED, and its own control is why

Rule O set out to ask whether LEG B's failure was a **stopping rule** (`dynatol.f`) or the
**solution**. `pf_solve_twin` gained `opt.tolrel` (default-inert) and LEG B's call was swept over
`tolrel` ∈ {1e-12 … 1e-15}. The probe's verdict line reads *"STOPPING RULE — PASS 6 licensed"*.

**It is not accepted, because P-P2 — the prediction that the device reproduces the failure —
FAILED.** At the shipped `tolrel = 1e-12` the probe reads `relres 2.865e-12`, **passing** the wall,
where PASS 4's LEG B read `5.153e-10` and **failed**. A device that does not reproduce the failure
cannot diagnose it, and clause 1 fired on P-P4 alone because rule O's clause list assumed P-P2 would
hold. **Recorded, not accepted** — this is the same class as rule E's and rule F's clause defects,
and it is the third time this session that a pre-registered clause list was incomplete.

**The reason is now known**: LEG B's real call is
`pf_solve_ramp(T, a, struct('tolmode','relative','auxinit',true,'termPE',PESTAR))` — it carries
**`termPE = PESTAR`**, which the probe omitted.

## 4. The real object — the TERMINAL-CONDITION FIXED POINT

| | shipped | under the convention |
|---|---|---|
| terminal-condition fixed point, `relres` | **6.621e-16** | **6.945e-11** |
| LEG B `relres` (consumes `PESTAR`) | 5.252e-16 | **5.153e-10** |

The fixed point degrades by **10⁵** and lands *just inside* its own 1e-10 wall; LEG B inherits that
`PESTAR` and lands **outside**. So LEG B is a **symptom**, and the object is the terminal-condition
fixed point's accuracy under carried residuals — a leg that passed and therefore raised no flag.
⚠ **A wall that passes at 6.9e-11 against a 1e-10 wall is not evidence of health**; it is a
7 %-of-budget margin on a quantity that was 10⁵ better the day before.

## 5. Where it stands

**Shipped default `res_carry = 'none'`.** Every battery token restored: `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL` ·
`CUTOVER PACKAGE: ALL WALLS PASS` · the PF battery re-run.

**Kept in the tree** (all default-inert or no-ops today):

* `twin_baseline.m` — `res_carry` / `res_decay` / `res_window`, defaults = shipped behaviour, with
  **both** kills recorded at the default's own site.
* `pf_phase2_probe.m:128` — **the pin is KEPT**. ⚠ Rule N clause 7 said *"revert both lines"*, and I
  am **deviating on this one line and saying so**: with `res_carry` defaulting to `'none'` the pin
  is a **no-op today**, it is required by that leg's own doctrine, and reverting it would restore a
  latent defect that has already cost one battery run. The thing that failed was the flip, and the
  flip is reverted.
* `pf_solve_twin.m` — `opt.tolrel`, default-inert.
* `tot_parking.m` — T7-D, carrying both numbers and both kills.

## 6. ⛔ PASS 6 — the open item, and it is NOT "tighten the tolerance"

**Measure the terminal-condition fixed point directly under both conventions**, with `termPE` in the
call so the device reproduces the failure that P-P2 showed rule O's did not. Then, and only then,
ask whether its degradation is a stopping rule, the fixed-point iteration's own tolerance
(`FP_TOL`/`FP_MAX`), or conditioning. ⚠ If a tolerance is ever tightened it must apply to **every**
leg, control and shipped alike, and the shipped numbers must be re-published — a tolerance changed
for one configuration only is precisely the tuning these passes exist to avoid.

## 7. The method note

Three kills, three corrected attributions, three incomplete clause lists — and every one of them was
caught by a control or a prediction that was written down before the run. The pattern worth keeping:
**P-P2 is the most valuable line in this whole session**, because it is the prediction whose failure
stopped me accepting a verdict I wanted.
