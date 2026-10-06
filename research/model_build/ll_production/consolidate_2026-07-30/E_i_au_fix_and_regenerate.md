# E — `i_au` FIX-AND-REGENERATE: executed

**Role:** i_au FIX IMPLEMENTER (executing the recommendation of
`research/audits_reviews/provenance_2026-07-30/B_i_au_data_forensics.md`). **Date:** 2026-07-30 (session date; host
clock reads 2026-07-27). **No commits, no stash, no repo scratch deleted.**

---

## 1. Bug verified at source (before any change)

`data/build_from_manual.m:24` read `i_au_raw = M.au_cash_rate/16;`, one day after `588463d`
(2026-07-01, when the file was written) and two days before `0c89118` (2026-07-03) retired the
cash/16 convention from `prepare_estimation_data.m:61` (confirmed by reading that line: it now says
`T_base.au_irate` with no `/4`, i.e. single-scaled). Corroboration inside `build_from_manual.m`
itself: `i_10y_raw = M.au_10y/4` (line 30, correctly single-scaled), and the file's own header
comment (line 6) still described "/4 & /16 rate scalings" as current — i.e. the comment described
the pre-2026-07-03 convention as if it still applied. Confirmed real, confirmed the source of the
on-disk file (matched `manual_data_quarterly.csv`'s 2026Q1 `au_cash_rate=3.796667` exactly:
`3.796667/16 = 0.237292`, matching the file's stored last value to 6 dp).

## 2. Fix applied

`data/build_from_manual.m:24`: `/16` → `/4`, with a provenance comment recording what was wrong,
when it entered (2026-07-01, `588463d`), why `/4` is right (retired 2026-07-03, `0c89118`), and a
pointer to `research/audits_reviews/provenance_2026-07-30/B_i_au_data_forensics.md`.

## 3. Units guard wired as a post-write assertion (finding F5)

Lifted `forecast_currentvintage.m:122-126`'s guard into `build_from_manual.m`, placed **before**
the `save(...)` calls so a scale-class error blocks the write rather than silently succeeding:

```matlab
i_ss = 1.0491;   % hardcoded from dynare/au_pac.mod:1187 (this builder does not run Dynare)
i_au_mean_undemeaned = mu(3);
assert(abs(i_au_mean_undemeaned - i_ss) < 0.6, ...
       'build_from_manual: i_au column mean %.4f is far from i_ss %.4f -- scale-class error (cash/4 vs cash/16)', ...
       i_au_mean_undemeaned, i_ss);
```

**Falsification test** (scratch script, repo untouched, reproduced the builder's exact
demean-mean computation under both scalings on the live `manual_data_quarterly.csv`):

| scale | i_au mean (undemeaned) | \|diff from i_ss=1.0491\| | guard (<0.6) |
|---|---|---|---|
| `/16` (the bug) | 0.2516 | 0.7975 | **FAIL** (assert fires) |
| `/4` (the fix) | 1.0065 | 0.0426 | **PASS** |

Both figures match the forensics doc's independent computation exactly. The guard is confirmed to
catch the regression it targets.

## 4. Rebuild + serial re-run of the affected family

Order executed (matches the two-writer chain the forensics identified — `build_from_manual` must
run before `build_u_meas_rep_observable`, or the 11th field is lost):

1. `build_from_manual.m` (MATLAB R2026a, `-batch`) → guard printed
   `i_au mean=1.0065 vs i_ss=1.0491 (|diff|=0.0426 < 0.6) PASS`, wrote 10-field
   `estimation_data.mat`/`estimation_meta.mat`.
2. `build_u_meas_rep_observable.m` → re-appended the 11th field (`u_meas_rep`); asserted the other
   10 fields bit-identical before/after (PASSED); wrote `nairu_bar.mat`.
3. `check_moments` (`-DREGIME=0`) → regenerated `dynare/check_moments_report.txt`.
4. `forecast_backtest_mh` (`-DREGIME=0`) → regenerated `dynare/results_forecast_eval_mh.csv` /
   `.txt` (this is the upstream input `run_forecast.m` reads for `c_i`; not explicitly named in the
   task list but load-bearing for finding F6, so run as a prerequisite of `run_forecast`).
5. `D26_oos_harness` → regenerated `dynare/D26_oos_results.txt`.
6. `run_ops_layer` → regenerated `estimation_data_scaled.mat` + OPS smoother/decomposition report
   (reads `estimation_data.mat` directly, already corrected by step 1-2).
7. `run_forecast` → regenerated `dynare/forecast_round.txt`.

All runs serial (one MATLAB/Dynare process at a time; confirmed no other MATLAB process running
before starting), all against the shared `dynare/au_pac/` directory.

**Measured, post-fix:**

| quantity | pre-bug (committed) | contaminated (pre-fix, this session) | post-fix (measured now) |
|---|---|---|---|
| `i_au` data sd (`estimation_data.mat`) | 0.5049 | 0.1239 | **0.4954** |
| `check_moments` `i_au` ratio (sim/data) | 1.35 | 5.36 | **1.34** |

Both land inside `check_moments.m`'s documented `[0.3, 3]` sanity band, and both are within
rounding of the pre-bug historically-committed values (the small residual gap, e.g. 0.4954 vs
0.5049, is the independently-confirmed 1.85% vintage-extension drift the forensics doc attributed
to `i_10y`'s identical movement — not a residual units error).

## 5. Finding F6 — the published cash-rate fan, re-measured

`run_forecast.m`'s per-variable analytic calibration factor for the cash-rate fan:

- **Before (published, contaminated):** `c_i = 1.1647`
- **After regenerate (measured):** `c_i = 0.7995`

STOP-7 width/yardstick ratio check for "Cash rate" (target band `[0.67, 1.50]`), h = 1/2/4/8:

```
Cash rate            1.02  0.98  0.97  1.03  PASS
```

**The cash fan PASSES its width band post-regenerate at all four published horizons.** No
suppression is required (contrast with "Unemployment rate", which independently fails STOP-7 at
h=1,2,4,8 — `[1.17 0.84 0.87 2.50]`, outside `[0.67,1.50]` at h=1 and h=8 — and is already
suppressed by `run_forecast.m`'s own publication-separation logic; that failure is pre-existing and
unrelated to this fix, per the forensics blast-radius finding that no BK gate or IRF pin is touched
by `i_au`).

## 6. `check_moments_report.txt` regenerated — verdict

`dynare/check_moments_report.txt` i_au row (regenerated, `-DREGIME=0`, N=20000 fixed-seed sim):

```
i_au          P(x1)       0.6639       0.4954     1.34   [i_au]
```

**Ratio 1.34 is back inside the report's stated `[0.3, 3]` sanity band.** (Was 5.36, outside it,
under the contaminated panel.)

## 7. Not done / flagged, out of this pass's scope

- `research/open project issues.md:157-162` (the "pre-existing staleness" framing) and the `i_au`
  OOS RMSE cells at `:52`/`:2117` (+28.9/+51.8/+25.7/+3.8%, RW-beat 8/20→7/20) still describe the
  **contaminated** panel. Re-wording that register is a separate edit, not executed here (register
  ownership sits with a concurrent workflow per the forensics doc; the corrected raw cells are now
  available in the freshly-written `dynare/results_forecast_eval_mh.csv`/`D26_oos_results.txt` for
  whoever does that edit).
- `forecast_conditional.m:36`'s second, independent `/4`-vs-history-scale inconsistency (noted in
  the forensics §3.2) was **not** touched — out of scope for this pass (the task specified the
  `build_from_manual.m` fix and the named regen family only).
- The forensics doc's structural recommendation (§5 item 5: single-source the observable
  transforms between `prepare_estimation_data.m` and `build_from_manual.m` so they cannot diverge
  again) was **not** executed — this pass wired the units-guard tripwire (F5) as the bounded,
  requested mitigation, not the larger refactor.

## Files changed

- `data/build_from_manual.m` (fix + guard)
- `dynare/estimation_data.mat`, `dynare/estimation_meta.mat` (regenerated, untracked/gitignored)
- `dynare/nairu_bar.mat` (regenerated, untracked)
- `dynare/estimation_data_scaled.mat` (regenerated, untracked)
- `dynare/check_moments_report.txt` (regenerated)
- `dynare/results_forecast_eval_mh.csv`, `dynare/results_forecast_eval_mh.txt` (regenerated)
- `dynare/D26_oos_results.txt` (regenerated)
- `dynare/forecast_round.txt` (regenerated)
- No `.mod` file, no parameter, no estimator touched.
