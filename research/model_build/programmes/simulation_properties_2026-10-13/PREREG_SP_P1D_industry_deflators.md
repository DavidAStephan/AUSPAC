<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-17 -->
# PREREG SP.P1d — quarterly current-price GVA and deflators for the model's five industry groups (principal: "download the annual nominal GVA
# data for all industries, interpolate to quarterly, then construct proper quarterly deflators for our industry groupings", 2026-10-17)

Written 2026-10-17 before the build. A DATA build only: no model file changes; whether the model reads the new deflators is the principal's later call.
Builder `data/build_industry_deflators_q.py` (Python, reads RAW files only), output `data/au_industry_deflators_q.csv`, report
`data/au_industry_deflators_q_report.txt`, token `INDUSTRY DEFLATORS: DONE`.

**Inputs (raw).** (1) ABS 5204.0 Table 5 (2024-25 release, downloaded 2026-10-17 to `data/abs_rba/abs_5204_gva_by_industry.xlsx`): ANNUAL
(financial-year) industry GVA at current prices and in chain volumes, 1959-60 to 2024-25, 19 divisions + ownership of dwellings + all industries.
(2) ABS 5206.0 Table 6 (`data/abs_rba/abs_5206_industry_gva.xlsx`): QUARTERLY industry GVA, chain volumes, seasonally adjusted (the quarterly accounts
publish no current-price industry GVA). (3) Within-year price indicators: GDP IPD (5206, `data/au_domestic_deflators_q.csv`); RBA I02 A$ commodity
sub-indices (`data/abs_rba/rba_i02_commodity.xlsx`, quarterly averages of monthly): non-rural for mining, rural for agriculture.

**Groups (the model's partition, `data/build_sector_va_panel.m`).** mining = B; agriculture = A; non-market = O + P + Q; dwellings = ownership of
dwellings; market = all industries − the four (a residual, as the volume panel's); total = all industries (GVA at basic prices).

**Method.** Per group g: quarterly nominal indicator X = V(5206 SA volume) × I (price indicator: mining non-rural A$, agriculture rural A$, the other
three and total the GDP IPD); Denton–Cholette proportional first-difference benchmarking of X to the 5204 financial-year current-price totals
(FY = Q3..Q2), 1993-94 onward; the four quarters 2025Q3–2026Q2 (FY 2025-26, not yet published annually) are EXTRAPOLATED with the benchmark/indicator
ratio held at its last value (the Denton convention) and flagged. Market nominal = total − the four (so the five add up exactly); deflator = nominal /
volume (market volume = total − the four, the panel's residual), expressed as an index 2023-24 = 100.

**Controls (each printed; C1, C2 must hold or the build stops).** C1 every group's quarterly nominal sums to its 5204 FY value (relative error < 1e-9);
C2 the five groups' nominal sums to the total exactly; C3 the total GVA quarterly deflator vs the 5206 GDP IPD (q/q growth correlation, max level gap);
C4 FY sums of the 5206 SA volumes vs the 5204 annual volumes per group (max |diff| %, the SA/original and revision gap); C5 indicator sensitivity: the
mining and agriculture deflators rebuilt with the GDP IPD as indicator (max |diff| % within years). Reading: a data product; reported to the principal
with what it shows for the price question (SP.P1 re-run on the market deflator: the FR-BDF frontier test on a VALUE-ADDED price).

## Addendum A (2026-10-17, after the build) — every control holds
`data/au_industry_deflators_q_report.txt`: C1 every group's quarters sum to its 5204 FY value (max relative error 2.2e-16); C2 the five groups add to
the total (5.8e-11 $m); C3 the total GVA deflator against the GDP IPD: q/q correlation 0.991, max level gap 1.24 %; C4 FY sums of SA quarterly volumes
vs 5204 annual volumes within 0.15 % (agriculture 2.90 %: seasonal adjustment of a volatile series); C5 indicator sensitivity: with the GDP IPD instead
of the commodity sub-indices the within-year mining deflator moves up to 25.6 % (mean 3.3 %), agriculture 11.6 % (2.5 %) — the commodity indicators are
the right ones for those two. 2025Q3–2026Q2 extrapolated (FY 2025-26 not yet published). Deflator growth 1993-94 to 2024-25 (%/yr): mining +4.69,
dwellings +3.90, non-market +3.05, total +2.79, market +2.40, agriculture +2.19. `download_supply_data.m` lists the new raw file.
