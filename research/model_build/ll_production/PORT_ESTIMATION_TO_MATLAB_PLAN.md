# AUSPAC Estimation Port to MATLAB — Sequenced Porting Plan

> ## ✅ STATUS — COMPLETE 2026-06-10 · branch `estimation-to-matlab`
>
> | Phase | State | Commit |
> |---|---|---|
> | **0 — shared MATLAB infrastructure** (data loaders + numerics helpers) | ✅ DONE & VALIDATED (17/17 checks) | `17b46bb` |
> | **1 — Mining batch** (6 scripts incl. the `inventories_ecm` template) | ✅ DONE — all 6 BYTE-IDENTICAL; §5 harness `run_port_regression.m` shipped | `c27f330` |
> | **2 — Non-market batch** (`nmk_employment`, `nmk_gap`) | ✅ DONE — both BYTE-IDENTICAL | `3b0c684` |
> | **3 — Housing batch** (`houseinv_deflator_ecm`, `houseprice_ecm`, `housing_investment_structural`, `dwelling_supply`) | ✅ DONE — all 4 BYTE-IDENTICAL | `c212bc2` |
> | **4 — Exploratory/rejected** (`housing_wealth_consumption`, `coupling1_toti`, `mining_structural_tests`, `tot_fiscal_channels`) | ✅ DONE — 3 byte-identical + `coupling1_toti` numeric-PASS (one ±0.00000 sign-of-zero token, lstsq-vs-backslash noise on a ~1e-16 constant; within the 5e-5 tol) | — |
>
> **ALL 16 of 16 estimators ported & validated.** `run_port_regression` (all 16): 15 byte-identical, 1 numeric PASS. All `.py` retired to `data/pac_blocks/archive/` (provenance preserved, incl. the #15 intentional-bug history). The estimation layer is now **single-toolchain MATLAB R2026a (+ Dynare 7.0 for solving)** — no `openpyxl`/`scipy` runtime dependency remains (the only `.mat` input is read natively by `load`). `au_pac.mod` untouched throughout.
>
> **Re-run the full gate:** `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd('data/pac_blocks/matlab_io'); run_port_regression"`.
>
> **Port-discovered fix worth knowing:** `readcell` auto-parses ABS `D/MM/YYYY` CSV dates MONTH-FIRST (US), mislabelling every quarter — `load_abs_csv_col.m` therefore parses raw text day-first (caught by #13's cross-file quarter join; invisible to the template, which only used the joint NaN mask).

> Scope note (verified on disk 2026-06-09): `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/` currently holds **29** `estimate_*.m`, **16** `estimate_*.py`, **39** `results_*.txt`, and the helper library `/Users/davidstephan/Documents/AUSPAC/data/pac_helpers/` (`ols_with_se.m`, `lag1.m`, `lagn.m`, `build_block_var.m`, `build_block_var_p.m`, `compute_pv_term.m`, `solve_pac_chi_exact.m`). Survey prose saying "56 .m" overcounts — treat **29 existing .m** as the convention corpus. The `ols(y,X)→[b,t,r2,dw]` + `hp_trend(y,lam)` + `coerce`/`qavg` helpers in `estimate_rer_commodity.m`, and the hand-rolled EG-ADF (`p=4`, `t_eg`) in `estimate_consumption_deflator_ecm.m`, are all confirmed present and are the canonical templates.

---

## 1. Objective & scope

**Goal:** collapse the estimation layer from **MATLAB + Python + Dynare → MATLAB + Dynare**, so one toolchain (MATLAB R2026a / Dynare 7.0) covers both estimation and solving.

**In scope:** the **16** Python single-equation estimators in `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_*.py`. Each is plain hand-rolled `numpy` OLS/ECM (no `statsmodels`, no `scipy.optimize`), reads ABS/RBA Excel (`openpyxl`), CSV (`csv.DictReader`/`csv.reader`), and one `.mat` (`scipy.io.loadmat`), and writes a `results_*.txt` (none write `.mat`).

**Explicitly NOT in scope:** the model solver `au_pac.mod` and any `.mod`/Dynare machinery — untouched. We are porting only the single-equation estimation scripts.

**Acceptance:** each ported `.m` reproduces the **committed `results_*.txt`** (the regression-test target — these are the values pasted into `au_pac.mod`) to printed precision (4 dp on coeffs/t-stats/R²/DW; exact N).

---

## 2. Guiding principles

1. **Match the 29 existing `.m` estimators' conventions** — reuse `pac_helpers/ols_with_se.m`, the `hp_trend`/`ols` helpers from `estimate_rer_commodity.m`, and the EG-ADF block from `estimate_consumption_deflator_ecm.m`. Do **not** reinvent OLS or import the Econometrics Toolbox.
2. **`results_*.txt` is the golden file.** A port passes iff a diff shows only the generated-timestamp line changing (several files have no timestamp → exact byte match). Print to stdout **and** file with identical `fprintf` formatting, mirroring house style.
3. **Toolbox-free.** No `adftest`/`egcitest`/`hpfilter`/`fitlm`/`regress` — they change lag selection, CV tables, boundary handling, and would break the targets. Hand-roll everything (confirmed: none of the 16 `.py` uses a toolbox or a nonlinear solver).
4. **Do not "upgrade" the Python.** The Python ECMs use **plain classical OLS SE** in Step-1 cointegration (no HAC) — keep them plain even though the `.m` siblings (`consumption_deflator_ecm.m`) add Newey-West. Adding HAC would break the t-stats.
5. **Keep `.py` live until the `.m` validates**, then retire to `archive/`. No `.py` deletion until its target diff is green.
6. **LIVE first, exploratory last.** Distinguish estimators that set `au_pac.mod` coefficients (must reproduce) from reporting-only/rejected channels (lower priority).

---

## 3. Phase 0 — Shared MATLAB infrastructure (build FIRST)

Create a thin helper library so each port stays small. New files under `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/matlab_io/` (data loaders) and extensions under `/Users/davidstephan/Documents/AUSPAC/data/pac_helpers/` (numerics). All loaders return data keyed by integer `yq = year*4 + (quarter-1)` for trivial `intersect`/`sort`.

### 3a. Data-I/O helpers (`.../data/pac_blocks/matlab_io/`)

| File | Purpose | Mirrors Python |
|---|---|---|
| `auspac_root.m` | Return `'/Users/davidstephan/Documents/AUSPAC'` via `fileparts` x N of `mfilename('fullpath')`. | `ROOT = Path(__file__).resolve().parents[2]` |
| `load_macro_csv.m` | `[yq,vals]=load_macro_csv(file,colname)` for tidy CSVs (`dataset.csv`, `extended_dataset.csv`, `house_price_spliced.csv`, `dwelling_data_quarterly.csv`, `au_mortgage_rate_q.csv`, `mining_investment_quarterly_cvm.csv`, `market_sector_gva_splits.csv`, `market_sector_capital.csv`). `detectImportOptions`+`readtable`, `VariableNamingRule='preserve'`, `TreatAsMissing={'NaN','nan',''}`; pick column **by NAME**; parse date→`yq`; drop NaN. | `csv.DictReader`, named col, `qkey` |
| `load_abs_series.m` | `[yq,vals]=load_abs_series(file,sheet,mustHave,mustNot,need)` — **THE robust header-text matcher**. `readcell`; build per-column header = `strjoin` of non-missing cells rows 1:10; select the single col where `all(contains(hdr,mustHave))&all(contains(hdr,need))&~any(contains(hdr,mustNot))`; **assert numel==1**; read rows ≥11 where col1 is datetime & value numeric. Defaults `need={'$ Millions'}`, `mustNot={'Percentage','Trend','Contributions','Index Points','Revision'}`. **Primary ABS loader — immune to the Series-Type/Trend-vs-SA bug.** | `read_series()` in `estimate_nmk_gap.py`/`estimate_nmk_employment.py` |
| `load_abs_csv_col.m` | `[yq,vals]=load_abs_csv_col(file,colIndex1based)` for the **two** raw ABS CSV readers (`abs_5206_vol.csv`). `readcell`; locate the **Series-Type row** (col1=='Series Type', 1-based row 3); **assert `contains(seriesType{colIndex},'Seasonally Adjusted')`**; parse `DD/MM/YYYY`. Pass python-index+1 (118→119, 123→124, 86→87) — **verify against live `results_*.txt`**. | `csv.reader` + `rows[2]` SA guard |
| `load_commodity_quarterly.m` | `q=load_commodity_quarterly(file)` — `readcell(...,'Sheet','Data')`; rows where col1 datetime & col2 numeric; **col2 = GRCPAIAD A$** (verify Series-ID, never SDR/US$/Rural); group by `yq`; quarterly **mean**. Replaces the ~8-line monthly→quarter block in 6 scripts. | Family 2c |
| `load_abs_xlsx_col.m` | `[yq,vals]=load_abs_xlsx_col(file,sheet,colIndex1based,assertNeedle)` for the fixed-index xlsx readers that the Python hard-codes (`abs_5206_ipd.xlsx`, `abs_5206_taxes.xlsx`, `abs_5204_gfcf_by_industry.xlsx`). Reproduces the **"first match" / fixed-col + header-assert** behaviour; keeps the Series-Type record. | `find_col` first-match, `assert thdr[5]` |
| `load_rba_wide_csv.m` | `[yq,vals]=load_rba_wide_csv(file,headerRow,colNeedle)` — `readcell` with **`utf-8` BOM** handling, header-substring match, daily→quarter **mean**. (Only `rba_f11_exchange.csv`; see L2 gotcha — **must** reproduce the DD-Mmm-YYYY parse failure → empty set.) | Family 3b |
| `load_supply_sector.m` | `S=load_supply_sector()` → `load('/Users/davidstephan/Documents/AUSPAC/dynare/supply_data_sector.mat')`; also returns reconstructed grid `yq=1990*4+(0:nQ-1)` so callers don't re-hardcode 1990Q1. Use `*_lvl` (already-log) keys, **never** `*_level`. | Family 5 |
| `align_quarters.m` | `[yqc,idx...]=align_quarters(yq1,yq2,...)` → sorted intersection + per-series index maps. Replaces `keys=sorted(set(a)&set(b))`. | inner-join on quarter key |

> **Do NOT** port a loader for `rba_g02_commodity.csv` — it is a saved HTML error page, read by no estimator.

### 3b. Numerics helpers (`.../data/pac_helpers/`)

| File | Purpose | Reproduction risk it kills |
|---|---|---|
| `ols_full.m` | **Superset** of `ols_with_se.m`: returns struct `{b,se,tstat,R2,rss,n,dw,sd}` where `dw=sum(diff(e).^2)/(e'*e)`. **Leave `ols_with_se.m` untouched** (18 callers); optionally have it delegate to `ols_full`. Classical SE `s2=rss/(n-k)`, centred R². | DW missing from `ols_with_se` |
| `resid_sd.m` | `sd=resid_sd(e,n,k)` = `sqrt(sum((e-mean(e)).^2)/(n-k))` to match `np.std(e,ddof=k)`. Plus a `pop` flag for the **one** ddof-0 case (`sd_pdw` in `dwelling_supply`) → `std(eP,1)`. | **RISK #3 — the single most error-prone line.** numpy `std` ddof=0 default vs MATLAB ddof=1 default |
| `hp_filter.m` | `[trend,gap]=hp_filter(y,lam)` = `y-(I+lam*(D'*D))\y`, explicit `(n-2)×n` second-difference `D` rows `[1 -2 1]`, `lam=1600` default. **Two modes:** (i) Python "full finite series, no NaN interp" (most ports); (ii) MATLAB `hp_trend_local` valid-span+interp mode (only where a series has interior NaNs). Default to mode (i). | **RISK #2** — never `hpfilter()` |
| `eg_adf.m` | `t_eg=eg_adf(resid,p)`, `p=4` default, **no constant, no trend**, t on `resid(-1)` from plain `s2*inv(Z'Z)`. Copy verbatim from `estimate_consumption_deflator_ecm.m:38-40`. Document `< ~-3.4` as a comment, not a gate. | **RISK #1** — never `adftest`/`egcitest` |
| `ar_accum.m` | `a=ar_accum(x,rho)` = `filter(1,[1 -rho],x)` with zero IC (loop `a(t)=rho*a(t-1)+x(t)`, seed 0). `rho=0.92` commodity accumulator. | mining-inv / tot-fiscal comgap construction |
| `write_results.m` | `write_results(fid_or_path,lines)` — line-by-line `fprintf` writer; ports must reproduce the **specific** target's field widths (`%+.4f`/`%.4f`/`%8.4f`, t as `%.2f`/`%+.2f`). No `.mat` output (no `.py` calls `savemat`). | output-format contract |

> **Reuse, don't rebuild:** for `ols`/`hp_trend`/`coerce`/`qavg` you may simply call the existing local functions in `estimate_rer_commodity.m` (byte-identical math) for the commodity/mining ports. `ols_full`/`hp_filter` exist so the ECM/housing ports that need DW + ddof-k `sd` have one shared source.

---

## 4. Phases 1–5 — Porting batches

Batches are grouped by shared infra + the data files they touch. **Lead with one fully-worked template** (Batch 1's `estimate_inventories_ecm`) as the copy-paste pattern. Within each batch, port **LIVE producers first**.

### Master per-estimator table

| # | Script (`estimate_*.py`) | used_in_model | Live params | Method | Effort | Key gotcha |
|---|---|---|---|---|---|---|
| 1 | `inventories_ecm` | **live** | `rho_iv`, `psi_iv`, `eps_iv` | HP-gap AR(1)+accel OLS (×2) | S | 0-vs-1 col (→119/124); **mask-then-HP** order |
| 2 | `mining_employment_accelerator` | **live** | `n_q_m`, `a3_nem` | 2-reg growth OLS | S | `_lvl`=already-log; **no ×100**; synthetic 1990Q1 grid; `ols_with_se(X,y)` arg order |
| 3 | `mining_employment` | reporting-only | — | 3× growth OLS | S | no-const **R²=−0.014** (demeaned-SST formula); post-diff NaN mask |
| 4 | `mining_capital_elasticity` | **live** | `kappa_qk_m` | levels + growth OLS | S | use `*_lvl`; A$ col B; fabricated 1990Q1 grid; 18 leading NaN→n=126 |
| 5 | `mining_investment_ecm` | **live** | `b0_ibm`,`theta_ibm`,`sigma_ibm`,`b1_ibm`,`b3_ibm` | 2× ECM (gap-space) OLS | M | commodity=A$; AR(0.92) comgap; `sigma_ibm` hard-0; keys_full(151) vs keys_rate(125) |
| 6 | `mining_supply` | mixed | `rho_qm`, `delta_k_m` | 2× HP-gap OLS + PIM median | M | `psi_qm`→0 & block[2] **superseded** by #5; A3347277V col13; **2 comgaps on diff samples**; **no const** |
| 7 | `nmk_employment` | **live** | `n_q_nmk` | 1-reg diff OLS (+2 robustness) | S | GVA SA cols 156/157/158 (verify A2716192A/3C/4F); **sample cap 2025Q4→N=125**; `TIME_PERIOD` string parse |
| 8 | `nmk_gap` | mixed | `rho_nmk`, `eps_nmk` | HP-gap AR(1)+reg + 2 diag | S | `beta_nmk`→0; **`std(e,1)` ddof-0**; SA cols 156/157/158/162 + 86; no-const AR |
| 9 | `dwelling_supply` | mixed | `delta_h`,`kappa_qh`,`rho_pdw`,`rho_dw` | 4 estimators + PIM + HP | **L** | `psi_dw` reporting-only; **kappa=annual-growth** 0.9497; seeded+Denton PIM; FY June alignment; `(y,q)` dict joins |
| 10 | `houseinv_deflator_ecm` | **live** | `b_ECM_pih`, `omega_pih` | 2-step EG-ECM | S | dup-col **first match** (11/38/39); **plain OLS not HAC**; `OMEGA_USE`≠Step1b |
| 11 | `houseprice_ecm` | mixed | `rho_ph`,`alpha_ph_r`,`lambda_ph` | 1-step ECM OLS | S | **date-join start vs end months**; `alpha_ph_y`→0; **NOT** reporting-only (b_ph_ih live); DW inline |
| 12 | `housing_investment_structural` | mixed | `b_ph_ih`,`a_ih_i`,`a_ih_pi` | flex-accel growth OLS | M | **4 date formats**; `4*pi` real mort; signs perverse but live via `b_ph_ih`/`sigma_h` ratio |
| 13 | `housing_wealth_consumption` | rejected | — | growth OLS + HP | S | **0-vs-1 col 87/124** (csv-vs-xlsx); HP full-window no-interp; frozen N=112 |
| 14 | `coupling1_toti` | rejected | — | 5× HP-gap OLS | S | A$ col B; **HP after inner-join**; consumption `>0` filter→n=123; `lambda_toti`=0 in model |
| 15 | `mining_structural_tests` | mixed | `kappa_qk_m` (calibrated, not written from here) | 3× OLS (L1/L2/L3) | M | **L2 TWI date-parse must FAIL** (DD-Mmm-YYYY)→n=0 fallback; FY filters; restore `dataset.csv` |
| 16 | `tot_fiscal_channels` | rejected | — | 3× OLS + HP + AR(0.92) | M | **Trend cols** (taxes col F / vol col F); per-subsample HP/accum; `lambda_toti`=0 |

---

### Phase 1 — Mining block (highest LIVE density; commodity-xlsx + .mat infra)

**Scripts:** #1 `inventories_ecm`, #2 `mining_employment_accelerator`, #3 `mining_employment`, #4 `mining_capital_elasticity`, #5 `mining_investment_ecm`, #6 `mining_supply`.
**Live params fed:** `rho_iv/psi_iv/eps_iv`, `n_q_m/a3_nem`, `kappa_qk_m`, `b0_ibm/theta_ibm/sigma_ibm/b1_ibm/b3_ibm`, `rho_qm/delta_k_m`.
**Shared infra exercised:** `load_commodity_quarterly` (A$ col), `load_supply_sector` (1990Q1 grid, `*_lvl`), `ols`/`hp_trend` from `estimate_rer_commodity.m`, `ar_accum`.
**Order:** #1 (template) → #2 → #4 → #5 → #6 → #3 (reporting-only).

> **★ TEMPLATE ESTIMATOR — `estimate_inventories_ecm.m` (port end-to-end first).** Cleanest LIVE representative: 1 data source, 2 OLS, 1 HP filter, exact `rer_commodity.m` precedent. Steps:
> 1. `load_abs_csv_col(abs_5206_vol.csv, 119)` for CII and `(...,124)` for GDP, each with the `'Seasonally Adjusted'` Series-Type assert (Python 118/123 → MATLAB 119/124).
> 2. `mask = ~isnan(CII)&~isnan(GDP)`; **subset BOTH first**, *then* `hp_trend` (the 60 leading CII blanks → 206 contiguous pts; GDP HP-gap must use the CII-valid window, not its own 266-row history).
> 3. `iv_y=CII./GDP; iv_gap=100*(iv_y-hp_trend(iv_y,1600)); ygap=100*(log(GDP)-hp_trend(log(GDP),1600));`
> 4. Headline OLS `y=iv_gap(2:end)`, `X=[1, iv_gap(1:end-1), ygap(1:end-1)]` (N=205); AR(1)-only OLS too. `std(eps_iv)=sqrt(s2)` from the **headline** (=0.4830, **not** the AR-only 0.4960-equiv).
> 5. `write_results` to `results_inventories_ecm.txt`; diff vs committed (targets: rho_iv=0.3278, psi_iv=0.0228, eps_iv=0.4830, n=206/N=205).
> This establishes: column-index assert pattern, mask-then-HP order, headline-vs-robustness write-back, `write_results` formatting. Every later port copies this skeleton.

**Batch gotchas:** `_lvl` keys are already logs (#2/#4/#6 — never re-`log`); #2 keeps **raw log-diffs (no ×100)** unlike PAC scripts; #5/#6 build `comgap` **twice** on different samples (HP is endpoint-dependent — don't share one vector); #6 block[2] is **superseded** by #5 and `psi_qm` is zeroed — reproduce the txt but classify as not-live; commodity column is **A$/GRCPAIAD col B** everywhere (never SDR/US$).

### Phase 2 — Non-market (NMK) block (header-text matcher infra)

**Scripts:** #7 `nmk_employment`, #8 `nmk_gap`.
**Live params:** `n_q_nmk`; `rho_nmk`, `eps_nmk`.
**Shared infra:** `load_abs_series` (the robust header-substring matcher — this is the batch that proves it), `load_macro_csv` for the labour-account long CSV (`TIME_PERIOD='YYYY-Qn'` string parse — **not** datetime), `resid_sd`/`std(e,1)`.
**Order:** #7 → #8.
**Gotchas:** GVA SA cols (hardcode 156/157/158 [+162 for #8] / 86, **but validate Series-IDs** `A2716192A/A2716193C/A2716194F`, exclude `Trend`); #7 sample **caps at GVA's 2025Q4** → 125 diffs (not 127); #8 uses **`std(e,1)` (ddof-0)** for `eps_nmk`=0.824 and `beta_nmk`→0; no-intercept AR law.

### Phase 3 — Housing/dwelling block (ECM + EG-ADF + PIM infra)

**Scripts:** #10 `houseinv_deflator_ecm`, #11 `houseprice_ecm`, #12 `housing_investment_structural`, #9 `dwelling_supply`.
**Live params:** `b_ECM_pih/omega_pih`; `rho_ph/alpha_ph_r/lambda_ph`; `b_ph_ih/a_ih_i/a_ih_pi`; `delta_h/kappa_qh/rho_pdw/rho_dw`.
**Shared infra:** `eg_adf` (only #10 computes a `t_eg`), `hp_filter`, `ols_full` (DW + ddof-k sd), `load_abs_xlsx_col` (dup-col first match), the `(year,quarter)` dict-join.
**Order:** #10 (clean EG-ECM) → #11 → #12 → #9 (the **L**-effort 4-in-1, last).
**Gotchas:** #10 use **plain OLS not HAC** in Step-1 (diverge from `consumption_deflator_ecm.m`), `OMEGA_USE=clip(a_vapq/(a_vapq+a_m))=0.9626` ≠ Step1b convex 1.2802, dup-col **first match** (cols 11/38/39); #11 **join on `[year,quarter]`** (dataset quarter-START vs house-price quarter-END months) else empty overlap, `alpha_ph_y`→0, header "reporting-only" claim is **STALE** (`b_ph_ih=0.1152` makes it LIVE); #12 **4 different date parsers**, `4*pi` annualised real mortgage; #9 `kappa_qh`=**annual-growth** 0.9497, seeded+Denton-lite PIM, FY-June alignment, `psi_dw` reporting-only (model overrides to 0).

### Phase 4 — Exploratory / rejected / superseded (port last, completeness only)

**Scripts:** #13 `housing_wealth_consumption`, #14 `coupling1_toti`, #15 `mining_structural_tests`, #16 `tot_fiscal_channels`.
**Live params:** **none** (except #15's `kappa_qk_m`, which is **calibrated**, not written from this script's 0.159). These set **no** live coefficient — a mismatch cannot move IRFs; only the `results_*.txt` fidelity matters.
**Order:** #13 → #14 → #16 → #15.
**Gotchas:** #13 **0-vs-1 col 87/124** (csv-vs-xlsx, else grabs Govt-FCE/Stat-discrepancy), HP on full window no-interp, frozen N=112; #14 A$ col B, **HP after the inner-join**, consumption `>0`/finite filter → n=123, `lambda_toti`=0 in model; #15 **L2 must reproduce the TWI date-parse FAILURE** (DD-Mmm-YYYY vs expected YYYY-MM-DD → n=0 fallback branch — a *correctly* parsing port DIVERGES), restore `dataset.csv`, FY completeness filters (n=51/n=128); #16 reads the **Trend** columns (taxes col F `A2302706X`, vol col F `A2304206R`) — do not grab the SA/Original mirrors, per-subsample HP/accumulator recomputation.

> **Pre-flight for Phases 1–4:** confirm `/Users/davidstephan/Documents/AUSPAC/dataset.csv` is present (19 456 bytes, May 30); it exists now but project memory flags it as removed in `7995ce7` — if absent, `git show 7995ce7^:dataset.csv > dataset.csv` before running #5/#11/#12/#15/#16/#14.

---

## 5. Validation & acceptance

### Diff harness

Create `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/matlab_io/run_port_regression.m`:

1. For each ported `estimate_X.m`: run it, writing `results_X.matport.txt` (a sibling, not overwriting the committed file).
2. **Numeric diff** (not byte diff, to tolerate timestamp/whitespace): parse both files for `(label, value)` pairs (coeffs, t-stats, R², DW, std(eps), N) via regex; compare.
3. **Tolerance:** `|Δ| ≤ 5e-5` on every printed 4-dp number; **N must match exactly**. Run from the headless toolchain: `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd('data/pac_blocks/matlab_io'); run_port_regression"`.

### PASS criteria (go/no-go per estimator)

| Verdict | Condition |
|---|---|
| **PASS** | All numeric fields within tol; N exact; for LIVE producers the value(s) match what `au_pac.mod` carries. |
| **CONDITIONAL** | Reporting-only/rejected script matches all fields **except** a documented dead field (e.g. `lambda_toti` print blank in #16; `alpha_ph_y` reproduced but not in `.mod`) — acceptable. |
| **FAIL** | Any coeff/t/R²/DW off by >tol or N differs → isolate to RISK #1–4 (below) before retrying. |

### At-risk points → diagnostic routing

- **EG-ADF (#10)**: if `t_eg` ≠ −3.158 → you used `adftest`/`egcitest` or added a constant/trend. Use `eg_adf(resid,4)` (no det terms).
- **HP filter (anywhere)**: if gaps drift → you used `hpfilter()`. Use `hp_filter` mode (i) `(I+1600*D'D)\y`.
- **Residual std (#8,#11,#13,#9,#1)**: off by `sqrt(n/(n-1))` or `sqrt((n-k)/n)` → ddof flag wrong. Use `resid_sd(e,n,k)`; for `sd_pdw` use `std(eP,1)`.
- **Step-1 t-stats (#10)**: off → you copied the `.m` sibling's Newey-West. Use plain `ols_with_se`.
- **N wrong**: re-check sample alignment (the `(year,quarter)` inner-join, the NaN/`>0` filters, the synthetic 1990Q1 grid, the FY completeness filters) — these drive N and every coefficient.

---

## 6. Risks & mitigations

| Risk | Where it bites | Mitigation |
|---|---|---|
| **Toolbox substitution** (`adftest`/`egcitest`/`hpfilter`/`fitlm`) | #10 EG-ADF; all HP users | Hand-roll `eg_adf` (p=4, no det) + `hp_filter` `(I+1600 D'D)\y`; ban toolbox calls. |
| **Series-Type / Trend-vs-SA** (the documented IRF-oscillation bug) | #1/#7/#8/#13 SA cols; #16 deliberately Trend | Prefer `load_abs_series` header-text matcher with `'Seasonally Adjusted'`+`mustNot Trend`; for fixed-index readers keep the **Series-Type assert**. #16 is the **only** intentional Trend read — document it. |
| **Column off-by-one** (0-based Python → 1-based MATLAB) + dup-col first-match | #1 (119/124), #13 (87/124), #10 (11/38/39 first match), #16 (col F) | Convert python-idx+1; **assert header/Series-ID** at the chosen col; verify against committed `results_*.txt` before trusting. |
| **Residual-std ddof** (numpy ddof=0 default vs MATLAB ddof=1) | #1/#8/#9/#11/#13 | `resid_sd(e,n,k)`; `std(.,1)` for the ddof-0 case. **The single most error-prone line.** |
| **Sample alignment / provenance** | #5/#6 dual comgaps; #7 GVA-end cap; #9 FY/PIM; #11 start-vs-end months; #14 HP-after-join; #15 4-way intersect | Reproduce the exact `(year,quarter)` join, NaN/`>0` filters, and per-subsample HP/accumulator recomputation per script. |
| **Intentional Python bug must be preserved** | #15 L2 TWI date-parse (DD-Mmm-YYYY → n=0 fallback) | Port the **failing** parser (or hard-code the insufficient-history branch); a correct parser diverges from the committed file. |
| **Stale "reporting-only" labels** | #11 (`b_ph_ih=0.1152` makes it LIVE in IRFs) | Treat #11 as LIVE; don't down-prioritise. |
| **Superseded estimates** | #6 block[2] (overridden by #5); #3 (superseded by #2) | Reproduce txt, but classify as not-the-live-source so no one re-wires `au_pac.mod` from them. |
| **Missing `dataset.csv`** | #5/#11/#12/#14/#15/#16 | Pre-flight check; `git show 7995ce7^:dataset.csv > dataset.csv` if absent. |
| **Nonlinear solver seeds** | — | **None.** Confirmed no `scipy.optimize`/`fsolve`/`fminunc` needed anywhere; CES is analytic log-linear OLS. |
| **lstsq vs backslash** | all | Identical to ~1e-12 on these well-conditioned designs; well within 4-dp tol. |

---

## 7. Effort & sequencing summary

**Per-script effort:** S×11, M×4 (#5,#12,#15,#16), L×1 (#9). **Rough total ≈ Phase-0 infra (1–1.5 d) + ~6–8 d ports + ~1 d validation/retire.**

**Suggested order (LIVE-first):**

```
Phase 0  infra (loaders + ols_full/hp_filter/eg_adf/resid_sd/ar_accum/write_results)
Phase 1  #1(template) → #2 → #4 → #5 → #6 → #3        [mining; most LIVE]
Phase 2  #7 → #8                                       [nmk; header-matcher]
Phase 3  #10 → #11 → #12 → #9                          [housing; ECM/PIM]
Phase 4  #13 → #14 → #16 → #15                         [exploratory/rejected; optional]
```

**Parallelisable** (once Phase 0 lands): Phases 1, 2, 3 are independent (disjoint data + infra) → up to 3 streams. Phase 4 anytime after Phase 0. **Serial dependency:** only Phase 0 → everything; within Phase 1 the template (#1) should land before the rest so the skeleton is fixed.

**Earliest value:** Phases 1–3 reproduce **all live coefficients** in `au_pac.mod`. Phase 4 is completeness-only (zero live coefficients) and can be deferred or dropped if time-boxed.

---

## 8. Rollout / retirement

1. **Keep each `.py` until its `.m` passes** the regression harness (green numeric diff vs committed `results_*.txt`). No `.py` deletion before that.
2. On PASS, **move** the Python file to `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/archive/` (do not delete — preserves provenance and the documented intentional-bug history for #15). Leave the committed `results_*.txt` in place (still the regression target for the `.m`).
3. After **all 16** pass, **retire the Python runtime dependency**: drop `openpyxl`/`scipy` from any estimation-layer requirements; the only remaining `.mat` input (`dynare/supply_data_sector.mat`) is read natively by MATLAB `load`.
4. **Update docs/READMEs** that describe the estimation pipeline as MATLAB+Python: change to MATLAB-only, point at `matlab_io/` helpers and `run_port_regression.m`, and note that `estimate_*.py` are archived. Record in project memory that the estimation layer is now single-toolchain (MATLAB R2026a + Dynare 7.0).
5. **Do not touch** `au_pac.mod` or any solver/`.mod` file at any point — the solver remains the one Dynare/MATLAB component, now joined by a MATLAB-only estimation layer.