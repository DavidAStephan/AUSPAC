# STAMP_DUTY_ELASTICITY_2026-07-24

**Date:** 2026-07-24 (revised same day: D&L unit conversion corrected; ABS 6432 T2 transfer
counts added; count-based regressions added)  
**Status:** COMPLETE — data retrieved, regressions run, recommendation issued; a_to_stamp NOT
formally estimable (no exogenous rate variation), but the count-based checks and the corrected
literature conversion both support KEEPING 1.50

---

## 1. Executive Summary

This deliverable extends B11 (see `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/B11-stamp-duty-elasticity.md`) with five new steps:

1. **ABS 5506.0 downloaded** — `55060DO001_202425.xlsx` retrieved from abs.gov.au (163 KB, genuine Excel, released 21-Apr-2026). Contains "Stamp duties on conveyances" for each state, annual, FY 2015-16 to 2024-25. Saved to `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5506_taxation.xlsx`.

2. **GFS quarterly (abs_5512)** — No stamp-duty or conveyances line found in any of the 17 sheets. The quarterly GFS reports operating-statement aggregates ("Taxation revenue" as a single line) and does not break out conveyance duty. [stated]

3. **NEW: quarterly transaction COUNTS found and downloaded** — ABS 6432.0 Table 2 ("Median Price and Number of Transfers, Capital City and Rest of State", `643202.xlsx`) carries genuine dwelling transfer counts, quarterly, national coverage 2003Q3–2026Q1. This falsifies the working assumption (task brief and B11) that no post-2018 ABS transfer-count series exists. Saved to `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6432_643202_transfers.xlsx`. B11's central blocker "no count series is available" is now PARTIALLY REMOVED (counts exist; a rate series still does not). [stated]

4. **Count-based regressions run** (§5A) — on TRUE transfer counts: `rho_to` OLS = 0.77 (t=10.6), validating the model's 0.75 far better than B11's OTC-value proxy (0.84–0.87); `a_to_ph` is NOT significant on true counts (t≈−0.5), suggesting B11's support for +0.50 was proxy contamination. Annual effective-duty-rate elasticity ≈ −0.6 to −0.9 but division-biased (upper bound only).

5. **Literature conversion CORRECTED** (§6) — Davidoff & Leigh (2013) report that a **10 per cent (proportional) increase in stamp duty** lowers turnover by 3% in year 1 and 6% if sustained over 3 years, i.e. an elasticity of −0.3 to −0.6 with respect to the duty amount — NOT "−1 to −2% per percentage point" as carried by B11 [stated, verified against the published abstract]. Converted to the model's per-percentage-point units at a 3.5–4% average effective rate, D&L imply −7.5% to −20% turnover per 1pp. The model's LR effect (−6%/pp; LR elasticity ≈ −0.21 to −0.24) is BELOW the D&L range — a_to_stamp=1.50 is genuinely conservative, and B11's suggestion to cut it to 0.75–1.0 (and this report's earlier draft range 0.375–0.75) rested on a unit-conversion error.

**Main finding:** a_to_stamp=1.50 is NOT formally estimable from available data (no exogenous rate variation), but the corrected literature comparison REVERSES B11's direction-of-error claim: 1.50 sits at or below the Davidoff & Leigh implied range, so the "CALIBRATED conservative" label is accurate. **Recommendation: KEEP 1.50** (§7).

---

## 2. ABS 5506.0 Download

### Status: SUCCESS

```
URL:  https://www.abs.gov.au/statistics/economy/government/taxation-revenue-australia/2024-25/55060DO001_202425.xlsx
File: /Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5506_taxation.xlsx
Size: 163 KB (genuine Excel, not HTML error page)
Date: 2026-07-24
```

[stated] A second data cube `55060DO002_202425.xlsx` also exists at abs.gov.au but was not downloaded (Table 2 of the landing page; likely the state detail supplement). The downloaded DO001 file already contains per-state breakdowns.

### Contents

`55060DO001_202425.xlsx` has 11 sheets:

| Sheet | Contents |
|-------|----------|
| Contents | Table of contents |
| Table_1 | Commonwealth Government taxation |
| Table_2–Table_9 | State and Local Government taxation by state (NSW, VIC, QLD, SA, WA, TAS, NT, ACT) |
| Table_10 | Total All States and Local Government |

Coverage: FY 2015-16 to 2024-25 (10 annual observations per series).

### Stamp Duties on Conveyances — All States ($m, nominal, FY)

[stated] Row 35 in each state table; "Stamp duties on conveyances" under "Taxes on financial and capital transactions."

| FY | NSW | VIC | QLD | SA | WA | TAS | NT | ACT | Total |
|----|----:|----:|----:|---:|---:|----:|---:|----:|------:|
| 2015-16 | 8,367 | 6,008 | 3,005 | 868 | 1,743 | 216 | 114 | 286 | 20,607 |
| 2016-17 | 8,968 | 6,350 | 3,278 | 843 | 1,497 | 231 | 103 | 316 | 21,586 |
| 2017-18 | 8,664 | 7,197 | 3,023 | 814 | 1,448 | 255 | 74 | 225 | 21,700 |
| 2018-19 | 6,875 | 6,292 | 3,195 | 750 | 1,097 | 249 | 79 | 248 | 18,784 |
| 2019-20 | 6,955 | 6,387 | 3,041 | 801 | 1,300 | 314 | 70 | 197 | 19,066 |
| 2020-21 | 9,608 | 6,622 | 3,954 | 1,012 | 2,090 | 348 | 91 | 246 | 23,970 |
| 2021-22 | 13,534 | 10,722 | 6,336 | 1,352 | 2,621 | 410 | 253 | 446 | 35,673 |
| 2022-23 | 9,712 | 8,998 | 5,240 | 1,210 | 2,448 | 364 | 171 | 392 | 28,535 |
| 2023-24 | 11,415 | 8,682 | 5,492 | 1,432 | 2,919 | 374 | 166 | 331 | 30,812 |
| 2024-25 | 12,224 | 9,433 | 6,918 | 1,609 | 3,378 | 364 | 192 | 330 | 34,447 |

### Cross-check: ABS 5506 vs ABS 5206 TFCT (A2302782A)

TFCT (ABS 5206 Table 22 col 35, A2302782A, SA, FY aggregated) vs 5506 stamp duties:

| FY | TFCT ($m) | SDC 5506 ($m) | SDC/TFCT |
|----|----------:|-------------:|--------:|
| 2015-16 | 22,560 | 20,607 | 91.3% |
| 2016-17 | 23,511 | 21,586 | 91.8% |
| 2017-18 | 22,928 | 21,700 | 94.6% |
| 2018-19 | 20,454 | 18,784 | 91.8% |
| 2019-20 | 20,351 | 19,066 | 93.7% |
| 2020-21 | 25,182 | 23,970 | 95.2% |
| 2021-22 | 37,138 | 35,673 | 96.1% |
| 2022-23 | 29,805 | 28,535 | 95.7% |
| 2023-24 | 32,147 | 30,812 | 95.9% |
| 2024-25 | 36,043 | 34,447 | 95.6% |

[stated] TFCT (A2302782A) is 91–96% stamp duties on conveyances. The non-SDC component (~4–9%) is securities transfer and financial transaction taxes. For practical purposes, TFCT ≈ SDC at the aggregate level. This confirms B11's characterisation of TFCT as a property stamp duty proxy. [stated]

---

## 3. GFS Quarterly (abs_5512_gfs_quarterly.xlsx)

[stated] Scanned all 17 sheets (Contents, Tables 1–14, Explanatory Notes) for the keywords "stamp", "conveyance", "property transfer", "transfer tax". Zero hits across 2,000 rows per sheet.

**Finding:** The quarterly GFS file does not contain a stamp-duty-on-conveyances line. It reports tax revenue at the broad GFS functional category level (total taxes on property, total taxes on financial and capital transactions) but does not break out the conveyances sub-line. [stated]

**Implication:** The ABS 5506 annual series (now in-repo) is the only available in-repo stamp duty on conveyances series; it is annual and covers only 10 years (2015-16 to 2024-25). It cannot be used for quarterly estimation.

---

## 4. B11 Key Findings (Summary)

Full analysis in `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/B11-stamp-duty-elasticity.md`.

### Parameter status from B11

| Parameter | Model | B11 verdict |
|-----------|-------|-------------|
| xriotc | 0.32 | CONFIRMED: data = 0.319 (2025Q4) |
| rho_to | 0.75 | STRUCTURAL CHOICE: OLS gives 0.84–0.87; 0.75 imposed for BK stability |
| a_to_ph | 0.50 | SUPPORTED: OLS ~0.50 (HP/Hamilton gap, t≈2) |
| a_to_stamp | 1.50 | NOT ESTIMABLE: no rate series, no count series in-repo |
| a_to_r | 0.50 | NOT ESTIMABLE: RBA F6 starts 2019Q1 only (N≈7q) |
| theta_stamp | 2.00 | NOT IDENTIFIABLE: requires DiD on state reform episodes |
| rho_d2y | 0.68 | CONFIRMED: Hamilton(8,4) OLS = 0.661 (t=13.2) |
| a_d2y_to | 0.10 | SUPPORTED: OLS = 0.087 (t=4.8); proxy contamination suggests underestimate |
| kappa_dsr_d2y | 0.05 | NOT ESTIMABLE in isolation: rate leg dominates |

### Core identification caveat (from B11)

[stated] ABS A2304099V "Ownership transfer costs" is GFCF expenditure (price × volume), not a transaction count. TFCT (A2302782A) is a collections outcome, not a rate schedule. Neither series can identify the lock-in elasticity (a_to_stamp) without exogenous variation in the stamp-duty rate.

---

## 5. Annual Elasticity Bound: TFCT vs House Prices

### Data sources

- **TFCT** (A2302782A): ABS 5206 Table 22 col 35, "Taxes on financial and capital transactions", SA, $m. Aggregated from quarterly to financial year (July–June sum). 1972Q3–2026Q1.
- **RPPI** ("Residential Property Price Index, Weighted average of eight capital cities"): ABS 6416, `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6416_rppi.csv`, Original series, quarterly 2003Q3–2021Q4. Aggregated to FY by simple mean.
- **SDC** (Stamp duties on conveyances, all states): ABS 5506 Table_10, `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5506_taxation.xlsx`, annual FY 2015-16 to 2024-25.

### Regression A: d(log TFCT) ~ a + b × d(log RPPI)

Annual first differences of logs, FY 2004-05 to 2021-22 (N=18 obs, limited by RPPI coverage).

| Coefficient | Estimate | t-stat | p-value |
|-------------|----------|--------|---------|
| Intercept | −0.079 | — | — |
| b (price elasticity of collections) | **2.654** | 6.04 | <0.0001 |
| R² | 0.695 | — | — |

### Regression B: d(log SDC_AllStates) ~ a + b × d(log RPPI)

ABS 5506 stamp duties on conveyances vs RPPI, overlapping FY 2016-17 to 2021-22 (N=6 obs).

| Coefficient | Estimate | t-stat | p-value |
|-------------|----------|--------|---------|
| b (price elasticity of collections) | **2.592** | 5.36 | 0.006 |
| R² | 0.878 | — | — |

### Interpretation

The collections elasticity of ~2.6 decomposes as:

```
d(log SDC) / d(log RPPI) ≈ d(log count) / d(log RPPI) + 1
```

assuming stamp-duty rates are approximately fixed (which is approximately true over this short period, though progressive rate structures mean the rate per dollar rises slightly with price). Under fixed rates:

```
implied volume elasticity = 2.6 - 1.0 = 1.6
```

This is the elasticity of TRANSACTION COUNTS to HOUSE PRICE LEVELS — not the same object as a_to_stamp, which is the elasticity of transaction counts to the STAMP DUTY RATE. The two are only connected through:

```
d(SDC) / d(tau) = count × price + tau × count × d(price)/d(tau) + tau × price × d(count)/d(tau)
```

Without an exogenous rate series, this system is unidentified. [stated]

**The collections elasticity therefore provides NO direct bound on a_to_stamp.** What it confirms is:

1. [stated] Property transaction volumes are strongly pro-cyclical with house prices (R²=0.695 to 0.878 at annual frequency).
2. [stated] TFCT is dominated by SDC on conveyances (91–96%). The two series are interchangeable for this purpose.
3. [inferred] A collections elasticity of 2.6 implies that a 1% rise in RPPI is associated with a ~2.6% rise in total stamp duty revenue — a mix of more transactions (~1.6% more) and higher duty per transaction (~1% mechanically from higher prices). This is plausible: it implies housing market activity is more cyclically sensitive than the price index alone.
4. [assumed-absent] There is no usable rate variation in the 2003–2021 sample to identify the price-vs-volume decomposition or the sensitivity to rate changes.

---

## 5A. NEW: True Transaction Counts (ABS 6432 Table 2) and Count-Based Regressions

### The series

[stated] ABS 6432.0 "Total Value of Dwellings", Table 2 (`643202.xlsx`, Mar-quarter-2026 release,
downloaded 2026-07-24 to `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6432_643202_transfers.xlsx`)
contains "Number of Established House Transfers" and "Number of Attached Dwelling Transfers" for
15 regions (8 capital cities + rest-of-state), quarterly Original, plus matching median prices.
Series IDs A83728543L (Sydney houses) … A83728572X (Canberra attached). National total (all 30
count series) is valid 2003Q3–2026Q1 (91 quarters). ABS notes ongoing revisions to recent
quarters ("Dwelling transfer counts and median prices" methodology page).

This is a genuine COUNT — it does not conflate volume with price the way the OTC value proxy
(A2304099V) does. It removes B11's "no transaction count series is available" blocker for every
parameter except a_to_stamp itself (which still needs rate variation).

National FY sums (counts; residential transaction value = Σ count × median price over the 30
region/type pairs):

| FY | Transfers (count) | Txn value ($bn) | SDC/txn value (%) |
|----|------------------:|----------------:|------------------:|
| 2015-16 | 487,070 | 253.8 | 8.12 |
| 2016-17 | 480,320 | 263.3 | 8.20 |
| 2017-18 | 464,626 | 260.7 | 8.32 |
| 2018-19 | 405,240 | 220.7 | 8.51 |
| 2019-20 | 433,301 | 246.1 | 7.75 |
| 2020-21 | 595,794 | 364.8 | 6.57 |
| 2021-22 | 597,237 | 417.2 | 8.55 |
| 2022-23 | 476,876 | 333.5 | 8.56 |
| 2023-24 | 533,518 | 401.4 | 7.68 |
| 2024-25 | 556,243 | 442.8 | 7.78 |

[inferred] The ~8% "effective rate" is far above the true statutory conveyance rate (~3.5–4.5% of
value) because the numerator (5506 SDC) covers ALL conveyances — commercial property, vacant
land, and non-6432-covered residential — while the denominator covers established houses +
attached dwellings only. The LEVEL is biased up ~2×; log-CHANGES are still informative up to
composition shifts.

### Count-based regressions (2026-07-24; estimator: `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_stamp_duty_turnover.m`, verified against an independent numpy implementation)

**(a) rho_to on TRUE counts** — AR(1) of Hamilton(8,4) gap of log national count:

| Sample | rho_to OLS | t | N |
|--------|-----------:|---:|---:|
| Full 2003Q3–2026Q1 | **0.771** | 10.6 | 79 |
| RPPI-overlap 2003Q3–2021Q4 | 0.785 | 9.1 | 61 |

[inferred] Model `rho_to=0.75` is now VALIDATED on a true count series — the count-based OLS
(0.77) sits essentially on the model value, where B11's OTC-value proxy gave 0.84–0.87 and had
to be excused as a "structural BK-feasibility choice". The excess persistence in B11's estimate
was proxy contamination (price trends embedded in the OTC value).

**(b) a_to_ph on TRUE counts** — count gap on lagged own gap + lagged q/q Δlog price:

| Price series | a_to_ph | t | N |
|--------------|--------:|---:|---:|
| RPPI 8-city (quality-adjusted, 2003Q3–2021Q4), numpy | −0.41 | −0.47 | 62 |
| RPPI 8-city, MATLAB estimator script | −0.53 | −0.59 | 63 |
| Avg transaction price (6432, per-% units ×100) | −0.54 | −1.59 | 79 |

(The numpy/MATLAB RPPI rows differ by one observation from csv date-parsing edge handling;
both give the same verdict. Regressions (a) and (c) match across implementations to 3
decimals.)

[inferred] On true counts the price-momentum leg is INSIGNIFICANT (and wrong-signed in point
estimate). B11's support for `a_to_ph=+0.50` (t≈2 on the OTC gap) is likely proxy contamination:
the OTC VALUE mechanically embeds prices, so regressing it on price growth partially regresses
price on itself. Caveats: shorter sample than B11 (2003+ vs 1959+), Hamilton filter consumes 12
obs, and the count gap is noisier than the OTC gap. Verdict: a_to_ph=0.50 is NOT confirmed on
counts; treat as calibrated. Not promotable either way without a longer count sample.

**(c) Annual effective-rate elasticity (division-biased upper bound)** — FY first differences,
`dlog(count)` on `dlog(SDC/txn value)`:

| Spec | b (elasticity) | t | N |
|------|---------------:|---:|---:|
| + Δlog avg price control | −0.92 | −4.1 | 9 |
| bivariate | −0.62 | −1.5 | 9 |

[stated] **DIVISION-BIAS WARNING:** the count enters the denominator of the effective rate, so
the OLS coefficient is mechanically pushed negative under measurement noise. These magnitudes
are UPPER BOUNDS (in absolute value) on the true elasticity, from 9 annual observations. They
are reported because they are the first count-based rate-elasticity numbers computable from
public AU data; they are NOT promotable. That said, they bracket the same range as Davidoff &
Leigh's published elasticities (−0.3 to −0.6, §6), which is a weak consistency check, not
identification.

---

## 6. Literature Comparison — CORRECTED Conversion

### What Davidoff & Leigh (2013) actually report

[stated — verified 2026-07-24 against the published abstract (Economic Record 89(286), 396–410;
working version at andrewleigh.org/pdf/StampDuty.pdf)]:

> "a 10 per cent increase in stamp duty lowers turnover by 3 per cent in the first year, and by
> 6 per cent if sustained over a 3 year period"

"10 per cent increase in stamp duty" is a PROPORTIONAL increase in the duty amount payable
(their IV is the log duty payable on a constant-quality house). This is an elasticity of
turnover with respect to the duty amount:

```
epsilon_1yr  = -0.3
epsilon_3yr  = -0.6   (sustained)
```

Since duty = rate × price, for a given house the elasticity with respect to the duty amount
equals the elasticity with respect to the RATE (proportional change). B11's rendering of D&L as
"~1–2% fewer transactions per 1pp duty rise" (tagged [assumed] in B11) confused a 10%
PROPORTIONAL duty increase with a percentage-point rate increase. An earlier draft of this
report inherited that error and compounded it into an implied range a_to_stamp ∈ [0.25, 0.75];
that range is WITHDRAWN.

### Correct conversion to model units

The model's LR effect per 1pp of tau_stamp_gap (fraction-class, 1pp = 0.01):

```
LR = -a_to_stamp × 0.01 / (1 - rho_to) = -1.50 × 0.01 / 0.25 = -6.0%  per 1pp
```

A 1pp rise in the effective conveyance rate, at an average effective rate r, is a proportional
duty increase of 0.01/r. D&L's implied per-pp effect:

| Average effective rate r | Δlog duty per 1pp | D&L 1yr (−0.3) | D&L 3yr (−0.6) |
|--------------------------|------------------:|---------------:|---------------:|
| 3.5% | +28.6% | −8.6% | −17.1% |
| 4.0% | +25.0% | −7.5% | −15.0% |

Equivalently in elasticity space: the model's LR elasticity = −6 × r = **−0.21 to −0.24** (at
r = 3.5–4%), versus D&L −0.3 (1yr) to −0.6 (3yr sustained).

| Object | Per-1pp LR effect | Elasticity |
|--------|------------------:|-----------:|
| Model (a_to_stamp=1.50, rho_to=0.75) | −6.0% | −0.21 to −0.24 |
| D&L 1yr | −7.5 to −8.6% | −0.30 |
| D&L 3yr sustained | −15 to −17% | −0.60 |
| This report's division-biased annual bound (§5A-c) | — | −0.6 to −0.9 (upper bound) |

[inferred] **The model's lock-in effect sits BELOW the Davidoff & Leigh range — roughly 70–80%
of their 1-year effect and ~35–40% of their sustained 3-year effect. The mod-file label
"CALIBRATED conservative" is accurate.** Matching D&L's 3-year sustained elasticity exactly
would require a_to_stamp ≈ 3.8–4.3 (at r=3.5–4%) — NOT recommended without AU count-based
estimation, but it bounds the direction: if anything, 1.50 understates the lock-in.

[stated] The earlier draft's "international evidence" table (Slemrod & Kopczuk 2001; Hilber &
Lyytikainen 2017 quoted at "−1.5 to −2%/pp") is withdrawn — those numbers could not be verified
against the underlying papers and the UK notch-design literature (e.g. Best & Kleven 2018;
Hilber & Lyytikäinen 2017) generally finds substantially LARGER transaction responses than
−2%/pp, consistent with the direction of the corrected D&L conversion. Only the D&L quote above
has been verified verbatim in this pass.

---

## 7. Recommendation

### a_to_stamp = 1.50: KEEP

| Scenario | a_to_stamp | LR per 1pp | LR elasticity | Basis |
|----------|-----------:|-----------:|--------------:|-------|
| D&L 1yr equivalent | ~1.9–2.1 | −7.5 to −8.6% | −0.30 | Verified D&L abstract, r=3.5–4% |
| **Current model** | **1.50** | **−6.0%** | **−0.21 to −0.24** | Calibrated (conservative) |
| D&L 3yr sustained equivalent | ~3.8–4.3 | −15 to −17% | −0.60 | Verified D&L abstract |
| B11 / earlier-draft proposal | 0.375–1.0 | −1.5 to −4% | −0.05 to −0.16 | WITHDRAWN — unit-conversion error |

**Recommended action: keep a_to_stamp = 1.50.** It is conservative relative to the only verified
AU reform-episode estimate (Davidoff & Leigh 2013) under the correct unit conversion. Do NOT cut
it to 0.375–0.75 as the earlier draft and B11 suggested — that range came from misreading D&L's
proportional duty increase as a percentage-point rate increase. Formal estimation (and any
promotion) still requires exogenous rate variation (§8). If a future revision is contemplated,
the D&L evidence points UP (toward 2–4), not down; given the model uses tau_stamp_gap for
scenario analysis, the conservative 1.50 is the right default.

Suggested mod-comment improvement (NOT applied — no au_pac.mod edits this session): cite
"Davidoff & Leigh (2013): elasticity −0.3 (1yr) to −0.6 (3yr) wrt duty amount; model LR
elasticity −0.21 to −0.24 at r=3.5–4% — conservative" instead of the bare "CALIBRATED
conservative".

### theta_stamp = 2.00: MAINTAIN

[assumed-absent] No estimable data exists for the capitalisation channel. Maintained at calibrated value.

---

## 8. Exact Specification to Unblock Formal Estimation

### To estimate a_to_stamp (and a_to_r, rho_to, a_to_ph more precisely):

**Minimum requirement:**
1. ~~Transaction volume proxy~~ **PARTIALLY RESOLVED THIS SESSION**: ABS 6432 Table 2 transfer
   counts (now in-repo, `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6432_643202_transfers.xlsx`,
   2003Q3–2026Q1) already provide a TRUE quarterly count — `rho_to` and `a_to_ph` have been
   re-checked on it (§5A). **ABS 5601.0 "Lending Indicators"** (Table 5, owner-occupier new loan
   commitments ex refinancing, as `data/abs_rba/abs_5601_lending.xlsx`; parsing code ready in
   `data/pac_blocks/estimate_leverage_d2y.m` lines 36–82) remains useful for (i) pre-2003
   history and (ii) `a_to_r` / `a_d2y_to` re-estimation, but is no longer the binding blocker
   for the count side.

**To additionally identify a_to_stamp (requires reform-episode IV):**

2. **State stamp-duty rate schedules** (annual, 1990–2024), from:
   - State budget papers (NSW, VIC, QLD, SA, WA, TAS, NT, ACT) — each publishes thresholds and rates
   - ATO Taxation Statistics: total stamp duty by state (annual, longer history than ABS 5506)
   - Productivity Commission reports on housing affordability (2004, 2011, 2022)

   Reform episodes usable for IV identification (exogenous rate changes):
   - **ACT phase-out (2012–2032)**: gradual elimination of conveyance stamp duty → natural experiment
   - **NSW 2023 First Home Buyer Choice**: opt-in annual property tax vs upfront stamp duty
   - **VIC 2021 concessions**: temporary stamp duty waiver on new homes < $1m

3. **Transaction count data** — RESOLVED for 2003Q3+ (ABS 6432 T2, in-repo). For pre-2003
   history (needed to span more duty-reform episodes):
   - ABS 5601.0 new loan commitments (above)
   - CoreLogic/REIA quarterly settled transactions by state (proprietary; would require licence)
   - State revenue office records (administrative data; requires FOI or Treasury collaboration)

**With ABS 5506 (now in-repo) + ABS 6432 dwelling stock (in-repo):**

An approximate effective rate proxy is now computable:

```
effective_rate_state_s_t ≈ SDC_s_t / (dwelling_stock_value_s_t × turnover_rate)
```

where `abs_6432_643201.xlsx` provides state-level nominal dwelling stock values from 2011Q3. This proxy is noisy (turnover rate unknown) but could support a crude panel regression across 8 states × 10 years = 80 observations. This is a PARTIAL unblocking — insufficient for precise identification but could bound the range. Requires state-level RPPI (ABS 6416 by capital city, already in `data/abs_rba/abs_6416_rppi.xlsx` for 2003Q3–2021Q4).

### To estimate theta_stamp (capitalisation channel):

Requires a difference-in-differences design:
- **Treatment**: exogenous stamp duty rate changes (state reform episodes above)
- **Outcome**: ABS 6416 RPPI by capital city (already in-repo: `data/abs_rba/abs_6416_rppi.xlsx`)
- **Sample**: 8 cities × 74 quarters = 592 obs (insufficient given only ~3 usable reform episodes; would need synthetic-control or event-study design)
- This is a research exercise beyond standard model estimation.

---

## 9. Data File Inventory

### New in-repo (added this session)

| File | Contents | Coverage | Notes |
|------|----------|----------|-------|
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5506_taxation.xlsx` | ABS 5506.0 DO001 — state taxation, including stamp duties on conveyances by state | FY 2015-16 to 2024-25 (annual) | Downloaded 2026-07-24; real Excel, 163 KB |
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6432_643202_transfers.xlsx` | ABS 6432.0 T2 — dwelling transfer COUNTS + median prices, 15 regions × {houses, attached} | 2002Q1–2026Q1 (national sum valid 2003Q3+), quarterly Original | Downloaded 2026-07-24 (Mar-qtr-2026 release); TRUE count series |
| `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_stamp_duty_turnover.m` | Count-based estimator: rho_to, a_to_ph, annual effective-rate elasticity (§5A) | — | New script; numbers verified against independent numpy implementation |

### Confirmed in-repo (relevant to stamp duty chain)

| File | Series | Coverage |
|------|--------|----------|
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5206_taxes.xlsx` | A2302782A TFCT (col 35) | 1972Q3–2026Q1, quarterly SA |
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_5206_vol.xlsx` | A2304099V OTC CVM SA (col 92) | 1959Q3–2025Q4 |
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6416_rppi.csv` | RPPI 8-city weighted avg | 2003Q3–2021Q4, quarterly |
| `/Users/davidstephan/Documents/AUSPAC/data/abs_rba/abs_6432_643201.xlsx` | Dwelling stock by state ($nominal) | 2011Q3–2026Q1 |
| `/Users/davidstephan/Documents/AUSPAC/data/au_household_dsr_q.csv` | DSR_gap (pre-computed) | 1988Q2–2025Q4 |

### Still absent (estimation blockers)

| File | Needed for | ABS catalogue |
|------|-----------|---------------|
| `data/abs_rba/abs_5601_lending.xlsx` | a_to_r, rho_to; transaction volume proxy | ABS 5601.0 Table 5 |
| State stamp-duty rate schedules | a_to_stamp identification (IV strategy) | State budgets / ATO |

---

## 10. Caveats

1. [stated] The collections elasticity (§5) cannot identify a_to_stamp. It measures the co-cyclical sensitivity of stamp duty revenues to house prices under approximately fixed rates — a completely different object from the lock-in elasticity of transaction volumes to rate changes.

2. [inferred] The ABS 5506 annual series (FY only, N=10) is too short for time-series identification of any parameter. Its value is as a cross-sectional panel enabler (8 states × 10 years) if state-level RPPI and a transaction count proxy are available.

3. [assumed-absent] No quarterly stamp-duty RATE series exists in-repo. The TFCT (A2302782A) and SDC from ABS 5506 are both COLLECTIONS outcomes, not rate schedules.

4. [stated] The Davidoff & Leigh conversion in B11 (and in this report's first draft) was WRONG:
   D&L's "10 per cent increase in stamp duty" is a proportional increase in the duty amount, not
   a percentage-point rate rise. Under the correct conversion (§6), a_to_stamp=1.50 is BELOW the
   D&L range, not 3–8× above it. Any downstream document citing B11's "0.75–1.0 would be closer
   to evidence" should be treated as superseded by this report.

4b. [inferred] The §5A annual effective-rate elasticity (−0.6 to −0.9) is division-biased (count
   in the rate denominator) and rests on N=9; it is a magnitude upper bound and a weak
   consistency check only — it cannot be promoted.

5. [stated] `rba_f05_lending.xls` in-repo is an HTML error page (confirmed by B11). The RBA F6 lending rate series (in-repo as `rba_f6_data.csv`) covers only 2019Q1 onward — too short for a_to_r estimation.

6. [stated] No changes have been made to `dynare/au_pac.mod`. No values are committed to the repository.
