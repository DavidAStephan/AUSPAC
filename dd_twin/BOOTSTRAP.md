# BOOTSTRAP — running the dd-twin battery from a fresh clone

<!-- T1 of the overnight ladder (register §1.-233, 2026-08-31). Verified by the CLEAN1
     battery run in a cold clone of `cbad22d6`; results quoted in the register entry. -->

## The one-command answer

```sh
git clone <repo> auspac && cd auspac
zsh dd_twin/run_step.sh CLEAN1        # ~30-40 min cold; judge by dd_twin/CLEAN1.done tokens
```

**Nothing else is required for the twin battery.** `run_pilot` (the battery's first step)
rebuilds every gitignored intermediate from tracked sources, in order: `data/build_dbase.m`
(writes `dd_twin/data/dbase.mat` + `supply_calib.mat` from the tracked CSVs) → the Design
II belief mint (writes `blocks/*_design2_mint.mat` from the tracked
`dd_twin/ported/model_object.json`) → the 12 block estimations → `cherrypick` → the joint
models. Machine prerequisites (config, not data): MATLAB R2026a at
`/Applications/MATLAB_R2026a.app/bin/matlab` and Dynare 7.0-arm64 at
`/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab` (both paths appear in the
runners; edit them for a different machine).

## What the twin battery reads from git (verified tracked, T1's inventory)

- Raw data: `data/model_data_quarterly.csv`, `data/labour_macro_series.csv`,
  `data/dwelling_data_quarterly.csv`, `data/mining_investment_quarterly_cvm.csv`,
  `data/wdr_observable_q.csv` (build_dbase's five readtable sources).
- Frozen-reference artefacts (READ-only; frozen by Check FZ, §1.-695): `dd_twin/ported/model_object.json`
  (the ported parameter source every block asserts against),
  `dd_twin/ported/CURRENT_IRF_PINS.txt`, `research/comparators/standard_shocks_2026-08-19/csv/eps_i.csv`,
  `archive/pf/pf_e2_report.txt` (exhibit comparators).
- Everything else the battery loads (`dbase.mat`, `supply_calib.mat`,
  `consumption_design2_mint.mat`, the compiled joints) is BUILT by the run itself.

⚠ **The frozen reference's (archive/) estimation workflow is a different question**:
`archive/{estimation_data,estimation_meta,nairu_bar}.mat` are gitignored and rebuilt per
CLAUDE.md's MANUAL-mode recipe — the twin battery does not read them.

## The defect T1 found and fixed

`dd_twin/run_step.sh` hardcoded `cd /Users/davidstephan/Documents/AUSPAC`, so a clone's
battery silently ran against the MAIN tree — exactly the failure the clean-checkout leg
exists to catch. It now derives the repo root from its own location
(`cd "$(dirname "$0")/.."`). If a future runner needs the repo root, derive it; never
type it.
