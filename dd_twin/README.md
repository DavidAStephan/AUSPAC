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
- `simulation/estimation/<block>/` — cherrypicked estimated equations (.inc, tracked:
  they carry the estimates the joint model and the parity record cite).
- `simulation/identities/` — hand-written identities (.inc).
- `model/build_joint.m` → `model/consumption_joint.mod` — the aggregate()d simulation model.
- `gates/` — twin walls. `pilot_gate.m` = the baseline-replication keystone
  (invert residuals on history → re-simulate → reproduce observations; report token is the
  verdict). Reports (`*_report.txt`) are tracked.
- `probes/` — design feasibility probes (`target_info_probe.mod`: the pac_target_info
  composite-target shape for the belief layer, register §1.-69 §5 Design II).
- `run_pilot.m` — orchestrator: bridge → estimate → aggregate → gate.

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
  `pac_expectation_pac_<model_name>` (5.5 materials say `<HOST>_PE` — stale).
- The backward simulator's Newton reads `options_.dynatol.{f,x}` (defaults 1e-5); walls that
  are solver-tolerance-sized must pin these first.
- Coefficient policy unchanged from production: impose targets, estimate speeds, disclose
  calibrations. Twin estimates are never tuned toward production values; parity is
  adjudicated at the IRF/property level (§6 of the scoping doc).
