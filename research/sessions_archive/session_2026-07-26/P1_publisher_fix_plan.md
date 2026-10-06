# P1 — Forecast-publisher fix plan (register §1 item: "Forecast publishers still on the old u_gap")

**Planner:** forecast-publisher fix planner, orchestrated session 2026-07-26.
**Tree state at planning:** main, HEAD `8e07247`, clean. Nothing modified by this planning pass.
**Executor:** a Sonnet coder, mechanically, in the order given. NO git commit/stash/push/branch.
**Inputs read:** `dynare/run_forecast.m`, `dynare/forecast_currentvintage.m`,
`dynare/forecast_obsmap.m`, `dynare/forecast_backtest_mh.m`, `data/build_u_meas_rep_observable.m`,
`data/prepare_estimation_data.m`, `data/FORECASTING_DATA_UPDATE_GUIDE.md`,
`research/model_build/ll_production/stages012_2026-07-25/{S2_design_u_gap_oos.md, S2_design_verification.md, S2_results.md}`,
`"research/open project issues.md"`, `dynare/results_forecast_eval_mh.txt`,
`dynare/forecast_round.txt`, `dynare/au_pac.mod` (targeted greps only).

---

## 0. Executive summary

Four defects, not three. Item A splits: the splice bug in `forecast_currentvintage.m` sits next to a
second, independent, **pre-existing scale bug in the same script** (`i_au` is built on a cash/16
scale that `prepare_estimation_data.m` retired on 2026-07-03). Both must be fixed before the
migration, for the same reason: otherwise the regenerated output is garbage attributed to this
change.

| # | Defect | Where | Class |
|---|---|---|---|
| **A1** | date-blind `RAW=[RAW;NEW]` splice — duplicates 2025Q1–Q4, panel runs to 2027Q1, splice anchor reads 2025Q4 while the Hamilton anchor reads 2024Q4, report text hard-codes "2026Q1" and "−0.99%" | `forecast_currentvintage.m:36,43–52,80` | pre-existing, verifier §5.2 |
| **A2** | `i_au` on the retired cash/16 scale (`Tb.au_irate/4` and `cashA/16`) while the model/estimation panel is cash/4 | `forecast_currentvintage.m:22,48` | pre-existing, **NEW FINDING this pass** |
| **B** | URATE published off the free-drifting latent `u_gap`; 10-observable map | `run_forecast.m:26–27,36,40,56,60`; `forecast_currentvintage.m:60–62,72` | register §1 item, the original 4.7 defect |
| **C** | URATE density fan draws `eps_n_nm` at its declared stderr, ~19× too narrow | `run_forecast.m:52` (and the hardcoded `CFG.cal_fac=0.55` at `:11`) | register §1 item |

**No `.mod` change is required.** [stated, re-verified below.] The gate battery is NOT triggered.

**Answer to "what happens to any committed jump-off row":** nothing, because there is no committed
jump-off *output*. `git ls-files` shows `dynare/forecast_round.txt`,
`dynare/forecast_currentvintage.txt`, `dynare/estimation_data.mat`, `dynare/nairu_bar.mat` and
`dataset.csv` are all **untracked/gitignored** (`.gitignore:19–20,39`). The only tracked artefact
in the blast radius is `dynare/results_forecast_eval_mh.txt` (force-tracked past `dynare/*.txt`),
which must come out **byte-identical** — that is an acceptance check, not a regeneration. The
"committed 2026Q1 jump-off row" the S2 design refers to is the hand-entered `cashA/i10A/cpiA`
block inside the tracked *source* `forecast_currentvintage.m:38–52`; this plan keeps it there and
makes it date-keyed and self-asserting against `dataset.csv` rather than positionally appended.

---

## 1. Facts measured this session (all [stated])

Measured by one MATLAB probe (no Dynare compile) at HEAD, `scratchpad/probe1.m`:

| Fact | Value |
|---|---|
| `dataset.csv` | 132 rows, **1993Q1 … 2025Q4**; `extended_dataset.csv` identical date column |
| `au_ygap` @2024Q4 / @2025Q4 | **−0.5678** / **−0.1965** (script line 36 takes the latter, comment claims the former; report text line 80 hard-codes **−0.99**, which is neither) |
| `au_irate` @2025Q2–Q4 | 0.99667 / 0.92917 / 0.9 → ×4 = **3.9867 / 3.7167 / 3.600 ann %** — i.e. `dataset.csv` already carries `cashA(2:4)` exactly |
| `prepare_estimation_data.m:61` | `i_au = au_irate` (column is already cash/4; **extra /4 removed 2026-07-03**, deep-review M7.6 / guide Gotcha A) |
| `forecast_currentvintage.m:22,48` | `Tb.au_irate/4` and `cashA/16` — still on the retired **cash/16** scale |
| `dynare/nairu_bar.mat` | 318 obs, 1947Q1…2026Q2; last **valid** trend **2026Q1 = 4.1920**; 2024Q4 = 4.3594; drift 2024Q4→2026Q1 = **−0.1675 pp over 5q = −0.134 pp/yr** (design's "<0.05 pp/yr" is false; verifier §5.2 confirmed) |
| `dynare/estimation_data.mat` | 132 obs, 1993Q2…2026Q1, **11 fields** (`u_meas_rep` present); `u_meas_rep` mean +0.0187, sd 0.7878, last (2026Q1) **−0.0163** → implied ABS rate 4.1920 − 0.0163 = **4.1757** ✓ |
| `extended_dataset.csv` last valid | `au_pi_w` 2024Q4; `au_consumption`, `au_gfcf_nondwelling` **2023Q3**; `au_i10` 2025Q4 |
| committed `forecast_round.txt` (2026-07-11, T=127) | published **Unemployment rate T+1 = −6.06 %** — a negative unemployment rate; URATE fan P90−P10 = **0.45 / 0.55 / 0.82 / 0.95 / 1.04 / 1.16** pp at T+1/2/4/6/8/12 |
| `results_forecast_eval_mh.txt` (current, 11-obs, 132-obs panel) | `u_meas_rep` full-sample RMSE **2.3817 / 4.7687 / 4.9311 / 1.1020** pp at h=1/2/4/8; m/RW 6.08 / 7.58 / 5.29 / 0.90 |
| `.mod` objects | `u_meas_rep` declared :299, defined :2758 (`= 100*(-ln_n_level + lfp_gap)`), SS 0 :3617; `u_gap` :2684 (`= -ln_n_level + phi_lfp*lfp_gap`, fraction class); `eps_n_nm` varexo :1716, **stderr 0.004852** :4275; `u_star_ss = 4.5` :1190 (report-only); `i_ss = 1.0491` :1119; `tp_ss = 0.3` :1291 |

**Derived, [inferred] from the above** — the coder must *measure* these, not assume them:
the committed URATE fan is ~0.45 pp wide at h=1 while the realised OOS h=1 RMSE is 2.38 pp, whose
implied 80% interval is `2 × 1.2816 × 2.3817 = 6.10` pp. The published fan is therefore roughly
**13–14× too narrow at h=1** in coverage terms, consistent with the ~19× innovation-scale error
being the dominant (not sole) contributor.

---

## 2. Item A — repair `forecast_currentvintage.m` FIRST (no migration in this step)

Do A1+A2 as a standalone change, run the script, and confirm the output is sane **before**
touching the observable map. If A and B are landed together, a broken splice becomes
indistinguishable from a migration regression.

### A1 — date-keyed merge replacing the positional append

Replace the panel-construction block (`forecast_currentvintage.m:20–56`) with an explicit
date-keyed merge. Required properties, in order:

1. **Carry a date vector.** `dates = Tb.date;` immediately after the `readtable` calls, plus
   `assert(isequal(Tb.date, Te.date), 'dataset.csv and extended_dataset.csv are not date-aligned');`

2. **Declare the hand-entered block's start quarter once, derive its dates.**
   ```matlab
   NEW_START = datetime(2025,1,1);            % first quarter of the hand-entered authoritative block
   nNEW = numel(cashA);
   assert(all([numel(i10A) numel(cpiA)] == nNEW), 'hand-entered vintage vectors have unequal length');
   NEWQ = NEW_START + calquarters(0:nNEW-1);
   ```
   `gapA` must be rebuilt from `NEWQ` rather than the current hardcoded `gq(2025,1)…gq(2026,1)`:
   ```matlab
   gapA = arrayfun(@(d) gq(year(d), quarter(d)), NEWQ);
   assert(~any(isnan(gapA)), 'Hamilton gap undefined for one of the new quarters');
   ```

3. **Derive the splice anchor; never hardcode 2024Q4.**
   ```matlab
   ai = find(dates < NEWQ(1), 1, 'last');
   assert(~isempty(ai), 'no pre-block quarter to anchor the Hamilton splice on');
   assert(dates(ai) + calquarters(1) == NEWQ(1), 'gap between the existing panel and the new block');
   anchor_date = dates(ai);
   ay_anchor   = RAW(ai,1);                                   % existing E-SAT gap at the anchor
   ham_anchor  = gq(year(anchor_date), quarter(anchor_date));  % Hamilton gap at the same quarter
   assert(~isnan(ay_anchor) && ~isnan(ham_anchor), 'splice anchor has a NaN leg');
   ```
   With the current block this resolves to `anchor_date = 2024Q4`, `ay_anchor = −0.5678`,
   restoring the script's *documented* intent (which the positional code silently broke).

4. **Merge, do not append.** For each `j = 1:nNEW`, locate `k = find(dates == NEWQ(j), 1)`.
   - if non-empty → **overwrite in place** the authoritative columns of row `k`;
   - if empty → append one row (all-NaN) with date `NEWQ(j)` and write the same columns.

   Authoritative columns written: `au_ygap` (spliced), `au_pi`, `i_au`, `i_10y` (and the
   `u_meas_rep` column added in Item B). Everything else stays NaN → ragged-edge imputed, as today.
   ```matlab
   NEWvals = [ ay_anchor + (gapA(:) - ham_anchor), cpiA(:), cashA(:)/4, i10A(:)/4 ];   % see A2 for /4
   NEWcols = [1 2 3 9];
   ```

5. **Self-assert the hand block against the pipeline where they overlap.** For overlapping
   quarters, the cash rate and 10y are pure data and must agree; CPI may legitimately differ
   (SA vs original, flagged in the header); `au_ygap` must NOT be compared (E-SAT vs Hamilton is a
   deliberate methodology seam, guide Gotcha C).
   ```matlab
   for j = 1:nNEW
       k = find(dates == NEWQ(j), 1); if isempty(k), continue; end
       for c = [3 9]
           if ~isnan(RAW(k,c))
               d = abs(RAW(k,c) - NEWvals(j, NEWcols==c));
               assert(d < 1e-3, 'hand-entered %s at %s disagrees with dataset.csv by %.4g -- the block is stale', ...
                      names{c}, datestr(NEWQ(j)), d);
           end
       end
       if ~isnan(RAW(k,2)) && abs(RAW(k,2) - cpiA(j)) > 1e-3
           warning('CPI at %s: hand %.3f vs dataset.csv %.3f (SA-vs-original flag)', datestr(NEWQ(j)), cpiA(j), RAW(k,2));
       end
   end
   ```
   This is the anti-staleness device: the moment the hand block and the pipeline diverge on a pure
   data series, the script stops instead of publishing a mixed-vintage panel.

6. **Post-merge integrity asserts.**
   ```matlab
   assert(issorted(dates) && numel(unique(dates)) == numel(dates), 'panel dates duplicated or out of order');
   assert(dates(end) == NEWQ(end), 'panel does not end at the declared jump-off quarter');
   assert(size(RAW,1) == numel(dates), 'RAW/dates length mismatch');
   ```
   With the current inputs this yields **133 rows, 1993Q1…2026Q1** (was 137 rows to 2027Q1).

7. **De-hardcode the report text.** `forecast_currentvintage.m:76,80,83` currently hard-code
   "jump-off 2026Q1" and "spliced to E-SAT gap −0.99% @2024Q4". Replace with
   `sprintf('%dQ%d', year(dates(end)), quarter(dates(end)))` and the computed
   `anchor_date` / `ay_anchor`. Also replace the `%.2f/%.2f/...` five-value `cashA/i10A/cpiA`
   print (line 82), which assumes `nNEW == 5`, with a loop or `mat2str`.

### A2 — `i_au` scale (cash/16 → cash/4)

`forecast_currentvintage.m:22` builds `RAW` column 3 as `Tb.au_irate/4`. Per
`prepare_estimation_data.m:61` and guide Gotcha A, `au_irate` **is already** cash/4 and the extra
`/4` was removed on 2026-07-03; the model's `i_au` is quarterly (`CASH = (i_ss + i_au)*4`,
`i_ss = 1.0491` ⇒ 4.20 % ann). This script therefore feeds the replay a cash observable compressed
4×, which mis-attributes `eps_i` at every quarter and is exactly the "cash-rate forecasts hug
neutral" symptom the guide says was fixed elsewhere.

Fix, both legs, with a comment naming the 2026-07-03 change:
- line 22: `Tb.au_irate/4` → `Tb.au_irate`
- line 48: `NEW(:,3) = cashA(:)/16` → `cashA(:)/4`
- delete the now-false trailing comment about "the pipeline's extra /4".

Add a units guard immediately after the merge:
```matlab
i_ss = prm('i_ss');
assert(abs(mean(RAW(~isnan(RAW(:,3)),3)) - i_ss) < 0.6, ...
       'i_au column mean %.4f is far from i_ss %.4f -- scale-class error (cash/4 vs cash/16)', ...
       mean(RAW(~isnan(RAW(:,3)),3)), i_ss);
```
(The demeaning downstream removes the level, but a class error shows up as a 4× compression of the
*deviations*, which the mean check catches before demeaning.) This is the visible cross-class
bridge the CLAUDE.md units convention demands.

### Item A acceptance checks

- **AC-A1** `size(RAW,1) == 133`, `dates(end) == 2026Q1`, `numel(unique(dates)) == 133` — printed.
- **AC-A2** the merge report prints `anchor_date = 2024Q4`, `ay_anchor = −0.5678`,
  `ham_anchor = gq(2024,4)`, and the spliced 2026Q1 gap; none of these appear as literals in the source.
- **AC-A3** the overlap assert passes on cash and 10y for 2025Q1–Q4 (it will: `dataset.csv` already
  carries 3.9867/3.7167/3.600). Deliberately break one value in a scratch copy to confirm the assert
  fires, then discard the scratch copy. (Falsification test — repo doctrine: an assert that has never
  fired is not known to work.)
- **AC-A4** `i_au` mean guard passes; the regenerated `forecast_currentvintage.txt` cash-rate path at
  T+1 is within ~1 pp of the 2026Q1 actual (3.80 % ann), not hugging 4.20 %. Record before/after.
- **AC-A5** the report text prints a computed jump-off quarter and anchor; `grep -n "2024Q4\|2026Q1\|0\.99" dynare/forecast_currentvintage.m`
  returns only comments, not live format strings.

---

## 3. Item B — migrate both publishers to the 11-observable production map

Only after Item A is green. `dynare/forecast_backtest_mh.m:36–52` is the reference implementation;
mirror it exactly rather than inventing a second idiom.

### B.0 Shared decision — the published URATE convention

Verifier correction 6 left this open. **Ruling for this plan:** publish the data-consistent object.

```
URATE(h) = NAIRU_bar_path(h) + u_meas_rep(h)          % pp, both legs pp
```

- `u_meas_rep` is the controlled observable, so at the jump-off `URATE(T)` reproduces the ABS
  rate **exactly** (to replay tolerance) — that is the strongest possible acceptance check and it
  needs no magic number.
- `NAIRU_bar_path` = `nairu_bar.mat` read at the jump-off quarter, then **flat-extrapolated** at
  its last valid value across the forecast horizon. Flat is chosen because the model's own NAIRU is
  near-random-walk (`rho_ustar = 0.97`); the measured recent drift is **−0.134 pp/yr** so a 12-quarter
  flat hold could understate the level by up to ~0.4 pp if that drift persisted. **Print that
  sentence with the measured number in the report** — do not bury it.
- The old convention (`u_star_ss + 100*u_gap`, constant 4.5) is retained as a **diagnostic line
  only**, labelled "legacy convention (free-drifting u_gap; published through 2026-07-25)", so the
  discontinuity against archived rounds is visible rather than mysterious. The committed round
  published **−6.06 %** under it; that number is the exhibit.
- Also print `max|u_star_gap|` over the horizon in the audit: the model's own NAIRU movement is
  being dropped by this convention, and a non-trivial value must be visible, not silent.

Scenario/baseline **deltas** change too (Δ`u_meas_rep` vs 100·Δ`u_gap` differ by the participation
wedge `50·Δlfp_gap`). State this once in the report header.

### B.1 `dynare/run_forecast.m`

| Line(s) at HEAD | Change |
|---|---|
| 11 | `CFG.cal_fac=0.55` → **delete** (see Item C). Add `CFG.shock_scale='replay'; CFG.cal_mode='derived'; CFG.legacy_ab=true;` |
| 26–27 | inline 10-row `map={...}` → `map = forecast_obsmap('production');` (3-column, drop-in: the existing literal is exactly `legacy10`) |
| 28 | after `B=R(oi,ci);` insert the two asserts from `forecast_backtest_mh.m:41–43`: `assert(abs(R(row('u_meas_rep'),col('eps_n_nm')))>1e-6, ...)` and `assert(rcond(B)>1e-7, ...)` |
| 29 | after `D=load('estimation_data.mat');` insert `assert(isfield(D,'u_meas_rep'), 'estimation_data.mat lacks u_meas_rep -- run data/build_u_meas_rep_observable.m first');` |
| 34 | replay loop: add `UV=zeros(ne,Tn);` before and `UV(:,t)=uv;` inside. `UV` is needed by Item C. (Do not refactor into `replay_loop` — that local lives in `forecast_backtest_mh.m`; duplicating four lines is cheaper than a new shared file whose only consumer is one loop.) |
| 36 | add `rUM=row('u_meas_rep');`. Keep `rU=row('u_gap')` for the diagnostic line. |
| 40 | `URATE=@(Y)u_ss+Y(rU,:)*100;` → `URATE=@(Y) nb_path + Y(rUM,:);` and add `URATE_LEG=@(Y)u_ss+Y(rU,:)*100;` |
| 56, 60 | fan: `UR(m,·)=u_ss+y(rU)*100` → `nb_path(h) + y(rUM)` |
| 71–72 | header: "10 obs" → 11; anchors line: report `NAIRU_bar(T)` (4.1920) alongside `u_star_ss` (4.5) and label which one the URATE column uses |
| 85–87 | audit `fitp` loop already generalises over `no`; change the text to "11 obs" |
| 89 | **delete** the stale `forecast_backtest.txt` "19/24" line; replace with the SUMMARY line read from the current OOS artefact (Item C.2 gives the reader) |

New audit lines to add (acceptance evidence, printed to `forecast_round.txt`):
```matlab
p('  URATE(T) = %.4f pp  (ABS 6202 actual at jump-off = %.4f; residual %.2e)', ...
  URATE(Yb)(1), nb_path(1)+D2(end,end), abs(URATE(Yb)(1)-(nb_path(1)+D2(end,end))));
p('  legacy convention URATE(T) = %.4f pp (u_star_ss + 100*u_gap; published through 2026-07-25)', URATE_LEG(Yb)(1));
r = corr(YPu_gap(:)*100, D2(end,:).');   % A6: live u_gap vs the measured observable
p('  corr(100*u_gap, u_meas_rep) over the replay = %.3f  [A6 threshold 0.90]', r);
p('  max|u_star_gap| over the horizon = %.4f (model NAIRU movement dropped by the URATE convention)', ...);
p('  NAIRU_bar flat-extrapolated from %s at %.4f pp; measured recent drift %.3f pp/yr.', ...);
```
(`YPu_gap` requires storing the `u_gap` row of the replay path — one extra line in the loop.)

`nb_path` construction (put it right after `D2` is built):
```matlab
NB = load('nairu_bar.mat'); ME = load('estimation_meta.mat');
d_end = ME.meta.sample_start + calquarters(Tn-1);
assert(d_end == ME.meta.sample_end, 'estimation_meta sample is internally inconsistent');
k = find(year(NB.ud)==year(d_end) & quarter(NB.ud)==quarter(d_end), 1);
assert(~isempty(k) && ~isnan(NB.nairu_bar(k)), 'nairu_bar.mat does not cover the jump-off quarter');
nb_path = repmat(NB.nairu_bar(k), 1, H+1);        % flat extrapolation, see report note
kprev = find(year(NB.ud)==year(d_end-calquarters(5)) & quarter(NB.ud)==quarter(d_end-calquarters(5)), 1);
nb_drift_ppyr = (NB.nairu_bar(k) - NB.nairu_bar(kprev)) / 1.25;   % measured, printed, not hardcoded
```

### B.2 `dynare/forecast_currentvintage.m`

This script does **not** use a 3-column map — it carries a 2-column 9-row map plus a separate `fr`
scale vector and an `ok9=1:9` hack. `forecast_obsmap('production')` is not drop-in (verifier §5.2).
Restructure as follows:

1. `map = forecast_obsmap('production'); no = size(map,1);` and build `names` from `map(:,1)` rather
   than the hand-written cell array at line 24.
2. `RAW` gains column 10 (`dy_bar_gap`, all-NaN as today) **and** column 11 (`u_meas_rep`). Delete
   the `fr` literal at line 56 and use `map{k,3}` as the scale flag — one source of truth.
3. Delete `ok9`. The ragged-edge availability rule becomes generic:
   `av = find(~isnan(OBS(t,:)));` over all 11 columns. `dy_bar_gap`'s all-NaN column self-excludes,
   which is exactly what `ok9` was hand-coding.
4. Build the u column **from `get_series` + `nairu_bar.mat`, over the whole panel** (in-sample and
   the new quarters alike). No extrapolation is needed: `A84423050A` and the trend both cover 2026Q1
   [stated, measured §1].
   ```matlab
   [ud_s, uv_s] = get_series('A84423050A');   NB = load('nairu_bar.mat');
   ucol = nan(numel(dates),1);
   for t = 1:numel(dates)
       m = find(year(ud_s)==year(dates(t)) & quarter(ud_s)==quarter(dates(t)), 1);
       g = find(year(NB.ud)==year(dates(t)) & quarter(NB.ud)==quarter(dates(t)), 1);
       if ~isempty(m) && ~isempty(g) && ~isnan(uv_s(m)) && ~isnan(NB.nairu_bar(g))
           ucol(t) = uv_s(m) - NB.nairu_bar(g);
       end
   end
   assert(~isnan(ucol(end)), 'u observable missing at the jump-off quarter %s', datestr(dates(end)));
   ```
   If a future vintage puts `A84423050A` ahead of the trend, flat-extrapolate the **last valid**
   trend value and `warning()` with the measured drift — never silently.
5. **Do not demean the u column.** The other ten are demeaned by this panel's common-sample mean
   (line 55); `u_meas_rep` is already a gap around a slow trend (measured in-sample mean +0.019 pp)
   and `estimation_data.mat` stores it undemeaned — mirror that convention exactly. Implement as an
   explicit exclusion with a comment, plus `assert(abs(mean(ucol,'omitnan')) < 0.5, ...)`.
   Also exclude column 11 from the `common` mask (it is fully observed and would not bind, but the
   mask must be stated over columns 1:9 as today, not `1:end`).
6. Add the same two invertibility asserts as B.1 after `B` is formed. Note this script inverts a
   **submatrix** `R(oi(av), ci(av))` each quarter; assert on the full `B` once, and add
   `assert(rcond(R(oi(av),ci(av))) > 1e-9)` inside the loop (subset conditioning can be worse).
7. `URATE` at line 72 → the B.0 convention. Same `nb_path` construction, keyed on `dates(end)`.
8. Header comment: move unemployment into the "authoritative, pulled" list with its provenance
   (ABS 6202 `A84423050A` via `get_series`, HP(1e5) trend from `nairu_bar.mat`), and record that
   `dln_c`/`dln_ib` are imputed from **2023Q4** onward (their source columns end 2023Q3 —
   measured §1; the current header understates this).

### Item B acceptance checks

- **AC-B1 (A1 exactness)** both scripts print `max|jump-off fit residual|` over **11** observables
  ≤ 1e-10. Current 10-obs value in `forecast_round.txt` is 9.99e-16; expect the same order.
- **AC-B2 (A5 re-specified)** `run_forecast.m`: `|URATE(T) − (nairu_bar(2026Q1) + u_meas_rep(2026Q1))| < 1e-8`
  **and** `|URATE(T) − 4.1757| < 1e-3`, where 4.1757 is *computed* from `get_series` in the same run,
  not typed in. `forecast_currentvintage.m`: same check against its own jump-off quarter.
- **AC-B3 (A5 state sanity)** `max|state|` at the jump-off grows by ≤ 25 % vs the `legacy10` run on
  the identical panel. Run both once (`forecast_obsmap('legacy10')` behind `CFG.legacy_ab`) and print
  the pair. Reference: the verifier measured 115.6 → 114.6 (ratio 0.992) on the eval harness.
- **AC-B4 (A6)** `corr(100·u_gap, u_meas_rep)` over the replay ≥ 0.90 (verifier measured +0.935).
- **AC-B5** The regenerated `forecast_round.txt` no longer contains a negative unemployment rate at
  any horizon in the baseline table. (The committed file publishes −6.06 %.) If it still does, STOP.
- **AC-B6** `grep -n "u_gap" dynare/run_forecast.m dynare/forecast_currentvintage.m` shows `u_gap`
  only in the explicitly-labelled legacy diagnostic line and the correlation check.

---

## 4. Item C — the URATE density fan's innovation scale

Only `run_forecast.m` publishes a fan; `forecast_currentvintage.m` has none. Two hardcoded magic
numbers are in scope: the per-shock scale basis (`sqrt(diag(M_.Sigma_e))`, line 52) and
`CFG.cal_fac = 0.55` (line 11). Both become derived, in-run, with printed provenance.

### C.1 The scale basis — method and derivation

**Method.** The declared `stderr 0.004852` on `eps_n_nm` (`au_pac.mod:4275`) is the residual s.d. of
the *estimated non-market employment equation*. It is the correct object for that purpose and for
`stoch_simul`/`irf_uncertainty_bands`, and this plan does not touch it. It is **not** the correct
object for a residual-replay forecast fan, where `eps_n_nm` is a *control* shock: the innovation the
fan must reproduce is the quarterly surprise the replay actually needs to hit the measured-unemployment
observable. That object is directly observable from the replay itself — it is `UV(col('eps_n_nm'), :)`,
already computed by the jump-off loop.

**Rule (applies uniformly, so no shock is special-cased):**
```
sd_draw(k) = std( UV(k, :) )                for every k in ci   (the controlled shocks)
sd_draw(k) = sqrt( M_.Sigma_e(k,k) )        otherwise
```
Implement as a new helper **`dynare/forecast_shock_scale.m`**:
```matlab
function [sd, prov] = forecast_shock_scale(mode, UV, ci, M_)
%FORECAST_SHOCK_SCALE  Per-shock innovation scale for the residual-replay density fan.
% mode 'replay'   (production): controlled shocks take their REPLAY-IMPLIED sample s.d.;
%                 uncontrolled shocks keep the .mod shocks-block stderr.
% mode 'declared' (legacy/A-B only): every shock takes the .mod shocks-block stderr.
% Rationale: for a control shock the replay-implied innovation IS the forecast-relevant
% surprise; the shocks-block stderr is an equation-residual s.d. and is 19x too small for
% eps_n_nm (S2_results.md S1). NO .mod edit -- this is a forecast-device choice, not a
% model parameter change.
    sd_dec = sqrt(diag(M_.Sigma_e));
    assert(size(UV,2) >= 40, 'replay too short (%d obs) to estimate innovation scales', size(UV,2));
    switch mode
        case 'declared', sd = sd_dec;
        case 'replay',   sd = sd_dec; sd(ci) = std(UV(ci,:), 0, 2);
        otherwise, error('forecast_shock_scale:bad_mode', 'mode must be replay|declared');
    end
    assert(all(sd(ci) > 0), 'a controlled shock has zero replay-implied innovation scale');
    prov = struct('name', {M_.exo_names(ci)}, 'declared', sd_dec(ci), 'replay', std(UV(ci,:),0,2), ...
                  'ratio', std(UV(ci,:),0,2)./sd_dec(ci));
end
```
`run_forecast.m` prints `prov` as an 11-row table in the report and **flags every row with
`ratio > 3` or `ratio < 1/3`** as "declared stderr is not the forecast-innovation scale for this
shock". The `eps_n_nm` row is expected to read ~19× [stated: `std(UV(eps_n_nm,:)) = 0.0926` vs
0.004852 = 19.1×, measured by the design verifier and reproduced in `forecast_backtest_mh.m`'s
sensitivity block]. The other ten ratios are **unmeasured** — the coder must report them, and if any
exceeds 3× that is a finding for the completion note, not something to absorb silently.

Nothing is hardcoded: the scale is recomputed from the replay every run, so a panel refresh or a
parameter promotion moves it automatically.

### C.2 The calibration factor — from magic 0.55 to derived

`CFG.cal_fac = 0.55` is an undocumented, uncheckable constant sourced from `forecast_backtest.m`, a
legacy 10-obs script whose output artefact is itself stale (`run_forecast.m:89`'s "19/24"). Once the
scale basis changes, 0.55 is invalid by construction. Replace it with a closed-form derivation
against the current, tracked OOS evaluation.

**Why closed form works.** Every reported series (GDP growth, CPI, URATE, cash, and the calibration
variables) is a *linear* function of the state path, and the state path is linear in the drawn
shocks. So the ensemble deviation from the deterministic baseline scales **exactly** linearly in a
scalar `c`. Therefore:
```
sd_fan(v, h; c) = c · sd_fan_raw(v, h)          where sd_fan_raw is measured at c = 1
c(v, h)         = RMSE_oos(v, h) / sd_fan_raw(v, h)
c               = median over the calibration set
```
**Calibration set:** the four legacy evaluated variables × h ∈ {1,2,4,8}, full-sample split
(`pi_au`, `yhat_au`, `i_au`, `dln_c`) — the same variables `cal_fac` always implicitly targeted, so
the published GDP/CPI/cash fans stay on a continuous basis. `u_meas_rep`'s own implied `c_u` is
computed and **printed separately as a diagnostic**, never folded into the median: allowing the
unemployment column (RMSE 2.38 pp at h=1, m/RW 6.08) to move the scalar would let a known model
failure widen the CPI and cash fans.

Work in **model units** on both sides so no annualisation bookkeeping enters the ratio.

**Getting `RMSE_oos` without regexping prose.** Add a machine-readable emitter to
`dynare/forecast_backtest_mh.m` (append-only; do not alter any existing line):
```matlab
fc = fopen('results_forecast_eval_mh.csv','w');
fprintf(fc,'# mode=production,nobs=%d,origins=%d,rho_af=%.2f,generated=%s\n', Tn, numel(t0set), rho_af, datestr(now,31));
fprintf(fc,'var,h,split,N,rmse_model_units,dsc,rmse_display,m_rw,m_ar1\n');
for j=1:nv, for h=Hset, for s=1:2
    fprintf(fc,'%s,%d,%s,%d,%.10g,%g,%.10g,%.6g,%.6g\n', vars{j}, h, snm{s}, CNT(j,h,s), ...
        RM(j,h,s), dsc(j), RM(j,h,s)*dsc(j), RM(j,h,s)/max(RR(j,h,s),1e-12), RM(j,h,s)/max(RA(j,h,s),1e-12));
end, end, end
fclose(fc);
```
Then **`dynare/read_oos_rmse.m`** (new) loads it and self-asserts:
```matlab
function R = read_oos_rmse(path, expect_nobs)
% Reads results_forecast_eval_mh.csv. HARD-FAILS on a stale or wrong-mode artefact rather than
% letting a forecast round calibrate itself against a superseded evaluation.
%   R.rmse(var,h,split) in MODEL units; R.hdr carries the provenance line.
    assert(isfile(path), ['%s not found -- run  matlab -sd dynare -batch "forecast_backtest_mh"  first ' ...
           '(the fan calibration is derived from it; there is no fallback constant).'], path);
    ... parse header ...
    assert(strcmp(hdr.mode,'production'), 'OOS artefact is mode=%s, not the 11-observable production mode', hdr.mode);
    assert(hdr.nobs == expect_nobs, 'OOS artefact was built on a %d-obs panel; this round uses %d -- regenerate it', hdr.nobs, expect_nobs);
end
```
This is the self-asserting-supersession pattern the repo doctrine requires: the calibration cannot
silently decouple from the evaluation it is derived from.

**In `run_forecast.m`:** replace lines 51–63 with
1. draw `Z = randn(ne, H, N)` **once** under `rng(20260628)`;
2. simulate the ensemble twice — basis `'replay'` and basis `'declared'` — reusing the same `Z`
   (a *paired* A/B: the width ratio is then attributable to the basis alone, with zero Monte-Carlo
   noise between arms);
3. store, for each arm, `Xdet` (the deterministic baseline) and `DEV = X − Xdet` for the published
   variables **plus** `pi_au`, `yhat_au`, `i_au`, `dln_c` in model units;
4. `c = median(RMSE_oos ./ std(DEV_replay))` over the 16 calibration cells; print all 16 values, the
   median, and the IQR;
5. report the production fan at `Xdet + c·DEV_replay`;
6. report the legacy fan at `Xdet + 0.55·DEV_declared` in the comparison block **only** — 0.55 there
   is a historical constant being *reproduced*, so label it as such (`CFG.legacy_cal_fac_archived = 0.55; % HISTORICAL, reproduced for the A/B only -- not used in production`).

### C.3 Before/after demonstration (mandatory report block)

`forecast_round.txt` gains, for one deprecation cycle:

```
===== (3b) FAN CALIBRATION AND THE 2026-07-26 URATE CORRECTION =====
shock scale basis: replay-implied for the 11 controlled shocks, .mod stderr otherwise.
  shock        declared    replay      ratio
  eps_n_nm     0.004852    0.0926      19.1x   <-- FLAG
  ... (10 more rows) ...
calibration c (median over 4 legacy vars x h=1,2,4,8) = <derived>   [IQR <lo>-<hi>]
  per-cell c: <16 values>
  u_meas_rep implied c (diagnostic, NOT in the median) = <value>

URATE 80% fan width (P90-P10, pp), paired draws, same Z:
  horizon ->               |   T+1   T+2   T+4   T+6   T+8  T+12
  LEGACY (declared, c=0.55)|  ....  ....  ....  ....  ....  ....
  NEW    (replay,  c=derived)| ....  ....  ....  ....  ....  ....
  ratio NEW/LEGACY         |  ....  ....  ....  ....  ....  ....
  implied by realised OOS  |  6.10   n/a  <..>   n/a  <..>   n/a   (= 2 x 1.2816 x RMSE_oos)
```
The last row is the external yardstick: `2 × 1.2816 × RMSE_oos(u_meas_rep, h)` = the 80% interval a
correctly-scaled fan should have, computed from `results_forecast_eval_mh.csv`
(2.3817 / 4.7687 / 4.9311 / 1.1020 pp at h = 1/2/4/8 ⇒ 6.10 / 12.22 / 12.64 / 2.82 pp).

**Expected [inferred, to be measured]:** the legacy arm lands near the committed
0.45 / 0.55 / 0.82 / 1.04 pp (h = 1/2/4/8) — i.e. **~13× narrower than the realised error** at h=1 —
and the new arm lands within a factor of ~1.5 of the OOS row. If the new arm does **not** move toward
the OOS row, the diagnosis in §C.1 is wrong and the coder must stop and report rather than shipping.

Publishing an unemployment fan several pp wide at h=1 is uncomfortable and **correct**: it is the
honest publication of the finding already in the register (§5.12 / `S2_results.md` §1) that the
employment block cannot reconcile ABS unemployment with the other ten observables. The report must
say so in one sentence, with a pointer, next to the fan.

### Item C acceptance checks

- **AC-C1** `grep -n "0\.55\|cal_fac" dynare/run_forecast.m` returns only the archived-legacy constant
  with its "HISTORICAL / A-B only" comment. No other numeric calibration literal exists in the file.
- **AC-C2** the provenance table prints all 11 controlled shocks with declared/replay/ratio;
  `eps_n_nm` reads ≈19× and is flagged.
- **AC-C3** the paired width table is present; `ratio NEW/LEGACY` at h=1 is reported and is > 5.
- **AC-C4** `|c_derived − c_reported_in_file| == 0` — i.e. the number in the header is the number
  used (trivial but it is exactly the class of bug that broke `irf_uncertainty_bands`, register §5.3).
- **AC-C5** deleting `dynare/results_forecast_eval_mh.csv` makes `run_forecast.m` **fail loudly**
  with the "run forecast_backtest_mh first" message. Test it, restore the file. No silent fallback
  constant may exist.
- **AC-C6** `git diff --stat dynare/results_forecast_eval_mh.txt` is **empty** after re-running
  `forecast_backtest_mh.m` with the CSV emitter added. If it is not empty, STOP and report: the
  panel or the model has drifted since 2026-07-25 and that is a bigger finding than this task.
- **AC-C7** paired-draw discipline: assert in code that both arms consumed the identical `Z`
  (e.g. compare a checksum of `Z` before each arm).

---

## 5. `.mod` verdict

**No `.mod` change is required, and none may be made.** Re-verified this pass:
`u_meas_rep` (`:299`, `:2758`, `:3617`), `eps_n_nm` (`:1716`, `stderr` `:4275`) and `u_star_ss`
(`:1190`) all exist at HEAD; the publishers build their maps in MATLAB from
`M_.endo_names`/`M_.exo_names`; the `.mod` `varobs` statement is estimation-only and unread by
these scripts. Items A, B and C are all script-side. **The gate battery is therefore NOT
triggered** (no BK re-check, no Tier-3, no `check_gn_residuals`, no `repin_irf`, no C21, no
`irf_uncertainty_bands`).

Item C explicitly does **not** edit `stderr 0.004852`. Changing it would alter `M_.Sigma_e`, hence
`stoch_simul`, the C18 IRF bands and every stochastic diagnostic — a model change requiring the full
battery. The fan fix is a forecast-device scale choice made inside the forecast script, which is why
it is safe. **State this distinction explicitly in the code comment**, or a future reader will
"tidy" it into the `.mod`.

**Escalation trigger (flag, do not execute):** if the coder finds themselves wanting a `.mod` edit —
in particular the S2 design §3.3 fallback, a dedicated *measurement* shock on the `u_meas_rep`
equation so that `eps_n_nm` is no longer forced to 19–39 s.d. — **stop and report**. That is the
structurally correct long-run fix for the 19× problem, it is a `.mod` change, it triggers the full
gate battery on all three regimes, and it needs its own design decision and its own session. This
plan deliberately publishes the defect honestly instead of half-fixing it.

---

## 6. What the user-facing guide must say

`data/FORECASTING_DATA_UPDATE_GUIDE.md`:

1. **§1 preamble** — delete the "`run_forecast.m` and `forecast_currentvintage.m` … are NOT yet
   migrated … flagged for the next agent" paragraph (lines 37–42). Replace with: all four
   production/eval scripts now run `forecast_obsmap('production')` as of 2026-07-26; the eight legacy
   diagnostic scripts remain on the ten-observable map and are still flag-only.
2. **§1 row 11** — add that `forecast_currentvintage.m` reads the u observable directly from
   `get_series('A84423050A')` + `dynare/nairu_bar.mat` (not from `estimation_data.mat`), so a
   current-vintage round needs `build_u_meas_rep_observable.m` to have been run at least once (for
   `nairu_bar.mat`) but does not need the estimation panel refreshed.
3. **New §3 Gotcha E — `i_au` scale in `forecast_currentvintage.m`.** Same text pattern as Gotcha A:
   the script carried the retired cash/16 double-scaling until 2026-07-26; any
   `forecast_currentvintage.txt` produced before that date has a 4×-compressed cash-rate observable
   and a cash path biased toward neutral. Regenerate.
4. **New §3 Gotcha F — the published unemployment level convention changed.** Before 2026-07-26:
   `u_star_ss + 100·u_gap` with a constant 4.5 pp NAIRU and a free-drifting `u_gap` — which
   published a **negative unemployment rate (−6.06 % at T+1)** in the 2026-07-11 round. After:
   `NAIRU_bar(T) + u_meas_rep`, anchored on ABS 6202 and exact at the jump-off. Archived rounds are
   not comparable; the scenario *deltas* also change by the participation wedge. The NAIRU trend is
   held flat over the forecast horizon (measured recent drift −0.134 pp/yr).
5. **New §3 Gotcha G — the vintage block in `forecast_currentvintage.m` is date-keyed now.** Extending
   the forecast means editing `NEW_START` and the `cashA/i10A/cpiA` vectors; the script merges by
   date and **hard-fails** if the hand-entered cash or 10y disagrees with `dataset.csv` where they
   overlap. That assert is the staleness guard — do not relax it, refresh the block.
6. **New subsection under §4 (or a "Forecast mode 1b: the density fan" block)** — how the fan is
   scaled and calibrated: controlled shocks draw at their replay-implied s.d.; the single
   calibration scalar is derived per-run from `results_forecast_eval_mh.csv` against the four legacy
   evaluated variables; the URATE fan is now several pp wide at short horizons and that is the honest
   consequence of the 19× `eps_n_nm` finding (pointer to register §5.12 and
   `research/model_build/ll_production/stages012_2026-07-25/S2_results.md`). State plainly: **do not read the URATE fan as a
   statement that the model forecasts unemployment well — it loses to a random walk by 5–8× RMSE.**
7. **§4 step 3** — add `build_u_meas_rep_observable.m` to the rebuild sequence, and add step 3b:
   `matlab -sd dynare -batch "forecast_backtest_mh"` must be run after any panel refresh, because
   `run_forecast.m` now derives its fan calibration from that artefact and will refuse to run
   against a stale one.
8. **§4 worked example** — it still says "read `forecast_currentvintage.m` as the template"; keep,
   but note the merge semantics (overwrite-on-overlap, append-on-new, splice anchored at the last
   pre-block quarter).
9. **§1 STATUS box (lines 11–24)** — it is dated 2026-06-29 and says "all 10 observables". Retitle to
   eleven and add a line for `u_meas_rep`.

`"research/open project issues.md"`: move the §1 item "Forecast publishers still on the old u_gap"
into §5 (Closed) as a new numbered subsection, recording (i) the two pre-existing bugs found and
fixed (splice + cash/16), (ii) the URATE convention change with the −6.06 % exhibit, (iii) the fan
correction with the measured before/after widths, (iv) that no `.mod` was touched and no gate ran,
and (v) the escalation trigger left open (measurement shock on `u_meas_rep`). Add a **new §1 open
item** for that escalation so it is not lost. Do not renumber existing items.

`documentation/` — check and update if they quote the ten-observable production mode or the old
URATE convention: `documentation/rdp/appendix/G_oos.tex` (should already be current from §5.12; verify
it does not say the publishers are unmigrated) and any `documentation/paper_sections/` text found by
`grep -rn "ten observables\|10 observables\|u_star_ss + 100" documentation/`.

---

## 7. Execution order and commands

MATLAB is not on `PATH`. Never run two Dynare compiles concurrently. Use `run_in_background` +
log polling for anything over ~5 min.

```bash
M=/Applications/MATLAB_R2026a.app/bin/matlab
cd /Users/davidstephan/Documents/AUSPAC
```

1. **Item A** (edit `forecast_currentvintage.m` only) →
   `$M -sd dynare -batch "forecast_currentvintage"` → check AC-A1..A5. ~3–5 min (one compile).
2. **Falsification test for the overlap assert** (AC-A3) on a scratch copy under the scratchpad; delete it.
3. **Item C.2 emitter**: append the CSV writer to `forecast_backtest_mh.m` →
   `$M -sd dynare -batch "forecast_backtest_mh"` (~4–6 min) → **AC-C6** `git diff --stat dynare/results_forecast_eval_mh.txt` must be empty.
4. **`read_oos_rmse.m`** + **`forecast_shock_scale.m`** (new files, no run).
5. **Item B.1 + Item C** in `run_forecast.m` → `$M -sd dynare -batch "run_forecast"` → AC-B1..B6, AC-C1..C5, C7.
6. **Item B.2** in `forecast_currentvintage.m` → re-run → AC-B1, AC-B2.
7. **AC-C5** delete-the-CSV test, restore.
8. Docs (§6). No MATLAB.
9. **Final sweep:** `git status --short` (expect: modified `dynare/run_forecast.m`,
   `dynare/forecast_currentvintage.m`, `dynare/forecast_backtest_mh.m`,
   `data/FORECASTING_DATA_UPDATE_GUIDE.md`, `"research/open project issues.md"`, docs;
   new untracked `dynare/forecast_shock_scale.m`, `dynare/read_oos_rmse.m`,
   `dynare/results_forecast_eval_mh.csv`); **`git diff --stat dynare/au_pac.mod` must be empty**;
   `git diff dynare/results_forecast_eval_mh.txt` must be empty. Leave the tree dirty.
10. Write a completion note with every acceptance value filled in (not "PASS" — the numbers).

---

## 8. Acceptance matrix (one line per check, all must be filled with a measured value)

| ID | Check | Target |
|---|---|---|
| A1 | panel rows / last date / duplicate dates | 133 / 2026Q1 / 0 |
| A2 | anchor date, `ay_anchor`, `ham_anchor` printed and derived | 2024Q4, −0.5678, computed |
| A3 | overlap assert fires on a deliberately corrupted cash value | assert raised |
| A4 | `i_au` mean vs `i_ss`; cash T+1 before/after | within 0.6; report both |
| A5 | no live literal "2024Q4"/"2026Q1"/"0.99" in format strings | grep clean |
| B1 | 11-obs jump-off fit residual, both scripts | ≤ 1e-10 |
| B2 | `URATE(T)` vs computed ABS rate | ≤ 1e-3 (and ≤1e-8 vs the internal identity) |
| B3 | `max|state|` production / legacy10 | ratio ≤ 1.25 |
| B4 | `corr(100·u_gap, u_meas_rep)` | ≥ 0.90 |
| B5 | negative URATE anywhere in the baseline table | none |
| B6 | `u_gap` appears only in labelled diagnostics | grep clean |
| C1 | no unlabelled calibration literal in `run_forecast.m` | grep clean |
| C2 | 11-row shock-scale provenance table; `eps_n_nm` ratio | ≈19×, flagged |
| C3 | URATE fan width NEW/LEGACY at h=1 (paired draws) | > 5 (report all horizons) |
| C4 | header `c` == `c` used | exact |
| C5 | missing CSV → loud failure | error raised |
| C6 | `results_forecast_eval_mh.txt` byte-identical after re-run | empty diff |
| C7 | both fan arms consumed identical `Z` | checksum equal |
| M | `git diff --stat dynare/au_pac.mod` | empty |

---

## 9. Risks, and what would change this plan

- **AC-C6 fails** (the tracked results file does not reproduce). Then the panel or the model has
  drifted since 2026-07-25 and *every* number in §1 is suspect. Stop; report; do not proceed to
  Item C's calibration, which would then be derived from an unreproducible artefact.
- **The derived `c` is wildly different from 0.55** (say < 0.2 or > 3). That is informative, not a
  bug: it means the replay-scale basis changed the raw fan width materially for the legacy variables
  too. Report the 16 per-cell values and the IQR; if the IQR spans more than a factor of 3 the single
  scalar is a poor summary and that fact belongs in the completion note (a per-variable calibration
  vector is the obvious successor design, deliberately out of scope here).
- **The new URATE fan does not approach the OOS-implied width.** Then §C.1's diagnosis is incomplete
  — other shocks loading on `u_meas_rep` (`eps_lfp` at +100, `eps_ustar` at −0.08) may dominate.
  Report the variance decomposition of the h=1 URATE fan by shock rather than adjusting anything.
- **`get_series('A84423050A')` or `nairu_bar.mat` does not cover a required quarter** on a future
  vintage. The plan's rule is: flat-extrapolate the last valid trend value, `warning()` with the
  measured drift, and print it in the report. Never silent.
- **Not addressed here, deliberately:** the eight legacy diagnostic scripts (still ten-observable, not
  even header-flagged — S2_results §6 shows the flagging was never done; worth a one-line item in the
  register); `eps_n_nm`'s "Private demand" shock-group membership (`.mod:4391`,
  `run_ops_layer.m:50`), which now labels measured-unemployment surprises as private-demand shocks in
  every OPS decomposition; `research/blocks/industry/INDUSTRY_BACKTEST_C6_NOTE.md`'s now mixed-vintage cross-check;
  and the `.mod` measurement-shock escalation (§5). Each should be an explicit register line, not a
  silent omission.
- **Out of scope, permanently:** HILDA / household / loan-level microdata (scope ruling 2026-07-26).

---

## 10. Evidence-class summary

- **[stated]** everything in §1 (measured this session at HEAD `8e07247`), the file/line references,
  the tracked/untracked status, the `.mod` object locations, and the §5.12 / `S2_results.md` numbers
  quoted with attribution.
- **[inferred]** the projected post-fix fan widths and the "~13–14× too narrow in coverage terms"
  figure — these are arithmetic on measured inputs, but the post-fix fan itself has not been run;
  the coder must measure and report, and the plan says explicitly what to do if the projection fails.
- **[assumed-absent]** no per-origin real-time ABS vintages exist (unchanged limitation); no generator
  exists for the RDP OOS tables (house practice is hand-update); no fan-coverage/PIT test exists
  anywhere in the repo — the calibration is a width match against realised RMSE, not a coverage test,
  and the guide must not overclaim it as one.
