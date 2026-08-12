# A2 — Saving-Ratio Denominator Fix (HGI-01)

**Date:** 2026-07-23 (re-verified 2026-07-24)
**Item:** A2-saving-denominator-fix  
**Status:** DONE — fix already applied before this task; verified by re-run; RDP App E updated.

---

## 1. Bug description (RDP App E.3 flag 2)

`estimate_sfc_saving_lite.m` used `A2302898C` ("TOTAL GROSS INCOME", Trend) as the
denominator of the household saving ratio, but labelled it in comments as "gross
disposable income". Total Gross Income (TGI) is not the same as Gross Disposable
Income (GDI): TGI does not net income taxes payable or secondary income payable, so
it is materially larger than GDI. The effect is that all saving-share weights
(w_sav_L, w_sav_T, w_sav_P, c_share_sav) were suppressed relative to GDI-denominated
shares, and the saving-ratio gap AR(1) root was inflated by Trend smoothing.

The correct series is `A2302939L` ("GROSS DISPOSABLE INCOME", Seasonally Adjusted),
which is present in `data/abs_rba/abs_5206_household_income.xlsx` at column 74.

---

## 2. Series verification

Confirmed from `abs_5206_household_income.xlsx` (Data1 sheet):

| Series ID    | Description (row 1)       | Type (row 3)         | Column (header-row index, 1-based) |
|---|---|---|---|
| A2302939L    | GROSS DISPOSABLE INCOME   | Seasonally Adjusted  | 75     |
| A2302898C    | TOTAL GROSS INCOME        | Trend                | 20     |
| A2302912L    | GROSS DISPOSABLE INCOME   | Trend                | 36     |

(Verified via MATLAB readcell on Data1 sheet row 10; values consistent with DATA_DICTIONARY.md.
The series-ID-based lookup in gs_masked does not use fixed column indices, so exact column
position does not affect the estimator.)

Sample mean comparison (aligned observations, n=266):
- A2302898C (TGI): mean $118,401m
- A2302939L (GDI): mean $90,588m
- TGI/GDI ratio: **1.265 (TGI is 26.5% larger on average)**

This 26.5% overstatement of the denominator directly suppressed every income-share
weight when A2302898C was in use.

---

## 3. Fix history (already applied)

The fix was applied in two commits:

**Commit 9061a61 (2026-06-22)** — HGI-01 partial fix: switched denominator from
`A2302898C` (Total Gross Income, Trend) to `A2302912L` (Trend GDI). Intermediate
step; numerator legs were still Trend.

**Commit cdaf997 (2026-07-10)** — SA consistency: switched denominator to `A2302939L`
(SA GDI) and all numerator legs to their SA equivalents (compensation `A2302915V`,
gross mixed income `A2302914T`). All six series in the saving identity are now
Seasonally Adjusted. The `gs_masked` helper (get_series wrapper) was also restored
after a mid-migration gap that had left the estimator run-failing.

The RDP Appendix E was written on 2026-07-20, after the fix, but still described
the bug as open. The RDP text has been corrected in this task.

---

## 4. Re-run results (post-fix, 2026-07-23)

Estimator: `data/pac_blocks/estimate_sfc_saving_lite.m`  
Command re-verified 2026-07-24: `/Applications/MATLAB_R2026a.app/bin/matlab -batch "addpath('data/pac_blocks'); addpath('data/pac_blocks/matlab_io'); addpath('data'); res = estimate_sfc_saving_lite(); exit(0);"`  
Sample: 1959:Q3–2025:Q4, n=266

```
=== Layer D-lite-1: household saving identity (ABS 5206, n=266, 1959Q3..2025Q4) ===
Shares of GROSS DISPOSABLE INCOME (avg):
   w_sav_L (labour comp+GMI)    = 0.896
   w_sav_T (transfers)          = 0.154
   w_sav_P (property)           = 0.132
   c_share_sav (consumption)    = 0.826
   mean saving ratio (1-C/GDI)  = 0.174
saving-ratio GAP AR(1) root     = 0.535
```

---

## 5. Coefficient deltas

| Parameter      | Pre-HGI-01 (A2302898C bug) | Post-fix (A2302939L) | Delta   | In au_pac.mod |
|---|---|---|---|---|
| w_sav_L        | 0.710                      | 0.896                | +0.186  | 0.896 [stated] |
| w_sav_T        | 0.120                      | 0.154                | +0.034  | 0.154 [stated] |
| w_sav_P        | 0.100                      | 0.132                | +0.032  | 0.132 [stated] |
| c_share_sav    | ~0.880 (anchored)          | 0.826                | -0.054  | 0.826 [stated] |
| sav_gap_ar1    | ~0.730 (Trend-inflated)    | 0.535                | -0.195  | not in .mod   |
| omega_sav      | 0.100 (calibrated)         | 0.100 (unchanged)    | 0.000   | 0.100 [stated] |

Note: Pre-fix values for w_sav_L/T/P are from DATA_AUDIT_2026-06-22.md §2.2 (predicted,
not directly measured from a re-run). The sav_gap_ar1 pre-fix value (~0.73) is from
DATA_AUDIT_2026-06-22.md §3.3. omega_sav is a separate calibration and is not an output
of estimate_sfc_saving_lite; it was not affected by the denominator fix.

The c_share_sav drop from ~0.88 to 0.826 deserves explanation: prior to the fix
c_share_sav was held anchored at 0.88 per the DATA_AUDIT_2026-06-22.md recommendation
("intentionally anchored 0.88 = 1−12% published saving ratio"). The cdaf997 commit
released this anchor and let the estimator compute c_share_sav from the corrected SA
sample, yielding 0.826 (mean saving ratio 17.4%, consistent with the ABS's own
long-run series back to 1959 which shows higher saving in earlier decades).

---

## 6. au_pac.mod state

Current values in `dynare/au_pac.mod` (lines 4216–4220):

```
w_sav_L     = 0.896;   // [SA re-pin 2026-07-10: was 0.899]
w_sav_T     = 0.154;   // [SA re-pin 2026-07-10: was 0.152]
w_sav_P     = 0.132;   // [SA re-pin 2026-07-10: was 0.129]
c_share_sav = 0.826;   // [SA re-pin 2026-07-10: was 0.88]
omega_sav   = 0.10;
```

The "was 0.899/0.152/0.129" in those comments refers to the intermediate state after
the partial HGI-01 fix (Trend GDI A2302912L) but before the full SA re-point (cdaf997).
The re-run in this task (0.8957/0.1540/0.1319/0.8258) rounds to exactly the values
already pinned in au_pac.mod. No parameter promotion is needed.

---

## 7. RDP update

`documentation/rdp/appendix/E_data.tex` lines 93–98 (the "Second" flag paragraph)
have been updated to reflect the corrected state: denominator now A2302939L (SA GDI),
corrected shares listed, sav_gap_ar1 drop from ~0.73 to 0.535 documented,
omega_sav=0.10 gate confirmed as holding. The stale description of A2302898C as
an active bug has been replaced with an accurate provenance note.

---

## 8. Promotion recommendation

No promotion needed. The fix is already applied in au_pac.mod (commit cdaf997, 2026-07-10).
The re-run exactly reproduces the pinned values (differences ≤0.001 due to rounding).
The only open item is the RDP documentation update, which has been applied in this task.
