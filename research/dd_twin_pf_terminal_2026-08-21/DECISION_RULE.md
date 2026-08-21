# PRE-REGISTERED DECISION RULE — why the MCE twin solves at T=80 and not at T=160

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a1f9f31c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**Written before `pf_phase3_probe` was run.** Standing discipline: *a test whose interpretation is
chosen after the result is not a test.* Nothing below is edited after the run — the outcome is
recorded in `FINDINGS.md` beside it.

## The question

`pf_phase2_probe` LEG C fails: the T = 80 perfect-foresight solve of `consumption_joint_mce`
converges (1.8 s) and the T = 160 solve does not. §1.-80 ruled out two explanations (the horizon
exceeding `T_valid`; the initial guess) and named the **terminal condition** as what is left. That
naming is `[inferred]`, not measured.

## What the harness actually does, read out of the Dynare 7.0 source (`[stated]`)

Three facts about `perfect_foresight_solver` bear directly on the candidates, and none of them was
in evidence when §1.-80 wrote its inference:

1. **`sim1.m:151` — `err = norm(res,'Inf')`, and `sim1.m:158` — `converged = err < options_.dynatol.f`.**
   The convergence test is the **absolute** ∞-norm of the stacked residual against 1e-9. The twin's
   demand identity is written on cvm levels ~1e5 at launch and grows ~0.85 %/q, so the achievable
   residual floor there grows with the horizon. This is the §1.-73 lesson pointed at a new object.
2. **The terminal column of `endo_simul` is never solved.** `sim1.m` writes only
   `endogenousvariables(:, maximum_lag+(1:periods))`; `lastperiods` is the boundary. So whatever
   the caller puts in the last column stays there — for the twin that is `Binit(:,end)`, the
   **launch level**, i.e. the T-solution's last column is NOT a continuation of the T-solution.
3. **Dynare 7 runs a homotopy loop by default** (`perfect_foresight_solver.m:150`) whose base
   scenario is `oo_.steady_state` repeated — an object the twin does not have. Only homotopy
   iteration 1 (share = 1) is an honest attempt; everything after it interpolates toward a
   non-solution. `options_.no_homotopy = true` makes failure clean and makes
   `oo_.deterministic_simulation.error` readable as the single attempt's final residual.

## The candidates, and the signature each must show

Each candidate must be distinguishable from every other **by the measurement, stated in advance**.

| # | candidate | pre-registered signature | if it fires |
|---|---|---|---|
| **A** | **Absolute-tolerance floor.** `dynatol.f` is absolute; at Q160 the level identities carry numbers ~2× their Q80 size, so the double-precision residual floor rises through the 1e-9 wall | Newton **stalls**: iterations reach `maxit`, final residual in **1e-9 … 1e-6**, max-residual equation is a **cvm-level identity**, and the residual **relative to that equation's own variable scale** is ≤ 1e-13 | not economics. The wall is mis-specified. Fix = a scale-aware convergence test, disclosed |
| **B** | **The continuation guess is discontinuous.** §1.-80 padded with `endo_simul(:,end)` — fact (2) above says that column is the launch level, not the Q80 level | measured directly: the level cliff `max\|log(g(:,T+2)/g(:,T+1))\|` is **O(0.5)** or larger; and the growth-continued guess converges at T=160 where §1.-80's continuation does not | §1.-80's "the obstacle is not where Newton starts" was tested with a defective continuation. **Restate, do not repeat** |
| **C** | **The terminal condition.** PE pinned to 0 at T+1 while the targets drift, so the true value is `ec·ĝ/(1−(1−ec)β)` | failure **gradual** in T (not a cliff); the max residual sits on a **PE equation or its host in the last quarters**; and — tested independently — PE at t = T under a converged T = 80 solve is far from its own analytic stationary value | the modelling step ITEM 1 names. Fix = terminal PE per host from measured drift |
| **D** | **The path leaves the model's domain.** Past the baseline's valid region a level goes non-positive inside a `log` | residual is **NaN or Inf**, or the guess/solution carries a non-positive argument of a `log` | the §1.-72/§1.-77 non-BGP problem binding at 160. Fix = ITEM 3, and nothing else is testable until then |
| **E** | **Jacobian conditioning / solver algorithm.** | a **cliff** in T with a finite, large (≫1e-6) residual, **and** an alternative `stack_solve_algo` converges where the default does not | solver setting, not economics |

## The reading, committed in advance

* residual is **NaN/Inf** anywhere in the ladder → **D**, and D is fixed first because nothing
  downstream of it is interpretable.
* the growth-continued guess **converges** at T = 160 where §1.-80's continuation does not → **B**,
  and §1.-80's ruling-out of the guess is **withdrawn in the register**, not quietly dropped.
* growth-continued guess still fails, residual stalls in 1e-9 … 1e-6 with **relative** residual
  ≤ 1e-13 → **A**.
* growth-continued guess still fails, residual ≫ 1e-6 and located on a **PE equation or host near
  the terminal** → **C**.
* growth-continued guess still fails, residual ≫ 1e-6, and an alternative `stack_solve_algo`
  converges → **E**.
* **more than one fires** → report all; fix in the order **B → A → D → C → E** (most mechanical
  first), **re-measuring after each**, so the attribution is not lost the way §1.-78 lost one.

## The one test that runs whichever way the ladder points

**Has PE converged by its own end at T = 80?** For each of the ten hosts, print `PE_t` at
t = 1, T/4, T/2, 3T/4, T against the analytic stationary value `PE* = ec·ĝ/(1−(1−ec)β)`, with
**ĝ measured from that host's own target drift on the no-shock baseline** — derived from the
model's own path, never typed (§1.-70's pinning doctrine).

Pre-registered reading: if `|PE_T − PE*| / |PE*|` is large, the zero terminal condition is binding
**inside the window a parity exercise would report**, and LEG C was never going to pass on the
reported numbers whatever the solver did. If `PE_t ≈ PE*` across the window, the terminal wedge is
confined to the last quarters and candidate C is weak regardless of what the ladder says.

⚠ This test is informative on its own and is **not** conditional on the ladder outcome. It is here
because ITEM 1.3 asked for it and because it is the only direct measurement of the object §1.-80
named.

## ADDENDUM, written after the ladder and BEFORE the LEG C re-run

The ladder settled the convergence question (candidate **A**, uniquely). Two things it
surfaced are new questions, and their readings are pre-registered here on the same terms.

**A1 — the terminal-condition fixed point.** `PE* = ec·ĝ/(1−(1−ec)β)` measures ĝ off a path
that was itself solved under a terminal condition, so one pass is not a derivation. Measured:
the map is a **contraction with modulus ≈ 0.56** — moves 1.01, 0.314, 0.165, 0.0888, 0.0491,
0.0274, 0.0154, 0.00866. Pre-registered reading: **run it to a fixed point (tol 1e-4 relative
to the size of the PE path) and report the whole sequence.** If the modulus were ≥ 1 the
construction would be refuted and the terminal condition would have to come from outside the
model; at 0.56 it is a legitimate fixed point and the only cost is iterations.

**A2 — LEG C's error profile is not terminal truncation, and that changes what the leg can
assert.** Measured |IRF(2T) − IRF(T)| across the reported window: Q5 1.65e-4, Q10 3.44e-4,
Q20 6.76e-4, Q30 9.91e-4, Q40 1.38e-3 — **monotone and roughly linear in q from the very first
quarters**, not concentrated at the far end. A terminal wedge decays backward at (1−ec)β and
would be concentrated late. This is the truncation of the **forward sums themselves**: at
AU_G's `ec` = 0.0284 the sum needs ~141 quarters to decay to 1e-3, so at Q5 a T = 80 solve
still carries ~2.6 % weight that a T = 160 solve does not. This is precisely the shape
ITEM 1.2 of the session prompt predicted — *the required horizon and the usable horizon are
almost the same number.*

Pre-registered, before the re-run:

1. First give each solve a terminal condition consistent with **its own** tail rather than
   with the no-shock baseline's — the shocked run's terminal PE must reflect the shock's own
   residual drift, or the truncation error is being imposed rather than measured. Re-run
   LEG C at T = 80 / 2T = 160.
2. **If LEG C then passes at 1e-3, it passes** and §6.2 becomes constructible.
3. **If it still fails, the leg's PREMISE is false and the leg is RESTATED, NOT WIDENED**
   (the standing rule, three times now: §1.-74's T4, §1.-76's T6, §1.-79's EH leg). The
   premise "the twin's forward sums have converged well inside `T_valid`" would be measured
   false. The restatement: a **horizon ladder** T ∈ {40, 60, 80, 100, 120, 140, 160} over one
   fixed 40-quarter reported window, asserting (i) `max|IRF(T) − IRF(160)|` decreases
   monotonically in T, (ii) it decays geometrically with ratio < 1, and (iii) the
   geometrically extrapolated T → ∞ residual is **DISCLOSED** and travels with every forward
   number thereafter. A ladder that is monotone and geometric is *stronger* evidence about
   horizon dependence than one T-vs-2T comparison; what it is not is a claim that the
   dependence is zero, and the twin has not earned that claim.
4. ⚠ **Widening 1e-3 to fit the measurement is forbidden.** If the ladder is not monotone or
   not geometric, LEG C FAILS and the forward numbers stay unusable — that is ITEM 3's debt
   (extend `T_valid`), not a wall to be tuned.

## Negative controls

* The **cliff measurement** on §1.-80's own continuation guess is a control on candidate B: if the
  cliff is ~0 the candidate is dead and the ladder result stands as §1.-80 wrote it.
* The **relative residual** is a control on candidate A: a relative residual of ~1e-13 with an
  absolute one of ~1e-8 is the signature of a wall in the wrong units; a relative residual of
  1e-3 is a genuine model disagreement and A is dead.
* The **PE stationary value** is computed two ways — the analytic `ec·ĝ/(1−(1−ec)β)` and the
  numerically summed `Σ ((1−ec)β)^k · ec · ΔTARGET_{t+k}` off the solved path. They must agree
  where the path is long enough for the sum to have converged; if they do not, the transform's
  arithmetic is wrong and everything above is moot.
