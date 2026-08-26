# FINDINGS — the SOLVER FLOOR (workflow `WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` §2.1, M1 / P1.5)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-25 -->
<!-- twin-mod-sha1: 6bedf259de8e10aab131498e7b8f3a2168f56c52 (VERIFIED at run time by the probe) -->

Instrument `dd_twin/probes/solver_floor_probe.m` (+ runner), report
`dd_twin/probes/solver_floor_probe_report.txt`, log `dd_twin/solver_floor.log`.
Token **`SOLVER FLOOR PROBE: MEASURED`**. 3 scans, 3 pre-registered predictions, 54 legs.

---

## §0 THE QUESTION, AND WHY THE WORKFLOW'S OWN PROBE DESIGN WAS IMPOSSIBLE

The workflow's new acceptance criterion is that **under an exact port the IRFs must agree to a
measured solver floor, not a 7 % band** — and it pre-registered a clause: *if the floor exceeds the
band, the solution concept and not the missing equations is binding, and the workflow re-scopes.*

⛔ **§2.1's specified instrument cannot be built.** It said *"construct the smallest closed
sub-system that PRODUCTION also solves standalone, and compare paths."* **Production is READ-ONLY
and NEVER RE-RUN** (§8 non-negotiable); the certificates were generated once at model-sha1
`81152876…`. There is no production-side run to compare against, for a sub-system or anything else.
**The design asked for something the project's own rules forbid.** Corrected here rather than
quietly worked around.

⭑⭑⭑ **AND THE RIGHT MEASUREMENT NEEDS NO PRODUCTION RUN, BECAUSE OF HOW THE CERTIFICATES WERE MADE**
`[stated]`, `standard_shocks_run.m:55-56`:

```
Y(iv,1) = dr.ghu*u;   for t = 2:T,  Y(iv,t) = dr.ghx*Y(sidx,t-1);  end
```

**Every certified path is a FIRST-ORDER decision-rule IRF — linear, and EXACTLY scale-invariant by
construction.** The twin's battery instead **differences two nonlinear `simul_backward_model` runs**
of a model written in levels and logs, launched from 2026Q1 rather than from a steady state the twin
**does not have** (§1.-80). Those are different solution concepts and they do not agree even for
identical equations.

⇒ **So the floor is measurable entirely inside the twin:** run the same shock at a ladder of sizes,
rescale every response to a common size, and measure how far the certified-size answer sits from the
**small-size (linear) limit**. **Production *is* that linear limit.**

## §1 THE READING — 3/3 SCANS PASS
| scan | result |
|---|---|
| **R1** production's paths are `dr.ghu*u` then `dr.ghx*Y(-1)` ⇒ **LINEAR** | TRUE |
| **R2** the twin's battery differences two `simul_backward_model` runs ⇒ **NONLINEAR** | TRUE |
| **R3** the battery already knows: multi-pass normalisation + step-down ladder, and records `eps_g` landing **4.5 % off at pass 2** | TRUE |

## §2 THE MEASUREMENT — 6 shocks × 9 legs, sizes ×1/16 … ×2 of certified

| | |
|---|---|
| legs measured | **54** |
| **MEDIAN floor** `|ln(certified ÷ linear-limit)|` | **0.00768** |
| 90th percentile | **0.03463** |
| **MAX** | **0.05800** |
| the certificate band `ln(1.07)` | **0.06766** |
| **legs individually exceeding the band** | **0 of 54** |

**Validity (P2):** the ladder **converges** — median successive-halving agreement at the small end is
`0.000513`, and the median floor is **15.0×** that. **The spread is curvature, not numerical noise.**
Two legs return a floor of **exactly 0.00000** — `eps_i`/policy_rate and `eps_s`/RER — because each
is the object its own shock is normalised on, so the normalisation is exact by construction. That is
an internal consistency check on the harness, and it passes.

## §3 ⭑⭑⭑ THE PATTERN, AND IT IS THE ACTIONABLE PART

**The floor is 3–6× larger on the PERMANENT shocks than on the transitory ones**, which is what
curvature predicts: a permanent shift moves the twin far from its launch point.

| shock | worst leg | floor | as a share of the band |
|---|---|---|---|
| `eps_i` | gdp | 0.0120 | 18 % |
| `eps_c` | gdp / cpi | 0.0072 | 11 % |
| `eps_s` | gdp | 0.0082 | 12 % |
| `eps_g` | unemployment_gap | 0.0155 | 23 % |
| ⚠ **`eps_tot_perm`** | gdp | **0.0495** | **73 %** |
| ⛔ **`eps_pibar_au`** | **unemployment_gap** | **0.0580** | **86 %** |

⛔⭑⭑⭑ **AND THIS LANDS ON EXACTLY THE LEGS THAT CARRY THE BIGGEST DEFECT CLUSTERS.**
`eps_tot_perm` holds **5** of the 25 DEFECTs and `eps_pibar_au` **3**. On those shocks a per-leg
floor near **0.05** against a band of **0.0677** leaves roughly **0.017 of headroom** — so **an exact
equation-for-equation port would have to land within about 1.7 %, not 7 %, to pass.**

⭑ **THE CONSEQUENCE FOR THE ACCEPTANCE TEST: the floor must be applied PER LEG, never as one
number.** A single median of 0.0077 would license a leg whose own floor is 0.058, and a single max of
0.058 would excuse 52 legs that deserve 0.008. Both are wrong in the direction that hides a gap.

## §4 THE VERDICT ON THE PRE-REGISTERED CLAUSE

| | prediction | result |
|---|---|---|
| **P1** | the twin is NOT scale-invariant | **TRUE** — every leg but the two normalisation identities moves with size |
| **P2** | the ladder converges at the small end | **TRUE** — 15.0× separation from the noise floor |
| **P3** | the **median** floor is below `ln(1.07)` | **TRUE** — 0.00768 vs 0.06766 |

✅ **THE FALSIFICATION CLAUSE IS NOT TRIGGERED. The workflow's §2 acceptance criterion SURVIVES:**
the solution concept alone does not prevent an exact port from landing inside the certificate band,
so **the residual IRF gap is the MODEL, not the solver.** Phase 2 proceeds.

⚠ **But the headroom is thin where it matters most, and that is a finding, not a footnote.** Had the
clause been evaluated on the *max* rather than the *median* — 0.058 against 0.0677, 86 % consumed —
it would have been a much closer call. The pre-registration named the median, and the median is what
is honoured; the max is reported beside it so nobody reads a comfortable headline off a tight number.

## §5 STATED LIMITS — this is a LOWER BOUND and is reported as one
1. **It does not measure the LINEARISATION POINT.** Production expands around a **steady state**; the
   twin launches from **2026Q1** and has no steady state (§1.-80). That difference is **not** in this
   number and could only be bounded by a twin that has a steady state — which the PF design refuses.
2. **It does not measure PF vs backward.** Both arms here are `simul_backward_model`, as the battery
   is. The PF solve is a **third** solution concept and is uncompared.
3. **The smallest rung is a PROXY for the linear limit, not the limit.** §3's convergence column is
   what makes that substitution checkable rather than assumed.
4. **Six shocks, nine legs.** `eps_wdr`, `eps_ustar`, `eps_pop_bar` and `eps_ibar_us` are unmeasured;
   the permanent-shock pattern predicts `eps_wdr` and `eps_pop_bar` sit at the high end.

## §6 STATE — nothing landed, nothing changed
No model file, no parameter. Twin still `6bedf259de8e`; `TOTALGAP` 99, DEFECT 25. New files: the two
probe scripts, the report, `dd_twin/solver_floor.log`, and this memo.
