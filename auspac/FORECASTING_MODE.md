<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | written: 2026-09-14 (ledger row 12.2) -->
# AUSPAC's forecasting mode — an add-factored backward projection

**Status:** operational note for ledger row 12.2. Every number quoted by this mode lives in
`auspac/probes/forecast_mode_smoke_report.txt`, written by `auspac/probes/forecast_mode_smoke.m`; none is typed here.

## What the mode is

ECB-MC's operational mode, reproduced in the backward (R0) AUSPAC:

1. **Invert residuals on history.** `parity/auspac_baseline.m` calibrates every equation's residual so AUSPAC reproduces the data
   exactly to the last observed quarter.
2. **Carry add-factors forward.** ⚠ CORRECTED 2026-09-25 (register §1.-598): the live default is `res_carry = 'rebase'`
   (`parity/auspac_baseline.m:280`, since ROW N1.6d / R74(a), 2026-09-21) — the CLOSED baseline, add-factors rebased at the launch
   distance and the steady-state scalars (YUP, NADD, MUP) READ from `parity/rebase_calibration.txt` (Check RC). [superseded] "The default
   `res_carry = 'hosts'` holds the PAC hosts' residuals at their recent average"
   (`res_window`, `res_decay`, both READ back from `auspac_baseline`'s fifth output `desc`, never typed). `'none'` is the pure-model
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

Run from the repo root: `$AUSPAC_MATLAB -batch "run('auspac/probes/forecast_mode_smoke.m')"`.

### Scenarios (row DH6, register §1.-675)

A conditional projection for a user is run with the scenario tool, not with the probes: `zsh auspac/scenario/run_scenario.sh <spec.json>`
(`auspac/scenario/README.md`). It uses the same baseline and the same conditioning loop as this note, adds the C-EQ wall (a partnered
+100 bp path equals the published eps_i IRF), writes CSVs and a report with the standing disclosures, and can add DIAGNOSTIC fans.
Check SCN keeps it to one conditioning loop and keeps its example reports fresh on the live model.

### Beliefs in a conditional projection (row DH2, register §1.-671, ruling R132)

The conditioning loop is `auspac/scenario/condition_path.m`, the one copy. Its belief convention is `opts.beliefs`, DEFAULT
'partnered' (guarded by Check U section 2):

- **partnered**: when the conditioned residual has a belief partner (`auspac/belief_partner.m`: the policy-rate gap and the
  exchange-rate gap), the partner receives the same innovation inside the loop. This is how the certified IRF arms fire, and a
  partnered one-quarter +100 bp path reproduces the eps_i arm exactly (DH2a control C-EQ).
- **naive**: the live residual only; the sensitivity. Measured on the record (`research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh2/belief_conventions.txt`):
  a +100 bp policy path held four quarters gives a GDP trough of −0.62 % partnered against −0.38 % naive, and naive leaves the
  exchange rate almost unmoved because the UIP leg reads the belief state. On the exchange-rate path the two differ by < 0.01.
- Drivers without a partner (government spending, commodity prices, world demand, …) leave the insulated belief VAR to its own laws
  under either convention. That is a disclosed limit: the government belief state is frozen (`frozen_states_pin.txt`).

### Known baseline property: the launch u-gap hump (row DH1b, register §1.-670, ruling R137)

On the 2026Q1 launch the no-shock projection's unemployment gap rises from −0.20 to about +0.66 pp at Q6 and is back near +0.10 pp by
Q40, while the output gap stays within ±0.25 %. The market employment host starts 1.15 log points above its target and closes that
distance in about six quarters; the rebase carries nothing on the cyclical hosts (R74), so this is the pure model's launch correction,
not a demand forecast. Read it as a property of the baseline in every projection chart.

### The employment target's launch add-factor (row IR6.2, register §1.-729, rulings R184/R186; default since 2026-10-06)

The rebase now also starts the market employment host AT its target: D_n = `AU_N_TARGET` − log `AU_N_MKT` at the launch quarter is
closed by a launch add-factor on `res_AU_N_O`, which decays at ρ = 0.9/q, with the launch state shifted (`parity/auspac_baseline.m`,
BL1b's pattern). So the first quarters no longer carry the host's 0.5/q correction of the launch distance.

- **Switch:** `AUSPAC_REBASE_NTGT_DECAY` — unset = ρ 0.9 (the default); `0` = off (the pre-IR6.2 behaviour, a sensitivity); any value in
  (0, 1] = that ρ. `0.0` is NOT a switch: it reaches the (0, 1] assert and errors.
- **Measured** (`research/model_build/programmes/irf_issues_workflow_2026-10-01/evidence/ir6`, `ir62`):
  - on the evaluation's T0 history, unemployment RMSE at h1–h4 roughly halves (reporting only, never a landing criterion);
  - IRFs move by ≤ 1.4 % of a cell;
  - at the 2026Q2 launch the u-gap path is +0.13 / +0.55 / +1.27 pp at Q1 / Q4 / Q8, against +0.26 / +0.86 / +1.19 with the add-factor off.
- **What it does not remove:**
  - The host's momentum term (0.80 × the launch quarter's own employment growth) still moves the first quarter.
  - The hump below is re-timed, not removed (the pattern R145 found, §1.-690). It stays a disclosed property (DISCLOSURES line 6).

### Known baseline property: the launch dive on the import-price data history (row SP.H2aR5, register §1.-998, ruling R331)

Since the import deflators' histories are ABS data (row SP.H2aR5, record dd9b5b935bc1), the no-shock projection launched at 2026Q2 DIVES in its
first year: imports fall about 20 % over five quarters (2026Q3 −3.1 %, 2026Q4 −5.5 %, then −4 to −5 % a quarter), consumption about 4 % over two
(−1.0 %, −2.9 %), non-mining business investment −2.7 %, −3.9 %, and GDP −1.2 % in 2026Q4; the previous record (SPH2AR4, efa3266c) launched mildly
(consumption +0.0 %, −0.7 %; imports −0.2 %, −0.8 %). Cause (row SP.LD2, §1.-1020): the NON-FUEL import-price history. On the data the non-fuel import price sits ≈ 56 % below its ported star
(the relative price trends down; the star carries no trend); at the launch the price law error-corrected (+5.6 % a quarter) and imports and consumption
followed. (First put on the import target's constant, SP.YUP1 §1.-995 [superseded 2026-10-25, rows SP.IMPC/SP.LD2: a parameter-only artefact].)
**Remedied by row SP.LD2a (R343, §1.-1021..-1022):** the baseline re-bases that star at the launch (an add-factor on the non-fuel import-price law, the
RW1b/RW1c pattern); YUP −0.060; the launch path is mild (imports −1.2 / −2.2 %, consumption +0.0 / −0.7 %, GDP +0.3 / +0.1 % in 2026Q3–Q4), with imports
still easing about 1.5 % a quarter for a year. Since rows SP.LD3a and SP.LD5a (R344/R345, R346/R347, §1.-1024..-1034) the business-investment, dwelling, export and CPI-food price laws are re-based at the launch the same way (fuel is not: its launch quarter carries a real spike the law should revert), and the REAL EXCHANGE RATE is held near its launch value: on the real-TWI history the A$ sits about 22 % above the model's equilibrium, and left alone the gap closed at 0.775 a quarter — an A$ fall of about 17 % in six quarters that lifted export and import price inflation about 4 % a quarter. The baseline now carries add-factors that hold the gap and decay at 0.92 a quarter (half-life about 8 quarters, the RBA's convention of an unchanged exchange rate over its forecast horizon; the long run is the model's own): the A$ eases about 4.5 % over six quarters, export and non-fuel import price inflation is about 1 % a quarter at the launch, and exports dip about 1 % in the second quarter. A permanent hold was measured and rejected (it re-opened the external slow mode, §1.-1032). The paragraph above describes the record BEFORE that row [superseded 2026-10-25]. The baseline's demand scalar YUP is −0.149 (−0.059 before). The principal kept the
row and ordered disclosure (R331): **read the first year of a forecast of record with this in mind, and condition or add-factor imports and
consumption in it when the launch path matters**; scenario deviations are unaffected (they difference out the baseline). The forecast evaluation's
fixed-parameter tier shows the same signature at every origin (GDP year-ended h = 2 mean error +3.0, RMSE 3.2 against 1.0 at 10-01).

## What the mode does NOT claim

- **It is a backward mode.** The forward regimes (PF/MCE, HY) publish only *differences* from their own no-shock paths (R9-P): those
  baselines carry the same add-factors but are never published as forecasts. Since 2026-09-29 (register §1.-697) the scenario tool
  conditions announced, fully credible paths in MCE and HY too (`"regime": "MCE"` / `"HY"`), and reports them the same way: deviations
  from the regime's own no-shock path, no levels, no bands (`auspac/scenario/README.md`).
- **Measured 2026-09-25 (register §1.-598, row TD1), on model 5c9fa636ec65:** under the live default `'rebase'` the no-shock market
  demand gap is +0.06 % at Q8 and 0.00 at Q200, the u-gap +0.55 pp at Q8 and 0.00 at Q200 — the slack reading closes without touching
  `theta_dem`. Under the non-default `'hosts'` the demand gap parks at −2.6 % (market own) and the u-gap at +2.05 pp.
- [superseded 2026-09-25, applies to the non-default 'hosts' carry only] **Known baseline property (register §1.-428, row 11.18):** under `res_carry = 'hosts'` the demand-side output gap `AU_YHAT_NM_DEM`
  (a pure integrator, `theta_dem = 0`, locked) parks at a large non-zero level and the unemployment gap parks below NAIRU in the
  projection. A forecast user should read the projection's *level* of those two gaps as an artefact of the carried add-factors, not as
  a forecast of slack; the principal question in §1.-428 is what would change it.
- **No policy-rule-switching mode** is provided (Check SCN S7 refuses a rule change). Optimal control IS provided since 2026-09-30 (§1.-712): a scenario spec with `"tool": "optcontrol"` (`auspac/scenario/optcontrol_run.m`).
