# FINDINGS — stage 1: the PF parity exhibits (§6.2 / §6.3 / PF-§6.5)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85/§1.-86 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Register §1.-86. Session-delegated "read and implement
`research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md`" — stage 1, the first ledger stage not DONE.
Rules pre-registered per exhibit BEFORE each run (`DECISION_RULE_62.md`,
`DECISION_RULE_63.md`, `DECISION_RULE_65.md`, this folder); production untouched; the
tree left dirty for the human to commit. R6 holds throughout: a PF path certifies
EXISTENCE only, never parity or uniqueness — nothing below is conformance evidence for
production, and no pin or battery item may cite any number here. Every forward number
carries the §1.-85 horizon disclosure (~1.2e-04 relative) and the trend-OFF baseline
(the `opts.trend` flip stays a stacked principal decision, untaken).

Battery tokens re-verified before any baseline was read: `PILOT GATE: ALL PASS`,
`PARITY 2 ... ALL WALLS PASS`, `CUTOVER ... ALL WALLS PASS`, the six probe `MEASURED`
tokens, `PF BLIP PROBE: MEASURED — M`, `PF PHASE-2 PROBE: PASS` (standing; each exhibit
script re-asserts it at launch and stops on a regression).

New infrastructure: `dd_twin/model/pf_exhibit_setup.m` (the §1.-85 configuration
factored once — transform, baseline, map, PESTAR derived ONCE at 2T = 400 and held
fixed in shocked and unshocked runs; a `bwfn` callback runs an exhibit's backward sims
at the one point in the sequence where the backward model is current in the globals).
Exhibits: `dd_twin/parity/pf_monetary_irf.m`, `dd_twin/parity/pf_e2_e3.m`,
`dd_twin/gates/pf_gates_twin.m`, each with a tracked report.

## §1 — §6.2, the monetary 100bp IRF: twin-PF vs certified ll-R1 (walled), ll-R2 (context)

**Token: `PF PARITY (§6.2 monetary, twin-PF vs ll-R1): WALLS MISS — MEASURED,
ATTRIBUTED` — the valid stage-1 exit the rule pre-defined.** All correctness legs pass
(solves at the floor, 4.95e-13 / 1.50e-14 relative; the cold maxit-3 control fires at
6.24e-03); the certified cross-check between pin and CSV agrees to 3.90e-05 over the
eight shared R1+R2 peaks. [stated, `pf_monetary_irf_report.txt`]

| leg | twin-PF peak | certified R1 | rel miss | sign |
|---|---|---|---|---|
| consumption | −0.1970% @Q19 | −0.5267% @Q8 | 0.626 | ✓ |
| business inv | −0.0647% @Q10 | −2.3207% @Q10 | 0.972 | ✓ |
| dwelling inv | −0.1145% @Q9 | −0.9703% @Q6 | 0.882 | ✓ |
| prices (pi, %/q) | −0.0272 @Q15 | −0.0951 @Q4 | 0.714 | ✓ |
| unemployment (pp) | +0.0981 @Q25 | +0.2880 @Q10 | 0.659 | ✓ |
| term structure (pp ann) | +0.5149 @Q1 | +0.2753 | 0.870 (OVER) | ✓ |
| exchange rate | −0.3113% @Q17 | −1.7500% @Q7 | 0.822 | ✓ |
| GDP | −0.1369% @Q19 | −0.5991% @Q8 | 0.772 | ✓ |

* **Sign passes on all eight legs, `fx_ok` passes in the forward regime** (s_gap ≤ 0
  throughout Q1–12, peak negative) — the twin-PF monetary IRF is qualitatively
  production-shaped on every walled dimension but magnitude.
* **All eight magnitude legs miss the provisional 5e-2 wall**, exactly as the rule's
  arithmetic prior predicted: the pre-stated open question resolved AGAINST landing.
  Twin-PF consumption is 37.4% of certified R1 — the forward/backward ratio recomputed
  in-exhibit is **0.3744** (the §1.-85 reference 0.374), against ll's R1/R0 ratio
  0.7239. The twin's forward regime DAMPS more than production's because what the m=1
  recursion endogenizes is bounded by what the composite target carries, and the
  belief-layer states are not in it.
* **The one leg that lands ABOVE certified is the term structure** (+0.51 vs +0.28 pp
  ann, front-loaded @Q1): under PF the whole anticipated rule path enters the 10y at
  once. The other seven legs sit at 3–37% of certified — the same absent-layer pattern
  as parity 1 (backward), attributed identically: reduced 2–4-state companions vs
  production's 23–24-state gap-space VARs (`yh_ratio_hat` alone is 54.6% of
  production's consumption expectation, no twin state, §1.-72 unchanged); no
  term-structure channel into the business-investment target. **This is the measured
  pre-stage-3 record the roadmap wants: stage 3 (the belief-layer STATE port) is what
  these misses price.**
* Harness defects found by the exhibit's own controls, restated not widened (both
  recorded in-report): (i) run 1's certified cross-check paired csv `gdp_pct` (a LEVEL
  deviation) with the pin's `yhat_au` (a GAP) — the §1.-49 object-mismatch class,
  caught by the control firing at 6.09e-02; the GDP leg now walls against the
  object-matched csv value. (ii) run 1's negative control was WARM-started, and from a
  near-solution guess 3 Newton iterations genuinely suffice — a control that cannot
  fail proves nothing (§1.-56); restated COLD (phase-2's construction) it fires.

## §2 — §6.3, E2 double shock + E3 forward guidance

**The pre-registered TR construction was REFUTED BY MEASUREMENT and restated —
recorded, not re-scored.** The rule pre-registered a CLOSED-LOOP forcing (residuals
fixed-pointed until the realized rate EQUALS the anchor path for the whole horizon).
That construction neutralizes the Taylor rule's reaction legs for 200 quarters, and
the twin measurably cannot absorb it: the backward Newton dies at Q47 of the first
pass — a sustained pinned-above-neutral rate with no stabilizer is a deflationary
spiral, which production's E2 never meets because ITS rule stays live and tracks the
shifted `ibar`. [stated — run 1/2 of the exhibit; the crash surfaces as Dynare 7.0's
documented `dynamic_backward_model_for_simulation` undefined-function trap, which is
the failure-REPORTING path, not the failure]. The restatement is production's own
mechanism: an OPEN-LOOP anchor path `res(t) = tgt(t) − rho·tgt(t−1)` (rho = the
estimated `au_taylor_rho`, READ), reaction legs LIVE, realized rate = anchor + the
rule's endogenous reaction. Two further harness notes from the dead runs, both
recorded in-script: the backward Newton now runs under the §1.-81 DERIVED wall
(8 ULP of the init scale — the typed 1e-9 is 0.54 ULP of AU_COE's 1.5e7 and every
backward sim that passed at it passed on rounding luck), and the production-report
parse needed line-anchored lookaheads (the E2 table's own column header contains
"TR share").

**Token: `PF E2/E3 (§6.3): ALL WALLS PASS`.** [stated, `pf_e2_e3_report.txt`]

* **E2 (SR / TR-anchor / E2, peaks Q1–40).** All correctness legs at the floor
  (4.95e-13 … 1.84e-14 relative; cold maxit-3 control fires at 6.01e-03). GDP and CPI
  inflation fall in all three legs in BOTH twin regimes (W-E2a), |E2| ≥ |SR| (W-E2b).
  The TR (persistent-anchor) share of the E2 GDP peak is **0.62 in twin-R0 and 0.62 in
  twin-PF**, against production's 0.57 (R0) / 0.53 (R1) and FR-BDF's "close to one
  half" — the comparator lands, unforced. Consumption: twin-R0 SR −0.526% / E2
  −1.421%; twin-PF SR −0.197% / E2 −0.511% — the forward regime damps LEVELS (the
  §6.2 absent-layer story) while preserving the DECOMPOSITION (the share).
* **The front-loading flip is only half-portable, measured and disclosed**: the 10y
  impact/peak ratio is 1.000 in BOTH twin regimes, because the twin-R0 10y is a
  truncated perceived-AR sum that reads the CURRENT rate — production's R0 (peak
  @Q19) has no twin analogue object. The PF side's 1.000 reproduces the forward
  regimes' @Q1 front-load.
* **E3 (k = 1/4/8/12/16): no forward-guidance puzzle.** Peak ratios max 1.037 (GDP) /
  1.050 (pi) against the 1.5 wall, and NOT monotone in k (peak at k = 8, then
  declining) — the family claim holds in the twin. Production measured 1.060/1.021.
* **The anticipation control pair splits exactly as constructed**: under a k = 8 dated
  shock the backward twin's consumption deviation over Q1–7 is **0.000e+00** (wall
  1e-12) while the PF twin's is **9.77e-02 %** — one construction, fires on exactly
  one side. The forward channel is real and the harness can see it.
* ⚠ **NAMED FINDING — the twin-PF term structure does not anticipate.** For every
  k > 1 the 10y and s_gap IMPACT responses are exactly 0.0000 (production's R1
  declines 0.2755 → 0.1478 with k). Cause, by construction: `build_joint_mce`
  transforms the TEN PAC HOSTS only; the financial block's EH sum and the FX law
  still run on the PERCEIVED AR companion in the PF variant, so a dated future rate
  path reaches consumption (through the PE states) but not the 10y. This is the
  §1.-79 belief/realized wedge surfacing in the forward regime — it belongs to the
  stage-3 belief-layer port (and touches the "weak rate channels" debt, §1.-79), and
  is recorded here as a property of the current twin-PF, not tuned at.

## §3 — PF half of §6.5: zero-path, jumper reversion, permanent-shock parking

**Token: `PF GATES (twin, §6.5 PF half): WALLS MISS — MEASURED, ATTRIBUTED`. Every
MACHINERY leg passes; what misses are the two reversion walls, and both misses are the
already-characterised horizon arithmetic, not new physics.** [stated,
`pf_gates_twin_report.txt`] All three negative controls fire (NC1 1.000 > 1e-2; NC2
0 < 0.0477; NC3 8.91e-03); correctness clean.

* **W1 zero-path / guess-independence: PASS.** Cold vs warm no-shock solves agree to
  **2.71e-14** relative over Q1–100 (wall 1e-8); both at the residual floor. On a model
  with no steady state this is the portable content of production's R4, and it holds.
* **W3a–c permanent-shock parking: PASS, essentially exact.** The +10% commodity
  shock parks: |d(Q190) − shock| = 1.7e-16, |d(Q190) − d(Q100)| = 0, parks nonzero.
  **W3d (reported): the mining long-run elasticity at Q190 is already 0.9948 against
  the imposed theta_ibm = 0.9949** — the forward regime walks the same transition the
  backward twin certified at parity 2.
* **W2 jumper reversion (transitory shock): 9 of 10 PE states pass at 1e-2; the
  import host (PE_MCE_AU_M) reads 1.635e-02** — a 1.6× miss on a state whose peak is
  2.1e-05. Its host ec is 0.0639; the tail is the slow-EC decay arithmetic.
* **W3e reversion under the PERMANENT shock: the wall as pre-registered is outlasted
  by the transition it sits on.** Four walled hosts miss (ratios 0.066–0.366) and the
  slow-ec family is reported at similar levels. Attribution is the measured mining
  transition horizon: parity 2's T_ec = 346 — at Q190 the targets are STILL MOVING, so
  PE states (which track ΔTARGET) are correctly nonzero. The parking legs and W3d
  passing on the same path show the transition converging to the right place. This is
  a wall-design finding for the stage-6 ratification (a reversion wall on a
  permanent-shock path needs a T_ec-aware horizon, the same lesson as tot_parking's
  T2/T3 UNAVAILABLE logic), not a machinery defect.

## §4 — stage-1 exit assessment

The roadmap's exit criterion is met: all three exhibit sets are measured under rules
pre-registered before each run, every miss is disclosed with a per-block adjudication,
and none was tuned toward. **Stage 1 is DONE — not all green, and the roadmap defines
that as a valid exit.** What the record feeds forward:

* **→ stage 3 (belief-layer STATE port), the priced case**: the §6.2 misses ARE the
  measured pre-stage-3 record — twin-PF consumption at 37.4% of certified R1 with all
  signs and shares correct. NEW scope item measured here: the MCE transform covers the
  ten PAC hosts only, so the twin-PF **term structure and FX do not anticipate dated
  shocks** (E3 impact rows exactly 0 for k > 1) — whether the financial/FX expectation
  channels join the port is a stage-3 design question the checkpoint-B memo should
  carry.
* **→ stage 2 / stage 6**: the three stacked rulings gain no new evidence; one NEW
  wall-design note for the cutover ratification — permanent-shock reversion walls need
  a T_ec-aware horizon (W3e), and the provisional 5e-2 parity wall is confirmed as far
  from the pre-stage-3 twin (misses 0.63–0.97), so ratifying it is only meaningful
  after stage 3.
* **→ stage 5 (debts)**: the term-structure overshoot (+0.51 vs +0.28 pp ann) and
  non-anticipation both sit on the §1.-79 "weak rate channels"/belief-wedge debt and
  strengthen its "pay" case.

Harness lessons recorded (all instances of existing classes): the §1.-49
object-mismatch (gdp level vs yhat gap) caught by the exhibit's own cross-check; the
§1.-56 warm-control that cannot fail; the §1.-81 absolute-tolerance class reaching the
BACKWARD Newton (derived wall now applied in the E2 backward leg); and a new measured
instance for the trap ledger — **a fully-forced 200-quarter rate path destabilises the
twin** (Newton death @Q47: no stabiliser), while the open-loop anchor construction
(production's own mechanism) is absorbed cleanly.
