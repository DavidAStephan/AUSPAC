<!-- model-sha1: 1ba018de13bbfec3e8a9359a527d65abba7f237d | repo-head: c3d1aef | flags:  | written: 2026-11-02 -->
# PREREG: row DV, dwelling nominal VA leaves the belief's level (R403, the principal: "Implement your recommendations", on §1.-1112)

**The row.** `AU_VN_DW = AU_Q_DW*exp((AU_P_QDW_LEVEL + AU_PTREND_L + AU_PADJ_DW)/100)`: AU_P_STAR_L goes. On history AU_PADJ_DW becomes time-varying and carries AU_P_STAR_L (the IG7a pattern of AU_PADJ_C), so AU_VN_DW does not change there; it holds at launch on the projection. `apply_DV.py`, clone first. The consumer-price laws and rent are NOT touched (§1.-1112: rent on the target flips belief-arm CPI, the consumer terms worsen the target arm).

**Not an AU_PI_Q_DW rewrite, why.** Re-basing AU_PI_Q_DW's history on the target would move the dwelling law's residuals and rent's history (AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW), which is the rent change §1.-1112 advises against. This route touches only the nominal reporting layer, the one Tier 0 tested.

**Known difference from the strip.** cfD removed AU_P_STAR_L's deviation from a no-shock path, so it moved no no-shock object. The row removes the whole term, and AU_P_STAR_L drifts about +1.07 between Q1 and Q80 on the record's no-shock path, so no-shock dwelling VA falls by about that; the no-shock discrepancy share (sdn_share_path) re-solves. No outcome predicted beyond that.

**Bars, clone (set before running).**
1. Row screen PASS, W3e on its standing bar.
2. History: AU_VN_DW unchanged. Of every series in dbase_updated.mat only AU_PADJ_DW may differ above 1e-10; the joint differs in AU_VN_DW's line and no parameter moves more than 1e-9 relative.
3. The equation reproduces the strip: margin RMS Q1-40 within 0.02 of cfD on the belief arm (0.104) and the target arm (0.118); margin at Q80 within 0.05 of zero on both.
4. Other arms: GDP, unemployment, year-ended-CPI quarter rate, rate deviations move at most 0.01 pp against the record. Tier 0 said 0.003.
5. Launch, PT1's bar: YUP within a factor 1.5; no-shock GDP, consumption within 0.5 % through Q80. Reported: no-shock dwelling VA, market VA, nominal GDP, margin.

**Tier 0's bar 1 is not moved.** 0.10 stands. cfD read 0.104, a miss of 0.004 which the principal saw when ruling. The clone's number is reported against 0.10 as it stands.

**Landing.** R403 takes the recommendation: clone, then land if bars 1-5 pass. Landing tier, one row: live apply, the live pilot must reproduce the clone's blob, battery NO KILL with no new D0 row, 8 landing examples WALLS PASS, Check SEC and IOA PASS, sentinel: a cell above 0.05 pp is a finding to read. A failure of any is a stop and the row does not land. T3 close is owed afterwards, disclosed.

## Outcome, clone (2026-11-02, blob 43d1771b820a)
1. Screen PASS; W3e witness 7.71e-05 against 1e-2. 2. PASS: 1 of 537 database series differs (AU_PADJ_DW); joint differs in AU_VN_DW's line; 0 parameter lines. 3. PASS: margin RMS belief 0.104, target 0.118, equal to the strip to three digits; Q80 -0.003, -0.029. 4. PASS: every shock arm 0.0000 on GDP, unemployment, CPI rate and rate; the two trend arms at most 0.0034 on GDP. 5. PASS: YUP -0.0866734 unchanged; no-shock GDP, consumption, market VA, nominal GDP and margin 0.0000.
Reported: no-shock dwelling VA -0.07 % Q1, -1.03 % Q40, -1.14 % Q80 against the record; no-shock discrepancy share up by at most 0.084 pp of nominal GDP (Q80); R0 panel 1 move of 208 cells, eps_pibar_au consumption +0.018 -> +0.027. Tier 0's bar of 0.10: 0.104, missed by 0.004, as the principal saw. R0 LR 188 PASS, 0 FAIL.

## Addendum A (2026-11-02, before the landing chain)
Candidate blob 43d1771b820a893a75dda24622978c90bdb5a6d0, battery DVL1, landing tier. Bars as in "Landing" above. Disclosure 26 rewritten from the clone before the chain, so the 8 landing example reports are final.

## Outcome, landing (2026-11-02, §1.-1114)
Live blob equals the clone's, 43d1771b820a. DVL1 NO KILL at the landing tier: D0 OPEN with 1 standing row and no new failure; D1, D2', D3, D4, D5 PASS; D2 21/20/20 unchanged. 8 of 8 landing examples WALLS PASS; Checks SEC, IOA and RC PASS. Sentinel 0 of 768 cells above 0.05 pp, largest 0.00037. Row LANDED, Amendment 59. T3 close owed.
