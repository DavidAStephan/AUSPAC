# dd_twin/scenario — the dd-form model's scenario tool (rows DH2b, DH6.1, DH6.2)

Written for a forecaster who needs a conditional projection from the model of record without reading the battery machinery.

## Run one

```
zsh dd_twin/scenario/run_scenario.sh dd_twin/scenario/specs/EXAMPLE_policy_rate.json
head -1 dd_twin/scenario/out/EXAMPLE_policy_rate/report.txt      # SCENARIO ...: WALLS PASS is the verdict
```

The shell refuses to run (C-STAMP) if the rebase calibration is stale against the live model (Check RC) or the class table is older
than the compiled model. Judge a run by the first line of its `report.txt`, never by the exit code: MATLAB R2026a can segfault at
teardown after writing everything.

## What it does

1. Builds the unconditional R0 baseline exactly as the forecasting mode does (`dd_twin/parity/twin_baseline.m`, launch = the last
   observed quarter, add-factors per `res_carry`).
2. Imposes each leg's path by inverting that variable's own residual, quarter by quarter, jointly over legs
   (`condition_path.m`, the one copy of the loop; Check SCN S1). Exogenous drivers (e.g. world demand) are set directly.
3. Beliefs: `opts.beliefs` DEFAULT 'partnered' (R132). The policy-rate and exchange-rate paths fire their belief partner, as the published
   IRFs do; `naive` is the sensitivity. Measured difference on a +100 bp path held four quarters: GDP trough −0.62 % partnered, −0.38 %
   naive (register §1.-671).
4. Writes `baseline.csv` and `scenario.csv` (levels), `deviations.csv` (the class-table legs of `dd_twin/parity/shock_legs.m`, the same
   definitions as the published IRF table, plus nominal GDP, NFA/GDP, the government debt gap, the trade balance, hours, participation,
   employment and the output gap), `bands.csv` when asked, and `report.txt`.

## The spec (JSON; every field required)

| field | meaning |
|---|---|
| `name` | output folder name |
| `H` | horizon, quarters |
| `res_carry` | `rebase` (the default convention of the forecasting mode) \| `hosts` \| `none` |
| `trend` | `true` (trend drivers extrapolated at their measured drift) \| `false` |
| `beliefs` | `partnered` \| `naive` |
| `legs` | list of `{var, instrument, mode, path, window}`; `mode` `delta` (on the baseline) or `level`; `window` [first, last] quarter after launch |
| `bands` | `none` \| `residual` \| `parameter` \| `both` (DIAGNOSTIC, never a wall) |
| `draws`, `seed` | band draws and the RNG seed |

Units are the variable's own: the policy-rate gap `AU_I_GAP` is %/q (0.25 = +100 bp annualised); the exchange-rate gap `AU_S_GAP` is
percent, negative = appreciation; commodity prices `AU_PCOM_L` and world demand `AU_WDR_L` are logs (0.10 = +10 %); government
consumption is conditioned through `res_AU_G`.

## Walls (in every report)

- **S2** every leg hits its path to 1e-10; **S3** only the named residuals (and their belief partners) move, only inside the window;
  **S4** finite.
- **C-EQ** a partnered one-quarter +100 bp policy path reproduces the model's published eps_i IRF to 1e-9: every scenario is tied to the
  same model as the IRF table.

## Bands (DIAGNOSTIC — NOT GATE EVIDENCE, R136)

- **residual**: block bootstrap (4-quarter blocks) of the model's own historical residuals, 2020Q1–2021Q4 excluded. Gives the fan
  around the baseline, and the (narrow) fan of the scenario deviation.
- **parameter**: the R89-estimated speeds drawn with their standard errors, the baseline re-inverted per draw; unidentified parameters are
  not drawn, so this fan is a lower bound on transmission uncertainty.

## What the tool will not do

- No forward-looking regime: MCE and HY stay differenced IRF exhibits (R9-P).
- No optimal policy or rule switching.
- Drivers with no belief partner (government spending, commodity prices, world demand) leave the insulated belief VAR alone.
- The standing model properties that every scenario inherits are listed in `DISCLOSURES.txt` and printed at the foot of every report.
