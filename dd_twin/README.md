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
