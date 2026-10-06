# PRE-REGISTERED DECISION RULE — LEG C at a reachable horizon: the 80→100 blip, then the extension

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Written before either run.** Standing discipline: *a test whose interpretation is chosen
after the result is not a test.* Nothing below is edited after a run — outcomes go in
`FINDINGS.md` beside this file. Session prompt `research/sessions_archive/NEXT_SESSION_dd_twin_leg_c_horizon.md`,
principal instruction "read and implement" (the §1.-83/§1.-84 delegation continued).
Production untouched; R6 holds; the tree starts CLEAN at `20b4c6e6` (§1.-81..84 committed).

## Constraints inherited, restated so they cannot drift

* LEG C's wall stays **1e-3, NOT widened**.
* The ladder's monotone+geometric restatement stays **as §1.-81 wrote it** — rungs
  T ∈ {40,60,80,100,120,140,160}, one fixed 40-quarter window, criterion
  monotone ∧ geometric ∧ residual disclosed. Any change to that criterion (a noise floor
  on late steps, transition-aware bands, different rungs) is a **wall redesign and is the
  principal's**. Long-horizon evidence beyond T = 160 therefore enters as a **report-only
  section**, exactly the device §1.-84(5) used for the fine-partition re-read.
* `opts.trend` default is NOT flipped (stacked principal decision, not taken here).
* The blip is attributed **before** any longer ladder is trusted (the prompt's ordering).

## Question 1 — attribute the 80→100 monotonicity blip

### What is being attributed (from the §1.-84 published table, verified in-probe before use)

Ladder errors e(T) = max|IRF(T) − IRF(160)| over Q1..40: 5.0588e-2, 4.5010e-3, 1.6425e-3,
1.2085e-3, 3.9316e-4, 6.3757e-5 at T = 40..140. Two arithmetic facts, read off the table
and **to be confirmed by direct signed measurement before any candidate is adjudicated**:

1. step(60→80) = 6.1436e-3 = e(60) + e(80) to 4 figures, while every other step equals
   e(T) − e(T+20). ⇒ the worst-quarter error **changes sign between rungs 60 and 80**.
2. The |error| decay **stalls at rung 100**: ratios e(T+20)/e(T) run 0.089, 0.365,
   **0.736**, 0.325, 0.162. The blip in the steps (4.3406e-4 then 8.1529e-4) is exactly
   this stall — e(100) sits above the geometric line, not below it.

If the direct signed measurement contradicts either fact, STOP and report — the
attribution below presumes them.

### Candidates and pre-registered signatures (each measured, in this order)

| # | candidate | signature that fires it | if it fires |
|---|---|---|---|
| **G** | **Warm-start chain.** Each rung seeds the next via `pf_grow_continue`; a guess-dependent converged path would make the ladder an artefact of its own chaining | rung T = 100 solved COLD (no guess) vs warm-chained: max\|ΔIRF\| over Q1..40 **> 1e-6 pp** | harness defect; fix before anything else and re-measure the ladder |
| **P** | **The fixed terminal PE.** PESTAR is derived once at 2T = 160 and imposed at every rung's own T+1; its backward-decaying wedge is horizon-dependent by construction and could interfere with the forward-sum truncation non-monotonically | the identical ladder under **termPE = 0** (row-4 config): the step non-monotonicity at 80→100 **disappears** (steps monotone) while the shipped-config ladder reproduces it | the blip is the terminal machinery's interference; deriving PESTAR at the longest reachable horizon is the named fix, and the Question-2 extension does exactly that — re-read after |
| **M** | **Mixed-sign mode superposition** (the default): the consumption IRF's truncation error is Σₖ cₖ·aₖ^T over the ten hosts' aₖ = (1−ecₖ)β ∈ [0.85, 0.952] with loadings cₖ of both signs; a sign crossing near T ≈ 70 and a stall near 100 are what such a mixture does | blip **persists** under BOTH terminal configs AND cold-vs-warm agrees; the signed per-quarter error profiles show the rung-60→80 sign flip; the per-host PE truncation profiles (PE state, rung 80 vs 160, no shock) carry **both signs** across hosts | a property of the solves (the model's own spectrum), not of the harness or the baseline — consistent with the blip being identical at §1.-81 and §1.-84 under two different baselines. The ladder's monotone-steps criterion is then testing \|·\| of a signed, sign-crossing object; **stated for the principal, not restated here** |

* G and P both fire → fix G first, re-measure, then re-read P (the §1.-78 one-change rule).
* None fires and the blip does not reproduce → non-reproducibility is itself the finding;
  STOP, report, do not extend.
* The blip probe adds **no wall** — it is a measurement. Its token is
  `PF BLIP PROBE: MEASURED — <G|P|M|UNATTRIBUTED>`.

### Prediction scored under M (written before the run)

If M fires, the mixture's slowest surviving mode dominates beyond the crossing region, so
the extended ladder's late steps (T ≥ 120 and everything beyond 160) should be **monotone**
with successive-step ratios drifting toward a_slow^20 = 0.9522^20 ≈ **0.375** (band
0.15–0.55 allowing the second-slowest modes; the §1.-84 tail read 0.33/0.16 under
reference-contamination at the top rung, so the band is deliberately wide). A second blip
beyond T = 160 would REFUTE the single-crossing reading and re-open the attribution.

## Question 2 — the extension: T = 80/160 → 200/400

Taken only if Question 1 ends in G-fixed, P (with PESTAR re-derived at the long horizon),
or M. Changes to `pf_phase2_probe`, all pre-registered:

1. **T = 200, 2T = 400.** Bound: `T_valid` (coarse, trend-OFF) = **520** per §1.-84(5)'s
   re-read — 2T = 400 ≤ 520. The fine-partition Q59 caveat is DISCLOSED in the report, not
   adjudicated: the shipped verdict horizon is the coarse one (§1.-84(5)), and the wall
   redesign it invites is the principal's.
2. **The staged attribution stays pinned at its historical horizons 80/160** — it exists to
   reproduce §1.-80's failure and what each correction was worth; moving it would destroy
   the record. Its row 5 will differ from §1.-84's 8.369e-03 only through item 3 below,
   and the report says so.
3. **PESTAR is derived ONCE at 2T = 400** — that is not a new choice, it is the probe's own
   stated doctrine ("derived once, at the longest horizon the twin can reach") applied at
   the now-longer reach. Trend-OFF the settled drifts are ~0, so PE* ≈ 0 is expected
   (§1.-84's dissolution, re-confirmed at 400).
4. **LEG C original form runs at 200 vs 400 over its own window, the first T/2 = 100
   quarters** — the leg's form is untouched. The 40-quarter parity sub-window is ALSO
   reported (context, not the verdict).
5. **The walled ladder stays rungs 40..160, criterion verbatim** (see constraints). A
   **report-only extended section** publishes rungs {200, 240, 280, 320, 360} against the
   400-quarter reference over the same 40-quarter window — steps, ratios, no wall — scored
   against the M prediction above.
6. The stale in-probe comment `T_valid = 168` is corrected to the §1.-84 value with its
   provenance.

### Pre-registered readings

* **LEG C (original form) < 1e-3 at 200/400 → LEG C PASSES**; the probe token flips to
  `PF PHASE-2 PROBE: PASS`; §6.2/§6.3 and the PF half of §6.5 unblock. **R6 stands**: PF
  certifies existence only, never parity — no pin, battery item, or conformance verdict
  may cite a PF path where a stochastic object exists.
* **Point predictions** (scored, not walls): from e(Q) ≈ C·a^(T−Q) with C ≈ 1.2e-2 pp
  fitted on the 80/160 run and a = 0.9522: worst relative difference ≈ **4e-4** over the
  100-quarter window (edge Q100); ≲ **1e-4** over the 40-quarter parity sub-window. The
  historical 80→100 blip **reproduces** in the walled ladder (property of those solves), so
  okLAD stays false and the pass, if it comes, comes through LEG C's own form.
* **LEG C ≥ 1e-3 at 200/400 → it FAILS**, the wall is NOT widened, the token stays FAIL,
  the forward numbers stay unusable, and the report must localise WHERE in the window the
  1e-3 is breached (edge-concentrated ⇒ the window arithmetic; early ⇒ something new and
  the M attribution is re-opened). No further horizon raise inside this session — 2T is
  already at 400 of a 520 bound and the next lever would be the fine/coarse T_valid
  question, which is the principal's.
* A solve that fails to converge anywhere in the chain → reported, the affected leg is
  UNAVAILABLE, nothing is imputed.

## Negative controls

* The blip probe's G control is two solves of the SAME rung differing only in guess — the
  visible-failure arm is the §1.-81 record that a discontinuous pad produced a −97.6 %
  one-quarter step; if cold-vs-warm also agrees to < 1e-6 pp the chain is acquitted with a
  control that has been seen firing historically.
* The P control (termPE = 0 ladder) fires VISIBLY under §1.-84's own measurement: the
  staged table's row-4 vs row-5 LEG C column already moves (7.980e-03 → 8.369e-03), so the
  terminal condition demonstrably reaches the object under test; a no-op control it is not.
* LEG B's 3-Newton-iteration negative control is unchanged and re-run at the new horizon.
* No new wall is introduced anywhere in this session, so no new negative control is owed —
  the extended-ladder section and the sub-window number are explicitly report-only.
