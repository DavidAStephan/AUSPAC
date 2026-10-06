# DECISION RULE — stage 3, the last item: R-B3(a), the financial/FX MCE extension

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY — §1.-97..§1.-100 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

**PRE-REGISTERED before any change, and NOT edited after** — defects go in `FINDINGS.md`. The
§1.-89 R-B3 ruling: option (a) staged-and-gated, executed as a phase-0-style probe with kill
criteria; **a KILL is a pre-committed legitimate exit** and makes option (b) — the perceived-AR
belief/realized wedge — the recorded PERMANENT stance. Production untouched; R6 holds; the
human commits.

The pre-change battery is archived in `before/` (PF probes, PF exhibits, PF gates, the backward
parity/gate reports, and the tracked `consumption_joint_mce.mod`) — every after/before claim in
FINDINGS is a `diff` against those files, not a memory of them.

---

## §1 — What is changed, stated from the compiled twin

`dd_twin/model/consumption_joint_mce.mod:678` (the MCE variant, as generated today):

```
AU_I10Y_GAP =  au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;
```

with `au_i10y_i0` = 0.5149308491, `au_i10y_i1` = 0 — the expectations-hypothesis weights DERIVED
in `blocks/financial.m` from the policy rule's own-lag persistence (`au_taylor_rho` = 0.961580),
H = 40 quarters. **The twin's 10y is ALREADY a 40-quarter EH average, computed off the PERCEIVED
law** `E_t[i_{t+h}] = rho^h i_t`. Under perfect foresight the model-consistent path `i_{t+h}` is
available, so R-B3(a) is one substitution of expectation operators:

```
AU_I10Y_GAP = (1/H) * sum_{h=0}^{H-1} AU_I_GAP(+h) + res_AU_I10Y ,   H = 40
```

**Nothing else in the block moves.** `AU_S_GAP` keeps its estimated law
`au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP + res` — it reads the 10y contemporaneously, as it
does today, so the FX channel becomes forward-looking THROUGH the 10y, not by a second rewrite.
`AU_RKB_GAP` likewise. The backward joint model, every block, every estimate and every frozen
`h_pac_*` literal are untouched: the rewrite lives in `build_joint_mce.m`, which is a PF-side
generator, exactly where the ten PAC-host rewrites live.

`H` is READ from `blocks/financial_block_report.txt` (`H = 40 quarters`), never typed, so the
transform and the block cannot disagree on the horizon silently. The generator asserts that the
rewritten line no longer names `au_i10y_i0`/`au_i10y_i1` (the perceived weights must not survive
in the MCE variant) and that the source line had the expected shape.

## §2 — Which form, and why — the alternative is the recorded fallback

**Form A — explicit leads** is tested first. **Form B — the recursion**
`X_t = X_{t+1} + (1/H)(i_t − i_{t+H})` is the fallback.

The choice is made on a **harness property, not on the economics** (the two are algebraically
identical in the interior): how a terminal-condition error propagates.

* Under Form A a wrong terminal path for `i_{T+1..T+H-1}` is visible only in the last H−1
  quarters of the 10y — it is **local to the tail**, and reaches the reported window only
  through the PE states' discounted sums, at `((1−ec)β)^{T−window}`.
* Under Form B the recursion has a **unit coefficient on `X_{t+1}`**: an error in the terminal
  `X_{T+1}` propagates backward **undamped through every quarter**. The 10y itself becomes a
  jumper whose terminal value must be set exactly, and the twin has no steady state to set it
  from. That is the same class of hazard §1.-81 measured for the PE states (`PE_{T+1} = 0` dragged
  every state to zero) with the damping removed.

So Form A is the better-posed object for a harness whose only terminal machinery is the
PESTAR fixed point on the PE states. Form B is tried **only if Form A fails K1 (compile) or
K2 (the map)** — never as a response to a kill at K3 or later, which would be tuning the harness.

⚠ **What both forms do to the harness, re-derived rather than assumed** (`pf_solve_twin.m:135`
says *"the sole lead in the model is PE(+1), so no other variable's terminal column is ever
read"* — that sentence becomes FALSE with this change):

1. The Dynare preprocessor reduces any lead > 1 to lead 1 by auxiliary chains
   (`AUX_ENDO_LEAD_*`), so `M_.maximum_lead` stays **1** while `M_.orig_maximum_endo_lead`
   becomes **39**. Form A adds **38** such auxiliaries (leads 2..39). LEG A's `maximum_lead == 1`
   assertion therefore still holds and is no longer sufficient on its own — the probe prints
   `orig_maximum_endo_lead` and the auxiliary count beside it.
2. The terminal column now carries **39 binding values**: `AU_I_GAP(T+1)` and the 38 lead
   auxiliaries, which encode `i_{T+2..T+39}`. `pf_solve_twin` sets the terminal column from the
   guess (or zero, cold) and solves only PE states' terminal values. **The stated terminal
   condition for this change**: the lead auxiliaries' terminal column is set to the led variable's
   own terminal value — *the policy-rate gap is held flat beyond T+1*. Visible in code, local to
   the tail by Form A's property, and LEG C is the instrument that measures whether it matters.
3. `pf_map_twin` reconstructs auxiliary initial conditions from `dynamic_set_auxiliary_series`;
   a lead auxiliary evaluated on history needs data beyond `last` and is non-finite there, so it
   is skipped — correct, because a lead auxiliary's INITIAL column is never read. The MCE-only
   count in the map grows by 38 and the report must say so.
4. **Units.** `AU_I_GAP` and `AU_I10Y_GAP` are both percent/quarter; the sum is unit-preserving
   and there is **no bridge in the equation**. The `×4` to annualised pp is a REPORTING bridge
   and lives in the exhibits (`pf_e2_e3.m:288`, `pf_monetary_irf.m:201`) where it already is.

## §3 — The ladder (the first failure KILLS; a kill reverts the default and writes up)

| | test | criterion |
|---|---|---|
| **K0** | the generator is INERT when switched off | `build_joint_mce` with the extension OFF reproduces the tracked `consumption_joint_mce.mod` **byte-for-byte** (`before/model/`); with it ON, exactly ONE equation differs |
| **K1** | compile | the extended MCE variant compiles; `M_.maximum_lead` = 1; `orig_maximum_endo_lead` = 39; 38 `AUX_ENDO_LEAD_*`; `maximum_lag` unchanged; the rewritten equation names no `au_i10y_*` |
| **K2** | the map, BOTH directions | `pf_map_twin` reports the MCE-only set grown by exactly the lead auxiliaries (+38) and nothing else; the dropped set unchanged (41) |
| **K3** | the seed solve | ramped 2T = 400 no-shock solve: `d.relres` < 1e-10 (the CORRECTNESS test — never Dynare's `status`) |
| **K4** | ⚠⚠⚠ **the PESTAR fixed point — CHECKED HERE, NOT AT THE END** | converges under `FP_TOL` = 1e-4 within 40 iterations AND `d.relres` < 1e-10. Pre-change: 17 iterations, last move 8.2e-05, relres **6.621e-16**. Any move of relres toward the wall is REPORTED with the before number beside it |
| **K5** | LEG B + negative control | T = 200 no-shock and shocked solves `relres` < 1e-10; the cold maxit-3 control FIRES |
| **K6** | LEG C | T = 200 vs 400 over the first 100 quarters, consumption IRF, **< 1e-3 unwidened** (pre-change 1.177e-04). The same read on the 10y and `s_gap` IRFs is REPORTED, not walled — no negative control exists for it yet |
| **K7** | the PF battery | `PF PHASE-2: PASS`; §6.2 signs + `fx_ok`; §6.3 `ALL WALLS PASS`; PF gates `ALL WALLS PASS` |
| **K8** | the BACKWARD battery is content-identical | `pilot_gate`, `monetary_irf`, `tot_parking`, `govt_shock`, `cutover_package` re-run and `diff`ed against `before/` — identical except run stamps. A backward move means the change LEAKED and is a kill, not a finding |

**Kill clauses** (any one ⇒ KILL; revert the generator default to OFF, keep the code with the
measurement written beside it, and option (b) becomes permanent):

* K3/K4/K5: any solve misses the RELATIVE wall 1e-10, or the fixed point does not converge;
* K4: the terminal-condition fixed point degrades **past the wall** (relres ≥ 1e-10). ⚠ A move
  toward the wall that stays under it is a FINDING, disclosed with both numbers, not a kill —
  stated now so the clause cannot be re-read either way after the number is seen;
* K6: LEG C ≥ 1e-3 on consumption;
* K7: `fx_ok` flips in §6.2, or the **§11.1 ruled property breaks** (the 10y must RISE on a
  tightening, impact and peak), or a §6.3 wall fails, or any PF-gate wall fails;
* K8: any backward report moves.

**What is NOT a kill** (comparators, 2026-08-18 ruling): the §6.2 magnitude walls (they miss
today on every leg and are the measured pre-stage-3 record); a 10y impact landing outside the
family band; a change in the no-FG-puzzle ratios that stays under the 1.5 wall.

## §4 — The exit, both outcomes results

* **PASS** ⇒ the extension becomes the generator's default; the dated-shock exhibits anticipate in
  the term structure and FX (the E3 impact row stops reading exactly 0 for k > 1); §6.2/§6.3 are
  re-run and every moved number disclosed against `before/`; D2/D4 of the stage-5 memo are
  addressed where they live, and the roadmap's stage 3 closes.
* **KILL** ⇒ option (b) is written as the PERMANENT design stance on every dated-shock exhibit; the
  kill is measured, attributed and tied to D2/D4 as "disclose"; the roadmap's stage 3 closes with
  that verdict.

## §5 — Predictions, stated to be refuted — **the harness first, then the economics**

* **P-H1 (harness)**: the preprocessor keeps `M_.maximum_lead` = 1 and adds exactly 38
  `AUX_ENDO_LEAD` auxiliaries; `pf_map_twin`'s MCE-only count goes 49 → 87 with the PE-state
  count unchanged at 10. Refuted by any other count.
* **P-H2 (harness)**: the PESTAR fixed point's contraction modulus is UNCHANGED (~0.58) and the
  iteration count moves by at most ±2 — the map's modulus is `(1−ec)β` per host and no `ec` is
  re-estimated by a PF-side rewrite. Refuted if iterations move by > 2 or the modulus by > 0.05.
  ⚠ This is the prediction most likely to fail in the §1.-99 way: the 10y jumper changes the
  no-shock path's target drifts `g` through the user-cost and FX channels, and `g` is the fixed
  point's only measured input.
* **P-H3 (harness)**: the stacked Newton converges with the contemporaneous jumper inside the FX
  loop — a stacked PF solve has no determinacy ray to consume (production's 91 % margin was a
  BK/stochastic object), only a Jacobian to invert. Iteration counts at T = 200 may rise from the
  pre-change 7 / 4. Refuted if any K3–K5 solve diverges or stalls above 1e-10.
* **P-H4 (harness)**: LEG C stays under 1e-3 and its profile still grows smoothly from Q5 — the
  10y's own 40-quarter window at Q100 reads to Q139, 61 quarters inside T = 200, so the flat
  terminal continuation does not reach the window. A LEG C number ABOVE the pre-change
  1.177e-04 is expected (one more forward sum is being truncated); refuted if it rises past 1e-3.
* **P-E1 (economics, direction only)**: the +100bp impact on the 10y FALLS from +0.5149 pp ann
  toward production's +0.2753 — the block's own header records the perceived-law number as an
  UPPER BOUND because the rule's reaction legs (which cut sooner) are excluded from the perceived
  path and included in the model-consistent one. Direction only; a magnitude target is tuning.
* **P-E2 (economics)**: the E3 impact row for the 10y and `s_gap` is NONZERO for every k > 1 and
  DECLINES in k — a shock dated k quarters out enters the 40-quarter average with (40−k+1)/40
  of its quarters inside the window, before the rule's reaction. Production's 10y impact declines
  0.2755 → 0.1478 over k = 1..16. Refuted by any exact zero or a non-monotone row.
* **P-E3 (economics, a comparator)**: §6.2's term-structure relative miss falls from 0.8704. Not
  walled; it is one of the eight recorded misses and stays so if it moves the other way.

**If P-E1 or P-E3 fails the probe is NOT killed** — the model-consistent EH object is the
object production's forward regimes carry, and a wrong-direction comparator is a disclosed
finding about the twin, not a licence to retune. Only the K-ladder kills.
