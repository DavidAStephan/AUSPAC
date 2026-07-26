# AU-PAC Forecasting-Vintage Update Guide

**Purpose.** The single go-to for refreshing the **forecast inputs** to a new quarter. Documents every
forecast observable, its file/column, *exactly* where the data comes from (with the source that actually
works as of 2026-06-28), the transform, the known gotchas, and the update → rebuild → forecast workflow.

For the full 118-series **estimation** data, see [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md). The legacy
[`../dynare/au_pac_model_data_README.md`](../dynare/au_pac_model_data_README.md) documents the original
FRED layer (now stale/blocked — superseded by this guide for the forecast inputs).

> **STATUS (2026-06-29) — legacy-vs-measured audit of all 10 observables:**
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
> - **`i_au`: real RBA** (cash rate) but carries the ÷4 double-scaling (cash/16); **`us_*`: FRED** (no ABS alt).

---

## 1. The eleven forecast observables (production map)

**UPDATED 2026-07-25 (S2, register item 4.7): the observable count moved from ten to eleven.**
Measured unemployment (`u_meas_rep`) joined the set so that the residual-replay jump-off — and
therefore the production forecast — is disciplined by ABS unemployment data instead of leaving
the model's live unemployment state to free-drift. The canonical map now lives in
`dynare/forecast_obsmap.m` (`forecast_obsmap('production')` returns all eleven rows;
`forecast_obsmap('legacy10')` reproduces the pre-2026-07-25 ten-row mode for one deprecation
cycle, same-session A/B use only — see `research/stages012_2026-07-25/S2_design_u_gap_oos.md`
and `S2_results.md`). Two of the four production/eval scripts have been migrated to it
(`dynare/forecast_backtest_mh.m`, `dynare/D26_oos_harness.m`); `run_forecast.m` and
`dynare/forecast_currentvintage.m` (the latter has an unrelated pre-existing splice bug, see the
design doc §5.2) are NOT yet migrated — they still run the ten-observable mode as of this
writing and are flagged for the next agent. The eight other legacy diagnostic scripts also keep
their ten-observable maps this cycle (flag-only, no re-run).

These are the series the (migrated) forecast harnesses need. The original ten are built by
`data/prepare_estimation_data.m` into `dynare/estimation_data.mat`; the eleventh
(`u_meas_rep`) is appended **non-destructively** by the companion script
`data/build_u_meas_rep_observable.m` (the real `prepare_estimation_data.m` cannot currently be
re-run from raw inputs without rolling the on-disk 132-obs/2026Q1 panel back to a stale
127-obs/2024Q4 vintage — `dataset.csv` is gone; see that script's header for the full
non-destructive-append contract and its hard bit-identity assert on the original ten fields).
Both files are then read by the forecast drivers (`dynare/forecast_*.m`, `run_forecast.m`).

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

**Four of the eleven are CONSTRUCTED, not raw downloads** (`yhat_au`, `yhat_us`, `dy_bar_gap`,
`u_meas_rep`): they are filter outputs (output gaps, trend growth, NAIRU-gap). Updating them
means re-running the filter on the extended GDP/unemployment series, not pasting a downloaded
value. `u_meas_rep` additionally saves its trend object to `dynare/nairu_bar.mat` for downstream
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
   `dynare/estimation_data.mat` (truncates to the common no-NaN sample).
4. **Forecast:** `matlab -sd dynare -batch "run_forecast"` (or `forecast_ragged` / `forecast_currentvintage`
   to handle ragged recent quarters). Output: `dynare/forecast_round.txt`.

**Worked example (2026Q1):** `dynare/forecast_currentvintage.m` does steps 1–4 end-to-end from self-pulled
RBA data, with the Hamilton output gap and US/national-accounts/wages imputed — read it as the template.

---

## 5. Cross-references

- Full estimation-data dictionary (118 series): [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md)
- Provenance gaps / refresh-pending: [`PROVENANCE_GAPS.md`](PROVENANCE_GAPS.md)
- Legacy FRED-layer column reference: [`../dynare/au_pac_model_data_README.md`](../dynare/au_pac_model_data_README.md)
- Forecasting scope + full audit trail: [`../research/FORECASTING_READINESS_SCOPING_2026-06-28.md`](../research/FORECASTING_READINESS_SCOPING_2026-06-28.md)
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
   q/q growth, AENA per employee, rate scalings, demean, common-sample) and writes `dynare/estimation_data.mat`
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

- **`dynare/forecast_optcontrol.m`** — run with `matlab -sd dynare -batch "forecast_optcontrol"`; writes
  `dynare/forecast_optcontrol.txt`.

**Expectations regime (`CFG.regime`, replicates the FRB/US optimal-control convention).** FRB/US, FR-BDF (wp736)
and ECB-BASE are one model family: PAC dynamics run under either VAR-based (limited-information) or model-consistent
(rational) expectations, usable in combination. The Fed's optimal-control exercise runs under the **HYBRID** scheme —
financial markets and price-setters forward, spending backward — and treats the announced funds-rate path as a
credible **commitment** (agents' expectations are consistent with it). AUSPAC's stock regimes map straight onto this:

- `CFG.regime = 0` — VAR / backward (the operational forecast-harness regime).
- `CFG.regime = 1` — full MCE (all five PV objects forward; the rational upper bracket).
- `CFG.regime = 2` — **HYBRID** (financial forward, real VAR) — the FRB/US-faithful **default**.

Sweep without editing the file: `matlab -batch "OC_REGIME=0; forecast_optcontrol"` (the `OC_REGIME` variable, if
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
is loaded in `dynare/estimation_data.mat`; a stale/extreme endpoint gap shows through as an extreme baseline (the
audit flags this). For realistic levels, refresh the vintage first (fetch pipeline or `build_from_manual`), exactly
as for modes 1-2.
