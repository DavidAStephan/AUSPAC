# Next session: test the dd model as a forecaster

Invoke with: *"read and implement research/forecasting/forecast_evaluation_2026-10-01/PROMPT_NEXT_SESSION.md"*

## The job

Build and run a pseudo-out-of-sample forecast evaluation of AUSPAC's model of record, the dd-form model in `dd_twin/` (R0
forecasting mode, `dd_twin/FORECASTING_MODE.md`), then a historical shock decomposition. The design is settled.
- **Read first:** `research/forecasting/forecast_evaluation_2026-10-01/SCOPE.md`, all of it.
- **Rulings:** register §1.-715 (`research/open project issues.md`) carries the principal's rulings R156–R159:
  - **R156:** the headline is the RECURSIVE tier T2. Every block is re-estimated on data truncated at each origin and the rebase
    calibration is re-fitted; T0 (fixed) and T1 (relaunch) run beside it as diagnostics.
  - **R157:** an ex-ante headline, with a run conditional on the exogenous outturns beside it.
  - **R158:** statistical benchmarks first (no-change, AR by BIC, a small BVAR); the RBA's forecast history comes later.
  - **R159:** the shock decomposition is phase P3.

Do not re-open these.

## Order of work (stop and report at the end of each phase)

1. **P0 — pre-registration, before any harness code.** Write `research/forecasting/forecast_evaluation_2026-10-01/PREREG.md`.
   - **What to fix:** the scored variables (OBSERVED series only, never a model gap; check which observed series the model carries,
     e.g. whether wage price index growth exists), the 58 origins and the 43-origin ex-COVID headline sample (2010Q1–2017Q4,
     2021Q4–2024Q2), and h = 1/2/4/8.
   - **The statistic:** the exact headline statistic and its wording, proposed as "the share of the 16 headline cells (4 variables ×
     4 horizons) where the model's RMSE beats the AR benchmark, with Diebold-Mariano (HLN, HAC) p-values".
   - **The checks:** the walls, the controls C1–C3, and what counts as a failed origin.

   Have it read by an independent verifier (the `ladder-verifier` agent) before P1. Only an `AskUserQuestion` answer from the
   principal can change a pre-registered rule after results exist.
2. **P1 — plumbing, then T0 on every origin.**
   - **E1:** one data cut-off, `TWIN_DATA_END=<YYYYQn>`, honoured by `dd_twin/data/build_dbase.m` and `data/get_series.m`, with a
     guard that nothing in `dbase_updated.mat` extends past it.
   - **E2:** the look-ahead audit of every derived object in the bridge and the blocks (one-sided / two-sided / full-sample
     constant), as a table.
   - **E3:** `dd_twin/blocks/employment_xcovid_nls.m` drops COVID dummies outside the sample instead of asserting them. Prove the
     record estimate stays bit-identical.
   - **E4:** each origin runs in a scratch CLONE so the main tree is never written.
   - **E5:** the harness (`forecast_eval_origin.m` plus a MATLAB-free Python scorer).
   - **Control C1:** the 2026Q2 origin reproduces the production forecast of record exactly.
3. **P2 — T1 and T2 runs** (T2 ≈ 58 × 5 min, overnight, under `caffeinate -i`), the scorer, the report.
4. **P3 — the conditional run** (impose outturns with the scenario tool's legs, `dd_twin/scenario/condition_path.m`), the
   unemployment launch-hump test (does the forecast's u-gap hump predict outturns? today's is +1.19 pp @Q8, §1.-710), and the
   2019Q1–2026Q2 shock decomposition (R0, residual groups, Shapley ordering, interaction remainder reported).
5. **P4 — an independent adversarial read of the report** before anything is quoted, then a register entry and a memory note.

## Facts the scope rests on (verify before relying on them; cite file:line)

- The baseline launches at the last fully observed quarter of `dd_twin/data/dbase_updated.mat` (`dd_twin/parity/twin_baseline.m:133-135`).
- The pilot (`dd_twin/run_pilot.m`) writes that file:
  - step 1, `dd_twin/data/build_dbase.m`, reads raw CSVs (mainly `data/manual_data_quarterly.csv`, 1993Q1–2026Q2) and builds
    trailing-filter trends;
  - every block then adds its series.

  A pilot took about 2 minutes (`dd_twin/ARCH1_pilot.log`).
- The rebase scalars YUP/NADD/MUP (`dd_twin/parity/rebase_calibration.txt`) are fitted by `dd_twin/probes/unconditional_close.m`
  (shell: `dd_twin/run_unconditional.sh`) so the no-shock path ends at closed gaps at the CURRENT launch.
- R0 simulation: `simul_backward_model` with CWD = `dd_twin/model/`, about 2.4 s per 160-quarter run.
- The archived ll model's evaluation is the cautionary tale (`research/model_build/programmes/fix_workflow_2026-07-23/D26-oos-validation*.md`):
  - it beat no benchmark;
  - its first headline counted invalid cells (a model-state gap scored against observed unemployment);
  - annual origins gave N = 8.

## Repo rules that bite here (CLAUDE.md is authoritative; these are the ones most likely to matter)

- **Commits.** Never commit, push or branch unless the principal asks. Run every script yourself; do not hand off.
- **Judge a run by its report token, never its exit code.** MATLAB segfaults at teardown, so read above "Abnormal termination".
- **`run_scenario.sh` C-FRESH.** It refuses to print a stale verdict. In your own harness, prove each run by the output file's mtime,
  or by a stamp only the new code writes.
- **Paths.**
  - The archived ll model is `archive/` (it was `dynare/`; read old `dynare/X` paths as `archive/X`).
  - Production's tools are in `dd_twin/aux/`, its two reference inputs in `dd_twin/ported/`, battery markers in `dd_twin/ledger/`.
  - Never edit `archive/` (Check FZ).
- **Git.**
  - `*.txt` and `*.png` are globally git-ignored: new tracked text outputs need `git add -f`.
  - The class-table probe's read-only guard runs `git status -- archive`, so never run it with uncommitted changes under `archive/`.
- **Apply scripts** resolved from `__file__` write where their path points; in a scratch clone, run the clone's copy.
- **Claims.** Mark every claim `[stated]` / `[inferred]` / `[assumed-absent]`. Describe what a run printed, not what it should have printed.
- **A poor result is a result.** The coefficient policy forbids tuning the model toward the score; report it and let the principal
  rule on what follows.
- **Bands.** Comparator bands are warnings; the gate walls block.
- **Before closing:** run the guard sweep (`zsh dd_twin/aux/run_guard_sweep.sh`, 27 checks) after any change under `dd_twin/`.

## Done means

- PREREG verified.
- All three tiers run, failed origins disclosed, report written with the pre-registered headline.
- Launch-hump test and shock decomposition done.
- Adversarial read passed; register entries for each phase; guard sweep PASS.
- Tree left uncommitted for the principal.
