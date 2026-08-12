# B11-stamp-duty-elasticity

**Date:** 2026-07-24
**Analyst:** subagent (Sonnet 4.6)
**Status:** partial — key parameters confirmed or bounded from in-repo data; a_to_stamp and theta_stamp not estimable without missing series (specified below)

---

## Summary

This item evaluates whether the stamp-duty chain parameters in `au_pac.mod` can be
estimated from in-repo data. The chain in `au_pac.mod` (~lines 3428–3455, 3522, 4112–4127, 1889):

```
tau_stamp_gap -> to_gap -> {OTC (iotc_gap), d2y_gap -> DSR_gap}
             also: tau_stamp_gap -> ph_eq (capitalisation, theta_stamp)
```

Key parameters:

| Parameter       | Model value | Location (~line) | Role                                                |
|-----------------|-------------|-------------------|-----------------------------------------------------|
| `xriotc`        | 0.32        | 4112              | OTC / dwelling-investment ratio (PEER-A calibration) |
| `rho_tau_stamp` | 0.95        | 4113              | Stamp-duty rate-gap persistence                     |
| `rho_to`        | 0.75        | 4123              | Turnover gap persistence (structural mean-reversion)|
| `a_to_ph`       | 0.50        | 4124              | Turnover from house-price momentum (dln_ph)         |
| `a_to_stamp`    | 1.50        | 4125              | Turnover lock-in from stamp duty (KEY; CALIBRATED)  |
| `a_to_r`        | 0.50        | 4126              | Turnover from policy rate (affordability)           |
| `a_d2y_to`      | 0.10        | 4127              | Leverage (d2y) from turnover                        |
| `kappa_dsr_d2y` | 0.05        | 4122              | DSR response to leverage gap                        |
| `theta_stamp`   | 2.00        | 1889              | Capitalisation: stamp duty -> ph_eq (OTC-B)         |

[stated] All parameters except `xriotc` are marked CALIBRATED in mod-file comments.
[stated] The mod comment on `a_to_stamp` explicitly says "CALIBRATED conservative -- ESTIMATE vs Treasury lock-in elasticity".

---

## Data audit

### Available in-repo (confirmed)

| Series | File | ABS ID / RBA code | Coverage | Notes |
|--------|------|-------------------|----------|-------|
| OTC CVM SA (ownership transfer costs) | `data/abs_rba/abs_5206_vol.xlsx` Data1 col 92 | A2304099V | 1959Q3–2025Q4, N=266 | Confirmed via xlsx header read |
| Dwellings GFCF CVM SA | `data/abs_rba/abs_5206_vol.xlsx` Data1 col 91 | A2304098T | 1959Q3–2025Q4, N=266 | Same sheet |
| Taxes on financial and capital transactions (SA) | `data/abs_rba/abs_5206_taxes.xlsx` Data1 col 35 | A2302782A | 1972Q3–2025Q4, N=214 | Best available stamp-duty COLLECTIONS proxy; includes property conveyances + securities/financial transfer taxes |
| House price (spliced long series) | `data/house_price_history_long.csv` | — | 1959Q3–2018Q2, N=236 | [inferred] RPPI ABS 6416 + Stapledon pre-2003 |
| RPPI 8-city weighted average | `data/abs_rba/abs_6416_rppi.xlsx` | A83728455L (and `.csv`) | 2003Q3–2021Q4, N=74 | Not extended post-2021Q4 |
| Housing debt-to-income (RBA E2) | `data/abs_rba/rba_e2_data.csv` | BHFDDIH | 1988Q3–2025Q4, N=150 | Quarterly; RBA E2 "Housing debt to income" |
| Total value of dwellings by state | `data/abs_rba/abs_6432_643201.xlsx` | A83728603C+ | 2011Q3–2026Q1, N=59 per state | State-level nominal dwelling stock; no stamp-duty rate split |
| DSR (pre-computed gap) | `data/au_household_dsr_q.csv` | — | 1988Q2–2025Q4, N=151 | cols: YYYYQq, DSR_frac, DSR_gap_pp |

### Not available in-repo (confirmed absent)

- **ABS 5601.0** Lending Indicators (new housing loan commitments): `data/abs_rba/abs_5601*` — NOT FOUND.
  This is the canonical transaction-volume proxy for estimating `rho_to`, `a_to_ph`, `a_to_r`, `a_d2y_to`.
  The parsing code for this file already exists in `data/pac_blocks/estimate_leverage_d2y.m` lines 36–82
  but falls through with "ABS 5601 NOT FOUND".
- **ABS 5506.0** Taxation Revenue, Australia: NOT FOUND (Scout note confirmed). The substitute
  `abs_5206_taxes.xlsx` provides aggregate TFCT (A2302782A) but NOT a stamp-duty RATE series.
- **State stamp-duty RATE schedules**: Not in repo (proprietary/ATO). Needed for a_to_stamp
  identification via reform-episode IV.
- **CoreLogic / REIA quarterly transaction volumes**: Not in repo (proprietary licence).
- **`rba_f05_lending.xls`**: PRESENT but is an HTML error page (failed download).
  [stated] Confirmed by `file` command: "HTML document text, ASCII text."
  RBA F6 (`rba_f6_data.csv`) has housing variable rates but only from 2019Q1 (27 months,
  ~7 quarters — too short for a_to_r estimation).

---

## Identification caveat — OTC is a value, not a count

**ABS A2304099V "Ownership transfer costs"** records constant-price GFCF expenditure
(stamp duty paid + agent commissions + conveyancing fees). It conflates transaction
VOLUMES with property PRICE LEVELS: d(log OTC) ≈ d(log count) + d(log price per transaction).
Any regression using OTC as a proxy for `to_gap` cannot cleanly identify coefficients
defined against pure transaction counts. [stated] This is explicitly documented in
`data/pac_blocks/estimate_leverage_d2y.m` line 3.

The ABS TFCT series (A2302782A) is a COLLECTIONS outcome (how much stamp duty was actually
paid), not a RATE series (the statutory rate schedule). These are fundamentally different
objects: a booming market with fixed rates raises TFCT and OTC together, producing a
mechanical co-cyclical correlation that cannot identify the lock-in elasticity.

---

## Estimation results

All regressions: OLS. Detrending method noted per regression. Series confirmed by reading
ABS xlsx header rows directly in Python. All samples: quarterly, no seasonal adjustment
beyond what ABS provides (SA series used throughout).

### (1) xriotc: OTC / Dwelling-investment ratio

[stated] `inspect_otc.m` uses A2304099V / A2304098T from abs_5206_vol.xlsx Data1 cols 92/91.

Computed from ABS A2304099V / A2304098T (CVM SA, 1959Q3–2025Q4, N=266):

| Period | xriotc |
|--------|--------|
| Latest (2025Q4) | 0.319 |
| Last 4 quarters | 0.319, 0.307, 0.297, 0.291 |
| 2015–2025 mean (last 40q) | 0.283 |
| 2000–2025 mean (last 100q) | 0.310 |
| Full sample 1959–2025 | 0.449 |

**Assessment:** Model `xriotc=0.32` is anchored to the current-vintage latest ratio
(0.319). The mod comment states "A2304099V / A2304098T, latest" — confirmed to within
rounding. The declining full-sample mean (0.449 → 0.32 latest) reflects the long-run
structural fall in stamp-duty rates relative to dwelling construction costs. No change warranted.

### (2) Taxes on financial and capital transactions (TFCT) vs OTC

TFCT (A2302782A, abs_5206_taxes.xlsx col 35, SA, 1972Q3–2025Q4, N=214):

- Mean TFCT ($m nominal): rising from ~100 (1972) to ~9000 (2025)
- HP-1600 detrended gaps, common sample N=214

| Regression | b | t | R² |
|------------|---|---|----|
| OTC_gap ~ a + b·TFCT_gap (contemp) | 1.187 | 40.8 | 0.887 |
| OTC_gap ~ a + b·TFCT_gap(-1) | 1.294 | 61.6 | 0.947 |

The high R² and large positive coefficient reflects that TFCT and OTC are both driven by
the same property transaction cycle — a mechanical co-cyclical relationship. A high
correlation is expected and carries no causal identification of the stamp-duty RATE.

**Effective rate proxy test** — log(TFCT/OTC) as imputed effective rate in OTC gap
regression: coefficient near zero (t<0.1). The OTC volume appears in both numerator
(deflation of TFCT) and denominator, producing near-zero net correlation in gaps.
[inferred] This confirms a_to_stamp cannot be estimated from TFCT alone.

### (3) rho_to: Turnover gap persistence

Using HP-1600 gap of log(OTC CVM SA) as a turnover proxy (N=265, full 1959–2025 sample).

Note: log(OTC) with HP-1600 detrending leaves a near-unit-root gap (OTC trends slowly
at business-cycle frequencies). This is expected — HP-1600 is calibrated for real GDP
cycles; OTC moves on decade-long housing cycles.

| Method | rho_to OLS | t | N | Note |
|--------|------------|---|---|------|
| AR(1) of HP-1600 gap | 0.865 | 186 | 265 | Gap is near-unit-root |
| AR(1) of Hamilton(8,4) gap | 0.839 | 23.9 | 225 | More stationary |
| AR(1) of first differences | 0.330 | 5.4 | 264 | Pure stationarity, R²=0.10 |

Model `rho_to=0.75` lies below all OLS estimates. It is a **structural BK-feasibility
choice** (imposed mean-reversion to ensure `to_gap` is stationary and the Blanchard-Kahn
conditions hold), not an OLS estimate. This is appropriate — the model needs `to_gap` to
mean-revert for stability, and 0.75 is conservative relative to OLS.

### (4) a_to_ph: Turnover response to house-price momentum

Regression: `OTC_gap = const + rho·lag(OTC_gap) + a_to_ph·dln_ph(-1)` where dln_ph
is q/q log-growth of the spliced house price series (1959Q3–2018Q2).

| Method | a_to_ph OLS | t | N |
|--------|-------------|---|---|
| HP-1600 gap of OTC + HP-1600 gap of ph | 0.498 | 2.25 | 235 |
| Hamilton(8,4) gap of OTC + Hamilton gap of ph | 0.519 | 1.96 | 225 |
| First differences of log OTC | -0.077 | -0.44 | 235 |

The HP/Hamilton gap estimates give a_to_ph ≈ 0.50 with t-stats 2.0–2.2 (weakly
significant). The first-difference specification is insignificant, reflecting the
OTC value/price conflation: d(log OTC) already embeds house-price change, so regressing
it on d(log ph) is approximately regressing on itself.

**Assessment:** Model `a_to_ph=0.50` is SUPPORTED by the HP/Hamilton gap specifications.
Sign is correct (positive: price momentum → more transactions). Proxy contamination
precludes precise identification; the estimate is plausible but cannot be confirmed
against a pure transaction count. No promotion warranted.

### (5) a_to_stamp: NOT ESTIMABLE — key finding

[stated] The lock-in elasticity requires exogenous variation in the stamp-duty RATE.

- No quarterly rate series exists in-repo (TFCT is collections, not rate).
- The effective-rate proxy log(TFCT/OTC) is inert in gap regressions (t<0.1).
- Even with a rate series, endogeneity requires reform-episode IV (see Davidoff &
  Leigh 2013, *Economic Record*).
- No transaction count series is available; OTC value cannot isolate volume elasticity.

**Literature cross-check:**

The model's LR effect: `−a_to_stamp / (1 − rho_to) × tau_stamp_gap`

`tau_stamp_gap` is fraction-class (`eps_stamp` stderr=0.001; 1pp stamp duty = 0.01).

LR turnover change per 1pp stamp duty: `−1.50 × 0.01 / 0.25 = −6.0%`

Literature benchmarks (from `HOUSING_TURNOVER_UNIFICATION_SCOPING_2026-06-25.md`):
- [assumed] Davidoff & Leigh (2013): AU reform-episode; ~1–2% fewer transactions per 1pp duty rise
- [assumed] Henry Tax Review (2009) and RBA estimates: "~3% per 10% rate rise" (~1.2–1.5% per pp)
- [inferred] Model a_to_stamp=1.50 implies −6%/pp at LR. This is 3–6× the Davidoff & Leigh
  lower bound and may be at the high end of AU literature. The mod comment states
  "CALIBRATED conservative" — within the broad uncertainty range but at the upper end.

A range of a_to_stamp from 0.5 to 1.5 would span the literature (0.5→−2%/pp, 1.5→−6%/pp).
The model uses the top of this range. Reducing to 0.75–1.0 would be closer to the
Davidoff & Leigh point estimate; the current 1.50 is defensible as a "conservative" upper
bound for scenario purposes but is higher than most point estimates.

**This is the primary finding of B11: a_to_stamp=1.50 is at the upper end of the AU
empirical literature; the most defensible estimate would be in the range 0.75–1.00.
However, formal estimation requires ABS 5601 + state rate schedules.**

### (6) a_to_r: NOT ESTIMABLE from in-repo data

RBA F6 variable rate mortgage data starts 2019Q1 (N≈7 quarters with overlapping OTC).
Too short for any regression. [assumed-absent] No usable quarterly mortgage rate series
exists for the full 1990–2025 window.

### (7) rho_d2y and a_d2y_to: SUPPORTED via Hamilton filter

Regression: `d2y_gap = const + rho·lag(d2y_gap) + a_d2y_to·lag(OTC_gap)`

Using Hamilton(8,4) filter for log(BHFDDIH) housing debt-to-income and log(OTC CVM SA),
common sample 1988Q3–2025Q4, N=138 (losses due to Hamilton lag requirements).

| coef | OLS | t | Model |
|------|-----|---|-------|
| rho_d2y | 0.661 | 13.2 | 0.68 |
| a_d2y_to | 0.087 | 4.8 | 0.10 |
| R² | 0.727 | — | — |

[inferred] Model values are CONFIRMED in direction and order of magnitude.
- rho_d2y=0.68 matches OLS 0.661 closely (delta=−0.019). This is consistent with the
  mod-file comment "ESTIMATED (estimate_leverage_d2y.m, Hamilton filter t=10.1)".
- a_d2y_to=0.10 is ~15% above OLS 0.087. The OLS likely understates the true value
  because OTC-value underestimates pure transaction volumes. Model value plausible.

Note: HP-1600 detrending of d2y gives explosive rho (>1.7) because d2y is I(1) over
the full sample. Hamilton(8,4) is the correct detrending method for this series,
consistent with `estimate_leverage_d2y.m` line 27 which uses Hamilton.

### (8) kappa_dsr_d2y: NOT PRECISELY ESTIMABLE

Simple OLS of `DSR_gap ~ rho·lag(DSR_gap) + kappa·lag(d2y_gap)` with HP-1600 gaps
gives kappa ≈ 0.000 (t < 0.2) — the DSR gap dynamics are dominated by the rate leg
`(1−rho_DSR) × d2y_ss × (i_lh − i_ss_lh)`, which is not included in the simplified
two-variable spec. The model's kappa_dsr_d2y=0.05 is a calibrated secondary effect;
the rate leg absorbs the primary variation, making the leverage-level leg unidentifiable
in isolation.

---

## Identifiability matrix

| Parameter       | Model  | OLS (method)         | t-stat | N   | Delta | Verdict                                                      |
|-----------------|--------|----------------------|--------|-----|-------|--------------------------------------------------------------|
| `xriotc`        | 0.32   | 0.319 (latest ratio) | —      | 266 | −0.001 | CONFIRMED: within rounding of model comment                 |
| `rho_to`        | 0.75   | 0.865 (HP-1600 gap)  | 186    | 265 | +0.115 | STRUCTURAL CHOICE: OLS > model; imposed for BK stability     |
|                 |        | 0.839 (Hamilton 8,4) | 23.9   | 225 | +0.089 |                                                              |
| `a_to_ph`       | 0.50   | 0.498 (HP-1600 gap)  | 2.25   | 235 | −0.002 | SUPPORTED: proxy-contaminated but right sign+magnitude       |
|                 |        | 0.519 (Hamilton 8,4) | 1.96   | 225 | +0.019 |                                                              |
| `a_to_r`        | 0.50   | n.e.                 | —      | n.a.| —     | NOT ESTIMABLE: RBA F6 covers 2019Q1 only (N≈7q)             |
| `a_to_stamp`    | 1.50   | n.e.                 | —      | n.a.| —     | NOT ESTIMABLE: no rate series, no count series in-repo       |
|                 |        |                      |        |     |       | LR implies −6%/pp; Davidoff & Leigh suggest −1.5 to −2%/pp  |
|                 |        |                      |        |     |       | [inferred] model at upper end of AU literature               |
| `theta_stamp`   | 2.00   | n.e.                 | —      | n.a.| —     | NOT IDENTIFIABLE: needs DiD on state reform episodes         |
| `rho_d2y`       | 0.68   | 0.661 (Hamilton 8,4) | 13.2   | 138 | −0.019 | CONFIRMED: matches model comment "ESTIMATED via Ham. t=10.1" |
| `a_d2y_to`      | 0.10   | 0.087 (Hamilton 8,4) | 4.8    | 138 | −0.013 | SUPPORTED: OLS ~15% below model; proxy underestimates count |
| `kappa_dsr_d2y` | 0.05   | ≈0 (HP-1600, no rate)| <0.2   | 149 | —     | NOT ESTIMABLE in isolation; model rate leg dominates         |

---

## Missing series specification (to unblock full estimation)

### To estimate a_to_stamp (1.50) and a_to_r (0.50):

1. **ABS 5601.0 "Lending Indicators"**, Table 5: New Loan Commitments — Housing
   (owner-occupier, excluding refinancing; Series ID e.g. `HFLCIMMVS`).
   Drop as `data/abs_rba/abs_5601_lending.xlsx`. The parsing code in
   `data/pac_blocks/estimate_leverage_d2y.m` (lines 36–82) already handles this file
   and will run automatically when present. This provides a housing transaction count
   proxy (new loan commitments ≈ transaction volume × LTV).
   With this series, `rho_to`, `a_to_ph`, `a_to_r`, and `a_d2y_to` can all be estimated
   from the same regressions in `estimate_leverage_d2y.m`.

2. **State stamp-duty rate schedules** (annual, 1990–2024) from state budgets /
   ATO Taxation Statistics / Productivity Commission data.
   Identification strategy: reform episodes (NSW 2024 First Home Buyer choice, ACT
   2012–2032 phase-out, VIC 2021 concessions) provide IV variation in the rate while
   controlling for market conditions. Reference: Davidoff & Leigh (2013, *Economic
   Record*) for the standard AU approach.

   Alternatively: **ABS 5506.0 "Taxation Revenue, Australia"**, Table 8 or 9 (state
   own-source tax revenue by type including "Stamp duties on conveyances"), as annual
   data. Drop as `data/abs_rba/abs_5506_state_tax.xlsx`. This would give a COLLECTIONS
   proxy at state level, enabling a rate proxy via division by ABS 6432 dwelling stock
   values (already in repo at `data/abs_rba/abs_6432_643201.xlsx`, state-level quarterly
   from 2011Q3).

### To estimate theta_stamp (2.00):

A difference-in-differences design using:
- ABS 6416 RPPI by capital city (`data/abs_rba/abs_6416_rppi.xlsx`, already in repo;
  covers 2003Q3–2021Q4) as the house-price outcome.
- State reform episodes (rate schedule changes as the treatment).
- This is a research exercise beyond standard time-series estimation; it requires
  quarterly state-level stamp duty rates (see above) as the treatment variable.

---

## Promotion recommendation

**None.** Per hard rule 3, no values are written to `au_pac.mod`.

**Summary by parameter:**

- `xriotc=0.32`: CONFIRMED. Latest data (2025Q4) = 0.319. No change warranted.
- `rho_to=0.75`: OLS gives 0.84–0.87 (near-unit-root OTC gap). Model value is a
  structural BK-feasibility choice, not an OLS estimate. Appropriate as-is.
- `a_to_ph=0.50`: OLS ~0.50 under HP/Hamilton specs (t≈2). Supported. No change.
- `a_to_stamp=1.50`: NOT ESTIMABLE from in-repo data. Literature (Davidoff & Leigh 2013)
  implies LR effect of ~−1.5 to −2% per 1pp duty rise; model implies −6%/pp (upper end
  of AU range). If the intent is "conservative" (conservative = small negative effect,
  i.e. a small a_to_stamp), then 1.50 is actually at the UPPER end of the literature
  and overstates the lock-in effect relative to AU evidence. A value of 0.75–1.0 would be
  more consistent with Davidoff & Leigh. However, this cannot be promoted without a proper
  empirical estimate from ABS 5601 + rate schedules. Flag for future estimation.
- `theta_stamp=2.00`: NOT IDENTIFIABLE. Calibrated range −1.7%/pp at Q8 (verified in
  prior probe_stamp.m run per OTC_SCOPING_2026-06-25 report). Maintained.
- `rho_d2y=0.68`: CONFIRMED via Hamilton(8,4), delta=−0.019 vs OLS 0.661.
- `a_d2y_to=0.10`: SUPPORTED, delta=+0.013 vs OLS 0.087. Plausible upper bound given proxy contamination.
- `kappa_dsr_d2y=0.05`: NOT ESTIMABLE in isolation; model rate leg dominates.

---

## Caveats

1. [stated] OTC (A2304099V) is a GFCF expenditure value, not a transaction count.
   All OTC-based regressions conflate price and volume effects (documented in
   `estimate_leverage_d2y.m` line 3).

2. [inferred] Pre-1990 OTC data includes very-high-stamp-duty era dynamics (OTC/DW
   ratio up to 1.0) structurally different from the post-reform environment. Full-sample
   estimates should be interpreted with caution.

3. [assumed-absent] No quarterly stamp-duty RATE series exists for Australia at the
   national level in any in-repo file. The TFCT series (A2302782A) is a collections
   outcome, not a rate, and is inert as an effective-rate proxy (t<0.1 in rate regression).

4. [stated] `rba_f05_lending.xls` is an HTML error page (failed download), confirmed
   by `file` command. Re-download from RBA Statistics if lending-rate history is needed.

5. The TFCT series (col 35, A2302782A in abs_5206_taxes.xlsx) contains stamp duty on
   property conveyances plus financial/securities transfer taxes. It is dominated by
   property conveyances at cyclical frequencies (high contemporaneous correlation with
   OTC: R²=0.887) but cannot be used as a stamp-duty rate proxy.

6. a_to_stamp=1.50 implies a LR turnover reduction of 6% per 1pp stamp duty rise. While
   the model comments call this "conservative", it sits above the central estimate from
   Davidoff & Leigh (2013). Future estimation should target a range of 0.5–1.5 with
   the central estimate ≈0.75–1.0.
