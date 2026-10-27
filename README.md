<!-- model-sha1: 5c887c9bd23f6e8e473fde65a781ed9ad2605585 (auspac/model/consumption_joint.mod) | written 2026-09-29 -->
# AUSPAC

An Australian semi-structural macro model in the Banque de France FR-BDF / ECB-MC family: polynomial adjustment costs (PAC),
five industries, an expectations layer, and three expectation regimes. MATLAB R2026a and Dynare 7.0.

## One model

**The model is the dd-form model in `auspac/`.** It has been the model of record since 2026-09-26 and is declared
production-ready in `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`. It was built as a
"twin" of an earlier model (the folder was `dd_twin/` until 2026-10-07, register §1.-735).

The earlier model is **archived in `archive/`** (it was `dynare/` until 2026-10-01): `archive/au_pac.mod` is kept as a **frozen
feature reference** (`archive/README.md`). It is not developed or run, and production runs no code from it. The dd model reads two
of its record files from frozen copies in `auspac/ported/` (ported parameter values and certified comparator IRFs); a guard
(Check FZ) keeps the copies identical to the originals and blocks any change to either.

## Where to start

| you want to | go to |
|---|---|
| run a scenario (R0, MCE or HY) | `auspac/scenario/README.md` |
| produce a forecast | `auspac/FORECASTING_MODE.md` |
| update the data vintage | `auspac/QUARTERLY_UPDATE_PROCEDURE.md` |
| rebuild the model from a clean clone | `auspac/BOOTSTRAP.md` |
| understand the model's layout, the runners and the conventions | `auspac/README.md` (the manual; the build diary is `auspac/README_BUILD_HISTORY.md`) |
| know what the model is not fit for | `auspac/KNOWN_LIMITATIONS.md` |
| look up a parameter value | `python3 auspac/aux/model_facts.py <name>` |
| see the published impulse responses | `auspac/probes/class_table_report.txt` |
| know what is open, decided or closed | `research/open project issues.md` (the register) |
| work in the repo as an agent | `CLAUDE.md` |

## Layout

| folder | contents |
|---|---|
| `auspac/` | **the model**: `blocks/` (estimated blocks), `model/` (the generated joint model and the forward-regime solvers), `parity/` (the baseline and IRF exhibits), `probes/`, `gates/`, `scenario/`, `aux/` (guards and the model-state tools), `ported/` (frozen copies of the two reference files the model reads), `ledger/` (battery markers `<TAG>.done`) |
| `data/` | data builders; `data/manual_data_quarterly.csv` is the input panel |
| `documentation/rdp/` | the research paper (LaTeX). ⚠ It still describes both models: §1.5 says which sections are the ll reference's |
| `research/` | dated research records, one folder per topic; history, not current state |
| `references/` | the comparator papers (FR-BDF, ECB-BASE, ECB-(RE)BASE, ECB-MC, RBA models) |
| `archive/` | **archived**: the frozen ll feature reference (`au_pac.mod`), its gates, paper generators, diagnostics and forecast tools; `auspac_experiments/` (abandoned dd experiments) |
