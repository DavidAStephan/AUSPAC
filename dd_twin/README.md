# dd_twin — the parallel genuine-dd model on the native Dynare ECB stack

Register §1.-68 (the ruling) / §1.-69 (Phase-0 probes + plan, see
`research/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md`). **The production ll model under
`dynare/` — its gates, pins, and the RDP — stays authoritative and untouched until a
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
- `parity/` — parity exercises against the certified ll answers, plus `twin_baseline.m` (the
  shared inversion-then-forward-baseline setup) and `run_parity.m`. Both sides of every
  comparison are READ, never assumed: shock conventions and certified numbers are parsed out
  of `dynare/pins/CURRENT_IRF_PINS.txt` at run time.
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
- `gates/` — twin walls. `pilot_gate.m` carries six: baseline replication (invert residuals on
  history → re-simulate → reproduce observations), the identity residual, the zero-residual
  counterfactual, the Design II per-component mint, the frozen-literal bijection, and the
  twin-side zero-loaded-channel guard. Report token is the verdict; reports (`*_report.txt`)
  are tracked and self-dated.
- `probes/` — design feasibility probes: `target_info_probe.mod` (the `pac_target_info`
  composite-target shape, register §1.-69 §5 Design II), `trend_entry_{coint,level,dl}.mod`
  + `run_trend_entry_probe.m` (how an I(1) trend enters a `var_model` companion — §5(iii),
  resolved at §1.-71), and `pac_host_{two,one}_difflog.mod` + `run_pac_host_probe.m` (the
  §1.-73 preprocessor abort and its compiling control — a one-line delta apart).
- `parity/govt_shock.m` — parity exercise 3, the first that tests the twin's DEMAND MULTIPLIER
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
  `research/dd_twin_consumption_p2_2026-08-20/DESIGN_II_RATIFICATION.md`):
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
    expectation; production error-corrects to the FULL target. Restoring it multiplied the twin's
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
  writes into `ln_QN_nm`; capital accumulates the twin's OWN investment, so potential is an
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
  escapes it the same way the twin now does — `u_star_gap` exogenous, AR(0.97), calibrated.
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
  are all read at the terminal quarter. Measured now: the twin's demand shares leave a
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
- **THE PF TWIN: PHASE 0 PASSES, PHASE 2 IS BUILT AND SOLVES, THE HORIZON IS UNSETTLED**
  (§1.-80). `probes/pf_phase0_probe.m` + `probes/pf_phase2_probe.m`; builders
  `model/build_joint_pf.m` (the PF variant of the joint model) and `model/build_joint_mce.m`
  (the forward-expectations transform).
  - **PF works on the twin WITHOUT A STEADY STATE.** Production's PFMODE runs `steady;` first;
    the twin is in trending levels with no balanced growth path (§1.-72) and there is nothing to
    find. Phase 0 solves it anyway and proves the harness bit-exact: **with `maximum_lead` = 0 a
    PF solve IS the backward recursion** (block-lower-triangular stacked Jacobian), and the two
    agree at **0.000e+00** from a flat guess 9e+09 wall-units away.
  - ⚠ **`options: stochastic` on line 1 blocks PF, and the twin had it too.** §1.-66 recorded it
    as production's "unknown-#1 blocker"; `build_joint.m` has been writing it into the twin's
    joint model since §1.-70. The PF variant differs on line 1 **and nowhere else**, asserted.
  - ⚠⚠ **PIN `dynatol` ON EVERY SOLVE, NOT ONCE PER SESSION.** `dynare()` returns a FRESH
    `options_`, so the 1e-9 that `twin_baseline` and `pilot_gate` set is gone after any
    recompile. And it is ABSOLUTE (§1.-73) while the twin's endogenous span 1e5 down to ~1e-4 in
    one vector — the default 1e-5 is 1e-10 relative on the first and 10% on the second. It cost a
    1.171e-02 "model disagreement" that was nothing of the sort.
  - **The MCE transform is GENERATED from the compiled model**, not hand-written: all ten PAC
    hosts are parsed by shape and rewritten to production's m=1 recursion
    `PE = (1-ec)*beta*PE(+1) + ec*(TARGET - TARGET(-1))`, beta READ from `model_object.json`.
    ⚠ It DELETES 41 auxiliaries (each the sole reader of a retired growth-neutrality term), so the
    MCE model is **not** a superset of the backward one — any by-name map must survive that.
  - ⚠⚠⚠ **THE FORWARD TWIN SOLVES AT T=80 AND NOT AT T=160, SO HORIZON INSENSITIVITY IS
    UNESTABLISHED AND ITS NUMBERS ARE NOT USABLE FOR PARITY.** Two explanations tested and RULED
    OUT: the horizon exceeding `T_valid` (moved inside it, still fails) and the initial guess
    (horizon continuation added, still fails — the obstacle is not where Newton starts). **What
    is left is the TERMINAL CONDITION and it is a modelling step**: PE is pinned to zero at T+1
    but the twin's targets DRIFT, so the converged expectation is `ec*g/(1-(1-ec)*beta)`, not
    zero. The twin needs a terminal condition derived from its own drift — the same object
    §1.-72's "no balanced growth path" says it lacks.
  - ⚠ **`simul_backward_model` RETURNS FEWER VARIABLES THAN IT USES.** All 118 endogenous are in
    the inverted `init`; the backward output carries only 71 — it drops the AUX family. Initial
    conditions must come from `init` and comparison sets from the output, and conflating them
    seeds 47 auxiliaries at zero (an `AUX_ENDO_LAG` of a cvm level is ~1e5) and leaves the solver
    with no fixed point.
- ⚠⚠⚠ **THE POLICY RATE WAS THE WRONG OBJECT FROM §1.-70 TO §1.-78, AND CORRECTING IT WAS WORTH
  NINE TENTHS OF THE TWIN'S MONETARY TRANSMISSION** (§1.-79, measured). Production's `i_gap` is the
  **NOMINAL** cash-rate gap (`au_pac.mod:110`, `:2261`; where it wants a real rate it writes
  `i_gap - pi_au_gap` out, `:1788`). The twin's `AU_I_GAP` was an **ex-post REAL** gap, under a
  header in `build_dbase.m` asserting *"Same object class as production's belief state i_gap"* — so
  every block loading it at `a_c_i` / `a_ih_uc` / `a_pQ_i` was applying a nominal-rate coefficient
  to a real-rate state. **How it survived four sessions of parity work is the lesson: under a
  MONETARY shock the two objects move together, so every sign leg parity 1 tests passes either
  way.** They come apart under an INFLATION shock — which the twin could not construct because it
  had no inflation target. The defect and the thing that would have exposed it were the same
  missing block. Measured on the correction alone, before the rule was added: the two objects
  correlate **+0.594**, and the realized policy law's persistence went from an AR(2) summing to
  **0.663** to one summing to **0.9665** (production's `lambda_i` = 0.9576) — **the ex-post real
  rate was contaminated by realised quarterly CPI noise, which was destroying the policy state's
  persistence.** Consumption's monetary response: **10.36% → 134.86% of certified**. §1.-74's
  attribution of the chronic 1–11% magnitudes to "no Taylor rule, reduced belief companions" was
  wrong about the dominant cause. **The fix is production's own anchor** — `ibar` AR(0.985) to
  `i_ss`, `pibar_au` at `lambda_pibar`/`omega_pibar`/`pi_ss_au` — with all five constants READ from
  `dynare/aux/model_object.json`, never typed. ⚠ `ibar` is NOT wired to `pibar`: register §5.47
  ruled that Fisher wiring "not worth doing".
- **THE TAYLOR RULE IS LIVE, ESTIMATED, AND ITS FREE ESTIMATES LAND ON PRODUCTION'S** (§1.-79).
  Production's form verbatim (`au_pac.mod:2291`), B1's activity leg on the unemployment gap,
  estimated in REDUCED form because `dyn_ols` is linear in parameters and `(1-rho)*alpha` is not.
  Recovered: `rho` **0.9616** vs `lambda_i` 0.9576; `beta_u` **0.5954** vs 0.6440; `alpha`
  **1.0700** vs a calibrated `alpha_i_live` 0.3001 — and 1.07 is essentially production's own
  commented-out `alpha_i_live = 1.04` [superseded] — a DEAD line in `au_pac.mod` reading
  `// Taylor-principle live inflation response`; the LIVE value is 0.3001.
  ⚠⚠ **The 100× bridge is ABSENT and its absence is the correct port**: production writes
  `100*u_gap` because ITS u_gap is fraction class; the twin's `AU_U_GAP` is already pp.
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
  where the theory is a Phillips curve** — the twin's wage host loads `au_w_slack*AU_U_GAP(-1)`,
  which is production's own form and is correct. Everywhere else, load the CHANGE.
- **THE IMPORT SCALE DRIVER IS PRODUCTION'S I-O INDEX, AND THE ELASTICITY IS IMPOSED AT 1**
  (§1.-78, principal ruling). `AU_IAD_L` is the twin's port of `ln_d_iad_ne` (`au_pac.mod:3003`):
  weights are import-content-weighted expenditure shares `mu_i*w_i / Σ mu_j*w_j`, and the
  reconstruction reproduces production's compiled `w_iad_ne_*` **bit for bit** (block report
  CHECK A, |diff| = 0). Two things worth carrying forward:
  - ⚠ **The `q_iad_*` intensities carry ZERO aggregate elasticity.** Every one of them is a
    DERIVED RESIDUAL pinned so the value-weighted average is exactly 1 (`au_pac.mod:1655`,
    `:1663`, `:1753`), so they redistribute import content across sub-components and nothing
    else. The prompt's claim that they make the index "grow FASTER than raw absorption by
    construction" does not follow, and the twin's inability to build the sub-splits costs it
    only the composition refinement. What actually differs from raw absorption is the
    `w_iad_*` — government at 0.0833 against a 22.9% expenditure share, and exports at 0.1316
    against zero.
  - ⚠ **Fold the `ig` leg, do not drop it.** Dropping general-government GFCF puts the weights
    at 0.9543 and silently turns "impose 1" into "impose 0.954". Gate WALL 10 and the block
    report's CHECK B are the two guards.
- ⚠⚠ **PORTING A TARGET DRIVER WITHOUT ITS STOCK-FLOW CLOSURE IS A HALF-PORT, AND IT
  DESTABILISES** (§1.-77, measured). Production's `ib_hat` scales with CAPITAL-INCLUSIVE
  potential `ln_QN_nm_cyc`; that form was tried in the twin and business investment's share of
  GDP passed 2× its launch value by **Q128** and reached **13×** by Q520. The driver is not the
  problem — the missing restriction is. Production ties the investment FLOW to the capital
  STOCK through the BGP loading `dln_k = (1−δ−g)dln_k(-1) + (δ+g)(dln_ib − g_ib)`
  (`au_pac.mod:2364`), so its deepening loop has a fixed point; the twin drives a flow toward a
  LEVEL target with no I/K restriction anywhere, so the same driver compounds. The twin uses
  the EXOGENOUS labour trend instead — the form production's own comment describes — and an
  I/K stock-flow closure is a NAMED DEBT.
- **A declared-but-unread `varexo` is a HARD PREPROCESSOR ERROR in Dynare 7**, not a warning:
  `ERROR: AU_YER not used in model block`. That is a free liveness check and worth knowing — it
  is the mirror of what `find_dead_names.py` has to work to establish on the production side.
  (An unused *parameter* is only a warning, so the check is one-sided.) Met at §1.-77 when the
  business-investment scale driver moved from observed GDP to potential output and `AU_YER`
  stopped being read.
- ⚠⚠ **A COMMENT IN `au_pac.mod` CONTRADICTS ITS OWN EQUATION about which object the non-mining
  investment target scales with** (§1.-77, a production READING — nothing in `dynare/` was
  touched). `:2489` says of `ln_Leff_cyc`: *"ib_hat keys off THIS (exogenous) instead of
  potential, so capital can't chase its own output contribution → the deepening loop is broken
  (k*→0)"*. The equation at `:2147` keys off `ln_QN_nm_cyc`, which IS capital-inclusive
  (`dln_y_star_nm` carries `alpha_nm*dln_k_nm`, `:2425`), and the loop closes through
  `dln_k_nm ← dln_k ← dln_ib`. `ib_hat` is the live `pac_ib_nm` target in both regimes
  (`:2224`, `:2226`). The FR-BDF anti-deepening fix was applied to `ih_hat` (`:2192`) and
  `ib_m_hat` (`:2389`) but **not** to `ib_hat`. Consequence, arithmetic: long-run desired
  capital solves `k = leff − sigma_nm·rKB/(1−alpha_nm)`, so the user-cost elasticity is
  **0.8255** rather than `sigma_nm` = 0.5366 — a **53.8 % amplification**; the labour-supply
  elasticity is 1 either way so the BGP is unaffected. **The twin ports the EQUATION**, per the
  repo's own doctrine that the compiled model is authoritative and prose never is.
- **Step 5's mint units are GENERATED, not hand-copied** (`blocks/make_design2.m` +
  `design2_spec.m` + `design2_mint.m`). A hand-copy of a 250-line production companion is a
  snapshot that goes stale silently; the generator reads the companion from `dynare/aux/`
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
- ⚠ **In a dd-form price block, the target must carry TREND unit labour cost, not actual**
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
  to construct the gap is the supply-side work the twin defers. Name the debt instead. Where the
  content actually goes meanwhile: an O-target built on OBSERVED output carries trend *and* cycle,
  so the gap content rides inside the dd component until potential arrives.
- **A declared kind-ll component must arrive in its host with weight** — `gates/pilot_gate.m`
  WALL 6 is the twin-side Check J. It compares CONTRIBUTIONS (|h| × std of the state), never raw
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
  calibrations. Twin estimates are never tuned toward production values; parity is
  adjudicated at the IRF/property level (§6 of the scoping doc).
