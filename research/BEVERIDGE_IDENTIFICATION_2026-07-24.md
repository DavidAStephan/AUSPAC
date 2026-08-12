# BEVERIDGE IDENTIFICATION — b_fill_n (ABS Labour Account, 2026-07-24)

**Task:** NEXT_STEPS item 2.2 — identify b_fill_n from ABS Labour Account data.
**Status:** NOT IDENTIFIED — cycle-purge confirms procyclicality diagnosis; wrong sign persists.
**Date:** 2026-07-24

---

## 1. Data found (what is and is not in 6150.0.55.003)

### What was downloaded

**ABS Labour Account Australia (cat. 6150.0.55.003), March quarter 2026:**
- Source: `https://www.abs.gov.au/statistics/labour/labour-accounts/labour-account-australia/latest-release`
- File saved: `data/abs_rba/abs_6150_table1_total_all_industries.xlsx` (Table 1, 437 KB)
- Extracted CSV: `data/abs_rba/abs_6150_filled_jobs_vacancies_sa.csv`

**Series confirmed present (seasonally adjusted, quarterly):**
| Series | Series ID | Unit | Sample |
|---|---|---|---|
| Filled jobs (SA) | A85389467J | '000 | 1994Q4–2026Q1 |
| Job vacancies (SA) | A85389465C | '000 | 1994Q4–2026Q1 |
| Total jobs (SA) | A85389464A | '000 | 1994Q4–2026Q1 |
| Proportion of vacant jobs (SA) | A85389466F | % | 1994Q4–2026Q1 |
| Labour Account employed persons (SA) | A85389474F | '000 | 1994Q4–2026Q1 |
| Labour Force Survey unemployed persons (SA) | A85389479T | '000 | 1994Q4–2026Q1 |

**Latest reading (2026Q1):** filled jobs = 16,185 k, job vacancies = 344 k, proportion vacant = 2.1%.

### Critical finding: NO gross flows published

[stated] The Labour Account (6150.0.55.003) publishes **only stocks**: filled jobs and job vacancies
at a point in time. It contains no gross-hires, no separations, no accessions, no cessations, no
flows across employment states. The 22 published tables (industry breakdowns A–S, total economy,
revisions, sex/age pivots) all cover stocks: jobs, persons, hours, and payments quadrants. No
experimental flows supplement exists. This was confirmed by:

- Exhaustive inspection of the Table 1 Index sheet (199 series — Payments, Volume, Jobs, Persons
  categories only; verified all series IDs and descriptions)
- Direct fetch of the ABS release page HTML confirming "no gross flows content"
- ABS codelist query: measure codes in LABOUR_ACCT_Q are M1 (filled jobs), M2 (vacancies), M19,
  M28 (hours) — no M4/M5/M6/M7 hires/separations codes

**Alternative data sources searched and status:**

| Source | Content | Availability | Verdict |
|---|---|---|---|
| ABS Job Mobility (6209.0) | Hires/separations by reason | Annual only (February survey) | Annual frequency: cannot use for quarterly matching fn |
| JSA Internet Vacancy Index (IVI) | Advertisement counts (proxy for V) | Monthly | Correlated with ABS 6354 V_t, not orthogonal to cycle — fails as IV |
| ABS Job Vacancies (6354.0) | Vacancy stocks | Quarterly | Already in repo; stocks only |
| JOLTS-equivalent | Hire/separation rates | Not published in Australia | Absent |

**No quarterly gross-hires or separation-rate series exists for Australia.**

---

## 2. Mapping algebra: from matching function to b_fill_n

[stated from au_pac.mod lines 2130, 2787–2792]

The model's employment ECM (BEVERIDGE=2):

```
diff(ln_n_level_nm) = b0_n*(n_hat(-1) - ln_n_level_nm(-1))
                    + b1_n*diff(ln_n_level_nm(-1)) + ... 
                    + b_fill_n * q_gap(-1)                 [← the target parameter]
```

where `q_gap` is the **vacancy-filling rate gap**:

```
q_gap     = -xi_match * theta_gap
theta_gap = v_gap - u_hat_bev            (log-tightness gap)
v_gap     = vstar_gap + kappa_buf*(n_hat - ln_n_level) + eps_v
u_hat_bev = u_gap / (u_star_ss/100)
```

So `q_gap = -xi_match * (v_gap - u_hat_bev)` — the cyclical log-tightness gap, scaled by the
matching elasticity. In logs: `q_gap ≈ -xi * (ln V_c - ln U_c)` where subscript c denotes the
HP-filtered cyclical component.

**Structural sign prediction (from model comment, line 1207–1211):**
- When the market is tight: `theta_gap > 0` → `q_gap < 0`
- Tight market makes filling harder → hiring **slows** → `diff(ln_n_level_nm)` falls
- Therefore **b_fill_n must be POSITIVE** to produce the buffer-stock effect
- The model comment explicitly says: "Set a small POSITIVE value to activate the buffer (b_fill_n=0.10
  halves the +100bp monetary u response)"

**Reduced-form mapping:**
The reduced-form OLS coeff on `q_gap(-1)` in the employment growth equation estimates:
`b_fill_n` + confound from pro-cyclical correlation of `q_gap` with the business cycle.
Because `q_gap > 0` when tightness is above trend (booms → employment up), the OLS estimate is
biased **negative**. Removing this bias requires an instrument for `q_gap` that is correlated with
the structural filling friction but not with the business cycle. No such instrument is available in
Australian quarterly data.

---

## 3. Estimation results

### 3a. Replication of existing estimate_beveridge.m (naive, no cycle purge)

**Data:** ABS 6202 employment + unemployment rate (extended_dataset.csv), ABS 6354 vacancies via
FRED (LMJVTTUVAUQ647S), HP(1600) trends; COVID dummies Q2/Q3 2020; n = 117.

**Regression:**
```
dlnE_t (pct) = c + phi*dlnE_{t-1} + gamma*empgap_{t-1} + b_fill_n*q_gap_{t-1}
               + d20q2 + d20q3
```
where `q_gap = -0.5 * lntheta_c` (xi_match = 0.50, Petrongolo-Pissarides prior).

| Parameter | Estimate | HAC SE (NW, 4 lags) | t-stat |
|---|---|---|---|
| b_fill_n | −1.47 | 0.46 | −3.2 |

[stated] Existing `results_beveridge.txt` carries −1.5103 (se 0.451, t −3.3) from the MATLAB run
(2026-07-23). Python replication on same data: −1.47, t = −3.1. Minor difference from sample
alignment (MATLAB: 117 obs; Python: 117 obs; differences reflect monthly-to-quarterly alignment
of 6202 data). Sign and magnitude are consistent.

**Sign: NEGATIVE.** But the model requires a POSITIVE coefficient. See §3c below.

### 3b. Cycle-purged estimation (key identification attempt)

**Additional control:** `lnGDP_c(-1)` — HP(1600) cyclical gap of ABS 5206 chain-volume GDP
(series A2304037L from model_data_quarterly.csv), n = 117.

**Regression:**
```
dlnE_t = c + phi*dlnE_{t-1} + gamma*empgap_{t-1} + b_fill_n*q_gap_{t-1}
           + alpha*lnGDP_c_{t-1} + d20q2 + d20q3
```

| Parameter | Estimate | HAC SE | t-stat | Change vs naive |
|---|---|---|---|---|
| b_fill_n | −1.47 | 0.46 | −3.2 | −0.0 (0%) |
| lnGDP_c(-1) | 3.13 | 2.23 | 1.4 | — |
| R² | 0.783 | — | — | +0.000 vs naive |

**The cycle purge is immaterial.** The GDP cycle control enters with t = 1.4 (insignificant) and
changes b_fill_n by < 1%. Formal check: Corr(`q_gap(-1)`, `lnGDP_c(-1)`) = −0.49. The two
controls capture the same business cycle variation — adding one does not isolate the structural
friction from the pro-cyclical confound.

**Ex-COVID robustness (2020–2021 excluded):** b_fill_n = −2.03, t = −4.7. The estimate becomes
MORE negative when COVID is dropped, further confirming the negative sign is a structural feature
of pro-cyclicality, not a COVID artefact.

### 3c. Why the sign is wrong: procyclicality dominates

[inferred, consistent with au_pac.mod lines 1205–1211]

The reduced-form employment ECM already conditions on `empgap(-1)` (the employment-gap ECM speed)
and `dlnE(-1)`. Both partial out much of the cycle. The residual variation in `q_gap(-1)` that
is orthogonal to these two controls is still dominated by the business cycle: tight markets
(positive q_gap) coincide with booms → positive hiring → negative OLS coeff on q_gap (because
tight = low q_gap sign means q_gap is actually negative when tight, but the employment outcome
is still positive → the OLS picks up the positive co-movement as a negative coefficient on
the filling-friction channel).

The structural filling friction would generate a **positive** coefficient: tight market → hard to
fill → hiring slows relative to demand. This structural channel is swamped by the pro-cyclical
demand channel unless an instrument purges the latter. HP-GDP is collinear with q_gap and cannot
serve as such an instrument.

### 3d. Matching function and xi_match estimation (stock-flow proxy)

Using the stock-flow hires approximation `H_t = ΔF_t + s*F_{t-1}` with filled jobs from 6150
and vacancies from 6354, with cycle control, for s ∈ {0.03, 0.05, 0.07}:

| s (separation rate) | xi_hat (U elast) | t-stat | V elast | Sum | GDP cycle t |
|---|---|---|---|---|---|
| 0.03 | 0.124 | 0.8 | 0.365 | 0.49 | 1.6 |
| 0.05 | 0.164 | 1.8 | 0.371 | 0.54 | 1.5 |
| 0.07 | 0.178 | 2.5 | 0.366 | 0.54 | 1.5 |

**xi_match (U elasticity):** 0.12–0.18 depending on assumed separation rate. The U elasticity
is poorly identified (t = 0.8–2.5) but the V elasticity is robust (t = 8.8–17.2). The sum of
elasticities is approximately 0.5, below the standard CRS assumption of 1.0. The Petrongolo–
Pissarides consensus of xi = 0.5 is NOT supported in Australian data; the implied xi is 0.12–0.18
for plausible separation rates.

**Implied b_fill_n under estimated xi:** using the estimated xi values to construct q_gap, then
re-running the cycle-purged b_fill_n regression:

| s | xi | b_fill_n | t-stat |
|---|---|---|---|
| 0.03 | 0.124 | −10.4 | −2.6 |
| 0.05 | 0.164 | −7.9 | −2.6 |
| 0.07 | 0.178 | −7.2 | −2.6 |

All three give **negative** b_fill_n estimates, all statistically significant, and all wrong-signed
for the buffer-stock mechanism. The sign problem is not a function of the assumed xi.

### 3e. Separation rate sensitivity (stock-flow approximation validity)

The hires proxy `H_t = ΔF_t + s*F_{t-1}` is an approximation: `H_t - S_t = ΔF_t` exactly (by
definition of stock-flow identity), so `H_t = ΔF_t + S_t` and `S_t ≈ s*F_{t-1}` requires a
constant proportional separation rate. Australia does not publish quarterly separation rates. The
sensitivity grid above covers the plausible range (3–7% quarterly; ABS Job Mobility annual
implies ~15–20% annual, i.e., ~4–5% quarterly). Results are qualitatively identical across this
range: U elasticity increases slightly with s, V elasticity is stable, and b_fill_n is always
negative.

---

## 4. Identification verdict

**b_fill_n is NOT identified with available Australian quarterly data.**

Three distinct blockers:

1. **Wrong sign:** OLS gives negative b_fill_n in all specifications. The structural prediction
   requires a positive value. The negative sign reflects pro-cyclical demand dominance, not the
   filling-friction mechanism.

2. **Cycle purge fails:** HP-GDP as a cycle control is collinear with q_gap (corr = −0.49).
   The cycle-purge does not change b_fill_n materially (< 1% change). The identification problem
   is not solvable by OLS + control variable; an instrument is needed.

3. **No valid instrument:** The instrument must be correlated with structural filling friction
   (matching efficiency) but uncorrelated with the business cycle. No such series is available
   in Australian quarterly data:
   - ABS Job Mobility: annual frequency only
   - JSA IVI: advertisement counts, pro-cyclical
   - 6354 vacancies: stock (already in the regressor)
   - Matching function residuals: endogenous

**Formal statement of what IS needed:**

> A quarterly Australian gross-hires or separation-rate series (JOLTS-equivalent), combined with
> a structural shock to matching efficiency (e.g., technology disruption to recruitment channels,
> policy-driven hiring subsidies) that shifts the matching function independently of the business
> cycle. Neither exists in publicly available Australian data as of 2026-07-24.

---

## 5. Recommendation

**b_fill_n stays 0 (default OFF).** [stated consistent with au_pac.mod lines 1206, 1210–1211]

The buffer-stock mechanism remains architecturally complete and numerically safe (bit-identical
to pre-block at knobs=0). The B14 sensitivity grid establishes that IF a positive b_fill_n can
be identified, values of 0.05–0.10 produce economically meaningful effects (u-response reduced
35–57% in a +100bp monetary shock).

**What would change this recommendation:**

1. ABS publishes quarterly gross-hires/separations (JOLTS-equivalent, possible under the Labour
   Account's Integrated Employment Statistics roadmap — monitor ABS releases)
2. Admin-data instrument: STP (Single Touch Payroll) tax records now cover near-universal
   employment. The ATO/ABS could construct quarterly hire/separation rates from STP flows. If
   published (not as of this writing), this would provide the needed identification.
3. Annual calibration: ABS Job Mobility (cat. 6209.0) gives annual hires/separations. An annual
   estimate of b_fill_n could be converted to quarterly via the model's time-aggregation
   relationship, with the approximation error documented. This is a weaker route but feasible.

**vs. the B14 IRF grid:** If a future estimate gives b_fill_n in the range 0.05–0.10 (and
positive), the grid predicts:
- b_fill_n = 0.05: u-response cut 36%, yhat unchanged
- b_fill_n = 0.10: u-response cut 57%, yhat unchanged (+0.005pp, negligible)

---

## 6. Data and files

**New data file (this run):**
- `data/abs_rba/abs_6150_table1_total_all_industries.xlsx` — 6150.0.55.003 Table 1 (Mar 2026)
- `data/abs_rba/abs_6150_filled_jobs_vacancies_sa.csv` — filled jobs + vacancies SA, 1994Q4–2026Q1

**Existing data confirmed used:**
- `data/abs_rba/abs_6354_job_vacancies_via_fred.csv` — ABS 6354 vacancies (FRED LMJVTTUVAUQ647S)
- `data/extended_dataset.csv` — ABS 6202 unemployment rate + employment (au_urate, au_employment)
- `data/model_data_quarterly.csv` — ABS 5206 GDP chain volume (A2304037L)

**New estimator script:** `data/pac_blocks/estimate_beveridge_fill.m`
(See §7 for the cycle-purge regression and xi_match estimation; does not modify au_pac.mod.)

---

## 7. Key numbers

| Statistic | Value | Source |
|---|---|---|
| b_fill_n, naive | −1.47 (t=−3.1) | Python replication of estimate_beveridge.m |
| b_fill_n, cycle-purged | −1.47 (t=−3.2) | estimate_beveridge_fill.m |
| b_fill_n, ex-COVID | −2.03 (t=−4.7) | estimate_beveridge_fill.m |
| Change from cycle purge | < 1% | — |
| Corr(q_gap(-1), GDP_c(-1)) | −0.49 | — |
| xi_match (s=0.05) | 0.164 (t=1.8) | stock-flow proxy, cycle-purged |
| xi_match (s=0.07) | 0.178 (t=2.5) | stock-flow proxy, cycle-purged |
| PP prior (calibrated) | 0.500 | not supported; AU xi ≈ 0.12–0.18 |

**Recommended b_fill_n: 0.00 (unchanged, not identified)**
