<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 6c33a937 | flags:  | written: 2026-10-27 -->
# RE-AUDIT — every model history that is not the data for its concept (R348 (1), 2026-10-27)

Read-only (nothing edited or run). An orchestrating agent read `auspac/data/build_dbase.m` and `build_sector_layer.m` in full; four parallel readers
covered every block driver (consumption, policy, financial, fiscal(_cit_history), belief_core_dbase, apply_tg_history, supply, mining, business_inv,
dwelling(_deflator), prices, employment, wages, exports, imports). Liveness from a reader graph of `auspac/model/consumption_joint.mod` (418 equations;
"live" = reaches the simultaneous core). dbase_updated.mat: 534 series (404 endogenous, 48 exogenous, 69 residuals, 13 not in the model). One reader
claim was wrong and is dropped (AU_PI_M is data: prices.m:788). The session spot-checked the three HIGH items against the code (below). Supersedes
nothing: `AUDIT_SP_HISTORY_PROXIES.md` (2026-10-17) remains the record of the rows it closed; this file lists what it never listed.

**Answer.** Every headline expenditure, labour, price, interest-rate and tax history is data. Not data: (1) the nominal exchange rate and the foreign
competitor price (SP.H5F-b, re-screening under R348); (2) the uncovered items below, all model-law, zero or proxy histories that no ruling or audit row
names.

## New findings (no ruling or audit row covers them)

| # | history | is | where | live? | sev |
|---|---|---|---|---|---|
| N1 | sector output gaps AU_YHAT_NM_DEM, AU_QM_GAP, AU_YHAT_DW_GAP, AU_YHAT_NMK_GAP; AU_YHAT_AG_GAP ≡ 0 | LAW / ZERO. The sector OUTPUT levels are ABS 5206 data, but the gap the model reads is its own recursion; data − law goes to the exogenous add-factors AU_QADJ_* (sd 0.068 / 0.045 / 0.031 / 0.014 / 0.118), so the gaps never carry the measured sector cycle [spot-checked: build_sector_layer.m:24-41] | build_dbase.m:1039-1043, :1136-1227, :1149-1150, :1173 | yes — PAC expectations, employment, prices, investment, imports | HIGH |
| N2 | the 12 belief states AU_BS_* | ZERO on history (ROW B2, §1.-392, provisional R31; written for IRF differences; pre-R272) [spot-checked: consumption.m:541-551] | consumption.m:548-551 | yes — PV/PAC expectation terms; matters for the launch, not for IRFs | HIGH (launch) |
| N2b | AU_PV_YH, AU_PV_I, AU_PV_I_UIP, AU_YH_RATIO; AU_PQ_HAT, AU_L_HAT, AU_IB_NM_HAT, AU_IH_HAT, AU_UC_TREND | LAW (belief literals run with the zero states / zero innovations) | consumption.m:285-293, :555-562; financial.m:370-400, :563-599; prices.m:233-242; employment.m:126-137 | yes | design class (follows N2) |
| N3 | mining capital AU_DLN_KM (+ lags), AU_KM_L, AU_QNM_CYC | perpetual inventory on DATA mining investment, de-drifted, ZERO start — never anchored to the ABS mining stock (`data/market_sector_capital.csv` k_mining); SP.M8 anchored only market, dwellings, non-mining market [spot-checked: build_dbase.m:1005-1031] | build_dbase.m:1011-1031; mining.m:184 | yes — mining capacity, AU_HH_YPOT, wages | MED |
| N4 | AU_PIW_GAP | wage growth less its SAMPLE MEAN; the live law is wage growth less trend productivity less AU_PIBAR (a different object; history up to 4.78 pp/q) | build_dbase.m:277-279; joint :2597 | yes — price PAC host | MED |
| N5 | AU_PI_W_NMK | smoothed economy-wide wage growth, residual ≡ 0; the public-sector WPI (`data/abs_6345_wpi_sector_public_private_sa.csv`) is unread | prices.m:1675-1682, :1714 | yes — the non-market price law | MED |
| N6 | AU_PI_AU_CORE; AU_PI_AU rents leg | PROXY: the HFCE deflator for core CPI; the dwellings VA deflator for rents (the CPI itself is data, bridged by res_AU_PQ_C) | prices.m:1822-1823 | yes | MED |
| N7 | AU_CG_K (capital gains), AU_I_G_GAP (government bond gap), AU_TO_GAP (housing turnover), AU_S_H_GAP; the resource-revenue rule (AU_REV_RES_GAP and twins) | LAW, data concepts exist | financial.m:67-79; fiscal.m:345-354, :393-396, :651, :662 | yes | MED |
| N8 | AU_PCOM_GAP | its own AR law on history; the live identity is ≡ 0 | mining.m:390 | yes — mining PAC expectation | MED |
| N9 | AU_DPOP_BAR | actual population growth as trend | employment.m:109-111 | yes | LOW |
| N10 | AU_L_O | fitted with the free scale, not the imposed one [inferred] | employment.m:167 vs :176-181 | yes | LOW |
| N11 | flat 1–2 quarter tails to 2026Q2 (AU_B_G, AU_W_G_GAP, AU_D2Y_GAP, AU_FWSTOCK_GAP, AU_WEALTH_GAP, tax gaps, oil/fuel) | carried flat | various | yes | LOW (disclose) |
| N12 | AU_Q_NMK_L (non-market output stand-in), AU_GN_L (priced at the non-market VA price), AU_H_Q_YER (dead) | LAW / dead | fiscal.m:935-950 | reporting / no | LOW |

## Known and covered (for completeness)
SP.H5F-b chain (AU_E_L, AU_PCM_F_L, AU_PCM_AUD_L, AU_RER_PQ_GAP, the A$ oil and fuel prices — R348, re-screening); constructs with no data concept
(NAIRU, potential, efficiency, labour supply trends — M9/R308; inflation anchors AU_PIBAR, AU_P_STAR_L; AU_S_BAR, AU_PCOM_BAR "bar = level" — R292;
US anchors at steady state — R302; AU_NFA_BAR — R314); interpolations (AU_IB_M Denton — R309; quarterly sector deflators Denton of annual 5204 — H1/H2b);
the capital stocks AU_KB, AU_KH, AU_KB_NM anchored to ABS 2025Q2 (M8/R311); AU_RKB_GAP the indexed 10-year real rate (R300); AU_TP_GAP 0 (R303);
the financial/household/other-sector accounts and spreads (reporting-only law histories, R301); zero shock-only states (IGDW, N4.2, RW1, N3.1 design).

## Stale text found (to correct when the files are next touched)
- build_dbase.m :11-13 (AU_HH_DIR "au_coe/au_cpi, PILOT-ONLY" — code uses COE ÷ HFCE IPD), :34-49 (AU_RKB_GAP "PILOT-ONLY" — code uses the F2 indexed
  yield), :64-67 (price block EC onto CPI — host is the market GVA deflator), :178-189 (AU_S_GAP "nominal FXRTWI_full" — code is the F15 real TWI), :14-17
  (AU_H_Q_YER not in the model).
- prices.m :441-457 ("NO DATA … AUSPAC has no e_level data … nothing outside the pair reads AU_E_L") — false: AU_E_L is read at joint :2657, :2696, :2717,
  :2723; the nominal TWI is in `data/foreign_prices_q.csv`.
- mining.m :265-268 says SP.H5F put the trading-partner price on data — only oil and fuel are overlaid (:273); :284-290 cites moved line numbers.
- employment.m:11 (host is AU_L_MKT, not ΔAU_N); imports.m:326 (pre-PC0′ formula); wages.m:310 (AU_RW_L uses trend productivity).
- AUDIT_SP_HISTORY_PROXIES.md: H5's closing "STILL A PROXY" sentence contradicts its oil/fuel closure; M1's "tax-ratio gaps are laws" (M2 put them on
  data); M5's "AU_RP_K parked on the IB law" (H2aR4 closed it); the preamble's unread-file list (WPI and fred_TB3MS still unread).

## Note for any remedy
N2 touches a closed item: "the insulated belief VAR" is closed (CLAUDE.md). A remedy may challenge only the ZERO HISTORY of the states, not insulation,
and the ruling question must carry that test (memory: a ruling question touching a closed ruling carries its test). N1's add-factor design is the sector
layer's construction (IG module, discrepancy ≡ 0 invariant); a remedy must keep the adding-up exact.
