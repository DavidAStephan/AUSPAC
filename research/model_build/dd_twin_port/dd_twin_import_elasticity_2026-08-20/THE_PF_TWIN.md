# dd-twin §1.-80 — the PF twin: feasibility settled, forward expectations built, horizon unsettled

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a597b6f9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Principal-directed: *"do the PF twin"*. Production untouched — `au_pac.mod`, `dynare/pf/`,
`dynare/aux/` and `dynare/pins/CURRENT_IRF_PINS.txt` were all READ, none regenerated. R6 holds
throughout, and applies twice over to everything in Phase 2.

Reproduce (CWD = `dd_twin/model/`, called by name):
`pf_phase0_probe` · `pf_phase2_probe`.
⚠ MATLAB **segfaults at teardown** after a PF run (§1.-66). The exit code is not the verdict.

---

## Why this was the item

Scoping §6 lists five cutover exercises. Three of them — §6.2 (twin-PF vs ll R1/R2), §6.3 (E2
double shock, E3 forward guidance) and the PF half of §6.5 — have been blocked since §1.-76 on
one dependency: **the twin is backward-only and production's forward regimes have been perfect
foresight since §1.-66.**

---

## Phase 0 — the feasibility question, and the answer is yes

**`PF PHASE-0 PROBE: PASS`**

Two things about the twin could each have killed this outright:

1. **Production has a steady state and the twin does not.** `au_pac.mod` under `PFMODE=1` runs
   `steady;` and lets `perfect_foresight_setup` fill every column with it. Production is in gap
   space, so that steady state exists and is mostly zero. The twin is in dd/**levels** space with
   cvm series of order 1e5, and §1.-72 measured that it has **no balanced growth path at all**.
   There is nothing for `steady` to find.
2. **The twin has no leads.** `maximum_lead = 0` — every expectation is a frozen backward
   h-vector.

The second is what makes the probe decisive rather than merely encouraging, because it turns the
question into an exact claim:

> A perfect-foresight solve of a model with no leads **is** the backward recursion. Same square
> nonlinear system; with `maximum_lead = 0` the stacked Jacobian is block lower-triangular, so
> the PF solution is unique and equals what `simul_backward_model` computes period by period.

Solved both ways, same initial condition, same exogenous path:

| | |
|---|---|
| worst absolute \|PF − backward\| | **0.000e+00** |
| initial guess distance from the answer | **9e+09** × the wall |

The guess is deliberately flat at the launch value — seeding with the backward path would have
checked that the backward path satisfies the PF residuals and nothing about whether Newton can
find it. **The PF harness is validated on an answer that was already known, and without a steady
state.**

### Two traps paid for on the way

⚠ **§1.-66's "unknown-#1 blocker" was sitting in the twin too.** Production's PFMODE could not be
made to work until the line-1 `options: stochastic` directive was removed — and `build_joint.m`
has been writing exactly that into the twin's joint model since §1.-70.
`model/build_joint_pf.m` writes the PF variant, and LEG 1 asserts the two `.mod` files differ on
line 1 **and nowhere else**.

⚠⚠ **The §1.-73 absolute-tolerance lesson bit again, in a new place.** LEG 4 first came out at
1.171e-02 *relative* on `pe_pq_piw`. That was a solver-tolerance artefact wearing the costume of
a model disagreement: `dynare()` returns a **fresh** `options_`, so the 1e-9 that `twin_baseline`
and `pilot_gate` pin is gone after a recompile and the 1e-5 default is back — and `dynatol.f` is
**absolute**, while the twin's endogenous span cvm levels ~1e5 down to PAC auxiliaries ~1e-4 *in
one vector* (1e-10 relative on the first, 10% on the second). Pinned, it goes to zero.
**Rule: pin `dynatol` on every solve, not once per session.**

---

## Phase 2 — the forward-expectations twin

**`PF PHASE-2 PROBE: FAIL`** — and the failure is precise and located.

### The transform is generated, not hand-written

`model/build_joint_mce.m` **parses** all ten PAC hosts out of the compiled backward model by
their own shape and rewrites each to production's m=1 recursion (`au_pac.mod` REGIME==1, a closed
item — ported, not redesigned):

```
PE = (1 - ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))
```

replacing the entire backward expectation block — the `pe_*` component terms *and* the
growth-neutrality correction. `beta` is READ from `model_object.json`, never typed. Ten hosts,
2–5 expectation terms each; the EC parameter and target variable are identified per host, and the
build **errors** rather than shipping a host with no expectation, which would look like a working
model and be a different one.

| leg | result |
|---|---|
| **A** compiles with leads | **PASS** — `maximum_lead` 0 → 1, 126 endogenous |
| **B** solves from the twin's own history | **PASS** — 80 quarters, 1.8 s |
| **C** horizon insensitivity (production's G3, ported) | **FAIL** — the 2T solve does not converge |

⚠ The transform legitimately **deletes** variables: 41 backward endogenous are absent from the
MCE model, each a Dynare auxiliary whose only reader was a retired growth-neutrality term. They
are listed in the report rather than skipped — a variable vanishing from a model should never
happen silently.

### ⚠⚠⚠ LEG C is the headline

A forward solve on a model with no steady state is only meaningful **where the answer does not
depend on where it was truncated**. Since that is unestablished, §6.2's comparison against the
certified ll R1/R2 was deliberately **not attempted**.

**Two explanations were tested and ruled out**, recorded so the next pass does not repeat them:

- **(a) the horizon exceeding `T_valid`.** First tried at T=120 doubling to 240 — past
  `tot_parking`'s measured `T_valid` = 168. Moved inside it (80/160). Still fails.
- **(b) the initial guess.** A flat path is ~75% wrong at Q160 on a series growing 0.85%/q, so
  horizon continuation was added — the converged T solution, padded, seeds the 2T solve. Still
  fails. **The obstacle is not where Newton starts.**

**What is left is the terminal condition, and it is a modelling step, not a solver setting.** PE
is pinned to zero at T+1, but the twin's targets **drift**, so the true converged expectation is
`ec*g/(1-(1-ec)*beta)` for a target growing at g — not zero. At T=80 that is a small terminal
wedge; at 2T it has to propagate back through twice as many periods with nothing to anchor it.
**The twin needs a terminal condition derived from its own drift — the same object §1.-72's "no
balanced growth path" finding says it does not have.** That is the next session's first item, and
it is now precisely stated.

### What the forward regime changes — a reference point, not a result

consumption on a 100bp tightening: backward **−0.5246% @Q26**, forward **−0.1961% @Q19**, ratio
**0.374**. Read at one horizon with no evidence the answer is independent of it. Printed so the
next pass has something to compare against.

---

## Three harness defects of my own, recorded rather than quietly fixed

Each surfaced as a plausible-looking *model* failure and was none of the sort:

1. **Initial conditions built from the wrong set.** Measured: all 118 endogenous are in `init`
   (the inverted history builds every Dynare auxiliary), but `simul_backward_model` **returns only
   71** — it drops the AUX family. Sourcing initial conditions from the intersection left 47
   auxiliaries at zero (an `AUX_ENDO_LAG` of a cvm level is ~1e5), and the solver had no fixed
   point to find. The two roles must be sourced separately: initial conditions from `init`,
   comparison set from the backward output.
2. **A local function in a script** sees neither the script's workspace nor the Dynare globals.
   The report faithfully recorded that as a failure to converge, because that is what the harness
   saw.
3. **An `ismember` map assuming the MCE model was a superset** of the backward one — it is not,
   see the deleted auxiliaries above.

---

## Open

1. **The PF terminal condition** — NEW, and it now gates §6.2, §6.3 and the PF half of §6.5.
2. The NAIRU is not structural (§1.-79) — still the binding debt on WALL T6.
3. The rate channels are too weak (§1.-79).
4. The EH joint-expectation debt (`financial.m`).
5. The I/K stock–flow closure (§1.-77).
6. The STATE question.
7. ⚠ Still standing for the principal and untouched: `au_pac.mod:2489`'s comment contradicts its
   own equation at `:2147`.
