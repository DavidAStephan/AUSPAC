I have a comprehensive set of verified findings, maps, and the critic's completeness list. Let me compile the final report directly.

# AUSPAC Final Deep Data Audit

**Auditor:** Lead data auditor
**Date:** 2026-06-21
**Scope:** All `load`/read call-sites in `data/pac_blocks/*.m`, `data/*.m`, `data/*.py`, `dynare/*.m` (excludes `archive/`, `+dirs`). 118 production + staged + orphan series inventoried; ~60 guard-bypassing reads enumerated; 5 documentation layers mapped.

---

## 1. Executive Summary

**Overall verdict: data quality is GOOD on type-safety where it matters most, but has three structural weaknesses — (a) a live wrong-series/wrong-type bug in the import block, (b) six load-bearing financial intermediates with no committed builder, and (c) no central data dictionary covering the production pipeline.** The codebase is unusually well-documented *decentrally* (script headers + `au_pac.mod` param comments + `results_*.txt`), and the central type-safe helper path (`load_abs_csv_col`, 9 call-sites) is clean — every caller uses the default Seasonally-Adjusted (SA) guard. The risk is concentrated in the ~60 reads that *bypass* that guard.

**Series audited:** 118 inventoried rows (production-live, staged-unconsumed, and orphan). Of these, roughly:
- ~70 are production-live and consumed by an estimator/build script;
- ~20 are derived intermediates (CSV/MAT);
- ~28 are staged-but-unconsumed or orphan raw files.

**Top issues by corrected severity:**

| Rank | ID | Severity | One-line |
|---|---|---|---|
| 1 | **TX-F1 / GDP-F1 / F1** | **HIGH** | Import block `dln_ih` reads `abs_5206_vol.xlsx` col 12 = **Trend "Ownership transfer costs"**, mislabeled "Dwellings-Total"; correct SA series is col 91 (A2304098T). **Wrong series AND wrong type, feeding LIVE coefficients** `b0_m_ne=0.0618`, `b1_m_ne=0.2320`. Same family as the documented b1_x bug. |
| 2 | **FRX-1 / HGI-05 / PCC-2** | **MEDIUM** | Six derived `au_*_q.csv` (+`au_domestic_deflators_q.csv`) have **NO committed builder** — raw→quarterly transform, HP-λ, spread maturity-match, and realized Series-Type are unverifiable. Load-bearing (rho_DSR, rho_lh, omega_lb, NFC accelerator). |
| 3 | **HD-2** | **MEDIUM** | `house_price_history_long.csv` (ph_long, 1959–2018) has **zero recorded provenance/mnemonic/Series-Type**; underpins the demand/credit first-stage F=432 identification claim. |
| 4 | **HGI-01 / HGI-02** | **MEDIUM** | Saving-identity denominator uses **A2302898C = "TOTAL GROSS INCOME" (Trend)**, mislabeled "gross disposable income"; mixes Trend + SA legs in one HP-gapped stationarity gate (sav_gap_ar1 inflated 0.73 vs ~0.53 SA). |
| 5 | **TX-F3** | **MEDIUM** | OECD world-GDP / China-IP FRED IDs documented only in consuming headers — not in any README/download script/dictionary. |
| 6 | **HD-1** | **MEDIUM** | `build_dwelling_data.py` header cites Trend ID A2529206X for Q_dw while runtime correctly selects SA A2529209F — mnemonic drift (a future blind-index edit would silently inject Trend). |
| — | F2/F3/F5, HGI-03/04, ISC-LOW-1..3, LAB-2..6, PCC-1/3/4, FRX-4/6, TX-F2/F4/F6, INV-LOW-1..4, GDP-F2..F6, HD-3 | **LOW** | Documentation gaps, dead-channel Trend reads, orphan files, unconsumed-staged inventory. |

**Refuted / "checked — fine":** PCC-1 (energy seasonality does NOT attenuate the pass-through leg — basket-weight offset, F=1.40 insig); GDP-F6 (brief path wrong but consumers use correct path); `load_abs_csv_col` guard (always active, no bypass exists); IPD reads (file is intrinsically all-SA); commodity i02 / mining-WPI / annual 5204 reads (Original is the only/correct published form).

---

## 2. Source-Correctness Findings

### 2.1 HIGH — Wrong series in the import block (TX-F1 / GDP-F1)
`estimate_trade_imports.m:58` and its `_dl` twin `estimate_trade_imports_dl.m:58` derive `dln_ih` from `abs_5206_vol.xlsx` via `readtable{:,12}`. The comment claims **"Private GFCF Dwellings - Total"**; the actual column is **A2304223T = "Private; GFCF - Ownership transfer costs"** (a different line item entirely). The intended SA Dwellings-Total **A2304098T is at MATLAB col 91**. The comment is internally self-contradictory ("col 13", "col 11+1 for date", "col 12").
- **Consumes into:** `dln_ih` → `iad_data` at weight `w_iad_ne_ih=0.161` → cumulative import-absorption level `ln_d_iad` (the cointegrating LR target) → import ECM. **Live coefficients** `b0_m_ne=0.0618`, `b1_m_ne=0.2320` (au_pac.mod:1466-1467, t-stats cited → estimated, not calibrated-away).
- **Why it matters twice:** this is both a wrong-series error (ownership-transfer-costs vs dwelling GFCF) **and** a Trend-vs-SA error (see §3.1). 16% of import-absorption weight is contaminated.

### 2.2 MEDIUM — Saving-identity wrong denominator (HGI-01)
`estimate_sfc_saving_lite.m:27` reads `xlsx_series(hh,'A2302898C')` with comment "% gross disposable income". **A2302898C is "TOTAL GROSS INCOME" (Trend), not Gross Disposable Income.** TGI exceeds GDI by ~25-30% (omits income-tax/secondary-income-payable), biasing every share weight (`w_sav_L=0.71`, `w_sav_T=0.12`, `w_sav_P=0.10`) downward. These feed `s_H_gap`→`omega_sav=0.10`→`fwstock_gap`→`wealth_gap`→consumption (au_pac.mod:3112-3130).
- **Corrected fix:** replace with Trend GDI **A2302912L (col 36)** for type-consistency with the two Trend numerator legs (comp A2302888X, GMI A2302887W) — *not* SA GDI A2302939L which would mismatch. Re-estimate to w_sav_L~0.90 / w_sav_T~0.15 / w_sav_P~0.13. **Do NOT** re-derive `c_share_sav` (intentionally anchored 0.88 = 1−12% published saving ratio). Footprint muted (omega_sav small-by-design) but the comment is actively misleading.

### 2.3 MEDIUM — Stale FRED PAC proxies vs available SA ABS (GDP-F3/F4)
`estimate_pac_consumption.m:44`, `estimate_pac_housing_inv.m:47`, `estimate_pac_business_inv.m:56` read `au_consumption` / `au_gfcf_dwelling` / `au_gfcf_nondwelling` from `extended_dataset.csv` (FRED NAEXKP02/04). These **last carry real data at 2023-07-01, then NaN**; the production SA ABS 5206 series (HH FCE A2304081W, Dwellings-Total A2304098T) run to 2025-12 and are already wired elsewhere. Worse, `au_gfcf_dwelling/nondwelling` are a **fixed 30/70 synthetic split** of total GFCF (download_extended_data.m:164-173) — no real dwelling/non-dwelling compositional signal.
- **Note:** these ARE documented (au_pac_model_data_README.md:24-26). Re-pointing both refreshes to 2025Q4 AND replaces synthetic split data with measured ABS series.

### 2.4 LOW — Path / file-integrity items
- **GDP-F2:** `data/fred_NAEXKP06AUQ189S.csv` and `..._NAEXKP07AUQ189S.csv` are **corrupt FRED block-HTML pages** (byte-identical, md5 aecfd99e…), so `au_exports`/`au_imports` in `extended_dataset.csv` are all-NaN. Low functional risk (live trade ECM uses ABS A2304114F/A2304115J via `prepare_trade_price_data.m`), but a re-injection hazard. **Delete or mark dead.**
- **GDP-F6:** brief's `data/fred_gdpc1.csv` path is wrong; file is at `data/abs_rba/fred_gdpc1.csv` (current to 2026-01). Consumers use the correct path — documentation note only.
- **TX-F6:** `abs_6432_tvd.xlsx` referenced as a `download_abs_rba.m:51-70` websave target but **absent from disk**; re-download or remove the stanza. (The brief mis-grouped the 6432 family under trade — it is housing.)

---

## 3. Series-Type Findings (highest-risk class — the b1_x lesson)

The reader-guard taxonomy: `load_abs_csv_col` **always asserts Series-Type == "Seasonally Adjusted"** (9/9 call-sites use default) → SAFE. `load_abs_series` is SAFE-as-used (callers put SA in `need`/`mustHave`). The **bypass surface** is `load_abs_xlsx_col` (NO Series-Type guard, only optional header substring), bare `readcell`/`readtable`/`readmatrix` fixed-index, and Python `openpyxl`/`pd.read_excel` fixed-index.

### 3.1 HIGH — `dln_ih` is Trend (F1, the live Trend-vs-SA bug)
Beyond the wrong-series error (§2.1), **col 12 = A2304223T is Series Type = Trend.** A Henderson-smoothed (Trend) input mechanically inflates the AR(1)/persistence of `b1_m_ne` — the *exact* failure mode of the documented trade-b1 bug, here landing on a **live, estimated** import-ECM coefficient. `readtable{:,12}` bypasses the `load_abs_csv_col` SA guard entirely. **This is the single highest-severity finding in the audit.**

### 3.2 LOW (dead channels) — Trend reads via the unguarded helper (F2/HGI-04, F3/GDP-F5)
`load_abs_xlsx_col.m` has **no Series-Type assert** — its optional 4th-arg only checks a header *substring*, and that substring matches BOTH the Trend and SA blocks.
- **F2 / HGI-04:** `estimate_tot_fiscal_channels.m:51` reads `abs_5206_taxes.xlsx` col 6 = **A2323361V CIT (Trend)** with needle "Resident corporations"; SA CIT is A2323360T (col 29). HP-gap of Trend inflates persistence. **Dead:** lambda_toti=0, channel REJECTED in AU; script header documents the Trend read as deliberate.
- **F3 / GDP-F5:** `estimate_tot_fiscal_channels.m:63` reads `abs_5206_vol.xlsx` col 6 = **A2304206R Govt FCE (Trend)** with needle "General government"; SA Govt FCE is A2304080V (col 86). Same dead lambda_toti family. (Contrast: `estimate_nmk_gap.m` reads the SAME concept type-safely via `load_abs_series` with SA in `mustHave`.)

### 3.3 MEDIUM — Mixed Trend/SA in a stationarity gate (HGI-02)
`estimate_sfc_saving_lite.m` combines Trend legs (A2302888X comp, A2302887W GMI, A2302898C denom) with SA legs (A2302924W transfers, A2302916W property) in one saving-ratio, HP-gaps it, and asserts AR(1) stationarity as a "safe-to-feed-the-stock" gate. Trend inputs inflate the AR root (**~0.73 Trend-contaminated vs ~0.53 SA**). The reversion-safety conclusion (AR<1) survives, but the half-life implied for `fwstock_gap`/`omega_sav` must be re-stated from the SA root. **Fix:** re-point the denominator to its SA equivalent (also fixes the §2.2 mislabel).

### 3.4 LOW — Defensible Trend/Original used as slow ratios/levels (checked — fine)
- **HGI-03:** `estimate_deposit_to_income.m:19` fixed-indexes Trend GDI (col 36) for `dep2y_ss` (4× deposit/income SS); Trend is defensible for a slow mean. Sibling `prepare_household_income.m:49` uses SA GDI by ID — inconsistency only. Record "Trend" in the .mod:3776 comment.
- **LAB-2:** `abs_6302_awe.xlsx` is **Trend-only** (all 9 cols); AWE feeds q/q wage growth as a pre-1997 fallback behind WPI. Bounded (fallback-only, pre-1997, seasonality-free) but the last Trend leak in the labour pipeline. Re-download the full 6302 workbook + add `pick_sa_col`.
- **HD-3:** 6432 mean-price tail (A83728647F, Original) feeds an HP-gap cyclical regression, but the cyclical loadings were insignificant and **RETIRED** (beta_phy/beta_phuc/a_ih_uc=0). No live coefficient depends on it.
- **ISC-LOW-1:** `estimate_mining_supply.m:71` reads gfcf col 13 via `load_abs_xlsx_col` with **no header assert at all** (3-arg call) — currently correct (A3347277V, Original, fine for the PIM δ ratio) but the least-guarded read in the domain. Add the 4th-arg needle for parity with the Python readers.

### 3.5 LOW — Series-identity (not type) error (LAB-3)
`estimate_public_wage.m:12` labels SECTOR=7 the "private (market) wage driver" — but SECTOR=7 is the **all-sectors aggregate WPI** (proven byte-identical to `abs_6345_wpi_total_sa.csv`, 115/115 rows). True private SECTOR=1 was never downloaded. Both legs are correctly SA (TSEST=20) — **not a Trend/SA bug**, a public-on-total endogeneity. Stakes bounded (rho_wnmk → pi_w_nmk → pi_g → pi_c, a thin live channel; structural driver is endogenous pi_w). Correct the comment or re-download SECTOR=1.

### 3.6 Prospective Trend landmines (staged/orphan)
- **`abs_5625_19`** is **mixed-type** (150 Original / **15 SA / 15 Trend**), not uniformly Original. The 15 Trend columns are an unflagged latent Trend-vs-SA landmine if ever wired. `abs_5625_04` is uniformly SA.
- **`abs_bop_goods_exports_cvm.csv`** is Original (TSEST=10 for all 912 rows), unconsumed, sitting next to the live trade block — a re-injection risk given TX-F1. Type decodable only from the integer `10`.

---

## 4. Documentation-Completeness Findings

**The legacy gap (cross-cutting, structural).** The one file named "data dictionary" — `dynare/au_pac_model_data_README.md` — documents **only the retired FRED E-SAT core** (`au_pac_model_data.csv`: LFEMTTTTAUQ647S, NAEXKP0{2,4,6,7}AUQ189S, AUSCPIALLQINMEI, IRLTLT01AUQ156N, LRUNTTTTAUQ156S). It describes **none** of the live ABS/RBA pipeline. A reader must grep across ~80 estimator headers + the 4023-line `.mod` to reconstruct provenance. **There is no single index mapping every production series → (name, mnemonic, type, source).**

**Documentation actually lives in 5 decentralized layers**, three of which are strong:
- **PHASE0_sector_labour_deflator_README.md** — exemplary (N✓M✓T✓S✓): SDMX URLs, dimension keys, the industry-GVA column-map correction, and the mining-WPI-Original caveat.
- **abs_5625_README.md** — strong (series IDs + layout), but only the 07 file is wired.
- **SFC_DATA_2026-06-15.md** — table+column+role given, but **mnemonics and Series-Type omitted** for most financial files.

**Production series lacking complete N+M+T+S:**

| Series / file | Missing | Severity |
|---|---|---|
| 6 derived `au_*_q.csv` (mortgage, business-lending, corp-spreads, nfc-leverage, household-dsr, domestic-deflators) | **No committed builder.** Aggregation rule, HP-λ, spread maturity-match, realized type all unverifiable. (FRX-1, HGI-05, PCC-2) | **MEDIUM** |
| `house_price_history_long.csv` (ph_long) | **Zero** provenance/mnemonic/type. Added in fb3357b with no note. Underpins F=432 first-stage. (HD-2) | **MEDIUM** |
| 6202/6302/6345 labour mnemonics (A84423043C, A84423050A, A84423047L, A84426277X, A2713849C, A84990050R) | Recorded **only inside the binary xlsx** — absent from every README/header. Type-safety fine (pick_sa_col). (LAB-4) | LOW |
| 6401 CPI / 6457 ITPI INDEX-code→label maps (20001/40081/40055/115524; 8093745/8093751) | Live only in estimator inline comments. SDMX files have no human-readable label column. (PCC-3) | LOW |
| F11/TWI (FXRTWI), i02 (GRCPAIAD/GRCPAIUSD) | No README/dictionary entry — code comments only. (FRX-4) | LOW |
| OECD world-GDP (OECDNAEXKP01IXOBSAQ), China-IP (CHNPRINTO01IXPYM) | Documented only in consuming headers; download_extended_data.m fetches a *different* FRED set. (TX-F3) | MEDIUM |
| 5302 external files (bop_summary, iip_niip, foreign_debt) | IDs + Series-Type omitted from SFC README (staged for kappa_nfa). (TX-F4) | LOW |
| HD-1 / build_dwelling_data.py:8 + estimate_dwelling_supply.m:163 | Cite **Trend ID A2529206X** while runtime selects SA A2529209F — mnemonic drift. | MEDIUM |

**Two-source labour split undocumented (LAB-6):** live PAC/NAIRU estimators use FRED `au_employment`/`au_urate`; the CES/productivity trend uses ABS 6202 SA — two parallel sources, never documented as a deliberate split. Both SA, no type problem. `estimate_lfp_hours.m` cites 6202 in a comment but reads neither (fully calibrated) — an aspirational reference that could mislead.

---

## 5. Prioritised Recommendations

### Must-fix data bugs (move a live IRF or corrupt a live coefficient)
1. **[TX-F1, HIGH] Fix `dln_ih` in both `estimate_trade_imports.m` and `estimate_trade_imports_dl.m`.** Change `{:,12}` → SA Dwellings-Total **A2304098T**; read by **series-ID match on row-10**, not blind index. Prefer the guarded path: `load_abs_csv_col(abs_5206_vol.csv, <Dwellings-Total col>)`. Re-estimate b0_m_ne/b1_m_ne/beta_m_ne and refresh au_pac.mod:1466-1467. *This is the top priority — wrong series + Trend type on a live coefficient.*
2. **[HGI-01/02, MEDIUM] Fix the saving-identity denominator** in `estimate_sfc_saving_lite.m:27`: replace A2302898C ("TOTAL GROSS INCOME", Trend) with **Trend GDI A2302912L** (type-consistent with the Trend numerator legs); correct the L13/L27 comment. Re-estimate w_sav_*; recompute sav_gap_ar1 (expect ~0.53). Leave c_share_sav=0.88 anchored.
3. **[GDP-F3/F4, MEDIUM] Re-point the three PAC speed blocks** off stale FRED proxies onto SA ABS 5206 (HH FCE col 87 / Dwellings-Total col 91 / a real non-dwelling GFCF aggregate). Refreshes sample to 2025Q4 and removes the synthetic 30/70 split.

### Must-build provenance (load-bearing, currently unverifiable)
4. **[FRX-1/HGI-05/PCC-2, MEDIUM] Commit the build scripts** that write the 6 `au_*_q.csv` from raw RBA F5/F3/D2/E2 + ABS 5206 IPD, recording: exact series IDs, monthly→quarterly rule (mean vs end-of-period), HP-λ for the leverage/DSR gaps, spread maturity-match, and realized Series-Type. Until then rho_DSR=0.29, d2y_ss=5.91, omega_lb, and the NFC accelerator are asserted-not-reproducible.
5. **[HD-2, MEDIUM] Record `ph_long` provenance** (likely ABS 6416 backcast / RBA occasional-paper / Stapledon academic series) — source, construction, Series-Type — in the splice docstring or a README. The demand/credit F=432 identification rests partly on this undocumented tail.

### Documentation builds
6. **★ Create and commit a production DATA DICTIONARY** — one index mapping every production series → (name, mnemonic, type, source-file, consuming script/param). **The 118-row inventory in this audit IS that dictionary's content** — commit it (e.g. `data/DATA_DICTIONARY.md`), supersede the stale `au_pac_model_data_README.md` (mark it LEGACY-E-SAT explicitly), and keep it current as part of any data-touching PR. This closes TX-F3, FRX-4, PCC-3, LAB-4, LAB-6, and the cross-cutting §6F gap in one stroke.
7. **[HD-1, MEDIUM] Fix the mnemonic drift:** `build_dwelling_data.py:8` and `estimate_dwelling_supply.m:163` A2529206X → **A2529209F**. No data change; prevents a future blind-index edit from silently injecting Trend.
8. **[LAB-3] Correct `estimate_public_wage.m:12`** comment/label to "all-sectors total WPI" (or re-download SECTOR=1) and note the public-on-total endogeneity.

### Nice-to-haves / hardening
9. **Add a Series-Type assert to `load_abs_xlsx_col.m`** (the single uncaught helper; same substring matches Trend col 6 and SA col 86). Cheap insurance for F2/F3-class bugs; mirror the `load_abs_csv_col` doctrine. Add per-script SA asserts to the Python `read_series`/`load_t64` indicator reads (INV-LOW-1).
10. **Delete or annotate dead files:** corrupt `fred_NAEXKP06/07` (GDP-F2); orphan `rba_f02_yields.xls`/`rba_f16_lending.xls`/`rba_f6_data.csv` (FRX-6); decide keep/delete on `abs_6432_643202.xlsx`, `abs_5302_t6_goods_credits.xlsx`, `fred_OECDNAEXKP01GPSAQ.csv`; re-download or remove the `abs_6432_tvd.xlsx` stanza.
11. **Flag the `abs_5625_19` mixed-type** (15 Trend cols) in `abs_5625_README.md` as do-not-use-for-cyclical, before it is ever wired.

---

## 6. Audit Gaps / Follow-ups (incorporating the completeness critic)

The following were **asserted from comments/consumer-headers, not verified in-file**, or fall outside the audited surface. They are the residual risk after this pass:

**A. Consumed files not opened in-file (column/type asserted from comment):**
- `rba_f3_data.csv` (FNFYA10M/FNFYBBB10M), `rba_e2_data.csv` (BHFDDIT), `rba_d2_data.csv` (DLCACBN) — **never opened** (uncommitted-transform blocker, FRX-1). Only `rba_f5_data.csv` partly confirmed (FILRHLBVS/FILRLBWAV found in its Series-ID row). E2/D2/F3 column indices and Series-Types unverified.
- `au_domestic_deflators_q.csv`: only `gdp_ipd` was numerically cross-checked vs A2303730T; `dfd_ipd`/`gne_ipd` SA status inferred (later re-verified equal to ABS SA IPDs across recent quarters, but not from recorded provenance).
- `abs_5206_vol.xlsx` full column walk — only the consumed/candidate columns verified; ~250 other columns not exhaustively re-walked (any other fixed-index read landing on a mislabeled column would be missed).
- `abs_5204_productivity.xlsx` (Tab 13) — internal columns never enumerated (confirmed unconsumed by production).
- `abs_5625_04`/`abs_5625_19` — only cols 1/2/3/40 read; full per-column metadata not enumerated.

**B. Production series still lacking complete N+M+T+S:** the 6 builder-less `au_*_q.csv` (largest provenance hole, load-bearing); `ph_long` (zero provenance); labour 6202/6302/6345 mnemonics (xlsx-only); 6401/6457 INDEX-maps (comments-only); F11/TWI + i02 + OECD/China FRED IDs (headers-only); 5302 external IDs/types (SFC README omits).

**C. Guard-bypassing readers not (or only partly) checked:** `load_abs_xlsx_col.m` has **no Series-Type guard** (helper itself uncaught — call-sites checked, helper open). Python openpyxl builders rely on per-script asserts, not a centralized guard; `decompose_finaldemand_domestic.py`, `decompose_hfce_domestic.py`, `derive_demand_industry_bridge.py`, `derive_w_nm_g.py` column constants not independently re-verified against the I-O file. `estimate_housing_capgains.m:96` reads ERP with no header doc.

**D. Domains whose coverage admits residual gaps:**
- **No domain re-ran any MATLAB estimator** — every coefficient/share (w_sav_*, dep2y_ss, rho_DSR, delta_k_m, etc.) read from `.mod` write-backs, not recomputed. All Trend-vs-SA fix impacts (F1, HGI-01/02, LAB-3) are **predicted, not measured.**
- **Industry-supply:** the 115×115 Leontief/VA arithmetic in `build_io_bridge.py` not recomputed (relied on the script's own PASS checks).
- **Housing:** splice/build scripts not re-run to byte-confirm committed CSVs match current sources; `abs_6416_rppi.xlsx` not separately opened (only the `.csv` artifact).
- **Trade:** dormant 5302/BoP-CVM files unverified as to whether a future kappa_nfa wiring would difference an Original series into a cyclical equation (prospective risk).
- **Labour:** FRED Series-Type asserted from mnemonic suffix, never cross-checked against FRED metadata; AWE pre-1997 date coverage inferred.

**E. Orphans with only self-metadata (no domain produced N+M+T+S):** `rba_f02_yields.xls`, `rba_f16_lending.xls`, `rba_f6_data.csv` (pure orphans, documented=none); `fred_OECDNAEXKP01GPSAQ.csv` (zero consumers); `fred_NAEXKP06/07AUQ189S.csv` (corrupt HTML, not slated for deletion); `abs_6432_643202.xlsx`, `abs_5302_t6_goods_credits.xlsx` (keep/delete unresolved); `abs_5302_household_analytical.xlsx`, `abs_5232_household_fin_assets_liabilities.xlsx`, `abs_5206_social_assistance.xlsx` (confirmed unconsumed, internal metadata not enumerated); `abs_5625_04`/`abs_5625_19` (staged, per-column type tables absent from README).

**F. Cross-cutting:** no single index maps every production series → (name, mnemonic, type, source); the named "data dictionary" is stale legacy E-SAT only. The two parallel labour sources (FRED vs ABS 6202) are unreconciled/undocumented as a deliberate split. `estimate_lfp_hours.m` cites 6202 in a comment but reads neither — an aspirational provenance reference that could mislead.

**Highest-priority unresolved items for the next pass:** the 6 builder-less `au_*_q.csv` (load-bearing + unverifiable), `ph_long` zero-provenance, the `rba_f3/e2/d2` raw columns never opened, and adding a Series-Type assert to the uniformly-unguarded `load_abs_xlsx_col.m` helper.

---

## Appendix — Completeness Critic (audit gaps / unverified claims)

I have what I need. Below is the completeness critique.

# AUSPAC Deep Data Audit — Completeness Gaps

## A. Consumed data files NOT inspected (column/Series-Type asserted from comment, not verified in-file)
- **`rba_f3_data.csv` (corporate spreads, FNFYA10M / FNFYBBB10M)** — never opened. The financial-rates auditor explicitly states (FRX-1 / coverage note) the raw was "not opened due to the uncommitted-transform blocker," so the exact column for FNFYA10M/FNFYBBB10M is asserted from consumer headers only. Same for the other raw RBA upstreams **`rba_e2_data.csv` (BHFDDIT)`, `rba_d2_data.csv` (DLCACBN)`, `rba_f5_data.csv` (FILRHLBVS/FILRLBWAV)** — only F5 was even partly confirmed (the two IDs found in its Series-ID row); the E2/D2/F3 column indices and Series-Types are unverified.
- **`au_domestic_deflators_q.csv` (dfd_ipd / gne_ipd)** — only `gdp_ipd` was numerically cross-checked against A2303730T. The `dfd_ipd` and `gne_ipd` columns' SA status is *inferred*, not individually verified (prices auditor PCC-2 admits this).
- **`abs_5206_vol.xlsx` full column walk** — the national-accounts auditor verified only the columns named in the consumption map plus the F1/F3/F5 candidates and their SA counterparts; the remaining ~250 xlsx columns were not exhaustively re-walked, so any *other* fixed-index read landing on a mislabeled column would be missed.
- **`abs_5204_productivity.xlsx` (Tab 13)** — internal columns never enumerated (confirmed unconsumed by production, read only by legacy `prepare_supply_data.m`), so its per-series metadata is unrecorded.
- **`abs_5625_04` / `abs_5625_19`** — only cols 1/2/3/40 read; full per-column metadata not enumerated. Note the correction that **file 19 is mixed-type (150 Original / 15 SA / 15 Trend)**, not uniformly Original as first stated — the 15 Trend columns are an unflagged latent Trend-vs-SA landmine if ever wired.

## B. Production series still lacking complete name+mnemonic+type+source
- **The 6 derived `au_*_q.csv` financial intermediates** (mortgage, business-lending, corporate-spreads, nfc-leverage, household-dsr, domestic-deflators) — **no committed builder** (re-confirmed: the only "writers" found write `results_*.txt`, not the CSVs). Their monthly→quarterly aggregation rule, HP-λ for the leverage/DSR gaps, spread maturity-matching, and realized Series-Type are unverifiable from committed code (FRX-1, HGI-05, PCC-2). This is the single largest provenance hole and it is load-bearing (feeds rho_DSR, rho_lh, omega_lb, NFC accelerator).
- **`house_price_history_long.csv` (ph_long, 1959–2018 scaffold)** — **zero recorded provenance/mnemonic/Series-Type** anywhere; underpins the demand/credit first-stage F=432 identification claim (HD-2). Re-confirmed: referenced only by the splice script + paper prose, never sourced.
- **Labour 6202/6302/6345.xlsx mnemonics** (A84423043C employed, A84423050A urate, A84423047L LF, A84426277X hours, A2713849C WPI, A84990050R AWE-Trend) — recorded *only* inside the binary xlsx; absent from every README/header (LAB-4).
- **6401 CPI / 6457 ITPI INDEX-code→label maps** — live only in estimator inline comments (PCC-3).
- **F11/TWI (FXRTWI) and i02 (GRCPAIAD/GRCPAIUSD)** — no README/dictionary entry (FRX-4); **OECD world-GDP / China-IP FRED IDs** documented only in consuming headers (TX-F3).
- **5302 external files** (bop_summary, iip_niip, foreign_debt) staged for kappa_nfa — IDs/Series-Type omitted from the SFC README (TX-F4).

## C. Guard-bypassing readers not (or only partly) checked
- **`load_abs_xlsx_col.m`** has *no Series-Type guard at all* (only optional header substring). Its call-sites were checked (F2/F4/F5, ISC-LOW-1), but the helper itself is uncaught — and the same-substring matches both Trend (col 6) and SA (col 86) blocks. The recommendation to add a Series-Type assert to this helper is open.
- **Python openpyxl builders** (build_mining/nonmining_investment, build_dwelling_data, build_io_bridge, build_market_sector_capital, decompose_*, derive_*) rely on *per-script* descriptor asserts, not a centralized SA guard (INV-LOW-1). Type-safety is per-script and unproven against future ABS re-layouts; several (decompose_finaldemand_domestic.py, decompose_hfce_domestic.py, derive_demand_industry_bridge.py, derive_w_nm_g.py) were mapped but their column constants were not independently re-verified against the I-O file.
- **`estimate_housing_capgains.m:96`** reads ERP with *no header doc* (noted but not type-verified beyond the sibling demand-pressure read).

## D. Domains whose coverageNotes admit residual gaps
- **No domain re-ran any MATLAB estimator** — every coefficient/share magnitude (w_sav_*, dep2y_ss, b0_m_ne, rho_DSR, delta_k_m, etc.) is read from `.mod` write-backs / script logic, **not recomputed**. All Trend-vs-SA fix impacts (F1/TX-F1, HGI-01/02, LAB-3) are predicted, not measured.
- **Industry-supply:** the full 115×115 Leontief/VA arithmetic in `build_io_bridge.py` was *not* recomputed (relied on the script's own PASS checks).
- **Housing:** splice/build scripts not re-run to byte-confirm committed CSVs match current sources (HD coverage); `abs_6416_rppi.xlsx` not separately opened (only the `.csv` artifact).
- **Trade:** dormant 5302/BoP-CVM files unverified as to whether a future kappa_nfa wiring would difference an Original series into a cyclical equation (prospective risk, TX-F2/F4).
- **Labour:** FRED Series-Type asserted from mnemonic suffix, never cross-checked against FRED metadata; AWE pre-1997 date coverage inferred, not mapped.

## E. Files NOT covered by any domain (orphans with only self-metadata)
- **`rba_f02_yields.xls`, `rba_f16_lending.xls`, `rba_f6_data.csv`** — pure orphans, `documented=none` (FRX-6), no domain produced N+M+T+S.
- **`fred_OECDNAEXKP01GPSAQ.csv`** — zero consumers (orphan growth-rate variant), only noted in passing.
- **`fred_NAEXKP06/07AUQ189S.csv`** — corrupt HTML (F2); flagged but not slated for deletion/re-download.
- **`abs_6432_643202.xlsx`** (median established-house, A83728545T) and **`abs_5302_t6_goods_credits.xlsx`** — unconsumed; keep/delete decision unresolved (TX-F4).
- **`abs_5302_household_analytical.xlsx`, `abs_5232_household_fin_assets_liabilities.xlsx`, `abs_5206_social_assistance.xlsx`** — confirmed unconsumed but their internal metadata was not enumerated.
- **`abs_5625_04` / `abs_5625_19`** — staged/unconsumed; per-column type tables absent from the README (INV-LOW-4).

## F. Cross-cutting / structural
- **No single index** maps every production series → (name, mnemonic, type, source); the one named "data dictionary" (`au_pac_model_data_README.md`) is **stale legacy E-SAT only** and documents none of the live ABS pipeline. A reader must grep across ~80 estimator headers + the .mod file.
- **The two parallel labour sources** (FRED au_employment/au_urate vs ABS 6202) are unreconciled and undocumented as a deliberate split (LAB-6).
- **`estimate_lfp_hours.m`** cites 6202 xlsx in a comment but reads neither (fully calibrated) — an aspirational provenance reference that could mislead.

Highest-priority unresolved items: the **6 builder-less `au_*_q.csv`** (B/A — load-bearing + unverifiable), **`ph_long` zero-provenance** (B), **`rba_f3/e2/d2` raw columns never opened** (A), and the **uniformly-unguarded `load_abs_xlsx_col.m` helper** (C).
