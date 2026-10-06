# DESIGN II ratification package — the composite PAC target on the real consumption companion

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Executes **Step 1 of `research/sessions_archive/NEXT_SESSION_dd_twin_build.md`** (consumption pilot, part 2),
which is the evidence package for **standing checkpoint 1** — belief-layer design ratification
(scoping doc §5, register §1.-68/-69/-70). Production (`dynare/au_pac.mod`, its gates, pins and
the RDP) is **untouched**; everything below lives under `dd_twin/`, and the only thing this work
does to `dynare/` is *read* `au_pac.mod` for the frozen literals.

**Recommendation to the principal: ratify Design II.** It is not merely feasible on the real
23-state companion — it reproduces *both* existing AUSPAC encodings of the consumption
expectation, bit for bit, while adding the native growth-neutrality treatment the ll form lacks.

---

## 1. What was asked and what was built

| Step-1 ask | delivered | artefact |
|---|---|---|
| Port the production 23-equation `var_model` esat, parameters verbatim, add the I(1) trend as a companion member | done | `dd_twin/blocks/consumption_design2.mod` |
| Declare `pac_target_info(pac_consumption)`: kind-dd trend + kind-ll gap components | done | same file, `pac_target_info(pac_c)` |
| Per-component h-vectors and GN finite | PASS | `dd_twin/blocks/consumption_design2_mint.txt` WALL A |
| Reconciliation vs the frozen `h_pac_c_*` literals | PASS, **bit level, 24/24** | same, WALL B; gate WALL 5 |
| Re-estimate the host by `pac.estimate.nls` (seeded) | done, on the estimable block | `dd_twin/blocks/consumption.{mod,m}` |
| Re-run `run_pilot.m` end to end | PASS | `dd_twin/gates/pilot_gate_report.txt` |
| Extend `gates/pilot_gate.m` with (i) and (ii) | done, WALL 4 and WALL 5 | same |
| Resolve §5(iii): how the I(1) trend enters a `var_model` companion | done, 4 idioms measured | `dd_twin/probes/trend_entry_probe_report.txt` |
| Kill criterion: reproducible failure of the composite machinery with no workaround | **NOT TRIPPED** | — |

**Two files, two questions.** The step needed both and neither substitutes for the other:

- **`blocks/consumption_design2.mod` — the MINT unit.** The composite target on the *real*
  production companion, every parameter copied verbatim from `dynare/aux/aux_consumption.mod`.
  Its 23 gap states are model-internal belief-VAR states, so they are **not observable**; no NLS
  host estimation and no baseline replication is possible against them until the blocks that
  produce them migrate. This is the file the reconciliation runs on.
- **`blocks/consumption.mod` — the ESTIMABLE unit.** The composite target on states the twin's
  data bridge actually carries, so `dyn_ols` → `sur` → `pac.estimate.nls` → `cherrypick` →
  `aggregate` → inversion → backward simulation is exercised **on a composite target end to
  end**. This is the file the replication wall runs on.

---

## 2. The headline result: Design II is a strict superset of both existing encodings

The mint on the production companion returns two component vectors from one `hVectors` call each,
over the same companion matrix, differing only in `kind` and in which state the target points at.

**Component 2 (`c_hat`, kind ll) reproduces the frozen production vector exactly.**
All **24 of 24** `h_pac_c_*` literals in `au_pac.mod` are matched — a bijection, not a
subset — with worst absolute difference **4.716e-17** (double round-off; the wall is 1e-12):

| coefficient | Design II component2 | frozen `au_pac.mod` | abs diff |
|---|---|---|---|
| `h_pac_c_var_yh_ratio_hat_lag_1` | +0.1129662637657012 | +0.1129662637657012 | 0.000e+00 |
| `h_pac_c_var_tau_PAYG_gap_lag_1` | −0.0372160066937631 | −0.0372160066937631 | 4.163e-17 |
| `h_pac_c_var_yhat_nm_lag_1` | +0.0163439845261991 | +0.0163439845261991 | 4.510e-17 |
| `h_pac_c_var_i_gap_lag_1` | −0.0020213363799273 | −0.0020213363799273 | 1.821e-17 |
| `h_pac_c_var_pi_au_gap_lag_1` | +0.0006292627005450 | +0.0006292627005450 | 4.716e-17 |
| `h_pac_c_constant` | +0.0000146168832613 | +0.0000146168832613 | 2.439e-17 |
| …18 further coefficients | | | ≤ 4.5e-17 |

The four coefficients in the first four rows are exactly the gap-transmission content register
§1.-69 identified as the thing a pure-dd target **drops**, and whose loss was measured on
2026-06-21 to mute consumption's forward monetary channel. **Design II keeps it, unchanged, to
the last bit.** That is the decisive fact for checkpoint 1.

**Component 1 (`c_star`, kind dd) reproduces the existing dd mint exactly.**
h = **+0.9181182187881258** on `c_star(-1)`, zero on all 24 other states, with growth-neutrality
correction **+0.0718817812118743**. Those are the §1.-69 probe-2 **leg B** numbers (0.9181 /
0.0719) — minted there from a `trend_component_model`, here from a `var_model` composite. See
§4 for the shape caveat that comes with them.

**Why this is not a coincidence, and why it will hold for the other five blocks.**
`pac-tools/hVectors.m` computes h from `(ec speed, ar lags, discount)`, the companion matrix,
`kind`, and the target's position in the companion. Adding the trend leaves the gap block of the
companion matrix untouched (the trend loads no gap and no gap loads the trend), so the block is
block-diagonal and the ll component's h on the gap states is *the same computation production
already ran*. Design II does not approximate the frozen vector; it **is** the frozen vector, plus
a second component.

**The growth-neutrality scalar is a companion-independent object.** `hVectors.m:73-76` computes
it from `{ec speed, ar lag, discount}` alone. Measured four times this session at 0.05534 across
four different trend idioms on the same toy, and at 0.0718817812118743 on the production
`{b0_c = 0.2006, b1_c = 0.0100, beta_pac = 0.98}`. The `aux_consumption_dd.mod` header's claim
that GN "depends only on companion + unit-root structure" is **wrong on the companion half** —
it depends on neither.

---

## 3. What stays outside the declared target, and why

Partial adoption is legitimate (scoping doc §5, open issue (ii)). What is inside and outside:

- **INSIDE** — `c_star` (the I(1) permanent-income trend, kind dd) and `c_hat` (the production
  stationary belief target, kind ll). `c_hat` is itself the companion's aggregator of the gap
  content: `a_c_i·i_gap`, `a_c_pi·pi_au_gap`, `a_c_yh·yh_ratio_hat`, `a_c_PAYG·tau_PAYG_gap`
  (equation `var_c`, verbatim). So the whole gap-transmission structure is inside the target
  *through* `c_hat` — no gap state had to be promoted to a component of its own.
- **OUTSIDE, kept in the host** — `b2_c·i_gap(-1)` and `b3_c·yhat_au`, exactly as in production.
  These are host-side cyclical regressors, not target content, and moving them would change the
  estimated object.
- **OUTSIDE, and it stays outside** — the non-member `c_hat` legs, the documented wealth/income
  seam. Live `c_hat` in `au_pac.mod` loads `beta_cl·(wt_H_real_gap − yh_inc_agg)` and a
  potential-output income base, and **the companion cannot carry either**: it is a gap-space
  belief VAR with no potential-output state. That is the §1.-55 adjudication — the companion's
  own current-income loading is deliberately held at zero and must *not* be synced to the live
  `a_c_y`, because the two are different objects (live's income base is a de-drifted potential-
  output construct; the companion aggregates output *gaps*). `wt_H_real_gap` is likewise a pure
  sink here — no companion equation reads it, which is why syncing it on 2026-08-18 left
  `h_pac_c` bit-identical. Design II changes nothing about that seam in
  either direction. Check J records it as EXPECTED in `zero_loaded_verdicts.txt`; that verdict
  carries over to the twin unchanged.

**Insulation survives by construction.** The `var_model` block is a separately declared law, not
the realised live dynamics — which is exactly what "insulated" means today. Design II moves the
mint from offline to build time; it does not open the companion to the live model.

---

## 4. §5(iii) resolved: how the I(1) trend enters a `var_model` companion — and one caveat

The scoping doc named the `{c_star, c_bel}` cointegrated pair as the candidate answer. Four
idioms were built and minted on one toy (`dd_twin/probes/`, all four compile, initialize and mint):

| variant | companion member | kind | dd h vector | GN |
|---|---|---|---|---|
| A | `diff(c_star)`, AR(0.3) | dd | +0.0783 on the **growth** state | 0.0553354513175108 |
| B | `{c_star, c_bel}` pair | dd | identically zero | 0.0553354513175108 |
| C | `c_star` level, RW | dd | +0.8447 on the **level** `c_star(-1)` | 0.0553354513175108 |
| D | `c_star` level, RW | dl | identically zero | 0.0553354513175108 |

**The candidate is refuted.** Variant B mints, but the trend reaches the companion only through
its white-noise difference, so E[Δc_star] = 0 and the dd component carries **no forward content
at all**. The pair is a `trend_component_model` idiom; moved into a `var_model` it adds nothing a
bare differenced state does not already give. The old R0 blow-up on trending states did **not**
recur in any variant — the companion did not misbehave.

**A and D are the coherent pairings; C is the wrong cell of the table.** `hVectors.m:60-64` gives
the FRB/US taxonomy the formulas implement: `dd` = the target appears in **first difference** as
a dependent variable in the auxiliary model; `dl` = **in level**; `ll` = the target is stationary.
A and D are internally consistent, and B and D correctly return zero forward content for a
random-walk target (an RW has no forecastable growth — all its trend content belongs in GN×growth,
which is precisely what GN is for). Variant C declares a level member `dd` and gets an h that
multiplies a **log level**.

**⚠ The caveat, stated plainly for the principal.** `blocks/consumption_design2.mod` ships
variant C *deliberately*, because that is the idiom which reproduces `aux_consumption_dd.mod`'s
existing mint exactly (0.9181 / 0.0719) and this file's job is reconciliation. It is safe there:
that file is a mint unit and is never cherrypicked into a simulation model. It is **not** safe in
an estimable block, and this was measured, not inferred — the first estimable build used variant C
and the host NLS degenerated (`au_hh_cor_pac_L1 = 1.0406`, R² = −1.10) because a ~0.9 loading on a
log level around 11.5 was sitting in an equation whose left-hand side is a quarterly growth rate
of about 0.005. `blocks/consumption.mod` therefore ships variant A, and after the switch the
estimates are sane (§5).

Nothing in production consumes leg B's h-vector — production's consumption expectation is the
frozen **ll** vector and its growth neutrality enters as `kappa_c_gn` — so this is a twin design
finding, **not a production defect**. It does mean the leg-B 0.9181 quoted in register §1.-69
should be read as "the C-idiom mint", not as a forward-growth loading. Flagged rather than acted
on: nothing under `dynare/` is in scope this session.

---

## 5. The estimable pilot: composite target through the whole workflow

`blocks/consumption.mod`, composite target `AU_HH_TARGET = AU_HH_OCOR_L + a_c_i·AU_I_GAP`:

- **kind-dd component** `AU_HH_OCOR_L` — the trending O-target (log level), companion member in
  growth form (`diff(AU_HH_OCOR_L)` AR(1) with drift), idiom A.
- **kind-ll component** `AU_I_GAP` — the real cash-rate gap, percent/quarter, built in
  `data/build_dbase.m` with a **visible /4** bridge from the per-annum cash rate. Same object
  class as production's `i_gap`, the state the frozen vector loads at −0.00202: this is
  consumption's forward monetary channel, in the estimable pilot, as a real observable.
- **target weight imposed** at production's `a_c_i = −0.011455847255369929` verbatim (coefficient
  policy: impose targets, estimate speeds, disclose calibrations). `a_c_i` is per percent/quarter
  and delivers a log deviation, so it is itself the unit-class bridge — which is why `AU_I_GAP`
  must arrive in percent/quarter.

Estimates (RNG seeded 20260820, `blocks/consumption_block_report.txt`):

| object | estimate | comparator | reading |
|---|---|---|---|
| `au_consumption_tar_const` (dyn_ols) | 5.0219521294 | — | unchanged from part 1 |
| `au_hh_ocor_drift` (sur) | +0.0066616906 | — | ≈0.67 %/q trend growth |
| `au_hh_ocor_ar_L1` (sur) | +0.1334608896 | — | mild growth momentum |
| `au_i_gap_ar_L1` (sur) | +0.5098914357 | belief `a1_i` = 0.93 | **comparator, not a wall** — different object (ex-post real rate on data vs the belief-VAR nominal gap state) and a different sample; disclosed, not tuned |
| `au_ecm_pac_consumption` (nls) | +0.1404524284 | `b0_c` = 0.2006 | same order, different object (EC onto a trending O-target vs onto the stationary `c_hat` gap — scoping doc §7) |
| `au_hh_cor_pac_L1` (nls) | −0.0744590780 | `b1_c` = 0.0100 | both ≈0, as in part 1 |

The unrolled expectation has the right **shape** — it loads growth and gap states, never log
levels:

```
pe_ocor  = h1_const + h1_AUX_DIFF·diff(AU_HH_OCOR_L(-1)) + h1_igap·AU_I_GAP(-1)
pe_i_gap = h2_const + h2_AUX_DIFF·diff(AU_HH_OCOR_L(-1)) + h2_igap·AU_I_GAP(-1)
host    += pe_ocor + GN·diff(AU_HH_OCOR_L(-1)) + a_c_i·pe_i_gap
```

`cherrypick` and `aggregate` handled the composite target with no special casing: the two `pe_*`
auxiliaries and the target's nonstationary part `AU_HH_TARGET_ns` all came through, and the joint
model's host equation carries `pe_ocor + GN·diff(...) + a_c_i·pe_i_gap`.

---

## 6. Gate state

`dd_twin/gates/pilot_gate_report.txt` — **PILOT GATE: ALL PASS**, five walls, self-dated:

| wall | claim | measured |
|---|---|---|
| 1 | baseline replication (invert residuals → re-simulate → reproduce observations) | worst **1.776e-15** on `AU_YER`; `AU_HH_COR` and `AU_HH_OCOR_L` exactly 0 (wall 1e-6) |
| 2 | the GDP-split identity residual inverts to machine zero | **0.000e+00** |
| 3 | the zero-residual counterfactual is finite **and moves** | finite; max\|Δlog vs data\| **1.457e-02** (must exceed 1e-4) |
| 4 | Design II per-component mint finite, dd GN finite and nonzero | 25+25 h-params finite, GN 0.0718817812118743 |
| 5 | ll component ↔ frozen literals, **bijection** at bit level | 24/24 matched, worst 4.716e-17 (wall 1e-12) |

Two of these walls were rebuilt this session after they were found unable to fail:

- **WALL 3** previously asserted only finiteness. A simulator that silently echoed its input
  database would pass it — and would also pass WALL 1's machine-zero replication. It now requires
  the counterfactual to *move*.
- **The mint script's invariance checks** were vacuous on their first run: parameters were read
  through an anonymous handle `@(nm) M_.params(...)`, which captures `M_` **by value at
  creation**, so every post-re-mint read returned the pre-re-mint number and every "invariant"
  check passed trivially. Fixed with `dd_twin/pval.m` (reads the live global on every call), and
  the check replaced with one that provably bites: perturb `b0_c` → both components and GN must
  move (measured 1.69e-2, 4.38e-2, 0.0719→0.0550), restore → **bit-exact round trip, 0.000e+00**.

---

## 7. API findings (all measured this session, cite before designing the next block)

1. **A `pac_target_info` target equation may contain nothing but declared components.** With
   `transform_unary_ops`, `log(X)` becomes an `AUX_UOP` auxiliary, which is *not* the component
   `X`, and the preprocessor refuses: *"the model equation defining the 'target' of
   'pac_target_info(...)' contains a variable (AUX_UOP_15) that is not declared as a
   'component'"*. **Consequence for every remaining block: a composite-target block must carry
   its trend as a log-level VARIABLE, not take the log inside the target equation.** The host and
   the O-target's own structural equation are unaffected.
2. **`pac.print` crashes on a composite target** — `print_expectations.m:442` indexes
   `transformations{k,2}` on a one-column cell. It is not a blocker (the three `.inc` artefacts it
   exists to write are on disk before the crash), but it must be wrapped: unguarded, it took down
   a whole pilot run *after* the mint had succeeded and *before* any report token was written.
3. **With components declared there is no `pac_expectation_pac_<model>` variable.** The expectation
   expands inline as `Σ wᵢ·pe_<component>` with the weights taken from the target equation, and
   each `pe_*` is its own endogenous auxiliary. Anything that evaluated
   `pac_expectation_pac_consumption` (the part-1 gate did) must evaluate the per-component
   auxnames plus the target's `_ns` variable instead.
4. **`pac.update.expectation` handles composites** (it delegates to `pac.update.parameters`);
   `pac.initialize` must be re-run after any companion parameter changes, because
   `get_companion_matrix` rebuilds from `M_.params`.
5. Benign preprocessor warning on both new blocks: *"Parameter(s) … beta_pac not used in the
   model"* — the discount is referenced only by `pac_model`, which the preprocessor's usage
   accounting does not count. Production's `aux_consumption.mod` emits the same warning.

---

## 8. What this does and does not settle

**Settled.** Design II is feasible on the real 23-state companion; it preserves production's
forward transmission bit for bit; the growth-neutrality treatment is native and finite; the
composite target survives cherrypick, aggregate, inversion and backward simulation; §5(iii) is
answered with four measured idioms and the scoping doc's candidate is refuted; the kill criterion
is not tripped.

**Not settled, and not claimed.**
- **No parity evidence.** Nothing here compares a twin IRF to a certified ll IRF. That is Step 2,
  and it needs a policy-rate process in the twin. R6 discipline holds: nothing in `dd_twin/` is
  conformance evidence for production, or the reverse.
- **The estimable pilot is not the model.** Its companion carries two states against production's
  twenty-four, and its `AU_I_GAP` and `AU_H_Q_YER` are disclosed pilot-only constructions. Its
  estimates are workflow evidence, not calibration candidates.
- **Host estimation on the real companion remains impossible** until the blocks producing the gap
  states migrate — the states are model-internal by design. This is a sequencing fact, not a
  defect, and it is why the two-file split exists.
- **The dd-component shape caveat (§4)** is flagged, not resolved. It touches how register §1.-69's
  leg-B number should be read; it touches nothing in production.

**Checkpoint 2 (naming hybrid), incidental evidence.** The two files demonstrate the hybrid
working as recommended: ECB *workflow grammar* throughout (per-block `.mod`/`.m` pairs,
`rename=`-minted O-targets, `res_*` residuals, `.inc` identities, `pe_*` auxnames), with AUSPAC
*economic names* kept verbatim wherever the object is AUSPAC's (`pac_c`, `esat_consumption`,
`c_hat`, `yh_ratio_hat`, `tau_PAYG_gap`). Nothing in the composite-target machinery required a
rename. No decision is forced by this session.

## 9. Reproduce

```
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_pilot.m')"          # all five steps
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/run_design2_mint.m')"   # the mint alone
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('dd_twin/probes/run_trend_entry_probe.m')"
```

Judge by the report files' final tokens, never the exit code (§1.-66 teardown-segfault class):
`blocks/consumption_design2_mint.txt` → `DESIGN II MINT: ALL PASS`;
`blocks/consumption_block_report.txt` → `CONSUMPTION BLOCK: ESTIMATED`;
`gates/pilot_gate_report.txt` → `PILOT GATE: ALL PASS`;
`probes/trend_entry_probe_report.txt` → `TREND ENTRY PROBE: COMPLETE`.
The first two reports are self-dated; a run that dies before its token leaves the previous run's
complete report on disk looking like evidence, which happened once during this session.
