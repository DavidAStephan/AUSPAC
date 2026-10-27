# auspac — the AUSPAC model (manual)

AUSPAC is a quarterly semi-structural macroeconometric model of Australia in the Banque de France FR-BDF / ECB-MC family of
polynomial-adjustment-cost (PAC) models, written in MATLAB R2026a and Dynare 7.0. This folder holds the model of record (register
§1.-614/-615; `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`). The archived
feature reference it was ported from is `archive/au_pac.mod` (frozen, Check FZ). This file is the manual; the build diary that used to
be this README is `README_BUILD_HISTORY.md`, kept verbatim. What the model is NOT fit for: `KNOWN_LIMITATIONS.md`.

## 1. Do one thing

| you want to | run (from the repository root unless the row says otherwise) | judge by |
|---|---|---|
| look up a parameter, variable or dimension | `python3 aux/model_facts.py <name>` (from `auspac/`), `--like`, `--check`, `--stamp` | prints FRESH / STALE against `model/consumption_joint.mod` |
| run a scenario in R0, MCE or HY | `zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/EXAMPLE_policy_rate.json` | first line of `scenario/out/<name>/report.txt`: `SCENARIO <name>: WALLS PASS` |
| optimal control | the same runner with a spec carrying `"tool": "optcontrol"` (`scenario/specs/PHASE_OC_EXAMPLE_R0.json`) | `OPTIMAL CONTROL <name>: WALLS PASS` |
| a forecast | `FORECASTING_MODE.md` | its walls |
| a new data vintage | `QUARTERLY_UPDATE_PROCEDURE.md` | the battery below |
| rebuild everything from a clean clone | `BOOTSTRAP.md` | the pilot gate and the battery |
| re-estimate the blocks and rebuild the joint model | `$AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')"` | `gates/pilot_gate_report.txt`: `PILOT GATE: ALL PASS` |
| the landing battery (once per phase) | `zsh auspac/run_step_fast.sh <TAG>` | `ledger/<TAG>.done`: the scoreboard's `NO KILL`, every wall token |
| the mini (before any claim) | `zsh auspac/run_mini.sh <label>` | its LR rows; it writes no `.done` by design |
| a Tier-0 R0 diagnosis | `zsh auspac/run_r0_diag.sh` (env `R0D_*`) | its own print |
| the guard sweep | `zsh auspac/aux/run_guard_sweep.sh` | every `CHECK …: PASS` (Check A prints GREEN) |
| is a battery owed at all? | `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh X` | `battery OWED` or `NO BATTERY OWED` |

Paths and machines: every runner sources `aux/auspac_env.sh`, which exports `AUSPAC_ROOT`, `AUSPAC_MATLAB` and `AUSPAC_DYNARE` with
the author's machine as the defaults; set them in your shell to run elsewhere. MATLAB code reads the same values through
`auspac_paths.m`. No other file carries a machine path (Check PATHS-LIVE).

## 2. Layout

- `data/build_dbase.m` — the dseries bridge over `data/manual_data_quarterly.csv` (ABS for Australia, FRED/OECD for foreign).
- `blocks/<block>.mod` + `<block>.m` — one estimation unit per behavioural block (dyn_ols targets → SUR companions → `pac.estimate.nls`
  hosts, RNG seeded); `blocks/<block>_design2.mod` + `.m` mint each composite target's belief loadings against the frozen reference's
  literals (mint units, never cherrypicked). Every block writes `blocks/<block>_block_report.txt`.
- `simulation/estimation/<block>/*.inc` — the cherrypicked estimated equations the joint model aggregates; `simulation/identities/*.inc`
  — the hand-written identities.
- `model/build_joint.m` → `model/consumption_joint.mod` (generated, tracked: the simulation model); `model/build_joint_mce.m` → the
  `_mce` and `_hyb` variants; `model/pf_solve_auspac.m`, `pf_solve_ramp.m`, `pf_solve_pereq.m`, `pf_solve_fp.m` — the forward solvers;
  `parity/auspac_baseline.m` — the data-launched baseline every regime starts from.
- `gates/pilot_gate.m` — the six walls of a build (history replication, identity residuals, the zero-residual counterfactual, the
  Design II mint, the frozen-literal bijection, the zero-loaded-channel guard).
- `probes/` — the battery's instruments: `class_table_probe.m` (the published IRFs, `probes/class_table_report.txt`, scored against
  `parity/class_bands.txt`), `lr_probe.m` (long-run neutrality, `probes/lr_neutrality_report.txt`), `pf_phase2_probe.m` and
  `parity/pf_monetary_irf.m` (the MCE walls), `parity/hyb_monetary_irf.m` (HY), `calibrated_leg_sensitivity.m`, `scale_ladder_r0.m`.
- `scenario/` — the scenario and optimal-control tool (`scenario/README.md`); `scenario/DISCLOSURES.txt` is printed at the foot of
  every report.
- `aux/` — the guards (`check_*.py`), `model_facts.py`, `battery_key.py`, `run_guard_sweep.sh`, the pins and ratchets (`*_pin.txt`),
  `STANDING_CLAUSES.md` (the kill clauses).
- `ported/` — frozen copies of the reference's `model_object.json` and `CURRENT_IRF_PINS.txt` (Check FZ holds them byte-identical).
- `ledger/` — the battery tokens `<TAG>.done`, their key manifests `<TAG>.keyfiles`, and the runners' logs under `ledger/logs/` (DB7.6; gitignored).
- Helpers at the top level: `pval.m` (a compiled parameter from the live `M_`), `pval_block.m` (an estimate from a block report),
  `belief_partner.m`, `auspac_paths.m`; the runners `run_*.sh` and `run_pilot.m`.

## 3. Conventions that bind

- **CWD contract.** The joint model, every gate, probe and scenario run with the working directory `auspac/model/`; block estimation
  with `auspac/blocks/`. Call scripts by name with their folder on the path; `run()` changes the working directory.
- **Judge by the report token and its time stamp, never the exit code.** MATLAB segfaults at teardown after a `-batch` run, success or
  failure; a crashed run leaves the previous report on disk (`run_scenario.sh` proves freshness by mtime, C-FRESH).
- **Two unit classes.** Percent (`AU_I_GAP`, `AU_PI_*` in %/q; `AU_PQ_NM_CYC`; `AU_U_GAP` in pp, `consumption_joint.mod` `AU_U_GAP = 100*(…)`;
  `AU_S_GAP` in %, its law bridges `100*AU_PV_I_UIP` and `100*AU_NFA_GDP`) and fraction (log-deviation, 0.01 = 1 %: `AU_Y_GAP`, `AU_YHAT_*`,
  `AU_DPCOM`, most log levels -- the _L suffix is not a class marker: `AU_E_L`, `AU_PCM_F_L`, `AU_PCM_AUD_L` are percent); every cross-class coupling carries a visible `/100` or `*100` (Check BR). ⚠ Corrected 2026-10-27 (row RV0.1):
  this line used to put `AU_U_GAP` and `AU_S_GAP` in the fraction class, which is the archived reference's convention for its own u_gap and s_gap.
- **Batteries by tier** (`BATTERY_TIERS.md`): key first (`aux/battery_key.py`; an identical key owes nothing, R97), Tier 0 and the mini
  while building, the landing battery once per phase, the phase close with the full exhibit sets. No tier removes a wall.
- **Pins and ratchets** (`aux/*_pin.txt`) are MEASURED or ADJUDICATED (Check PP): a measured pin changes only in a commit that carries
  the battery token that produced it. Comparator bands are warnings; the gate walls (`SANE`, reversion, `fx_ok`, identity residuals,
  the ratchet pins) block.
- **Three regimes, one tie.** R0 is the forecasting and scenario mode; MCE and HY publish deviations from their own no-shock path only
  (R9-P). The scenario tool is tied to the published IRFs (C-EQ to 1e-9, C-CT) and refuses a spec that changes the policy rule
  (C-RULE, Check SCN S7).
- **Where truth lives.** Model state from the compiled model (`aux/model_facts.py`), measurements from the artefact a claim cites,
  rulings from the register (`research/open project issues.md`, `research/RULINGS_INDEX.tsv`). Prose is never authoritative for a value
  (Check G on commit).

## 4. Traps that still bite

- `blocks/consumption.m` is head of chain: it writes `data/dbase_updated.mat` and every later block re-reads it, so a single block
  driver is not a unit of re-run — re-run `run_pilot.m` (P49, §1.-137).
- A `kind dl` component must be a level member of its block's `var_model`; `kind` is never inferred for `dl` (§1.-46). Editing the
  generated joint `.mod` keeps a block's estimated constants stale: form changes go through the block and the pilot.
- In zsh a word beginning with `=` is a command lookup; write `echo '----'`, never `echo ====`.
- The landing battery's `.done` says `BATTERY TIER landing`; the `PHASE_*` scenario examples are held to the newest close/record token
  (Check SCN S3), so a phase close runs `BATTERY_TIER=close zsh auspac/run_step_fast.sh <TAG>`.
- The Mac sleeps after a minute idle: every runner calls `auspac_keepawake` (caffeinate where it exists).

## 5. Where the numbers are

Published IRFs: `probes/class_table_report.txt` (three regimes, D-style table) and the paper's regime table (Check TT regenerates it).
Long-run arms: `probes/lr_neutrality_report.txt`. The MCE monetary exhibit with its pinned peaks: the `LIVE §6.2 PIN` sentence in
`README_BUILD_HISTORY.md` (Check U reads it). Sensitivity to the calibrated legs: `probes/calibrated_leg_sensitivity_report.txt`.
Shock-scale validity ranges: the report `scale_ladder_r0.m` writes beside it. Every scenario report: `scenario/out/<name>/report.txt`.
