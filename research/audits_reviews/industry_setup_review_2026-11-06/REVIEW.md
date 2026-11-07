<!-- model-sha1: 4b78d43274ee1ec61f62aaf4ee51ba87f5b9cc5f | repo-head: 5b593f1 | flags:  | written: 2026-11-06 -->
# Industry setup deep read (2026-11-06)

Read-only review of the dd model's industry structure after programme FS (register §1.-1134..-1137). It was done by four parallel reads:
1. the sector VA layer;
2. the IO bridge;
3. sector supply and labour;
4. sector prices and data.

Every finding marked **V** below was re-checked against the code or data by the orchestrating session before it was written here. The others are the reviewers' measurements: each cites its artefact, and the reviewers' scratch scripts are not tracked. Nothing in the model was changed.

## HIGH

**H1. V. The nominal layer is re-based to FY2025-26, but the ABS reference year is 2023-24.**
- The rule is at `auspac/data/build_sector_layer.m:61-67`, and the same rule is in `fiscal.m:160-180`. It picks the July–June year that minimises |GDP − GVA − TLS − SD|.
- Chain volumes are additive in the years after the reference year, not in it. Measured gaps: FY2024 6.6e-5, FY2025 3.7e-7, FY2026 3.6e-7 of GDP. The rule therefore picks 2025-26 on rounding noise (pilot: `FOUND = 2025-26`).
- In `data/au_industry_deflators_q.csv`, nominal/volume = 1.0000 in FY2024 for all six groups. The ABS IPDs (`ipd_ib`, `ipd_x`, `ipd_m`, HFCE) average 100 in FY2024.
- Effect: each sector's nominal VA = ABS nominal × 100/IPD_k(FY2026). That is mining ×1.12, farm ×0.80, dwellings ×0.89, non-market ×0.92, market ×0.94. Launch nominal mining share is 11.5 % against ABS 9.7 %; farm 2.5 % against 2.9 %.
- Live reach, V for the trade balance: `AU_SHE_X`/`AU_SHE_M` → `AU_TB_GAP` (`consumption_joint.mod:2487`) → `AU_NFA_GDP` → `AU_S_GAP`. `AU_YEN` → `AU_B_G`, `AU_W_G_GAP`, `AU_TAU_G_GAP`. `AU_GOS_M`/`AU_VN_M` → `AU_REV_RES_GAP`. `AU_PROP_HR` → `AU_S_H_GAP`.
- The rebasing explains part of the 3.25 % nominal discrepancy at launch [inferred].
- `KNOWN_LIMITATIONS.md` 28 ("nominal VA by sector equals the industry accounts on history") and the comment "THE EXACT NOMINAL LAYER, inert" (`simulation/identities/model.inc:47`) are false.
- Register: F8 (§1.-725) judged the rule "right for the current vintage"; no entry records the defect.
- Fix: take the year where the ABS IPDs average 100. Wall each sector's nominal VA against ABS nominal, and nominal GDP against ABS.

**H2. V. Non-market content of non-government demand inflated 27 % by a ported closure scalar.**
- The scalar is `au_n_*` = IO bridge × s_n = 1.270867. For example, `au_n_cnr` 0.12877 = 0.10132 × 1.27087. Government's own content `au_w_nm_g` 0.5771 is left raw.
- Origin: `research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/derive_stage_jk_pins.m:70-81` forced the reference's typed round weights onto the chain-volume share 0.1849. In the dd level form, the constant `au_yhat_nmkdem_const` already absorbs the level, so the scalar now only distorts relative weights.
- It is live in `AU_Q_NMK_DEM_L` (`consumption_joint.mod:3189`), and from there in non-market VA and its employment leaf. Consumption, investment and export shocks move non-market VA about 14–29 % too much, and government consumption about 10 % too little. The difference lands in the market residual.
- The supply.m C-A3 control asserts the closure the scalar was built to force, so it cannot see it. Check IOA's stated limit covers "a coefficient wrong on every path".
- Fix: raw bridge contents × the per-leg basis factor (1 − tlsp_k)/(1 − tax_k), with no s_n. Then re-mint the constant.

**H3. V. `AU_YHAT_NM`, the market output-gap state in every PAC expectation, has no consistent sector boundary.**
- `AU_YHAT_DOM` (`consumption_joint.mod:3135`) puts TOTAL exports in at `au_ldsh_x` 0.248. Resource exports are about half of exports, and their non-mining content is about 0.18, so the loading is about 5.6× the content-weighted one [inferred].
- It also carries the change in `AU_IV_M`, a gap-share mining-inventory rule (:3129). That rule is not in GDP, where mining inventories are `AU_BUF_M` (:2820, :3132). It is the direct analogue of the farm `AU_IV_AG` removed by FS3.
- Since FS3, farm exports reach it through `AU_X`: +0.004 pp at Q1 per 1 % farm gap, against +0.025 via the old route (fs3 Tier 0 dump).
- On history it correlates 0.34 with `AU_Y_GAP`. On the monetary arm it is −0.035 at Q8 against −0.29, and it flips sign at Q12.
- Register: R355 (§1.-1050) filed its re-specification; the SP.N1 scope names it. Nothing records the export or inventory content.
- It feeds the belief VAR (the insulated belief VAR is a closed item), so any re-specification is the principal's.

## MEDIUM

**M1. V, a consequence of FS3.** A farm supply shock lowers the other sectors at Q1: −0.82 per $ of farm VA (`auspac/probes/sector_layer_report.txt:56`), against about −0.62 on the RXL2 record ([inferred] from PREREG_FS3 Addendum A's Q1 GDP delivery 0.38) and −0.64 at IG3 (§1.-546). With farm inventories exogenous, a harvest the export host has not yet shipped is absorbed by the market residual (`AU_Q_NM` = GDP − other sectors, :3261). That opens a negative market demand gap, which feeds market hours, prices and imports. Disclosure 52 cites only the delivery to GDP. Owed: re-disclose, and ratchet Check SEC's Q1 "other" column.

**M2. V. Market capital includes agriculture; market VA and hours do not.**
- `data/build_market_sector_capital.m:39` defines k_market = all − dwellings − O − P − Q.
- Agriculture is 182.9 of 3,623.7 $bn (5.0 %) in 2025 and 9.7 % in 1993. `AU_IB_NM` also includes agriculture (4.2 %).
- The comment at `build_dbase.m:658-667` ("production's own nm partition") is false.
- Not disclosed. Other services (OTC) are disclosed under R311.

**M3. V. The dwelling VA price has no level anchor.**
- `AU_PI_Q_DW` (`consumption_joint.mod:2556`) is an AR(1) on wage-inflation gaps: a wage-level shift passes through 0.0967/(1 − 0.6848) = 0.31.
- A permanent price-level shift therefore leaves the dwelling VA price permanently low relative to other prices, and the difference lands in the market margin.
- The LR walls test real levels and the CPI/VA relative price, not sector relative prices. The non-market price (0.54) falls under the closed R110 (Baumol).

**M4. V. The product-tax content of consumption is blended over rent.**
- `AU_TLS` (:3411) applies `au_tlsp_c` 0.0807 to all of `AU_HH_COR`. IO Table 4 gives 0.096 for non-rent and 0.019 for rent.
- A non-rent consumption shock under-collects taxes by about 16 %. Check IOA uses the same blend.

**M5. Typed weights and blended contents in the import-demand index.**
- `iad_weights.m:28-36,136-140` types the weights and blends the contents. Effective import response per leg against the bridge: resource exports 1.52×, other exports 0.67×, farm exports 0.81×.
- The comment says the sub-splits do not exist; they now do.
- This is ruled departure §1.-1101 (3), whose "own measurement" is owed.

**M6. The quarterly sector deflators carry their interpolation indicators' commodity loadings.**
- `data/build_industry_deflators_q.py` interpolates within each year on indicators. Market price q/q has a −0.20 correlation with A$ commodity prices, against +0.02 at financial-year frequency.
- The price PAC host and the dwelling and government price residuals are fitted on these quarterly series, including 4 extrapolated quarters.

**M7. The non-market gap law keeps a ported +0.12 (`au_beta_nmk_c`) against a significant −0.27 (t −2.5) on dd history.** The SP.N1 scope measured −0.248 and called for "a disclosure or a later row"; neither exists. This breaks the coefficient rule. The loadings are small.

**M8. Mining inventories are possibly counted twice in simulation [inferred].** `AU_IV_STOCK` reads `AU_Y_GAP`, which includes mining, while `AU_BUF_M` separately books unsold mining output. `AU_BUF_M` ≡ 0 on history, so only the simulation sees it.

**M9. The mining VA price law converts US$ commodity prices at the TWI, not at A$/US$.** See `prices.m:487-490`. The cross-rate gap has sd 2.4 pp/q. No ruling covers it (R204–R206 were superseded by SP.H5).

## LOW
- **Contents and their routes.** Bridge contents reach the model by three routes: live CSV reads (tlsp, mn, od_rent), `pprod` from the frozen object (n, m) and typed literals (μ_iad). Nothing asserts that they agree, so a new IO vintage would update only the first route.
- **Reporting-only machinery.** `AU_Q_NM_DEM_L`, the `au_m_*`/`au_w_*` weights and `AU_XDD` feed only reporting. The `supply.mod` [H] comment calls it "THE DEMAND AGGREGATE". `build_io_division_rows.m` is dead: nothing reads its output, it asserts a superseded pin, and its header mislabels Table 2 as industry-by-industry.
- **Stale comments.**
  - "inert" on the nominal layer, and "reaches only the nominal reporting layer" (`build_sector_layer.m:90`);
  - the stated readers of `AU_QNM_ABS` (it has none);
  - `AU_EPS_Q` "shared with AU_YHAT_NM_DEM";
  - `consumption.mod:879-883` ("zero at launch"; the value is 0.493);
  - `employment.mod:339`;
  - `io_content_weights.m:13-14` (names `AU_XR_AG`);
  - the Check IOA docstring ("farm has no export split");
  - the coverage_map ground on `dln_y_star`.
- **Data-builder hygiene.**
  - Loose tolerances: additivity at 1 % of GDP against a measured 0.11 %; the wedge at 2–12 % against a measured 5.9–8.8 %.
  - Hard-coded column indices in `build_market_sector_capital.m`.
  - The reference year typed `== 2024` in two builders.
  - The ABS 5204 2025-26 release, if out, would benchmark the 4 extrapolated quarters [unverified].
- **Ported coefficients.** `au_l_ygap_sr` (b5_n/w_qn_nm) was ported from a 98 %-of-employment host and is applied to market hours (65 %). `au_w_qn_nm` 0.583 is typed from the reference, where live GVA gives 0.581.
- **Already ruled.**
  - Aggregate potential is not built from the sector potentials (LD1, §1.-636/-973, disclosure 33): RMS 0.66 pp from the VA-weighted gap.
  - Sector add-factors trend; mining −0.41 %/q over 40 q (disclosed, §1.-510).

## Checked and fine
- **Volumes:** everything is SA chain volume in $bn from one 5206 T6 vintage, and `AU_YER` equals ABS GDP exactly.
- **Sector boundaries:** ANZSIC agrees across VA, Labour Account employment and the IO bridge (A, B, O+P+Q, 6700/6701); capital is the exception (M2).
- **Adding-up:** exact on history (2e-16) and in simulation (3.4e-13).
- **IO contents:** for all 12 legs, VA + imports + taxes sum to 1. The contents are Leontief totals on a consistent basis, and imports are subtracted once (no import double count).
- **Margins and taxes:** margins sit in the trade industries; `tlsp_*` add to GDP − GVA.
- **Mining law:** nominally homogeneous. Mining capacity is 0.51 capital + 0.49 effective labour.
- **Sector heads and long run:** sector heads add up to `AU_N`. LR1/LR2 pass for the sector gaps. Long-run sector shares are sane.

## Not checked
- IRF effects of any fix (no MATLAB was run).
- The nominal discrepancy beyond the rebasing part: ABS current-price GDP is not in the repo.
- MCE and HY leak arms.
