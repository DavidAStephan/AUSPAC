# dd-twin §1.-81 — the PF horizon: §1.-80's inference was wrong, and what is actually there is worse

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

Takes up `research/sessions_archive/NEXT_SESSION_dd_twin_pf_terminal_condition.md`, ITEM 1. Production untouched
— `au_pac.mod`, `dynare/pins/CURRENT_IRF_PINS.txt`, `dynare/aux/model_object.json` and
`references/ecb-mc.pdf` were all READ, none regenerated. R6 holds throughout.

The decision rule for every measurement below was written **before** the measurement, in
`DECISION_RULE.md` beside this file, and was not edited afterwards.

Reproduce (CWD = `dd_twin/model/`, called by name): `pf_phase3_probe` (the diagnostic ladder),
`pf_phase2_probe` (the fixed harness). ⚠ MATLAB segfaults at teardown after a PF run — judge by
the report file's final token.

---

## 1. WHY THE 2T SOLVE FAILED, AND IT IS NOT THE TERMINAL CONDITION

§1.-80 ruled out the horizon and the initial guess and named the terminal condition as what was
left. `pf_phase3_probe` measured instead of inferring. The ladder, no-shock, each rung seeding
the next:

| T | converged | abs residual | the offending equation | its own scale | resid/scale | iter |
|---|---|---|---|---|---|---|
| 80 | true | 2.328e-10 | `AU_YER` | 7.086e+05 | 3.3e-16 | 8 |
| 100 | true | 3.492e-10 | `AU_YER` | 7.675e+05 | 4.6e-16 | 6 |
| 120 | true | 9.313e-10 | `AU_COE` | 1.504e+07 | 6.2e-17 | 6 |
| 140 | true | 9.313e-10 | `AU_COE` | 1.510e+07 | 6.2e-17 | 7 |
| **160** | **FALSE** | 1.863e-09 | `AU_COE` | 1.516e+07 | 1.2e-16 | **201** |

**Those absolute residuals are not small numbers. They are exact binary multiples of the last
representable bit of the number the equation is written on.** `eps(7.086e5)` = 1.1642e-10 and the
T = 80/100 residuals are exactly 2 and 3 of them; `eps(1.516e7)` = 1.8626e-09 and the
T = 120/140/160 residuals are exactly 0.5, 0.5 and 1.0 of them.

`sim1.m:151` computes `err = norm(res,'Inf')` and `:158` accepts on `err < options_.dynatol.f`.
The test is **absolute**. 1e-9 is **0.54 ULP** of the scale `AU_COE` carries. So:

> ⚠⚠⚠ **THE CONVERGENCE WALL WAS BELOW THE DOUBLE-PRECISION FLOOR FROM T = 120 UPWARD, AND
> T = 120 AND T = 140 PASSED ON ROUNDING LUCK.** The "cliff" between 140 and 160 is which side of
> half an ULP the rounding happened to land, and has nothing to do with the horizon, the guess,
> or the economics.

This is the §1.-73 absolute-tolerance lesson for the third time (after the unreachable 1e-12 and
§1.-80's phantom 1.171e-02), and the first time it has been caught by **measuring the offending
equation's own scale** rather than by inferring from what failed.

The staged attribution, one change at a time (§1.-78's lesson), at T = 160:

| configuration (cumulative) | conv 2T | abs residual | wall | rel residual | iter |
|---|---|---|---|---|---|
| §1.-80 settings (typed 1e-9) | **false** | 1.863e-09 | 1.000e-09 | 1.3e-14 | 201 |
| + derived scale-aware wall | **true** | 1.863e-09 | 1.490e-08 | 1.3e-14 | 10 |
| + continuous continuation | true | 1.863e-09 | 1.490e-08 | 2.1e-14 | 8 |
| + MCE-own auxiliary init | true | 1.863e-09 | 1.490e-08 | 1.3e-14 | 8 |
| + terminal PE (model-wide fixed point) | true | 7.451e-09 | 5.960e-08 | 2.0e-14 | 7 |

**Row 2 changes nothing about the model — only the wall the same residual is judged against.**
The absolute residual is unchanged, which is the control the design required: the derived wall did
not stop Newton early, it stopped judging a floor-level residual as a failure. (It could not have
stopped Newton early: convergence is quadratic, the measured trace running
3.195 → 3.32e-4 → 2.33e-10, so a wall between two successive iterates is a five-order-of-magnitude
target.)

### The wall that replaces it

`pf_solve_twin` sets `dynatol.f = max(1e-9, 8·eps(scale))` with `scale` **read off the guess
path** — the model's own units, never typed. The 8 is a stated safety factor and is *not* what
does the work. **The correctness assertion is the RELATIVE residual**, worst over every equation
and period, each divided by the scale of the variables its own equation contains (read from the
compiled model's sparse Jacobian structure). Achieved 1.7e-14 against a 1e-10 wall; the negative
control — the identical solve stopped at three Newton iterations — returns 6.3e-03 and the wall
fires. An absolute wall on this model is not a correctness test; a relative one is.

## 2. THREE HARNESS DEFECTS FOUND WHILE LOOKING, EACH RECORDED RATHER THAN QUIETLY FIXED

1. ⚠ **§1.-80's horizon continuation padded with a column that was never solved.** `sim1.m`
   writes only `endogenousvariables(:, maximum_lag+(1:periods))` — the terminal column of a
   converged solve is still whatever the caller put there, which for the twin is the *launch
   level*. Measured cliff between the last solved column and the pad: worst |log ratio| **3.7243**
   (on `AU_U`, a −97.6 % step) in a model written entirely in `diff(log(·))`.
   ⚠ **And §1.-80's conclusion was still right.** With a continuous growth-continued guess, with
   §1.-80's pad, and with a flat guess, the T = 160 solve stops at the *same* 1.863e-09 floor.
   "The obstacle is not where Newton starts" **survives**; only the code that tested it does not.
2. ⚠⚠ **The variable map is not a bijection in the direction nobody checked.** §1.-80 reported
   the 41 backward endogenous the transform deletes. The other direction: the MCE model declares
   **49 of its own, of which only 10 are PE states** — Dynare numbers auxiliaries by equation
   index and the transform adds ten equations, so `AUX_DIFF_106` and `AUX_DIFF_102` can be the
   same object under different names. **39 variables were entering every Phase-2 solve with no
   initial condition at all**, and of the 6 auxiliaries that *do* share a name, **3 had a
   different value** under the MCE model's own definition. Fixed by reconstructing every
   auxiliary from `+<fname>/dynamic_set_auxiliary_series.m` rather than matching names. This is
   the third instance of §1.-80's own harness defect #3.
3. ⚠ **Dynare 7 runs a homotopy loop by default** whose base scenario is `oo_.steady_state`
   repeated — an object the twin does not have. Only iteration 1 is an honest attempt.
   `options_.no_homotopy = true` everywhere, so a failure is a failure.

## 3. THE TERMINAL CONDITION IS REAL, IS NOW DERIVED, AND WAS NEVER THE BLOCKER

`PE* = ec·g/(1−(1−ec)β)` with **g measured from each host's own target drift** on the no-shock
baseline (§1.-70's pinning doctrine applied to a boundary condition). Under §1.-80's `PE = 0`
every one of the ten states is dragged toward zero by its terminal quarter — for consumption,
1.715e-04 against a stationary 1.182e-03.

Two things had to be got right and both were got wrong first, so both are recorded:

* ⚠⚠ **One pass is not a derivation.** g is measured on a path that was itself solved under a
  terminal condition. The map is a **contraction of modulus ≈ 0.56** — moves 1.01, 0.31, 0.17,
  0.089, 0.049, 0.027, 0.015, 0.0087, … — so one pass lands nowhere near the fixed point (the
  wage host's PE* moves from 1.13e-2 to 1.72e-2). Iterated to 1e-4 in 16–17 iterations, and the
  whole sequence is printed so a non-converging case would be visible.
* ⚠⚠ **The terminal condition is a property of the MODEL, not of the truncation point.** Derived
  *per run* — a separate fixed point for the T and the 2T solve — it takes g from each run's own
  last 20 quarters, so the two horizons get different terminal conditions and the harness *adds*
  to the horizon dependence it is supposed to be measuring. Measured: LEG C went from 4.977e-03
  to **5.054e-02**, a factor of ten the wrong way. Derived once, at the longest reachable
  horizon, and held fixed everywhere: 8.934e-03.

⚠ Note what that means about LEG C as an instrument: **a constant-zero terminal condition is
horizon-independent by construction and therefore flatters LEG C.** LEG C detects horizon
dependence; it cannot tell a right terminal condition from a wrong one, and the lowest LEG C
number is not the best terminal condition.

## 4. ⚠⚠⚠ WHAT IS ACTUALLY BLOCKING §6.2, AND IT IS THE dd FORM ITSELF

LEG C, T = 80 vs 160 over the reported 40-quarter window: **8.934e-03** against a 1e-3 wall.
**Where** the two horizons disagree is the evidence about **why**:

```
Q5 1.37e-04   Q10 3.04e-04   Q15 4.96e-04   Q20 7.10e-04
Q25 9.43e-04  Q30 1.19e-03   Q35 1.46e-03   Q40 1.75e-03
```

Monotone and growing steadily **from the first quarters**. A terminal wedge decays *backward* at
(1−ec)β and would be concentrated late. This profile is the truncation of the **forward sums
themselves**: at `AU_G`'s ec = 0.0284 the sum needs ~141 quarters to decay to 1e-3, so a T = 80
solve still carries weight at Q5 that a T = 160 solve does not. That is ITEM 1.2 of the session
prompt, measured — *the required horizon and the usable horizon are almost the same number.*

The horizon ladder (LEG C restated per the pre-registered rule — restated, **not widened**):

| T | max\|IRF − IRF₁₆₀\| | step | relative to peak |
|---|---|---|---|
| 40 | 4.629e-02 | 4.271e-02 | 2.353e-01 |
| 60 | 3.577e-03 | 5.329e-03 | 1.819e-02 |
| 80 | 1.751e-03 | 5.277e-04 | 8.904e-03 |
| 100 | 1.224e-03 | 8.206e-04 | 6.221e-03 |
| 120 | 4.030e-04 | 3.379e-04 | 2.049e-03 |
| 140 | 6.511e-05 | 6.511e-05 | **3.310e-04** |
| 160 | 0 | — | 0 |

The convergence is strong — 23.5 % at T = 40 down to 0.033 % at T = 140, and **T = 140 vs T = 160
is inside the 1e-3 wall**. But the steps are **not monotone** (5.28e-4 at 60→80, then 8.21e-4 at
80→100), and the pre-registered rule requires monotone *and* geometric. **So LEG C fails on both
its original form and its restatement, and the forward numbers stay unusable.** The wall is not
widened to fit; that was forbidden in advance.

### The cross-check against ECB-MC, which is what explains it

`references/ecb-mc.pdf` (wp3119), read not assumed:

* **Production's REGIME==1 recursion is bit-identical to the transform** — `au_pac.mod:2125`,
  `:2157`, `:2205`, `:2224`, `:2235`, `:2393` all read
  `PE = (1−b0)·beta_pac·PE(+1) + b0·(target − target(-1))`. `build_joint_mce.m` is a **faithful
  port and is not at fault** `[stated]`.
* **ECB-MC's shipped simulation engine is BACKWARD**, "specific Dynare solution routines for
  backward-looking models" (p. 16) `[stated]`. Model-consistent simulation is a one-sentence
  capability aside (p. 15), never run in the paper; Appendix E ships **0 forward leads**. Its
  IRFs are reported "as percentage deviations from the **steady state**".
* **ECB-MC's growth-neutrality correction loads the trending target ONLY AT LAG**, so the
  present-value operator `(I−βΦ)⁻¹` runs on a **bounded gap by construction**
  ([[reference_ecbmc_appendixe_no_leads]]).
* **The paper prescribes no terminal condition, horizon, or tolerance for a forward PAC solve**
  `[assumed-absent]` — there is no ECB-MC source tree in the repo, so nothing there answers this.

Put together:

> ⚠⚠⚠ **PRODUCTION AND ECB-MC NEVER MEET THIS PROBLEM BECAUSE THE OBJECT INSIDE THEIR PAC FORWARD
> SUM IS STATIONARY.** Production is in gap space, so `Δc_hat` is mean-zero, the sum converges to
> zero, and `PE_{T+1} = 0` is *correct*. ECB-MC reaches the same place by a different route — the
> growth-neutrality correction strips the trend so the PV operator runs on a bounded gap. **The
> twin is in dd/LEVELS and has neither device, so a drifting object sits inside the sum.** Every
> consequence measured this session — the nonzero PE*, the slow fixed point, the 141-quarter sum,
> LEG C's horizon dependence — follows from that one difference. It is the forward-side face of
> §1.-72's "no balanced growth path".

### And the decisive measurement: there is no asymptotic drift to pin to

`PE* = ec·g/(1−(1−ec)β)` presumes the target *has* an asymptotic drift `g`. Mean `ΔTARGET` over
four disjoint 20-quarter windows of the 2T no-shock path:

| host | Q21–40 | Q61–80 | Q101–120 | Q139–158 | spread/\|mean\| |
|---|---|---|---|---|---|
| `AU_HH_COR` | 1.431e-03 | 7.873e-04 | 1.282e-03 | 2.259e-03 | **1.02** |
| `AU_IB_M` | 9.961e-03 | 9.961e-03 | 9.961e-03 | 9.961e-03 | 0.00 |
| `AU_IB_NM` | −1.187e-04 | −2.818e-05 | −6.659e-05 | −1.272e-04 | **1.16** |
| `AU_IH` | −2.327e-04 | −5.557e-05 | −1.329e-04 | −2.527e-04 | **1.17** |
| `AU_N` | −1.368e-05 | 7.591e-06 | 1.724e-04 | 3.529e-04 | **2.82** |
| `AU_PQ` | 2.266e-02 | 2.559e-02 | 3.326e-02 | 4.113e-02 | 0.60 |
| `AU_W` | 2.393e-02 | 2.734e-02 | 3.426e-02 | 4.096e-02 | 0.54 |
| `AU_X` | −5.008e-04 | −2.361e-04 | −2.371e-04 | −4.877e-04 | 0.72 |
| `AU_M` | 2.042e-03 | 1.390e-03 | 2.253e-03 | 3.880e-03 | **1.04** |
| `AU_G` | 1.704e-03 | 1.341e-03 | 1.818e-03 | 2.453e-03 | 0.61 |

**Nine of ten hosts have a drift that moves by more than half its own mean across the horizon,
and four move by more than 100 %.** The single exception, `AU_IB_M` at exactly 0.00, is the one
host that ships a SIMPLE `kind = dl` target (`sigma_ibm` = 0, §1.-72) — its target is a pure
deterministic drift and it is therefore the control that shows the measurement can return zero.

⚠ Note also `AU_PQ` and `AU_W`: 2.27 %/q → 4.11 %/q and 2.39 %/q → 4.10 %/q. **The twin's nominal
targets ACCELERATE over the long baseline** — ~16 %/yr by Q158 — which is a long-horizon
degeneracy of the same family as the demand-share drift that sets `T_valid` = 168, and is worth
naming separately.

> **A spread of order one means the target has no asymptotic drift, so no constant terminal
> condition is correct.** That is §1.-72's "no balanced growth path" seen from the forward side,
> and it is what closes the question ITEM 1 was asked to open.

⚠ **And the obvious algebraic escape does not work — do not re-chase it.** Splitting the sum as
`ec·Σaʲg + ec·Σaʲ(ΔTARGET−g)` and pinning the recursion's terminal value to zero is *exactly*
what pinning it to PE* already does; the two are the same solve. What is left is the tail of the
**deviation** term, and the table above is the measurement that the deviation does not return to
zero. The fix has to be the BGP, not the boundary condition.

## 5. WHERE THIS LEAVES THE SCOPING ITEMS

* **§6.2 (twin-PF vs ll R1/R2), §6.3 (E2/E3), the PF half of §6.5 — still blocked**, but the block
  is now characterised and attributed. It is **not** the terminal condition, **not** the guess,
  **not** the solver, and **not** the transform. It is that a forward PAC model needs its targets
  to have a well-defined asymptotic drift and the twin's do not.
* **The debt moves to ITEM 3, and ITEM 3 is now the only way out** rather than one of two. Extend
  `T_valid` by giving the twin the stock–flow closures that would make its long run a growth path
  — the I/K closure (§1.-77) is the named one. The arithmetic is unforgiving: a parity exercise
  needs T ≈ 140 for a 40-quarter window, `T_valid` = 168, so there is ~28 quarters of headroom on
  a quantity that is itself measured and moving.
* **The reference point, unchanged and still not a result**: consumption on a 100bp tightening,
  backward −0.5246 % @Q26 against forward −0.1960 % @Q19, ratio 0.374. R6: a PF path certifies
  existence only, never uniqueness.

## 6. STANDING ITEM FOR THE PRINCIPAL, untouched

`au_pac.mod:2489`'s comment still contradicts its own equation at `:2147` (`ib_hat` keys off
capital-inclusive `ln_QN_nm_cyc`, not `ln_Leff_cyc`; long-run user-cost elasticity 0.8255 rather
than `sigma_nm` = 0.5366, a 53.8 % amplification). Flagged since §1.-77. Production untouched.

## 7. ⚠ A NAMED DEBT THIS SESSION CREATED THE EVIDENCE FOR

`AU_COE` carries a scale of **1.516e+07** — twenty times the demand identity's 7e5 — in a Newton
vector that also carries PAC auxiliaries at ~1e-4. `dd_twin/README.md` already states the doctrine
("carry a big stock in $bn, not $m, and it is not cosmetic") for the capital stocks; the same
argument applies to this flow and has not been applied. It is why the absolute wall was
unreachable at all. The relative-residual test makes the twin robust to it, so this is a
**hygiene** debt, not a blocker — but it should be named, because the next absolute tolerance
anyone writes will hit it again.
