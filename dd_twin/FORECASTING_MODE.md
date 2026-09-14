<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | written: 2026-09-14 (ledger row 12.2) -->
# The dd-twin's forecasting mode — an add-factored backward projection

**Status:** operational note for ledger row 12.2. Every number quoted by this mode lives in
`dd_twin/probes/forecast_mode_smoke_report.txt`, written by `dd_twin/probes/forecast_mode_smoke.m`; none is typed here.

## What the mode is

ECB-MC's operational mode, reproduced in the backward (R0) twin:

1. **Invert residuals on history.** `parity/twin_baseline.m` calibrates every equation's residual so the twin reproduces the data
   exactly to the last observed quarter.
2. **Carry add-factors forward.** The default `res_carry = 'hosts'` holds the PAC hosts' residuals at their recent average
   (`res_window`, `res_decay`, both READ back from `twin_baseline`'s fifth output `desc`, never typed). `'none'` is the pure-model
   sensitivity. Both conventions are the principal's rulings (R9-P, §1.-118); this note changes neither.
3. **Extrapolate trend drivers.** `opts.trend = true` (default since §1.-87) extends population, labour supply, efficiency and world demand
   at their own measured historical drift. `AU_UBAR` (a rate) and `AU_PCOM_L` (endogenous) are excluded by design.
4. **Simulate backward.** `simul_backward_model(init, H, innov0)` is the unconditional projection.

## Conditional projections

A path imposed on one endogenous variable is achieved by inverting **that variable's own residual** period by period. For a backward
model in which the variable's equation carries its residual additively this is exact, and it moves nothing else. The smoke test does
it for the policy-rate gap (`res_AU_I_GAP`, 100 bp annualised above the unconditional path for four quarters) and asserts:

| wall | meaning |
|---|---|
| S1 | the unconditional projection is finite |
| S2 | the conditioned path is hit to 1e-10 in every conditioned quarter |
| S3 | only the named residual moved, and only inside the window |
| S4 | the conditioned run's GDP and CPI differ from the unconditional run and are finite |

Run from the repo root: `matlab -batch "run('dd_twin/probes/forecast_mode_smoke.m')"`.

## What the mode does NOT claim

- **It is a backward mode.** The forward regimes (PF/MCE, HY) are exhibits of *differenced* impulse responses (R9-P): their no-shock
  baselines carry the same add-factors but are never published as forecasts.
- **Known baseline property (register §1.-428, row 11.18):** under `res_carry = 'hosts'` the demand-side output gap `AU_YHAT_NM_DEM`
  (a pure integrator, `theta_dem = 0`, locked) parks at a large non-zero level and the unemployment gap parks below NAIRU in the
  projection. A forecast user should read the projection's *level* of those two gaps as an artefact of the carried add-factors, not as
  a forecast of slack; the principal question in §1.-428 is what would change it.
- **No optimal-control or policy-rule-switching mode** is provided (RDP S11 says so for the twin).
