<!-- README_BUILD_HISTORY.md -- the build diary of auspac/ (2,025 lines, kept VERBATIM below since row DB6.4, 2026-10-07, register §1.-750); the manual is README.md. Check U reads the `LIVE §6.2 PIN` sentence in THIS file. -->
# auspac — AUSPAC's model: the dd-form model on the native Dynare ECB stack

> **THIS IS THE MODEL (2026-09-29).** AUSPAC has one model, and this folder holds it: the model of record since the cutover of
> 2026-09-26 (register §1.-614/-615), production-ready per `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`
> (Amendments 1–5). It was built as a twin of the ll model (folder `dd_twin/` until 2026-10-07, §1.-735) in `archive/`, which is now only the FROZEN
> feature reference (register §1.-695). Forecasting: `FORECASTING_MODE.md`; vintage update: `QUARTERLY_UPDATE_PROCEDURE.md`; scenarios
> in all three regimes: `scenario/README.md`. Text below that calls this model "AUSPAC" or the ll model "production" is the build
> history, kept as written.

> **Fresh clone?** `BOOTSTRAP.md` (this folder) is the verified from-clone recipe — one
> command, no gitignored inputs needed for AUSPAC battery (T1/§1.-233, CLEAN1-verified:
> 136 legs value-identical to the reference tree from a cold clone).

> ⚠⚠ **P49 TRAPS (§1.-137, 2026-08-24).** (1) **A single block driver is NOT a unit of re-run —
> the CHAIN is.** `blocks/consumption.m` is head-of-chain: it saves `data/dbase_updated.mat` from
> `dbase.mat`, and every later block driver reads and re-saves it. Running one driver alone drops
> the later blocks' series, and the symptom is `dseries::subsasgn: Can only assign dseries
> object` inside `auspac_baseline` — nowhere near the cause. Re-run `run_pilot.m`. (2) The
> consumption target is SPLIT: the mint's `AU_HH_TARGET` carries the BELIEF income weight
> (`au_c_tw_y`), the joint's live target (`AU_HH_TARGET_LIVE`, Zimic-renamed) carries the pv
> chain only (`au_c_tw_y_live`) — putting the belief weight in the live target blew up every
> shock (register §1.-137(2)). (3) `pilot_gate` WALL 6's `llblocks` row, `monetary_irf.m`,
> `phase_probe`, `brake_*` and `fragility_probe` read the consumption weight NAMES — they are
> consumers to update when the block's parameters change.
>
> ⚠ **P52 (§1.-141, 2026-08-24): the consumption target's INCOME OBJECT is `AU_HH_YPOT` =
> `exp(AU_YSTAR_L) − w_nm_g·AU_G` (private domestic potential income, production's live `c_hat`
> base in levels), read lagged — NOT real labour income `AU_HH_DIR`, which stays in the joint as
> an identity nothing targets. PARITY-2 WALL T4 was RESTATED to the new object (the T6 precedent).
> ⭐ **SP.D1 (R217, §1.-816, 2026-10-14): the `− w_nm_g·AU_G` term is GONE** [superseded above] — `AU_HH_YPOT` is potential
> output net of the foreign-owned mining share only; `w_nm_g` removed from the model (786 parameters).

Register §1.-68 (the ruling) / §1.-69 (Phase-0 probes + plan, see
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md`). [superseded 2026-09-26 by the cutover, §1.-614/-615] **The production ll model under
`archive/` — its gates, pins, and the RDP — stays authoritative and untouched until a
principal-adjudicated cutover on parity evidence. Nothing in this folder is gate evidence
for the production model.**

## Layout (canonical Zimic/ECB workflow)

- `data/build_dbase.m` — the dseries bridge (read-only over `data/manual_data_quarterly.csv`).
- `blocks/<block>.mod` + `<block>.m` — per-block estimation units
  (dyn_ols targets → sur companion pairs → pac.estimate.nls hosts, RNG seeded).
- `blocks/<block>_design2.mod` + `.m` — where a block's production belief companion is ported
  VERBATIM to mint the Design II composite target and reconcile it against the frozen
  `h_pac_*` literals. **Mint units, never cherrypicked.** They exist separately because a
  gap-space belief companion's states are model-internal, so no host estimation or baseline
  replication is possible against them until the blocks producing those states migrate.
- `parity/` — parity exercises against the certified ll answers, plus `auspac_baseline.m` (the
  shared inversion-then-forward-baseline setup) and `run_parity.m`. Both sides of every
  comparison are READ, never assumed: shock conventions and certified numbers are parsed out
  of `auspac/ported/CURRENT_IRF_PINS.txt` at run time.
- `pval.m` — read a compiled parameter from the LIVE global `M_`. Use it instead of an
  anonymous handle: `@(nm) M_.params(...)` captures `M_` **by value at creation** and silently
  turns any post-re-mint check into a vacuous one (measured 2026-08-20).
- `pval_block.m` — read an estimated parameter from a block's own report. Needed because
  `cherrypick` copies only tagged equations, so a block's **perceived companion law** never
  reaches the joint model: `au_i_gap_ar_L1`, `au_ib_m_o_drift` and their kin are absent from
  `M_` at simulation time. Both times this was hit it killed a parity script *after* its walls
  had been evaluated and *before* its token was written.
- `simulation/estimation/<block>/` — cherrypicked estimated equations (.inc, tracked:
  they carry the estimates the joint model and the parity record cite).
- `simulation/identities/` — hand-written identities (.inc).
- `model/build_joint.m` → `model/consumption_joint.mod` — the aggregate()d simulation model.
- `gates/` — AUSPAC walls. `pilot_gate.m` carries six: baseline replication (invert residuals on
  history → re-simulate → reproduce observations), the identity residual, the zero-residual
  counterfactual, the Design II per-component mint, the frozen-literal bijection, and the
  AUSPAC-side zero-loaded-channel guard. Report token is the verdict; reports (`*_report.txt`)
  are tracked and self-dated.
- `probes/` — design feasibility probes: `target_info_probe.mod` (the `pac_target_info`
  composite-target shape, register §1.-69 §5 Design II), `trend_entry_{coint,level,dl}.mod`
  + `run_trend_entry_probe.m` (how an I(1) trend enters a `var_model` companion — §5(iii),
  resolved at §1.-71), and `pac_host_{two,one}_difflog.mod` + `run_pac_host_probe.m` (the
  §1.-73 preprocessor abort and its compiling control — a one-line delta apart).
- `parity/govt_shock.m` — parity exercise 3, the first that tests AUSPAC's DEMAND MULTIPLIER
  rather than a rate or a relative price. Shock size derived from the government share at the
  launch point, never hardcoded.
- `run_pilot.m` — orchestrator: bridge → Design II mint → estimate → aggregate → gate.
  `run_design2_mint.m` and `gates/run_gate_only.m` run single legs.

## Conventions

- **CWD contract**: estimation runs with CWD = `blocks/`; the joint model and every gate run
  with CWD = `model/` (Dynare's json lookups are CWD-relative). Scripts are called BY NAME
  with the right folder on the path — never via `run()`, whose evalin execution breaks
  `mfilename`/`cd` anchoring (measured 2026-08-20).
- **Judge every run by its report file token, never the exit code or stdout** — MATLAB
  R2026a can segfault at teardown and truncate stdout after successful work (§1.-66;
  reproduced here on the target_info probe).
- Dynare build detritus (`+<name>/`, `<name>/`, `*.log`, `*.mat`) is gitignored; sources,
  cherrypicked `.inc`, the generated joint `.mod`, and `*.txt` evidence are tracked.
- Dynare 7.0 tag convention: the PAC-expectation equation/variable in cherrypicked output is
  `pac_expectation_pac_<model_name>` (5.5 materials say `<HOST>_PE` — stale). **This holds only
  for a SIMPLE target.** With `pac_target_info` components declared there is no such variable at
  all: the expectation expands inline as `Σ wᵢ·pe_<component>` (weights read off the target
  equation), each `pe_*` being its own endogenous auxiliary, alongside the target's
  `_ns` variable. Anything that evaluated `pac_expectation_pac_<model>` must switch.
- **Composite-target rules, all measured 2026-08-20** (register §1.-71, memo
  `research/model_build/dd_twin_port/dd_twin_consumption_p2_2026-08-20/DESIGN_II_RATIFICATION.md`):
  - the `target` equation may contain **nothing but declared components** — with
    `transform_unary_ops` a `log(X)` term is an `AUX_UOP` auxiliary, not the component `X`, and
    the preprocessor refuses. Carry the trend as a **log-level variable**;
  - pair `kind` with how the trend sits in the companion, per `pac-tools/hVectors.m:60-64`:
    differenced member → `dd`, level member → `dl`, stationary → `ll`. A level member declared
    `dd` mints an h that multiplies a log LEVEL and degenerates the host NLS;
  - `growth` is forbidden on a `kind ll` component; ≥1 component must be nonstationary;
    `pac_model` takes no `auxname` and no `growth` once components are declared; composite
    targets need a `var_model` auxiliary (`+pac/+update/parameters.m:82` errors on
    `trend_component_model`);
  - ⚠ **the host EC term must read the COMPOSITE TARGET VARIABLE, not
    `pac_target_nonstationary(...)`** — the §1.-71 convention was wrong on this and is corrected
    at §1.-74. `pac_target_nonstationary` resolves to the O-target ALONE, so with it the host
    error-corrects to the TREND and the kind-ll components reach it only through the forward
    expectation; production error-corrects to the FULL target. Restoring it multiplied AUSPAC's
    monetary transmission by ~8. What the grammar permits, measured:
    | host EC term | outcome |
    |---|---|
    | `ec*(AU_X_TARGET(-1) - log(y(-1)))` | **compiles** — use this |
    | `ec*(pac_target_nonstationary(...) - log(y(-1)))` | compiles, economically wrong |
    | `ec*(pac_target_nonstationary(...) + w*gap(-1) - log(y(-1)))` | `Error finding EC part of PAC equation` |
    | `... + ec*w*gap(-1)` as a separate host term | `Unsupported expression in PAC equation` |
    Two consequences: the `_ns` auxiliary is **no longer generated at all** (evaluate lists take
    the target variable), and **the composite target's own equation must be cherrypicked
    explicitly** — the `pe_*` auxiliaries come across with the host, the target equation does not,
    and omitting it leaves the joint model declaring a variable with no equation to define it;
  - the growth-neutrality scalar is a function of `{ec speed, ar lag, discount}` **alone** — not
    of the companion;
  - **wrap `pac.print`**: it crashes on a composite target (`print_expectations.m:442`). Its
    `.inc` artefacts are written before the crash — read those instead.
- **The supply side is STRUCTURAL, except the NAIRU, and the split is stated everywhere it
  matters** (§1.-76). Potential output is a CES production function over a perpetual-inventory
  capital stock and trend effective labour, at the `sigma_nm`/`alpha_nm` the compiled model
  writes into `ln_QN_nm`; capital accumulates AUSPAC's OWN investment, so potential is an
  endogenous state reading ACTUAL capital (production's standing ruling). Trend productivity is
  that function's own `Y*/N*`, with a wp1044 Eq-7 BROKEN DETERMINISTIC efficiency trend — a
  trend that cannot bend to the cycle, which is what the §1.-75 price-sign result required.
  ⚠⚠ **The NAIRU is NOT structural and is a NAMED DEBT.** It is a trend of the unemployment
  rate — production's own HP(1e5) proxy from `data/build_u_meas_rep_observable.m`, not the
  one-sided 40-quarter trailing mean it replaced (which carried a MEASURED 0.68pp
  end-of-sample bias: a permanent phantom slack gap under every block that loads it). Two
  structural constructions were built and both failed, measured in
  `data/supply_construction_report.txt`: **(a)** a wage-Phillips-curve NAIRU as an unobserved
  AR(0.97) state estimated by ML piles up at signal/noise 1e-6 and returns a CONSTANT 6.28pp
  with a slack coefficient of −0.019; **(b)** an Okun-identified NAIRU is CIRCULAR — the NAIRU
  re-enters potential output through the labour-supply term at CES weight 0.65, so the fixed
  point collapses onto u* = u (y_gap sd 0.9%, u_gap sd 0.33pp, no cycle at all).
  **The circularity generalises: a NAIRU identified FROM the output gap has no independent
  content in any model whose potential output needs employment at the NAIRU.** Production
  escapes it the same way AUSPAC now does — `u_star_gap` exogenous, AR(0.97), calibrated.
- **Carry a big stock in $bn, not $m, and it is not cosmetic.** `dynatol.f` is an ABSOLUTE
  residual tolerance (below), so a capital stock at ~8e6 floors its accumulation identity's
  residual at ~1e-9 — the gate's own wall. At $bn it floors at ~2e-12. The `/1000` is written
  visibly at the flow, per the two-unit-classes doctrine.
- ⚠⚠ **The wage and price targets must use the SAME productivity concept, and until §1.-76 they
  did not.** This is the second finding of the §1.-75 class. The wage target imposed unit
  homogeneity in ACTUAL productivity `P·Y/N` while the price target had imposed it in TREND
  unit labour cost since §1.-75, so the two error corrections pinned `log W − log P` to two
  different objects. They agreed only while `AU_PROD_TR` was a moving average OF actual
  productivity — which is why nothing caught it — and stopped agreeing the moment potential
  output became a production function. **The symptom was `tot_parking` WALL T6 firing at
  7.4e-03 against a 5e-03 wall on a permanent ToT shock**, and the cause is real: a commodity
  boom raises mining investment, hence capital, hence potential output and trend productivity,
  while ACTUAL productivity does not follow (output is demand-determined and the employment
  target's output elasticity is 0.666, not 1). **The fix is a port**: production's wage
  equation indexes to `dln_prod = dln_lambdaN`, the labour-augmenting TREND. Rule: **trend in
  the target, actual in the short-run host leg, in both blocks.**
- ⚠ **A wall written against a target's SPECIFICATION goes stale when that specification
  changes, and it will keep passing.** T6 was written at §1.-74 against actual productivity,
  §1.-75 moved the price target to trend, and T6 was not revisited — for one session it tested
  an identity the model no longer imposed, and survived only because the then-filter
  `AU_PROD_TR` was inert under the shock it was tested with. When a target changes, re-read
  every wall that names the object it dropped.
- ⚠⚠⚠ **THE NO-SHOCK BASELINE IS ONLY USABLE TO ~Q137, AND EVERY LONG-RUN PARITY WALL WAS
  BEING READ OFF IT** (§1.-77, measured). §1.-72 found the mining share of GDP at Q240 was
  0.309 against 0.028 at launch and issued the rule *"read long-horizon SHARES at the launch
  point, never the terminal one"* — but that rule was applied to the REPORTING and the WALLS
  are all read at the terminal quarter. Measured now: AUSPAC's demand shares leave a
  [0.5×, 2×] band of their launch values from **Q137**, imports reach **13× GDP** by Q520, and
  the backward Newton itself **fails around Q558**. `tot_parking` now derives its horizon as
  `min(T_ec, T_valid)` with `T_valid` measured from the baseline inside the script, and a wall
  whose criterion is a LIMIT of the slow mining error correction goes **UNAVAILABLE rather
  than false** when the baseline cannot reach it. Which walls those are is a stated criterion,
  not a choice of convenience: T2 and T3 are limits; T1 is exact at any horizon; T4 and T6
  have fast error corrections and stay evaluated; T5a/T5b are impact tests.
  ⚠ **A wall can fail for a reason that has nothing to do with what it tests.** T6 read
  1.09e-02 against a 5e-03 wall purely because it was evaluated at Q346 on a degenerate path;
  bounded to Q137 it reads 2.657e-03 and passes. That is the §1.-76 guard lesson twice over.
- **THE PF AUSPAC: PHASE 0 PASSES, PHASE 2 IS BUILT AND SOLVES, THE HORIZON IS UNSETTLED**
  (§1.-80). `probes/pf_phase0_probe.m` + `probes/pf_phase2_probe.m`; builders
  `model/build_joint_pf.m` (the PF variant of the joint model) and `model/build_joint_mce.m`
  (the forward-expectations transform).
  - **PF works on AUSPAC WITHOUT A STEADY STATE.** Production's PFMODE runs `steady;` first;
    AUSPAC is in trending levels with no balanced growth path (§1.-72) and there is nothing to
    find. Phase 0 solves it anyway and proves the harness bit-exact: **with `maximum_lead` = 0 a
    PF solve IS the backward recursion** (block-lower-triangular stacked Jacobian), and the two
    agree at **0.000e+00** from a flat guess 9e+09 wall-units away.
  - ⚠ **`options: stochastic` on line 1 blocks PF, and AUSPAC had it too.** §1.-66 recorded it
    as production's "unknown-#1 blocker"; `build_joint.m` has been writing it into AUSPAC's
    joint model since §1.-70. The PF variant differs on line 1 **and nowhere else**, asserted.
  - ⚠⚠ **PIN `dynatol` ON EVERY SOLVE, NOT ONCE PER SESSION.** `dynare()` returns a FRESH
    `options_`, so the 1e-9 that `auspac_baseline` and `pilot_gate` set is gone after any
    recompile. And it is ABSOLUTE (§1.-73) while AUSPAC's endogenous span 1e5 down to ~1e-4 in
    one vector — the default 1e-5 is 1e-10 relative on the first and 10% on the second. It cost a
    1.171e-02 "model disagreement" that was nothing of the sort.
  - **The MCE transform is GENERATED from the compiled model**, not hand-written: all ten PAC
    hosts are parsed by shape and rewritten to production's m=1 recursion
    `PE = (1-ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))`, beta READ from `model_object.json`.
    ⚠ It DELETES 41 auxiliaries (each the sole reader of a retired growth-neutrality term), so the
    MCE model is **not** a superset of the backward one — any by-name map must survive that.
  - ⚠⚠⚠ **THE 2T SOLVE FAILED BECAUSE `dynatol.f` IS ABSOLUTE AND 1e-9 IS 0.54 ULP OF THE SCALE
    `AU_COE` IS WRITTEN ON — §1.-80's "what is left is the TERMINAL CONDITION" WAS AN INFERENCE
    AND IT WAS WRONG** (§1.-81, measured; `probes/pf_phase3_probe.m`). The ladder: T = 80/100 stop
    at 2.328e-10/3.492e-10 = **exactly 2 and 3 ULP** of `AU_YER`'s 7.086e5;
    T = 120/140/160 at 9.313e-10/9.313e-10/1.863e-09 = **exactly 0.5, 0.5 and 1.0 ULP** of
    `AU_COE`'s 1.516e7. `sim1.m:151/158` accepts on `norm(res,'Inf') < dynatol.f`, an ABSOLUTE
    test, so **the wall was below the double-precision floor from T = 120 up and T = 120/140
    passed on ROUNDING LUCK** — the "cliff" at 160 is which side of half an ULP the rounding
    landed. Third instance of the §1.-73 lesson, and the first caught by measuring the offending
    equation's OWN SCALE instead of inferring from what failed.
    **The replacement is `pf_solve_auspac`**: `dynatol.f = max(1e-9, 8*eps(scale))` with `scale`
    READ off the guess path, and the real assertion is the **RELATIVE** residual (`pf_resid_auspac`
    divides every residual by the scale of the variables its own equation contains, from the
    compiled sparse Jacobian). Achieved 1.7e-14 against a 1e-10 wall; the negative control —
    the same solve stopped at 3 Newton iterations — returns 6.3e-03 and the wall fires.
    ⚠ Loosening an absolute wall cannot stop Newton early here and that is checkable, not hoped
    for: convergence is quadratic (3.195 → 3.32e-4 → 2.33e-10), and the control is that the
    achieved residual under the derived wall is UNCHANGED at the floor.
  - ⚠⚠ **§1.-80's HORIZON CONTINUATION PADDED WITH A COLUMN THAT WAS NEVER SOLVED**, and its
    conclusion survives anyway. `sim1.m` writes only `endogenousvariables(:,
    maximum_lag+(1:periods))`, so a converged solve's terminal column is still the LAUNCH LEVEL —
    a measured cliff of |log ratio| **3.7243** (on `AU_U`, −97.6 %) in a model written in
    `diff(log(·))`. Use `pf_grow_continue`. **But the flat guess, §1.-80's pad and the continuous
    guess all stop at the same 1.863e-09 floor**, so "the obstacle is not where Newton starts" is
    CORRECT; only the code that tested it was defective.
  - ⚠⚠ **THE VARIABLE MAP IS NOT A BIJECTION IN THE DIRECTION NOBODY CHECKED.** §1.-80 reported
    the 41 backward endogenous the transform deletes; the MCE model declares **49 of its own, only
    10 of them PE states**, because Dynare numbers auxiliaries by equation index and the transform
    adds ten equations. **39 variables were entering every Phase-2 solve with no initial condition
    at all**, and 3 of the 6 shared-by-name auxiliaries held a DIFFERENT value under the MCE
    model's own definition. `pf_map_auspac` reconstructs every auxiliary from
    `+<fname>/dynamic_set_auxiliary_series.m` instead of matching names. Third instance of
    §1.-80's own harness defect #3.
  - ⚠ **Dynare 7 runs a HOMOTOPY LOOP by default** whose base scenario is `oo_.steady_state`
    repeated — an object AUSPAC does not have, so only iteration 1 is an honest attempt and
    everything after it interpolates toward a non-solution. `options_.no_homotopy = true`.
  - **THE TERMINAL CONDITION IS NOW DERIVED, AND TWO WAYS OF GETTING IT WRONG ARE RECORDED.**
    `pf_termpe` computes `PE* = ec*g/(1-(1-ec)*beta)` with `g` MEASURED from each host's own
    target drift (§1.-70's pinning doctrine on a boundary condition). ⚠⚠ **One pass is not a
    derivation** — `g` is measured on a path solved under a terminal condition, and the map is a
    **contraction of modulus ~0.56** (moves 1.01, 0.31, 0.17, 0.089, …), so one pass lands nowhere
    near it; `pf_solve_fp` iterates, 16–17 iterations to 1e-4. ⚠⚠ **And it is a property of the
    MODEL, not of the truncation point** — derived PER RUN it takes `g` from each run's own tail,
    so T and 2T get different terminal conditions and the harness ADDS to the horizon dependence
    LEG C is measuring: 4.977e-03 → **5.054e-02**, a factor of ten the wrong way. Derive once, at
    the longest reachable horizon, and hold it fixed.
    ⚠ Note what that says about LEG C as an instrument: **a constant-zero terminal condition is
    horizon-independent by construction and therefore FLATTERS LEG C.** The lowest LEG C number is
    not the best terminal condition.
  - ⚠⚠⚠ **WHAT ACTUALLY BLOCKS §6.2 IS THE dd FORM, AND THE ECB-MC CROSS-CHECK IS WHAT NAMES IT.**
    LEG C (T = 80 vs 160, 40-quarter window) reads **8.934e-03** against a 1e-3 wall, and the
    error profile — Q5 1.37e-4, Q20 7.10e-4, Q40 1.75e-3 — grows steadily **from the first
    quarters**, which a terminal wedge (decaying backward at (1−ec)β) cannot do. It is truncation
    of the **forward sums themselves**: at `AU_G`'s ec = 0.0284 the sum needs ~141 quarters to
    decay to 1e-3. The ladder converges hard (23.5 % at T = 40 → **0.033 % at T = 140**, inside
    the wall) but its steps are not monotone, so **LEG C fails on both its original form and the
    pre-registered restatement and the forward numbers stay unusable.** The wall was NOT widened.
    **Why production and ECB-MC never meet this** (`references/ecb-mc.pdf`, READ): production's
    REGIME==1 recursion is **bit-identical** to the transform (`au_pac.mod:2125` + five siblings —
    so `build_joint_mce` is a faithful port and is not at fault), but production's targets are
    GAP-SPACE objects whose changes are mean-zero, so the sum converges to zero and `PE_{T+1} = 0`
    is *correct* there. ECB-MC reaches the same place by its **growth-neutrality correction, which
    loads the trending target ONLY AT LAG so the present-value operator runs on a BOUNDED GAP by
    construction**; its shipped engine is backward anyway (App E = 0 leads) and its IRFs are
    deviations from a steady state. **AUSPAC is in dd/LEVELS and has neither device.** Every
    consequence measured — the nonzero PE*, the slow fixed point, the 141-quarter sum, LEG C's
    horizon dependence — follows from that. ⚠ **The obvious algebraic escape does not work, do not
    re-chase it**: splitting `ec*Σaʲg + ec*Σaʲ(ΔTARGET−g)` and pinning the recursion to zero IS
    pinning it to PE*; the same solve. What is left is the deviation tail, and AUSPAC's drift is
    not constant across the horizon, so **no constant terminal condition can be correct for this
    model.** The fix is the BGP (ITEM 3 / the I/K closure, §1.-77), not the boundary condition.
  - ⚠ **`AU_COE` carries a scale of 1.516e+07**, twenty times the demand identity's 7e5, in a
    Newton vector that also holds PAC auxiliaries at ~1e-4. The "$bn not $m" doctrine below was
    applied to the capital stocks and not to this flow. The relative-residual test makes AUSPAC
    robust to it, so it is a HYGIENE debt rather than a blocker — but the next absolute tolerance
    anyone writes will hit it again.
- **WHAT ENDS `T_valid`: NOT THE I/K CLOSURE, AND NOT ANY ONE BLOCK** (§1.-81 ITEM 3, measured;
  `probes/bgp_probe.m`, memo `research/model_build/dd_twin_port/dd_twin_bgp_2026-08-21/`). Growth differentials against GDP
  on the no-shock baseline, last 40 of 400 solvable quarters (%/q): `AU_M` **+0.675**, `AU_IB_M`
  **+0.657**, `AU_X` **−0.591**, `AU_IH` −0.476, `AU_IB_NM` −0.373, `AU_HH_COR` −0.120, `AU_G`
  **−0.001**. **The top three are within a factor of 1.14 and of both signs** — AUSPAC has no
  common trend growth rate, and no single-block fix addresses that.
  - ⚠⚠ **§1.-77's NAMED DEBT — THE I/K CLOSURE — IS RULED OUT AS THE FIRST STEP, ON EVIDENCE.**
    The pre-registered rule required an investment block to LEAD *and* I/K to fail to settle;
    **neither investment block leads**. Capital is not innocent — `(IB_M+IB_NM)/KB` runs
    0.0208 → 0.0227 and `IH/KH` 0.0125 → **0.0065**, implying `g = I/K − δ` of **+0.93 %/q** and
    **−0.07 %/q**, mutually inconsistent and both unlike GDP's 0.34 %/q, with the **dwelling stock
    shrinking** (gross investment below `au_delta_h` = 0.0072). It is simply not what ends
    `T_valid`. ⚠ **And the closure CANNOT be written first anyway**: production's form is
    `dln_k = (1−δ−g/100)*dln_k(-1) + (δ+g/100)*(dln_i − g_i)` (`au_pac.mod:2364`) and **the `g` in
    it IS the common trend growth rate**, which AUSPAC does not have.
  - ⚠⚠⚠ **THE OBVIOUS EXPLANATION OF THE IMPORT DRIFT IS REFUTED — written as a test, not a
    narrative, and WITHDRAWN.** `AU_IAD_L` is an import-content-weighted average of the same
    components GDP weights by expenditure share (`:627`) at an elasticity imposed at 1 (§1.-78),
    so the two weightings "must" diverge. Measured: index growth `Σ w_iad·g` = **0.639 early /
    0.132 late** against a **measured import growth of 0.793 / 1.014** — late the index would push
    imports BELOW GDP (0.132 vs 0.340) while they grow far above it. **The import drift is not the
    re-weighting.** What carries it is inside the import target (its constant, the relative-price
    component, or the growth-neutrality term) and is a NAMED, UNRESOLVED question.
  - **`AU_G` ALREADY SATISFIES THE BGP CONDITION AND SHOWS HOW — AUSPAC contains a worked example
    of its own fix.** Differential **−0.00081 %/q**, three orders below every other block, share
    0.2268 → 0.2038 over 400 quarters, because its target is keyed to GDP
    (`AU_G_O = res + au_fisc_tar_const + au_g_share*log(AU_YER(-1))`, `:636`). ⚠ The generalisation
    is **NOT** "key every target to GDP" — consumption's target is permanent income and imports' an
    absorption index, and keying those to GDP would be economics by convenience. It is to give the
    **trend objects those targets are built from** a common growth rate, which is what production's
    declared `g_y`/`g_pop`/`g_ib` do.
  - ⚠⚠ **`T_valid` = 168 NETS AN OFFSETTING COMPOSITION SHIFT INSIDE ONE AGGREGATE.**
    `tot_parking` measures five shares and takes `IB_M + IB_NM` as ONE. Decomposed, **mining
    investment's share alone leaves the [0.5×, 2×] band at Q32** (0.0287 → 0.1342 @Q100 → 0.3818
    @Q240 → **1.1117 of GDP** @Q400) and survives to Q168 only because a rising mining share is
    netted against a falling non-mining one (0.1181 → 0.0327). **So every long-run wall read at
    Q168 sits on a path where mining investment is already 4.7×–13.3× its launch share.** That is
    §1.-72's "read shares at the launch point" one level deeper — the rule was applied to the
    reporting, then to the walls at §1.-77, and is still defeated by an aggregate that hides the
    composition shift it exists to detect. ⚠ **NOT changed**: re-partitioning moves the horizon of
    every long-run wall at once, which the staging discipline forbids doing alongside anything
    else. Flagged for the principal with the measurement attached.
  - **THE COMMON-TREND JOB, in the only order the dependencies allow**: (i) **give the projection
    its trends** (done — see below; the scoping said "declare three parameters" and the
    measurement showed that was not the job); (ii) make each PAC target's trend component
    consistent with them — `AU_G` is the existence proof, `AU_IB_M` the worst counter-example
    (§1.-81 measured its target drift **constant to 0.00** across four windows); (iii) **then** the
    I/K closure; (iv) re-derive `T_valid` on the finer partition, staged, before/after published;
    (v) only then re-run `pf_phase2_probe`.
- ⚠⚠⚠ **STEP (i): THE AUSPAC'S FORWARD BASELINE HAS NO TRENDS IN IT AT ALL, AND EVERY GATE, PARITY
  EXERCISE AND PF PROBE EVER RUN HAS RUN WITHOUT THEM** (§1.-81 ITEM 3 step (i), measured;
  `probes/trend_probe.m`, memo `research/model_build/dd_twin_port/dd_twin_bgp_2026-08-21/FINDINGS_step_i.md`).
  `auspac_baseline` builds the projection as `X0 = repmat(Xterm(last).data, T, 1)` — every exogenous
  held at its last historical value — and the trend drivers are exogenous. Stated as a falsifiable
  prediction and confirmed: `AU_NSUP_L`, `AU_LSUP_L`, `AU_EFF_L`, `AU_UBAR` and `AU_WDR_L` all grow
  **0.000e+00** on the projection against historical drifts of **0.447 / 0.380 / 0.316 / −0.033 /
  1.064 %/q**. **No population growth, no efficiency growth, no world demand growth, ever.**
  Whatever growth a baseline shows comes only from block-internal constants, the PAC
  growth-neutrality terms and capital accumulation. **So "AUSPAC has no BGP" is UPSTREAM OF EVERY
  BLOCK** — not that the blocks drift apart, but that nothing pulls them along a common trend
  because there is no trend to be pulled along.
  - **`auspac_baseline(T, opts)` now takes `opts.trend`, DEFAULT FALSE**, extrapolating the four
    genuine trend drivers at their OWN measured historical drift — derived inside the function
    from the same history the inversion uses, **never typed and never read from production**. They
    are log levels, so a linear extrapolation in the log is a constant growth rate.
    ⚠ **`AU_UBAR` is DELIBERATELY EXCLUDED and it is not an oversight**: it is a RATE in pp, and
    extrapolating its real −0.0326 pp/q for 400 quarters puts the NAIRU at −9 %. **A trend in a
    rate is not a growth rate.** `AU_PCOM_L` is excluded because it is endogenous (`:503`).
    ⚠⚠ **THE DEFAULT IS NOT FLIPPED.** Turning it on changes the object every gate and every
    parity exercise reads; the before/after is published so that is a decision and not a side
    effect. Nothing inert was declared into the compiled model — the trend rates stay in the
    derivation layer until step (ii) wires them (the Check-J discipline).
  - **WHAT IT IS WORTH, measured side by side** (`bgp_probe` STAGE 5; differential vs GDP, %/q,
    OFF → ON): `AU_X` **−0.5906 → −0.0399**, `AU_M` **+0.6747 → +0.3477**, `AU_IH` −0.4761 →
    −0.3597, `AU_IB_NM` −0.3727 → −0.3048, `AU_HH_COR` −0.1203 → −0.0704, `AU_G` −0.0008 →
    −0.0170, `AU_IB_M` **+0.6565 → +0.6940**. **WORST 0.6747 → 0.6940 (ratio 1.029 — it does NOT
    improve); MEAN 0.4131 → 0.2619 (a 37 % reduction).** ⚠ Both are reported and **the WORST one
    GOVERNS** — a balanced growth path requires *every* differential to be zero — but it is
    dominated by one block, and quoting it alone would hide that most of the model moved a long
    way. **`AU_X` is the mechanism's proof**: exports are driven by world demand, which was
    frozen; unfreeze it and they track GDP almost exactly. ⚠ **Solvability cost**: trend-OFF
    solves to Q400, trend-ON only to Q240, and `T_valid` on the finer partition is **Q31 either
    way** because mining still leaves the band at Q32.
  - **THE HANDOFF: `AU_IB_M` IS NOW UNAMBIGUOUSLY THE BINDING BLOCK** — largest differential under
    trends-on, the ONLY block that got worse, and its target drift is constant to 0.00 across four
    windows (a hardcoded +1.0 %/q against a GDP now growing 1.008 %/q). Step (i) **isolated** it
    rather than merely predicting it, and it is step (ii)'s first target. **→ RESOLVED at §1.-82
    (next bullet): the drift was `au_pcom_drift`, and removing it hands the step (ii) baton to the
    trade pair.**
  - **THE TREND RATES, from AUSPAC's own data** (%/q, halves shown): `AU_NSUP_L` **0.4474**
    (0.4453/0.4493, stable), `AU_LSUP_L` 0.3804 (stable), `AU_EFF_L` **0.3158** (0.4933/0.1442,
    **unstable** — the productivity slowdown), `AU_YER` 0.7137, `AU_K` 0.6942 (stable), `AU_WDR_L`
    1.0642. Theory relations against AUSPAC's own data: accounting `g_y − (g_prod + g_pop)` =
    **−0.0495** (small, so the labour and output data are mutually consistent); BGP `g_ib − g_y` =
    **+0.2762** (real, reported, and imposed regardless per the coefficient policy).
  - ⚠⚠ **A PRE-REGISTERED COMPARISON AGAINST PRODUCTION WAS DEFECTIVE — AN OBJECT MISMATCH — AND
    IS RECORDED RATHER THAN QUIETLY RE-SCORED.** Production's `g_pop` is **population** growth;
    AUSPAC's `AU_NSUP_L` is **trend labour supply in heads ex-NAIRU** (population × trend
    participation, and Australian participation ROSE). Production's `g_prod` = `g_y − g_pop` is
    output per head; AUSPAC's `AU_EFF_L` is labour-**augmenting** efficiency. A comparison
    between different objects is not a disagreement to adjudicate — the §1.-79 / §1.-49 failure
    mode — so those two rows do not stand. **The one like-for-like row is `g_y`: 0.7137 against
    production's 0.7500, gap −0.0363, inside the pre-set band. AUSPAC's data and production's
    calibration AGREE on total trend growth; the apparent disagreement is entirely in the
    population/productivity SPLIT, which they define differently.**
  - ⚠ **A control restated, not widened — sixth time.** Its first version asserted `AU_UBAR` must
    drift at ~0 as a "trend-stationary rate". It drifts at −0.0326 pp/q and **that is real**
    (Australian unemployment fell from ~11 % to ~4 %), so the control was asserting something
    false about its own subject. Restated against an INDEPENDENT artefact: the bridge builds
    `AU_LSUP_L = AU_NSUP_L + HRS_TR` (`build_dbase.m:399`), so g(LSUP) − g(NSUP) must reproduce
    the trend-hours growth `data/supply_construction_report.txt` reports separately
    (−0.0338 / −0.1270 / −0.0567 %/q by regime) — measured **−0.0669**, inside it.
  - **NAMED, UNRESOLVED from this step**: the **window choice is an unsettled calibration**
    (`AU_EFF_L` is measurably unstable and the shipped drift uses the full sample — whether a
    long-run trend should be calibrated on a sample containing the productivity slowdown is for
    the principal, and the half-sample rates are in the report so the sensitivity is visible);
    why the trend-ON baseline solves 160 quarters less far; and GDP growth under trends-on of
    **1.008 %/q**, above both the data's 0.714 and production's 0.750 — a consequence of step (ii)
    being undone, since the targets do not yet inherit the trend and the blocks add their own
    drifts on top of it.
  - ⚠ **Two controls this probe needed, and one had to be restated.** `AU_REST_DEM` is exogenous
    and held constant, so its measured growth must be **exactly 0.000e+00** — it is, and that one
    number tests the share arithmetic, window slicing and baseline extraction together. The
    adding-up control was **RESTATED, NOT WIDENED** (fifth time in this migration): its first
    version reconstructed `dlogY` from LAUNCH shares against 40-quarter AVERAGE growth and read
    0.570 vs 0.629 %/q — not an arithmetic defect but a control asserting something false about
    its own two sides, because the shares move over forty quarters. Period-by-period with each
    period's own shares it reads 2.214e-05.
  - ⚠ **`simul_backward_model` RETURNS FEWER VARIABLES THAN IT USES.** All 118 endogenous are in
    the inverted `init`; the backward output carries only 71 — it drops the AUX family. Initial
    conditions must come from `init` and comparison sets from the output, and conflating them
    seeds 47 auxiliaries at zero (an `AUX_ENDO_LAG` of a cvm level is ~1e5) and leaves the solver
    with no fixed point.
- ⚠⚠⚠ **THE COMMODITY-PRICE DRIFT WAS 100% OF MINING'S TARGET DRIFT, AND REMOVING IT IS WHAT ENDED
  THE TREND-OFF INSTABILITY** (§1.-82, measured; decision rule pre-registered and P0 baseline
  archived in `research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/`). AUSPAC's real commodity price was
  an RW **with drift** (`au_pcom_drift` = +0.010012/q, estimated), so it rose 1 %/q FOREVER in
  every no-shock projection; mining's target loads it at `theta_ibm` = 0.9949 and §1.-81 measured
  the target drift at 0.9961 %/q = `theta_ibm`×drift to seven significant figures. **Production
  does not do this** — its `pcom_bar` is a DRIFTLESS RW (`au_pac.mod:2374`) and permanent ToT
  movements are `eps_tot_perm` SHOCKS to the trend. Option A (driftless RW, one line, one change)
  was implemented and measured; Option B (the `pcom_bar`/`pcom_gap` two-object split) was NOT
  needed — its pre-registered trigger (a mining wall that passed at P0 failing after) did not fire.
  - ⚠⚠ **The drift was a SIGNIFICANT ESTIMATE and is imposed away on a THEORY TARGET, argued
    beside the equation in `blocks/mining.mod`**: a relative price cannot grow without bound on a
    BGP; the in-sample rise is real and rides `res_AU_PCOM` through the inversion. Re-estimating
    it requires meeting that argument, not just re-running `dyn_ols`.
  - **Estimation is INVARIANT to the change, verified bit-level**: every estimate and every frozen
    `h_pac_mining_*` literal identical (no observed series moved); only the parameter is gone.
  - **Under trend-OFF AUSPAC now converges to a STATIONARY POINT**: all growth differentials
    ≤ 0.00117 %/q (were up to 0.675), baseline solves to Q520 (was Q400), both I/K ratios SETTLE
    at δ (implied g ≈ 0 — §1.-81's "dwelling stock shrinking" was a drift-baseline artefact,
    re-read it on a trended baseline before believing it). Finer `T_valid` **Q31 → Q59 OFF /
    Q73 ON**; mining's share now parks at 2.01× launch (a TRANSITION the slow EC completes, grazing
    the 2× band at Q60) instead of reaching 1.11 of GDP.
  - **`tot_parking` reads ALL WALLS PASS for the first time**: `T_valid` = 520 outlasts
    `T_ec` = 346, so T2/T3 (UNAVAILABLE since §1.-77) are evaluated for the first time — mining
    parks at 8.2e-09 and the long-run elasticity lands on the imposed `theta_ibm` to 5.4e-08.
    ⚠⚠ **T6's pass does NOT pay the NAIRU debt**: the slack gap still diverges (−0.132 pp @Q346,
    widening). Its residual fell 1.474e-02 → 2.243e-03 (~85%) because the read is no longer off a
    baseline where mining compounds — §1.-77's "a wall can fail for a reason that has nothing to
    do with what it tests", in the other direction. The non-structural NAIRU (§1.-76) stays the
    named debt, now sized UNDER the wall. T6 is not to be widened — nor narrowed to make it fire.
  - **Trend-ON hands step (ii) to the TRADE PAIR**: worst differential 0.694 → 0.248 (`AU_M`
    +0.248, `AU_X` +0.238; mining −0.073), mean 0.262 → 0.114, GDP-ON growth 1.008 → 0.779 %/q.
    The import-drift carrier (target constant / relative price / GN term) is unchanged as the
    named, unresolved question.
  - **ITEM 2 measured** (`probes/eff_regime_probe.m`): `auspac_baseline` takes `opts.eff_regime`
    (asserted INERT when `opts.trend` is false). `'terminal'` derives `AU_EFF_L`'s post-2008Q3
    regime drift **0.144188 %/q** from the series' own trailing constant-diff segment (its diff
    is a step function; ≥8 bit-equal diffs asserted — the derivation can be seen failing). Side
    by side: GDP-ON 0.779 vs 0.636 %/q (production 0.75: +0.029 vs −0.114); worst differential
    0.248 vs 0.373 (WORSE); finer `T_valid` Q73 vs **Q183** (nearly 3×). **→ RULED at §1.-83
    (principal-delegated): the default IS `'terminal'`**, cost disclosed at the point of default;
    `'full'` kept for sensitivity only. The `opts.trend` default itself stays FALSE.
  - PF/MCE joint variants regenerated (tracked artefacts consistent); **PF probes NOT re-run**
    (ITEM 3 item 4, deliberately after ITEMs 1–2).
- ⚠⚠⚠ **STEP (ii)'s OPENING ATTRIBUTION: THE TRADE-PAIR DRIFT'S PATHOLOGICAL PART IS A NOMINAL
  SPIRAL ROOTED IN THE OUTPUT-GAP DRIFT — AND TWO THIRDS OF THAT IS THE WDR WINDOW** (§1.-83,
  measured; `probes/trade_drift_probe.m`, rules pre-registered in
  `research/model_build/dd_twin_port/dd_twin_commodity_drift_2026-08-21/DECISION_RULE_step_ii{,_b}.md`).
  Identity-anchored decomposition on the trend-ON baseline: import target drift +0.888 %/q =
  index +0.616 (**benign** — tracks GDP's 0.636) + FX gap **+0.171** + output gap +0.101;
  exports are **their own economics** (world demand share 1.08). ⚠⚠⚠ §1.-81's candidates — the
  import target's constant / relative-price component / GN term — are ALL ACQUITTED.
  - ⚠⚠⚠ **The `AU_S_GAP` −19.8 %/q drift is a SYMPTOM, chain pre-registered then CONFIRMED**:
    `au_s_rho` < 1 makes a sustained S_GAP drift impossible unless the rate gap rises every
    quarter — and it does, because inflation ACCELERATES on the trend-ON baseline (4.17 →
    4.64 %/q late-window; ~18 %/yr at the horizon). Order: **Y_GAP (+0.118/q) → U_GAP
    (−0.093 pp/q, Okun) → wage Phillips → prices → Taylor (+0.066/q) → I10Y (+0.034/q, matches
    the S_GAP law's implication at ratio 1.002) → S_GAP.** Root = potential/actual coherence;
    no FX- or import-block edit is warranted. The §1.-76 NAIRU debt is the converter's
    projection-side face (a Phillips leg reading a non-mean-reverting gap).
  - ⚠⚠ **The WDR window is LOAD-BEARING and FLAGGED FOR THE PRINCIPAL, not ruled** — no break
    structure, so unlike `AU_EFF_L` no terminal segment is derivable and any window is a naked
    calibration. Sensitivity (nothing shipped): at the second-half drift 0.758 vs full 1.092,
    d(Y_GAP) +0.118 → **+0.040** and d(S_GAP) −19.8 → **−7.2**. The residual +0.040 is the
    structural step (ii) job (targets inheriting a common trend; the I/K closure belongs inside
    it, and its `g` now exists: g_y* = g_EFF(terminal) + g_LSUP ≈ 0.524 %/q, both derived).
    **→ RULED at §1.-84 (next bullet): 'half2' for one probe cycle, then the window question
    was SUPERSEDED by production's own `g_world = g_y` restriction.**
  - ⚠ The probe's window control caught TWO real window mismatches (raw-file vs inversion
    window; jointly-observed vs per-series window) before STAGE 3 could report; the control was
    RESTATED, not widened, when its premise proved false — seventh instance.
- ⚠⚠⚠ **STEP (ii) LANDED: THE AUSPAC'S FORWARD BASELINE IS ON A COMMON TREND FOR THE FIRST TIME,
  AND THE I/K CLOSURE IS PAID BY MEASUREMENT, NOT BY AN EQUATION** (§1.-84, session-delegated
  "read and implement"; rules pre-registered in `research/model_build/dd_twin_port/dd_twin_step_ii_2026-08-21/`, memo
  `FINDINGS.md` there; probes `probes/ygap_carrier_probe.m` + `probes/ik_closure_probe.m`).
  Production untouched; R6 holds; every ruling delegated-implemented, disclosed, one line to flip.
  - **The WDR window was ruled 'half2', measured green, then SUPERSEDED the same session**:
    production IMPOSES `g_world = g_y` (`au_pac.mod:1198`; history rides `eps_wdr`, `:2956` —
    §1.-82's pcom device), so the shipped default is **`opts.wdr_window = 'bgp'`**: `AU_WDR_L`
    extrapolated at AUSPAC's OWN derived g_y* = g_EFF(effreg) + g_LSUP. A window is a
    measured-history calibration; the BGP restriction is theory, imposed per the coefficient
    policy and disclosed at the point of default. 'full'/'half2' stay as sensitivity modes;
    `trade_drift_probe` STAGE 3 is the standing record (under 'full' the whole pathology
    returns: d(Y_GAP) +0.124, d(S_GAP) −17.3).
  - **AUSPAC's exogenous carried exactly TWO common-trend violators** (varexo adjudicated one
    by one): `AU_WDR_L` and **`AU_REST_DEM` held FLAT** — the offsetting violator, its share
    decaying toward zero and dragging actual below potential. New **`opts.rest_growth = 'bgp'`**
    grows it geometrically at the same g_y* (a raw cvm level — `exp(g)`, not the log-linear
    TRENDS extrapolation). Both options asserted INERT under trend=false (EXACTLY 0).
  - **What (bgp,bgp) is worth, measured** (`ygap_carrier_probe`, flip rule pre-registered and
    read TRUE): d(AU_Y_GAP) +0.0489 → **+0.00019 %/q**; worst component differential vs GDP
    0.155 → **0.00153**; d(AU_S_GAP) −7.86 → **+0.067**; inflation acceleration +0.0051 →
    **+0.00006**. gY/gYstar/g(K)/every target drift all at ~0.5245–0.5251 %/q. **The §1.-83
    nominal spiral is defused by real-side coherence with the Phillips wage leg UNTOUCHED** —
    the fix made Y_GAP mean-stable on the projection; the NAIRU debt itself is UNPAID and
    unchanged (T6's slack divergence under a ToT shock is still its live symptom).
  - ⚠⚠ **The carrier attribution that picked those two blocks is identity-anchored**: X carries
    +0.1003 of the +0.0489 (the WDR key), REST −0.0023; HH/M/G are followers and cannot be the
    root; the ELS-keyed targets already inherit potential (≤0.001 each). ⚠ My own
    pre-registration predicted REST at ≈−0.017 using the LAUNCH share against a LATE window —
    the §1.-81 error class inside a *prediction*, recorded not re-scored.
  - **The I/K closure (§1.-77's named debt) is CLOSED BY MEASUREMENT** (`ik_closure_probe`):
    the EXACT PIM self-closes once the flows grow at a settled g — trend-ON shipped,
    `(IB_M+IB_NM)/KB` lands on δ_k+g at **−0.48%** relative and `IH/KH` on δ_h+g at **−0.37%**,
    both settled; the trend-OFF control lands on δ alone. **`au_pac.mod:2364` is NOT ported** —
    it is the log-linearisation of an identity AUSPAC carries exactly (§1.-77's half-port
    lesson pointed the other way). ⚠ The probe's first run was VOID on a missing visible
    `/1000` bridge ($bn stocks / $m flows) — the trend-OFF control caught the exact 1000×.
  - **The finer `T_valid` is RE-READ AND PUBLISHED, verdict horizon UNCHANGED** (`tot_parking`
    report-only section): fine Q59 vs coarse Q520; what exits is mining's share completing a
    2.01× transition that PARKS — the [0.5×,2×] band grazes a settled transition. At the fine
    horizon T2/T3 would RE-OPEN as UNAVAILABLE (the §1.-82 win undone) while T4/T6 still pass
    under their walls even at Q59. A transition-aware criterion is a WALL REDESIGN and is the
    principal's; before/after published per the prompt.
  - ⚠ `trade_drift_probe`'s C2 control (REST drift exactly 0) became false BY DESIGN when
    `rest_growth='bgp'` shipped — RESTATED, not widened (eighth instance): C2a the still-flat
    `AU_YHAT_US` drifts EXACTLY 0; C2b REST's dlog reproduces the wired g* to 1e-12 (3.6e-15).
    Its STAGE-1 fire signatures now read ratios of ~1e-3 %/q numbers — the pathology they were
    built to attribute is gone, and they are no longer economically meaningful.
  - **PF (step 4) re-run under the stationary trend-OFF baseline — the TERMINAL-CONDITION
    problem DISSOLVED and LEG C did not.** Host target drifts are now ~0 trend-OFF
    (`AU_IB_M` EXACTLY 0), so PE* ≈ 0 and a constant terminal condition is essentially
    CORRECT — §1.-81(6)'s "no constant terminal condition can be correct" is SUPERSEDED
    trend-OFF. But LEG C reads 8.369e-03 (was 8.934e-03) with the SAME growing-from-Q5
    profile: truncation of the slow-EC forward sums (`AU_G` ec = 0.0284 → ~141 quarters),
    horizon arithmetic no baseline repair could touch — ⚠ **the prompt's "the PF ladder's
    drift problem is exactly what steps 1–2 address" is REFUTED BY MEASUREMENT.** Ladder
    ρ = 0.2988, extrapolated residual 1.379e-04 relative, monotonicity fails at the same
    80→100 rung; wall NOT widened; token FAIL; forward numbers stay unusable for parity.
    **What DID change: `T_valid` (coarse) = 520, so the required T ≈ 141 is REACHABLE with
    ~370q of headroom for the first time** — raising the probe's T is the named next lever,
    after the 80→100 monotonicity blip is attributed.
- ⚠⚠⚠ **LEG C PASSES AT THE RAISED HORIZON — `PF PHASE-2 PROBE: PASS` FOR THE FIRST TIME; THE
  AUSPAC HAS A FORWARD-EXPECTATIONS REGIME** (§1.-85, session-delegated "read and implement";
  rule pre-registered in `research/model_build/dd_twin_port/dd_twin_leg_c_horizon_2026-08-21/`, memo `FINDINGS.md`
  there; new `probes/pf_blip_probe.m`). Production untouched; **R6 holds — PF certifies
  EXISTENCE only, never parity**; §6.2/§6.3 and the PF half of §6.5 unblock.
  - **The 80→100 blip was attributed BEFORE the ladder was lengthened** (the prompt's
    ordering): verdict **M — the model's own mixed-sign mode superposition**. Measured
    signed: the worst-quarter error flips sign between rungs 60 and 80 (−4.501e-03 →
    +1.643e-03) and its decay stalls at rung 100 (ratios 0.365|0.736|0.325); the per-host
    PE truncation loadings carry both signs. The harness is acquitted by measurement:
    cold-vs-warm at the same rung agrees to 3.6e-13 pp (the chain), and a termPE = 0
    control ladder reproduces the blip (the terminal machinery).
  - **The raise**: T = 200/2T = 400 (inside `T_valid` = 520 coarse; the fine-Q59 caveat
    disclosed in-probe). The staged attribution is PINNED at its historical 80/160; PESTAR
    is derived once at 400 per its own doctrine (the only thing that moved row 5,
    8.369e-03 → 8.137e-03); the walled ladder stays rungs 40..160, criterion verbatim.
  - **LEG C, production's own G3 form, T = 200 vs 400 over the first 100 quarters:
    1.183e-04 against the UNWIDENED 1e-3 wall** — worst at the window edge Q100, profile
    growing smoothly from Q5 (forward-sum truncation arithmetic); 40q parity sub-window
    3.540e-05. The ~141-quarter AU_G sum now fits inside T with 100 quarters to spare.
    The walled ladder still fails at its 80→100 rung, as predicted — the pass comes
    through LEG C's own form (the probe's okC-OR-okLAD logic, as always written). Every
    forward number carries the disclosure: ~1.2e-04 relative horizon error.
  - ⚠⚠ **One pre-registered prediction FAILED and is recorded**: the report-only ladder
    continuation (180..400) shows a SECOND decay stall at rung 180 (step ratio 1.207 at
    ~1e-5 pp, above the ~1e-8 dust floor) — the single-crossing reading is REFUTED. The M
    attribution stands (a multi-mode mixture generically stalls repeatedly; the prediction
    over-committed); the 180 stall sharing the cause is `[inferred]`, no fresh control was
    run there. **Sharpened for the principal, stated not taken**: the ladder's
    monotone-|steps| criterion tests |·| of a signed, repeatedly-stalling object — whether
    to restate it (signed error / envelope) is a wall redesign.
- ⚠⚠⚠ **STAGE 1 OF THE ROADMAP IS DONE — THE THREE PF PARITY EXHIBIT SETS ARE MEASURED**
  (§1.-86, rules pre-registered per exhibit in `research/model_build/dd_twin_port/dd_twin_pf_parity_2026-08-21/`;
  new `model/pf_exhibit_setup.m` + `parity/pf_monetary_irf.m` + `parity/pf_e2_e3.m` +
  `gates/pf_gates_auspac.m`, reports tracked; R6 on every number, ~1.2e-04 horizon
  disclosure, trend-OFF).
  - **§6.2**: AUSPAC-PF vs certified ll-R1 — ALL EIGHT signs + `fx_ok` PASS; all eight
    magnitudes miss the provisional 5e-2 wall (0.63–0.97 relative; consumption 37.4% of
    certified, exactly the fwd/bwd-ratio arithmetic prior). The misses ARE the measured
    pre-stage-3 record: the absent belief-layer states. The 10y OVERSHOOTS (+0.51 vs
    +0.28 pp ann @Q1) — under PF the whole anticipated rule path enters at once.
  - **§6.3 ALL WALLS PASS**: E2 GDP TR share 0.62/0.62 (production 0.57/0.53, FR-BDF
    "about half"); E3 no FG puzzle (1.037/1.050, non-monotone in k); the anticipation
    control pair splits exactly (backward Q1-7 dev 0.000e+00, PF 9.77e-02%).
    ⚠⚠ **The pre-registered closed-loop TR forcing was REFUTED by measurement**: pinning
    the realized rate to the anchor for the whole horizon neutralises the rule's reaction
    legs and the backward Newton DIES at Q47 (deflationary spiral). Restated to the
    open-loop anchor path res(t)=tgt(t)−rho·tgt(t−1), rho READ — production's own
    mechanism, reaction legs LIVE. ⚠ **A fully-forced long rate path is a trap**: force
    the ANCHOR, never the realized rate.
  - ⚠⚠ **AUSPAC-PF term structure does NOT anticipate dated shocks** (E3: 10y and
    s_gap impact EXACTLY 0 for k>1; production R1 declines 0.2755→0.1478). Cause by
    construction: `build_joint_mce` rewrites the TEN PAC HOSTS ONLY — the financial/FX
    expectation channels still run the perceived AR law under PF. Stage-3 scope question;
    strengthens the §1.-79 weak-rate-channels debt.
  - **§6.5 PF half**: machinery ALL PASS — guess-independence 2.71e-14 (production R4's
    no-steady-state analogue), permanent-shock parking exact (1.7e-16/0/nonzero), mining
    elasticity at Q190 already 0.9948 vs the imposed 0.9949. Reversion walls MISS and the
    miss is the KNOWN transition arithmetic (T_ec = 346; targets still moving at Q190 ⇒
    PE correctly nonzero) — a stage-6 wall-design note (T_ec-aware reversion horizons),
    not a machinery defect. All three negative controls fire.
  - ⚠ Harness lessons, each an instance of a recorded class: csv `gdp_pct` (LEVEL) vs pin
    `yhat_au` (GAP) is an object mismatch — the exhibit's cross-check caught it at
    6.09e-02 (§1.-49 class); a WARM-started maxit-3 negative control genuinely converges
    and cannot fire — restate COLD (§1.-56 class); the §1.-81 derived wall is needed on
    the BACKWARD Newton too (1e-9 is 0.54 ULP of AU_COE's scale — every backward sim that
    passed at 1e-9 passed on rounding luck); the `dynamic_backward_model_for_simulation`
    crash is Dynare 7.0's failure-REPORTING path for ANY backward Newton death, not only
    unmeetable tolerances.
- ⚠⚠⚠ **THE §1.-87 RULINGS ARE EXECUTED — `opts.trend` DEFAULTS TRUE, THE RULED `T_valid`
  CRITERION IS LIVE, THE LADDER IS REPORT-ONLY** (§1.-88; rule + before/after in
  `research/model_build/dd_twin_port/dd_twin_trend_flip_2026-08-22/`; verdict `EXECUTION: COMPLETE`, every battery
  move in the 3rd decimal).
  - ⚠⚠⚠ **A COLD FLAT GUESS DIVERGES UNDER THE TREND-ON DEFAULT AT T = 200** (relres Inf
    at maxit 500 — the trended solution is ~2.7× launch by Q200; sim1 has no line
    search), while T = 50 cold and every 50-quarter grow-continued rung solve in 7-8
    iterations to T = 400. **Use `model/pf_solve_ramp.m` for any PF solve without a warm
    guess.** ⚠ A SINGLE 200-quarter grow-continuation (T→2T) is ALSO too far — ramp the
    2T seeds too; ≤100-quarter extensions chain cleanly (measured 200→300→400).
  - The `tot_parking` verdict `T_valid` is the FINE partition under EXIT-WITHOUT-SETTLING
    (settling floor 1e-3 on late-window mean |dlog share|): trend-ON Q400, no share
    fires, T2/T3 preserved (Q400 ≥ T_ec 346); legacy launch-band values published beside
    it; the §1.-82 drift re-injection is the standing firing control (fires at Q30).
    Stated limit: the criterion guards against DIVERGENCE, not large settled
    recompositions.
  - PESTAR is NONZERO and structured trend-ON (real hosts g ≈ 5.25e-03/q = the derived
    common trend; PE* = ec·g/(1−(1−ec)β); drift-spread 0.16) — a constant terminal
    condition is correct BY MEASUREMENT, the ECB-(RE)BASE trends-outside-the-PV-sums
    device in AUSPAC form. LEG C 1.151e-04 vs the unwidened 1e-3, the SOLE wall.
  - **The phase-2 staged attribution is pinned to its historical TREND-OFF baseline as
    well as its horizons** (in-probe aH map + trend-OFF PESTAR): row 5 reproduces
    §1.-85's 8.137e-03 exactly. ⚠ Row 1 CONVERGED this run — the §1.-81 ULP coin flip
    landing the other side (3.492e-10 under the typed 1e-9); the row demonstrates the
    wall's invalidity from whichever side it lands.
  - `pf_gates_auspac` W1 restated (not widened): cold-vs-warm → two guess PROVENANCES
    (50q ramp vs chain via T = 100), agreeing 2.845e-14. Exhibit maxit-3 controls fire
    via divergence (Inf) under trend-ON.
  - ⚠ `run_gate_only.m` lacked `addpath(root)` since it was written — `pilot_gate` dies
    at its first `pval` call through that route (fixed; `run_parity.m` always had it).
    And the battery must invoke parity/gates through `run_parity.m`/`run_gate_only.m` —
    the standing does-not-compile trap.
- ⚠⚠⚠ **THE PER-BLOCK PRECONDITION IS NOT A FORMALITY — `ih`'s RATE/INFLATION/SLACK LEGS ARE ALL
  ZERO** (§1.-96, the `ih` state port; rule + memo in `research/model_build/dd_twin_port/dd_twin_ih_port_2026-08-22/`).
  Read off the compiled model, `ih_hat` has `a_ih_i = a_ih_pi = a_ih_u = 0` — the three legs a
  block like consumption loads are DEAD here and the live content is entirely housing-specific
  (user cost, dwellings-per-capita scarcity, the price-to-cost pair). **A composite built by
  analogy with consumption would have declared exactly the wrong states.** That is why the ruling
  makes the read mandatory PER BLOCK and not per family.
  - **The one newly constructible leg is `a_ih_hd` = 0.301 on `hd_gap`**, tied with the income
    loading as the largest live gap coefficient in the target. `a_ih_ph` and `a_ih_pnew` stay
    disclosed absences — there is no house-price index and no IH deflator anywhere in `data/`.
  - ⚠ **It enters RAW AND LAGGED, with NO forward PV anchor.** Consumption's live target carries
    `a_c_yh*pv_yh` (`:2140`); this one carries `a_ih_hd*hd_gap(-1)`. **Inventing a PV anchor here
    would be the exact MIRROR of §1.-90's error** — which was reading a companion-space encoding
    where the live model has a PV. The compiled model is authoritative in BOTH directions.
  - **The REALIZED law lives in `supply.mod`** (where `AU_KH` does), the **PERCEIVED** AR(1) in
    `dwelling.mod` for the companion, and the perceived one is DELIBERATELY NOT cherrypicked —
    the same convention `AU_I_GAP` already follows. The two persistences differ a lot and the gap
    is REPORTED, never assumed away: `au_hd_gap_ar_L1` = 0.9870 estimated against a ported
    `au_rho_hd` = 0.714. Different objects, so a comparator, not a conflict.
  - ⚠⚠ **Two ll components, two UNIT CLASSES, in one target** [superseded 2026-08-28]: this read
    "`a_ih_hd_w` = 0.301 with NO bridge (FRACTION both sides) three lines from `a_ih_uc_w` =
    −0.004966 which carries a `/100` because `AU_I_GAP` is PERCENT". ⭐ **M6 STAGE 7 STEP B
    RETIRED `a_ih_uc_w`**: the live dwelling target stopped substituting `AU_I_GAP` for
    production's `uc_h_gap` and now carries `au_ih_uc` on the FRACTION-class `AU_UC_H_GAP`, plus
    `au_ih_ph` on `AU_PH_GAP`. **The target is now uniformly FRACTION and carries no bridge at
    all.** ⛔ That does not retire the doctrine — it is exactly why the edit had to move the
    coefficient and the object *together*, since `a_ih_uc_w` on a fraction regressor is 100×
    under-weighted and nothing in the guard set would have caught it.
  - ⚠⚠⚠ **A MATERIALLY LOADED COMPONENT CAN MOVE THE STANDARD IRF BY ALMOST NOTHING, AND THAT IS
    NOT A WIRING FAILURE.** WALL 6 reads the new component at ratio 1.882 — LARGER than the
    incumbent user-cost component — yet parity 1's dwelling leg moved only 31.24 → 31.47 % of
    certified. Under a MONETARY shock scarcity moves second-hand and with the wrong sign for
    amplification: a tightening cuts building, the stock grows more slowly, scarcity RISES, the
    target RISES, and investment is partly OFFSET. It is a slow negative feedback (δ_h ≈ 0.7 %/q).
    **Measure a channel on the shock it is about**: `probes/hd_channel_probe.m` shocks population
    +1 % and reads +0.123 pp on dwelling investment against **EXACTLY 0.00000** with the loading
    zeroed — which measures, rather than asserts, that the transmission was previously ABSENT
    (the §1.-76 `eps_ustar` pattern). Reading "the port bought nothing" off parity 1 is the
    §1.-77 error.
  - ⚠⚠ **NAMED DEBT: THE AUSPAC NOW CARRIES POPULATION TWICE.** `AU_POP_L` and the population inside
    `AU_NSUP_L`/`AU_LSUP_L` come from the SAME labour-survey columns but are separate exogenous
    states; production has ONE `pop_bar` feeding both `ln_Leff_cyc` and `hd_gap`. So a shock to
    `AU_POP_L` is a SCARCITY-ONLY experiment and a lower bound on a coherent population shock.
    Wiring them together re-baselines every gate — not done, recorded.
  - ⚠ **`hd_gap`'s response to a permanent LEVEL shock is transient BY CONSTRUCTION** — it
    accumulates a GROWTH differential, so a level shift is a one-quarter spike decaying at
    `rho_hd`. The permanent level effect of population on housing runs through the SCALE anchor.
    Reading the decay as a weak channel is reading the wrong object.
  - **NAMED, not taken**: `data/dwelling_data_quarterly.csv` carries `K_dw_cvm_annual_june`, a
    DIRECT dwelling-stock benchmark, where `AU_KH` is anchored on nonfarm capital × a dwelling
    share. A better anchor exists; one change at a time.
- ⚠⚠ **THE +6 % BOOM IS THREE TARGET LEVELS, AND WALL T7 NOW READS IT** (§1.-104; `probes/ygap_level_probe.m`,
  memo `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_D.md`). The §1.-84 identity device on the LEVEL:
  consumption **+5.1 lp** (own level +11 % vs potential), mining investment **+3.3 lp** (+84 %, the §1.-82
  2.01× transition), exports **+2.8 lp**; non-mining investment −2.6, government −1.8; the demand remainder
  −0.2 (innocent). ELS-keyed targets inherit potential's GROWTH, their estimated constants decide where they
  LAND. `tot_parking` **WALL T7** (|mean AU_Y_GAP| over Q41-200 < 0.01) **fails at +0.0633 by design** and
  passes on history (−0.00011) — so `PARITY 2` reads `WALL FAILURE — T7 LEVEL WALL` until the §1.-104 step-3
  pay lands or C is ruled; T1–T6 unchanged. ⚠ A red parity-2 token is NOT a regression while that suffix is
  on it. ⛔ Step 3 (B-b the wage slack leg first; B-a re-basing; B-c rate channels; C disclose) is a ruling.
- ⚠⚠⚠ **THE AUSPAC'S NO-SHOCK PROJECTION IS A PERMANENT +6 % OUTPUT-GAP BOOM, AND NO WALL EVER READ THE
  LEVEL** (§1.-103; `probes/policy_drift_probe.m`, memo `research/model_build/dd_twin_port/dd_twin_d1_nairu_2026-08-22/FINDINGS_C.md`).
  Launch 2025Q4: `Y_GAP` −0.9 %, `U_GAP` +0.03 pp, `I_GAP` −0.18 %/q. With every residual zero the
  projection reaches **+14 % / −9.9 pp by Q21-40** and parks at **+6 % / −4.6 pp / cash-rate gap +3.3 %/q
  (≈ 13 %/yr) / inflation 1.4 %/q** — trend-ON and trend-OFF alike. The §1.-82 "stationary point" is
  stationary, not closed. `pilot_gate`'s mean-zero wall reads HISTORY; `tot_parking` reads SHARES; LEG C
  and every parity exhibit read DEVIATIONS — which is why every gate passes on it. §1.-83's d(Y_GAP)
  +0.118 %/q over fifty quarters IS this level; §1.-84 repaired the drift after it had accumulated.
  - The policy-gap drift that killed R-B3(a) (§1.-101) is the rule's SLACK leg (share 0.83): D1, not D3.
  - ⚠⚠ **§1.-93's "+6 % boom from the +10 % commodity shock" was the baseline itself** (same numbers to
    two figures) — a right conclusion for a partly wrong reason, the §1.-100 class.
  - **A drift repaired after a level has accumulated leaves the level; convert every settled drift into
    the level it implies before declaring a baseline usable.** ⛔ Design options in the memo, none taken.
- ⚠⚠⚠ **R-B3(a) — THE FINANCIAL/FX MCE EXTENSION — WAS BUILT, MEASURED AND KILLED AT LEG C; OPTION
  (b) IS PERMANENT** (§1.-101; rule + memo + `before/` in `research/model_build/dd_twin_port/dd_twin_rb3a_2026-08-22/`;
  `probes/rb3a_probe.m`, `probes/rb3a_termcond_probe.m`). `build_joint_mce(struct('fin',true))`
  rewrites the MCE variant's 10y to the model-consistent 40-quarter average
  `(1/40)Σ AU_I_GAP(+h)` (Form A; H READ from the block report; default **OFF**, `FIN_DEFAULT`).
  Feasible in the harness — compile, map, seed, **PESTAR fixed point UNCHANGED (17 iter, 0.58)**,
  LEG B 7e-16 with the jumper inside the FX loop — and the economics exactly as pre-registered:
  10y impact **+0.5149 → +0.4020** toward the certified +0.2753, dated-shock impacts **nonzero and
  declining in k** (0.4020 → 0.2915) where before they read exactly 0. **LEG C 1.510e-03 against
  the unwidened 1e-3** (before 1.177e-04) — the kill clause, fired as written.
  - ⚠⚠ **The kill is the DRIFTING POLICY GAP meeting a constant terminal continuation, not the
    EH object and not the jumper.** On the trend-ON no-shock baseline `AU_I_GAP(T+1)` is **+2.0 %/q
    and rising** (D1/D3); the 10y reads the path to T, so the T-solve's 10y sits **+0.81 %/q**
    above the 2T-solve's at Q200, and the PE sums carry the wedge back into the window. Continuing
    the gap at the rule's own ρ instead of flat makes it **WORSE** (4.090e-03) — it decays toward
    zero while the truth rises. Production's "91 % of the determinacy-ray margin" is a BK object;
    the stacked Newton met nothing of the kind.
  - ⚠⚠ **Dynare 7 LEAD auxiliaries carry NO `orig_index`, only `orig_expr`** (`'AU_I_GAP(1)'`,
    then `'AUX_ENDO_LEAD_356(1)'` down the chain). Resolve the led variable BY NAME and follow
    the chain; `pf_solve_auspac` now does, and sets every lead auxiliary's terminal column (the
    pre-R-B3(a) comment *"the sole lead is PE(+1)"* is false once leads > 1 exist — a model with
    `maximum_lead` = 1 after preprocessing can still bind 39 terminal values).
  - ⚠ **A COUNT is the wrong instrument for a map criterion** — K2 predicted "MCE-only +38" and
    read +39/+1 because `diff(log(AU_YER))` is `AUX_DIFF_461` in one model and `AUX_DIFF_544` in
    the other; the same 47 auxiliaries were reconstructed. §1.-81's lesson, met while writing a
    rule about it; the letter failed and is recorded, not re-scored.
  - **P-H4 refuted for a transferable reason**: a harness prediction reasoned from the NEW
    object's own truncation (the 10y's 40q window fits inside T) and ignored what READS it (the PE
    sums, all the way to T). Predict from the reader, not the object.
- ⚠⚠⚠ **CHECK T GAINED CLASS C (CAPABILITY CLAIMS) AND FOUND FIVE MORE STALE CLAIMS IN FOUR
  UNTOUCHED BLOCKS** (§1.-100). CLASS D and CLASS X read VARIABLE NAMES, so *"AUSPAC has no
  supply block"* was invisible — the blind spot §1.-99 named and met one session later. CLASS C
  pairs each capability phrase with the **ARTEFACT whose existence refutes it** (a block file, a
  driven variable, a compiled parameter, a bridge series), keeping the test mechanical. What it
  found: `imports.mod` calling the output gap *"NOT constructible … a NAMED DEBT, not a
  component"* while **its own target equation declares that component** (WALL 6 ratio 9.221, the
  strongest ll row in AUSPAC); `business_inv.mod`'s doubly-stale *"no supply block … accelerator
  on OBSERVED GDP"*; and `wages.mod` / `cutover_package.m` / `tot_parking.m` on *"no Taylor rule,
  no inflation target"*, all false since §1.-79.
  - ⚠⚠ **THE PATTERN IS SHARPER THAN "STALE COMMENTS", AND BOTH HALVES ARE WORTH CARRYING.**
    **THREE of the five sit in a file whose OWN CODE contradicts them** — each half true at a
    different time, never reconciled. **And TWO state a CORRECT CONCLUSION for a REASON THAT HAS
    SINCE DIED**: the nominal unit root is real (debt D3, unpaid — an anchor law that is itself a
    random walk in levels does not pin the level), but "no Taylor rule" stopped being why at
    §1.-79. **That second kind is the more dangerous — the conclusion keeps the paragraph looking
    right, so nobody re-reads the reason, and the next person to reason FROM it reasons from
    something false.**
  - ⚠ **A HARNESS DEFECT IN THE GUARD ITSELF**: CLASS C labels contained SPACES and the pin is
    whitespace-delimited, so **21 entries silently collided on the truncated key `…|no` and the
    guard PASSED while adjudicating almost nothing**. **A pin that truncates its own keys is a
    ratchet that ratchets nothing.** Labels are space-free slugs now; dead entries were pruned via
    the check's own advisory, which is the designed workflow.
  - **STILL NOT COVERED**: CLASS C only knows the phrases in its table. *"the O-target is built on
    observed GDP"*, *"a reduced-form AR"* name neither a variable nor a listed capability.
    **Extend the table when a fossil turns up; do not pretend the class is closed.**
- ⚠⚠ **A WHOLE-FILE `git checkout` REVERT IS NOT SCOPED TO THE CHANGE THAT MOTIVATED IT**
  (§1.-100). §1.-99's revert of the killed `n_nm` port also reverted that session's
  `employment.mod`/`employment.m` HEADER corrections, which were never about the port — and its
  FINDINGS claimed they were "kept corrected after the revert", **which was false when written**.
  A memo written before a revert cannot vouch for what survived it. Re-apply deliberately, and
  re-run the guard afterwards.
- **PRODUCTION'S TRADE BLOCKS ARE NOT PAC BLOCKS, so the per-block precondition does not apply in
  its usual form** (§1.-100). `dln_x` (`au_pac.mod:2966`) is a plain EC equation on `x_gap` and
  `dln_m` (`:2986`) a weighted composite; neither carries a `pac_expectation` or a belief-VAR
  target. **The reflex of reaching for a composite here would invent a block production does not
  have** — the same note `financial.mod` makes about the term structure. The honest analogue is
  production's EC **equilibrium levels**: `ln_m_ne_eq`'s three drivers are all present in AUSPAC
  (NULL PORT), while `ln_x_eq` is missing `w_x_res` = 0.5158 on mining capacity and `w_x_ag` = 0.1
  on agriculture — **61.6 % of the weight, already accurately disclosed in `exports.mod`**. A
  verification rather than a discovery, which is what a well-kept block should produce.
- ⚠⚠⚠ **A KIND-LL COMPONENT'S PERCEIVED PERSISTENCE HAS A CEILING, AND IT IS NOW BRACKETED BY
  MEASUREMENT AT (0.9775 WORKS, 0.9863 DOES NOT)** (§1.-99, the killed `n_nm` port). The
  population-growth port reached K6 green — WALL 13 at exact machine zero, the block's STRONGEST
  WALL-6 row at ratio 3.793 — and died at K7. The chain, measured end to end:
  **a near-unit-root component (perceived ρ 0.9863) makes the target track something close to a
  random walk ⇒ NLS answers by halving the host EC (`au_ecm_pac_n` 0.0717 → 0.0305) ⇒ the PESTAR
  fixed point is a contraction of modulus (1−ec)β, which goes 0.9097 → 0.9501 ⇒ the terminal
  condition no longer solves to the correctness wall** (relres 4.629e-16 → 1.262e-07, restored
  to 6.621e-16 by reverting). ⚠ **It is NOT the §1.-95 stopping-rule debt** — that is a ~12 %
  margin story and this is nine orders.
  - ⚠⚠⚠ **THE PRE-REGISTERED STATIONARITY KILL CLAUSE DID NOT FIRE, BY 0.0037.** The rule said
    "ρ ≥ 0.99 kills"; the estimate was 0.9863, so it passed and the ladder killed the port two
    rungs later for a consequence of exactly the persistence the clause was written to catch.
    **The clause was right about the risk and wrong about the number, and the number was a guess
    dressed as a threshold.** It is NOT restated to fire retrospectively — editing a rule after
    seeing its outcome is the one thing pre-registration exists to prevent. **Before declaring a
    kind-ll component whose state is near a unit root, read the bracket and expect the EC to
    move**, and check the PESTAR leg rather than only WALL 6.
  - ⚠⚠ **THE PERSISTENCE TERM, NOT THE WEIGHT, DECIDED EVERY WALL-6 SURPRISE THIS SESSION —
    THREE TIMES.** §1.-97's P-D predicted a row from the weight ratio and it landed far LOWER
    (h ∝ perceived ρ); §1.-98's `a_pQ_u` was excluded for six sessions on a weight argument and
    passed the contribution test; §1.-99's P-N4 predicted a row BELOW `AU_Y_GAP`'s from
    population growth's small standard deviation and it landed ABOVE (3.793 vs 2.357), because a
    near-unit-root state mints a very large h. **Predict a WALL 6 row from ρ, never from w.**
  - **`a_n_pop` = 1 is now a MEASURED debt rather than an unavailable one**, and `a_n_rw`'s
    "immaterial at 1.6e-4" is an unretired raw-coefficient exclusion of the §1.-98 class.
- ⚠⚠ **OMITTING A REALIZED LAW FROM A BLOCK'S `cherrypick` LIST DOES NOT FAIL LOUDLY** (§1.-99).
  It surfaces only as `res_AU_<X> ABSENT from the inverted residuals` inside the identity wall
  that guards that state — which is exactly how WALL 13 caught it on its first run. That is the
  §1.-96 rule ("a new state owes a new identity wall") earning its keep on its fourth instance,
  and the reason the rule is not a formality: without the wall the state would have entered the
  joint model undefined and the failure would have surfaced somewhere far away. The lesson is
  written beside `supply.m`'s list, which now carries TWO such laws (`AU_HD_GAP`, and `AU_DPOP`
  in the killed attempt).
- ⚠ **CHECK T'S BLIND SPOT IS REAL AND WAS MET ON THE VERY NEXT BLOCK** (§1.-99).
  `employment.mod` recorded the population leg as not ported because *"the bridge carries no
  population trend"* — false from §1.-96 — and Check T could not see it, because the sentence
  names no `AU_*` variable. The guard's stated limit, met in practice one session after it was
  written. **When a block gains a new bridge series, grep the OTHER blocks for the sentence that
  said it did not exist** — Check T covers the variable-named half of that job and no more.
- ⚠⚠ **EVERY LIVE COEFFICIENT NOW CARRIES A PROVENANCE TAG, AND A GUARD READS IT BACK —
  `aux/check_provenance.py` (CHECK V, §1.-102; roadmap stage 4's exit criterion, MATLAB-free, ~1s).**
  The LIVE set is `simulation/estimation/*/parameter-values.inc` (what `aggregate()` writes — never a
  `.mod` placeholder); each parameter is classed ESTIMATED / IMPOSED / PORTED / DERIVED / MINTED from
  the block reports' labelled sections; the printed value must be the live one; an untagged
  parameter is a ratcheted failure (`aux/provenance_pin.txt`). **Run it after any block re-run.**
  - ⚠⚠ **Its first run found a SILENT PORT 12 sessions old** — `au_ibm_leff` = 1 (production's unit
    `ln_Leff_cyc` loading, §1.-77) reached the joint model named only in running prose — **and a tag on
    a value that was not live**: `business_inv`'s report listed `au_rkb_ar_L1` = 0.5073 under
    `estimated:` while the live value is `financial`'s 0.2498. Same name, two objects (the block's
    PERCEIVED companion law vs the REALIZED one) — the `pval`/`pval_block` trap, in a tracked report.
    **A "perceived companion law" header now marks such lines as not-a-live-claim.**
  - Tags belong in the block GENERATOR, not in the pin; the pin is the ratchet and ships EMPTY.
  - STATED LIMIT: the IMPOSED/PORTED split is label-derived (a continuation line can move the mode);
    the test that matters — tagged, and at the live value — does not depend on it.
- ⚠⚠⚠ **THE AUSPAC NOW HAS A PROSE GUARD — `aux/check_auspac_claims.py` (CHECK T) — AND ITS FIRST
  RUN FOUND FOUR MORE STALE CLAIMS** (§1.-98). It is production's Check E for the mirror-image
  claim: "X has no driver / is driven by its own residual alone", resolved against the compiled
  joint model's own equations. **TWO CLASSES, and the split is what makes it work rather than
  noisy**: CLASS D ("no driver at all") is violated by ANY driver; **CLASS X ("is exogenous /
  held fixed") is violated only if the TRANSITIVE closure reaches something non-exogenous** —
  a first draft tested non-emptiness for everything and false-positived on `supply.mod`'s
  correct `AU_ELS_L is exogenous` and `AU_NSTAR_L is exogenous`. Detection is deliberately
  over-inclusive (Check M's doctrine) and every candidate is adjudicated once in
  `aux/auspac_claims_pin.txt`, **keyed on a hash of the NORMALISED CLAIM TEXT — reflowing keeps
  the verdict, REWORDING retires it**, because rewritten prose is a new claim. Its negative
  control re-runs the LIVE detector over the verbatim §1.-72 sentence (so what fires is the real
  machinery, not a mock) and its ratchet was tested by appending a synthetic claim.
  - ⚠⚠⚠ **THE MOST INSTRUCTIVE OF THE FOUR IT FOUND: `prices.mod` argued at length against
    wiring `AU_HH_DIR` as `AU_COE/AU_PQ` because "AUSPAC has no wage block" — and §1.-74 built
    the wage block AND made `AU_HH_DIR` exactly that identity** (`simulation/identities/model.inc:14`).
    **The paragraph set its own closing condition ("this closes when wages migrate"), the
    condition was MET, and nobody came back to the sentence. A conditional written into a
    comment is a promise nothing in the repo collects on.** The other three: `dwelling.mod`'s
    "the 10y … is still absent" and "AUSPAC has no supply block", `dwelling.m`'s "It is NOT a
    term structure". All corrected in place with the false sentence quoted and dated.
  - **STATED LIMITS**: it reads VARIABLE NAMES, so a claim phrased in English ("built on
    observed GDP", "a reduced-form AR" — both ALSO stale at §1.-97) is invisible; it tests
    driver-set NON-EMPTINESS, not magnitude; it reads the GENERATED joint model.
- ⚠⚠⚠ **TWO COMPONENTS CAN SIT AT THE SAME WALL-6 MARGIN FOR OPPOSITE REASONS, AND THE
  DIFFERENCE IS WHAT MAKES A RAW-COEFFICIENT ARGUMENT UNSAFE** (§1.-98). AUSPAC's two thinnest
  components: `AU_PI_GAP` weight 7.0e-05 at perceived ρ **0.2092** → h 8.44e-04 → ratio
  1.281e-03 (**the PERSISTENCE is small**); `AU_U_GAP` weight **−2.1e-06** at perceived ρ 0.9200
  → h 2.4323e-02 → ratio 1.268e-03 (**the WEIGHT is small**). `a_pQ_u` had been excluded since
  §1.-75 on "about 1:2000" — **the right intuition about the weight and the wrong instrument for
  the question**, because a contribution is weight × h × std and **h could not be computed
  without declaring the component**. Declared on a rule committing BOTH ways; WALL 6 read
  1.268e-03 and it was KEPT. ⚠ `a_pQ_u_w` = `a_pQ_u`·0.01/100 carries **TWO bridges — the only
  weight in AUSPAC that does** (fraction→pp AND percent→log-level): a 10,000× waiting to
  happen, written visibly at the weight.
- ⚠⚠ **DERIVE PORTED CONSTANTS, NEVER TYPE THEM — AND THE COST OF TYPING THEM IS MEASURED**
  (§1.-98). `prices.mod` typed three target weights as decimal literals where `consumption.m`
  has derived its from `model_object.json` since §1.-90, and one had already drifted:
  `a_pQ_y_w` typed 0.000738 against a derived 0.00073756432 (**5.907e-04 relative**). All four
  are now derived, with `.mod` placeholders kept only so the block compiles standalone and
  `prices.m` asserting each within **1e-3 RELATIVE** — a typo guard, deliberately NOT an equality
  test, because an equality test would re-freeze exactly the drift the change removes.
  ⚠ A `<- MOVED` marker written as "delta ≠ 0" flagged two 1e-16 rows on its first run — a false
  claim in a tracked artefact, in the same session that was about false claims in tracked
  artefacts. Threshold now 1e-12 relative.
- **A PROSE-ONLY EDIT IS A TESTABLE CLAIM, SO TEST IT** (§1.-98). The Check-T comment corrections
  were run through the full pilot ON THEIR OWN before any numeric change, and every gate number
  and every block estimate came back **unchanged**. That made the weight derivation that
  followed attributable instead of confounded, and it costs one battery run.
- ⚠⚠⚠ **EVERY CROSS-STATE h IN THE AUSPAC'S MINTED VECTORS IS EXACTLY ZERO, AND THAT IS WHY A
  LIVE TARGET WEIGHT CAN BUY ALMOST NO FORWARD SUM** (§1.-97, measured; the `pQ_nm` port). The
  AUSPAC's `var_model` companions are **diagonal AR(1) systems** — each perceived law reads only
  its own lag — so a component's minted `h` is a function of that state's **own perceived
  persistence** and nothing else. Measured inside one block: `AU_PIW_GAP` ρ 0.0117 → h 3.62e-05;
  `AU_PI_GAP` ρ 0.2092 → h 8.44e-04; `AU_Y_GAP` ρ 0.7316 → h 8.72e-03; `AU_I_GAP` ρ 0.9775 →
  h 3.89e-02. **A PAC expectation is a discounted forward SUM, so a state the agents believe
  mean-reverts in ~1.3 quarters contributes almost nothing to it however large its target
  weight** — `a_pQ_pi_w` is one third of `|a_pQ_i_w|` and its WALL 6 contribution is **107×
  smaller**. Consequences, both measured this session:
  - the `pQ_nm` inflation-gap component passes WALL 6 at **ratio 1.281e-03 against the 1e-3
    wall — a 28 % margin, the THINNEST of any declared component in AUSPAC.** It is a PASS and
    the wall was NOT widened; it is recorded so a later re-estimate of `au_pq_pigap_ar_L1`
    firing the wall reads as a known-marginal row, not a surprise;
  - production's frozen `h_pac_ib_nm` loads **`u_gap` at +0.0735**, three times `ib_hat`'s own
    +0.0237, because production's companion is a genuine multivariate VAR. ⚠ **AUSPAC cannot
    load it anywhere, and declaring it as a target component would be the Check-J
    invented-weight error** — `ib_hat` carries no `u_gap` loading at all. This is the scoping §5
    **STATE question** ("grow the states or justify the reduced companion per block, measured");
    `pQ_nm`'s is now justified, **sized**, and named.
- ⚠⚠⚠ **A `pac_target_info` PRECONDITION TABLE READ FOR WHAT TO WIRE, AND NEVER FOR WHAT WAS
  LEFT OVER, HIDES A LIVE LOADING INDEFINITELY** (§1.-97). `prices.mod` and its block report
  both LISTED `a_pQ_pi` = 0.007 in the precondition table from the day the block was written,
  and the report's "NOT PORTED" line named only "the u_gap, output-gap and GST legs" — so the
  leg sat in **neither the ported set nor the disclosed-absent set for three sessions**. Nothing
  in the battery can see that: a leg never mentioned produces no artefact to check, and WALL 6
  only inspects components that were declared. **The fix is structural and cheap — every block
  now carries an explicit WHERE-EACH-LOADING-ENDED-UP table in both the `.mod` and the report,
  so the precondition is a bijection and not a checklist.**
- ⚠⚠ **RE-VERIFY AN INHERITED EXCLUSION IN THE WALL'S OWN UNITS, BECAUSE A RAW-COEFFICIENT
  ARGUMENT IS NOT WALL 6's TEST** (§1.-97). `prices.mod` had excluded `a_pQ_u` since §1.-75 on
  "−2.1e-6 against 4.367e-3, about 1:2000". WALL 6 is a **CONTRIBUTION** test, `|w·h| × std`,
  and a raw-coefficient comparison is the exact percent-vs-fraction shortcut it exists to
  refuse. Redone in the wall's units the ratio is **1.998e-03 — ABOVE the 1e-3 wall**, and above
  the newly-ported component's own 1.281e-03. **Verdict: NOT confirmed and NOT refuted** — the h
  is an upper bound because nothing in the block estimates `AU_U_GAP`'s perceived law, and
  settling that means declaring the component, which is the decision. Not acted on in the same
  pass as the port (§1.-78); the named first candidate for the next price-block pass. The
  ECONOMICS from §1.-75 survives (the price target responds to slack an order of magnitude less
  than to wage inflation); only the quantitative immateriality claim is withdrawn.
- ⚠⚠⚠ **THE PARITY REPORTS' ATTRIBUTION PROSE IS THE LEAST-GUARDED TEXT IN THE AUSPAC, AND IT HAS
  NOW BEEN WRONG TWICE** (§1.-97). `parity/monetary_irf.m` asserted *"NONE of that response comes
  from a rate channel … `AU_RKB_GAP`, whose law in AUSPAC is driven by its own residual alone.
  THERE IS STILL NO TERM STRUCTURE IN THE AUSPAC"* — true at §1.-72/-73, **false from §1.-74**,
  and left standing for five sessions **while the same report's WALL P13/P14 read AUSPAC's own
  10y response three screens above it.** Two more in the same file: the O-target "built on
  observed GDP" (false since §1.-77 — `AU_YER` is not even a declared exogenous of the block)
  and "AUSPAC's policy process is a reduced-form AR" (false since §1.-79). All corrected in
  the GENERATOR, superseded readings dated not deleted, replacement text reading its numbers
  from the live `M_` via `pval` so it cannot go stale the same way. ⚠ **Three guards read that
  file's NUMBERS every run and not one reads its PROSE.** Production answers this class with
  `check_structural_claims.py` (**Check E**); **AUSPAC has no analogue — NAMED, not built.**
  ⚠ Practical rule meanwhile: **when a block gains a realized law, grep every parity generator
  for the sentence that said it did not have one.**
- **MEASURE A CHANNEL ON THE SHOCK IT IS ABOUT — AND THAT SHOCK IS NOT ALWAYS A DIFFERENT ONE**
  (§1.-97, sharpening §1.-96). `hd_channel_probe` needed a POPULATION shock because scarcity is
  a slow negative feedback a monetary shock moves only second-hand. `rkb_channel_probe` uses the
  **monetary** shock, because a user-cost channel is precisely what a monetary shock is for; and
  `pigap_channel_probe` uses a **cost-push** shock, because backward indexation governs
  inflation PERSISTENCE and not the impact response to a policy shock. **The rule is "pick the
  instrument the term is about", not "always pick a non-standard shock."** All three take the
  loading-zeroed counterfactual as the control and restore the override with an asserted check.
  ⚠ In `rkb_channel_probe` the two channel shares do NOT sum to 100 % and the probe says so:
  each counterfactual is a full re-solve and the channels interact through the demand identity.
- ⚠⚠⚠ **`dynatol.f` IS A STOPPING RULE; `d.relres` IS THE CORRECTNESS TEST — AND THE GATE NOW
  SAYS SO** (§1.-95, the principal's R-S2 ruling; rule + memo in
  `research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/DECISION_RULE_RS2.md` / `FINDINGS_RS2.md`).
  `pf_solve_auspac`'s header had stated this doctrine since §1.-81 and only the GATE had never been
  moved onto it: `pf_phase2_probe` asserted on Dynare's absolute `status`. §1.-94's scale-hygiene
  pass made that untenable — the `max(1e-9, 8*eps(scale))` wall collapsed onto its typed floor and
  the seed stalled bit-exactly for 195 iterations at a relative residual of 2.2e-12, comfortably
  inside the RELWALL that had gated LEG B all along.
  - **New `opt.tolmode = 'relative'`**: `dynatol.f = TOL_REL*scale`, `TOL_REL = 1e-12`, stated
    before the runs and NOT tuned to them. `'derived'`/`'absolute'` are UNTOUCHED. The live legs
    of `pf_phase2_probe` and all four solves in `pf_exhibit_setup` use it; the gates are
    `d.relres < RELWALL` (1e-10, unchanged), with `ok`/`absres`/`tolf` reported beside.
  - ⚠ **Dropping the `max(1e-9, ...)` floor is MEASURED WRONG, not a fix**: at the failing rung
    `8*eps(1.497e4)` = 2.66e-11, TIGHTER than the 1e-9 that already failed. The old wall was
    always relative at ~1.78e-15 and only passed because the units were 1000x too big.
  - **Result**: the 195-iteration stall converges in **7**, to a correctness residual of 6.297e-16.
    `PF PHASE-2: PASS`, LEG C **1.178e-04** under the UNWIDENED 1e-3, §6.3 `ALL WALLS PASS`, every
    negative control still firing.
  - ⚠⚠⚠ **A RECORD PINNED BY AN ABSOLUTE TOLERANCE CANNOT SURVIVE A UNITS CHANGE, EVEN IF THE CODE
    COMPUTING IT DOES NOT MOVE.** `pf_phase2_probe`'s staged attribution pinned rows 1-2 as "typed
    1e-9 FAILS / the derived wall RESCUES it" — statements about a model whose largest scale was
    1e7-1e8. After §1.-94 the two modes are the SAME wall and both stall above it (bit-exactly
    1.41176e-09 for 198 iterations, in the one leg that had been pinned). The table is RESTATED
    and the restatement is FALSIFIABLE: every row runs the stopping rule, **rows 1 and 2 must now
    be IDENTICAL** (checked in-probe, reads 0.000e+00, and sets `allpass`), the DIMENSIONLESS
    LEG C column is the part that crosses a units change, and the abs-resid/wall/iter columns are
    labelled not-comparable with the published vintage cited. **Pin a record to a model VINTAGE,
    not merely to a horizon and a baseline** — row 5's LEG C moved 8.137e-03 -> 9.836e-03 and the
    cause is the LIVE STATE PORT (AUSPAC-PF consumption peak moved +23% over the same interval),
    not the wall.
  - ⚠ **NAMED, NOT FIXED**: `TOL_REL` normalises by `max|endo|` while `relres` normalises PER
    EQUATION, and that ratio runs to ~87 here — so 1e-12 permits a relative residual up to the
    correctness wall itself, and §6.3's SR/E2 solves land at 8.76e-11 / 9.05e-11 against 1e-10.
    Tightening is not free (1e-13 is BELOW the reachable floor). A per-equation stopping rule is
    the principled answer and `options_.dynatol.f` is a single ∞-norm scalar that cannot express
    one — the §1.-93 B1 tension one level milder.
- ⚠⚠⚠ **THE AUSPAC IS ON A HYGIENIC SCALE, AND WHAT THAT PAID FOR** (§1.-94, the principal's
  ruling **S** on §1.-93; rule + before/after + memo in
  `research/model_build/dd_twin_port/dd_twin_scale_hygiene_2026-08-22/`; new `probes/scale_inventory.m`,
  `probes/scale_map_check.m`, `probes/pf_stall_probe.m`). `options_.dynatol.f` is an ABSOLUTE
  ∞-norm residual tolerance, so the typed 1e-9 is a wall only while every equation's own
  variables are small enough that 1e-9 sits ABOVE the double-precision floor `8*eps(S)`.
  Measured before the pass: the vector spanned **12.4 orders** and **7 of 162** variables had
  `8*eps(S)` above the typed wall, so their equations could not be solved to it at all.
  - **TWO NAMED BRIDGES, ONE PER SERIES, AT `data/build_dbase.m`**: `M_PER_BN` = 1000
    (`$m -> $bn`: every cvm flow, `AU_COE`, the ABS capital anchor) and `PER_MILLION` = 1e6
    (`persons -> millions`: `AU_N` and the head-count log trends). Everything derived —
    `AU_ABS`, `AU_REST_DEM`, `AU_HH_DIR`, `AU_W`, the CES, `AU_IAD_L` — INHERITS the units.
    **Writing a second division into a derived object is the double-bridge error.**
  - ⚠⚠⚠ **THE PIM `/1000`s ARE GONE.** `blocks/supply.mod`'s two accumulation identities and
    `build_dbase.m`'s `pim_stock` carried `/1000` because the stocks were `$bn` and the flows
    `$m`. The flows are `$bn` now, so that bridge is `/1` — the §1.-84 `ik_closure_probe` was
    declared VOID on exactly this class. WALL 7 asserts it to machine zero.
  - ⚠ **`AU_N` IS MILLIONS AND `AU_W` IS `$'000 PER EMPLOYEE PER QUARTER` (≈24 at launch).**
    That unit is not cosmetic — it is the two bridges COMPOSING, and the composition is what
    keeps `AU_COE = AU_W*AU_N` true and the price target's ULC object
    `log(AU_W) - AU_PROD_TR` INVARIANT (both sides shift by +log 1000). `AU_EFF_L` shifts
    **+log(1e6)** and `AU_LSUP_L` **−log(1e6)**, which is why `AU_ELS_L` (`supply.mod:148`) does
    not move at all. If a future edit breaks either composition, `probes/scale_map_check.m` is
    the thing that says so.
  - **`S_max` 2.73e+08 -> 2.73e+05; 0 of 162 above the typed wall; span 12.4 -> 9.4 orders.**
    ⚠ The largest scale was **`AU_COE`, not `AU_N`** — a NOMINAL flow growing 776x over `T_ec`
    against `AU_N`'s 4.9x — and the equation it floors is the level identity
    `AU_COE = AU_W*AU_N` (`simulation/identities/model.inc`). The §1.-93 driver predicted `AU_N`
    and was refuted by the inventory; recorded, not re-scored.
  - **What it bought, measured**: `pilot_gate` WALL 2 1.164e-10 -> **2.274e-13**; `govt_shock`'s
    demand identity 1.382e-10 -> **7.816e-14**; **`tot_parking` `T_valid` 400 -> 520** (the 520
    rung had died at Q457 since §1.-82); and on the re-applied §1.-90 state port **`PROBE A:
    FULL HORIZON`, D = 347 of 346 at the UNCHANGED typed 1e-9** — the §1.-90 kill's death
    quarter is gone with nothing loosened. Every O-target constant moved by EXACTLY
    `-log(1000)`; `au_emp_tar_const` moved by `log(1e6)*(au_emp_scale - 1)` and closes to ten
    significant figures; `au_consumption_tar_const`/`au_imp_tar_const` did NOT move because
    their drivers carry an elasticity imposed at 1. The eight-leg `monetary_irf` exhibit is
    CONTENT-IDENTICAL.
  - ⚠ **A DERIVED WALL FROZEN INTO A LITERAL BECOMES A SILENT WEAKENING WHEN THE UNITS MOVE.**
    `pilot_gate` WALL 2 was `1e-9*1e5` — "1e-9 relative on cvm levels ~1e5". Left alone it
    would have been 100x looser in the terms it was written in. RESTATED (not widened) to
    measure the identity's own scale, and both numbers are printed so the change is visibly a
    TIGHTENING: 1.000e-04 -> **6.940e-07**.
  - ⚠⚠⚠ **AND THE SAME CLASS SURVIVES ONE LEVEL DOWN, IN THE PF HARNESS — NAMED, NOT FIXED.**
    `pf_solve_auspac`'s wall is `max(1e-9, TOL_ULP*eps(scale))`. The `max`'s 1e-9 floor was inert
    only because the scale was unhygienic; it now BINDS, and `pf_phase2_probe`'s PESTAR seed
    ramp stalls bit-exactly at 3.9788e-09 (rung 100, 195 iterations). `pf_stall_probe` measures
    why: the **absolute** residual is essentially UNMOVED by the rescale (3.725e-09 -> 3.9788e-09,
    same equation `AU_COE`) while the wall fell 5.960e-08 -> 1.000e-09, and AUSPAC's OWN stated
    assertion — the RELATIVE residual — passes its 1e-10 wall on **both** sides
    (2.197e-14 -> 2.2124e-12). ⚠ **Do not "fix" this by loosening**: every candidate is looser at
    the failing rung, and dropping the floor is MEASURED WRONG (`8*eps(1.5e4)` = 1.5e-11, tighter
    still). It is a wall redesign and it is the principal's — ⛔ R-S2 in the §1.-94 memo. The
    standing doctrine it should land on is already written in `pf_solve_auspac`'s own header: the
    correctness assertion is `d.relres`, not Dynare's absolute `status`.
  - **STATED LIMIT, disclosed in the rule before it was measured**: the fix is HORIZON-BOUNDED.
    `AU_COE` is nominal and the price level has a unit root (D3, disclosed at §1.-91), so it
    grows ~1.93 %/q forever: post-rescale the typed wall is valid at `T_ec` = 346 (margin 2.1x)
    and at the ladder's working Q400 (margin 1.07x), and stops being valid around Q460. No
    absolute tolerance can be valid at every horizon against a unit root; the standing answers
    are the PF side's RELATIVE residual and paying D3, neither of which is in scope here.
    Choosing an unnatural unit (`$tn`) to buy horizon the unit root will eat anyway would be
    scale hygiene as cosmetics.
- ⚠⚠⚠ **THE POLICY RATE WAS THE WRONG OBJECT FROM §1.-70 TO §1.-78, AND CORRECTING IT WAS WORTH
  NINE TENTHS OF THE AUSPAC'S MONETARY TRANSMISSION** (§1.-79, measured). Production's `i_gap` is the
  **NOMINAL** cash-rate gap (`au_pac.mod:110`, `:2261`; where it wants a real rate it writes
  `i_gap - pi_au_gap` out, `:1788`). AUSPAC's `AU_I_GAP` was an **ex-post REAL** gap, under a
  header in `build_dbase.m` asserting *"Same object class as production's belief state i_gap"* — so
  every block loading it at `a_c_i` / `a_ih_uc` / `a_pQ_i` was applying a nominal-rate coefficient
  to a real-rate state. **How it survived four sessions of parity work is the lesson: under a
  MONETARY shock the two objects move together, so every sign leg parity 1 tests passes either
  way.** They come apart under an INFLATION shock — which AUSPAC could not construct because it
  had no inflation target. The defect and the thing that would have exposed it were the same
  missing block. Measured on the correction alone, before the rule was added: the two objects
  correlate **+0.594**, and the realized policy law's persistence went from an AR(2) summing to
  **0.663** to one summing to **0.9665** (production's `lambda_i` = 0.9576) — **the ex-post real
  rate was contaminated by realised quarterly CPI noise, which was destroying the policy state's
  persistence.** Consumption's monetary response: **10.36% → 134.86% of certified**. §1.-74's
  attribution of the chronic 1–11% magnitudes to "no Taylor rule, reduced belief companions" was
  wrong about the dominant cause. **The fix is production's own anchor** — `ibar` AR(0.985) to
  `i_ss`, `pibar_au` at `lambda_pibar`/`omega_pibar`/`pi_ss_au` — with all five constants READ from
  `auspac/ported/model_object.json`, never typed. ⚠ `ibar` is NOT wired to `pibar`: register §5.47
  ruled that Fisher wiring "not worth doing".
- **THE TAYLOR RULE IS LIVE, ESTIMATED, AND ITS FREE ESTIMATES LAND ON PRODUCTION'S** (§1.-79).
  Production's form verbatim (`au_pac.mod:2291`), B1's activity leg on the unemployment gap,
  estimated in REDUCED form because `dyn_ols` is linear in parameters and `(1-rho)*alpha` is not.
  Recovered: `rho` **0.9616** vs `lambda_i` 0.9576; `beta_u` **0.5954** vs 0.6440; `alpha`
  **1.0700** vs a calibrated `alpha_i_live` 0.3001 — and 1.07 is essentially production's own
  commented-out `alpha_i_live = 1.04` [superseded] — a DEAD line in `au_pac.mod` reading
  `// Taylor-principle live inflation response`; the LIVE value is 0.3001.
  ⚠⚠ **The 100× bridge is ABSENT and its absence is the correct port**: production writes
  `100*u_gap` because ITS u_gap is fraction class; AUSPAC's `AU_U_GAP` is already pp.
  ⚠ The slack leg is written with a **PLUS** and expected to estimate negative, so a wrong-signed
  estimate cannot be disguised by the parameter's name — the `fx_ok` lesson on a new leg.
- ⚠⚠ **TWO PREDICTIONS THIS PROJECT MADE ABOUT THE TAYLOR RULE WERE FALSIFIED BY MIGRATING IT**
  (§1.-79), and both are recorded rather than restated. (a) §1.-78 attributed `tot_parking` WALL T6
  to the missing rule; the rule cut the residual by two thirds (4.085e-02 → 1.474e-02) and the
  slack divergence with it (−2.6038 → −0.9240pp) **and T6 still fails**. A rule can lean against a
  gap whose reference object is exogenous to the shock but cannot close it: trend employment is
  population × trend participation × (1 − NAIRU/100) and the NAIRU is an exogenous AR(0.97), so a
  commodity boom moves actual employment and not the object it is measured against. **The debt
  moves to "the NAIRU is not structural" (§1.-76).** (b) §1.-75 predicted parity 3's crowding-out
  legs would "close when a rule migrates". They did not. The rule reacts correctly (policy rate
  +0.3332 %/q @Q31) and is simply not enough. **The attribution moves from "no policy reaction" to
  "the rate channels the reaction must work through are too weak"** — the same object as business
  investment's 6.2% monetary magnitude.
- ⚠ **A CONTROL WHOSE PREMISE IS WRONG MUST BE RESTATED, NOT WIDENED — three times now** (§1.-74's
  T4, §1.-76's T6, §1.-79's EH control). `financial.m` required the truncated 40-quarter policy-path
  sum to match the ANALYTIC INFINITE sum within 1%. At the rule's `rho` = 0.9616 it fired. But the
  model USES the truncated sum, because a 10-year rate genuinely IS a 40-quarter average; only "the
  truncation is numerically adequate" is a requirement, and "the 40q average equals the infinite
  average" is false economics at any realistic smoothing parameter. Asserting it would force the
  rule's persistence DOWN to make a wall pass. Replaced by a control on the MACHINERY (the matrix
  recursion vs an independent forward iteration) with the span disclosed: a 10y rate covers 79.1%
  of the expected path.
- ⚠⚠⚠ **A LEVEL GAP IN A GROWTH EQUATION CLOSES A POSITIVE FEEDBACK LOOP, AND IT WAS THE
  BASELINE'S REAL PROBLEM ALL ALONG** (§1.-78, measured). §1.-77 shipped the business-investment
  accelerator as `au_binv_ygap*AU_Y_GAP(-1)` — the LEVEL of the output gap — and disclosed one
  deviation from production: the LAG. **That was the wrong deviation to name.** Production's
  business-investment host reads the CHANGE in the gap, lagged (`au_pac.mod:2231`); its DWELLING
  host reads a CHANGE contemporaneously (`:2185`). §1.-77 took the timing from one host and the
  object from neither. `au_pac.mod:2185` states the doctrine in production's own words, about the
  leg production retired for exactly this reason: *"in a growth equation a level gap implies a
  long-run level effect OUTSIDE the target"*. Measured by parameter override on one compiled
  model, `T_valid` on `tot_parking`'s own definition:

  | import elasticity | accelerator | `T_valid` |
  |---|---|---|
  | 1.6407 (free) | LEVEL | 132 |
  | 1.0 (imposed) | LEVEL | **34** |
  | 1.6407 (free) | OFF | 162 |
  | 1.0 (imposed) | OFF | 163 |

  **Read the last two rows first: with the loop cut, the import elasticity barely matters
  (162 vs 163).** The over-unit elasticity was *damping* an instability this leg creates, not
  causing one — so §1.-77's attribution of the degenerate baseline to "the ESTIMATED import
  elasticity on absorption (1.73)" is **REFUTED by measurement**, and imposing 1 on top of the
  level form collapses the baseline to Q34. The fix is a PORT: production's object at
  production's lag. **RULE: a level of a model-endogenous gap belongs in a growth equation only
  where the theory is a Phillips curve** — AUSPAC's wage host loads `au_w_slack*AU_U_GAP(-1)`,
  which is production's own form and is correct. Everywhere else, load the CHANGE.
- **THE IMPORT SCALE DRIVER IS PRODUCTION'S I-O INDEX, AND THE ELASTICITY IS IMPOSED AT 1**
  (§1.-78, principal ruling). `AU_IAD_L` is AUSPAC's port of `ln_d_iad_ne` (`au_pac.mod:3003`):
  weights are import-content-weighted expenditure shares `mu_i*w_i / Σ mu_j*w_j`, and the
  reconstruction reproduces production's compiled `w_iad_ne_*` **bit for bit** (block report
  CHECK A, |diff| = 0). Two things worth carrying forward:
  - ⚠ **The `q_iad_*` intensities carry ZERO aggregate elasticity.** Every one of them is a
    DERIVED RESIDUAL pinned so the value-weighted average is exactly 1 (`au_pac.mod:1655`,
    `:1663`, `:1753`), so they redistribute import content across sub-components and nothing
    else. The prompt's claim that they make the index "grow FASTER than raw absorption by
    construction" does not follow, and AUSPAC's inability to build the sub-splits costs it
    only the composition refinement. What actually differs from raw absorption is the
    `w_iad_*` — government at 0.0833 against a 22.9% expenditure share, and exports at 0.1316
    against zero.
  - ⚠ **Fold the `ig` leg, do not drop it.** Dropping general-government GFCF puts the weights
    at 0.9543 and silently turns "impose 1" into "impose 0.954". Gate WALL 10 and the block
    report's CHECK B are the two guards.
- ⚠⚠ **PORTING A TARGET DRIVER WITHOUT ITS STOCK-FLOW CLOSURE IS A HALF-PORT, AND IT
  DESTABILISES** (§1.-77, measured). Production's `ib_hat` scales with CAPITAL-INCLUSIVE
  potential `ln_QN_nm_cyc`; that form was tried in AUSPAC and business investment's share of
  GDP passed 2× its launch value by **Q128** and reached **13×** by Q520. The driver is not the
  problem — the missing restriction is. Production ties the investment FLOW to the capital
  STOCK through the BGP loading `dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)`
  (`au_pac.mod:2364`), so its deepening loop has a fixed point; AUSPAC drives a flow toward a
  LEVEL target with no I/K restriction anywhere, so the same driver compounds. AUSPAC uses
  the EXOGENOUS labour trend instead — the form production's own comment describes — and an
  I/K stock-flow closure is a NAMED DEBT.
- **A declared-but-unread `varexo` is a HARD PREPROCESSOR ERROR in Dynare 7**, not a warning:
  `ERROR: AU_YER not used in model block`. That is a free liveness check and worth knowing — it
  is the mirror of what `find_dead_names.py` has to work to establish on the production side.
  (An unused *parameter* is only a warning, so the check is one-sided.) Met at §1.-77 when the
  business-investment scale driver moved from observed GDP to potential output and `AU_YER`
  stopped being read.
- ⛔ **§1.-107's LEG B KILL IS VOID ON THE CURRENT HARNESS — AND THE PASSING POINT IS NOT ROBUST**
  (§1.-114). LEG B was the actual kill of the carried-residual convention (5.153e-10 vs a 1e-10
  wall). Reproduced here to four digits — ⚠ **which took an explicit `tolrel = 1e-12` override,
  because §1.-112 moved the default: reproducing a §1.-107 record now means pinning the option that
  has since changed, §1.-107's own lesson applied to itself** — and then **cured by the re-pin
  alone: 4.417e-16** at `TOL_REL` = 1e-13. The mechanism is the §1.-111/-112 class: leg A sat at
  **14 % of its budget**, the *"a wall passing at 7 % of its budget is not evidence of health"*
  regime. ⚠⚠ **BUT LEGS C AND D — small perturbations of the same setup (`PESTAR` derived 120
  quarters further out; `PESTAR` derived at T = 200 itself) — NEITHER CONVERGES** (`ok` false at
  `maxit`, `absres/tolf` 1.098 and 2.483). **The shipped configuration works; the neighbourhood is
  thin**, and that belongs in any adoption decision. ⚠ Leg D also refutes the tempting reading that
  `pf_exhibit_setup`'s "derive `PESTAR` once at 2T and hold it fixed" contradicts `pf_solve_fp`'s
  per-run doctrine at a cost: removing the mismatch makes it **worse**, so the fixed `PESTAR` is
  doing work.
- ⚠⚠⚠ **A PREDICTION CAN IMPORT A PREMISE FROM THE CONTROL AND BE WRONG FOR THAT REASON — THE FIFTH
  INSTANCE OF THE §1.-111 PATTERN, AND THE FIRST IN A PREDICTION RATHER THAN A CLAUSE** (§1.-114).
  P-AA1 argued *"the wall is not binding at T = 200"* from the **control** leg's `absres/tolf` of
  1.401e-03; under the treatment that ratio is **0.140**, a hundredfold different regime. **Check
  binding-ness in the configuration you are predicting about, not in the one you happen to have
  measured.** The pass still returned the right answer only because the clause list had been written
  to cover the outcome I thought unlikely — which is the argument for writing the unlikely branch.
- **DEFINE THE PREDICATE ONCE, PRECISELY, AND LET EACH PREDICTION REFER TO IT** (§1.-114, a new
  failure mode). P-AA2's prose said *"leg C stays ≥ 1e-10"*; leg C's `relres` is **1.143e-11**, below
  it, so the prose is **false**. The predicate scored **true** only because clause 8 had defined
  **"clears" = `ok` true AND `relres` < 1e-10** and leg C does not converge. A loose restatement of a
  predicate inside a prediction is a second, unpinned definition — and the two disagreed on the data.
- ⭑ **THE CARRIED-RESIDUAL WEDGE IS A FIXED BOUNDARY PROPERTY THAT TRANSLATES WITH T — SO A LONGER
  HORIZON WITH THE SAME REPORT WINDOW WORKS** (§1.-113, measured at the shipped defaults). `q(T)`
  is **6.945e-11 at 2T = 400 and 7.255e-11 at 2T = 520** — invariant, +4.5 % over 120 extra
  quarters — while the **fixed Q1-400 window goes 6.945e-11 → 4.360e-13**, a factor of **159**
  against the predicted 0.9584¹²⁰ = 6.0e-3. The profile shows why: the same single geometric mode
  (`AU_PQ_O` handing to `AU_W_O`) emerges from the floor at **Q140 when T = 400 and Q220 when
  T = 520**, and the crossover moves **Q143 → Q254**, **+111 for a +120 extension**. **The wedge is
  anchored to T, not to calendar time.** ⚠ A finding and a recommendation, **not an adoption** — it
  does not settle which convention ships. ⛔ **And it does NOT clear §1.-107's kill**, which was
  **LEG B** (the shocked solve consuming `PESTAR`), not the no-shock fixed point — that passed then
  and passes now. Whether LEG B clears under `TOL_REL` = 1e-13 and/or 2T = 520 is **unmeasured**.
- **A PREDICTION THAT CANNOT BE TESTED YET IS WORTH WRITING DOWN — RECORD IT `UNMEASURED`, NEVER AS
  FALSE** (§1.-113). PASS 9 pre-registered three numeric bands and a point value for the horizon
  question, then could not run the leg (the seed missed the wall) and recorded them **UNMEASURED**.
  Five passes later the obstacle fell for an unrelated reason — the `TOL_REL` re-pin — and they were
  scored **verbatim, bands unchanged**. All three held and the point prediction landed within
  **3.8 %**. Had they been marked false, or silently dropped, that would have been unavailable.
  This is what a leg-failure clause is *for*, beyond tidiness.
- ⚠⚠ **`TOL_REL` IS 1e-13 SINCE §1.-112, AND THE USABLE WINDOW IS [1e-12, 1e-14] — DO NOT GO
  TIGHTER.** The re-pin cures the 2T = 520 fixed point (8.622e-07 → 6.612e-16) and pays §1.-95's own
  named §6.3 debt: `pf_e2_e3`'s SR/E2 solves, recorded there as *"passing with ~12 % margin"*
  (8.78e-11 / 9.08e-11 against a 1e-10 wall), now sit **five orders inside** (4.40e-16 / 5.18e-16).
  The battery was clean on every restated kill clause: **all eleven tokens unchanged**, LEG C
  **1.177e-04 bit-identical**, the staged-attribution table's **dimensionless LEG C column identical
  in all five rows**, **all eight AUSPAC-PF IRF peaks bit-identical**, and the backward half
  **0 non-stamp lines changed across five reports** (the flip touches only PF solves). **Bounds:
  1e-15 fails at 2T = 400** (`ok` false at `maxit` = 201) and **1e-16 diverges at both horizons**.
  ⚠ **The one disclosed cost**: the **T = 60 rung** of `pf_phase2_probe`'s REPORT-ONLY horizon ladder
  no longer converges and is dropped (the ladder's own disclosure number is unchanged). Clause 5
  reads *"any battery **ITEM** fails to solve"* and the item passes, so it does not fire **as
  written** — a stricter reading would, and that is recorded rather than absorbed. `[unexplained]`:
  the achievable relative floor is **worse at T = 60 than at T = 400**, and nothing measured says
  why a *shorter* horizon should be harder.
- ⚠⚠⚠ **RULE N'S KILL CLAUSES DO NOT IMPORT TO A TOLERANCE CHANGE — CLAUSE 6 WOULD AUTO-KILL IT**
  (§1.-112). Rule N was written for a **`res_carry`** flip, where the pinned staged-attribution rows
  *should* be invariant. Those rows are **defined by the tolerance mode**, so under a `TOL_REL`
  change the pin is **expected** to move and a bit-identity clause kills every such change by
  construction. §1.-95 met the same problem when the units moved and answered it: **the
  dimensionless LEG C column is the part that crosses the change**; the abs-resid / wall / iter
  columns are labelled **not comparable** with the pre-flip vintage cited. Restate the clause, cite
  the band you are quoting (§1.-95's 5 %), and say which columns you are declining to compare.
  **Importing a clause list wholesale from another kind of change is the §1.-111 pattern with a
  bigger blast radius.**
- ⚠⚠⚠ **A BETTER WARM START WITH A LOOSE ∞-NORM WALL GIVES A *WORSE* ANSWER — AND THAT IS THE WHOLE
  Q520 WALL** (§1.-111, measured; the cure is a `tolrel` value). `pf_solve_auspac`'s `'relative'` mode
  sets `dynatol.f = tolrel · max|endo|`, a **single ∞-norm scalar**, while `pf_resid_auspac` measures
  correctness **per equation**. Over 120 extra quarters the trend grows `max|endo|` **9.3×**
  (1.090e+06 → 1.018e+07), so the wall grows with it; the fixed-point re-solve warm-starts from a
  converged path; **Newton's SECOND iterate is already inside the grown wall and it stops** —
  `iter` 2 at 520 against 4 at 400, `absres` 9.574e-06 against a wall of 1.018e-05, **94 % of
  budget** — and `PE_MCE_AU_W`'s own small scale turns that into `relres` 8.622e-07. **The proof it
  is the warm start and not the horizon is in the same table: the SEED at 2T = 520, same wall, same
  convention, reads 6.595e-16.** Tightening `tolrel` 1e-12 → **1e-14** forces `iter` back to 4 and
  takes 520 to **6.612e-16** — eleven orders, spike gone — while 400 stays at the floor (4.926e-16).
  ⚠ **1e-16 diverges at BOTH horizons** (at a rung where `max|endo|` ≈ 1.1e4), so the usable range is
  bounded and 1e-14…1e-16 is untested. ⛔ **NOT ADOPTED**: `TOL_REL` moves the stopping rule of every
  PF solve in AUSPAC, so it is a re-pinning pass across every leg, control and shipped alike.
- ⚠⚠ **PRINT `d.ok`, `d.iter`, `d.tolf`, `d.absres` AND `d.fp` IN EVERY PF DIAGNOSTIC — THEY ARE FREE
  AND THEY SEPARATE THE READINGS** (§1.-111). Four passes (§1.-107..110) argued about a PF residual
  without printing one of them, and PASS 10 separated three competing explanations in a single run
  the moment it did: Newton **converged** (`ok` true, `iter` 2 — not a stall), its ∞-norm test **was
  satisfied** (`absres` ≤ `tolf` — not a residual exceeding the rule), and the terminal-condition
  fixed point **converged at both horizons** (`d.fp` → exactly 0 at 520 — not the PE iteration).
  A `relres` on its own cannot distinguish any of those.
- ⚠⚠⚠ **A PRE-REGISTERED CLAUSE CAN FIRE ON ITS OWN PREDICATE'S CONSTRUCTION RATHER THAN ON THE
  PHENOMENON — IT HAPPENED THREE PASSES RUNNING** (§1.-110, §1.-111). **P8** clause 4 (`GLOBAL`) fired
  on a contiguity test drawn at the **control's maximum**, which one floor-level quarter breaks.
  **P10** clause 2 (`the debt is NOW BINDING`) fired on a tightening value, 2.66e-13, **quoted from
  §1.-94's failing rung** — six orders looser than what the same report's own 400 leg reaches, because
  the scale-hygiene pass is exactly what changed it. **P11** clause 3 (`NOT ADOPTABLE — the knob fixes
  520 and breaks 400`) fired on a control **quantified over "every tested `tolrel`"**, including the
  value its own P-W2 had anticipated as a **floor probe** — and no tested value does what the clause
  text says. In every case the measurement was right and the numbers reproduce. **Had any rule been
  edited to fire the "right" clause there would be no pattern to see**, which is the argument for the
  never-edit discipline in one sentence. The standing requirement for a clause list: **state what each
  predicate RANGES OVER and WHERE its threshold came from, and check the threshold was measured in
  THIS configuration.**
- **A DIVERGED RAMP IS A MEASUREMENT; DO NOT SPEND A FIXED POINT ON IT** (§1.-111, and it cost a run).
  A deliberately-too-tight `tolrel` makes `pf_solve_ramp` diverge; the path is then NaN, every
  downstream Newton grinds to `maxit` = 200 without recovering, and `pf_solve_fp` will do up to 40 of
  them before returning a garbage number reported beside real ones. Guard on **non-finite**
  `dP.relres` only — a ramp that merely *misses* the 1e-10 wall must still get its fixed point, which
  is exactly what PASS 9 lost a leg by asserting on. The diverged leg's `d.rampfail` rung is the
  informative output: it locates the harness's reachable floor.
- ⚠⚠ **A SUMMARY `relres` CANNOT SAY WHERE THE ERROR IS, AND "WHERE" WAS THE WHOLE QUESTION**
  (§1.-110 PASS 8, measured). The carried-residual convention's fixed-point `relres` of 6.945e-11
  is **neither a truncation statistic nor a global degradation**. Split by horizon it is INT
  (Q1-380) **2.976e-11**, TERM (Q381-400) 6.945e-11, **LEGC (Q1-100) 4.458e-16** — and the
  worst-per-quarter **profile** shows a floor of 2-4e-16 to Q120, then ONE clean geometric mode
  (`AU_PQ_O`, handing to `AU_W_O` around Q340) rising ×2.35 per 20 quarters unbroken for 260
  quarters into Q400. **One wedge at the boundary, reaching ≈250 quarters back.** Its backward rate
  **0.9584** is `pf_solve_auspac`'s own documented **(1−ec)·β** at β = 0.98, so **ec = 0.0221** — a
  wage-host EC speed, in the block the wedge sits in. ⚠ **Report the profile, not two summary
  numbers**: PASSES 6+7 had the right localisation from a top-5 table and could not have got the
  reach from it.
- ⚠⚠⚠ **A CONTIGUITY TEST DRAWN AT THE CONTROL'S *MAXIMUM* CANNOT DISTINGUISH FLOOR NOISE FROM A
  SECOND SOURCE** (§1.-110, and it produced a wrong recorded verdict). PASS 8 pre-registered
  `NOVER == RUN` at `CLEAN1` = the control's whole-field worst, to separate "one source at the
  boundary reaching back" from "degraded everywhere, worst at the end". It fired **clause 4,
  GLOBAL**, on `NOVER1` 254 against `RUN1` 253 — **one quarter** — whose substantive claim ("the
  object is not the terminal condition, the horizon remedy is DEAD") the profile flatly contradicts.
  Its successor's P-U5 named the stray: **Q143 at 7.016e-16 = 1.06× CLEAN1, under CLEAN10, in
  `AU_PQ_O` — the ramp's OWN equation**, i.e. the ramp poking through the floor one quarter early;
  the same test one order up is exactly contiguous (212 = 212). **The rule was NOT edited and the
  verdict was NOT restated** (a wrong clause is recorded in its SUCCESSOR). The lesson is about the
  threshold, not the measurement: draw a floor test at the control's max and one lucky quarter
  breaks it. ⚠ And **a clause list over N legs needs an explicit LEG-FAILURE clause** — PASS 9's
  had none, so a leg that never solved was described by its `else` branch as an out-of-band value
  ("the wedge moved") when the wedge had not moved at all.
- ⚠⚠⚠ **`T_valid` = 520 IS A DEMAND-SHARE RULING AND SAYS NOTHING ABOUT PF SOLVABILITY — THE
  SHIPPED BASELINE DOES NOT SOLVE TO THE PF WALL THERE** (§1.-110 PASS 9, measured, and it blocks
  the first-named remedy). `T_valid` was raised 400 → 520 at §1.-94 on `tot_parking`'s own
  definition (the last quarter every demand share stays sane). **Nothing had ever measured the PF
  terminal-condition fixed point at 520.** It reads `relres` **8.622e-07** against a 1e-10 wall
  under the **SHIPPED `none` convention** — nine orders worse than the same control at 2T = 400 —
  and the profile localises all of it to **ONE quarter, Q520, in `PE_MCE_AU_W`** (the wage host's
  MCE present-value auxiliary), with Q1-Q500 entirely at 2-4e-16. A single terminal-quarter spike,
  not a ramp. Under `hosts` the leg does not even seed (`pf_solve_ramp` 9.514e-10 vs the 1e-10
  wall). **So "a longer horizon with the same report window" cannot be tested until that is paid,
  and the blocker has nothing to do with `res_carry`.** ⚠ The only horizon-comparable carry number
  points the other way and is `[inferred]`, not a verdict: the seed goes 1.268e-11 @400 (§1.-107)
  → 9.514e-10 @520, **75× for 120 quarters**.
- ⚠⚠ **LEG C'S OWN WINDOW IS CLEAN, SO §1.-108'S 8× IS A `PESTAR`-VALUE DEBT, NOT A RESIDUAL-FIELD
  ONE** (§1.-110). Under the carry the residual field over **Q1-Q100 — exactly LEG C's report
  window — sits at 4.458e-16**, the control's floor. So the LEG C degradation 1.510e-03 → 1.240e-02
  is **not** contamination of the equations inside that window; it arrives through the terminal
  condition's **VALUE** (`PESTAR`), which every downstream leg consumes. Different object, and it is
  now a **named debt** rather than an assumed mechanism.
- **A PROBE THAT RE-RUNS A CLOSED PASS'S REPORT DESTROYS THE EVIDENCE FOR IT** (§1.-110, avoided by
  construction). PASSES 8 and 9 were written as **successors** — `pf_horizon_probe.m` and
  `pf_horizon_ext_probe.m`, each with its own report — rather than as extensions of
  `pf_fixedpoint_probe.m`, whose report is §1.-109's tracked record. Same class as "pinning is not
  a one-time act", applied to a **report** rather than to an option. Both successors re-derive the
  field independently and **cross-check `WHOLE` against `pf_solve_fp`'s own `d.relres`** (0.00e+00
  in every leg), which is what makes a re-derivation admissible as evidence.
- ⭑⭑ **THE PARITY RECORD IS FROZEN AND HASHED — `python3 auspac/aux/check_frozen_parity.py`
  (CHECK W).** §1.-68 accepted losing the R1/R2 BK uniqueness certificate **on the understanding
  that the parity record carries the evidence instead**; that trade is only real if the record
  cannot move. `auspac/parity/frozen_parity_record/` holds the eleven reports with a SHA-256
  each, AUSPAC `.mod`'s hash, and **the verdict token each carried when frozen**.
  ⚠⚠ **The `SEALED` flag changes what a difference MEANS**: unsealed (now) drift is a NOTE, since
  the battery legitimately re-runs; **sealed (at cutover) drift is a FAILURE**. Refresh with
  `freeze_parity_record.py` — which **refuses to re-take a sealed record**, because a post-cutover
  re-run is a register decision, not a command-line flag. ⚠ Never refresh to make a NOTE quiet:
  read what moved first.
  - ⭑ **A GUARD THAT THROWS ON THE VERY DEFECT IT DETECTS REPORTS NOTHING AT ALL.** Check W's own
    control deleted a frozen report; S1 detected the absence correctly and S2 then died with
    `FileNotFoundError` **before any verdict printed**, because the first draft guarded only the
    LIVE side. Guard **both** sides of every comparison.
- ⭑⭑ **THE AUSPAC HAS A MODEL OBJECT SINCE §1.-123** — `matlab -batch "addpath('auspac/aux');
  export_auspac_model_object"` → `auspac/aux/auspac_model_object.json` (**129 endo / 49 aux / 47 exo
  / 240 param**; the 240 cross-checks against Check V's independently counted 240). It is written
  to **production's own schema deliberately**, so a consumer check is re-pointed by changing ONE
  path. `python3 auspac/aux/check_repoint_readiness.py` costs that swap per check.
  - It **does not compile or solve**: it truncates `+consumption_joint/driver.m` at the first
    `save([M_.dname...)`, the first line touching the build directory — AUSPAC's analogue of
    production's cut at `stoch_simul`.
  - ⚠ **TWO STALE-BUILD TRIPWIRES, and the second has no production analogue**: the `.mod` must
    not be newer than the compile it is stamped onto (production was bitten live 2026-08-04), AND
    — because AUSPAC's `.mod` is **GENERATED** by `build_joint.m` — it must not be **older than
    any block**, or the object describes a superseded model **while hashing clean**.
  - ⚠⚠ **SCHEMA-READY IS NOT SEMANTICALLY READY.** Appendix C/D would describe 240 parameters
    instead of 735; `check_paper_dims` goes RED until the RDP is rewritten; Check J's zero-loaded
    sweep needs re-SCOPING, not re-pointing, because AUSPAC mints its expectation vectors at
    build time. **Conflating the two turns a one-line re-point into a silent content change.**
- ⚠⚠⚠ **A MENTION IS NOT A READ** (§1.-123). The re-point sweep's first draft asked "does this
  file contain the string `model_object.json`?" and returned **READY for
  `check_target_convention.py`, whose own line 89 says it reads `au_pac.mod` only**. That is
  **CLAUDE.md's documented `find_dead_names` failure in a new place** — *"is this name mentioned
  in any source?"* versus *"does the code read it?"*, and the first is the one you ask by
  accident. Detection now runs on the **AST** with docstrings excluded, and the hand-maintained
  table is **cross-checked against it**. **A verdict from evidence that was never gathered is
  worse than no verdict.**

- ⛔⛔ **A STOPPING-RULE CHANGE CAN BE NUMERICALLY PERFECT AND STILL FAIL A GATE** (§1.-122,
  `probes/pf_coexist_probe.m`). Extending the per-equation rule to the legacy call sites moves
  **no number** — `relres` bit-identical on all four live solves, factor **1.000** — and
  `TOL_REL` is **not load-bearing** anywhere shipped (`absres/dynatol.f` 0.001–0.011; Newton
  overshoots the ∞-norm wall by 100–1000× and lands at its own floor). **But 1 of 4 solves flips
  its `ok` flag at unchanged accuracy**, and `pf_gates_auspac.m:58` computes
  `okw1solve = dC.ok && dW.ok`, so **a gate reads `d.ok`**.
  - On the per-equation path **`d.ok` is the LAST BURST's Dynare status, not a convergence
    verdict.** All four legs return `pereq_mode = STALLED` and none returns `CONVERGED`, because
    `pereq = 0` means *run to the fixed point* and the exit **is** the stall. **The only
    correctness test on either path is `d.relres`** — §1.-95's distinction, now confirmed on the
    live legacy solves rather than asserted.
  - **So the cost of extending is a GATE-SEMANTICS REWRITE, not an accuracy loss**, and it is
    invisible in every residual. Every site testing `d.ok` must be re-pointed at `d.relres`
    against its wall, or the wrapper must synthesise `ok` from `relres`.
  - ⭑ **The negative-control coverage gap is CLOSABLE**: `opt.maxit` routes controls to the legacy
    path by design (`pf_solve_ramp.m:45`), and a per-equation analogue at **`outer_max = 1`**
    fires (`relres` Inf, mode `DIVERGED`). An extension need not ship a wall nobody has seen fire.
- ⚠⚠⚠ **A PROBE THAT REPRODUCES THE CALL BUT NOT THE SEED IS NOT MEASURING THE SHIPPED OBJECT.**
  `pf_coexist_probe` run 1 called `pf_solve_auspac` **cold** at T = 200 and diverged — `err. = NaN`
  for 148 iterations — which is §1.-88's recorded *"cold flat guesses DIVERGE trend-ON"*. **No
  exhibit does that**: every live legacy solve is warm-started (from the ramped seed, from the
  converged no-shock path, or from a grown T = 100 solve). **The warm start is as much part of
  "the shipped configuration" as the tolerance is, and it is the part invisible in the call
  signature.** Same class as §1.-121's tolerance pin, one level out: *"check it was measured in
  THIS configuration"* has to include the **seed**.

- ⛔⛔ **A CONFIG THAT NAMES A CONVENTION MUST PIN IT — `NONE = struct('trend', true)` IS NOT A
  `none` ARM.** §1.-118 made `res_carry='hosts'` the default and **fourteen probe control arms**
  labelled `'none'` silently became CARRIED arms, each duplicating the arm it exists to be
  compared against and **reporting a difference of zero as a finding**. Nothing could see it: a
  struct OMISSION is not a prose claim, no number moved, no token changed. **8th instance of
  "PINNING IS NOT A ONE-TIME ACT" (§1.-107) and the largest.** All fourteen pinned at §1.-121;
  **Check U section 4** now enforces it, with a **retrospective** control (run against `HEAD` it
  reports all fourteen). ⚠ Latent, not live — no battery item was affected.
- ⚠⚠⚠ **A REPRODUCTION CONTROL THAT PINS A TOLERANCE IS RETIRED BY AN ADOPTION THAT OVERRIDES
  THAT TOLERANCE.** `pf_solve_pereq.m:74` reads `o.tolrel = 1e-15;  % unconditional: a caller's
  own tolrel must not re-loosen the inner wall` — §1.-117's fix, working as designed. So
  `pf_legb_probe`'s leg A can never reproduce §1.-107's `5.153e-10` again and its **`VOID` token
  will fire forever**, *reading like a failed run while being the consequence of an intended
  change*. **9th D-FLOOR instance** (§1.-116), and §1.-121's own rule imported it, making 10.
  **Check the SOLVER, not only the convention and the tolerance, before quoting a threshold.**
- ⭑⭑ **THE THIN-NEIGHBOURHOOD CAVEAT IS HALVED, NOT RETIRED (§1.-121).** `pf_legb_probe` LEG C
  (`PESTAR` at 2T = 520) **now converges** under the per-equation rule — 201 iters/1.143e-11 →
  **4 iters/4.635e-16**, `absres/dynatol.f` 0.141, i.e. Newton overshot its wall and landed at its
  own floor. LEG D (LEG B against its OWN fixed point at T = 200) is **bit-identical** to §1.-114
  and still does not. ⭑ **The ratio separates them**: leg C's old 1.098 was *wall-bound* — a
  stopping-rule failure, which is what the per-equation rule cures — while leg D's 2.483 means the
  residual **never got under the wall at all**, so it fails to descend rather than stopping early.
  Different objects, which is why they were never predicted to move together.

- ⭑⭑⭑ **THE PARITY WALLS ARE THREE TIERS SINCE §1.-120** (the principal's ruling, option C).
  **TIER 1 STRUCTURAL** (sign, `fx_ok`, direction legs) **BLOCKS**. **TIER 2 PHASE**
  (peak quarter) **BLOCKS** — and is currently **RED**, 4 of 4. **TIER 3 MAGNITUDE** is a
  **COMPARATOR**: the 1e-2 (AUSPAC-R0) and 5e-2 (AUSPAC-PF) bands are retained and printed with each
  leg's multiple of the band, and compute **no flag**.
  ⚠⚠ **THE COST, AND IT IS NOT SOFTENED: THE AUSPAC HAS NO BLOCKING TEST THAT ITS RESPONSES ARE
  THE RIGHT SIZE.** By the 2026-08-18 ruling's own test — *does a gate script compute a pass/fail
  flag from it?* — magnitude stopped being a wall. What justifies it is that every miss is
  attributed to belief-layer content MEASURED ABSENT AND PERMANENT, so a blocking magnitude wall
  tests the roadmap and not the model. **Scope: `monetary_irf.m` and `pf_monetary_irf.m` ONLY** —
  `pf_gates_auspac`'s `W3e` is a jumper-reversion CORRECTNESS wall and was not touched.
  - ⛔ **A DEMOTED TIER MAY NEVER MAKE A TOKEN GREENER.** Seven and eight legs stopped being
    tested; a bare `WALLS PASS` headline would have been the §1.-56 failure in its purest form.
    Every token names the tier-3 count, at every read.
  - ⚠⚠⚠ **KNOWING A CLASS EXISTS DOES NOT PROTECT YOU FROM IT; ONLY A MECHANICAL CHECK DOES.**
    §1.-119 established that a report's attribution paragraph is where a ruling gets decided.
    One pass later I read a *different* paragraph in the *same report* — *"PHASE exactly on both
    investment legs"*, contradicted by `WALL P5q`/`P7q` on the screen above — and carried it into
    the decision memo the principal ruled the wall question on. It was **false when written**
    (`git show 6d4a5587`). **Phase was therefore NOT demoted**: the premise for including it in
    the structural set had failed, and demoting it anyway would have been "widen until green"
    arriving inside an executed ruling.
  - ⭑⭑ **CHECK U SECTION 3 tests a report's prose against its OWN wall verdicts**, by explicit
    registry (claim phrase ↔ deciding wall ID). It catches all three known instances of the class
    **unaided, on untouched report vintages** — including the §1.-97 fossil that took five
    sessions to find by hand. ⭑ **Retrospective controls beat planted ones**: nothing about those
    reports was written for the test.
  - ⚠ **A `[superseded]` MARKER NEEDS A MULTI-LINE WINDOW.** Section 3's first run fired on the
    §1.-97 fossil where the report QUOTES it in order to correct it — with the marker on the
    following line, because the quote is reflowed prose. The marker travels with the sentence,
    not with the line.

- ⛔⛔ **`rb3a_probe` LEAVES `consumption_joint_mce.mod` IN ITS COUNTERFACTUAL STATE. RUN IT
  BEFORE THE PF BATTERY, NEVER AFTER** (§1.-119, hit in practice). It calls
  `build_joint_mce(struct('fin', true))` at `rb3a_probe.m:52` and does **not** restore the
  default, so the generated MCE model is left with `AU_I10Y_GAP` as the **40-quarter forward
  average** (the model-consistent EH) instead of `au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1)`.
  `build_joint_mce`'s own `FIN_DEFAULT` is **false**. Any later `pf_*` run that does not itself
  rebuild would read the probe's counterfactual and report it as AUSPAC.
  **This is AUSPAC's instance of the hazard CLAUDE.md documents for production** — *"running
  the REGIME=1 gate LAST leaves the build artefacts in MCE state, and two battery items read
  them"*. Same shape, different model, and it was not written down here until it happened.
  **The fix is not to adjudicate the numbers — regenerate at the default** by re-running
  `probes/run_pf_battery.m` (its `pf_phase2_probe` leg calls `build_joint_mce()` with no
  argument), then confirm `git diff auspac/model/consumption_joint_mce.mod` is empty.
  ⚠ **`git status` is the detector here, and only because the file is TRACKED.** No
  gate reads it, no token moves, and the probe still prints `KILL at K2` either way. `[superseded]`
  ⛔ `rb3a_probe` no longer leaves `consumption_joint_mce.mod` in its counterfactual state: since row 4a-B7 (§1.-317) it rebuilds `build_joint_mce(struct('fin', false))` after its Form-A leg and asserts the result is K0's own OFF text, so the on-disk and committed copy is always the PF-of-record fin-OFF form whatever order `run_step.sh` runs the legs in. `[superseded]` the old note's "`git status` is the detector here, and only because the file is TRACKED" — the detector is now **Check MF** (`auspac/aux/check_mce_form.py`, in the guard sweep), which derives the form from the `AU_I10Y_GAP` line and compares it to `FIN_DEFAULT` read from `build_joint_mce.m:62`, and the one case it still owns is an **error-path abort** inside the probe, which leaves Form A on disk and which Check MF is what catches.

- ⭑⭑⭑ **THE AUSPAC HAS A CHECK P ANALOGUE SINCE §1.-119 — `python3 auspac/aux/check_auspac_irf.py`
  (CHECK U). Run it after any battery re-run, and after editing any doc that quotes a twin peak.**
  S1 is an **explicit claim registry** (production's Check P doctrine): each entry names a claim
  site, a regex, and the report quantity it must equal, so false positives are impossible and an
  unguarded claim shows up as a **visible registry gap** rather than as silence. S2 checks every
  prose statement of an AUSPAC option's **DEFAULT** against the live assignment, with a hand-adjudicated
  ratchet in `aux/auspac_irf_pin.txt`. ⚠ It reads GENERATED reports — **run the battery first**; a
  report older than its generator is the one thing it cannot detect.
  - ⚠⚠⚠ **A REPORT'S ATTRIBUTION PARAGRAPH IS WHERE A RULING IS ACTUALLY DECIDED, AND IT IS THE
    LEAST-GUARDED TEXT IN THE PROJECT.** The §6.2 exhibit — the artefact the stage-6 wall
    ratification reads — closed with *"These close at stage 3 ... it is the measured pre-stage-3
    record"* when **stage 3 closed at §1.-100 and the misses did not close**, and repeated
    *"business investment has no term-structure channel into its target"* which **§1.-97 had
    already refuted in the parity-1 report that sentence cites as its source**. Every wall in that
    exhibit was green-or-attributed and every number was live. Check T is blind to it by its own
    stated limit: the phrase names no `AU_*` variable in its window.
  - ⚠⚠ **A FLIP'S PROSE DEBT IS PAID AT THE FLIP OR NOT AT ALL.** §1.-118 marked two paragraphs
    `[superseded]` and added its ruling note, and still left `auspac_baseline.m`'s header, its
    enumerated option list and its `res_window` line stating the OLD defaults as current — five
    stale statements in the file the flip shipped in, one of them eighty lines above the
    assignment it contradicted.
  - ⭑⭑ **DERIVE, DON'T RESTATE.** `auspac_baseline` now returns a **fifth output** `desc` — the
    options **this call actually resolved** (purely additive; four-output call sites untouched) —
    and `pf_exhibit_setup` passes it on as `S.bdesc`. Four reports print the baseline they RAN
    instead of typing one; `cutover_package`'s §6 block READS the three exhibit reports; the price
    magnitude and the horizon disclosure are computed. A corrected sentence goes stale at the next
    flip; a derived one cannot. (What it replaced: *"all residuals zero except the shock"* in two
    reports, `trend-OFF` in three files, a typed **3.6 %** where the live pair gives **42.3 %**,
    and *"prices miss sign"* three lines above the same report's *"SIGN passes on ALL EIGHT legs"*.)
  - ⚠⚠ **A READ THAT LOOKS RIGHT DOES NOT ANNOUNCE ITSELF.** A LEG C read anchored on the string
    `"LEG C"` picks up a **narrative 4.977e-03 six screens above the wall line** — two orders wrong
    — and that loose pattern had already gone into `pf_monetary_irf.m` before its own guard caught
    it. Anchor a report read on the **wall line**, where the statistic and its wall appear together.
  - ⚠ **A GUARD'S OWN EXPLANATION IS PART OF THE CORPUS IT SCANS.** Writing *"the bug was a comment
    reading `DEFAULT 'none'`"* into `auspac_baseline.m` put a `DEFAULT 'none'` in the file, and the
    unanchored regex read it as the declaration. Anchor every prose pattern on its option name.
  - ⚠ **THE UNICODE MINUS IS NOT COSMETIC.** AUSPAC docs write peaks with U+2212 (−) and arrows with
    U+2192 (→). A registry written in ASCII matched **nothing** and reported five "claim not found"
    gaps that read like registry drift. Normalise both sides.
  - ⛔ **`tot_parking`'s T7-D BLOCK IS NOW A TAUTOLOGY** and is labelled as one: it was built to run
    `'hosts'`/12 as a counterfactual against a `'none'` wall, and §1.-118 made `'hosts'`/12 the
    default, so it re-derives WALL T7 and reports that it agrees with itself. **Left computing
    exactly what it computed** — inverting the counterfactual is a BEHAVIOUR change, not a prose fix.

- ⭑⭑⭑ **THE PROJECTION CARRIES THE PAC HOST RESIDUALS SINCE §1.-118**: `auspac_baseline`'s defaults are
  `res_carry = 'hosts'`, `res_window = 12` (the trailing 12-quarter mean). **`WALL T7` +0.06330 →
  −0.00507 : true** and **`PARITY 2` reads `ALL WALLS PASS`** — and **WALL T7 WAS NEVER TOUCHED**,
  which is the whole point of §1.-106's refusal to re-scope it. The §1.-103 blocker is CLOSED.
  - ⚠⚠⚠ **A CHANGE IN T7 UNDER THIS CONVENTION IS NOT A CHANGE IN THE MODEL.** T7 reads a level
    produced under a carried-residual projection; it passing means the projection no longer
    teleports each block to its fitted target, **not** that the model became stable. Say so wherever
    the number is quoted.
  - ⚠⚠ **THE PASSING POINT'S NEIGHBOURHOOD IS THIN** (§1.-114(6), never dropped): `pf_legb_probe`
    legs C and D are small perturbations — a `PESTAR` derived at 2T = 520, or at T = 200 — and
    **neither converges**. The shipped configuration works; nearby ones do not.
  - ⚠ **`res_decay` STAYS 1.0**, so the launch disequilibrium is carried FOREVER rather than closed.
    Rule H's decay legs H4/H5 were **never ruled** and are a live design question, not a settled one.
  - ⚠ **THE §6.2 EXHIBIT IS RE-PINNED BY THIS PASS** [superseded — re-pinned again at §1.-137's
    consumption fidelity port] — AUSPAC-PF business inv −0.0703 @Q11 → −0.0783 @Q12, GDP −0.1554
    @Q20 → −0.1590 @Q19, parity-1 business inv 6.45 → 7.41 % of certified (+14.88 %). Every peak
    keeps its SIGN and its `wall` column. **Prose quoting the old peaks is stale.** ⚠ P49
    (§1.-137) re-pinned the exhibit a second time [superseded — re-pinned again after the RBA1
    battery]: business inv −0.1049, GDP −0.1952, parity-1 business inv 12.47 %; RBA1 (§1.-221):
    −2.4384 / −0.3747 / 178.63 %. ⚠ The BGP1 battery (§1.-223 follow-up) re-pinned the
    exhibit again [superseded — regenerated at §1.-226's trend-ON terminal PE, the first
    completed PF battery on the post-BGP2 model]: business inv −2.1165, GDP −0.3643. ⚠
    The Stage-2 regenerations [superseded — re-measured at B1A, below]: business inv
    −2.1164, GDP −0.3613 (the S10A
    battery, Stage 2 S1+S2+S10 — the de-drift-seam repairs and the one-rate demand
    identity; GDP was −0.3618 at S2A, −0.3641 at §1.-226/S1A [superseded]);
    ⭐⭐ **LIVE §6.2 PIN (HMPF1: the PF gates on row HM's light record HML1, the hours law on the market gap, joint 87a34d84bad6; register §1.-1251)**: business inv **−1.3475**, GDP **−0.3563** (was −1.2924 / −0.3535 at UGIDC1, the first full battery since UFF1, a close-tier battery covering rows LG, SD, MC, ST, MC15, IHE, IBR, the RDP review rows, programme OB and row UGID together, joint 3bc8ce800997, register §1.-1246 [superseded 2026-12-12, HMPF1]; was −1.3481 / −0.3255 at UFF1, rows PG, TR2, AB, AB2, EM, EU and UF, joint 662c5b76bc38, register §1.-1211 [superseded 2026-12-10, UGIDC1]; was −1.2608 / −0.2914 at HHF2, rows DW2, FQ, TW0 and HH3, joint d64eafbd8867, register §1.-1195 [superseded 2026-11-27, UFF1]; was −1.2496 / −0.3031 at A3F4, programme A3's investment batch [superseded 2026-11-21, HHF2]; was −0.6153 / −0.2088 at A3F3, programme A3's ten rows [superseded 2026-11-19, A3F4: the stock term, the scale on capital and the level gap in business investment, the house-price loading]; was −0.6004 / −0.2117 at DWF2, the first full battery since TGF2, covering rows CT, RY, IHR, IHK and DW together [superseded 2026-11-18, A3F3]; was −0.5995 / −0.2043 at TGF2 [superseded 2026-11-17, DWF2]; before that the first full battery since COF1, covering rows TX1, FC, AU2, A1 and batch TR together; was −0.5581 / −0.2034 at COL1, re-read 2026-11-14 on the stopped battery COC1's forward leg [superseded 2026-11-16, TGF2]; −0.2033 on COF1 [superseded]; was −0.4112 / −0.2200 at GA1F1 [superseded 2026-11-14, COL1: programme CO, the income expectation, owners' income, farm stocks, the house-price rate loading and the solver's terminal rule; register §1.-1174]; was −0.4335 / −0.2493 at C1F1 [superseded 2026-11-12, GA1F1: rows 1.7b, GM, GN and GA]; was −0.4361 / −0.2507 at B2L1 [superseded 2026-11-11, C1F1: the hours speed 0.30, the market-gap hours target, the mining stock adjustment]; was −0.3856 / −0.2994 at ISDL1 [superseded 2026-11-11, B2L1: the user cost reads a quarter of the cash rate, review row 4.4], was −0.3858 / −0.2997 at ISCL1 [superseded 2026-11-07, ISDL1], was −0.3859 / −0.2994 at ISBL1 [superseded 2026-11-06, ISCL1], was −0.3864 / −0.3069 at ISL1 [superseded 2026-11-06, ISBL1], was −0.3866 / −0.3082 at FSL1 [superseded 2026-11-06, ISL1], was −0.3932 / −0.3181 at RXL2 [superseded 2026-11-05, FSL1], was −0.3799 / −0.2679 at FWVL1 [superseded 2026-11-05, RXL2], was −0.3742 / −0.2653 at NWL1 [superseded 2026-11-03, FWVL1], was −0.3683 / −0.2637 at CTL1 [superseded 2026-11-03, NWL1], was −0.3604 / −0.2446 at DVL1 [superseded 2026-11-03, CTL1], unchanged at WTL1, row WT; was −0.3635 / −0.2460 at PTL1 [superseded 2026-11-02, WTL1], −0.3631 / −0.2461 at IOCL1 [superseded 2026-11-01, PTL1], −0.3632 / −0.2461 at RVXL3 [superseded 2026-11-01, IOCL1; margins reach household income]; was −0.6545 / −0.3357 at batch G [superseded 2026-10-30, RVXL3; the rule R384 and the rows landed without a battery since]; was −0.6546 / −0.3362 at batch E [superseded 2026-10-29, batch G]; was −0.6545 / −0.3324 at row RV2.2 [superseded 2026-10-28, batch E]; was −0.6545 / −0.3322 at batch SP.NK [superseded 2026-10-28, row RV2.2]; was −0.651 / −0.33 at SP.H5F-b + SP.D [superseded 2026-10-27, batch SP.NK]; was −0.6521 / −0.3325 at SP.LD5a [superseded 2026-10-27, SP.H5F-b + SP.D]; was −0.6528 / −0.3442 at SP.LD3a [superseded 2026-10-27, row SP.LD5a]; was −0.6531 / −0.3438 at SP.LD2a [superseded 2026-10-26, row SP.LD3a]; was −0.6467 / −0.3373 at SP.DY1a [superseded 2026-10-25, row SP.LD2a]; was −0.6466 / −0.3372 at SP.H2aR5 [superseded 2026-10-25, row SP.DY1a]; was −0.6538 / −0.3276 at SP.H2aR4 [superseded 2026-10-24, row SP.H2aR5]; was −0.6539 / −0.3243 at SP.M8+LA1+L4 [superseded 2026-10-24, row SP.H2aR4]; was −0.8339 / −0.3519 at SP.M2+M9 [superseded 2026-10-23, row SP.M8]; was −0.7093 / −0.3201 at SP.M5+FIX1+M7 [superseded 2026-10-22, row SP.M9]; was −0.8300 / −0.3299 at SP.M1b+M1d+M10 [superseded 2026-10-22, row SP.M5]; was −0.8296 / −0.3293 at SP.M3+M1a+M1c [superseded 2026-10-22, row SP.M1b]; was −0.8293 / −0.3292 at SP.H2b3+H5F-a+M4 [superseded 2026-10-21, row SP.M1a]; was −0.8292 / −0.3270 at SP.H2b+H2b2 [superseded 2026-10-21, row SP.H2b3]; was −0.8299 / −0.3293 at SP.H5+H5R [superseded 2026-10-20, row SP.H2b]; was −0.7341 / −0.3200 at SP.H2a [superseded 2026-10-20, row SP.H5]; was −0.7328 / −0.3201 at SP.H4 [superseded 2026-10-19, row SP.H2a]; was −0.7329 / −0.3202 at SP.W1 [superseded 2026-10-18, row SP.H4]; was −0.7406 / −0.3213 at SP.P6b [superseded 2026-10-18, row SP.W1]; was −0.7394 / −0.3269 at SP.L2 [superseded 2026-10-18, row SP.P6]; was −0.7386 / −0.3246 at SP.L1 [superseded 2026-10-17, row SP.L2]; was −0.7103 / −0.3004 at SP.K4b [superseded 2026-10-16, row SP.L1]; was −0.7039 / −0.3028 at SP.K6b [superseded 2026-10-16, row SP.K4b]; was −0.8487 / −0.3182 at SP.K4 [superseded 2026-10-16, row SP.K6b]; was −1.7513 / −0.4098 at SP.J [superseded 2026-10-15, row SP.K4]; was −1.7455 / −0.4066 at SP.G [superseded 2026-10-15, row SP.J]; was −1.7507 / −0.4043 at SP.F [superseded 2026-10-15, row SP.G]; was −1.7572 / −0.4025 at SP.E [superseded 2026-10-15, row SP.F]; was −1.7494 / −0.4102 at SP.D4 [superseded 2026-10-14, row SP.E]; was −1.7591 / −0.438 at SP.D1 [superseded 2026-10-14, row SP.D4]; was −1.7567 / −0.4393 at SP.C [superseded 2026-10-14, row SP.D1]; was −1.7654 / −0.4422 at RI.J [superseded 2026-10-14, row SP.C]; was −1.7691 / −0.4419 at RI.G [superseded 2026-10-12, row RI.J]; was −1.7932 / −0.4458 at RI.B [superseded 2026-10-12, row RI.G]; was −1.8012 / −0.4361 at DW1 [superseded 2026-10-11, row RI.B]; was −1.8065 / −0.4402 at DB5.3 [superseded 2026-10-10, row DW1]; was −1.8123 / −0.4479 at DB1.4, the `kind dl` gap components [superseded 2026-10-09, row DB5.3]; was −1.8126 / −0.448 at IR6.2, the employment launch add-factor default [superseded 2026-10-08, row DB1.4]; was −1.8145 / −0.4487 at L169A, row LB1 [superseded 2026-10-06, row IR6.2]; was −1.8132 / −0.4468 at L168A, row UC1 [superseded 2026-09-30, row LB1]; was −1.7806 / −0.4505 at L167A, the June-quarter 2026 vintage [superseded 2026-09-30, row UC1]; was −1.7899 / −0.4469 at L166A, row DP1b [superseded 2026-09-29, the 2026Q2 vintage]; was −1.695 / −0.4335 at L165A, rows DP3/DP5 [superseded 2026-09-28, row DP1b]; was −1.6995 / −0.4352 at L164A, rows DH1/DH3/DH4/DH5 [superseded 2026-09-28, rows DP3/DP5]; was −1.7455 / −0.437 at L163A, rows NL4-E3r/E4c [superseded 2026-09-28, rows DH1-DH5]; was −1.7459 / −0.4361 at L162A, rows NL4-E1/E2d [superseded 2026-09-28, rows NL4-E3r/E4c]; was −1.7458 / −0.4366 at L159A, row NL6-C1b [superseded 2026-09-27, rows NL4-E1/E2d]; was −1.7462 / −0.4366 at L158A, rows NL5-D1 + NL5-D3 [superseded 2026-09-27, row NL6-C1b]; was −1.7461 / −0.4358 at L155A, rows NL2-A3 + NL5-D2v [superseded 2026-09-26, rows NL5-D1/D3]; was −1.7415 / −0.4339 at L151A, row NL3-B1 [superseded 2026-09-26, rows NL2-A3/NL5-D2v]; was −1.6934 / −0.425 at L150A, row NL1-A1 [superseded 2026-09-26, row NL3-B1]; was −1.6925 / −0.4247 at L148A, row E1-pol [superseded 2026-09-26, row NL1-A1]; was −1.8456 / −0.4544 at L147A, row E1-w [superseded 2026-09-26, row E1-pol]; was −1.8449 / −0.4542 at L144A, row E1-ih [superseded 2026-09-25, row E1-w]; was −1.8428 / −0.4522 at L141A, row L3 [superseded 2026-09-25, L144A]; was −1.8426 / −0.4521 at L140A, row L1 [superseded 2026-09-25, L141A]; was −1.8651 / −0.4621 at L139A, row F1 [superseded 2026-09-25, L140A]; was −1.8545 / −0.4613 at L135A, rows IG7c2 + PM0 [superseded 2026-09-25, L139A]; was −1.8529 / −0.4596 at L130B, row BL1b [superseded 2026-09-25, L135A]; was −1.8534 / −0.462 at L129A, row IG7a [superseded 2026-09-25, L130B]; was −1.8516 / −0.4573 at L128C, row PC0′ [superseded 2026-09-24, L129A]; was −1.8266 / −0.4538 at L127A, row RW1c [superseded 2026-09-24, L128C]; was −1.8027 / −0.4426 at L124A/L125A, rows IG5/IG6 [superseded 2026-09-24, L127A]; was −1.8893 / −0.456 at L121A/L123A, rows IG4/IGDW [superseded 2026-09-24, L124A]; was −1.8896 / −0.4561 at L120A, row IG3 [superseded 2026-09-23, L121A]; was −1.8942 / −0.4796 at L119B, row IG2 [superseded 2026-09-23, L120A]; was −1.8319 / −0.4765 at L118A, row IG1s [superseded 2026-09-23, L119B]; was −1.8336 / −0.4772 at L116B/L117B, rows MI6 + MI8 and IG0 [superseded 2026-09-23, L118A]; was, at L115B/row N4.3; §1.-519 — business inv −1.8274, GDP −0.4767 [superseded 2026-09-22, L116B]) (was, at L113A/rows N1.13 – N1.15 and the multi-industry layer; §1.-517 — business inv −1.7774, GDP −0.4699 [superseded 2026-09-22, L115B]) (was, at L109A/row N1.6c — the demand-gap accumulator normalised on the launch window; §1.-490 — business inv −1.5613, GDP −0.434 [superseded 2026-09-22, L113A]) (was, at L107A/row N1.10 — export capacity and the income base scale with domestic supply; §1.-487 — business inv −1.5614, GDP −0.434) (was, at L106A/row N2.1 — the NFA stock-flow closure; §1.-473 — business inv −1.5625, GDP −0.434) (was, at L103A/row N1.2, business inv −1.5479, GDP −0.4348) (was, at L96B/row 10.2m, business inv −1.5481, GDP −0.4348) (was, at L95C/rows 11.26 + 11.27, business inv −2.1996, GDP −0.5211) (was, at L94A/row 10.4, business inv −2.1458, GDP −0.5194) (was, at L93A/rows 3.5 + 11.24, business inv −0.6681, GDP −0.3126) (was, at L91A/row 11.23, business inv −0.7033, GDP −0.3740) (was, at L90A/rows 8.5+9.2, business inv −0.7107, GDP −0.3897) (was, at L84A/row 10.1, business inv −0.6836, GDP −0.3604) (was, at L78A/row 11.14, business inv −0.6791, GDP −0.3501) (was, at L73H/row 8.2, business inv −1.5179 @Q34 [a late lobe that 11.14 removes], GDP −0.3289) (was, at L72A/row 8.4, business inv −2.0727, GDP −0.4668) (was, at L67A/row B2a, business inv −2.1378, GDP −0.4172) (was business inv −2.1377, GDP −0.4217 at L56B, row 1.2b [superseded 2026-09-11, row B2a] — was business inv −2.1422, GDP −0.4252 at L37C, row 4a-B3 [superseded 2026-09-08, row 1.2b] — was business inv −1.9874, GDP −0.3629 at L29A, row 2.4c [superseded] — was business inv −2.1612, GDP −0.3947 at L28A, row 1.9 — was −2.1271 / −0.3932 at L25C, row 2.4b [superseded])
    (was −2.1284 / −0.3749 at L23C, row 2.3b [superseded]; −2.1283 / −0.3747 at L22D, row 2.2 [superseded]; −2.1229 / −0.3717 at L21D, row 2.1 [superseded]; −2.1165 / −0.3694 at PQ1, the AU_PQ split; −2.1175 / −0.3676 at B1A §1.-249 [superseded]). ⭐⭐⭐ **AND THE LEG THAT ACTUALLY
    MATTERS IN THIS TABLE IS PRICES**: `+0.0309 %/q @Q1` with **sign FALSE** at B1A, now
    `−0.0104 %/q @Q9` with **sign TRUE**. The DIRECTION leg that this file and the session
    driver both carried as a STANDING disclosed failure is CLOSED, and the seven other legs
    moved only in the 3rd–4th decimal — so the split did one thing and left the rest alone.
    ⚠⚠ **THESE MOVED BY T16, NOT BY B1A'S OWN CHANGE, AND THE FOUR-BATTERY GAP IS THE POINT.**
    `pf_monetary_irf` could not run at all from 2026-09-01 01:18 until the phase-2 negative
    control was re-pointed (§1.-248/-249), so the S10A numbers above were quoted against a
    report frozen at the T15A vintage while the model moved 115 of 136 legs underneath them.
    ⚠ Check U was PASS throughout — **it was comparing a stale claim against a stale report
    and finding agreement.** A guard that reads prose against a generated report cannot see
    staleness while the generator is blocked; the [mm-dd HH:MM] stamps in the `.done` token
    are what make that visible, and they are the only thing that does.
    parity-1 business inv **67.43 %** (HML1, joint 87a34d84bad6, 2026-12-12, register §1.-1251: row HM, the hours law on the market gap), [superseded] 66.46 % (MBL3, joint 861773eafe22, 2026-12-11, register §1.-1249: row MB, the short-run margin legs in the market VA price), [superseded] 66.32 % (AMRL2, joint eafc3f5adf60, 2026-12-10, register §1.-1246: row AMR, the AUS-M remainder: the consumption-price target in IO-bridge form and both investment-price targets rebuilt), [superseded] 66.29 % (UGIDL1, joint 3bc8ce800997, 2026-12-08, register §1.-1245: row UGID, the unemployment identity counts the whole participation gap), [superseded] 66.27 % (OBOEL1, joint f6c35d675e6f, 2026-12-05, register §1.-1241: batch OE, the import target's 2022Q1 step and re-estimated speed, the OE3 labels), [superseded] 66.66 % (OBBVL1, joint 3f98640d51d0, 2026-12-04, register §1.-1240: batch BV, the re-estimated belief core and business investment's estimated speed), [superseded] 66.14 % (RDRL1, joint b7e77fdc54fb, 2026-12-02, register §1.-1236: the RDP review rows, the price-demand slope and the equilibrium exchange rate's history), [superseded] 64.58 % (IHEL1, joint 547db798bba7, 2026-12-01, register §1.-1234: rows IHE and IBR, the dwelling target's expected inflation and the reference in the business-investment expectation), [superseded] 64.71 % (MEL1 and RFL1, joints 216f8258abee and cae916264bbe, 2026-12-01, register §1.-1230 and §1.-1232: rows ST and MC15, then the review fixes), [superseded] 64.99 % (MDL1, joint d6e35fa9e652, 2026-12-01, register §1.-1228: batch MD), [superseded] 63.31 % (MCL7, joint abfa172f7723, 2026-11-30, register §1.-1227: rows MC9 and MC11), [superseded] 63.04 % (MCL2, joint c29a3ce1a288, 2026-11-30, register §1.-1222: batch MC, six fixes from the deep read against ECB-MC's Appendix E), [superseded] 60.72 % (SDL2, joint 8340e96bf712, 2026-11-29, register §1.-1221: row SD, the equilibrium exchange rate is the commodity trend plus the trade term), [superseded] 59.11 % (LGL1, joint 1545608db3a9, 2026-11-28, register §1.-1215: row LG, the public-absorption and private-demand legs of the equilibrium exchange rate off), [superseded] 59.17 % (UFL1, joint 662c5b76bc38, 2026-11-27, register §1.-1210: row UF, the exchange rate in FR-BDF's form by partial adjustment, legs for the long run and a leaky integral), [superseded] 58.41 % (EUL1, joint 23fbb13836c9, 2026-11-25, register §1.-1208: row EU, the closure on the rule's rate and the explicit real-rate UIP expectation), [superseded] 74.07 % (EML3, joint 426d9158728e, 2026-11-25, register §1.-1206: row EM, the spread integral in the equilibrium real exchange rate and NFA in the private-net-worth aggregate), [superseded] 59.41 % (ABL1, joint d6723eef6c6a, 2026-11-24, register §1.-1205: rows AB and AB2, the slower commodity part of the equilibrium real exchange rate and the two removed legs of its gap law) (was 59.70 % at RVL1 [superseded 2026-11-24, ABL1: batch RV, the user-cost launch level, the wage slope, the house-price law and the valuation of net foreign assets]; was 61.10 % at TR2L1 [superseded 2026-11-23, RVL1: batch TR2, four speeds re-estimated with target trends in the fit]; was 62.20 % at PGL1 [superseded 2026-11-22, TR2L1: row PG, the public price law on the efficient wage]; was 62.19 % at HHL1 [superseded 2026-11-21, PGL1: row HH3, non-property income and the household stocks in the consumption target]; was 62.25 % at TW0L1 [superseded 2026-11-20, HHL1: row TW0, the consumption host's transfers leg at zero]; was 62.57 % at A3F4 [superseded 2026-11-19, TW0L1]; was 31.22 % at A3F3 [superseded 2026-11-19, A3F4: programme A3's investment batch]; was 30.40 % at DWF2 [superseded 2026-11-18, A3F3: programme A3's ten rows]; was 30.38 % at IHKL1 [superseded 2026-11-17, DWF2: row DW, imputed rent as a household income leg]; was 30.21 % at TGF2 [superseded 2026-11-17, IHKL1: rows IHR and IHK, the dwelling target's user cost and stock term]; was 30.32 % at YTL1 [superseded 2026-11-16, TGF2: batch TR, the public share of a windfall through the budget and the foreign owners net of depreciation]; was 30.36 % at AUL1 [superseded 2026-11-15, YTL1: batch A1, the consumption target in the reference models' form and the public-absorption loading 1.0]; was 30.41 % at FCL1 [superseded 2026-11-15, AUL1: batch AU2, nine counting and closure rows from audit 2]; was 30.15 % at TXL1 [superseded 2026-11-15, FCL1: the fiscal closure, rows FC1 to FC3 and GA2]; was 30.09 % at COL1 [superseded 2026-11-14, TXL1: row TX1, the income-tax gap counted once in the consumption target]; was 18.70 % at NTL2 [superseded 2026-11-14, COL1: programme CO close-out, the income expectation, owners' income, farm stocks, the house-price rate loading and the solver's terminal rule]; was 17.07 % at RCL2 [superseded 2026-11-13, NTL2: the night batch, the house-price law's speeds estimated]; was 42.48 % at GA1F1 [superseded 2026-11-12, RCL2: review row 2.2, the companion's user-cost law reads the reduced form of the live law]; was 43.35 % at C1F1 [superseded 2026-11-12, GA1F1: the third review batch and row GA]; was 40.53 % at B2L1 [superseded 2026-11-11, C1F1: the second review batch]; was 39.77 % at A1L2 [superseded 2026-11-11, B2L1: the review batch]; was 39.76 % at XDL4 [superseded 2026-11-10, A1L2: review row 1.1, the mining VA deflator on the observed commodity price]; was 39.79 % at DFL4 [superseded 2026-11-10, programme XD: export deflators by type, the SA resource volume]; was 39.14 % at WPL3 [superseded 2026-11-08, DFL4: programme DF, the deflators re-estimated in FR-BDF form]; was 39.27 % at WPL1 [superseded 2026-11-08, WPL3: ruling R426, the dwelling and government deflators follow the market price]; was 39.67 % at ISEL4-ISEL6 [superseded 2026-11-08, WPL1: the market VA price on trend ULC, no wage-side correction]; was 39.94 % at ISDL1 [superseded 2026-11-07, ISEL4: M2(a) takes the non-responding farm slice out of the host]; was 39.95 % at ISBL1-ISCL1 [superseded 2026-11-07, ISDL1]; was 39.94 % at ISL1 [superseded 2026-11-06, ISBL1]; was 39.93 % at FSL1 [superseded 2026-11-06, ISL1]; was 40.19 % at RXL2 [superseded 2026-11-05, FSL1]; was 39.26 % at FWVL1 [superseded 2026-11-05, RXL2]; was 38.84 % at RVXL3..NWL1 [superseded 2026-11-03, FWVL1]; was 31.52 % at R380/R381 [superseded 2026-10-30, RVXL3 under R384]; was 30.84 % at R379 [superseded 2026-10-30, R380/R381]; was 30.64 % at R376 [superseded 2026-10-29, R379]; was 44.97 % at R375 [superseded 2026-10-29, R376]; was 47.42 % at batch G [superseded 2026-10-29, R375]; was 47.43 % at batch F [superseded 2026-10-29, batch G]; was 49.75 % at batch E [superseded 2026-10-28, batch F]; was 49.76 % at batch SP.NK [superseded 2026-10-28, batch E]; was 49.73 % at SP.H5F-b + SP.D [superseded 2026-10-27, batch SP.NK]; was 49.77 % at SP.LD5a [superseded 2026-10-27, SP.H5F-b + SP.D]; was 49.1 % at SP.LD2a [superseded 2026-10-27, row SP.LD5a]; was 48.83 % at SP.DY1a [superseded 2026-10-25, row SP.LD2a]; was 48.92 % at SP.H2aR5 [superseded 2026-10-25, row SP.DY1a]; was 49.26 % at SP.H2aR4 [superseded 2026-10-24, row SP.H2aR5]; was 49.12 % at SP.M8+LA1+L4 [superseded 2026-10-24, row SP.H2aR4]; was 50.54 % at SP.M2+M9 [superseded 2026-10-23, row SP.M8]; was 48.66 % at SP.M5+FIX1+M7 [superseded 2026-10-22, row SP.M9]; was 49.59 % at SP.M1b+M1d+M10 [superseded 2026-10-22, row SP.M5]; was 49.56 % at SP.M3+M1a+M1c [superseded 2026-10-22, row SP.M1b]; 49.50 % at SP.H2c+H3 [superseded 2026-10-21, row SP.H2b3]; was 49.48 % at SP.H2b+H2b2 [superseded 2026-10-21, row SP.H3]; was 49.57 % at SP.H5+H5R [superseded 2026-10-20, row SP.H2b]; was 47.21 % at SP.H4 [superseded 2026-10-20, row SP.H5]; was 47.22 % at SP.W1 [superseded 2026-10-18, row SP.H4]; was 47.23 % at SP.P6b [superseded 2026-10-18, row SP.W1]; was 47.26 % at SP.L2 [superseded 2026-10-18, row SP.P6]; was 47.15 % at SP.L1 [superseded 2026-10-17, row SP.L2]; was 46.11 % at SP.K4b [superseded 2026-10-16, row SP.L1]; was 48.68 % at SP.K6b [superseded 2026-10-16, row SP.K4b]; was 58.3 % at SP.K4 [superseded 2026-10-16, row SP.K6b]; was 81.3 % at SP.J [superseded 2026-10-15, row SP.K4]; was 81.17 % at SP.G [superseded 2026-10-15, row SP.J]; was 81.12 % at SP.F [superseded 2026-10-15, row SP.G]; was 81.14 % at SP.E [superseded 2026-10-15, row SP.F]; was 81.3 % at SP.D4 [superseded 2026-10-14, row SP.E]; was 81.79 % at SP.D1 [superseded 2026-10-14, row SP.D4]; was 81.78 % at SP.C [superseded 2026-10-14, row SP.D1]; was 80.94 % at RI.J [superseded 2026-10-14, row SP.C]; was 80.93 % at RI.G [superseded 2026-10-12, row RI.J]; was 80.94 % at DW1 [superseded 2026-10-12, row RI.G]; was 81.03 % at DB5.3 [superseded 2026-10-10, row DW1]; was 81.35 % at DB1.4 [superseded 2026-10-09, row DB5.3]; was 99.89 % at IR6.2 [superseded 2026-10-08, row DB1.4]; was 99.95 % at L169A, row LB1 [superseded 2026-10-06, row IR6.2]; was 98.21 % at L168A, row UC1 [superseded 2026-09-30, row LB1]; was 91.98 % at L167A, the 2026Q2 vintage [superseded 2026-09-30, row UC1]; was 91.42 % at L166A, row DP1b [superseded 2026-09-29, the 2026Q2 vintage]; was 91.19 % at L165A, rows DP3/DP5 [superseded 2026-09-28, row DP1b]; was 91.84 % at L164A, rows DH1-DH5 [superseded 2026-09-28, rows DP3/DP5]; was 101.15 % at L163A, rows NL4-E3r/E4c [superseded 2026-09-28, rows DH1-DH5]; was 101.05 % at L162A, rows NL4-E1/E2d [superseded 2026-09-28, rows NL4-E3r/E4c]; was 101.09 % at L158A, rows NL5-D1 + NL5-D3 [superseded 2026-09-27, rows NL4-E1/E2d]; was 101.04 % at L155A, rows NL2-A3 + NL5-D2v [superseded 2026-09-26, rows NL5-D1/D3]; was 100.71 % at L151A, row NL3-B1 [superseded 2026-09-26, rows NL2-A3/NL5-D2v]; was 100.12 % at L150A, row NL1-A1 [superseded 2026-09-26, row NL3-B1]; was 100.08 % at L148A, row E1-pol [superseded 2026-09-26, row NL1-A1]; was 101.62 % at L147A, row E1-w [superseded 2026-09-26, row E1-pol]; was 101.63 % at L144A, row E1-ih [superseded 2026-09-25, row E1-w]; was 101.68 % at L141A, row L3 [superseded 2026-09-25, row E1-ih]; was 101.86 % at L140A, row L1 [superseded 2026-09-25, row L3]; was 104.97 % at L139A, row F1 [superseded 2026-09-25, row L1]; was 104.96 % at L135A, rows IG7c2 + PM0 [superseded 2026-09-25, row F1]; was 104.83 % at L130B, row BL1b [superseded 2026-09-25, row IG7c2]; was 104.78 % at L129A, row IG7a [superseded 2026-09-25, row BL1b]; was 104.64 % at L128C, row PC0′ [superseded 2026-09-24, row IG7a]; was 103.69 % at L127A, row RW1c [superseded 2026-09-24, row PC0′]; was 101.12 % at L124A, row IG5 [superseded 2026-09-24, row RW1c]; 101.53 % at L121A, row IG4 [superseded 2026-09-24, row IG5]; 101.55 % at L120A, row IG3 [superseded 2026-09-23, row IG4]; 102.56 % at L119B, row IG2 [superseded 2026-09-23, L120A]; 99.81 % at L118A, row IG1s [superseded 2026-09-23, L119B]; 99.88 % at L116B, rows MI6 + MI8 [superseded 2026-09-23, L118A]; 99.58 % at L113A, row N1.15 [superseded 2026-09-22, L116B]; 85.04 % at L37C, row 4a-B3 [superseded 2026-09-22, L113A]; 167.62 % at L29A, row 2.4c [superseded 2026-09-06, row 4a-B3]; 177.66 % at L28A, row 1.9; 177.83 at L25C [superseded], 176.67 at L23C [superseded], 176.66 at L22D [superseded], 176.41 at L21D [superseded], 176.18 at PQ1 [superseded], 176.17 at B1A/PQ1-pre, 175.97 at S12A, 176.05 at S2A,
    176.16 at §1.-226 [superseded]) — ⚠ these carry
    the STANDING `pf_monetary_irf`
    DIRECTION failure (NEW_SESSION_PROMPT §3C; the frozen record shows the exhibit once
    passed) — read the live reports, never this paragraph, for current values.
  - ⭑ **PREDICATE PROVENANCE TURNED AN UNPREDICTABLE NUMBER INTO A PREDICTED ONE, IN THREE PASSES.**
    Rule P16 §0.3 caught *before any run* that the "23.3 %" in circulation was measured at
    `res_window` = **1**, not the shipped **12**, so it predicted only the mover and the direction.
    §1.-115 then measured 14.9 % at 12; §1.-118 **predicted 14.9 % ± 3 pp and got 14.88 %.**
  - ⭑ **A PREDICTION WITHHELD CAN DO MORE WORK THAN ONE MADE.** P-JJ1 declined to predict LEG C's
    value because §1.-116 measured it with the PROTOTYPE, not the adopted call path. It came back
    **7.539e-05 — identical to both the prototype and §1.-107** — and that identity is what
    *establishes* the two are the same object. A predicted number would have proven nothing.

- ⭑⭑⭑ **THE RAMPED PF PATH HAS NO STOPPING TOLERANCE SINCE §1.-117.** `model/pf_solve_ramp.m` runs
  each rung through `model/pf_solve_pereq.m` until its **per-equation residual stops improving** —
  its own Newton fixed point — and the caller's **unchanged 1e-10 wall** is the only test. §1.-95's
  debt is **PAID** on the path that owns every solve that failed.
  - **Scoped to the ramp on purpose**: `pf_solve_auspac` has **16 direct call sites** (every seed,
    negative control and exhibit leg) and `pf_solve_ramp` has **three**. Three, not sixteen, is why
    the adoption is clean and revertable — and the two stopping rules now **coexist**, which the
    battery passes with but which is a fact about this battery, not a proof it is harmless anywhere.
  - ⚠ **`opt.maxit`, IF SET, ROUTES TO THE LEGACY SINGLE-CALL PATH.** That is what preserves every
    negative control that stops Newton short to make a wall visibly fail. It also means **the
    controls are not exercised under the new rule** — a disclosed coverage gap, not a hidden pass.
  - ⚠⚠⚠ **A WALL YOU SET LOOSE SO IT "WON'T MATTER" STILL DECIDES WHEN THE SOLVER STOPS TRYING.**
    PASS 21 set the inner `dynatol.f` LOOSE (1e-11) so it would "never bind inside a burst". Held
    loose it binds as the burst's **stopping point**: `sim1` returns **without taking a Newton step**
    once the iterate is inside it, and the outer loop reads that as a stall. `rb3a_probe` K3 went
    `relres` 9.871e-16 → **7.279e-13**, 738x looser — **still inside the 1e-10 wall by 137x**.
    Fixed by setting it to **1e-15, chosen BECAUSE §1.-112 measured it FAILING as a stopping rule**:
    it must never be satisfied. **Third instance in this chain of a device meant to remove a wall's
    influence re-creating it elsewhere** (§1.-111, §1.-116 PASS 19, here).
  - ⚠⚠ **CLAUSE 10 IS THE TRANSFERABLE PART**: *"any solve's achieved `relres` worse than its
    pre-change value by more than one order"*. **Eleven green tokens would have shipped PASS 21.**
    A token-only battery check cannot see a solve that is three orders looser and still inside its
    wall. **Any future stopping-rule or tolerance change needs this clause.**
  - ⚠ **TWO PREDICTIONS REFUTED, BOTH IN THE GOOD DIRECTION**: nothing came out *tighter* — the
    battery is **bit-identical**, and PASS 21's "tighter" solves were an artefact of where its loose
    wall stopped Newton; and there is **no measurable slowdown** (PF half 49 s vs 59 s), so the
    per-burst `perfect_foresight_setup` overhead I assumed mattered does not.
  - **Test the fix on the single failing object BEFORE committing a battery to it** — PASS 22's leg A
    ran `rb3a_probe` alone and came back **bit-identical**, which is what licensed the full run.

- ⭑⭑⭑ **§1.-95's PER-EQUATION STOPPING-RULE DEBT IS MEASURED PAYABLE, AND THE PROTOTYPE DELIVERS
  THE RULED CONVENTION** (§1.-116; `model/pf_solve_pereq.m`, `model/pf_solve_ramp_pereq.m` — NEW,
  and NOTHING IN THE BATTERY CALLS THEM). The device: run Dynare's Newton in short bursts with
  `opt.maxit`, feed `oo.endo_simul` back, and apply `d.relres` — **the correctness test, which
  already existed** — as the stopping rule between bursts. `options_.dynatol.f` is a single ∞-norm
  absolute scalar and cannot express that; an outer loop can.
  - **Measured**: all four `hosts`/12 solves CONVERGE (4.417e-16 / 5.528e-16 / 5.641e-13 /
    5.720e-13) and **LEG C = 7.539e-05 — §1.-107 PASS 4's EXACT value**, recovered under a
    *different* stopping rule at a *different* tolerance. The `none` control moves **0.00 %**.
    That is the test a stopping-rule change must pass: it changes **where Newton lands**, not
    **what the model says**.
  - ⚠⚠⚠ **IT TOOK TWO PASSES BECAUSE THE FIRST PROTOTYPE RAN §1.-111's MECHANISM BACKWARDS.**
    PASS 19 applied the target at **every** ramp rung, so each intermediate rung stopped at *merely
    good enough* and handed the next a **worse warm start**; the T = 400 pair then stalled at
    2.357e-10 — **worse than the ∞-norm rule's 5.641e-13**. `pf_solve_ramp` already encoded the
    fix — **`opt.maxit` applies to the FINAL RUNG ONLY** — and the copy carried that convention for
    `outer_max` and not for the target. **`mid_pereq = 0`** runs intermediate rungs to their STALL
    (a stall IS that rung's fixed point, so it is accepted and continued from). **Copy a
    convention's REASON, not just its shape.**
  - ⚠⚠ **A STALLED NEWTON CAN BE A FINISHED, CORRECT SOLVE.** The solve that killed the ruled flip
    reaches `absres` 2.047e-09 / `relres` **1.346e-11** at **iteration 4** and then does not move for
    197 more. It is **inside** the 1e-10 correctness wall the whole time; only the ∞-norm test
    disagrees. **Print `relres` beside `ok` before calling anything a failure.**
  - ⚠⚠⚠ **A PREDICATE CAN BE BUILT SO THE THING IT NAMES CANNOT SATISFY IT.** `D-FLOOR` was defined
    as *"`absres` flat WHILE `relres` still moving"* — at a Newton fixed point **both** are flat, so
    only a slowly-DESCENDING sequence could have satisfied it, which is the opposite of a floor.
    Seventh instance of the §1.-111 pattern, and the first in a predicate written the same session.
    The rule was **not edited**; the probe's own auto-generated verdict was superseded by its own
    next leg.
  - ⚠ **A NEGATIVE CONTROL MUST REACH ITS OBJECT.** PASS 19's applied its impossible target at every
    rung, so it died at the **first** rung and never tested the final-rung path it was controlling.
    Restated, it died at the final rung instead. **Check where a control fails, not just that it does.**
  - ⛔ **NOT ADOPTED.** A solver-wide stopping-rule change is a re-pinning pass, and with the
    convention it is **TWO defaults** — the staging is itself a ruling. Rule N's clause 6 **cannot
    import** (a stopping-rule change redefines the staged-attribution rows, exactly as §1.-112's
    tolerance change did; §1.-112's answer — the **dimensionless LEG C column** — is what transfers).
- ⚠ **`hosts_real` IS NOT A WAY ROUND IT** (§1.-116, rule P18). D-WINDOW empty over six rungs, for
  two independent reasons: its `PESTAR` fixed point reads **2.204e-10 at EVERY adjudicable rung**
  (bit-identical while its seed goes to 1.7e-15 — so §1.-109's number is **not** a `TOL_REL` = 1e-12
  artefact), and its shocked solve stalls exactly as `hosts`'s does. ⭑ **And the stalling equation is
  `AU_PQ_O` @Q100 under BOTH conventions — even though `hosts_real` DROPS `res_AU_PQ`.** The stall is
  not driven by the carried residual on the stalling equation.

- ⚠⚠⚠ **A DIAGNOSTIC THAT PRINTS ONE OF FOUR SOLVES CANNOT LICENSE A CONFIGURATION THAT NEEDS
  FOUR** (§1.-115, and it cost the ruled convention flip). `pf_phase2_probe.m:344-347` builds FOUR
  full-configuration solves — T=200/400 x shocked/unshocked — and sets `LEG C = NaN` unless ALL
  FOUR have `ok` true. Its **LEG B block prints `d.ok`/`iter`/`tolf`/`absres`/`relres` for `fdT0`
  ONLY**, so the post-flip report read *"LEG B ... converged = true, relres 4.417e-16 : true"* beside
  *"LEG C = NaN"* and named no culprit. The two that died were the **SHOCKED** pair, at ramp rung
  T = 100.
  - ⚠⚠ **AND THEY DIED BY THE STOPPING RULE WHILE CORRECTNESS WAS MET**: `relres` **1.346e-11**,
    comfortably INSIDE the 1e-10 wall, while `absres` 2.047e-09 never gets under `dynatol.f`
    1.526e-09 (a factor of 1.34) so Newton runs to `maxit` 201 and `pf_solve_ramp` aborts. **This is
    §1.-95's per-equation-stopping-rule debt biting for the first time** — promoted from "named, not
    fixed" to the active blocker.
  - ⚠⚠⚠ **A NEW SPECIES OF THE §1.-111 PATTERN: A *SCOPE* ERROR, NOT A THRESHOLD ONE.** §1.-114's
    LEG B ("VOID") is the **UNSHOCKED** solve, and all five of its legs varied tolerance, `PESTAR`
    and convention on **that one object**. It was true, it is still true, and it was never
    sufficient. **"State what the predicate ranges over" has to mean WHICH OBJECTS, not only which
    parameter values.**
  - ⭑⭑ **THE CONVENTION FLIP AND §1.-112's `TOL_REL` RE-PIN DO NOT COMMUTE**, and both prior records
    reproduce to four digits: `hosts` x 1e-12 -> 4 of 4 CONVERGE but LEG B fails correctness at
    **5.153e-10**; `hosts` x 1e-13 -> LEG B **4.417e-16** but the shocked pair stalls; `none` clean
    at both. **Two separately-survivable changes can be jointly fatal — cross them before adopting.**
  - ⭑ **THE TRANSITION IS ONE NEWTON ITERATION.** LEG B's `relres` is **bit-identical at 5.153e-10
    across four rungs spanning an order of magnitude** (`iter` 4,4,4,4) then drops **six orders** at
    the fifth (`iter` 5). `dynatol.f` is a *stopping* rule: while it exceeds what iteration 4
    achieves, Newton stops there and the answer behind the wall is wrong by five orders. **D-WINDOW
    (all four CONVERGED **and** LEG B < 1e-10 **and** LEG C < 1e-3) is EMPTY over six rungs**, and
    the `[inferred]` band from the `tolf`/`absres` pairs is **~4 % wide** — against §1.-112's ruled
    **two-order** margin criterion, so a hairline window would not be shippable even if real.
  - ⚠ **A PREDICATE-PROVENANCE CATCH MADE *BEFORE* A RUN, for the first time in the chain.** The
    driver memo's *"business investment's peak moves 23.3 %"* was measured by
    `convention_irf_probe.m:32`, which passes **no `res_window`** — window **1**, not the shipped
    **12**, where `max|carried|` is half. Rule P16 §0.3 predicted the mover and the direction and
    **declined to predict a size**; measured **14.9 %**. Importing 23.3 % would have been refuted by
    1.6x. **Check the call site for options the quoted run did not pass.**
  - ⚠ **`git status` clean is the revert test.** Both flipped lines and all eleven battery reports
    restored bit-for-bit; the reproduction control (K0) is what makes a post-flip diff attributable.

- ⚠⚠⚠ **PINNING IS NOT A ONE-TIME ACT** (§1.-107, and it cost a battery run). `pf_phase2_probe.m`'s
  historical leg was pinned `auspac_baseline(2*T, struct('trend', false))` when `trend`'s default
  flipped at §1.-87, under a comment reading *"the §1.-87 default flip must not silently re-baseline
  a pinned record"*. When **`res_carry`** gained a default at §1.-106, that leg was **not re-pinned**
  — so the flip did to it exactly what the comment forbids, its cold seed went from **5.646e-16 in 8
  iterations to relres Inf**, and the whole battery aborted. **A leg that reproduces a pinned record
  must pin EVERY option that has since gained a default.** Still outstanding on the same grounds:
  `probes/{trade_drift,eff_regime,ygap_carrier}_probe.m` — pin `res_carry='none'` there **before
  they are next re-run**. ⚠ And the mis-diagnosis is as instructive as the defect: the abort was read
  as *"a PF seed cannot take the convention"* and written up that way, when the live PF path takes it
  fine (`pf_solve_ramp` 2T=400, relres 1.268e-11). **The abort's POSITION in the script was the clue
  and inference from execution order is not a measurement** — the asserts before it had passed.
- ⚠⚠ **A WALL PASSING AT 7 % OF ITS BUDGET IS NOT EVIDENCE OF HEALTH** (§1.-107). Under the carried
  residual convention the PF **terminal-condition fixed point** reads `relres 6.945e-11` against a
  1e-10 wall — passing, no flag — where it read **6.621e-16** the day before. **LEG B**, which
  consumes that leg's `PESTAR`, then lands at 5.153e-10 and fails. So LEG B was the symptom and the
  fixed point was the object, and nothing in the battery pointed at it because it passed. When a
  quantity moves five orders of magnitude and still passes, that IS the finding.
- ⚠⚠ **A DIAGNOSTIC PROBE MUST REPRODUCE THE FAILURE BEFORE IT MAY EXPLAIN IT** (§1.-107). PASS 5
  swept LEG B's tolerance and returned *"STOPPING RULE"* — on a device that read `2.865e-12`
  (passing) where LEG B read `5.153e-10` (failing), because it omitted `termPE = PESTAR` from
  LEG B's real call. **The verdict was recorded and NOT accepted**, on the strength of its own
  pre-registered `P-P2` ("the device reproduces the failure"), which failed. Write that prediction
  into every diagnostic rule: without it the clause list fires on the predictions that did hold.
- ⚠⚠⚠ **ZEROING THE RESIDUALS IN A PROJECTION IS NOT "HOLDING THE ECONOMY WHERE THE DATA LEFT
  IT" — IT TELEPORTS EVERY TARGET TO ITS FITTED VALUE** (§1.-105, measured). `auspac_baseline` sets
  every `res_*` to zero from Q1. Each PAC block enters the projection carrying a real
  disequilibrium — measured at the launch quarter, **mining's target sits at 2.04× actual mining
  investment** (EC gap +0.7108), imports −0.2439, `ib_nm` −0.2293, government −0.1949, dwelling
  +0.1336, exports +0.1242 — and zeroing the residual removes the only thing holding the block
  away from its target. The projection is then the model **sprinting to its own internal fixed
  point**, and that sprint is the whole of the §1.-103 "+6 % baseline boom": carry the ten PAC
  **host** residuals at their terminal values and mean `AU_Y_GAP` goes +0.06330 → **−0.00749**,
  `U_GAP` −5.17 pp → +0.57, `I_GAP` +3.83 %/q → −0.34. `auspac_baseline` now carries
  `opts.res_carry` / `opts.res_decay` for this, **default `'none'` so the shipped path is
  bit-identical**. Three traps inside the one finding:
    * **`'targets'` is exactly inert and it looks like it should not be.** Every O-target series on
      the database is the **fitted value of its own target regression**, so `calibrateresiduals`
      returns `res_*_O` at 8.9e-16 — machine zero. The disequilibrium lives in the **HOST**
      residual (max |host| 4.97e-02), because a target above actual shows up historically as a
      persistently negative `res_AU_*` in the host. Target residual and host residual are different
      objects, not two spellings.
    * **`'all'` explodes** (+68 % `Y_GAP`): carrying the identity and state-law residuals forever
      moves the *accounting* (`res_AU_YER` closes the demand identity, `res_AU_Y_GAP` the gap
      definition), not the disequilibrium.
    * **The convention is NOT inert for the shock exhibits, despite the differencing argument.**
      Measured: signs all survive and `fx_ok` holds under both, but **business investment's peak
      moves 23.3 % (−0.139 → −0.172) and its peak quarter Q14 → Q16** against `monetary_irf`'s 1e-2
      relative walls — mining carries the largest launch residual and is inside a 346-quarter share
      transition, so its weight inside "total business investment" is exactly what the convention
      changes. Adopting the convention is a **RE-PINNING pass**, never a default flip.
  ⚠ And the reading that outranks all of it: **a change in `WALL T7` under this option is not a
  change in the model.** T7 as written measures how far the launch data sits from the model's own
  fixed point — a **fit** statistic wearing a stability wall's clothes.
- ⚠⚠ **A BRAKE AND A FEEDBACK GAIN ARE DIFFERENT OBJECTS, AND A "BRAKE" CAN BE SIGNED THE WRONG
  WAY** (§1.-105). The wage Phillips slack leg was recommended as the thing that would self-limit
  the boom. It **amplifies** it: `au_w_slack` × {0, 0.5, 1, 2} → mean `Y_GAP`
  {+0.0485, +0.0544, +0.0633, +0.1451}, monotone increasing, non-solving from ×3. Slack raises
  wage growth, wages outrun the price pass-through, real labour income rises — and real labour
  income **was** consumption's target (`AU_HH_OCOR_L = const + log(AU_HH_DIR)` [superseded at P52: the target now reads private potential income `AU_HH_YPOT`]). **Measure the sign
  with a null control before designing the pay**; the null control here moved in the direction
  opposite to the recommendation that motivated the probe. Two further standing facts from the same
  sweep: closing the level through the rate channels needs **×25** of three numbers AUSPAC ports
  or imposes, and within that family **`a_c_i` alone carries +4.48 lp of the +5.54 while the two
  INVESTMENT rate loadings carry −0.03 and +0.04 — they are inert on the level**.
- ⚠⚠ **A COMMENT IN `au_pac.mod` CONTRADICTS ITS OWN EQUATION about which object the non-mining
  investment target scales with** (§1.-77, a production READING — nothing in `archive/` was
  touched). `:2489` says of `ln_Leff_cyc`: *"ib_hat keys off THIS (exogenous) instead of
  potential, so capital can't chase its own output contribution → the deepening loop is broken
  (k*→0)"*. The equation at `:2147` keys off `ln_QN_nm_cyc`, which IS capital-inclusive
  (`dln_y_star_nm` carries `alpha_nm*dln_k_nm`, `:2425`), and the loop closes through
  `dln_k_nm ← dln_k ← dln_ib`. `ib_hat` is the live `pac_ib_nm` target in both regimes
  (`:2224`, `:2226`). The FR-BDF anti-deepening fix was applied to `ih_hat` (`:2192`) and
  `ib_m_hat` (`:2389`) but **not** to `ib_hat`. Consequence, arithmetic: long-run desired
  capital solves `k = leff − sigma_nm·rKB/(1−alpha_nm)`, so the user-cost elasticity is
  **0.8255** rather than `sigma_nm` = 0.5366 — a **53.8 % amplification**; the labour-supply
  elasticity is 1 either way so the BGP is unaffected. **AUSPAC ports the EQUATION**, per the
  repo's own doctrine that the compiled model is authoritative and prose never is.
- **Step 5's mint units are GENERATED, not hand-copied** (`blocks/make_design2.m` +
  `design2_spec.m` + `design2_mint.m`). A hand-copy of a 250-line production companion is a
  snapshot that goes stale silently; the generator reads the companion from `archive/aux/`
  every run and ERRORS if its shape has moved. `consumption_design2.mod` stays hand-written —
  it is the §1.-71 ratification article.
- **The minted h-vector is INVARIANT to the host's error-correction expression** (§1.-76,
  measured). `consumption_design2.mod` ships the §1.-71 host form and the five generated units
  ship the §1.-74 corrected one; all six reproduce their frozen literals bijectively at bit
  level. `hVectors.m` implies this — it reads {ec speed, ar lag, discount} and the companion,
  never the EC's target expression — but nothing had tested it. **Consequence: the §1.-74
  defect was a SIMULATION defect only. The expectation was always right; the error correction
  was pointed at the wrong object.**
- **Growth neutrality is COMPANION-INDEPENDENT, now tested on the six real companions**
  (`design2_mint.m` LEG 5 / WALL D): perturb a companion coefficient and the h-vector must
  MOVE while the GN scalar stays BIT-IDENTICAL. Both halves are required — a test in which
  nothing moved would be vacuous. This is the claim `aux_consumption_dd.mod`'s own header got
  wrong.
- ⚠ [superseded 2026-10-07, DB3.1 (register §1.-741): the LIVE price target is the inflation-target PRICE-LEVEL path, `AU_PQ_O =
  res_AU_PQ_O + log(AU_PQ_NM) − AU_PQ_NM_CYC/100` (§1.-491, R85), with a belief component `AU_PQ_HAT`; unit labour cost reaches prices
  through the SHORT-RUN leg only (`AU_PIW_GAP*au_pq_ulc_sr`). The paragraph below records the §1.-75 design of the dd price block as it
  was, kept as history.] **In a dd-form price block, the target must carry TREND unit labour cost, not actual**
  (§1.-75). This is the one place where the FORM, not a missing block, changes an answer.
  Production's `piQ_hat` targets the de-trended price level and has no trend driver at all;
  actual ULC reaches it only through the host's short-run leg. The dd form requires a trend in
  the target and ULC is the only one available — so with ACTUAL ULC there, a downturn raises the
  DESIRED price level persistently (employment falls less than output, measured productivity
  falls, `W - prod` rises) and the inflation response signs POSITIVE on a tightening. Trend
  productivity fixes it inside the family form; the cyclical part still reaches prices through
  the short-run leg, which is where production puts it.
- **Every block that reads a supply-block state must add it to its DERIVED range mask.** The
  labour series end 2025Q4, a quarter before the consumption panel, and the symptom is
  `pac.estimate.init: Some variable values are missing in the database` — which names neither
  the block nor the series.
- **`aggregate()` cannot parse comments in `simulation/identities/*.inc`.** A `//` line there
  fails with `Malformed equation` from `aggregate>getequation`. Document identities in the block
  that creates them, not in the include.
- **Not every block wants a composite target.** Declare one only where the production target
  genuinely carries gap content. Consumption's does (`a_c_i`, `a_c_pi`, `a_c_yh`, `a_c_PAYG`
  all nonzero); mining's does not (`sigma_ibm = 0`), so `blocks/mining.mod` ships a SIMPLE
  `kind = dl` target — a kind-ll component there would be a zero-loaded channel, the Check J
  failure mode. **`kind` must be declared for `dl`**: Dynare infers `dd` for any nonstationary
  target over a `var_model` (register §1.-46 — 'dl' can NEVER be inferred).
- **The per-block precondition has THREE outcomes, not two** (§1.-73). Read the production
  target's gap loadings off the compiled model *before* choosing a form, then:
  | reading | form | example |
  |---|---|---|
  | loadings zero | SIMPLE target, kind declared | mining (`sigma_ibm = 0`) |
  | loadings live AND the gap is constructible on the bridge | Design II composite | consumption, `ib_nm`, `ih`, `pQ_nm` |
  | loadings live but the gap is NOT constructible | SIMPLE target **+ a named migration debt** | `n_nm` (`a_n_y = 0.257` on `yhat_nm_dem`, which needs potential output) |
  The third case is the one that invites a mistake in both directions: wiring a component at an
  invented weight is the Check-J failure mode, and fabricating a filtered potential-output object
  to construct the gap is the supply-side work AUSPAC defers. Name the debt instead. Where the
  content actually goes meanwhile: an O-target built on OBSERVED output carries trend *and* cycle,
  so the gap content rides inside the dd component until potential arrives.
- **A declared kind-ll component must arrive in its host with weight** — `gates/pilot_gate.m`
  WALL 6 is AUSPAC-side Check J. It compares CONTRIBUTIONS (|h| × std of the state), never raw
  coefficients: the dd component's h multiplies a growth state ~5e-3 and an ll component's h
  multiplies a gap in percent/quarter ~1, so a coefficient comparison is the percent-vs-fraction
  category error. It carries an inline negative control.
- **An O-target and a single driver cannot both be companion members.** They are the same
  series up to an affine map, so the cross-equation residual covariance is singular and `sur`
  dies on `chol` (`sur.m:161`). Declare one; estimate equation-by-equation with `dyn_ols`.
- **`dyn_ols` cannot read a single-equation model**: `get_ast` does
  `ast = tmp.abstract_syntax_tree` and `loadjson_` collapses a one-element array to a struct,
  so `getEquationsByTags` rejects it. A block needing one estimated equation needs a second
  real one (`blocks/policy.mod` uses production's own AR(2) pair).
- **Derive every date from the data.** Blocks arrive with different vintages — mining
  investment ends a quarter before the consumption panel — so a hardcoded terminal date
  silently launches an experiment off a row of NaNs.
- **The long-horizon baseline is not a balanced growth path.** Each block drifts at its own
  estimated rate while the demand remainder is held fixed, so GDP composition drifts over a
  long run. Read long-horizon shares at the launch point, never the terminal one.
- The backward simulator's Newton reads `options_.dynatol.{f,x}` (defaults 1e-5); walls that
  are solver-tolerance-sized must pin these first. ⚠ **`dynatol.f` is an ABSOLUTE residual
  tolerance**, and the demand identity is written on cvm LEVELS of order 1e5, so double
  precision floors the achievable residual there at ~1e-10: **1e-12 is unreachable** and the
  gates run at 1e-9 (§1.-73). It only ever appeared to work while the model was fully recursive
  — until dwelling investment arrived, no equation read `AU_YER` contemporaneously and the
  Newton hit the solution in one step. Two things make this hard to diagnose: the first symptom
  is `Newton failed on iteration i = 1`, and Dynare's own failure-REPORTING path then calls a
  function that does not exist in 7.0 (`dynamic_backward_model_for_simulation`,
  `+backward_model/simul_nonlinear_model.m:148`), so an unmeetable tolerance surfaces as an
  undefined-function crash.
- ⚠⚠ **NEVER WRITE A DIFFERENCE AS AN EXPLICIT TWO-LAG SUBTRACTION IN A PAC HOST — USE
  `diff()`.** §1.-73 recorded the Path-B abort's trigger as "two `diff(log(·))` terms combined
  with `+` or `-`". **That description is too narrow and it cost a run.** At §1.-78,
  `au_binv_ygap*(AU_Y_GAP(-1) - AU_Y_GAP(-2))` — a plain level variable, no unary operator
  anywhere in the term — aborted the preprocessor with the identical
  `optional:1179 ... Assertion 'this->_M_is_engaged()' failed`. The mathematically identical
  `au_binv_ygap*diff(AU_Y_GAP(-1))` compiles. So the rule is about the SUBTRACTION SHAPE, not
  about logs, and the workaround is the same one §1.-73 found for the log case: write it with
  the operator. The prediction "AU_Y_GAP is not a log, so this cannot trip the abort" was made
  in a comment and was **wrong** — recorded here rather than quietly deleted.
- ⚠ **A PAC host equation may not combine two `diff(log(·))` terms with `+` or `-`.** It aborts
  `dynare-preprocessor` 7.0-arm64 on an unguarded `std::optional` dereference
  (`optional:1179 ... Assertion 'this->_M_is_engaged()' failed`) — a hard abort, not a
  diagnostic, and **the historical Path-B `std::optional` signature that §1.-69's Phase-0 probe
  recorded as never reproducing on Dynare 7. It reproduces.** Write the mathematically identical
  single-unary-op forms instead: `diff(log(X/Y))` and `log(X(-1)/Y(-1))`. Minimal reproducer plus
  its compiling control: `probes/pac_host_{two,one}_difflog.mod`, driven by
  `probes/run_pac_host_probe.m`; the trigger was isolated by varying composite-target use,
  component count, member count and the block's economics — none of those crashes on its own.
  Upstream-reportable; nothing is filed from the repo.
- **"Could not normalize the static model" is a WARNING, not a failure.** It is printed for
  every block here, including the ones that estimate and simulate. Do not chase it, and do not
  use raw `dynare-preprocessor` runs to judge whether a block builds — judge by `dynare()`.
- Coefficient policy unchanged from production: impose targets, estimate speeds, disclose
  calibrations. AUSPAC estimates are never tuned toward production values; parity is
  adjudicated at the IRF/property level (§6 of the scoping doc).

### ⚠⚠⚠ `AU_PIW_GAP` IS AUTONOMOUS — a LIVE-WEIGHTED, PERMANENTLY-INERT TARGET COMPONENT (§1.-125)

```
AU_PIW_GAP = au_piw_ar_L1*AU_PIW_GAP(-1) + res_AU_PIW_GAP     (consumption_joint.mod:768)
```

The wage-inflation gap enters the **price target** at `a_pQ_w_w`, a weight ported from
production's **dominant** price loading `a_pQ_w = 0.4367` — and it is **an AR(1) in its own
residual with no driver whatever**, so `a_pQ_w_w*AU_PIW_GAP` contributes **exactly zero** to every
shock AUSPAC can produce. Swept over all seven composite targets, **it is the only autonomous
component in AUSPAC** (`probes/phase_probe.m` SECTION 3b re-runs the sweep).

⚠⚠ **THIS IS THE BLIND SPOT `CLAUDE.md` NAMES FOR CHECK J, IN ITS OWN WORDS**: the guard catches
*"the coefficient is orders of magnitude too small"* and **not** *"the coefficient is fine but the
state never moves"*. Check J cannot see it, Check T does not ask, and **no AUSPAC guard asks either.**

⭑ **THE CHERRYPICK CONVENTION HAS A FIFTH MEMBER THAT WAS NEVER COMPLETED.** Six perceived
companion states receive a **realized** law from another block at cherrypick — `AU_I_GAP` (Taylor
rule), `AU_Y_GAP` (supply identity), `AU_HD_GAP` (dwelling stock), `AU_PI_GAP` =
`100*diff(log(AU_PQ))−AU_PIBAR`, `AU_U_GAP` (Okun), `AU_RKB_GAP` (10-year). **`AU_PIW_GAP` alone did
not**, so its *perceived* AR(1) silently does double duty as the realized law. The analogous
realized law is **constructible from objects already in the model** — AUSPAC has a wage host
`AU_W`, exactly as it has a price host behind `AU_PI_GAP`.

⚠ **PARTLY KNOWN, AND THE OVERLAP MATTERS.** §1.-73 and this file (the perceived-persistence note
above) already disclose that `AU_PIW_GAP`'s **minted h** is AUSPAC's weakest (ρ 0.0117, "nearly
white") and `pilot_gate` WALL 6 walls it at ratio 4.311e-03. **That is a weaker claim about the
EXPECTATION weight.** This one is about the **state having no driver**: not weak, **dead**.

⚠ **SCOPE — do not overclaim it.** AUSPAC's wage→price channel is **not** absent: `AU_PQ_O` reads
`AU_W` directly (§1.-75/-76) and the host carries `au_pq_ulc_sr*diff(log(AU_COE/AU_YER))` at
157,670x on the drop-one control. What is dead is the **component**, specifically. **Not fixed** —
wiring a dead channel is a model change and it sits in STAGE 5's debt ledger with its own ruling.

### PHASE PARITY: WHAT IS RULED, AND WHAT MAY NOT BE RE-CHASED (§1.-125)

All four peak-quarter legs carry a **measured** attribution and **phase stays BLOCKING and RED on
all four** — which is the ruled outcome, not an open item:

| leg | AUSPAC | cert | verdict |
|---|---|---|---|
| business inv | Q15 | Q11 | **(A) SPEED-EXPLAINED → S-3** — reachable at `au_ecm_pac_binv` ≈ 0.0848 |
| dwelling | Q11 | Q7 | **(A) SPEED-EXPLAINED → S-3** — reachable at `au_ecm_pac_ih` ≈ 0.1827 |
| consumption | Q30 | Q10 | **(C) STAYS RED** — unreachable at any speed in range |
| prices | Q37 | Q5 | **(C) STAYS RED** — unreachable at any speed in range |

⛔ **THE TWO S-3 LEGS ARE NOT A LICENCE TO RE-ESTIMATE.** They are *new economics*, recorded as
sized opportunities; production's speeds are estimated on a **different object** (§1.-71: 0.1313 vs
0.2006, "same order, different thing") and *never impose a stylised fact against a significant
estimate*.

⛔ **AND THE TWO (C) LEGS MUST NOT BE DEMOTED ON "THE FORCING IS LATE".** Their targets *do* peak
late (Q28, Q27) — but the lateness is dominated by a component whose **derived** reference closure
reaches an AUSPAC PAC host (`AU_HH_OCOR_L` 86.1 %, `AU_PQ_O` 99.9 %). That is **the same estimated-speed
fact restated one equation upstream**, not measured-permanent absent belief content, and demoting on
it would launder a speed result as a structural absence.

⚠ **AND WHEN YOU CLASSIFY, DERIVE — DO NOT TYPE.** PASS 31 hand-typed those `[ENDOG]` flags and got
two wrong (`AU_PI_GAP` reads `AU_PQ`; `AU_YH_RATIO` reads `AU_U_GAP`/`AU_Y_GAP`). The verdict
survived, but a typed classification **inside an instrument** is this repo's dominant failure mode
wearing a lab coat.

### CHECK X — `auspac/aux/check_auspac_structure.py` (§1.-126), and the two traps it was built from

```
python3 auspac/aux/check_auspac_structure.py [--controls]
```

Three questions nothing else in AUSPAC's guard set asks, all answered from the compiled model's
own equations, MATLAB-free, all ratcheted against `auspac/aux/auspac_structure_pin.txt`:

* **X-S1** autonomous composite-target components — **closes the blind spot `CLAUDE.md` names for
  Check J in its own words** (*"the coefficient is fine but the state never moves"*).
* **X-S2** declared-but-unread names, asking **Dynare's** question ("does an equation read it?").
* **X-S3** perceived-state completion — every non-O-target companion member must get a **realized**
  law from another block at cherrypick.

⛔ **`CHECK X: 2 OPEN/FAIL item(s)` IS THE EXPECTED TOKEN, NOT A REGRESSION.** `AU_PIW_GAP` is
seeded **OPEN** in the pin because it is an **unpaid debt** (Stage 5), and an OPEN entry is
reported on **every** run until it is paid or re-adjudicated. Do not "fix" the token by flipping it
to `EXPECTED`.

⚠⚠⚠ **TRAP 1 — ASK A LIVENESS QUESTION OF THE HAND-WRITTEN SOURCE, NEVER OF THE GENERATED ONE.**
X-S2's first draft asked "declared but unread?" of `model/consumption_joint.mod` and returned **0 of
367** — **a pass that could not have failed**, because the joint model is *generated* by
`aggregate()` and a generator emits only what it references. It now sweeps the 19 hand-written
`auspac/blocks/*.mod`, which are AUSPAC's analogue of production's hand-written `au_pac.mod`.

⚠⚠ **TRAP 2 — `@#for … in …` LOOPS LIVE *INSIDE* THE BLOCKS' DECLARATION SECTIONS.** A declaration
parser that strips `//` comments but not `@#` directives reads the preprocessor's own keywords as
declared names: the second draft reported **10 dead names, all the token `in`**. Strip `@#` from the
declaration text as well as from the body.

### STAGE 1 OF THE RDP DRIVER: FIVE TRAPS FROM THE SIX-SHOCK PARITY BATTERY (§1.-133)

`parity/shock_battery.m` (+ `phase_attribution.m`, and the shared `shock_defs.m` /
`shock_run_arm.m` / `shock_base_of.m`) compare AUSPAC against the six certified standard shocks
that had no comparison, and record the `eps_ibar_us` **null port**. Run them BY NAME with CWD =
`auspac/model/` through `parity/run_shock_battery.m` / `run_phase_attribution.m`. Neither writes a
sealed report and neither re-runs a battery item.

⚠⚠⚠ **A NAMED COUNTERPART IS NOT NECESSARILY A NORMALISABLE ONE, AND `AU_POP_L` IS THE CASE.** The
driver's own §2 table gives `AU_POP_L` as AUSPAC's `eps_pop_bar` counterpart. Production
normalises `pop_lr` on **effective labour** (`ln_Leff_cyc` @Q399), and **`AU_POP_L` reaches
`AU_ELS_L` through NO path** — it enters exactly one equation, `AU_HD_GAP`, and it enters it **in
DIFFERENCES**. The measured base is **exactly `0.000e+00`**, below `make_shock_csvs.m`'s own 1e-12
skip floor, so the arm produces **no comparable leg at all**. The like-for-like instrument is
`AU_POP_L + AU_NSUP_L + AU_LSUP_L`. ⭑ **Before running any new shock, DERIVE AUSPAC object the
certified normalisation is actually defined on** — read `make_shock_csvs.m`'s `base` switch, not
the shock's name. §1.-96's double-carry is not a labelling nuisance; it decides whether a shock can
be normalised at all.

⚠⚠⚠ **AN AUTOREGRESSIVE OWN-LAG IS PROPAGATION, NOT SOURCE — AND A SHARE THRESHOLD CANNOT TELL
THEM APART.** The first version of `phase_attribution` decomposed each linear filter into its own
equation's terms *including* the lag, and **15 of its 16 attributions named the leg's own lag** at
83–96 %: *this leg peaks late because it peaked late last quarter.* Its `(M) MULTI-SOURCE` guard —
which fires when NO contributor reaches 50 % — **could not see it**, because one contributor
reached 96 %: maximally confident, maximally uninformative. **Decompose a filter in CONVOLUTION
form** (`y_t = Σ_k ρ^k Σ_j c_j x_{j,t-k}`, exact from `y_0 = 0`, which holds because every path here
is a DIFFERENCE of two simulations that coincide before Q1) and the own-lag term disappears into
each driver's `ρ^k` weight, where it belongs. Then follow the closure **transitively** to an AUSPAC PAC
host or an exogenous — §1.-125's actual device.

⚠⚠ **AN IDENTITY WALL MUST BE DERIVED FROM THE SOLVER, NOT TYPED.** A flat `1e-8` *relative* wall on
a node identity **fires on nodes that are correct**: `auspac_baseline` pins `dynatol.f = 1e-9`, an
**ABSOLUTE** Newton tolerance (§1.-73), so each simulation satisfies every equation only to ~1e-9
and a node amplifies that by its own coefficient scale K. `AU_PI_GAP` carries a **×100** unit bridge
(%/q against a log level), K = 101, floor ≈ 2e-7 — and its measured error is 8.7e-08. **The floor is
`2 · K · dynatol.f`, computed per node.** It keeps its teeth: a dropped ×100, a wrong sign or a
missing term is wrong by an O(1) fraction of the terms, **five orders above the floor**. This is
§1.-81's own device applied in the other direction (there, an ABSOLUTE wall below the fp floor was
replaced by a derived one; here a RELATIVE wall below the SOLVER floor is).
⭑ **AND THE TELL WAS THREE IDENTICAL NUMBERS**: three different shocks returned `8.7174e-08` to five
significant figures, which arms cannot share unless the error comes from the one thing they share —
the baseline solve. **When an error is identical across arms, look at what the arms have in
common, not at what distinguishes them.**

⛔⛔⛔ **A KILL CLAUSE THAT NAMES ITS OWN DIAGNOSIS IS A HYPOTHESIS WEARING A RULE'S CLOTHES.** The
rule that fired above read *"the node table is wrong — do not adjust the tolerance"*. It offered
exactly one explanation for a fired assert and forbade the alternative, **and it was the wrong
one.** Obeying it literally would have meant "fixing" a correct node. **Kill on the SYMPTOM;
diagnose afterwards.** Write *"stop and diagnose"*, never *"X is wrong"*.

⭑ **AND WHEN A GUARD GOES RED ON A NEW ARTEFACT, ASK WHETHER THE CLAIM IS WRONG BEFORE ASSUMING THE
GUARD IS OVER-FIRING.** Check T went **FAIL** on the two new reports with three absence-claim
candidates. All three turned out to be window artefacts of the deliberately over-inclusive detector
— the no-driver claim was about a different variable each time — but that was established by
**reading each sentence**, and the pin entries in `aux/auspac_claims_pin.txt` say so.

- ⭑⭑⭑ **THE AUSPAC HAS AN EQUIVALENCE TEST SINCE §1.-140 — `python3 auspac/aux/check_equivalence.py`
  (CHECK Z)**, run after `matlab -batch "run('auspac/parity/run_equivalence_battery.m')"`. All ten
  certified shocks on ONE 15-leg table; every leg `INSIDE | NEAR(chain) | ATTRIBUTED(PD-n) |
  ATTRIBUTED(unported:blk) | NULL | DEFECT`. The ledger is `aux/equivalence_ledger.txt` (ruled
  2026-08-24: only PD-1/4/5 permanent), the ratchet `aux/equivalence_pin.txt` (DEFECT at ZERO — an OPEN
  line keeps Check Z FAILING; unported counts may only fall). **It is each port's acceptance test.**
  Band: sign · |Δq| ≤ 1 · |ln ratio| ≤ 0.07 (certificate); 0.36/8q diagnostic. Rule P51.
  [superseded] ⚖ **RETIRED at row P0.1 (= N0.3, register §1.-580, 2026-09-25):** the equivalence battery, the
  shock battery, phase attribution and Checks Z and Q no longer run in any battery or guard sweep (the charter
  retired production as the benchmark). Their last measured run (L135A, model 12468d041339) is sealed in
  `parity/retired_parity_L135A/`; the scripts stay runnable by hand, and nothing reads what a hand run writes.
