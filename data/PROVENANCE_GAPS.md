# AUSPAC data provenance (derived intermediates)

Tracked from the 2026-06-22 deep data audit (`research/audits_reviews/DATA_AUDIT_2026-06-22.md`, findings FRX-1 / HGI-05 / PCC-2 / HD-2).
Status updated 2026-06-22 after a reconstruction pass: where a derived product could be reproduced from committed raw, a
**verified builder is now committed**; where it cannot, the **source series are identified** and the exact blocker is recorded.

## 1. Derived `au_*_q.csv` financial/price intermediates

| file | columns | feeds (au_pac.mod) | source (identified) | status |
|---|---|---|---|---|
| `au_domestic_deflators_q.csv` | `dfd_ipd`,`gne_ipd`,`gdp_ipd` | domestic-demand / GDP deflators | **ABS 5206 IPD: A2303726A (DFD), A2303727C (GNE), A2303730T (GDP)** — direct copy, SA | ✅ **CLOSED** — `build_domestic_deflators.py` reproduces the committed CSV **exactly** (max\|Δ\|=0, 266 rows), SA-asserted |
| `au_corporate_spreads_q.csv` | `s_A_10y_pp`,`s_BBB_10y_pp` | corp-bond spreads, NFC accelerator | **RBA F3 FNFYA10M / FNFYBBB10M (NFC A/BBB 10y yields) − CGS 10y**, quarterly mean of monthly | ⚠ source ID'd, **not byte-reproducible from committed raw**: the committed F2 CGS-10y (`FCMYGBAG10D`) starts 2013-05, but the spreads run from 2005Q1 → the original used a longer CGS-10y source not in the repo (e.g. an older F2 vintage / FRED IRLTLT01AUQ). Re-download the long CGS-10y to close. |
| `au_mortgage_rate_q.csv` | `mortgage_rate_ann_pct` | `omega_lh`,`spread_lh`,`rho_lh`, DSR | **RBA F5 FILRHLBVS** (Housing; Banks; Variable; Standard) and/or **F6** outstanding owner-occupied (`FLRHOO*`), monthly→quarterly, likely spliced F5→F6 ~2019 | ⚠ source ID'd; exact splice point + monthly→Q rule (mean vs eop) not pinned — needs the original splice method |
| `au_business_lending_rate_q.csv` | `blr_ann_pct` | corp/business loan-rate anchor | **RBA F5 small-business variable** (`FILRSBVRT`/`FILRSBVOO`), monthly→quarterly | ⚠ source ID'd; frozen vintage (ends 2019Q3); exact series + Q rule not pinned |
| `au_household_dsr_q.csv` | `DSR_frac`,`DSR_gap_pp` | `rho_DSR=0.29`,`d2y_ss=5.91`, DSR_gap | **debt-SERVICE ratio** (0.087–0.142). NOT RBA E2 (E2 = debt/income `BHFDDIT`, a different ratio). Most likely the **BIS household DSR for Australia** or an RBA construction; gap = HP-filter | ⚠ source UNCERTAIN (not in committed raw); DSR_gap = HP-gap of DSR_frac (λ unrecorded) |
| `au_nfc_leverage_q.csv` | `lev_gap_pp` | NFC leverage gap / accelerator | **ABS 5232 NFC balance sheet** (debt/equity or debt/assets), HP-detrended | ⚠ source family ID'd; exact ratio + HP-λ unrecorded |

**Closed:** `au_domestic_deflators_q` (builder committed + verified). **Open:** the 5 RBA/ABS-rate intermediates — sources now identified, but exact reproduction needs either a raw series absent from the repo (corporate spreads: long CGS-10y) or the original transform method (splice point, monthly→Q rule, HP-λ). The coefficients they feed remain plausible but not regenerable from committed code until those are pinned. **TODO:** re-download the long CGS-10y + record the F5/F6 splice + the DSR source (BIS?) + the NFC HP-λ, then add `build_financial_rates.py` mirroring `build_domestic_deflators.py`.

## 2. `house_price_history_long.csv` (ph_long) — HD-2

- **What:** a normalised long-history AU nominal house-price index, **1959Q3–2018Q2** (236 q), feeding `ph_gap` and the demand/credit first-stage **F = 432** identification.
- **Known:** the **post-2003Q3** portion is anchored to ABS 6416.0 RPPI (eight capital cities) per the paper; the splice chains growth at the 2003Q3 overlap. Added in commit **fb3357b** ("Phase H-N helpers") with **no source note**.
- **Pre-2003 source — UNVERIFIED from the repo.** Nothing in the codebase names it. The standard AU long-run quarterly house-price series spanning 1959+ are **Stapledon (2012), "Trends in Australian Housing Prices 1880–2010"** or an **RBA long-run house-price series** — one of these is the most likely origin, but this is **not confirmed**. **TODO:** confirm with the original author / by matching the pre-2003 path against Stapledon or the RBA series, then record the citation + Series-Type in the `ph_long` header.

## Note
None of the above are confirmed data ERRORS (unlike the fixed TX-F1 import wrong-series+Trend bug and the HGI-01 saving-denominator bug). They are reproducibility/provenance items: one is now fully closed (deflators), the rest have identified sources with the residual blocker documented.

## Estimation caveat: trade elasticities and missing penetration trends (S11, 2026-07-04)
ECB-MC's trade-volume ECMs carry deterministic TREND_AUX terms (import-penetration/globalisation
trends); AUSPAC imposes beta_x = beta_m_ne = 1 with constant drifts (g_x, g_m) instead —
BGP-consistent in simulation, but over history import penetration grew faster than absorption.
**Any future re-estimation of beta_x/beta_m_* on LEVELS data must include a deterministic trend
term, or the elasticity estimates will be biased upward** (they will absorb the penetration trend).
Source: research/comparators/ECBMC_COMPARISON_GAPS_VS_LEVELS_2026-07-04.md item T4/S11.
