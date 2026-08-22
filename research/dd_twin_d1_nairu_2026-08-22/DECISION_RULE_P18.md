# DECISION RULE P18 — the cheap measurement first: does `hosts_real`/12 clear the STOPPING-RULE obstruction?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-115 → the principal's *"keep working and implementing"* → §5 of
`NEXT_SESSION_dd_twin_stopping_rule.md` recommended **(c) first, then (a)**. This is (c).
Probe `dd_twin/probes/pf_hostsreal_window_probe.m` (a TENTH successor). **DIAGNOSE ONLY** — no
default moves, no battery item is re-run, the 1e-10 wall is untouched, nothing is adopted.

## Why this is worth one probe and not a recommendation

§1.-109 measured `hosts_real` and **named it a workaround for D3, not a payment of one**, so nothing
here proposes shipping it. What §1.-115 changed is that the obstruction is no longer the one
§1.-109 was measuring against: the blocker is now a **stopping-rule non-convergence on the SHOCKED
solves**, and `hosts_real` differs from `hosts` in exactly the place that matters — it **drops
`res_AU_W` and `res_AU_PQ`**, and `hosts`'s stalling equation is **`AU_PQ_O` @Q100**.

⚠⚠ **The mechanism cuts both ways and that is stated before the run.**
* *For*: dropping the nominal pair removes the carried residuals feeding the very block that stalls.
* *Against*: §1.-109 measured `hosts_real`'s own PESTAR fixed point at **2.204e-10** — outside the
  1e-10 wall, and **worse** than `hosts`'s 6.945e-11 — with its worst equation `eq#113{AU_W}` @Q399.
  If that survives at 1e-13, `hosts_real` fails **before** the four solves are even reached.

**⚠ And §1.-109's 2.204e-10 was measured at `TOL_REL` = 1e-12** — the configuration §1.-112 moved.
Whether 1e-13 cures it is **UNMEASURED**, exactly as `hosts`'s LEG B was until §1.-114. Quoting it
as still-true would be the §1.-111 error; it is carried here as a **prior**, not a threshold.

## The legs — `res_carry='hosts_real'`, `res_window=12`, the same D-LADDER as rule P17

Rungs **1e-12 / 5e-13 / 3e-13 / 2e-13 / 1e-13 / 1e-14**. Each rung runs the **four** solves
`pf_phase2_probe` needs, after deriving `PESTAR` once at 2T = 400 under `hosts_real`. Per solve:
the **D-LEGFAIL** name (rule P16 §2 — referred to, not restated), `d.ok`, `d.iter`, `d.tolf`,
`d.absres`, `d.relres`, worst equation/period, and the ramp rung if the ramp died. Then LEG C.

**D-WINDOW** and **D-LADDER** are rule P17's, unchanged and referred to, not restated.
⚠ **One addition, and it is the thing §1.-109 says will bite**: **D-PESTAR** — a rung's `PESTAR`
fixed point is *usable* iff `d.ok` is true **and** its `relres` < 1e-10. A rung whose D-PESTAR fails
is **reported and excluded from D-WINDOW**, because the four solves downstream consume a terminal
condition that has not met the wall; it is **not** read as the convention failing the shocked-solve
test, which is a different claim.

## Predicate provenance

| threshold | source | measured in THIS configuration (`hosts_real`/12)? |
|---|---|---|
| correctness wall **1e-10** | §1.-81 derived relative wall | ✅ configuration-free |
| LEG C wall **1e-3** | production's gate G3, ported §1.-81 | ✅ configuration-free |
| `PESTAR` fp **2.204e-10** | §1.-109 `pf_fixedpoint_probe` | ⚠ measured at `TOL_REL` = **1e-12**, i.e. the configuration §1.-112 replaced. **Carried as a prior, not a threshold.** |
| the stall's identity (`AU_PQ_O` @Q100, rung T = 100) | §1.-115 `pf_convention_solve_probe` | ⚠ measured under **`hosts`**, not `hosts_real`. Whether the same equation stalls here is the question, not an assumption. |
| WALL T7 **−0.00611** | §1.-109 | ⚠ a **level**, unaffected by tolerance; quoted only as context |

## Predictions — stated before the run, never edited after

* **P-DD1** ⭑ **D-WINDOW is EMPTY over D-LADDER for `hosts_real` too** — the same starred shape as
  P-CC2. Stated because the obstruction §1.-115 found is a property of the ∞-norm stopping rule
  meeting a shocked path, not of which residuals are carried.
* **P-DD2** at least one rung has **D-PESTAR failing** — §1.-109's 2.204e-10 does not fully clear
  across the ladder. ⚠ If **every** rung's D-PESTAR passes, §1.-109's number was a `TOL_REL` = 1e-12
  artefact and that is a finding about §1.-109, recorded as such.
* **P-DD3** wherever a rung's four solves are attempted and one fails, the failing solve is a
  **shocked** one (solve 2 or 4), as under `hosts`. ⚠ **The stalling EQUATION is not predicted** —
  `hosts_real` drops the nominal pair and `AU_PQ_O` may no longer be the worst; predicting it would
  import `hosts`'s measurement into a configuration where it was not made.
* **P-DD4** LEG B's correctness `relres` shows the same **step** shape rule P17 measured — flat
  across the loose rungs, then a discrete drop when `dynatol.f` falls below what one Newton
  iteration achieves.
* **P-DD5** WALL T7 under `hosts_real` is unchanged at **−0.00611** and is **not** a function of
  `tolrel` — it is a backward-simulation statistic and the PF stopping rule cannot reach it.
  ⚠ **UNMEASURED by this probe** (it runs no backward baseline); recorded as unmeasured, not scored.

## The rule

1. **D-WINDOW non-empty for `hosts_real`** → course (b) has a measured configuration where the ruled
   *level* result survives the PF walls. ⛔ It still does **not** become a recommendation — §1.-109's
   D3 objection is untouched by this and is an economics objection, not a numerical one. It goes to
   the principal as a **measured option beside** paying §1.-95's debt.
2. **D-WINDOW empty** → **course (b) is closed on the same obstruction as course (a)**, the
   stopping-rule debt is confirmed as the common blocker rather than a `hosts`-specific accident,
   and the menu narrows to **pay §1.-95's debt, or take course (c) and disclose**.
3. **Every rung's D-PESTAR fails** → the finding is about the terminal condition under `hosts_real`,
   not about the shocked solves, and the shocked-solve question is recorded **UNMEASURED** for this
   convention rather than answered by inference.

## Hard rules carried in

Production untouched. No default moved. `TOL_REL` stays 1e-13 in the file. Nothing committed.
Judged by the report token. A prediction that turns out wrong is recorded in the **successor**,
never edited here.
