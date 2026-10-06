# NEXT SESSION — scope inversion-based conditional forecasting (R0 backward model)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: cf7116fb | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

**Status: candidate, SCOPING NOT STARTED.** Identified 2026-08-20 while reading the ECB's
semi-structural Dynare tooling (Zimic, `gitlab.com/srecko/SemiStructDynareBasics` + the
2024-03-21 FPMD deck, both read first-hand that session). This memo is the take-up prompt;
read it with the §1.-66/§1.-67 register entries for the PF context it complements.

## The idea

The family's production workflow (ECB-BASE projection rounds, FRB-US "add factors"): **invert
the residuals so the model exactly reproduces a given baseline**, then re-simulate with
adjusted innovations to get scenarios/conditional forecasts *around* that baseline. Dynare
ships the machinery and it targets exactly AUSPAC's production class: `simul_backward_model`,
`checkdatabaseforinversion`, `calibrateresiduals` — all present in the local 7.0-arm64 install
(`matlab/backward/`), all **backward-model-only**.

## Why AUSPAC qualifies (verified facts)

- **REGIME=0 is a pure backward model** — numerically zero lead Jacobian, `backward=1`, no
  jumpers (§1.-64 gate run). Exactly the supported class. R1/R2 are OUT (jumpers) — for
  scenario work around forward expectations, PFMODE (§1.-66) is the complement, not this.
- AUSPAC **is** a Dynare model, so the routines run on the R0 compile object directly; no
  model change, sim-command region untouched, no battery trigger expected.
- The workflow **complements, not replaces, the OPS layer**: OPS answers the historical
  question stochastically (Kalman `calib_smoother`, 11 observables, measurement error);
  inversion answers the projection question deterministically (exact baseline replication +
  add-factor scenarios). Different objects — do not let one impersonate the other.

## The two real obstacles (scoping questions #1 and #2)

1. **Coverage.** Exact inversion presumes data for the variables being inverted; the toy
   observes everything. AUSPAC: 438 endos vs a ~118-series data dictionary. So this is a
   PARTIAL/block inversion design problem: which equation blocks are invertible from the
   manual panel, which residuals must instead be pinned at zero/smoothed values, and does the
   partition reproduce the baseline exactly on the observed block. `checkdatabaseforinversion`
   reports exactly this — run it before designing anything.
2. **Data layer.** The routines want `dseries`; AUSPAC's panel is CSV/`get_series`/.mat. Needs
   a thin one-way bridge (builder-side, read-only — do not disturb the estimation data path;
   `dyn_ols`/dseries migration was assessed 2026-08-20 and rejected as churn).

## Fit with the existing forecast harness

`dynare/forecast/` has three modes; the **unconditional mode is flagged not-cleared**
(FORECASTING_DATA_UPDATE_GUIDE memory). Scope should decide whether inversion mode becomes a
fourth mode or replaces/repairs the unconditional one — read `run_forecast.m` and the D26 OOS
harness first and say which, don't bolt on a parallel path.

## Sketch (to be adjudicated, not binding)

Phase 0: dseries bridge + `checkdatabaseforinversion` on the R0 compile → coverage report
(which equations invert). Phase 1: baseline replication test — invert on history, re-simulate
with the inverted residuals, assert exact reproduction of observed series (this is the G1-style
keystone; a baseline that doesn't replicate kills the design). Phase 2: one worked conditional
forecast (e.g. an imposed cash-rate path) + comparison against the existing forecast modes.
Evidence lives in `dynare/forecast/` or a new `dynare/inv/` per the role-folder convention —
decide against the harness-integration answer above.

## Traps, standing

- MATLAB not on PATH; `-sd dynare`; the tools are Dynare-5.5-era ECB code run on 7.0 — API
  drift possible, treat the toy repo's call signatures as hints, read the shipped headers.
- Deterministic inversion will happily absorb ANY baseline into residuals — it certifies
  nothing about plausibility. Inverted residuals are conditioning devices, never evidence
  (same discipline class as R6 for PF).
- `git add -f` for any new evidence `.txt` under `dynare/` (blanket ignore).
- Never commit/push/branch unless the principal asks.
