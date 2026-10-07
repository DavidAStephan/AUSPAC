# DECISION RULE P23 — the ruled convention flip, RE-ATTEMPTED on the battery-proven solver.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: bb119452 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

Register §1.-117 → here. **This executes the principal's STANDING ruling** of
`DECISION_RULE_H.md` clause 1 (2026-08-23): course **(a)**, `res_carry='hosts'`/`res_window=12`
ships, **WALL T7 not re-scoped**. §1.-115 ran it and K5 fired; the obstruction was the ∞-norm
stopping rule, which §1.-117 replaced on the ramped path and proved battery-clean. **No new decision
is taken here — the ruling is unchanged and the blocker is gone.**

**One change**: `auspac/parity/auspac_baseline.m`, `res_carry` `'none'`→`'hosts'`, `res_window` 1→12.
`pf_solve_ramp.m` / `pf_solve_pereq.m` / `pf_solve_twin.m` / `TOL_REL` / the 1e-10 wall: untouched.

## §1 What has changed since the kill, and what has not

| | §1.-115 (killed) | now |
|---|---|---|
| stopping rule on the ramp | ∞-norm `dynatol.f` | **per-equation, run to fixed point** (§1.-117) |
| `hosts` T=200 shocked | **NON-CONVERGED** | **CONVERGED** 5.528e-16 (§1.-116) |
| `hosts` T=400 pair | **NON-CONVERGED** | **CONVERGED** 5.641e-13 / 5.720e-13 (§1.-116) |
| `hosts` LEG C | **NaN** | **7.539e-05** (§1.-116) |
| the ruling | course (a) | **unchanged** |

⚠ **§1.-116's four-solve measurement used the PROTOTYPE**, not the adopted code path. They are the
same algorithm with the same `mid`-rung treatment, but *"the same algorithm"* is not *"the same call
path"*, and §1.-115's whole lesson was that a measurement on one object does not license another.
**That is P-JJ1 and it is the first thing this pass checks.**

## §2 DEFINITIONS

**D-LEGFAIL** (rule P16 §2), **P-TOKENS** (rule P16 §2), **D-LEGC-DIM** (rule P21 §4) carry over —
**referred to, not restated.** The pre-change record is the **committed battery at `bb119452`**,
which is the post-§1.-117 record: eleven tokens, LEG C 1.177e-04, T7 +0.06330, T7-D −0.00507,
`T_valid` 520, and the eight twin-PF peaks (consumption −0.2428 @Q22, business inv −0.0703 @Q11,
dwelling −0.1234 @Q9, prices −0.0304 @Q15, unemployment +0.1113 @Q25, term structure +0.5149 @Q1,
exchange rate −0.3084 @Q17, GDP −0.1554 @Q20).

## §3 Predicate provenance

| threshold | source | measured in THIS configuration (`hosts`/12 **on the adopted solver**)? |
|---|---|---|
| LEG C wall 1e-3 | production's G3, §1.-81 | ✅ configuration-free |
| LEG C **7.539e-05** | §1.-116 PASS 20 | ⚠ measured with the **prototype**, not the adopted call path — see §1. Carried as a **prior**, not a threshold. |
| T7 **−0.00507**, wall 0.01 | `res_window_probe`, and T7-D in every `tot_parking` run | ✅ a backward statistic; the PF solver cannot reach it |
| business inv IRF move **14.9 %** | §1.-115's own post-flip battery | ✅ measured at `res_window` = **12**, the shipped value — **not** the 23.3 % that circulated, which was window 1 |
| `T_ec` = 346 | mining EC 0.034715 | ✅ unaffected |
| the eight twin-PF peaks, 1e-2 | `pf_monetary_irf` | ✅ pre-change values are the committed `bb119452` record |

## §4 KILL clauses — rule P16 §6's, carried over, PLUS §1.-117's accuracy clause

1. a parity **sign** wall that reads `true` today reads `false`;
2. **PF phase-2 LEG C leaves 1e-3**;
3. **`T_valid` < `T_ec` = 346**;
4. the pilot gate stops reading `PILOT GATE: ALL PASS`;
5. any battery item **fails to solve** (D-LEGFAIL, each named);
6. **D-LEGC-DIM** not identical in all five rows — the staged leg is pinned to `res_carry='none'`
   at `pf_phase2_probe.m:135`, so under a *convention* change it is expected **bit-identical**
   (rule P16 §0.2, measured true at §1.-115);
7. any token reading `ALL PASS` / `ALL WALLS PASS` today stops doing so. ⚠ **Scope**: this ranges
   over `pf_e2_e3`, `pilot_gate`, `cutover_package` **only**. It does **NOT** range over
   `tot_parking`'s `WALL FAILURE — T7 LEVEL WALL`, whose change is the **expected consequence** of
   the flip and is P-JJ3;
8. a twin-PF or parity-1 peak **changes SIGN**, or `fx_ok` reads `false`, or a leg whose `wall`
   column reads `true` today reads `false`. ⚠ **Magnitude moves are a publication obligation, not a
   kill** — a convention change legitimately moves the IRFs (§1.-115 measured 14.9 % on business
   investment), unlike a stopping-rule change which may not;
9. **§1.-117's clause 10, now standing**: any solve's achieved `relres` **worse than 1e-10**. ⚠ Note
   the restatement: under a *convention* change the residual field legitimately differs, so the
   one-order-regression form cannot apply — **the wall itself is the test**;
10. WALL T7's text, window and 0.01 wall, and `T7-D`'s construction, are **not touched**.

## §5 Predictions — stated before the run, never edited after

* **P-JJ1** ⭑ all four `pf_phase2_probe` solves reach **CONVERGED** on the **adopted call path**, and
  **LEG C is finite and < 1e-3**. ⚠ **No value predicted** — §1.-116's 7.539e-05 came from the
  prototype (§1).
* **P-JJ2** **T7 and T7-D read the same value to all printed digits** (−0.00507) — the flip's own
  confirmation that it took.
* **P-JJ3** `WALL T7` reads `-0.00507 : true` and `PARITY 2`'s token changes — the one token expected
  to change, excluded from clause 7 by construction.
* **P-JJ4** **D-LEGC-DIM bit-identical** (clause 6).
* **P-JJ5** parity-1 **business investment is the largest magnitude mover, by roughly 14.9 %** — and
  this time a size **is** predicted, because §1.-115 measured it at the shipped `res_window` = 12.
  ⚠ Band ±3 pp on that figure; outside it, the adopted solver has changed the IRF and that is the
  finding.
* **P-JJ6** every **sign** wall and `fx_ok` hold (clause 8's kill half).
* **P-JJ7** `PILOT GATE: ALL PASS`, `CUTOVER PACKAGE … ALL WALLS PASS`, `PF E2/E3 … ALL WALLS PASS`,
  `PF PHASE-0 PROBE: PASS`, `T_valid` ≥ 346.

## §6 The rule

1. **No clause fires** → **the principal's ruling is DELIVERED**: the convention ships, the
   business-investment IRF is re-published with its number, and the thin-neighbourhood caveat
   (§1.-114) is disclosed alongside.
2. **Any clause fires** → revert bit-for-bit; the solver adoption (§1.-117) **stands independently**
   and is not implicated.

## §7 Hard rules carried in

Production untouched. One change. Nothing committed until the verdict is in. Judged by report
**tokens** — and by clause 9, because tokens alone would have shipped PASS 21.
