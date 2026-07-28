# CLAUDE.md — AUSPAC

AUSPAC is an Australian replication of the Banque de France **FR-BDF** / ECB-MC family of
semi-structural **polynomial adjustment cost (PAC)** macro models, multi-industry, with a
belief/expectations layer. It is written in **MATLAB + Dynare**. There is no R in this
repository.

> **Correction note (2026-07-26):** every earlier version of this file described AUSPAC as an
> R project and told subagents to recommend `nleqslv` / `rootSolve` / `bvartools` / `rstan`.
> That was wrong from the start — the repo has **zero** `.R` files and ~1,800 `.m` files. If you
> are reading advice anywhere that assumes R, it is stale; the toolchain below is authoritative.

## Toolchain and how to run things

- **MATLAB R2026a**, **Dynare 7.0**. MATLAB is *not* on `PATH` — invoke it as
  `/Applications/MATLAB_R2026a.app/bin/matlab`. Dynare is added inside scripts via
  `addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab')`.
- The model is a single monolith: **`dynare/au_pac.mod`**. Most scripts run as
  `matlab -sd dynare -batch "script_name"` from the repo root.
- **Three expectation regimes**, selected by preprocessor flag: `REGIME=0` backward VAR
  (**production default**), `REGIME=1` full-MCE, `REGIME=2` HYBRID. Non-default regimes are
  selected with the environment variable, e.g.
  `DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"`.
- MATLAB/Dynare runs are slow. Use generous timeouts (up to 600000 ms) or run in the
  background and poll the log.

## dynare/ layout (restructured 2026-07-27)

Top level holds **only** `au_pac.mod` (plus its `au_pac_model_data.csv` companion and
`startup.m`). Everything else is grouped by role:

| folder | what lives there |
|---|---|
| `gates/` | the `check_*` battery, `assert_ss_resid`, `levels_ss`, `gate_all_regimes.sh` + their `*_report.txt` |
| `pins/` | `repin_irf`, `derive_*_pins`, `irf_uncertainty_bands`, `repin_run.sh`, **`CURRENT_IRF_PINS.txt`** |
| `paper/` | RDP figure/table generators (`make_rdp_*`, `export_*`, `gen_*`, `extract_*`) + `paper_artifacts/` |
| `forecast/` | `run_forecast`, the `forecast_*` harness, `D26_oos_harness`, OOS results |
| `diagnostics/` | `c_shock_diag*`, `m7_*`, `v_final_verify_*` and the tracked evidence `.txt` they produce |
| `aux/` | Tier-3 sync machinery (unchanged) |

**Invocation is unchanged.** `matlab -sd dynare -batch "check_bk"` still works: `dynare/startup.m`
runs automatically from the start directory and adds each subfolder to the path. Do not "fix"
call sites by adding subfolders to them.

**The CWD convention is load-bearing.** Scripts run with CWD = `dynare/`, because the Dynare
preprocessor must find `au_pac.mod` there and writes `au_pac/` and `+au_pac/` alongside it. So a
script in a subfolder must **prefix what it writes** and **leave bare what it loads**:

```matlab
fopen('gates/check_bk_report.txt','w')   % WRITE: explicit prefix, resolved from dynare/
load('estimation_data.mat')              % LOAD:  bare, resolved via the MATLAB path
```

Self-locating `fullfile(fileparts(mfilename('fullpath')), 'x.txt')` is also correct and preferred
for new code — it survives future moves.

## Start here: the register

**`research/open project issues.md`** (note the spaces — quote it in shell) is the single
living record of what is open, what is waiting on a calendar, what checks to run, and what is
closed and must not be re-chased. Read it before proposing work. It supersedes the retired
dated `NEXT_STEPS_<date>.md` rollover; do not create a new dated register.

Its §3 is the **standing gate battery** to run after any parameter or data change:

1. All three stability gates — `check_bk_var` (REGIME=0), `check_bk` (HYBRID), and
   `DYN_FLAGS="-DREGIME=1" check_bk` (full-MCE). **Run all three**: the full-MCE report once
   went 30 days stale across two promotion cycles.
2. `bash dynare/aux/check_tier3_sync.sh` — four legs (h_pac regen, kappa_c_gn, PV-literal
   hashes, kappa_w lambda drift). Requires a **clean tree**; it git-mutates and restores.
3. `research/fix_workflow_2026-07-23/C21_fragility_register_run.m` — fragility register.
4. `check_gn_residuals` — growth-neutrality identity, and the single source for the RDP's GN
   tables.
5. `repin_irf` — regenerates `dynare/pins/CURRENT_IRF_PINS.txt` end to end; follow with
   `derive_nominal_pins` / `derive_supply_pins`, which independently re-derive and `error()`
   on divergence.
6. `irf_uncertainty_bands` — the C18 fan.

Two further MATLAB-free checks, cheap enough to run any time:
`python3 dynare/aux/check_structural_claims.py` (also enforced as pre-commit **Check E**) and
`python3 dynare/aux/find_dead_names.py` (declared-but-unreferenced names; **hand-verify every
survivor** — it reported 43 `h_pac_*` false positives before it learned to shield families that
are referenced by regex in `patch_hpac.m`).

**Rebuilding the estimation panel:** use MANUAL mode. `data/manual_data_quarterly.csv` is the only
source reaching **2026Q1**; `dataset.csv`/`extended_dataset.csv` stop at 2025Q4 and
`trend_series.mat` caps the fetch path at 2024Q4.
```
matlab -batch "cd data; build_from_manual"                # -> 132 obs, 1993Q2-2026Q1
matlab -batch "run('data/build_u_meas_rep_observable.m')" # -> 11th observable + nairu_bar.mat
```
`dynare/{estimation_data,estimation_meta,nairu_bar}.mat` are gitignored and unrecoverable from git.
`prepare_estimation_data.m` now refuses to overwrite a longer panel.

A comment in `au_pac.mod` asserting **"X feeds nothing live"** or **"is reporting-only"** is a
falsifiable claim about the reference graph, not commentary. Two have already been wrong. It is now
checked mechanically by `dynare/aux/check_structural_claims.py`, wired into the pre-commit hook as
**Check E** (fires whenever `au_pac.mod` is staged; fast, MATLAB-free). The test is transitive: a
claim fails only if the variable's reader closure reaches a *dynamic* variable — a pure reporting
closure is fine, which is why `ln_IB`/`ln_IH` correctly pass.

`dynare/pins/CURRENT_IRF_PINS.txt` is the authoritative IRF record. Never hardcode pin values into
scripts or doc headers — read them from the pin file. Hardcoded baselines have silently
decoupled from the model at least three times.

## Hard rules

- **Never commit, push, branch, or stash unless the user asks.** The human commits. Subagents
  in particular must leave the tree dirty and report.
- **Closed items — do not re-litigate** (each has a documented verdict in the register §5):
  `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`,
  `b_fill_n=0`, `a_to_stamp=1.50`, the imposed +1 PV restriction, the insulated belief VAR,
  and the hand-rolled m=1 MCE recursion. `alpha_c_r=0` is **load-bearing**.
- **Pinning doctrine** (ruled 2026-07-25): transmission normalisation constants pin to the
  belief companion's own sustained/long-run moments. Realised live-simulation moments are
  diagnostics, never pinning targets.
- **Coefficient policy:** impose theory targets, estimate speeds and short-run dynamics,
  calibrate only where unidentified — and disclose when you calibrate.
- **Never impose a stylised fact against a significant estimate** (lesson, 2026-06-14).

## Conventions

- **Two unit classes.** *Percent* (`%/q`: `i_gap`, `pi_*`, `b_i_gap`, `p_*_level`) and
  *fraction* (log-deviation, `0.01 = 1pp`: `u_gap`, `yhat_nm`, `s_gap`, `b_u_gap`). Any
  cross-class coupling needs a **visible** `/100` or `*100` bridge in the equation — implicit
  coefficient rescales are the seam that has caused repeated 100× errors.
- **Data sourcing:** ABS for all Australian series, FRED only for foreign. Builders read raw
  files; estimators read through `get_series`.
- **Evidence discipline:** mark claims `[stated]` (directly supported by code or a run),
  `[inferred]`, or `[assumed-absent]`. Never present an inference with the confidence of a
  stated fact. If you cannot find something, say so rather than assuming what "should" be
  there by FR-BDF/ECB convention.
- **Staleness is this project's dominant failure mode.** A superseded tool that still runs is
  a hazard; one that checks itself against the authoritative artefact is not. When you supersede
  something, either delete it or make it self-asserting.
- Research deliverables go in `research/<topic>_<date>/`; the paper is
  `documentation/rdp/` (native LaTeX, built with `documentation/rdp/build.sh`).

## Review subagents

`.claude/agents/` holds a review fleet — `codebase-scanner` (Haiku, mechanical inventory),
six `eval-*` evaluators (theory consistency, adjustment cost on Opus, industry
disaggregation, estimation/identification, solution/computation, policy validation), matching
`impl-*` implementers, `change-reviewer`, and two orchestrators. The shared output contract is
`.claude/docs/REVIEW_RUBRIC.md`.

Run a full review with `claude --agent orchestrator`, then ask for what you want reviewed.
For most day-to-day work an orchestrated workflow with tiered models (cheap models for
mechanical edits, strong models for the maths and adjudication, and an independent verification
pass at the end) has been the more productive pattern — see the session reports under
`research/` for worked examples.
