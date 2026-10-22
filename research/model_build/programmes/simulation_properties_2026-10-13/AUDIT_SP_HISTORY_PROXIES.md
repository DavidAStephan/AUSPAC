<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-17 -->
# AUDIT — model history series that are not the data for their concept (principal's question, 2026-10-17)

Read-only audit (a delegated read of `auspac/data/build_dbase.m`, `build_sector_layer.m`, the block drivers and `data/` builders; the HIGH items
spot-checked against the code by the session: build_sector_layer.m:58, build_dbase.m:152, :165-172, :185, :247, :1401). Nothing run; effect sizes
not measured (M4's gap computed read-only by the auditor, [unverified] here). Replacement ABS/RBA table IDs are [inferred] unless quoted from code.

**The general finding.** Most price, financial, fiscal and household balance-sheet histories are MODEL-LAW histories: the ported equation run on history
with a zero residual, so history satisfies the model by construction and the model launches from model values, not ABS values (build_sector_layer.m:58
"Sector PRICES are the model's own deflator laws (principal's decision 2)"). Several data files that would serve are in `data/` but unread by `auspac/`:
`au_industry_deflators_q.csv` (SP.P1d), `abs_6457_*`, `abs_6401_cpi_components.csv`, `abs_6345_wpi_*`, `fred_TB3MS.csv`.

| # | variable(s) | history actually is | kind | sev |
|---|---|---|---|---|
| H1 | AU_PQ_NM (core VA price, price PAC host) | ✅ CLOSED 2026-10-18 (SP.P3, §1.-908): the market GVA deflator; was the DFD deflator | proxy → data | HIGH |
| H2 | consumption, investment, export, import, government, mining-VA deflators, food/energy | ✅ CLOSED 2026-10-21 except the PARKED business-investment and import laws (R282/R283) (SP.H2c, §1.-928: CPI food, energy and the consumption deflator on data); earlier: PARTLY CLOSED 2026-10-19/20 (SP.H2a-(IH,X), §1.-918; SP.H2b, §1.-927: the mining, dwellings, non-market and farm VA prices on the industry accounts, the mining elasticity estimated, R290): dwelling and export deflators on ABS IPDs; business investment and imports fail W3e on data (rework SP.H2a-R open, §1.-917); government, mining VA, food/energy still model laws | identity-backed → partly data | HIGH |
| H3 | nominal layer AU_YEN, sector nominal VA, GOS | ✅ CLOSED 2026-10-21 (SP.H2b sector VA, §1.-927; SP.H3 expenditure components at the 5206 IPDs via time-varying add-factors, §1.-929); was real data × H2 law prices | identity-backed → data | HIGH |
| H4 | AU_L_MKT (employment PAC host) | ✅ CLOSED 2026-10-18 (SP.H4, §1.-914): Labour Account hours actually worked by industry; was market heads × economy-wide hours per worker | proxy → data | HIGH |
| H5 | AU_PCOM_L, oil/fuel USD levels | PARTLY CLOSED 2026-10-21 (oil and fuel on data, SP.H5F-a §1.-931/-933; the nominal exchange rate AU_E_L and the foreign competitor price stay law histories, SP.H5F-b PARKED on W3e); earlier PARTLY CLOSED 2026-10-20 (SP.H5 + SP.H5R, §1.-925): AU_PCOM_L is the REAL US$ commodity price (the RBA US$ index over US CPI), and the A$ income objects convert it at the real (mining cash flow) or equilibrium real (outward income, GNI, fiscal) exchange rate; was the A$ index GRCPAIAD used as a foreign-currency price. STILL A PROXY: the oil, fuel and foreign-manufactures US$ levels are cumulated from the commodity index's changes (mining.m:251-260), not oil/fuel price data | proxy → data (part) | HIGH |
| H6 | AU_S_GAP (real exchange rate) | ✅ CLOSED 2026-10-18 (SP.P6, §1.-908): the RBA real TWI (F15); was the nominal TWI | proxy → data | HIGH |
| H7 | AU_W / AU_RW_L (wage host) | ✅ CLOSED 2026-10-18 (SP.H7, §1.-915): compensation per EMPLOYEE (LFS employee shares; per head kept, as FR-BDF/ECB-BASE); was COE ÷ ALL employed persons | proxy → data | HIGH |
| M1 | household wealth, debt, DSR, deposits, transfers; government debt/deficit/tax | ✅ CLOSED 2026-10-22 except the tax-ratio gaps (TAU_CIT, TAU_GST: laws): the government accounts (SP.M1b, R294/R295), the deposit rate and deposit income (SP.M1d, R296/R297) on data, §1.-938..-944; earlier PARTLY CLOSED 2026-10-21 (§1.-935..-937): the household debt, debt-service, financial-wealth and net-worth gaps on RBA E2 / ABS 5206 data against an HP trend (SP.M1a, R293) and transfers on 5206 data (SP.M1c); deposits, the deposit rate and the government accounts remain model laws (SP.M1b, a deposit-rate download) | identity-backed → data (household) | MED |
| M2 | GST / CIT gaps; property / stamp-duty gaps | AR laws on the output gap; zero | constructed / none | MED |
| M3 | AU_I_LH (mortgage rate) | ✅ CLOSED 2026-10-21 (SP.M3, §1.-934/-937): the history is the RBA F5 standard variable housing rate; the law's residual carries the gap | identity-backed → data | MED |
| M4 | AU_I_AU (cash rate) | ✅ CLOSED 2026-10-21 (SP.M4, §1.-932/-933): the level history equals the RBA cash rate; was 0.253 %/q (≈ 1 pp p.a.) below it in 1993 (the anchor's history was the constant, the gap's the decaying path) | constructed → data | MED |
| M5 | AU_RKB_GAP, AU_RP_K, spreads, NFC leverage | ✅ CLOSED 2026-10-22 (§1.-945, -947, -951): the real rate is the RBA 10-year indexed bond yield (R300); spreads and leverage reporting-only, law histories kept (R301); AU_RP_K follows the deflators (the IB law parked, R282/R283) | constructed → data (real rate) | MED |
| M6 | AU_IB_M, AU_IB_NM | Denton of annual 5204 with the 5625 capex indicator | interpolated | MED |
| M7 | US inflation and rates, their anchors | ✅ CLOSED 2026-10-22 (§1.-946, -949..-951): fed funds, US CPI inflation, the ACM term premium on data; anchors at their steady states (R302); Australia's term premium held at 0 (R303) | constructed → data | MED |
| M8 | capital stocks | perpetual inventory from model flows, anchored once on 5204 with fixed 2025 shares; private flows vs a total-capital anchor (~9 %, disclosed) | constructed | MED |
| M9 | NAIRU, potential, efficiency, AU_U | HP(1e5) NAIRU; broken-trend efficiency; AU_U from an identity (ABS rate kept as AU_U_OBS) | constructed | MED |
| M10 | AU_PH_GAP, AU_DLN_PH | ✅ CLOSED 2026-10-22 (SP.M10, R298/R299, §1.-942..-944): ABS RPPI → 6432 from 2003Q3, back-chained on the BIS Australian index before (replacing the undocumented ph_long); CPI-deflated, linearly detrended (kept) | spliced (sourced) | MED |
| L1–L7 | AU_I10Y_GAP demeaned on a trending sample; AU_HH_DIR = COE ÷ consumption deflator; AU_Q_NM a chain-volume residual; BoP/NFA gaps, several gaps zero on history; US gap tail; flat sector shares; population = LF ÷ participation | various | LOW |

Correctly sourced (checked): ABS 5206 chain volumes (GDP, C, G, IG, X, M, dwellings), BOP resource exports, LFS employment and 6202 labour series,
COE, property income, the PAYG rate (5206 household account), CPI (6401) as AU_PQ, the consumption deflator A2303940R, the cash rate and 10y yield as raw
inputs, 5206 Table 6 sector volumes.
