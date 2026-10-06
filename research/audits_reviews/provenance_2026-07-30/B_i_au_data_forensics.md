# B — `i_au` data forensics: the 4× sd collapse in `estimation_data.mat`

**Analyst:** data-forensics agent · **Date:** 2026-07-27 · **HEAD:** `66d4aed` (main)
**Scope:** forensics only. **No data file was edited, no estimator was re-run, nothing was committed.**
**Deliverable dir:** `/Users/davidstephan/Documents/AUSPAC/research/audits_reviews/provenance_2026-07-30/`

---

## VERDICT (one paragraph)

`dynare/estimation_data.mat`'s `i_au` column is on the **retired cash/16 scale**, not the ratified
cash/4 scale. It is **WRONG**, unambiguously — not a window effect, not a revision, not a defensible
alternative measure. The cause is a **single hard-coded stale transform** at
`data/build_from_manual.m:24` (`i_au_raw = M.au_cash_rate/16;`), a builder written **2026-07-01** and
therefore **one day before** commit `0c89118` (2026-07-03) retired the cash/16 convention from
`prepare_estimation_data.m`. `build_from_manual.m` was never updated, and it is the builder that
actually produced the on-disk file on **2026-07-25 20:07**. **Blast radius on committed model
parameters: ZERO** — no estimator in `data/` reads `i_au` from `estimation_data.mat` (verified by
exhaustive grep, below), so this is **NOT** a repeat of the `0.3432` unreproducible-coefficient
failure mode. The blast radius is entirely in the **forecast / OOS / OPS-smoother family**, which
does read it, and which has regenerated its published artefacts on the contaminated panel.
**Recommendation: FIX-AND-REGENERATE** (§5). "Revert" is not available — the prior panel is gitignored
and not reproducible.

---

## 1. WHAT CHANGED

### 1.1 Method note — the requested `git show` is impossible

`dynare/estimation_data.mat` is **untracked by design**: [stated]

```
git ls-files dynare/estimation_data.mat   ->  (empty)
git check-ignore -v dynare/estimation_data.mat
   -> .gitignore:25:*.mat   dynare/estimation_data.mat
```

There is **no version in git history** to `git show` into a scratch copy. `git log -- dynare/estimation_data.mat`
is empty. The prior series is therefore not directly recoverable, and the comparison had to be
reconstructed from (a) the committed `check_moments_report.txt` "data std" column, (b) the tracked
builders, and (c) the tracked raw input CSVs. `dynare/forecast_obsmap.m:16-19` **independently
documents this same non-reproducibility** [stated]: *"the committed file was built on a 127-obs/2024Q4
panel and the on-disk `estimation_data.mat` is now 132-obs/2026Q1 and not reproducible from raw inputs."*

### 1.2 The current file, measured

Loaded with MATLAB R2026a (`/Applications/MATLAB_R2026a.app/bin/matlab -batch`), probe script left at
`…/scratchpad/B_iau_probe.m` (scratchpad, **not** in the repo). All figures [stated]:

```
FIELDS (11): dln_c dln_ib dy_bar_gap i_10y i_au pi_au pi_us pi_w yhat_au yhat_us u_meas_rep
META  start = 01-Apr-1993   end = 01-Jan-2026   nObs = 132        (1993Q2 .. 2026Q1)

i_au    (demeaned)    n=132  mean=-0.00000  sd=0.12385  min=-0.2454  max=+0.2171
i_au    (undemeaned)         mean= 0.251634 sd=0.123850 min= 0.006250 max= 0.468750
        first (1993Q2) = 0.328125        last (2026Q1) = 0.237292
i_10y   (undemeaned)         mean= 1.203628 sd=0.514194
```

**`i_au` is a LEVEL, not a change** — this rules out the level-vs-change hypothesis outright:
`ar1(i_au) = 0.9810`, and `sd(diff(i_au)) = 0.02421`, i.e. one fifth of `sd(i_au) = 0.12385`. A
differenced series would have `ar1 ≈ 0` and `sd(diff) > sd(level)`.

### 1.3 `×16` recovers the RBA cash rate target exactly

| statistic | `i_au` undemeaned | `×4` | `×16` |
|---|---|---|---|
| mean | 0.251634 | 1.0065 | **4.0261** |
| sd | 0.123850 | 0.4954 | 1.9816 |
| min | 0.006250 | 0.0250 | **0.1000** |
| max | 0.468750 | 1.8750 | **7.5000** |

`×16` gives min **0.10** and max **7.50** — the exact RBA cash rate target floor (2020Q4–2021Q4) and
the mid-1990s/2008 peak, with mean 4.03 % p.a. So the stored column is **cash_rate_annual / 16**.
[stated, arithmetic on measured values]

### 1.4 The divergence is a pure scalar 4, not a window effect

Every other data column in `66d4aed`'s regenerated report moved by <3 %; only `i_au` moved 4×
[stated, `git show 66d4aed -- dynare/check_moments_report.txt`]:

| var | committed data sd | regenerated data sd | ratio |
|---|---|---|---|
| `yhat_au` | 1.0377 | 1.0157 | 0.979 |
| `dln_c` | 1.7160 | 1.6836 | 0.981 |
| `dln_ib` | 4.1893 | 4.2084 | 1.005 |
| `pi_au` | 0.5888 | 0.5842 | 0.992 |
| `pi_w` | 0.8098 | 0.7983 | 0.986 |
| `i_10y` | 0.5239 | 0.5142 | 0.9815 |
| **`i_au`** | **0.5049** | **0.1239** | **0.2454** |
| `yhat_us` | 1.8526 | 1.8391 | 0.993 |

**The decisive arithmetic.** `i_10y` — the *other* rate observable, built with the *correct* `/4` in the
same builder — carries vintage drift factor `0.5142 / 0.5239 = 0.98149`. Apply that same drift to
`i_au` and divide by four:

```
0.5049 × 0.98149 / 4 = 0.123888        measured: 0.123850        agreement: 0.03 %
```

The entire 4.07× discrepancy decomposes **exactly** into (a) a scalar `/4` and (b) the *identical*
vintage drift `i_10y` shows. There is **no residual left for a window change, a re-basing, or a data
revision to explain.** [stated]

**Classification:** **units change (a re-introduced double-`/4`)**. Not a different series (`×16`
reproduces the same RBA F1.1 cash target), not a different window (1993Q2–2026Q1 is the *extension* of
1993Q2–2024Q4, and the extension accounts for 1.85 %, matching `i_10y`), not a revision.

---

## 2. THE CAUSE

### 2.1 The offending line

`data/build_from_manual.m:24` [stated, verbatim]:

```matlab
i_au_raw       = M.au_cash_rate/16;   % cash /16 (build_dataset /4 then prepare /4 -- model scale)
```

The comment describes the **pre-2026-07-03 chain** as if it were current. It is not: `0c89118`
(2026-07-03, *"fix(data): remove i_au cash/16 double-scaling in forecast observables (deep-review
M7.6 / Gotcha A)"*) changed `prepare_estimation_data.m:61` from `T_base.au_irate / 4` to
`T_base.au_irate`, and rewrote `FORECASTING_DATA_UPDATE_GUIDE.md` Gotcha A to **"FIXED 2026-07-03"**.
`build_from_manual.m` was committed at `588463d`, dated **2026-07-01** — **two days earlier** — and
`0c89118` did not touch it. [stated, `git log -1 --format=%ad 588463d` → 2026-07-01]

Line-level proof the file's own 2026Q1 value came through that line: `data/manual_data_quarterly.csv`
2026-01-01 `au_cash_rate = 3.796667`; `3.796667 / 16 = 0.2372917`; measured `i_au` undemeaned last
value `= 0.237292`. **Exact to 6 dp.** [stated]

### 2.2 Proof it was `build_from_manual.m` and not `prepare_estimation_data.m`

Three writers of `dynare/estimation_data.mat` exist: `prepare_estimation_data.m` (10 fields),
`build_from_manual.m` (10 fields), `build_u_meas_rep_observable.m` (appends the 11th, rewriting the
first ten unchanged — asserted round-trip at `:94`). [stated]

`prepare_estimation_data.m` **could not** have produced this file:

| input | last date | mtime |
|---|---|---|
| `dataset.csv` (prepare's base) | **2025-10-01** (2025Q4), and that row already has `au_pi = NaN` | Jul 2 |
| `data/extended_dataset.csv` | — | Jul 10 |
| `data/trend_series.mat` | — | Jul 10 |
| `data/manual_data_quarterly.csv` (manual mode's base) | **2026-01-01** (2026Q1), all columns present | **Jul 24 16:13** |
| `dynare/estimation_data.mat` | sample end **2026Q1** | **Jul 25 20:07** |
| `dynare/estimation_meta.mat` | — | **Jul 25 20:07** |

`prepare_estimation_data.m` takes the common no-NaN sample of `dataset.csv` + `extended_dataset.csv`
+ `trend_series.mat`; with `dataset.csv` ending 2025Q4-with-NaN it cannot yield a 2026Q1 endpoint.
`manual_data_quarterly.csv` can, and does. Corroborated by `research/forecasting/VINTAGE_REFRESH_2026Q1_2026-07-24.md:18-21,60`
[stated]: *"Forecast observables (manual mode): `make_manual_data` re-filled from the new … ;
`build_from_manual` → common sample now …"* and *"MANUAL mode — rerun `build_from_manual` to reproduce."*

**Chain:** `make_manual_data.m` → `manual_data_quarterly.csv` (Jul 24) → **`build_from_manual.m`
(Jul 25, applies `/16`)** → `build_u_meas_rep_observable.m` (appends `u_meas_rep`, preserves `i_au`)
→ on-disk `estimation_data.mat`.

### 2.3 Doctrine check: BUILDERS read raw, ESTIMATORS read `get_series`

**Partially respected in letter, violated in spirit, and the violation is the root cause.** [inferred]

- `build_from_manual.m` is a *builder* and does read a raw-ish source, so it does not misuse
  `get_series`. No estimator was found reading raw. The stated doctrine is not literally breached.
- **But** `build_from_manual.m` is a **third, parallel builder** that **hand-copies** the transform
  conventions of the `build_dataset.m → refresh_vintage.m → prepare_estimation_data.m` chain rather
  than sharing them. Its own header says so [stated, `:5-6`]: *"applies the SAME transforms as the
  fetch pipeline (HP(1600) output gap, q/q growth, AENA per employee, **/4 & /16 rate scalings**,
  demean, common-sample)"*. The moment the fetch pipeline's convention changed (`0c89118`), the copy
  went stale silently. **The structural defect is duplicated, un-single-sourced transform
  conventions**, which is the same class of defect as the stale-hardcoded-baseline problem closed on
  2026-07-25 (C18).
- Secondary, non-units divergence worth recording: `build_from_manual.m` computes `yhat_au` and
  `dy_bar_gap` from a **self-contained HP(1600) on the manual GDP column** (`:19-21,32`), whereas
  `prepare_estimation_data.m` takes `au_ygap` from `dataset.csv` and `dlog_ybar` from
  `trend_series.mat`. That is a **method** difference, not a units error, and it plausibly accounts
  for part of the small `yhat_au` drift (1.0377 → 1.0157). **[inferred]** — not separately verified.
- `manual_data_quarterly.csv` **is tracked** (`git ls-files` confirms), as is `build_from_manual.m`.
  The fix is therefore a one-line change to a tracked builder plus a re-run. [stated]

### 2.4 The same bug was already found and fixed — in a different file

`dynare/forecast_currentvintage.m:19-21` records the *identical* defect as its issue **A2** [stated]:

> *"(A2) `i_au` was still built on the retired cash/16 double-scale (`Tb.au_irate/4` and `cashA/16`)
> that `prepare_estimation_data.m:61` dropped on 2026-07-03 (au_irate is already cash/4). Fixed to
> `Tb.au_irate` and `cashA/4`, with a units guard against `i_ss`."*

and it installed a guard at `:122-126`:

```matlab
i_au_mean = mean(RAW(~isnan(RAW(:,3)),3));
assert(abs(i_au_mean - i_ss) < 0.6, ...
   'i_au column mean %.4f is far from i_ss %.4f -- scale-class error (cash/4 vs cash/16)', ...
   i_au_mean, i_ss);
```

**That guard, applied to the current `estimation_data.mat`, FAILS.** With `i_ss = 1.0491`
(`dynare/au_pac.mod:1187`) [stated]:

| panel | mean `i_au` | `|mean − i_ss|` | guard (`<0.6`) |
|---|---|---|---|
| on-disk `estimation_data.mat` | 0.251634 | **0.7975** | **FAIL** |
| same file × 4 (corrected) | 1.006536 | 0.0426 | PASS |
| `forecast_currentvintage.m`'s own rebuilt panel | 1.0097 (register `:1128`) | 0.0394 | PASS |

So the project **already owns a ratified, falsification-tested detector for exactly this error** — it
was simply never pointed at `estimation_data.mat`. This is the single highest-value durable fix.

### 2.5 Independent internal-inconsistency proof (no external data needed)

Within the *same file*, `i_10y` was built with the correct `/4` (`build_from_manual.m:30`,
`M.au_10y/4`; undemeaned mean 1.2036 → 4.815 % p.a. ✓). The implied term spread is therefore

```
i_10y − i_au = 1.203628 − 0.251634 = 0.951994 quarterly %  =  3.81 pp p.a.
```

A 3.81 pp average 10y-minus-cash spread is not a possible Australian value (the true 1993–2026
average is a few tenths of a pp). With `i_au` on the correct `/4` scale the implied spread is
`1.2036 − 1.0065 = 0.1971` quarterly = **0.79 pp p.a.**, which is the right order of magnitude and
consistent with `estimate_financial_persistence.m`'s stated convention [stated, `:7-11`]: *"dataset.csv
`au_irate` is QUARTERLY % (mean 1.049 = model `i_ss`), `extended_dataset.csv` `au_i10` is ANNUAL %
(mean ~4.86). The consistent-unit term spread is therefore `(au_i10/4 − au_irate)`."*
**The file contradicts itself; that alone settles §4.**

---

## 3. BLAST RADIUS

### 3.1 Committed model parameters at risk: **NONE**

Exhaustive check. Structural-field reads of `i_au` anywhere under `data/`:

```
grep -rn "[A-Za-z]\.i_au\b" data/ --include="*.m"     ->  (EMPTY)
```

Broader sweep of the estimator family (`data/pac_blocks/*.m`, `data/*.m`) for `i_au` returns only
**comments and model-equation prose**, never a data read [stated]:

| hit | what it is |
|---|---|
| `estimate_corp_rate_anchor.m:4,39` | comment stating the model law `i_LB_firms = omega_lb*i_au + …` |
| `estimate_mortgage_anchor.m:3,42` | comment stating the model law for `i_lh` |
| `estimate_pac_business_inv.m:88` | `fprintf` text *"Using r_KB_wacc (0.55*i_10y + 0.45*i_au based)"*; the actual object is `L2.r_KB_wacc` |
| `estimate_pac_consumption.m:80` | `i_bar = L2.i_au_trend;` — from the **L2 layer** |

The two estimators that genuinely use a cash rate read **`dataset.csv` directly**, on the single-`/4`
quarterly column, not `estimation_data.mat` [stated]:

- `data/pac_blocks/estimate_financial_persistence.m:21-30` → `readtable('dataset.csv')`, `T.au_irate`,
  `tp_proxy = T.au_i10/4 − T.au_irate`. Produces `rho_tp`, `tp_ss`. **UNAFFECTED.**
- `data/pac_blocks/estimate_corp_rate_anchor.m:20` → `load_macro_csv('dataset.csv','au_irate')`.
  Produces `omega_lb` / corporate-rate anchors. **UNAFFECTED.**
- `data/prepare_l2_data.m:239` (`i_au_full = align_to_supply(T_base.au_irate, …)` → `out.i_au_trend`)
  and `data/prepare_l2_data_extras.m:89` also read `dataset.csv`. So `L2.i_au_trend` and
  `L2.r_KB_wacc` — and hence `estimate_pac_consumption.m` and `estimate_pac_business_inv.m` —
  are **UNAFFECTED.**

`eps_i` `stderr 0.1105` (`au_pac.mod:4490`, *"Taylor rule OLS residual (percent)"*) and
`lambda_i = 0.9576` (`:1136`) have **no producing script under `data/`** (grep for both strings
returns nothing in `data/`); they are documented in `research/MODEL_HISTORY_AND_FINDINGS.md:1355` and
`research/audits_reviews/DEEP_AUDIT_2026-06-10.md:63`. **[assumed-absent]** — no `estimate_*.m` writes them, so they
cannot have been estimated on `estimation_data.mat`'s `i_au` by any script now in the tree. If a
one-off scratch regression produced 0.1105 it is not recoverable from the tree; but nothing points at
`estimation_data.mat`.

**⇒ `0c89118`'s claim — *"Estimation layer unaffected (estimators read dataset.csv directly, single
/4)"* — is RE-VERIFIED on the current tree. No committed coefficient is unreproducible on account of
this. This is NOT the `0.3432` failure mode.**

Ancillary exposure (separate issue, **not** `i_au`): several estimators *do* read
`estimation_data.mat` for **other** fields — `estimate_cpi_phillips.m:30` (`pi_au`),
`estimate_wage_phillips.m:23` (`pi_w`), `estimate_credit_dsr.m:25` (`dln_c`), plus
`estimate_wage_phillips_pv.m`, `estimate_wage_phillips_constrained*.m`, `estimate_deflators.m`,
`estimate_trade_*.m`, `estimate_exports_*.m`, `estimate_dsr_endogenous.m`,
`estimate_housing_demand_pressure.m`, `estimate_rent_cpi.m`, `estimate_qm_world_demand.m`,
`estimate_pcom_world_demand.m`, `estimate_foreign_block.m`. Those fields moved by **0.5–2 %**
(vintage extension 127→132 obs, §1.4) and several of those estimators carry stale in-file sample
comments (`estimate_cpi_phillips.m:147` says *"122 obs"*; `estimate_wage_phillips.m:28` says *"126 obs
1993Q3..2023Q3 on the Jul-10 chain"*; `estimate_credit_dsr.m:23` says *"1994Q3..2024Q4 (122 q)"*).
**That is ordinary vintage drift and is out of scope here — flagged, not diagnosed.**

### 3.2 Consumers that ARE contaminated: the forecast / OOS / OPS family

All of these `load('estimation_data.mat')` **and** use `i_au`, via the canonical residual-replay
inversion map `dynare/forecast_obsmap.m:22-24`, whose third entry is `{'i_au','eps_i',0}` (scale flag
`0` = "already percent-class, use as-is") [stated]:

| script | role | uses `i_au` |
|---|---|---|
| `dynare/forecast_baseline.m:24,48` | unconditional baseline; `cash = (i_ss + gp('i_au'))*4` | yes |
| `dynare/forecast_conditional.m:19,29,36,42` | conditional cash-path forecast | yes |
| `dynare/forecast_ragged.m:26,35,64` | ragged-edge replay | yes |
| `dynare/forecast_histreplay.m:21,70` | historical replay | yes |
| `dynare/forecast_backtest.m:17,54,68` | backtest | yes |
| `dynare/forecast_backtest_mh.m:78-80,132` | multi-horizon OOS RMSE table | yes |
| `dynare/forecast_backtest_industry.m:53,93,95` | industry backtest | yes |
| `dynare/forecast_backtest_divisions.m:26` | division backtest | yes |
| `dynare/forecast_optcontrol.m:101,104,114` | optimal-control (mode 3) cash path | yes |
| **`dynare/D26_oos_harness.m:75,86` (→ `forecast_obsmap('production')`)** | **the OOS validation harness behind RDP Appendix G** | yes |
| `dynare/run_ops_layer.m:11-16` → `estimation_data_scaled.mat` | OPS `calib_smoother` + `shock_decomposition`; `i_au` explicitly left 1:1 as percent-class | yes |
| `dynare/check_moments.m:41` | the report that surfaced this | yes |
| `dynare/c_shock_diag{,2,3,4}.m`, `a_meas_{shock_design,stop7,moments_ab}.m`, `d_rho_af_oos_sweep.m` | diagnostics | yes |

**Mechanism of contamination.** The replay inverts structural residuals from the observables through
an 11×11 map `B = R(obs_rows, shock_cols)`. `i_au` is row 3 and `eps_i` is its controlling shock. A
`/4`-compressed `i_au` yields **inverted `eps_i` residuals four times too small**, so the replayed
monetary history is compressed and the cash-rate path is pulled toward neutral — **the exact symptom
`0c89118` described**: *"the second /4 … compressed the rate observable's deviations 4x (forecasts
hugged neutral)."* Because the inversion is **joint** (a single linear solve across all 11
observables), mis-scaling one row **cross-contaminates the inferred state**, so **every** forecast
trajectory is affected, not just the cash-rate row. [inferred — mechanism is stated in the code; the
magnitude of cross-contamination was not measured this pass.]

**A second, independent inconsistency in `forecast_conditional.m`.** Line 36 builds the conditioning
path as `iau_path = cash_path_ann/4 − i_ss;` — i.e. on the **cash/4** scale — while the historical
replay it is spliced onto is on **cash/16**. A conditional cash-rate scenario is therefore imposed
**4× larger** than the history it continues. [stated, code read]

**`forecast_currentvintage.m` is the one production forecast path that is IMMUNE.** It rebuilds its
own `RAW` panel from `dataset.csv` (`:46,50`) with the A2 fix (`:69,93`: `cashA(:)/4`) and asserts the
units guard (`:122-126`). It never takes `i_au` from `estimation_data.mat`. [stated]

### 3.3 Artefacts already regenerated on the contaminated panel

Files under `dynare/`, `research/`, `documentation/` with mtime **after 2026-07-25 20:07** include
[stated, `find -newermt`]: `D26_oos_results.txt`, `results_ops_layer.txt`,
`results_forecast_eval_mh_rho050.txt`, `forecast_round.txt`, `check_moments_report.txt`,
`c_shock_diag*.txt`, `a_meas_*.txt`, `forecast_currentvintage.txt` (immune per §3.2). So the OOS
results table, the OPS smoother report, and the MH forecast-eval table were all computed on the
cash/16 panel.

**Consequence for a live, published claim.** `research/open project issues.md:52` and `:2117` report,
as the disclosed cost of the measurement-shock landing, `i_au` OOS RMSE **+28.9 / +51.8 / +25.7 /
+3.8 %** at h = 1/2/4/8 and an RW-beat count **8/20 → 7/20** (the 20 cells include `i_au`). Both A/B
arms used the same contaminated panel, so the **A/B delta is probably robust**; but the **levels of
the `i_au` RMSE cells, and any RW-beat cell involving `i_au`, are computed against a 4×-compressed
observable while the model's own `i_au` dynamics sit on the cash/4 scale (`i_ss = 1.0491`)**. Those
cells cannot be read at face value, and the 7/20 vs 8/20 count is one `i_au` cell wide.
**[inferred]** — the sign and size of the effect on the ratio was not measured this pass and should
not be asserted; what is certain is that the input is mis-scaled.

**Nothing gated is affected.** `i_au` from `estimation_data.mat` reaches no BK gate (VAR 1.000000 /
HYBRID 1.087599 / full-MCE 2.216785), no GN residual check, no Tier-3 leg, and no IRF pin — those all
run off `au_pac.mod` parameters, none of which were estimated on it (§3.1). [inferred from §3.1 +
consumer list]

### 3.4 Register framing that this finding corrects

`research/open project issues.md:157-162` currently attributes the move to *"(i) The committed report
predated the current 132-obs/2026Q1 `estimation_data.mat` — **pre-existing staleness** … which also
moves its data column (`i_au` data sd 0.5049 → 0.1239, something no model change can cause)."*
**That framing is incomplete.** Vintage staleness accounts for **1.85 %** of the move (the factor
`i_10y` shows); the remaining **factor of 4 is a units regression in a builder**, not staleness. The
register correctly ruled out a model cause and correctly deferred it; the diagnosis is now closed.
*(Register not edited — owned by a concurrent workflow.)*

---

## 4. IS THE CURRENT SERIES RIGHT OR WRONG?

**The CURRENT series is WRONG. The OLD series (sd 0.5049, cash/4) was RIGHT.** Not "both defensible" —
the current file is internally self-contradictory, so it cannot be a defensible measure of anything.
Four independent proofs, none relying on the other:

1. **Against the model's own steady state.** `i_ss = 1.0491` quarterly % (`au_pac.mod:1187`). Data
   `mean(i_au) = 0.2516`. Ratio 4.17. The observable and the state it is matched to are a factor of
   four apart.
2. **Against the sibling observable in the same file.** `i_10y` is on `/4` (mean 1.2036 → 4.81 % p.a.,
   correct). The implied 10y-minus-cash spread is **3.81 pp p.a.** — impossible for Australia. On the
   corrected scale it is 0.79 pp. (§2.5)
3. **Against the project's own ratified detector.** `forecast_currentvintage.m:122-126`'s units guard
   `|mean(i_au) − i_ss| < 0.6` **fails at 0.7975** on this file and **passes at 0.0426** on the
   ×4-corrected version. (§2.4)
4. **Against the documented convention.** `FORECASTING_DATA_UPDATE_GUIDE.md` Gotcha A is marked
   **"FIXED 2026-07-03"** and states the target scale is `i_au = au_irate = cash/4 ≈ i_ss`.
   `prepare_estimation_data.m:12,61` says the same. The on-disk file does not comply.

**Hypotheses explicitly TESTED AND REJECTED:**

| hypothesis | verdict | evidence |
|---|---|---|
| window now excludes the pre-1990s high-rate era | **REJECTED** | The window never included it. Both panels start **1993Q2**; the change was an *extension* to 2026Q1. `×16` max is still 7.50 % p.a., so the high-rate observations are present. |
| level-vs-change mix-up | **REJECTED** | `ar1 = 0.9810`, `sd(diff) = 0.0242 < sd(level) = 0.1239`. It is a level. |
| annual-vs-quarterly mix-up | **REJECTED as the *only* story, CONFIRMED as a *double* one** | It is not annual-vs-quarterly (that would be `/4`); it is `/16` — the quarterly conversion applied **twice**. |
| genuine ABS/RBA data revision | **REJECTED** | The RBA does not revise the cash rate target. `×16` reproduces the published target path exactly at both extremes. |
| different series (e.g. interbank vs target) | **REJECTED** | `×16` min/max = 0.10 / 7.50 = F1.1 `FIRMMCRT` target exactly. |
| units change / re-basing | **CONFIRMED** | §1.4 exact decomposition; §2.1 line-level source. |

---

## 5. RECOMMENDATION

### Recommendation: **FIX-AND-REGENERATE.** (Not revert. Not keep-and-disclose.)

**Decision rule applied.** The choice turns on one question — *was a committed live model parameter
estimated on the old series?* If yes, reverting is mandatory to preserve reproducibility of that
coefficient. **§3.1 answers NO, exhaustively and by construction** (zero `X.i_au` reads under `data/`;
the two cash-rate estimators read `dataset.csv`). Therefore no coefficient needs the old series, the
old series has no remaining claim on the tree, and the correct action is to make the *current* panel
comply with the *ratified* convention and re-run what consumed it. Second rule: **an internally
self-contradictory data file is never "disclosable"** — a file whose `i_au` and `i_10y` differ by 4×
cannot support *any* statement about rates, so disclosure is not an option even at low cost.

**Costs of each option:**

| option | cost | verdict |
|---|---|---|
| **REVERT** to the pre-Jul-25 panel | **NOT AVAILABLE.** The file is gitignored (§1.1); no version exists in history; `forecast_obsmap.m:16-19` already records it as *"not reproducible from raw inputs"* (`dataset.csv` ends 2025Q4 with `au_pi = NaN`). Would also forfeit the 2026Q1 jump-off that `9fb8378` deliberately landed. | **REJECT** |
| **KEEP-AND-DISCLOSE** | Cheapest in effort (~0). But leaves `i_au` and `i_10y` 4× apart in one file, leaves `forecast_conditional.m` imposing scenarios 4× larger than its own history, leaves the project's own ratified units guard in a failing state, and makes every cash-rate forecast and `i_au` OOS number permanently uninterpretable. Directly re-creates the *"silently-changed inputs propagate into confidently-asserted numbers"* pattern this project just spent a week closing. | **REJECT** |
| **FIX-AND-REGENERATE** | One-line change to a tracked builder + re-run two builders + regenerate the forecast/OOS/OPS artefacts (§3.3) and re-word the `i_au` OOS cells in the register. Bounded, and the *only* option that leaves the tree self-consistent. | **ADOPT** |

**Scoped fix (for the separate decision — NOT executed this pass):**

1. `data/build_from_manual.m:24` → `i_au_raw = M.au_cash_rate/4;` with the comment corrected to
   *"cash/4 — quarterly; the extra /4 was retired 2026-07-03 (0c89118 / Gotcha A)"*.
2. **Lift `forecast_currentvintage.m:122-126`'s units guard into `build_from_manual.m` (and into
   `prepare_estimation_data.m`)** so the write cannot succeed with a scale-class error. It is already
   falsification-tested — it fails on the bad panel (0.7975) and passes on the good one (0.0426).
   *This is the highest-value item: it is what would have caught the regression on 2026-07-25.*
3. Re-run `build_from_manual` → `build_u_meas_rep_observable` (order matters; the latter asserts the
   `u_meas_rep` round-trip and rewrites the first ten fields unchanged).
4. Regenerate, serialised (all regimes share `dynare/au_pac/`): `check_moments`, `run_ops_layer`,
   `forecast_backtest_mh`, `D26_oos_harness`, and any forecast report in §3.3. Expect `i_au` data sd
   `0.1239 → ≈0.4954` and the ratio `5.36 → ≈1.34`, i.e. **back inside the report's `[0.3, 3]` band**
   and back to the historically committed 1.35.
5. **Structural, to stop recurrence:** single-source the observable transforms so
   `prepare_estimation_data.m` and `build_from_manual.m` cannot disagree (one shared transform
   function taking a raw table), rather than two hand-copied implementations.
6. Re-word `research/open project issues.md:157-162` (staleness → units regression) and re-check the
   `i_au` OOS RMSE / RW-beat cells at `:52` and `:2117` once regenerated.

**Not recommended:** touching `dataset.csv`, `prepare_estimation_data.m:61`, `au_pac.mod`, or any
parameter. `prepare_estimation_data.m` is already correct; the model side is already correct; only
the manual-mode builder is wrong.

---

## Artefacts and hygiene

- **Deliverable (this file):** `/Users/davidstephan/Documents/AUSPAC/research/audits_reviews/provenance_2026-07-30/B_i_au_data_forensics.md`
- **Scratch probe (NOT in the repo, safe from `git add -A`):**
  `/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/c8eb04f8-b7df-4c4a-b179-c1fdde59ab8c/scratchpad/B_iau_probe.m`
- **Files read but NOT edited (owned by the concurrent workflow):** `research/open project issues.md`,
  `documentation/rdp/**`, `dynare/au_pac.mod`.
- **No data file changed, no estimator run, no Dynare run, no git write operation.**
