<!-- model-sha1: 43d1771b820a893a75dda24622978c90bdb5a6d0 | repo-head: 735e862 | flags:  | written: 2026-11-02 -->
# Row FW: the fuel weight in imports reads ABS data (prereg, 2026-11-02)

The principal: "ok fix the data issues, then test the consumption target". `w_m_e` = 0.05 is PORTED-BY-VALUE (unverified), from the reference, with no source. Measured: fuels and lubricants over goods and services imports, ABS 5302, current prices, mean 1993Q2..2026Q1 **0.0789** (`data/build_fuel_import_share.py`; 2024-25 0.082, last 8 quarters 0.084, range 0.03..0.13). A constant weight is kept: the composite is linear and the model has no time-varying weights.

**Change.** `auspac_fuel_lookup` wraps the five reference lookups that read `w_m_e`, `w_m_ne` (prices, imports, supply, build_dbase, financial_anchors). So AU_PI_M's composite, the non-fuel import price history (fuel and total imports stay on data; non-fuel is the remainder), the two import absorption weights and the derived `au_gamma_m_e_w` (= w x -0.19, the ported elasticity unchanged) all move together. Frozen files untouched.

## Bars, clone
1. Row screen PASS; the reported LR rows read against lr_pin.
2. C1: 491 endogenous, 419 declared, 187 exogenous, 781 parameters unchanged; the joint's value of au_wm_e and au_w_m_e equals the measured mean, au_wm_ne 1 minus it.
3. History rule: AU_PI_M, AU_PI_M_E unchanged on history; AU_PI_M_NE moves, read and reported.
4. No-shock launch path (the SP.H2aR5 lesson): through Q80 GDP and consumption within 0.25 %, imports within 0.5 % of the record. Report YUP.
5. Purpose: on the 8-quarter fuel arm P_M at Q4 rises to about +0.65, real income falls more, consumption falls more than -0.032; report, no number bar.

Comparator bands warn. A bar missed is reported, and not moved.

## Landing
If the clone passes it lands PROVISIONAL (BATTERY_TIERS section 7, R284); the batch's landing battery follows.

## Outcome (2026-11-02, clone blob 4b90f712f01b): NOT LANDED, bar 4 missed
- Bar 1 PASS: row screen, W3e TRUE (witness 7.27e-05), 0 sign, 0 band, 4 moves of 208, R0 LR 188 PASS 0 FAIL.
- Bar 2 PASS: 419 / 187 / 781 unchanged; au_wm_e and au_w_m_e 0.0789041, au_wm_ne 0.9210959. Nine parameter lines move, including au_imp_tar_const -0.62633 to -0.63776 and au_ecm_pac_m 0.13894 to 0.15003.
- Bar 3 PASS: AU_PI_M and AU_PI_M_E unchanged on history; 13 series differ, non-fuel and small.
- **Bar 4 MISSED:** through Q80 GDP +0.104 (within), consumption +0.452 (bar 0.25), imports +1.99 (bar 0.5); also AU_IB_NM +0.45, AU_PQ -0.25. YUP -0.08668 to -0.08318. A no-shock level shift; shock responses are not affected. Cause not decomposed; the lower non-fuel gamma and the re-estimated constant at the launch relative-price gap are [inferred].
- Bar 5, reported: fuel arm P_M Q4 +0.42 to +0.67, income -0.15 to -0.20, consumption -0.032 to -0.045, imports -0.072 to -0.119, GDP unchanged.

The bar is not moved here. Accepting the launch shift is the principal's act. `auspac_fuel_weight.m` and `auspac_fuel_lookup.m` stay in this folder until then; `apply_FW.py` copies them from here.
