# FINDINGS P12 + P13 — the `TOL_REL` re-pin: selected 1e-13, battery clean, one disclosed cost

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Rules `DECISION_RULE_P12.md` (bracket + selection) and `DECISION_RULE_P13.md` (flip + battery),
both pre-registered before their runs and **neither edited after**. **PASS 13 is the first pass in
this chain that CHANGES A DEFAULT**: `auspac/model/pf_solve_auspac.m`, `TOL_REL = 1e-12 → 1e-13`.
The 1e-10 correctness wall is untouched, `'absolute'` and `'derived'` are untouched, production is
untouched, nothing is committed.

---

## PASS 12 — the bracket, and the selection rule was fixed before any number was seen

| `tolrel` | 2T = 400 | 2T = 520 | source |
|---|---|---|---|
| 1e-12 (shipped) | 6.621e-16 PASS | **8.622e-07 fail** | PASS 11 |
| **1e-13 ⭑** | **4.926e-16 PASS** | **6.612e-16 PASS** (iter 4) | PASS 12 |
| 1e-14 | 4.926e-16 PASS | 6.612e-16 PASS | PASS 11 / reproduced here |
| 1e-15 | **2.999e-15, `ok` false, iter 201** | 6.604e-16 PASS | PASS 12 |
| 1e-16 | diverges | diverges | PASS 11 |

The rule, written before the run: *adopt the **loosest** tested value that clears the 1e-10 wall at
**both** horizons, provided it sits **two orders** above the divergence boundary; otherwise adopt
nothing.* **Selected: 1e-13.** Loosest-not-tightest because `dynatol.f` is a *stopping* rule and
correctness is `d.relres` — once correctness is met everywhere, a looser stopping rule is strictly
further from the non-convergence boundary on legs nothing has run.

* **P-X0** reproduction exact (520 @1e-14 = 6.612e-16).
* **P-X1** 1e-13 clears both — held.
* **P-X2 REFUTED**: 1e-15 does **not** clear; it fails at 400, `ok` false at `maxit` = 201. My
  inference from "Newton reaches 1.07e-16 of `max|endo|`" confused the *achieved* residual with the
  *achievable-under-a-wall* one.
* **P-X3** the selected value is 1e-13 — held.

### ⚠ A fourth instance of the §1.-111 pattern, recorded not edited

`t_div` was defined over **divergence**. 1e-15 fails by **non-convergence without diverging**, so it
does not raise `t_div`, and PASS 12 reported 1e-13's margin as **1000×** when the operative boundary
(largest tested value that does not CLEAR) is 1e-15 and the true margin is **100×**. **The selection
is robust to it**: under the corrected boundary 1e-13 still has 100× and 1e-14 would have had only
10× — so the flaw *strengthens* 1e-13 over 1e-14 rather than changing the answer. PASS 12's rule and
report are not edited.

---

## PASS 13 — the flip, and the battery is clean on every pre-registered clause

**All eleven battery tokens unchanged**: `PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` ·
`PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED` · `PF E2/E3: ALL WALLS PASS` ·
`PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` · `PILOT GATE: ALL PASS` ·
`PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` · `PARITY 2 … WALL FAILURE — T7 LEVEL WALL` ·
`PARITY 3 … WALLS PASS` · `CUTOVER PACKAGE: ALL WALLS PASS` · `RB3A PROBE: KILL at K2`.

**Clause-by-clause:**

| clause | result |
|---|---|
| 1 parity **sign** wall flips | none — `fx_ok` and all eight sign legs unchanged |
| 2 LEG C leaves 1e-3 | **LEG C = 1.177e-04, bit-identical** |
| 3 `T_valid` < `T_ec` | `tot_parking` **0 non-stamp lines changed**; 520 ≥ 346 |
| 4 pilot gate ≠ `ALL PASS` | `ALL PASS`; **0 non-stamp lines changed** |
| 5 a battery item fails to solve | **no battery item** — see the disclosed cost below |
| 6 (restated) LEG C within 5 % of 1.177e-04 | **0.0 % movement**; and the staged-attribution table's **dimensionless LEG C column is identical in all five rows** (9.739 / 9.739 / 9.739 / 9.711 / 9.840 e-03), with rows 1 and 2 still bit-identical — §1.-95's own falsifiable check |
| 7 an `ALL PASS` token stops | none |
| 8 an IRF peak moves > 1e-2 relative | **all eight twin-PF peaks bit-identical** |

**P-Y1 / P-Y2 / P-Y3 all held.** The backward half is bit-identical: `monetary_irf`, `tot_parking`,
`govt_shock`, `cutover_package`, `pilot_gate` show **0 non-stamp lines changed** — confirming the
flip touches only PF solves.

### ⭑ What it bought — and this is §1.-95's named debt being paid

| leg | pre-flip | post-flip |
|---|---|---|
| `pf_e2_e3` SR / E2 relative residuals | **8.78e-11 / 9.08e-11** (wall 1e-10, ~12 % margin) | **4.40e-16 / 5.18e-16** |
| `pf_monetary_irf` shocked solve | 8.780e-11 | **4.398e-16** |
| `pf_phase0` chain-B / A-vs-B deviation | 2.44e-13 / 6.205e-13 | **4.29e-16 / 9.801e-15** |
| phase-2 staged row 1 (relres) | 8.148e-11 | **4.434e-16** |
| phase-2 staged row 5 `+ terminal PE` | 4.083e-12 | **4.432e-16** |
| phase-2 terminal-condition fixed point | 6.621e-16 | 4.926e-16 |

§1.-95 recorded §6.3's SR/E2 solves "**passing with ~12 % margin**" and named that as the debt. They
now sit **five orders inside** the wall. **P-Y4 held.**

### ⚠ THE ONE COST, disclosed with its number

**The `T = 60` rung of `pf_phase2_probe`'s horizon ladder no longer converges** (`no shock false,
shocked false`) and is dropped from the table; the `T = 40` row's step column moves 4.8226e-02 →
5.3317e-02 as a consequence (the step is now 40→80). Nothing else in the ladder moves and its
**disclosure number is unchanged** (geometric extrapolation 1.4009e-05 pp, 5.768e-05 relative to the
peak).

**Adjudication, stated plainly rather than conveniently.** Clause 5 says *"any battery **item** fails
to solve where it solves today"*. The battery item is `pf_phase2_probe`, it solves, and it reads
`PASS`; the ladder has been **report-only since §1.-87**, retired as a wall by the principal, with
LEG C's G3 form the sole wall. **So clause 5 is not triggered as written.** ⚠ A stricter reading —
"a solve that converged now does not" — *would* trigger it, and that reading is defensible. Given
§1.-111's pattern of predicates firing on their construction, the honest record is: **the clause as
written does not fire, the substance is a real loss of robustness at short horizons, and it is
disclosed here rather than absorbed.**

**And it is evidence FOR the selection rule, not against it.** 1e-13 — the *loosest* clearing value —
already costs one short-horizon rung. 1e-14 would presumably cost more, and 1e-15 fails outright at
400. That is exactly why the rule said loosest-that-clears.

⚠ **Open, and the successor's first check**: the achievable relative floor is **worse at T = 60 than
at T = 400** (between 1e-13 and 1e-12 there, ~1e-16 here). Nothing here explains why a *shorter*
horizon should be harder, and the guess quality differs between a ladder rung and a ramped solve, so
it is `[unexplained]`, not `[inferred]`.

## What is settled

1. **`TOL_REL = 1e-13` is live in the working tree**, uncommitted. It cures the 2T = 520 fixed point
   (8.622e-07 → 6.612e-16 measured at PASS 12), pays §1.-95's §6.3 margin debt, and leaves every
   battery token, LEG C, `T_valid` and all eight IRF peaks unchanged.
2. **The usable window is [1e-12, 1e-14]**, bounded below by a 400-horizon non-convergence at 1e-15
   and a two-horizon divergence at 1e-16.
3. **The horizon question is now unblocked** — with 520 solving clean under the shipped convention,
   PASS 9's `hosts`-at-520 leg is runnable for the first time.

⛔ **Still the principal's, untouched by eight passes**: which convention ships and whether WALL T7
is re-scoped (`DECISION_RULE_H.md` clause 1). Both passes ran the shipped `res_carry='none'`.
