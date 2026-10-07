# DECISION RULE P13 — PASS 13: the `TOL_REL` RE-PINNING PASS. Flip 1e-12 → 1e-13 and run the battery.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-111 → PASS 12 selected **`tolrel` = 1e-13** → here. **This is the first pass in the
chain that CHANGES A DEFAULT.** One line in `auspac/model/pf_solve_auspac.m`: `TOL_REL = 1e-12` →
`1e-13`. The 1e-10 correctness wall is **not** touched. Production untouched. Nothing committed.

## What PASS 12 selected, and by a rule fixed before the run

| `tolrel` | 2T = 400 | 2T = 520 |
|---|---|---|
| 1e-12 (shipped) | 6.621e-16 PASS | **8.622e-07 fail** |
| **1e-13 ⭑** | **4.926e-16 PASS** | **6.612e-16 PASS** |
| 1e-14 | 4.926e-16 PASS | 6.612e-16 PASS |
| 1e-15 | **2.999e-15, `ok` false, iter 201** | 6.604e-16 PASS |
| 1e-16 | diverges | diverges |

**1e-13 is the loosest value that clears both horizons** — the rule's own criterion, and the safe
direction: `dynatol.f` is a *stopping* rule, correctness is `d.relres` against the unchanged 1e-10
wall, so once correctness is met everywhere a looser stopping rule is strictly further from the
non-convergence boundary on legs this chain has not run.

⚠ **P-X2 was REFUTED and it matters for the margin.** 1e-15 does **not** clear — it fails at 400,
`ok` false at `maxit` = 201. So the operative boundary is between 1e-14 and 1e-15, not at 1e-16, and
**1e-13's true margin is 100×, not the 1000× PASS 12's `t_div` arithmetic reported**. `t_div` was
defined over **divergence**, and 1e-15 fails by **non-convergence** without diverging — the fourth
instance of §1.-111's pattern, recorded here and **not** edited into PASS 12. **The selection is
robust to it**: under the corrected boundary 1e-13 still has 100× and 1e-14 would have had only 10×,
so the flaw strengthens 1e-13 over 1e-14 rather than changing the answer.

## The change, and it is one line

```
auspac/model/pf_solve_auspac.m:  TOL_REL = 1e-12;   ->   TOL_REL = 1e-13;
```

`'absolute'` and `'derived'` modes are **untouched** (§1.-95's prohibition on redefining the pinned
staged-attribution rows 1–2). `opt.tolrel` still overrides per-solve and still defaults to `TOL_REL`.

## The battery, in ladder order, with the pre-flip record it is diff-read against

| item | pre-flip token / number |
|---|---|
| `pf_phase0_probe` | `PF PHASE-0 PROBE: PASS` |
| `pf_phase2_probe` | `PF PHASE-2 PROBE: PASS`; **LEG C = 1.177e-04** (wall 1e-3) |
| `pf_monetary_irf` | `PF PARITY … WALLS MISS — MEASURED, ATTRIBUTED`; `fx_ok` true |
| `pf_e2_e3` | `PF E2/E3 (§6.3): ALL WALLS PASS` |
| `pf_gates_twin` | `PF GATES … WALLS MISS — MEASURED, ATTRIBUTED` |
| `pilot_gate` | `PILOT GATE: ALL PASS` |
| `monetary_irf` | `PARITY 1 … WALLS MISS — EXPECTED AT THIS STAGE` |
| `tot_parking` | `PARITY 2 … WALL FAILURE — T7 LEVEL WALL`; **`T_valid` = 520 ≥ `T_ec` = 346** |
| `govt_shock` | `PARITY 3 … WALLS PASS` |
| `cutover_package` | `CUTOVER PACKAGE … ALL WALLS PASS` |
| `rb3a_probe` | `RB3A PROBE: KILL at K2` |

**The eight `pf_monetary_irf` twin-PF peaks** (clause 8's object, 1e-2 relative walls):
consumption **−0.2428 @Q22**, business inv **−0.0703 @Q11**, dwelling inv **−0.1234 @Q9**, prices
**−0.0304 @Q15**, unemployment **+0.1113 @Q25**, term structure **+0.5149 @Q1**, exchange rate
**−0.3084 @Q17**, GDP **−0.1554 @Q20**.

⚠ Every one of these reports is **git-clean before the flip**, so a kill reverts bit-for-bit with
`git checkout --`. That is checked before the flip, not assumed.

## KILL clauses — rule N's, RESTATED for a tolerance change (pre-registered in P12)

**KILL and revert the line AND every report if ANY of:**

1. a parity **sign** wall that reads `true` today reads `false`;
2. **PF phase-2 LEG C leaves 1e-3**;
3. **`T_valid` falls below `T_ec`**;
4. the **pilot gate** stops reading `ALL PASS`;
5. any battery item **fails to solve** where it solves today;
6. **RESTATED** (N's clause 6 cannot import — the staged-attribution rows are *defined by* the
   tolerance mode, so the pin is **expected** to move and the original would auto-kill any change to
   it; §1.-95 met this when the units moved and answered it the same way): **PF phase-2's LEG C must
   stay within 5 % of 1.177e-04**, i.e. **[1.118e-04, 1.236e-04]**, with the abs-resid / wall / iter
   columns disclosed as **not comparable** with the pre-flip vintage cited;
7. any token reading `ALL PASS` / `ALL WALLS PASS` today stops doing so;
8. **NEW** — any of the eight `pf_monetary_irf` twin-PF peaks moves by more than
   `pf_monetary_irf`'s own **1e-2 relative** wall. ⚠ Not an automatic kill *if* the mover is
   disclosed with its number and the direction is toward the certified R1 value; it **is** a kill if
   undisclosed or if it worsens a miss. Either way it is a **re-pinning obligation**, never a free
   change.

A kill is a legitimate exit and leaves PASS 12's selection intact as a finding.

## Predictions — stated before the run

* **P-Y1** every token above is **unchanged**. A stopping rule tightened one order should change
  *where Newton lands*, not *what the model says*.
* **P-Y2** **LEG C moves by less than 5 %** from 1.177e-04 — clause 6's own band, and the prediction
  is that it lands inside it rather than merely being tested against it.
* **P-Y3** the eight twin-PF peaks move by **less than 1e-2 relative**. §1.-95 measured the
  comparable case: the last stopping-rule restatement moved LEG C by +2.3 % and left the IRFs
  intact, and this change is **one order**, not the units change §1.-94 made.
* **P-Y4** at least one PF report shows a **numerically tighter** achieved residual than pre-flip —
  otherwise the flip did nothing and the 520 result was horizon-specific.

## ⚠ What this pass may NOT do

**No clause widens the 1e-10 correctness wall.** No clause touches `'absolute'` or `'derived'`. No
clause re-scopes WALL T7 — `tot_parking` is **expected** to keep reading `WALL FAILURE — T7 LEVEL
WALL`, which is the §1.-103 by-design failure, and a flip that made T7 pass would be a **red flag**,
not a success. Nothing here bears on the ⛔ `DECISION_RULE_H.md` clause 1 ruling, which stays with
the principal: this pass runs the **shipped** `res_carry='none'` throughout.

## Hard rules carried in

Production untouched and authoritative. One change at a time — `TOL_REL` and nothing else. Nothing
committed; the tree is left dirty and reported. **A prediction here that turns out wrong is recorded
in the SUCCESSOR rule, never edited in this file.**
