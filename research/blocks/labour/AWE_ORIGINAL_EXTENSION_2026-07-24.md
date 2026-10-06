# AWE Original Extension — CES Wage-Level Splice

**Date:** 2026-07-24
**Deliverable:** 2.5 — AWE Original backfill for pre-WPI wage levels
**Status:** COMPLETE

---

## 1. Background

`prepare_supply_data.m` section 5 previously read `data/abs_rba/abs_6302_awe.xlsx`, which contains
ABS 6302 Table 1 (Trend) series only, starting 2012-05-15 (28 biannual observations). The variable
`out.awe_lvl = log(awe)` is stored in `supply_data.mat` and consumed by `prepare_l2_data.m` lines
85-90 as a fallback for NaN WPI quarters in `log_W_fill`:

```matlab
log_W = S.wpi_lvl;
log_W_fill = log_W;
nan_wpi = isnan(log_W_fill);
log_W_fill(nan_wpi) = log_W_awe(nan_wpi);   % line 89
```

WPI (`wpi_lvl`) starts 1997Q3. The AWE Trend file started 2012Q2, so the pre-WPI window
1990Q1–1997Q2 (28 quarters) had `awe_lvl = NaN` throughout, making `log_W_fill` equally
NaN in that window. The CES wage-level splice was therefore missing all pre-1997 anchor data.

`prepare_supply_data_sector.m` (line 153) also reads `awe_lvl` from `supply_data.mat` for
the sector CES splice — same downstream path.

---

## 2. Download and File Verification

**Source:** ABS 6302.0, Table 3 (All Employees, Australia — Original)
**File stored at:** `data/abs_rba/abs_6302_awe_original.xlsx` (53 KB)

The file was available in the session scratchpad from A3's prior download and copied directly:

```
cp SCRATCHPAD/abs_6302_003.xlsx data/abs_rba/abs_6302_awe_original.xlsx
```

**Sheet structure:** Index, Data1, Enquiries (standard ABS time-series workbook layout)

**Series A85002157R confirmed:** Row 20 of the Index sheet and column 9 of Data1:

| Metadata row | Value |
|---|---|
| Description | Earnings; Persons; Total earnings |
| Series Type | Original |
| Series ID | A85002157R |
| Series Start | 1994-11-15 |
| Series End | 2025-11-15 |
| No. Obs | 63 |
| Frequency | Biannual (May / November) |
| Unit | $ |

First observation: 1994-11-15, value = **$542.4**
Last observation: 2025-11-15, value = **$1,562.4**

---

## 3. Quarterly Slots Newly Filled in `awe_lvl`

`align_to_q` maps biannual dates to the quarterly grid: May → Q2, November → Q4. Q1 and Q3
receive no value (biannual series provides no data at those points).

The pre-WPI gap in `log_W_fill` spans 1990Q1–1997Q2 (WPI first valid = 1997Q3). The AWE
Original series starts 1994-11-15. Slots filled for the first time:

| Quarter | Date | AWE Original ($) | log(AWE) |
|---------|------|----------------:|--------:|
| 1994Q4 | 1994-11-15 | 542.4 | 6.2960 |
| 1995Q2 | 1995-05-15 | 548.9 | 6.3079 |
| 1995Q4 | 1995-11-15 | 555.4 | 6.3197 |
| 1996Q2 | 1996-05-15 | 565.5 | 6.3377 |
| 1996Q4 | 1996-11-15 | 570.6 | 6.3467 |
| 1997Q2 | 1997-05-15 | 578.1 | 6.3597 |

In total the code change adds **35 new non-NaN slots** to `awe_lvl` (biannual Q2/Q4 points
1994Q4–2011Q4; verified by the builder rerun in §7). Of these, only the **6 pre-WPI slots
above (1994Q4–1997Q2) are downstream-active** — they are the only ones that propagate into
`log_W_fill`, because WPI is valid from 1997Q3 onward and `prepare_l2_data.m` line 89 consults
AWE only where WPI is NaN. The 29 slots 1997Q4–2011Q4 are filled in `awe_lvl` but inert.

Slots that remain NaN after this change:
- 1990Q1–1994Q3: before AWE Original series start (no data exists at this frequency)
- All Q1 and Q3 quarters in 1994–2012: biannual series only

---

## 4. Overlap Consistency Check (2012Q2 onwards)

The Trend (old file) and Original (new file) series cover the same post-2012 window. Full
comparison of the "Earnings; Persons; Total earnings" column across all 28 shared observations:

| Date | Trend ($) | Original ($) | Diff ($) | Diff (%) |
|------|----------:|-------------:|---------:|---------:|
| 2012-05 | 1054.3 | 1053.2 | -1.1 | -0.10% |
| 2012-11 | 1081.0 | 1081.3 | +0.3 | +0.03% |
| 2013-05 | 1103.4 | 1105.0 | +1.6 | +0.15% |
| 2013-11 | 1114.6 | 1114.2 | -0.4 | -0.04% |
| 2014-05 | 1122.5 | 1123.0 | +0.5 | +0.04% |
| 2014-11 | 1129.0 | 1128.7 | -0.3 | -0.03% |
| 2015-05 | 1136.7 | 1136.9 | +0.2 | +0.02% |
| 2015-11 | 1146.8 | 1145.7 | -1.1 | -0.10% |
| 2016-05 | 1158.9 | 1160.9 | +2.0 | +0.17% |
| 2016-11 | 1165.5 | 1163.5 | -2.0 | -0.17% |
| 2017-05 | 1178.2 | 1179.0 | +0.8 | +0.07% |
| 2017-11 | 1191.9 | 1191.5 | -0.4 | -0.03% |
| 2018-05 | 1207.7 | 1207.4 | -0.3 | -0.02% |
| 2018-11 | 1224.5 | 1225.3 | +0.8 | +0.07% |
| 2019-05 | 1239.1 | 1237.9 | -1.2 | -0.10% |
| 2019-11 | 1255.8 | 1257.0 | +1.2 | +0.10% |
| **2020-05** | **1268.0** | **1304.7** | **+36.7** | **+2.89%** |
| 2020-11 | 1281.9 | 1280.3 | -1.6 | -0.13% |
| 2021-05 | 1305.3 | 1305.8 | +0.5 | +0.04% |
| 2021-11 | 1327.6 | 1328.9 | +1.3 | +0.10% |
| 2022-05 | 1347.4 | 1344.7 | -2.7 | -0.20% |
| 2022-11 | 1376.1 | 1378.6 | +2.5 | +0.18% |
| 2023-05 | 1400.6 | 1399.1 | -1.5 | -0.11% |
| 2023-11 | 1434.5 | 1432.6 | -1.9 | -0.13% |
| 2024-05 | 1478.3 | 1480.9 | +2.6 | +0.18% |
| 2024-11 | 1511.9 | 1510.9 | -1.0 | -0.07% |
| 2025-05 | 1540.6 | 1542.3 | +1.7 | +0.11% |
| 2025-11 | 1563.2 | 1562.4 | -0.8 | -0.05% |

**Finding:** The two series agree within ±0.2% for all quarters **except 2020Q2 (+2.89%)**. The
2020Q2 divergence is attributable to the ABS Trend filter suppressing the COVID-era AWE spike
(wage compositional shift driven by concentrated job losses in low-wage sectors). The Original
series correctly captures this spike; the Trend smoothed it away. Using Original as primary is
the correct choice for both historical accuracy and pre-sample coverage.

`awe_lvl` in the post-2012 region is essentially unchanged (all differences < 0.2%) except
2020Q2, where `log_W_fill` is in the WPI-covered period anyway (WPI valid from 1997Q3), so
this difference has no effect on the CES splice fill path.

---

## 5. Code Change: `prepare_supply_data.m`

**File:** `/Users/davidstephan/Documents/AUSPAC/data/prepare_supply_data.m`
**Lines changed:** 173-217 (section 5, AWE block)

The original 9-line block has been replaced with a 44-line block that:

1. Reads `abs_6302_awe_original.xlsx` (Original, primary, A85002157R) via the existing `read_abs`
   function — the file structure is identical to other ABS workbooks so no new reader is needed.
2. Falls back gracefully (`warning` + all-NaN vector) if the file is absent.
3. Reads `abs_6302_awe.xlsx` (Trend, secondary) as before.
4. Splices: `awe = awe_orig; awe(isnan(awe)) = awe_trend(isnan(awe))`.
5. The final `awe` variable feeds `out.awe_lvl = log(awe)` at line 406 (unchanged).

No other files were modified.

---

## 6. Downstream Effects

### 6.1 `log_W_fill` in `prepare_l2_data.m` (CES wage-level splice)

- **Before:** `log_W_fill` was NaN for all of 1990Q1–1997Q2 (awe_lvl also NaN in that window)
- **After:** `log_W_fill` is non-NaN at 6 quarters: 1994Q4, 1995Q2, 1995Q4, 1996Q2, 1996Q4, 1997Q2
- The fill uses `log(AWE_original)` ≈ 6.296–6.360 (AWE levels $542–$578 per week)
- Quarters 1990Q1–1994Q3 and all Q1/Q3 within 1994–1997 remain NaN (biannual series limitation)

### 6.2 Sector CES (`prepare_supply_data_sector.m`)

- Line 153 reads `awe_lvl` from `supply_data.mat` — same 6 slots newly filled; effect is identical
  to the aggregate CES path

### 6.3 Wage-Phillips regression

- **Unaffected.** The wage-Phillips estimator uses AENA (average earnings per employee), not AWE.
  This was confirmed in the A3 report and is consistent with the 2026-07-23 MEMORY note:
  "theta_cost CLOSED by estimation — use AENA not AWE."

### 6.4 WPI-covered period (1997Q3 onwards)

- `log_W_fill = log_W (= wpi_lvl)` for all quarters where WPI is valid; AWE is not consulted
  here regardless. The 2020Q2 Trend-vs-Original divergence (+2.9%) therefore has **zero effect**
  on any estimated output.

---

## 7. Builder Rerun and Delta Attribution (2026-07-24, MATLAB R2026a)

`prepare_supply_data.m` was rerun (`matlab -sd data -batch "prepare_supply_data"`), regenerating
`dynare/supply_data.mat`. [stated] Builder log: Original read 63 obs/18 series, A85002157R matched
at col 9; spliced `awe` = 61 valid quarterly obs (was 26); summary line
`awe_lvl  61  1994-Oct  6.816  0.311`.

**Attribution run:** to isolate the effect of the code change from input-vintage drift, the OLD
builder code (git stash) was also rerun against the SAME current inputs, and the two `.mat`
outputs compared field-by-field [stated]:

| Field | Old code vs new code (same inputs) |
|---|---|
| `awe_lvl` | DIFF: 26 → 61 valid obs, +35 new points, max overlap diff 2.85e-2 (2020Q2) |
| all 14 other fields (`q_*`, `k_*`, `p_q_total_lvl`, `wpi_lvl`, `h_lvl`, `n_total_lvl`, `labour_force_lvl`, `urate`, `delta_q`, `nQ`) | IDENTICAL bit-for-bit |

The AWE splice change touches `awe_lvl` and nothing else.

**Vintage caveat** [stated]: the repo's previous `supply_data.mat` (built 10-Jul-2026) predates
commit `bf54952` ("ABS 5206 2026Q1 refresh", landed 2026-07-24 in a concurrent workflow), so the
regenerated `.mat` also absorbs that newer 5206 vintage: relative to the 10-Jul `.mat`,
`q_total_lvl`/`q_market_lvl` move by up to ~5e-4, `p_q_total_lvl` by up to ~2.2e-3, and `k_*` by
up to ~6e-5 in log levels. These deltas are the committed 5206 data refresh, **not** the AWE
change (see attribution table above). `supply_data.mat` is not git-tracked; the rerun brings it
in sync with the committed inputs.

**No estimator re-run performed** (per task rules — report-only on downstream deltas). The AWE
variable is used exclusively as a pre-sample fallback for 6 quarterly NaN slots in the CES
estimation pre-window (1994Q4–1997Q2); a future `estimate_ces_2026.m` /
`estimate_ces_2026_sector.m` rerun would see those 6 new `log_W_fill` anchor points (plus the
refreshed 5206 vintage) and could move `sigma_ces` / sector `sigma_nm` pins — that is a separate,
user-gated decision.

---

## 8. Files Created / Modified

| Path | Action |
|------|--------|
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6302_awe_original.xlsx` | NEW — ABS 6302 Table 3 Original, 53 KB |
| `/Users/davidstephan/Documents/AUSPAC/data/prepare_supply_data.m` | MODIFIED — section 5 (lines 173-216) |
| `/Users/davidstephan/Documents/AUSPAC/dynare/supply_data.mat` | REGENERATED — builder rerun (not git-tracked) |

No commits made. No Dynare files touched. No estimators re-run.
