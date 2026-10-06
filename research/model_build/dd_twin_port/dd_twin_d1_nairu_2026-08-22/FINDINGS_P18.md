# FINDINGS P18 — course (b) closes on the **same** obstruction. `hosts_real` is not a way round the stopping rule.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a98d2179 (dirty — §1.-115) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Rule `DECISION_RULE_P18.md` (pre-registered, **not edited after**). Probe
`dd_twin/probes/pf_hostsreal_window_probe.m`. **Nothing adopted, no default moved, no battery item
re-run.** This is §5's *"(c) first — it is one cheap diagnostic"* from
`NEXT_SESSION_dd_twin_stopping_rule.md`, executed.

## §1 The result

**D-WINDOW is EMPTY for `hosts_real`/12 too — 0 of 6 rungs.**

| `tolrel` | 4 solves | LEG B `relres` | LEG C | D-PESTAR | in D-WINDOW |
|---|---|---|---|---|---|
| 1e-12 | 4 of 4 CONVERGED | 5.849e-10 ❌ | 7.630e-05 | **FAILS (2.204e-10)** | no |
| 5e-13 | 4 of 4 CONVERGED | 5.849e-10 ❌ | 7.630e-05 | **FAILS (2.204e-10)** | no |
| 3e-13 | 4 of 4 CONVERGED | 5.849e-10 ❌ | 7.630e-05 | **FAILS (2.204e-10)** | no |
| 2e-13 | 4 of 4 CONVERGED | 5.849e-10 ❌ | 7.630e-05 | **FAILS (2.204e-10)** | no |
| 1e-13 | **2 of 4** | 5.849e-10 ❌ | **NaN** | **FAILS (2.204e-10)** | no |
| 1e-14 | **ERRORED** at the `PESTAR` derivation | — | — | — | excluded |

**⇒ rule clause 2. Course (b) is closed on the same obstruction as course (a)**, and the
stopping-rule debt is confirmed as the **common** blocker rather than a `hosts`-specific accident.

## §2 ⭑⭑ The finding that matters most: `AU_PQ_O` stalls under BOTH conventions

At `tolrel` = 1e-13 the failing solve is **T=200 shocked, ramp rung T = 100, worst relative equation
`AU_PQ_O` @Q100** — *identical in identity and location to `hosts`*, with `absres` **1.787e-09**
against `dynatol.f` 1.528e-09 (`hosts`: 2.047e-09 against 1.526e-09).

**`hosts_real` DROPS `res_AU_PQ` and `res_AU_W`.** The stalling equation is `AU_PQ_O` regardless.
So the stall is **not driven by the carried residual on the stalling equation** — the "for" half of
rule P18's stated mechanism is **refuted by measurement**, and the obstruction is a property of the
**shocked path meeting an ∞-norm wall**, not of which residuals the baseline carries.

## §3 §1.-109's number is NOT a `TOL_REL` = 1e-12 artefact

`hosts_real`'s `PESTAR` fixed point reads **2.204e-10** at *every* adjudicable rung — bit-identical
across 1e-12, 5e-13, 3e-13, 2e-13 and 1e-13 — while its **seed** goes to 1.726e-15. §1.-109's
measurement stands, and it was right to carry it as a **prior** rather than as a threshold: the
prior held, but only because it was tested rather than quoted.

⚠ This is a second, independent reason `hosts_real` cannot ship: its terminal condition misses the
1e-10 wall **before the four solves are reached**, and no tolerance in the usable window moves it.

## §4 Predictions scored

| | outcome |
|---|---|
| **P-DD1** ⭑ D-WINDOW empty for `hosts_real` | **HOLDS** |
| **P-DD2** at least one rung's D-PESTAR fails | **HOLDS** — *every* adjudicable rung fails, at 2.204e-10 |
| **P-DD3** the failing solve is a **shocked** one | **HOLDS** — solve 2 (and 4 identically) |
| **P-DD4** LEG B shows the same **step** shape | **REFUTED over D-LADDER.** LEG B is flat at 5.849e-10 across **all five** rungs — no step. At 1e-13 the T=200 no-shock solve stops at `iter` 4 with `absres` 2.558e-09 against `tolf` 2.583e-09, i.e. **inside by 1 %**, so the extra Newton step that `hosts` takes at this rung is not taken here. The step exists, it just sits at a slightly tighter `tolrel` than any rung tested. **Recorded, not edited into the rule.** |
| **P-DD5** WALL T7 = −0.00611, tolerance-independent | **UNMEASURED** — this probe runs no backward baseline. Recorded as unmeasured, as pre-registered. |

## §5 What this settles

1. **Course (b) is closed**, and for two independent reasons: the shocked-solve stall it shares with
   `hosts`, and its own `PESTAR` fixed point missing the wall at every rung.
2. **The obstruction is convention-independent.** Two different carry sets, the same stalling
   equation at the same ramp rung. That is what promotes §1.-95's debt from *a* explanation to *the*
   explanation.
3. **The menu is now two items**: pay §1.-95's debt, or take course (c) and disclose. That is what
   rule `DECISION_RULE_P19.md` proceeds to test.

## §6 Stated limits

* Six rungs. Empty **over D-LADDER** is not empty over the continuum; the P-DD4 note above is a
  worked example of a real feature sitting between two tested rungs.
* `res_window` = 12 throughout; window 1 is a different configuration (rule P16 §0.3).
* The 1e-14 rung **ERRORED** at the `PESTAR` derivation (`Unrecognized field name "termPE"` —
  `pf_solve_fp` returned before setting it) and is **excluded** by clause 3, not read as evidence.
* WALL T7 under `hosts_real` (−0.00611, §1.-109) is untouched by any of this; the level result was
  never what failed.
