<!-- model-sha1: 5c887c9bd23f6e8e473fde65a781ed9ad2605585 (dd_twin/model/consumption_joint.mod) | written 2026-09-29 -->
# AUSPAC

An Australian semi-structural macro model in the Banque de France FR-BDF / ECB-MC family: polynomial adjustment costs (PAC),
five industries, an expectations layer, and three expectation regimes. MATLAB R2026a and Dynare 7.0.

## One model

**The model is the dd-form model in `dd_twin/`.** It has been the model of record since 2026-09-26 and is declared
production-ready in `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`. The folder name is
historical; it began as a "twin" of an earlier model.

The earlier model is **archived in `archive/`** (it was `dynare/` until 2026-10-01): `archive/au_pac.mod` is kept as a **frozen
feature reference** (`archive/README.md`). It is not developed or run, and production runs no code from it. The dd model reads two
of its record files from frozen copies in `dd_twin/ported/` (ported parameter values and certified comparator IRFs); a guard
(Check FZ) keeps the copies identical to the originals and blocks any change to either.

## Where to start

| you want to | go to |
|---|---|
| run a scenario (R0, MCE or HY) | `dd_twin/scenario/README.md` |
| produce a forecast | `dd_twin/FORECASTING_MODE.md` |
| update the data vintage | `dd_twin/QUARTERLY_UPDATE_PROCEDURE.md` |
| rebuild the model from a clean clone | `dd_twin/BOOTSTRAP.md` |
| understand the model's layout and traps | `dd_twin/README.md` |
| look up a parameter value | `python3 dd_twin/aux/model_facts.py <name>` |
| see the published impulse responses | `dd_twin/probes/class_table_report.txt` |
| know what is open, decided or closed | `research/open project issues.md` (the register) |
| work in the repo as an agent | `CLAUDE.md` |

## Layout

| folder | contents |
|---|---|
| `dd_twin/` | **the model**: `blocks/` (estimated blocks), `model/` (the generated joint model and the forward-regime solvers), `parity/` (the baseline and IRF exhibits), `probes/`, `gates/`, `scenario/`, `aux/` (guards and the model-state tools), `ported/` (frozen copies of the two reference files the model reads), `ledger/` (battery markers `<TAG>.done`) |
| `data/` | data builders; `data/manual_data_quarterly.csv` is the input panel |
| `documentation/rdp/` | the research paper (LaTeX). ⚠ It still describes both models: §1.5 says which sections are the ll reference's |
| `research/` | dated research records, one folder per topic; history, not current state |
| `references/` | the comparator papers (FR-BDF, ECB-BASE, ECB-(RE)BASE, ECB-MC, RBA models) |
| `archive/` | **archived**: the frozen ll feature reference (`au_pac.mod`), its gates, paper generators, diagnostics and forecast tools; `dd_twin_experiments/` (abandoned dd experiments) |
