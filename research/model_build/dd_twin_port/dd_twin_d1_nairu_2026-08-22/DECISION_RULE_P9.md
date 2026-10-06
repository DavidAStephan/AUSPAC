# DECISION RULE P9 — PASS 9: is the terminal wedge HORIZON-INVARIANT?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-109 clause 5 → PASS 8 → here. Probe `dd_twin/probes/pf_horizon_ext_probe.m`, a second
successor (`pf_fixedpoint_probe.m` and `pf_horizon_probe.m` are both left untouched so PASSES 6–8's
reports survive). **Report-only; `res_carry` default stays `'none'`; no battery re-run; nothing
shipped; WALL T7 not re-scoped.**

## PASS 8's result, and the two things it left

Every pre-registered prediction held, including the point ones: the interior worst came in at
**2.976e-11** against a predicted 2.99e-11, the fitted backward rate **0.9584** against 0.9587, and
the crossovers at **Q148**/**Q189** inside their predicted bands. The profile — 20-quarter grid —
shows **one clean geometric mode** from ≈Q140 to Q400 (`AU_PQ_O` then `AU_W_O`), rising ×2.35 per
20 quarters over 260 quarters, on a floor of 2–4e-16 everywhere before it.

**Two things the pass did not settle, and this rule addresses both.**

**(a) The recorded verdict is clause 4, GLOBAL — and it fired on ONE QUARTER.** The contiguity test
compares `NOVER1` (254) with `RUN1` (253) at `CLEAN1` = the control's whole-field worst
(6.621e-16). Exactly one quarter below Q148 sits above that threshold. ⚠ **The rule is not edited
and the verdict is not restated** (driver §6: a wrong clause is recorded in its SUCCESSOR, never
edited in place). What is recorded instead is the suspicion, as a falsifiable prediction below:
`CLEAN1` is the control's *maximum*, so it is the tightest threshold that can be drawn and one
floor-level quarter breaks it; the same test one order up (`CLEAN10`) is **exactly** contiguous
(212 = 212). If P-U5 holds, clause 4's substantive claim — "the ramp is not the whole field, the
object is not the terminal condition, the horizon remedy is DEAD" — is **not supported by the
evidence the clause was reading**, and clause 3 is what the field says.

**(b) `relres` is a summary of ONE horizon.** PASS 8 measured at 2T = 400 only, and said so in its
limits. Whether a longer horizon helps depends on something it could not see: whether the wedge at
the boundary is a **fixed boundary property** or **accumulates with T**. Those give opposite answers
and nothing measured yet separates them.

## The mechanism this pass tests, and it is the twin's own

`pf_solve_twin`'s comment states the terminal wedge decays backward at **(1−ec)·β**. Measured
backward rate 0.9584 at β = 0.98 implies **ec = 0.0221** — a wage-host error-correction speed, which
is the block the wedge sits in. If that is the mechanism, the wedge's **size at T** is set by the
inconsistency between a permanent forcing and a terminal condition holding led variables flat beyond
T+1 — a **per-period** quantity, so horizon-invariant — while its **reach** is fixed at ~23.5
quarters per e-fold. A longer horizon then buys a cleaner report window at a known, computable rate.
If instead the wedge grows with T, the forcing accumulates and no horizon is long enough.

## The legs

Four fixed points: (`none`, 2T = 400), (`hosts`/12, 400), (`none`, 520), (`hosts`/12, 520).
**2T = 520 and not 600**: 520 is the ruled coarse `T_valid` (§1.-94), and a diagnostic that runs the
projection past its own validated horizon is measuring something nobody has vouched for. Reported
alongside the crossover is the **fixed comparable window Q1…Q400**, which exists at both horizons and
is what makes the two runs a like-for-like comparison rather than two different summaries.

## Predictions — stated before the run, with numbers

**P-U0 — REPRODUCTION.** At 2T = 400 both legs reproduce PASS 8's whole-field worst within a factor
of 2: `none` 6.621e-16, `hosts` 6.945e-11.

**P-U1 — the boundary wedge is HORIZON-INVARIANT.** `q(520)` under `hosts` at 2T = 520 lands in
**[3e-11, 1.2e-10]** — the same order as 6.945e-11. ⚠ The wage level drifts, so the equation's scale
`S` grows with T and the ratio may fall somewhat; the band is asymmetric downward for that reason.

**P-U2 — the rate is horizon-invariant.** Fitted backward rate at 2T = 520 in **[0.950, 0.968]**.

**P-U3 — THE DECISIVE ONE: the fixed Q1…Q400 window cleans up.** At r = 0.9584, extending the
boundary by 120 quarters attenuates the wedge inside Q1…Q400 by 0.9584¹²⁰ = 6.0e-3, so
max q over Q1…Q400 at 2T = 520 = 6.945e-11 × 6.0e-3 = **4.2e-13**. Prediction: **< 1e-11**, i.e. at
least an order below what the same window reads at 2T = 400.

**P-U4 — LEG C's window stays at the floor at BOTH horizons.** max q over Q1…Q100 < **1e-14** in
every leg. (At 2T = 400 PASS 8 read 4.458e-16.)

**P-U5 — PASS 8's contiguity miss is a FLOOR artefact, not a second source.** At 2T = 400 under
`hosts`, every quarter below `XC1` that exceeds `CLEAN1` also sits **below `CLEAN10`**, and there are
**at most 3** of them. A genuine second source would exceed `CLEAN10`.

## The rule

1. **P-U1 ∧ P-U3** → **THE HORIZON IS THE OBJECT.** The wedge is a fixed boundary property with a
   finite backward reach, so a longer horizon with the same report window buys accuracy in the
   window at a measured rate. ⚠ **A finding and a recommendation, NOT an adoption**: it is a
   re-pinning pass with rule N's kill clauses, and any window beyond ≈Q270 needs `T_valid` raised
   past 520 — a separate, named debt. **It does not settle which convention ships** (driver §3).
2. **P-U1 ∧ ¬P-U3** → the wedge is invariant but the window does not clean up, so the reach is
   longer than the measured rate predicts. Report both; no recommendation.
3. **¬P-U1 with `q(520) ≥ 3 × q(400)`** → **THE FORCING ACCUMULATES.** The horizon remedy is dead
   for a measured reason and the object is the terminal condition's **form**, not its distance.
4. **¬P-U1 with `q(520) ≤ q(400)/3`** → the wedge dilutes with horizon, which makes `relres` partly a
   normalisation of a growing scale after all. Report; no recommendation; ⚠ note that PASS 6's
   refutation of the artefact hypothesis was measured **within** one horizon and is not contradicted.
5. **P-U0 fails** → **VOID.**

**P-U5 is adjudicated separately from the clause list** and changes nothing about PASS 8's recorded
verdict. It is recorded as: PASS 8 clause 4 fired, and here is what the evidence it was reading
actually contains.

## Hard rules carried in

Production untouched and authoritative. `res_carry` default `'none'`. `pf_resid_twin` untouched;
the re-derived field is cross-checked against `pf_solve_fp`'s own `d.relres` in every leg. No
battery re-run, no default flipped, nothing committed, WALL T7 untouched. The ⛔ coupled ruling of
`DECISION_RULE_H.md` clause 1 stays with the principal. **A prediction here that turns out wrong is
recorded in the SUCCESSOR rule, never edited in this file.**
