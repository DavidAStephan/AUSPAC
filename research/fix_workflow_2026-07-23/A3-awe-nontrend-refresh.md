# A3 — AWE Non-Trend Refresh

**Date:** 2026-07-23 (adversarial-review repair pass: 2026-07-23 18:35; constrained-estimator audit: 2026-07-23 22:04)
**Status:** done (flag premise refuted; pre-existing dln_prod bug documented in both free-OLS and constrained scripts; production values confirmed as ESAT-BVAR independent, not from either buggy estimator)

---

## Summary

Flag E.3-4 claimed that "the pre-1997:Q3 wage fallback injects Henderson-TREND-only AWE growth (ABS 6302, A84990050R) into the wage-Phillips sample, smoothing exactly the high-frequency variation the slope is identified from."

**This premise does not hold in the current pipeline.** Full audit below. A pre-existing bug in `estimate_wage_phillips.m` — dividing log-level Q by log-level N before taking a further log — was identified and is documented; it does not change the production parameters.

---

## KEY NUMBERS

| Quantity | Value | Source |
|---|---|---|
| AWE Trend first date | 2012Q2 | supply_data.mat [stated] |
| AWE-filled WPI quarters | 0 | MATLAB run 2026-07-23 18:35 [stated] |
| pi_w std pre-1997 | 1.207 %/q | MATLAB run 2026-07-23 18:35 [stated] |
| pi_w std post-1997 | 0.748 %/q | MATLAB run 2026-07-23 18:35 [stated] |
| kappa_w corrected free-OLS (full, N=126) | 0.2596 | MATLAB run 2026-07-23 18:35, corrected dln_prod [stated] |
| kappa_w buggy free-OLS (stored file, N=126) | 0.3220 | results_wage_phillips.txt 10-Jul-2026 11:10:44 [stated] |
| kappa_w corrected constrained QP (N=126) | 0.0657 | MATLAB run_a3_constrained_v2.m 2026-07-23 22:04 [stated] |
| kappa_w buggy constrained QP (stored file) | 0.0322 | results_wage_phillips_constrained.txt 10-Jul-2026 [stated] |
| kappa_w production pre-rescale | 0.3432 | au_pac.mod line 1155 [stated] (ESAT-BVAR, not from either script) |
| delta kappa_w (corrected free-OLS vs production) | −0.084 | computed [stated] |
| lambda_w corrected free-OLS (full) | −0.1051 | MATLAB run 2026-07-23 18:35 [stated] |
| lambda_w corrected constrained QP (N=126) | 0.4979 | MATLAB run_a3_constrained_v2.m 2026-07-23 22:04 [stated] |
| lambda_w production | 0.356 | au_pac.mod line 1152 [stated] (ESAT-BVAR, not from constrained script) |

---

## 1. What A84990050R Actually Is

The local file `data/abs_rba/abs_6302_awe.xlsx` (Tab 1 = 6302001) contains **9 series, all Series Type = Trend** [stated: abs_6302_awe.xlsx row 3]. The series A84990050R (Earnings; Persons; Total earnings) is one of them.

Key metadata from Data1 sheet:
- Series Type: **Trend** (all 9 columns)
- Frequency: **Biannual** (Nov/May)
- Series Start: **2012-05-15** (datenum 41044)
- Series End: 2025-11-15
- No. of Obs: **28** (14 years × 2 per year)

This is confirmed by `get_series('A84990050R')`: first non-NaN = 2012Q2, 26 valid quarterly slots (averaged across the biannual periods).

---

## 2. AWE in the Supply Pipeline

`prepare_supply_data.m` reads A84990050R and stores it as `S.awe_lvl` in `dynare/supply_data.mat`. This feeds `estimate_ces_2026.m` and `estimate_ces_2026_sector.m` as a fallback for the WPI wage-level series (WPI starts 1997Q3; the intent was to fill pre-1997Q3 quarters).

**Audit result [stated, from MATLAB run 2026-07-23 18:35]:**
- `S.wpi_lvl` valid: 110 obs, first = 1997Q3
- `S.awe_lvl` valid: 26 obs, first = **2012Q2**
- Quarters where AWE fills WPI gap: **0**

The AWE Trend series starts 15 years after WPI starts. The pre-1997 wage-level window (1990Q1–1997Q2) is simply NaN in `log_W`. The Trend AWE never fills it. The `prepare_supply_data.m` comment documents this:

> "Audit 2026-05-11: the downloaded abs_6302_awe.xlsx contains ONLY Trend variants ... the SA variant is NOT present in the local workbook."

---

## 3. AWE in the Wage-Phillips Pipeline

The wage-Phillips estimator (`estimate_wage_phillips.m`, `estimate_wage_phillips_pv.m`) uses:
- **`pi_w`** from `estimation_data.mat` = quarterly growth of AENA per employee (COE A2302915V / employment), built in `prepare_estimation_data.m` [stated, line 79: `pi_w_raw = [NaN; diff(log(aena_raw))] * 100`]
- **`dln_prod`** from `supply_data.mat` — see Section 6 for the bug in its construction

**Neither series involves AWE at any point.**

COE (A2302915V) is available from 1959Q3 [stated, get_series confirmed]. The AENA pi_w covers the full estimation sample 1993Q2–2024Q4 without any pre-1997 gap or splicing.

---

## 4. Verification of Pre-1997 pi_w Character

**If the flag were correct**, the pre-1997 pi_w observations should be smoother (lower std) than post-1997. The opposite is true [stated, MATLAB run 2026-07-23 18:35]:

| Period | N obs in OLS | pi_w std (%/q) |
|---|---|---|
| Pre-1997 (1993Q2–1996Q4) | 15 | **1.207** |
| Post-1997 (1997Q1–2024Q4) | 112 | **0.748** |
| Full | 127 | 0.810 |

Sample values for 1993–1995 (raw, before demeaning) [stated, estimation_data.mat]:

| Quarter | pi_w (%/q) |
|---|---|
| 1993Q2 | +1.366 |
| 1993Q3 | −0.703 |
| 1993Q4 | +0.187 |
| 1994Q1 | +2.261 |
| 1994Q3 | −1.991 |
| 1995Q2 | −0.297 |

These swings of ±2–3%/q are characteristic of noisy AENA (bonus/redundancy/timing), not Trend smoothing.

---

## 5. Non-Trend AWE Availability (Download Attempt)

Three alternative ABS 6302 tables were tested via network (network was accessible 2026-07-23):

| URL (6302NNN.xlsx) | HTTP | Series Type | Series Start | N obs |
|---|---|---|---|---|
| 6302001 (Trend — current local file) | 200 | Trend | 2012-05-15 | 28 |
| **6302002** | 200 | **Seasonally Adjusted** | 2012-05-15 | 28 |
| **6302003** | 200 | **Original** | **1994-11-15** | **63** |
| 6302004 | 200 | (not inspected) | — | — |

Downloaded to scratchpad; SA (6302002) starts May 2012 — same limitation as Trend, no help.

**Original (6302003) starts November 1994, covering 6 pre-1997Q3 biannual observations:**

| Date | AWE Persons Total ($) |
|---|---|
| 1994-11-15 | 542.4 |
| 1995-05-15 | 548.9 |
| 1995-11-15 | 555.4 |
| 1996-05-15 | 565.5 |
| 1996-11-15 | 570.6 |
| 1997-05-15 | 578.1 |

**However**, this covers only the CES wage-level splice gap — and even there adds only 5 semiannual observations to the 1994Q4–1997Q2 window. It does not affect the wage-Phillips regression.

Series ID for Persons Total earnings, Original: **A85002157R** (col 10 of 6302003.xlsx Data1).

---

## 6. Pre-existing Bug in estimate_wage_phillips.m and Fresh Re-run

### 6a. The dln_prod construction bug

`estimate_wage_phillips.m` line 58 computes:

```matlab
prod_lvl = S.q_total_lvl ./ S.n_total_lvl;
dln_prod_arr = [NaN; diff(log(prod_lvl))*100];
```

However, from `prepare_supply_data.m`:
- Line 374: `out.q_total_lvl = log(q_total_vol);`  — already a log-level
- Line 382: `out.n_total_lvl = log(n_total_raw);`  — already a log-level

Dividing two log-levels gives `log_Q / log_N` (a ratio of logs, not a log-ratio), and then taking `log(...)` of that gives `log(log_Q / log_N)` — doubly logged. This produces a near-zero variable with tiny variance, whose coefficient inflates to ~6.2 in the regression to compensate (visible in the stored Jul 10 file: `dln_prod = 6.2274`).

The **correct** construction is `diff(S.q_total_lvl - S.n_total_lvl) * 100` = percentage log-change in labour productivity.

This bug is **pre-existing** — it predates A3 work and appears in the original script. The stored `results_wage_phillips.txt` (10-Jul-2026 11:10:44) reflects the buggy dln_prod.

**Important: the same dln_prod bug also exists in `estimate_wage_phillips_constrained.m`** (line 61–64 is identical). The constrained script builds `y = pi_w - pibar - dln_prod` and `X = [lag1(pi_w - pibar - dln_prod), pi_c - pibar, -u_hat]`, so the near-zero buggy dln_prod (std=0.055) barely shifts the centered variables — the formulation effectively becomes `y ≈ pi_w - pibar`. The constrained QP results (stored 10-Jul-2026: lambda_w=0.3858, kappa_w=0.0322) are therefore also artefacts of the bug. See Section 6d for corrected constrained results.

### 6b. Fresh verification run (2026-07-23 18:35)

A verified MATLAB run (`run_a3_verified.m`) was executed and saved to scratchpad `results_a3_verified.txt`. The run tests both the buggy and corrected dln_prod forms to confirm the source of the discrepancy.

**Run 2 — corrected dln_prod, full sample N=126:**

| Regressor | Estimate | SE | t |
|---|---|---|---|
| (intercept) | −1.3125 | 0.3192 | −4.11 |
| pi_w(−1) | −0.1051 | 0.0859 | −1.22 |
| pi_c | −0.3324 | 0.1363 | −2.44 |
| pibar_au | 2.1901 | 0.5316 | 4.12 |
| u_hat | −0.2596 | 0.1627 | −1.60 |
| dln_prod | 0.3410 | 0.1101 | 3.10 |

R² = 0.1744, N = 126. Recovered: lambda_w = −0.1051, kappa_w = 0.2596.

**Run 3 — buggy dln_prod (matches stored file):**

| Regressor | Estimate | SE | t |
|---|---|---|---|
| (intercept) | −1.2748 | 0.2964 | −4.30 |
| pi_w(−1) | −0.1096 | 0.0809 | −1.35 |
| pi_c | −0.1970 | 0.1336 | −1.47 |
| pibar_au | 2.0882 | 0.5009 | 4.17 |
| u_hat | −0.3220 | 0.1543 | −2.09 |
| dln_prod | 6.2274 | 1.2578 | 4.95 |

R² = 0.2597, N = 126. Recovered: lambda_w = −0.1096, kappa_w = 0.3220.

This **exactly reproduces** the stored `results_wage_phillips.txt` (10-Jul-2026 11:10:44: intercept=−1.2748, u_hat=−0.3220, dln_prod=6.2274, R²=0.2597, kappa_w=0.3220), confirming the stored file used the buggy `log(log_Q/log_N)` construction.

**Post-1997 subsample (corrected, N=112):**

| Parameter | Post-1997 | Full | Production |
|---|---|---|---|
| lambda_w | −0.0872 | −0.1051 | 0.356 |
| kappa_w | +0.2354 | +0.2596 | 0.3432 |
| R² | 0.2196 | 0.1744 | — |

### 6c. Interpretation

The 1993–1996 AENA pre-WPI observations (14–15 OLS-valid obs) shift the kappa slope from 0.235 to 0.260 — a modest widening of the sample, not a smooth-injection distortion. The effect is in the plausible direction (more noisy variation helps identify the slope).

The production `lambda_w = 0.356` comes from `estimate_wage_phillips_constrained.m` (constrained QP, structural form). The free-OLS lambda is −0.10 to −0.11 in both samples, reflecting AENA's genuine low persistence (au_pac.mod comment: "raw AENA AR(1)=0.06"). The production value is a calibrated-constrained estimate, not the free-OLS result.

**Which OLS kappa_w to report as the free-OLS benchmark?** The corrected dln_prod run (0.2596) is the correct specification; the stored-file kappa_w of 0.3220 is an artefact of the double-log bug. Both are below the production 0.3432; the delta on the corrected run is −0.084, on the buggy run −0.021. Neither triggers a promotion (see Section 8).

### 6d. Constrained estimator with corrected dln_prod (2026-07-23 22:04)

`estimate_wage_phillips_constrained.m` has the same dln_prod bug (line 61–64 identical). Run with corrected dln_prod (MATLAB run_a3_constrained_v2.m, 2026-07-23 22:04):

| Variant | lambda_w (constrained) | gamma_w (constrained) | kappa_w (constrained) | Active constraints |
|---|---|---|---|---|
| Buggy dln_prod (stored) | 0.3858 | 0.0000 | 0.0322 | [gamma>=0] |
| Corrected dln_prod | 0.4979 | 0.0000 | 0.0657 | [gamma>=0] |

Neither constrained kappa_w is anywhere near the production 0.3432 pre-rescale value. This confirms that **the production kappa_w does not originate from either script**. Per au_pac.mod line 1154–1163, kappa_w comes from the "ESAT-BVAR RE-LAND (2026-07-03 FINAL)": the contemporaneous slope 0.3432 was estimated independently and then rescaled through the pv_u_gap companion (34.32/0.0976 = 351.7). Similarly, lambda_w = 0.356 appears to be a calibrated-constrained target, not the direct QP output (which yields 0.3858 buggy / 0.4979 corrected).

**Implication**: fixing the dln_prod bug in the constrained script would change the stored `results_wage_phillips_constrained.{mat,txt}` files (lambda_w 0.3858→0.4979, kappa_w 0.0322→0.0657) but would not change the au_pac.mod production values, which are independently sourced from ESAT-BVAR.

---

## 7. Conclusions

| Claim | Finding |
|---|---|
| AWE Trend A84990050R fills pre-1997 wage-Phillips sample | [stated-refuted] AWE Trend starts 2012Q2; zero pre-1997 fill |
| Trend smoothing damps high-freq variation in pre-1997 pi_w | [stated-refuted] pi_w is pure AENA; pre-1997 std 1.207 > post-1997 std 0.748 |
| Non-Trend AWE not available locally | [stated] Confirmed — only Trend in local file |
| SA AWE available on ABS website | [stated] 6302002 exists but starts 2012Q2 — same limitation |
| Original AWE available on ABS website | [stated] 6302003 exists, starts 1994-11-15, 63 semi-annual obs |
| Original AWE would fix the wage-Phillips issue | [inferred] Moot — wage-Phillips uses AENA, not AWE |
| Original AWE would fix the CES wage-level splice | [inferred] Partially: adds 6 pre-WPI semiannual obs to CES log_W |
| dln_prod construction in estimate_wage_phillips.m is correct | [stated-refuted] Bug: divides log-levels Q/N and re-logs; stored file dln_prod=6.2274 is artefact |
| dln_prod construction in estimate_wage_phillips_constrained.m is correct | [stated-refuted] Same bug (lines 61–64 identical); constrained kappa_w=0.0322 is also an artefact |
| Stored results_wage_phillips.txt kappa_w=0.3220 is correct | [stated] Correct artefact of the buggy estimator; corrected free-OLS gives 0.2596 |
| Production kappa_w=0.3432 comes from estimate_wage_phillips_constrained.m | [inferred-refuted] Constrained script gives 0.0322 (buggy) / 0.0657 (corrected) — production value comes from ESAT-BVAR independently (au_pac.mod line 1154–1163) |

**Production parameters are NOT changed.** The flag's concern is not materialised in the current pipeline. The dln_prod bug affects both free-OLS and constrained scripts but the production values (lambda_w=0.356, kappa_w=351.7) are from the ESAT-BVAR RE-LAND (2026-07-03), which is a separate estimation path.

---

## 8. Promotion Recommendation

**None.** No parameter changes are warranted. The flag E.3-4 premise does not hold; no new data has been incorporated that would change production coefficients. The existing `lambda_w = 0.356`, `kappa_w = 351.7` (slope 0.3432 pre-rescale) stand on the documented constrained-OLS + PV-normalization basis.

**Recommended housekeeping (not promotions):**

1. **Fix the dln_prod bug in both scripts**: change line 61 of `estimate_wage_phillips_constrained.m` and line 58 of `estimate_wage_phillips.m` from `prod_lvl = S.q_total_lvl ./ S.n_total_lvl` + `diff(log(prod_lvl))*100` to `diff(S.q_total_lvl - S.n_total_lvl)*100`. In the free-OLS script this changes dln_prod coefficient from ~6.2 to ~0.34 and kappa_w from 0.3220 to 0.2596. In the constrained script it changes stored lambda_w from 0.3858 to 0.4979 and kappa_w from 0.0322 to 0.0657. Neither change affects au_pac.mod production values (those come from ESAT-BVAR independently).

2. **Optional CES data extension**: If a future maintainer wants to extend the CES wage-level series back to 1994Q4, the Original AWE (6302003, series A85002157R) is available on the ABS website. This would affect `estimate_ces_2026.m` / `estimate_ces_2026_sector.m` sigma estimation, NOT wage-Phillips.

3. **awe_lvl re-point**: If the CES extension is done, `prepare_supply_data.m`'s absxlsx manifest entry would need updating from the Trend-only 6302001 sheet to the Original 6302003 sheet (series key `A84990050R` → `A85002157R`, file → `abs_6302_003.xlsx`).

---

## Evidence artefacts

| Artefact | Location | Generated |
|---|---|---|
| MATLAB verified run output (free-OLS) | scratchpad/results_a3_verified.txt | 2026-07-23 18:35 |
| MATLAB script (free-OLS) | scratchpad/run_a3_verified.m | 2026-07-23 |
| MATLAB script (constrained check) | scratchpad/run_a3_constrained_v2.m | 2026-07-23 22:04 |
| SA AWE download | scratchpad/abs_6302_002.xlsx | 2026-07-23 |
| Original AWE download | scratchpad/abs_6302_003.xlsx | 2026-07-23 |
| Stored (buggy) free-OLS results | data/pac_blocks/results_wage_phillips.txt | 10-Jul-2026 11:10:44 |
| Stored (buggy) constrained results | data/pac_blocks/results_wage_phillips_constrained.txt | 10-Jul-2026 11:10:44 |
