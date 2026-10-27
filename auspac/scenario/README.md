# auspac/scenario — the dd-form model's scenario tool (rows DH2b, DH6.1, DH6.2; forward regimes §1.-697)

Written for a forecaster who needs a conditional projection from the model of record without reading the battery machinery.

## Run one

```
zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/EXAMPLE_policy_rate.json
head -1 auspac/scenario/out/EXAMPLE_policy_rate/report.txt      # SCENARIO ...: WALLS PASS is the verdict
```

The shell refuses to run (C-STAMP) if the rebase calibration is stale against the live model (Check RC) or the class table scored a
different model than the live `consumption_joint.mod` (its recorded mod_sha1; a content test since 2026-09-29, §1.-697). Judge a run by the first line of its `report.txt`, never by the exit code: MATLAB R2026a can segfault at
teardown after writing everything.

## What it does

1. Builds the unconditional R0 baseline exactly as the forecasting mode does (`auspac/parity/auspac_baseline.m`, launch = the last
   observed quarter, add-factors per `res_carry`).
2. Imposes each leg's path by inverting that variable's own residual, quarter by quarter, jointly over legs
   (`condition_path.m`, the one copy of the loop; Check SCN S1). Exogenous drivers (e.g. world demand) are set directly.
3. Beliefs: `opts.beliefs` DEFAULT 'partnered' (R132). The policy-rate and exchange-rate paths fire their belief partner, as the published
   IRFs do; `naive` is the sensitivity. Measured difference on a +100 bp path held four quarters: GDP trough −0.62 % partnered, −0.38 %
   naive (register §1.-671).
4. Writes `baseline.csv` and `scenario.csv` (levels), `deviations.csv` (the class-table legs of `auspac/parity/shock_legs.m`, the same
   definitions as the published IRF table, plus nominal GDP, NFA/GDP, the government debt gap, the trade balance, hours, participation,
   employment and the output gap), `bands.csv` when asked, and `report.txt`.

## The spec (JSON; every field in the table is required unless marked optional)

| field | meaning |
|---|---|
| `name` | output folder name |
| `regime` | `R0` (backward; levels, deviations, bands) \| `MCE` (full model-consistent) \| `HY` (hybrid) — the forward two publish deviations only, see below |
| `H` | horizon, quarters |
| `res_carry` | `rebase` (the default convention of the forecasting mode) \| `hosts` \| `none` |
| `trend` | `true` (trend drivers extrapolated at their measured drift) \| `false` |
| `beliefs` | `partnered` \| `naive` |
| `legs` | list of `{var, instrument, mode, path, window}`; `mode` `delta` (on the baseline) or `level`; `window` [first, last] quarter after launch |
| `bands` | `none` \| `residual` \| `parameter` \| `both` (DIAGNOSTIC, never a wall) |
| `draws`, `seed` | band draws and the RNG seed |
| `credibility` | optional, forward regimes only: `announced` (default) \| `surprise` \| a number c in (0,1); see below |
| `tool` | optional: `optcontrol` routes the spec to `optcontrol_run.m` (its own required fields are listed under optimal control) |
| `description` | optional free text, printed in the report header, never parsed |

Units are the variable's own: the policy-rate gap `AU_I_GAP` is %/q (0.25 = +100 bp annualised); the exchange-rate gap `AU_S_GAP` is
percent, negative = appreciation; commodity prices `AU_PCOM_L` and world demand `AU_WDR_L` are logs (0.10 = +10 %); government
consumption is conditioned through `res_AU_G`. A host written in `diff(log(X))` (consumption, imports, government consumption, the
CPI level, investment, exports, wages, employment) is conditioned in its own LEVEL units like any other leg; the R0 loop measures each
leg's impact derivative and steps by it (R181, register §1.-726), so `res_AU_G` and the other log-form residuals hit their paths.

## Walls (in every report)

- **S2** every leg hits its path to 1e-10; **S3** only the named residuals (and their belief partners) move, only inside the window;
  **S4** finite.
- **C-EQ** a partnered one-quarter +100 bp policy path reproduces the model's published eps_i IRF to 1e-9: every scenario is tied to the
  same model as the IRF table.

## The two example tiers (row DB0.5, 2026-10-07; `auspac/BATTERY_TIERS.md` §4)

- **Landing set** `specs/EXAMPLE_*.json` (R0, MCE and HY; list the folder for the current set -- three R0, four MCE, one HY on 2026-10-27), all `bands: none`, about 15 min in all. Check SCN S3
  requires their reports on the LIVE model, so every landing re-runs them (`for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh
  auspac/scenario/run_scenario.sh $s; done`).
- **Phase set** `specs/PHASE_EXAMPLE_*_bands.json` (the three R0 examples with their 60-draw residual and parameter bands, about
  30 min each) and `specs/PHASE_OC_EXAMPLE_*.json` (the seven optimal-control examples; the HY one about 45 min). Check SCN S3/S6
  require their reports on the RECORD model: the `mod_sha1` of the newest `auspac/ledger/*.done` whose `BATTERY TIER` line is
  `close` or `record` (an older token with no TIER line counts). A landing-tier battery never moves that anchor; the phase close
  (`BATTERY_TIER=close zsh auspac/run_step_fast.sh <TAG>`, or `run_step.sh`) does, and regenerates the phase set.
- The split changes no number: the deviation tables are band-independent (DB0.5 equality test, `research/model_build/programmes/
  deployment_blockers_workflow_2026-10-07/tools/db05_equality.py`), and the band fan and the optimal-control walls are unchanged.

## Bands (DIAGNOSTIC — NOT GATE EVIDENCE, R136)

- **residual**: block bootstrap (4-quarter blocks) of the model's own historical residuals, 2020Q1–2021Q4 excluded. Gives the fan
  around the baseline, and the (narrow) fan of the scenario deviation.
- **parameter**: the R89-estimated speeds drawn with their standard errors, the baseline re-inverted per draw; unidentified parameters are
  not drawn, so this fan is a lower bound on transmission uncertainty.

## Forward regimes: `"regime": "MCE"` or `"HY"` (register §1.-697)

```
zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/EXAMPLE_policy_rate_MCE.json
```

- **What a path means.** By default (`"credibility": "announced"`, or the field absent) agents see the whole conditioned path at the
  launch quarter and believe it: an announced, fully credible path (perfect foresight), the forward-guidance reading. With
  `"credibility": "surprise"` (row DB8, register §1.-766) the same path is imposed as a **sequence of unannounced surprises**: for a
  window of K quarters, K perfect-foresight problems, the k-th launched at quarter k from the realised state of the (k−1)-th with only
  quarter k's value known and the rest of the path at its no-shock value (`condition_path_surprise.m`); the conditioned LEVELS are the
  same in both conventions, only what agents knew when differs, and the announced twin is published beside the surprise path as
  `deviations_announced.csv` with their difference (the forward-guidance effect) printed in the report's C-SEQ block. These are the two
  conventions the class papers draw side by side. K ≤ 16; the field is refused for R0, which has no announcement to make.
  **Partial credibility** (row PC1, register §1.-783): `"credibility": c` with c a number strictly between 0 and 1. Each quarter's value
  is still delivered, as in the surprise sequence, but in each one-quarter problem agents expect c times the ANNOUNCED run's instrument
  path for the window quarters still to come (a certainty-equivalent reading of an announcement believed with weight c). c = 0 is the
  surprise sequence and c = 1 the announced run, both exactly: `probes/surprise_probe.m` walls the two identities (C-CRED0 to 1e-8;
  C-CRED1 to 1e-6 over Q1–40, its bar calibrated on a horizon-shift control, because each later problem's terminal date sits k−1
  quarters further out). The announced twin is published beside the partial path and the C-SEQ block prints their difference.
- **How it is imposed.** `condition_path_fwd.m` solves the whole residual path at once: exogenous drivers are set directly, the Jacobian
  of the conditioned deviations with respect to each (leg, quarter) residual is measured by one dated-impulse solve per column, and a
  chord Newton iterates to a 1e-10 hit. The leg convention (instrument, driver, belief partner, window) is the R0 loop's, stated once in
  `condition_legs.m` (Check SCN S5).
- **What it publishes (R9-P, §1.-314).** `deviations.csv` and `report.txt` only: the conditioned solve minus the regime's own no-shock
  solve. No `baseline.csv` / `scenario.csv` (the forward no-shock level is not a forecast) and no bands. Only `mode` `delta` is accepted.
- **Baselines.** The class table's: MCE on `pf_exhibit_setup` (the `ref` calibration pair), HY on its own `auspac_baseline` at 2T (the
  default pair). The spec must say `res_carry` `rebase`, `trend` `true`, `bands` `none`, and `H` ≤ 160.
- **Walls.** S2 (hit < 1e-9), S3, S4, every solve inside the 1e-10 correctness wall, **C-EQ** (a conditioned one-quarter +100 bp path
  equals the directly fired eps_i arm to 1e-9) and **C-CT** (that arm's GDP peak equals the published class table's cell for the
  regime, to its printed precision). A surprise run adds **C-EQ-S** (a one-quarter surprise equals the announced one-quarter path to
  1e-9: the same problem by construction, so a miss is a construction error in the state hand-over) and prints **C-SEQ** (no bar).
- **Cost.** One forward solve per conditioned (leg, quarter), plus the base, the Newton passes and the two tie-backs; see the example
  reports for the measured solve counts. A surprise sequence costs about K times an announced run of one quarter (per quarter: one
  no-shock-from-state solve, one Jacobian column per leg and the Newton passes) plus the announced twin and the C-EQ-S control; the
  MCE example (K = 4) runs in about 5 minutes against 3 for its announced twin.

## Optimal control: `"tool": "optcontrol"` (register §1.-712)

```
zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/PHASE_OC_EXAMPLE_R0.json
```

`optcontrol_run.m` is the port of the frozen reference's `archive/forecast/forecast_optcontrol.m` to the dd model: the same loss, ELB and
unemployment-floor constraints, QP (quadprog, cross-checked against the ported active-set solver), mandate panel and audit.

- **The problem.** Choose deviations of the policy rate from its estimated rule in quarters 1..`Hc` (added to `res_AU_I_GAP` and its
  belief partner, the leg convention of `condition_legs.m`) to minimise
  `sum beta^(t-1) [w_pi*pigap^2 + w_y*act^2 + w_di*dcash^2 + w_i*igap^2]` over `Hl` quarters, annualised pp. `pigap` is headline CPI
  inflation (`AU_PQ`) against the official target (`4*au_pi_ss + AU_PITAR_DEV`); `act` is `AU_U_GAP` or `100*AU_Y_GAP`; `dcash` is the
  change in `4*AU_I_AU`; `igap` is `4*AU_I_GAP`. After `Hc` the estimated rule runs again.
- **The method.** The dd model is nonlinear in levels, so the old tool's steady-state linearisation is replaced by measured multipliers:
  one +100 bp impulse per control quarter through the regime's own simulator. The QP is solved on them, the full nonlinear model is
  re-run at the optimum, and the linear prediction error is fed back as an offset until the plan stops moving (typically 4–5 passes).
  The loss the report quotes is the nonlinear path's.
- **Regimes.** R0: the plan is a sequence of policy surprises on the forecast of record; levels and deviations are published
  (`baseline.csv`, `optimal.csv`, `deviations.csv`). MCE / HY: the plan is announced at launch and fully credible (optimal policy under
  commitment), on the class table's baselines (`fwd_setup.m`, the one forward setup, shared with `scenario_run_fwd.m`). Under R9-P the
  loss is taken on the R0 forecast plus the regime's policy deviations, and only `deviations.csv` is written.
- **Around a scenario** (`"scenario"`: legs in this tool's format, §1.-713). The scenario is first imposed under the estimated rule by
  this tool's own loop for the regime (`condition_path.m`, or `condition_path_fwd.m` announced at launch). The residual and driver
  paths it finds are then held while policy deviates, so the scenario enters as shocks: a conditioned endogenous variable may respond
  to policy, and the report prints how far. The rule path then includes the scenario; section (0) compares the rule and optimal
  paths with the forecast of record, and R0 also writes `forecast.csv`. A leg may not use the control (`res_AU_I_GAP`,
  `res_bs_i_gap`) or the inflation target (`AU_PITAR_DEV`). `"scenario": []` optimises around the forecast of record.
- **Mandate panel.** Each of the four rows is re-simulated to its own fixed point (§1.-713); `lin err` is how far the one-shot
  linear read the panel used before would have missed its cash path.
- **Walls.** BASE, RELRES, SCN (the scenario legs hit under the rule), MANDATES (every row converged and feasible), FIXPOINT, FEASIBLE (constraints hold on the nonlinear path), QP, GAIN (the optimum beats the rule, or the
  min-norm feasible plan when the rule breaks a constraint), FINITE, C-EQ (R0: the first multiplier column is the scenario tool's
  conditioned +100 bp path) and C-CT (its GDP peak is the class table's eps_i cell). The header of `optcontrol_run.m` states each one.
- **Spec.** `name`, `tool`, `regime`, `H` (quarters reported), `Hc`, `Hl`, `beta`, `activity`, `weights`, `elb` {`level_ann` or null,
  `window`}, `u_floor` {`level` or null, `start`, `window`}, `res_carry`, `trend`, `beliefs`, `sensitivity`, `scenario`. Every field
  is required.
  Check SCN S6 keeps the `PHASE_OC_*` examples fresh and walled on the record model (DB0.5).
- **Cost.** One run per control quarter, plus 4–7 fixed-point passes for the plan and for each mandate row: R0 about 3–4 min, MCE
  about 7–9 min (3 s per solve plus a 3-minute setup), HY about 40 min (12–50 s per solve).

## What the tool will not do

- No forward-regime levels and no forward-regime bands. Partial credibility is a single weight on the announced instrument path
  (certainty-equivalent), not a probabilistic regime-switching model, and it does not learn: c is fixed over the window.
- No rule switching: the optimal-control runner deviates from the estimated rule for `Hc` quarters; it does not replace the rule.
- No optimal policy under discretion. The forward regimes solve under commitment; R0 has no expectations channel beyond the belief partner.
- Drivers with no belief partner (government spending, commodity prices, world demand) leave the insulated belief VAR alone.
- The standing model properties that every scenario inherits are listed in `DISCLOSURES.txt` and printed at the foot of every report.
