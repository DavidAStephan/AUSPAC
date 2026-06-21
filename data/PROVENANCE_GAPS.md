# AUSPAC data provenance gaps (open TODOs)

Tracked from the 2026-06-22 deep data audit (`research/DATA_AUDIT_2026-06-22.md`, findings FRX-1 / HGI-05 / PCC-2 / HD-2).
These production data products are **load-bearing but have no committed builder / no recorded source**, so their
construction (raw series, monthly→quarterly rule, HP-λ, spread maturity-match, realized ABS/RBA Series Type) is **not
reproducible from committed code**. Listed here so the gap is explicit and actionable. Until closed, the coefficients they
feed are *asserted, not reproducible*.

## 1. Six derived `au_*_q.csv` financial intermediates — NO committed builder

| file | columns | consumed by | feeds (au_pac.mod) | inferred raw source (audit) | gap |
|---|---|---|---|---|---|
| `au_mortgage_rate_q.csv` | `mortgage_rate_ann_pct` | estimate_dsr_endogenous, estimate_mortgage_anchor, estimate_housing_* (9 scripts) | `omega_lh`, `spread_lh`, `rho_lh`, DSR | RBA F5 (housing lending rates), monthly→quarterly | builder absent; monthly→Q rule + Series Type unrecorded |
| `au_business_lending_rate_q.csv` | `blr_ann_pct` | estimate_corp_rate_anchor | corp/business loan rate anchor | RBA F5 (business lending rates) | builder absent |
| `au_corporate_spreads_q.csv` | `s_A_10y_pp`, `s_BBB_10y_pp` | estimate_nfc_leverage, estimate_nfc_accelerator | corp-bond spreads, NFC accelerator | RBA F3 (FNFYA10M / FNFYBBB10M over CGS) | builder absent; maturity-match unverified |
| `au_nfc_leverage_q.csv` | `lev_gap_pp` | estimate_nfc_leverage | NFC leverage gap / accelerator | ABS 5232 NFC balance sheet (debt/equity), HP-gapped | builder absent; **HP-λ for the gap unrecorded** |
| `au_household_dsr_q.csv` | `DSR_frac`, `DSR_gap_pp` | estimate_dsr_endogenous, estimate_credit_dsr | `rho_DSR=0.29`, `d2y_ss=5.91`, DSR_gap | RBA E2 (household DSR, BHFDDIT) | builder absent; HP-λ unrecorded |
| `au_domestic_deflators_q.csv` | `dfd_ipd`, `gne_ipd`, `gdp_ipd` | (prices block) | domestic-demand / GDP deflators | ABS 5206 IPD (A2303730T = GDP IPD verified) | builder absent; `dfd_ipd`/`gne_ipd` SA status inferred, not from recorded provenance |

**TODO:** commit a `build_financial_intermediates.{m,py}` that regenerates these six from the raw RBA F3/F5/E2 + ABS 5232/5206-IPD,
recording for each column the exact series ID, the monthly→quarterly aggregation rule (mean vs end-of-period), the HP-λ used for
the leverage/DSR gaps, the spread maturity-match, and the realized Series Type. (The only "writers" currently in the repo write
`results_*.txt`, not these CSVs.)

## 2. `house_price_history_long.csv` (ph_long) — partial provenance (HD-2)

- **Used for:** the `ph_gap` housing block; underpins the demand/credit first-stage **F = 432** identification claim (paper §4).
- **Known:** ABS 6416.0 (RPPI, eight capital cities) from **2003Q3** onward, spliced back to **1959Q3** with chained growth rates
  anchored at the 2003Q3 overlap (paper references + `build_house_price_extended.m`).
- **Gap:** the 1959Q3–2003Q2 tail is described only as "a long-history Australian house-price series" — the actual source
  (likely Stapledon's academic long-run series or an RBA occasional paper) is **unnamed**, and its Series Type / construction
  are unrecorded. **TODO:** name the pre-2003 source, record its citation + Series Type in the splice docstring.

## Note
These are documentation/reproducibility gaps, **not** confirmed data errors (unlike the fixed TX-F1 import wrong-series+Trend
bug and the HGI-01 saving-denominator bug). The coefficients they feed are plausibly correct; they are simply not regenerable
from committed code today.
