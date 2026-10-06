# DECISION RULE P14 — PASS 14: does a LONGER HORIZON cure the carried-residual wedge?

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 009b4b95 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-112 unblocked this. Probe `dd_twin/probes/pf_wedge520_probe.m`, a sixth successor.
**Report-only; `res_carry` default stays `'none'`; `TOL_REL` = 1e-13 as re-pinned at §1.-112 and NOT
overridden per-leg; the 1e-10 correctness wall untouched; nothing shipped.**

## The question, and why it could not be asked until now

§1.-110 located the carried-residual convention's PF cost: **one boundary wedge reaching ≈250
quarters back**, decaying at the twin's own **(1−ec)·β = 0.9584**, in the wage–price block. Whether
a longer horizon fixes it turns on whether the wedge is a **fixed boundary property** (its size set
by a per-period inconsistency, so horizon-invariant) or **accumulates with T**. PASS 9 pre-registered
that test and **could not run it**: at 2T = 520 the `hosts` seed missed the wall at 9.514e-10 and the
shipped control itself read 8.622e-07. §1.-112's `TOL_REL` re-pin removed both obstacles.

## ⭑ PASS 9's predictions are RE-STATED VERBATIM, with their original numeric bands

P-U1, P-U2 and P-U3 were written **before any 2T = 520 `hosts` data existed** and were recorded
`UNMEASURED`. They are scored here **exactly as written** — bands unchanged, not re-derived from
anything learned since. That is the point of having pre-registered them.

## The legs

Four, at the **shipped defaults** (`TOL_REL` = 1e-13, no per-leg override — the flip must be shown
working *in situ*, not through an override): (`none`, 400), (`hosts`/12, 400), (`none`, 520),
(`hosts`/12, 520).

## Predictions — stated before the run

* **P-Z0 — REPRODUCTION, in two parts, and part (b) is a real control.**
  **(a)** `none` @520 now reads `relres` **< 1e-10 in situ** under the flipped default (it read
  8.622e-07 at `TOL_REL` = 1e-12). Confirms §1.-112 works without an explicit override.
  **(b)** `hosts` @400 reproduces §1.-110's whole-field **6.945e-11 within a factor of 2**.
  ⚠ **This is not a formality.** If the wedge shrinks under the tighter stopping rule, §1.-110's
  wedge finding was itself partly a stopping-rule artefact and must be restated. Predicted to hold,
  because PASS 8's worst `|R|` there was 2.934e-10 against a wall of ~1.09e-06 — **four orders
  inside**, so the wall was not binding on that leg.
* **P-Z1 (= PASS 9's P-U1, verbatim)** — the boundary wedge is **horizon-invariant**: `q(520)` under
  `hosts` lands in **[3e-11, 1.2e-10]**, the same order as 6.945e-11.
* **P-Z2 (= P-U2, verbatim)** — the fitted backward decay rate at 2T = 520 lies in
  **[0.950, 0.968]**.
* **P-Z3 (= P-U3, verbatim — THE DECISIVE ONE)** — the **fixed Q1…Q400 window** under `hosts` @520
  reads **< 1e-11**, point prediction 6.945e-11 × 0.9584¹²⁰ = **4.2e-13**, i.e. at least an order
  below what the same window reads at 2T = 400.
* **P-Z4 (= P-U4, verbatim)** — LEG C's window Q1…Q100 stays **< 1e-14** in every leg.
* **P-Z5** — the `hosts` @520 **seed** now clears the 1e-10 wall (it read **9.514e-10** at
  `TOL_REL` = 1e-12). This is what makes the leg runnable at all.

## The rule

1. **P-Z1 ∧ P-Z3** → **THE HORIZON IS THE OBJECT.** The wedge is a fixed boundary property with
   finite backward reach, so a longer horizon with the same report window buys accuracy in the
   window at a measured rate. ⚠ **A finding and a recommendation, NOT an adoption** — it is a
   re-pinning pass with rule N's kill clauses, and it does **not** settle which convention ships.
2. **P-Z1 ∧ ¬P-Z3** → the wedge is invariant but the window does not clean up; the reach is longer
   than the measured rate predicts. Report both; no recommendation.
3. **¬P-Z1 with `q(520) ≥ 3 × q(400)`** → **THE FORCING ACCUMULATES.** The horizon remedy is dead
   for a measured reason and the object is the terminal condition's **form**, not its distance.
   ⚠ §1.-110 already recorded one `[inferred]` number pointing this way — the carry's *seed* went
   1.268e-11 @400 → 9.514e-10 @520 under the old tolerance — and this pass is what settles it.
4. **¬P-Z1 with `q(520) ≤ q(400)/3`** → the wedge **dilutes** with horizon.
5. **¬P-Z0(a)** → **VOID** — the flip does not work in situ and that is the finding.
   **¬P-Z0(b)** → **§1.-110's WEDGE FINDING MUST BE RESTATED**: the wedge was partly a
   stopping-rule artefact. That is a bigger finding than this pass's own question and it takes
   precedence; no verdict on clauses 1–4.
6. **¬P-Z1 and neither the 3× growth nor the 3× dilution clause fires** → **report; NO verdict.**
   ⚠ This clause exists because PASS 9's list had no such branch and its `else` described a leg that
   never solved as an out-of-band value (§1.-111).
7. **LEG FAILURE.** A leg that **errors** is named `ERRORED` and never described as a value. A leg
   whose ramp **diverges** is a **measurement**. Neither is an out-of-band value.
8. **PREDICATE PROVENANCE** (§1.-111, standing). `q(T)` is the worst-per-quarter ratio **at the
   terminal quarter**; the fixed Q1…Q400 window is the one that **exists at both horizons**; the
   bands in P-Z1/P-Z2/P-Z3 are **PASS 9's own, quoted verbatim, not re-derived**; the 1e-10 wall is
   **this harness's**, unchanged; `CLEAN` for the crossover is derived from **the control at the
   same horizon**, never borrowed across horizons.

## Hard rules carried in

Production untouched and authoritative. `res_carry` default `'none'` — the `hosts` legs use
`opt.res_carry` at its documented purpose and no default moves. `pf_resid_twin`, `pf_solve_twin` and
`TOL_REL` untouched by this pass. No battery re-run, nothing committed, WALL T7 untouched, the ⛔
`DECISION_RULE_H.md` clause 1 ruling still the principal's. **A prediction here that turns out wrong
is recorded in the SUCCESSOR rule, never edited in this file.**
