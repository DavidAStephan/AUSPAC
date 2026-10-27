# AU-PAC Forecasting-Vintage Update Guide

> ⚠ **ARCHIVED MODEL'S WORKFLOW (banner added 2026-10-27, row RV0.3, register §1.-1049).** Everything below drives the frozen ll
> reference in `archive/` (`run_forecast`, `forecast_currentvintage`, `forecast_optcontrol`), which production no longer runs (CLAUDE.md).
> The production forecasting mode is `auspac/FORECASTING_MODE.md`; the quarterly vintage update is `auspac/QUARTERLY_UPDATE_PROCEDURE.md`.
> The per-series sourcing notes (where each observable comes from, its transform and its gotchas) remain a useful reference.

**Purpose.** The single go-to for refreshing the **forecast inputs** to a new quarter. Documents every
forecast observable, its file/column, *exactly* where the data comes from (with the source that actually
works as of 2026-06-28), the transform, the known gotchas, and the update → rebuild → forecast workflow.

For the dd model's inputs see the GENERATED [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md) (`make_data_dictionary.py`, row DB7.5); the 2026-06-22 118-series audit snapshot is `research/audits_reviews/DATA_DICTIONARY_2026-06-22_snapshot.md`. The legacy
[`../archive/au_pac_model_data_README.md`](../archive/au_pac_model_data_README.md) documents the original
FRED layer (now stale/blocked — superseded by this guide for the forecast inputs).

> **STATUS (2026-07-26) — legacy-vs-measured audit of all 11 observables:**
> - **`dln_c`, `dln_ib`: RE-POINTED ✅** — `prepare_estimation_data.m` now reads the **measured ABS** series
>   production already uses (consumption = ABS 5206 `A2304081W` col 87; non-dwelling investment =
>   `nonmining_investment_quarterly_cvm.csv`), *off* the stale FRED `au_consumption` and the SYNTHETIC
>   0.70×total-GFCF split. Effect: no synthetic/stale data in these two, and the common sample advanced
>   **2023Q3 → 2024Q4**.
> - **`pi_w`: STILL SYNTHETIC ⚠ (in production too).** The wage observable is a synthetic ULC proxy
>   (CPI × employment), and `estimate_wage_phillips.m` reads `pi_w` from `estimation_data.mat` — so the
>   wage Phillips was *estimated* on it. Fixing it = re-point to ABS 6345 WPI (available to 2026Q1) **and
>   re-estimate the wage Phillips** (a model change, not a builder-only fix). Not done.
> - **`pi_au`, `i_10y`: real but legacy FRED** (`AUSCPIALLQINMEI`, `IRLTLT01AUQ156N`); ABS 6401 / RBA F2.1
>   are current alternatives — modernise-optional, not synthetic.
> - **`au_ygap`, `us_ygap`, `dy_bar_gap`: constructed filters** (HP/CBO on GDP) — not raw downloads by design.
> - **`i_au`: real RBA** (cash rate); the `forecast_currentvintage.m` ÷4 double-scaling (cash/16) that this
>   line used to flag was **FIXED 2026-07-26** (Gotcha E) — `i_au` is cash/4 everywhere now. **`us_*`: FRED**
>   (no ABS alt).
> - **`u_meas_rep`: measured ✅ (2026-07-25/26)** — ABS 6202 `A84423050A` minus a full-history HP(1e5)
>   NAIRU trend; the 11th observable, controlling `eps_n_nm`. See §1 row 11 and Gotcha F.

---

## 1. The eleven forecast observables (production map)

**UPDATED 2026-07-25 (S2, register item 4.7): the observable count moved from ten to eleven.**
Measured unemployment (`u_meas_rep`) joined the set so that the residual-replay jump-off — and
therefore the production forecast — is disciplined by ABS unemployment data instead of leaving
the model's live unemployment state to free-drift. The canonical map now lives in
`archive/forecast/forecast_obsmap.m` (`forecast_obsmap('production')` returns all eleven rows;
`forecast_obsmap('legacy10')` reproduces the pre-2026-07-25 ten-row mode for one deprecation
cycle, same-session A/B use only — see `research/model_build/ll_production/stages012_2026-07-25/S2_design_u_gap_oos.md`
and `S2_results.md`). **UPDATED 2026-07-26 (P1 publisher-fix plan):** all four production/eval
scripts now run `forecast_obsmap('production')` — `archive/forecast/forecast_backtest_mh.m` and
`archive/forecast/D26_oos_harness.m` were migrated 2026-07-25; `run_forecast.m` and
`archive/forecast/forecast_currentvintage.m` were migrated 2026-07-26, which also repaired an unrelated
pre-existing splice bug and a cash/16 scale bug in `forecast_currentvintage.m` (Gotchas E and G)
as a precondition. The eight other legacy diagnostic scripts still keep their ten-observable
maps (flag-only, not re-run).

These are the series the (migrated) forecast harnesses need. The original ten are built by
`data/prepare_estimation_data.m` into `archive/estimation_data.mat`; the eleventh
(`u_meas_rep`) is appended **non-destructively** by the companion script
`data/build_u_meas_rep_observable.m`. Re-running `prepare_estimation_data.m` rolls the on-disk
132-obs/2026Q1 panel back to 127 obs/2024Q4 — **not** because `dataset.csv` is missing (it is on
disk with 132 rows; that claim was corrected 2026-07-28), but because `dy_bar_gap` from
`data/trend_series.mat` carries only 128 valid obs against 131–132 for every other series.
**To rebuild at the current vintage use MANUAL mode:** `matlab -batch "cd data; build_from_manual"`
(→ 132 obs) then `matlab -batch "run('data/build_u_meas_rep_observable.m')"` (→ 11th observable
plus `nairu_bar.mat`). See that script's header for the append contract and its hard bit-identity
assert on the original ten fields.
Both files are then read by the forecast drivers (`archive/forecast_*.m`, `run_forecast.m`).

| # | Model var | File · column | What it is (units) | Transform in `prepare_estimation_data.m` | Authoritative source (verified 2026-06-28) |
|---|---|---|---|---|---|
| 1 | `yhat_au` | `dataset.csv` · `au_ygap` | AU output gap (%) — **constructed**, not raw | used as-is (already %) | **Filter on real GDP.** Hamilton(2018) or HP on ABS 5206 real GDP (`A2304402X`) or RBA **H1** `GGDPCVGDP`. |
| 2 | `pi_au` | `dataset.csv` · `au_pi` | AU headline CPI inflation (% q/q, **original**) | used as-is | ABS **6401** headline All-groups, q/q % (original). RBA **G1** also carries it. |
| 3 | `i_au` | `dataset.csv` · `au_irate` | RBA cash rate | `i_au = au_irate` (used as-is; double-/4 removed 2026-07-03, see Gotcha A) | RBA **F1.1** `FIRMMCRT` (Cash Rate Target, monthly avg → quarterly avg). **Column convention: `au_irate = cash_rate_annual / 4`.** |
| 4 | `yhat_us` | `dataset.csv` · `us_ygap` | US output gap (%) — **constructed** | used as-is | CBO potential `GDPPOT` vs real GDP `GDPC1` (FRED). ⚠ Gotcha B. |
| 5 | `pi_us` | `dataset.csv` · `us_pi` | US inflation (% q/q) | used as-is | FRED `GDPDEF` (GDP deflator) q/q %, or US CPI. ⚠ Gotcha B. |
| 6 | `pi_w` | `extended_dataset.csv` · `au_pi_w` | AU wage inflation (% q/q) | used as-is | ABS **6345** WPI, Total hourly rates excl. bonuses, all sectors, SA → q/q %. |
| 7 | `dln_c` | `extended_dataset.csv` · `au_consumption` | Real household consumption (level, chain vol, SA) | `dln_c = 100·Δlog(au_consumption)` | ABS **5206** HH final consumption `A2304081W` (production) — *not* the legacy FRED `NAEXKP02` (stale to 2023Q3). |
| 8 | `dln_ib` | `extended_dataset.csv` · `au_gfcf_nondwelling` | Real non-dwelling GFCF (level, chain vol, SA) | `dln_ib = 100·Δlog(au_gfcf_nondwelling)` | ABS **5206** private business investment (total private GFCF ex-dwellings) — *not* the legacy FRED `NAEXKP04 × 0.70` synthetic split. |
| 9 | `i_10y` | `extended_dataset.csv` · `au_i10` | AU 10-year govt bond yield | `i_10y = au_i10 / 4` (annual → quarterly) | RBA **F2.1** Australian Government 10-year bond yield (monthly → quarterly avg). `au_i10` = annual %. |
| 10 | `dy_bar_gap` | `trend_series.mat` · `dlog_ybar` | Trend GDP-growth gap (%) — **constructed**, demeaned | `100·dlog_ybar − mean` | HP/Kalman trend of real GDP via `compute_trend_objects.m`. |
| 11 | `u_meas_rep` | `estimation_data.mat` · `u_meas_rep` (built by `build_u_meas_rep_observable.m`) | AU measured-unemployment gap (pp) — **constructed** (data minus a slow filter) | `u_meas_rep = u_rate − NAIRU_bar`, `NAIRU_bar` = full-history two-sided HP(λ=100,000) trend | ABS **6202** SA unemployment rate `A84423050A` (already in `data/model_data_quarterly.csv` through 2026Q1) via `get_series('A84423050A')` (doctrine-compliant ABS read). Controlling shock: `eps_n_nm`. |

**`forecast_currentvintage.m` reads this column differently from the other three harnesses**
(`run_forecast.m`, `forecast_backtest_mh.m`, `D26_oos_harness.m`, which all read
`estimation_data.mat`'s `u_meas_rep` field): it builds the observable itself, directly from
`get_series('A84423050A')` + `archive/nairu_bar.mat`, over its own self-pulled panel (in-sample
*and* the hand-entered new quarters alike — see Gotcha G). Consequently a current-vintage round
needs `build_u_meas_rep_observable.m` to have been **run at least once** (so that
`archive/nairu_bar.mat` exists), but does **not** need the estimation panel (`estimation_data.mat`)
refreshed first.

**Four of the eleven are CONSTRUCTED, not raw downloads** (`yhat_au`, `yhat_us`, `dy_bar_gap`,
`u_meas_rep`): they are filter outputs (output gaps, trend growth, NAIRU-gap). Updating them
means re-running the filter on the extended GDP/unemployment series, not pasting a downloaded
value. `u_meas_rep` additionally saves its trend object to `archive/nairu_bar.mat` for downstream
forecast scripts. Its controlling shock `eps_n_nm` implies a within-sample innovation standard
deviation roughly 19× the model's declared shocks-block standard error for that shock (see
`S2_results.md`) — a structural finding about the employment block's ability to reconcile ABS
unemployment with the other ten observables, not a bug in the builder.

---

## 2. Authoritative sources that work (verified 2026-06-28)

**RBA statistical-table CSVs are directly downloadable** (FRED's CSV endpoint is 403-blocked to scripts).
These are the reliable AU sources:

| Series | RBA CSV URL | Series ID / column |
|---|---|---|
| Real GDP (chain vol, SA, $m) | `https://www.rba.gov.au/statistics/tables/csv/h1-data.csv` | `GGDPCVGDP` (col 2) |
| Cash rate target | `https://www.rba.gov.au/statistics/tables/csv/f1.1-data.csv` | `FIRMMCRT` |
| 10-year bond yield | `https://www.rba.gov.au/statistics/tables/csv/f2.1-data.csv` | "Australian Government 10 year bond" |
| Headline + trimmed-mean CPI (q/q) | `https://www.rba.gov.au/statistics/tables/csv/g1-data.csv` | headline q/q |

**ABS (the production-policy source for AU):** national accounts 5206 (GDP, consumption, investment),
CPI 6401, WPI 6345 — via the ABS Data API / latest-release Table downloads:
- 5206: `https://www.abs.gov.au/statistics/economy/national-accounts/.../latest-release` (Tables 2, 5, 7)
- 6401 (CPI), 6345 (WPI): the corresponding ABS latest-release pages.

**US (foreign block):** FRED `GDPC1`, `GDPPOT`, `GDPDEF` — the FRED **series web pages** render values, but
the `fredgraph.csv` download is blocked to automated fetches (use a browser / the FRED API with a key).

---

## 3. Known gotchas (read before updating)

- **A — `au_irate` double-scaling (FIXED 2026-07-03).** The column convention is `au_irate =
  cash_rate_annual / 4` (already quarterly), and `prepare_estimation_data.m` used to divide by 4 *again*,
  putting the observable on a cash/16 scale (cash-rate forecasts hugged neutral). The extra `/4` has been
  REMOVED (deep-review M7.6): `i_au = au_irate = cash/4 ≈ i_ss` scale. When extending the data, keep the
  column convention `au_irate_new = cash_annual_new / 4`. Any conditional-forecast path built before
  2026-07-03 conditioned on the compressed rate deviations — regenerate.
- **B — US data + FRED.** The US observables (`us_ygap`, `us_pi`) need FRED; the CSV endpoint is 403 to
  scripts. Pull from the FRED API (key) or paste from the series pages. If a recent US quarter is missing,
  the ragged-edge replay imputes it (model-implied) — fine for a near-term AU forecast, flagged.
- **C — the gaps are filters.** `yhat_au`/`yhat_us`/`dy_bar_gap` are filter outputs. The model was
  estimated on the **E-SAT** output-gap construction; a fresh Hamilton/HP gap is a *methodology seam* — if
  you splice, level-match at the join (see `forecast_currentvintage.m`).
- **D — ragged edges are fine.** Series arrive on different schedules (national accounts lag CPI/rates).
  `forecast_ragged.m` / `forecast_currentvintage.m` control whichever observables are present each quarter
  and impute the rest, so you do **not** need every series current to forecast.
- **E — `i_au` scale in `forecast_currentvintage.m` (FIXED 2026-07-26).** Unlike `dataset.csv`/
  `prepare_estimation_data.m` (fixed 2026-07-03, Gotcha A), `forecast_currentvintage.m`'s own hand-built
  panel carried the retired cash/16 double-scaling until 2026-07-26 (`Tb.au_irate/4` at column-build time,
  `cashA/16` in the hand-entered block) — the pipeline's ÷4 had already been removed, but this script's
  independent panel-construction code had not been updated to match. Any `forecast_currentvintage.txt`
  produced before 2026-07-26 has a 4×-compressed cash-rate observable and a cash path biased toward
  neutral. **Regenerate.**
- **F — the published unemployment level convention changed (2026-07-26).** Before: `u_star_ss +
  100·u_gap` — a constant 4.5pp NAIRU plus the model's free-drifting `u_gap` state, which published a
  **negative unemployment rate** in the operational round (−6.06% at T+1, 2026-07-11 committed
  `forecast_round.txt`). After: `NAIRU_bar(T) + u_meas_rep` — anchored on ABS 6202 and **exact at the
  jump-off** (no free parameter, no magic number). Archived rounds published under the old convention are
  not comparable to new ones; the scenario/baseline *deltas* also change, by the participation wedge
  (`50·Δlfp_gap`). The NAIRU trend is held **flat** over the forecast horizon (measured recent drift
  ≈ −0.13 pp/yr — printed in each round's audit block, not hardcoded). **Known residual issue (not fixed
  by this convention change), and RE-SCOPED 2026-07-26 to the WHOLE unconditional baseline, not just
  URATE:** the deterministic baseline can show economically implausible paths at several horizons under
  the current data vintage this quarter — not only negative unemployment (T+2/T+4: −1.99/−2.03pp), but
  also a 10y yield running 9.52–11.08% annualised, wage growth swinging +7.09 → −9.34%, and the cash
  rate reaching 8.01%. This is a pre-existing "wild baseline" artifact of the add-factor-decay
  projection, present under EITHER URATE convention on the identical replay (measured comparably or
  worse under the legacy convention: legacy min −3.01pp vs new min −2.03pp over the reported URATE
  horizons). `run_forecast.m` now prints a MEASURED top-3 ranking of `|uT(k)|/sd_replay(k)` (the
  terminal add-factor relative to its OWN replay-implied scale) in the WILD-BASELINE FLAG block —
  **this measurement REFUTES the earlier unevidenced claim that the shock was "dominated by
  `eps_w`/`eps_10y`, not `eps_n_nm`"**: the measured ratios this vintage are `eps_n_nm` 1.15x,
  `eps_10y` 1.06x, `eps_w` 0.97x — all close to 1x their own replay-implied s.d., i.e. NONE is an
  outlier terminal draw within its own distribution. The real driver is that the REPLAY-IMPLIED s.d.
  itself is abnormally wide for several controlled shocks this vintage (see the (3b) shock-scale
  provenance table: `eps_10y` 32.5x its declared stderr, `eps_q` 12.9x, `eps_w` 5.0x, `eps_ib_nm`
  3.7x, `eps_n_nm` 19.1x) — a "typical" (≈1x) terminal draw from an already-inflated distribution is
  still large in absolute/declared terms. `eps_10y` and `eps_q` are NOT yet diagnosed: `eps_10y`'s raw
  observable (`au_i10`, 3.6–4.5% ann. over 2023–2025) shows no scale/vintage anomaly, so the inflated
  replay sd is more likely a downstream consequence of the belief-companion `pv_i` literal's large
  loading on `b_u_gap(-1)` (coefficient −8.1677) amplifying u-gap/wage-block noise; `eps_q` is a single
  control shock forced to reconcile the AGGREGATE `yhat_au` against every unobserved sectoral gap, the
  same "control shock absorbs more than its own equation" pattern already diagnosed for `eps_n_nm`
  19x — both [inferred], not conclusively isolated. See the `run_forecast.m` audit block's
  "WILD-BASELINE FLAG" and register §1 (new item, 2026-07-26).
- **G — the vintage block in `forecast_currentvintage.m` is date-keyed now (FIXED 2026-07-26).** The
  hand-entered `cashA`/`i10A`/`cpiA` vectors used to be positionally appended (`RAW=[RAW;NEW]`) regardless
  of whether those quarters already existed in `dataset.csv`, which duplicated rows and ran the panel past
  its true end. The script now merges by date: it **overwrites** the authoritative columns in place where
  the quarter already exists in `dataset.csv`, and **appends** only for genuinely new quarters. Extending
  the forecast means editing `NEW_START` and the three hand-entered vectors; the script **hard-fails** if
  the hand-entered cash or 10y disagrees with `dataset.csv` by more than 1e-3 where they overlap (CPI may
  legitimately differ, SA vs original — a warning, not an assert). That assert is the staleness guard — do
  **not** relax it, refresh the block instead.

---

## 4. Update workflow

1. **Extend the raw CSVs to the new quarter(s):**
   - `dataset.csv` (root): add rows for `au_ygap`, `au_pi`, `au_irate`, `us_ygap`, `us_pi` (+ the `*_bar`
     anchor columns — usually their last value / target).
   - `data/extended_dataset.csv`: add rows for `au_pi_w`, `au_consumption`, `au_gfcf_nondwelling`, `au_i10`.
   - Date rows are quarter-start `YYYY-MM-DD`; both files must stay date-aligned (same rows).
2. **Rebuild the output-gap / trend objects:** re-run `data/compute_trend_objects.m` (rebuilds
   `trend_series.mat` → `dy_bar_gap`) and your output-gap filter (Hamilton/HP) for `au_ygap`/`us_ygap`.
3. **Rebuild the observable file:** `matlab -batch "run('data/prepare_estimation_data.m')"` →
   `archive/estimation_data.mat` (truncates to the common no-NaN sample). Then
   `matlab -batch "run('data/build_u_meas_rep_observable.m')"` to append the 11th observable
   (`u_meas_rep`) non-destructively and (re)write `archive/nairu_bar.mat` (see row 11 above).
3b. **Refresh the OOS calibration artefact:** `matlab -sd archive -batch "forecast_backtest_mh"` —
   this must be re-run after ANY panel refresh, because `run_forecast.m`'s density-fan calibration
   scalar is derived per-run from `archive/forecast/results_forecast_eval_mh.csv` (emitted by this step) via
   `archive/forecast/read_oos_rmse.m`, and that reader **hard-fails** (no fallback constant) if the artefact
   is missing, wrong-mode, or built on a different-sized panel than the current round (see §"Forecast
   mode 1b" below).
4. **Forecast:** `matlab -sd archive -batch "run_forecast"` (or `forecast_currentvintage` for the
   self-pulled current-vintage variant). Output: `archive/forecast/forecast_round.txt` /
   `archive/forecast/forecast_currentvintage.txt` (not in the tree since the archive move; the script writes it when run).

**Worked example (2026Q1):** `archive/forecast/forecast_currentvintage.m` does steps 1–4 end-to-end from self-pulled
RBA/ABS data, with the Hamilton output gap and US/national-accounts/wages imputed — read it as the
template. Its vintage-extension block (the hand-entered `cashA`/`i10A`/`cpiA`/`NEW_START`) now merges by
date rather than positionally appending: quarters already present in `dataset.csv` are **overwritten**
in place (and self-asserted against the pipeline value), genuinely new quarters are **appended** — see
Gotcha G.

---

## Forecast mode 1b: the density fan's innovation scale (2026-07-26)

`run_forecast.m`'s section (3) density fan draws shocks each Monte-Carlo quarter; two magic numbers
that used to be bare literals are now derived per run, with printed provenance:

- **Shock scale basis** (`archive/forecast/forecast_shock_scale.m`). The 11 *controlled* shocks (the ones the
  residual replay solves for each quarter to hit the observables) draw at their **replay-implied**
  sample standard deviation — the actual quarter-to-quarter surprise the replay needed, not the `.mod`
  shocks-block stderr (an *equation-residual* s.d., the correct object for `stoch_simul`/IRF bands, but
  not for a forecast fan). The remaining shocks keep the `.mod` stderr. `eps_n_nm` (the shock controlling
  `u_meas_rep`) is the extreme case: replay-implied s.d. ≈ 19× its declared stderr — the structural
  finding that the employment block cannot reconcile ABS unemployment with the other ten observables
  (register 5.12 / `S2_results.md`), not a bug. Every round's report prints all 11 declared/replay/ratio
  values and flags any ratio outside 3×–1/3×.
- **Calibration scalar** (was `CFG.cal_fac = 0.55`, hardcoded, undocumented provenance). Now derived
  closed-form each run: `c = median( RMSE_oos(v,h) / sd_fan_raw(v,h) )` over the four legacy evaluated
  variables (`pi_au`, `yhat_au`, `i_au`, `dln_c`) × h ∈ {1,2,4,8}, where `RMSE_oos` is read from
  `archive/forecast/results_forecast_eval_mh.csv` (emitted by `forecast_backtest_mh.m`, §4 step 3b) via the
  self-asserting `archive/forecast/read_oos_rmse.m` (hard-fails on a missing, wrong-mode, or stale-panel artefact —
  **no fallback constant**). `u_meas_rep`'s own implied `c` is computed and printed as a **diagnostic
  only**, never folded into the median (a known model failure on unemployment must not widen the CPI/cash
  fans). The one surviving literal `0.55` (`CFG.legacy_cal_fac_archived`) is reproduced, labelled
  HISTORICAL, only inside the same-session legacy-vs-new comparison block.
- **Consequence:** the URATE fan is now several **pp** wide at short horizons (vs ~0.5pp before) — the
  honest publication of the finding that `u_meas_rep` loses to a random walk by 5–8× RMSE. **Do not read
  the URATE fan as a statement that the model forecasts unemployment well.** Each round's report prints
  the legacy-vs-new fan-width comparison and the OOS-implied 80% interval (`2×1.2816×RMSE_oos`) as an
  external yardstick.
- This is a **width match against realised RMSE, not a coverage/PIT test** — no fan-coverage test exists
  in the repo. Do not overclaim calibration precision beyond that.

---

## Forecast mode 1c: publication is separated from fan acceptance (2026-07-27)

Before this fix, `run_forecast.m` had two `assert()`-style hard stops in its density-fan section
(**STOP-7**, the per-series width/yardstick ratio band `[0.67, 1.50]` at h ∈ {1,2,4,8}; **STOP-8**,
the raw GDP-growth ensemble width against an **11.63 pp** external falsification bound from realised
AU quarterly GDP growth, RBA H1 `GGDPCVGDP`, full sample) that, on failure, **halted the entire
script** — before `archive/forecast/forecast_round.txt` was ever (re)written. A single failing fan (most
recently GDP growth, raw T+1 width ≈13.2–13.7pp vs the 11.63pp bound) therefore blocked the
**baseline path** and every other, passing fan too. `forecast_round.txt` could go stale for days
while still looking like a fresh report from an earlier run that predated the failing check.

**The fix separates the two decisions.** The round-level question ("did the code run?") is now
independent of the per-fan question ("does this specific fan meet its own published acceptance
test?"):

- **Both acceptance thresholds are unchanged** — STOP-7's `[0.67, 1.50]` band and STOP-8's 11.63pp
  bound are the identical numbers, computed the identical way, as before. Nothing was weakened,
  raised, or bypassed.
- **The consequence of failing changed.** A fan that fails its test is now **suppressed
  individually** (its table is replaced with a `FAN SUPPRESSED` block naming the measured ratio/width
  and the bound it missed) rather than raising a fatal `assert`. The former aggregate hard stop
  (`assert(n_stop7_fail < 2, ...)`, which halted the round whenever 2 of {CPI, cash, URATE} failed
  STOP-7) and the GDP-growth hard stop (`assert(gdpg_raw_w1 <= 11.63, ...)`, STOP-8) are both now
  `warning()`s that let the script continue to the report section.
- **The baseline path (Section 1 of the report) always publishes**, regardless of how many fans fail.
- **If all four candidate fans fail** (GDP via STOP-8, and CPI/cash/URATE all via STOP-7), the report
  says so explicitly — `NO DENSITY FAN IS PUBLISHED THIS ROUND` — rather than silently omitting
  Section 3 or (as before) never reaching it.
- **An unmissable front-matter block** (`!!!!! FAN PUBLICATION STATUS !!!!!`, printed immediately after
  the anchors line, before Section 1) names every suppressed fan and its measured reason up front, so a
  reader skimming only the top of the report cannot mistake a suppressed fan for one that was simply
  never computed, or for an absent problem. Section 3 repeats the same per-series notice at the point
  where that fan's table would otherwise appear.
- GDP growth has **never** had a calibrated, publishable fan arm (no row for it exists in
  `results_forecast_eval_mh.csv` — see mode 1b above): STOP-8 is a diagnostic external-falsification
  check on the *raw* (uncalibrated) ensemble on top of that pre-existing structural absence, not the
  thing that newly suppresses it.

**What this does not change:** `check_bk*`/BK-stability gates, anything in `archive/au_pac.mod`, the
STOP-5b implementation-correctness check (MC-vs-analytic s.d. cross-check — still a hard `assert`,
since it tests code correctness rather than a data-dependent fan-acceptance outcome), or any pinned
value in `research/open project issues.md` / `documentation/rdp/**`.

---

## 5. Cross-references

- The generated data dictionary (consolidated series, derived files, hand-maintained inputs): [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md)
- Provenance gaps / refresh-pending: [`PROVENANCE_GAPS.md`](PROVENANCE_GAPS.md)
- Legacy FRED-layer column reference: [`../archive/au_pac_model_data_README.md`](../archive/au_pac_model_data_README.md)
- Forecasting scope + full audit trail: [`../research/forecasting/FORECASTING_READINESS_SCOPING_2026-06-28.md`](../research/forecasting/FORECASTING_READINESS_SCOPING_2026-06-28.md)
- Saved data vintage (RBA H1 GDP, 2026Q1): `data/rba_h1_gdp_2026q1.csv`

---

## Manual data mode (no downloads)

To avoid the fetch machinery (FRED 403s, RBA/ABS API drift) you can drive the forecast entirely from **one
hand-maintained CSV**:

- **`data/manual_data_quarterly.csv`** — the 10 RAW source series (GDP $m CVM, CPI index, cash rate, US gap, US
  CPI q/q, 10-yr yield, employment, consumption CVM, non-mining investment CVM, compensation of employees). One
  row per quarter. Pre-filled from the current vintage; update by pasting each new quarter's public numbers.
- **`data/manual_data_annual.csv`** — annual-frequency inputs. The forecast pipeline is entirely quarterly, so
  this is a placeholder template (add annual calibration series here if/when needed).

**Workflow:**
1. `matlab -batch "cd data; make_manual_data"` — (re)generate the quarterly template pre-filled from current sources (one-off).
2. Edit `manual_data_quarterly.csv` by hand each quarter.
3. `matlab -batch "cd data; build_from_manual"` — reads the CSV, applies the same transforms (HP(1600) gap,
   q/q growth, AENA per employee, rate scalings, demean, common-sample) and writes `archive/estimation_data.mat`
   directly. **No ABS/RBA/FRED calls.**
4. Forecast as usual (`run_forecast.m`).

Validated against the fetch pipeline: 8/10 observables byte-identical; `yhat_au`/`dy_bar_gap` differ only because
the HP gap/trend is computed on the CSV's own sample (jump-off gap identical to 0.013 pp; forecast identical).
The fetch pipeline (`build_dataset.m` + `refresh_vintage.m` + `prepare_estimation_data.m`) remains the default.

---

## Forecast mode 3: optimal-control policy analysis

`run_forecast.m` covers the first two modes — **unconditional** (residual-replay projection) and **conditional**
(solve `eps_i` to hit an imposed cash-rate path). The third mode answers the normative question: *what cash-rate
path minimises the RBA's loss given the model?* This is the FRB/US- and ECB-BASE-style optimal-control exercise,
and it lives in its own driver:

- **`archive/forecast/forecast_optcontrol.m`** — run with `matlab -sd archive -batch "forecast_optcontrol"`; writes
  `archive/forecast/forecast_optcontrol.txt`.

**Expectations regime (`CFG.regime`, replicates the FRB/US optimal-control convention).** FRB/US, FR-BDF (wp736)
and ECB-BASE are one model family: PAC dynamics run under either VAR-based (limited-information) or model-consistent
(rational) expectations, usable in combination. The Fed's optimal-control exercise runs under the **HYBRID** scheme —
financial markets and price-setters forward, spending backward — and treats the announced funds-rate path as a
credible **commitment** (agents' expectations are consistent with it). AUSPAC's stock regimes map straight onto this:

- `CFG.regime = 0` — VAR / backward (the operational forecast-harness regime).
- `CFG.regime = 1` — full MCE (all five PV objects forward; the rational upper bracket).
- `CFG.regime = 2` — **HYBRID** (financial forward, real VAR) — the FRB/US-faithful **default**.

Sweep without editing the file: `matlab -sd archive -batch "OC_REGIME=0; forecast_optcontrol"` (the `OC_REGIME` variable, if
set, overrides `CFG.regime`).

**Method (finite-horizon linear-quadratic).** Reuses the same reduced form as `run_forecast` (Jacobian blocks from
`au_pac`, the 10-observable residual replay, the same level closures). The control is the sequence of Taylor-rule
policy-shock deviations `e_h` from the estimated reaction function — this spans every achievable cash path. The loss

```
L = sum_h beta^(h-1) [ w_pi*(pi_h - pi*)^2 + w_y*(actgap_h)^2 + w_di*(dcash_h)^2 + w_i*(cash_h - cash*)^2 ],  beta=0.99
```

is convex quadratic in `e`, so the interior optimum is closed-form `e* = -Q\c` (ELB via a bound-constrained QP). What
changes with the regime is **how the shock-to-target multiplier matrices are built**:

- **REGIME=0 (backward):** `m^v_ell = s_v'*T^ell*b` (b = `R(:,eps_i)`) gives *lower-triangular Toeplitz* maps — a
  shock at `k` only moves targets at `t ≥ k` (causal).
- **REGIME=1/2 (forward, commitment):** the maps are **dense** — an announced *future* cash change moves the economy
  *today* through model-consistent expectations (forward guidance). Columns come from the exact stacked-time
  (Fair-Taylor / Laffargue-Boucekkine-Juillard) solve of the model to a unit *anticipated* `eps_i` at each horizon —
  the "impulse-based counterfactual" method, closed-form for a linear model (one sparse factorisation, reused). The
  forward baseline is trend-anchored to the backward projection's terminal state (exogenous trends are
  regime-invariant), so levels stay coherent while the forward-looking gaps adjust.

**Config knobs** (top of the file): `regime` (see above), `H` report horizon (12), `Hopt` optimisation horizon (120 —
long enough that the slow monetary IRF has reverted; the first-12 path is horizon-robust to <0.02 pp), mandate weights
`w_pi / w_y / w_di / w_i` (**FRB/US baseline = 1,1,1,0**), activity target (`u_gap` by default — the FRB/US loss is on
the *unemployment* gap; `yhat_au` for the output gap), inflation target (defaults to `4*pi_ss` = 2.5%), and an
**effective-lower-bound** floor `elb_ann` enforced over `elb_window` quarters (bound-constrained QP via `quadprog`,
with a hand-rolled active-set fallback if the Optimization Toolbox is absent).

**Report sections:** optimal-vs-baseline cash/CPI/GDP/unemployment paths + policy-gap deltas; loss decomposition by
mandate component; a mandate-sensitivity table (FRB/US eq-wt / Balanced-approach / Inflation-focused / Inertial —
monotonic impact cash and each mandate's own loss); and an audit block (max|eig T|, IRF-decay check, a
**forward-guidance channel** check that is 0 under backward and >0 under the forward regimes, multiplier-vs-state-space
agreement, loss reduction vs baseline, ELB status, and a **baseline-extremeness flag**).

**Regime bracket (with the on-disk vintage).** The three regimes bracket cleanly and monotonically: REGIME=0 baseline
loss ≈ 840 with a ~23% optimal-control gain; REGIME=2 ≈ 147 / ~12%; REGIME=1 ≈ 19 / ~1%. More forward-looking
expectations ⇒ tamer baseline ⇒ less to gain from optimal control (under full rationality the estimated rule is
already near-optimal because forward guidance is priced in). This ordering is a sanity property of the construction,
not of the vintage.

**Caveat — levels vs. deltas.** The optimal *path*, the loss ranking, and the mandate ordering are properties of the
model dynamics and are vintage-independent. The baseline *levels* it is compared against come from whatever vintage
is loaded in `archive/estimation_data.mat`; a stale/extreme endpoint gap shows through as an extreme baseline (the
audit flags this). For realistic levels, refresh the vintage first (fetch pipeline or `build_from_manual`), exactly
as for modes 1-2.
