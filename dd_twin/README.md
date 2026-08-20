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
- `gates/` — twin walls. `pilot_gate.m` carries five: baseline replication (invert residuals on
  history → re-simulate → reproduce observations), the identity residual, the zero-residual
  counterfactual, the Design II per-component mint, and the frozen-literal bijection. Report
  token is the verdict; reports (`*_report.txt`) are tracked and self-dated.
- `probes/` — design feasibility probes: `target_info_probe.mod` (the `pac_target_info`
  composite-target shape, register §1.-69 §5 Design II) and `trend_entry_{coint,level,dl}.mod`
  + `run_trend_entry_probe.m` (how an I(1) trend enters a `var_model` companion — §5(iii),
  resolved at §1.-71).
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
  - `growth` is forbidden on a `kind ll` component; ≥1 component must be nonstationary; the host
    EC term must be `pac_target_nonstationary(...)`; `pac_model` takes no `auxname` and no
    `growth` once components are declared; composite targets need a `var_model` auxiliary
    (`+pac/+update/parameters.m:82` errors on `trend_component_model`);
  - the growth-neutrality scalar is a function of `{ec speed, ar lag, discount}` **alone** — not
    of the companion;
  - **wrap `pac.print`**: it crashes on a composite target (`print_expectations.m:442`). Its
    `.inc` artefacts are written before the crash — read those instead.
- **Not every block wants a composite target.** Declare one only where the production target
  genuinely carries gap content. Consumption's does (`a_c_i`, `a_c_pi`, `a_c_yh`, `a_c_PAYG`
  all nonzero); mining's does not (`sigma_ibm = 0`), so `blocks/mining.mod` ships a SIMPLE
  `kind = dl` target — a kind-ll component there would be a zero-loaded channel, the Check J
  failure mode. **`kind` must be declared for `dl`**: Dynare infers `dd` for any nonstationary
  target over a `var_model` (register §1.-46 — 'dl' can NEVER be inferred).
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
  are solver-tolerance-sized must pin these first.
- Coefficient policy unchanged from production: impose targets, estimate speeds, disclose
  calibrations. Twin estimates are never tuned toward production values; parity is
  adjudicated at the IRF/property level (§6 of the scoping doc).
