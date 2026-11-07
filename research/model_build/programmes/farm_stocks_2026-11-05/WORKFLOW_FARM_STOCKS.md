<!-- model-sha1: 430466c6a0cb1aaeb41e5cd30b6ecaa88aac9d49 | repo-head: 4684e26 | flags:  | written: 2026-11-05 -->
# Programme FS: farm stocks in the industry model

Ruling R412 (register §1.-1134). The principal ruled for the full block on 2026-11-05, after a review of how farm inventories are mapped through the IO bridge, the model and Check IOA. Decision 2: farm exports are the unprocessed bundle. Decision 3: farm inventories on history are ABS data.

Model of record: 430466c6a0cb (RX1, Amendment 63). Nothing in this document changes it.

## 1. What is wrong now (FS0, measured: `evidence/fs0_scoping.txt`, `tools/fs0_scoping.py`)

| # | Finding | Class |
|---|---|---|
| F1 | `AU_IV_AG` (consumption_joint.mod:3121) enters `AU_YHAT_DOM` (:3130) and so `AU_YHAT_NM` (:3133), a live state in the PAC expectation vectors (consumption component 2 weight 0.249, component 3 0.162; also housing, labour, prices) and in `AU_IB_NM_HAT` (:2413). It does not enter `AU_IV_L` (:3127) or `AU_YER`. On a farm supply shock, `AU_YHAT_NM` sees positive stockbuilding while Check IOA's FARM term subtracts the unabsorbed farm output from market VA. The farm buffer was withdrawn from GDP on 2026-09-23 (§1.-546) but left in `AU_YHAT_DOM`. | [stated] equations; the IRF sign [inferred] |
| F2 | The rule stocks 0.0163 of every unit of farm gap, out of a farm VA share of 0.0213, because `au_chi_ivag = 1` is PORTED. Against ABS farm inventories (A2302516K, year-ended, 204 obs), the actual flow has sd 0.051 % of GDP against the rule's 0.208. The correlation is 0.19 and the slope of actual on rule is 0.047. | [inferred]: an HP cycle of log farm VA, not the model's capacity cycle |
| F3 | The aggregate stock law (`au_lambda_iv` 0.2553, `au_psi_iv` 0.1978) was estimated on total inventories (5206 col 119, A2304112A, farm included; `data/pac_blocks/estimate_inventories_stock_ec.m:28`), and its accelerator reads `AU_Y_GAP`, which includes the farm gap. A farm shock therefore gets two stock responses in `AU_YHAT_DOM`. Farm stocks are 12.8 % of inventory variance quarterly (original, mostly seasonal) and 3.1 % year-ended. | [stated] |
| F4 | The IO bridge computes sector contents for the inventories leg inside its partition assert (`data/build_io_bridge.m:679`) and emits none except `tlsp_inv`. In the benchmark year the inventories column is 6.4 $bn net, 74 % directly imported. The farm rows are a −1.30 $bn run-down, so the farm content is −0.079 per $ of inventories (−0.9 % of farm VA). A one-year net change is not a structural content, so not emitting it is right. The reason is written nowhere. | [stated] |
| F5 | Check IOA puts `IV_net` 100 % into market VA with no import content: the import index `AU_IAD_L` (:2827) has no inventory weight. RMS on the demand arms is 0.29–0.42 $bn. Already a stated limit of the check. | [stated] |
| F6 | On history, `AU_IV_STOCK` and `AU_IV_AG` are built from the model's own laws (`auspac/data/build_dbase.m:1399-1416`), and actual ABS inventories, farm and non-farm, sit in `AU_REST_DEM` (:930, :1461). R412 decision 3 resolves this for farm. | [stated] |
| F7 | Found on the way and not in scope: `AU_X_RES` is built from ORIGINAL BOP series (`data/abs_bop_goods_exports_cvm_2026q2.csv`, TSEST 10), while `AU_X` is seasonally adjusted, so `AU_X_NR = AU_X − AU_X_RES` carries resource-export seasonality. FS1 builds the seasonal filter this needs. Applying it to `AU_X_RES` changes the record's history, so it is a separate row for the principal. | [stated] |

## 2. The design (R412)

Farm stocks are a temporary timing buffer between supply-determined farm output and its main use, exports. They are an exact $bn stock-flow account that the farm export equation clears, and they enter GDP. They are not a gap-share term in the market demand gap.

1. **Farm output** is unchanged: `AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG)` (:3268).
2. **Farm exports `AU_X_AG`** are a new host, split out of `AU_X_NR`. The non-resource host becomes "other" exports, `AU_X_OTH = AU_X − AU_X_RES − AU_X_AG`, at the bridge's `*_xoth` contents (already emitted: `m_xoth`, `ag_xoth`, `imp_xoth`, ...). The farm host's growth error-corrects on its target and on the farm stock carried into the quarter, relative to farm output (stock clearing). The clearing speed is ESTIMATED (FS2).
3. **The exact farm buffer**, on the mining pattern (`AU_BUF_M`, :2809):
   `AU_BUF_AG = AU_Q_AG − AU_XR_AG·(AU_AG_DOM + ag_xag_c·AU_X_AG)`, where `AU_AG_DOM = Σ_k ag_k·F_k` over C, I and G (and `ag_xoth·AU_X_OTH`). `AU_XR_AG` is solved on history so that `AU_BUF_AG` equals the ABS farm inventory flow (seasonally adjusted, chain volume, $bn): history is data (R272, decision 3). On the projection `AU_XR_AG` is held exogenous at its launch value, as `AU_XR_M` is.
4. **GDP:** `AU_IV_L = non-farm stock law + AU_BUF_M + AU_BUF_AG`. `AU_REST_DEM` nets the ABS farm inventories out on history.
5. **Remove `AU_IV_AG`** from `AU_YHAT_DOM` (:3130) and `AU_Q_DIV_L` (:3181). Retire the variable, or keep it as a report of `AU_BUF_AG` as a share of GDP; FS3 decides by reader search.
6. **Re-estimate the aggregate stock law on non-farm inventories:** ABS total SA (A2304112A) less the FS1 farm SA series; `IST_NFARM` (private non-farm) and `IST/GNS` (public authorities) are original only. Its accelerator keeps reading `AU_Y_GAP`, or reads the non-farm gap `AU_YHAT_NONFARM` (:3178) if FS2's estimate prefers it (test against the anchor it replaces, not only against 0).
7. **Check IOA:** the FARM term becomes `AU_BUF_AG` plus the farm export content, and `IV_net` loses the farm buffer. The §1.-1101 departure (1), "farm row not closed", closes. S3 gains the new identities.
8. **The nominal layer (IOC2):** farm exports at the bundle IPD; nominal farm inventories at the farm VA price. FS3 states the exact form before building.

**Long run (what the IG3 buffer failed):** stocks are stationary relative to farm output, and exports absorb all of a permanent farm supply change. The withdrawn buffer left a permanent farm inventory flow (+0.010 % of GDP/q) because farm exports sat in the non-resource host at the average content and moved with the real exchange rate. Here the RER moves `AU_X_OTH` at `ag_xoth` content, and the farm host's stock-clearing term brings the stock back. FS5 walls this on every LR arm.

## 3. Rows

| Row | What | Model change | Exit |
|---|---|---|---|
| FS0 | Review and scoping (this document, `evidence/fs0_scoping.txt`) | none | DONE |
| FS1 | **Data row.** (a) Raw ABS API files into `data/`: BOP_GOODS CVM and IPD for 1200, 1250, 00, 05, 22, 26 (and 1100, 1000 as controls); ANA_EXP farm, non-farm and total inventories CVM (original) and total SA. (b) A builder that chain-aggregates the bundle (annual-overlap Laspeyres on CVM × IPD) and seasonally adjusts the bundle and farm inventories with one additive X-11-type filter, written once and asserted. (c) The IO year pinned from the workbook, or the ABS release it came from, and the farm-export margin read from IO Table 4. | none | FS1 bars below |
| FS2 | **Tier 0 estimation.** (a) The farm export law with stock clearing; (b) the non-farm stock law; (c) local projections of a farm output surprise on exports, stocks and domestic use (ABS data), the measurement the clearing speed must reproduce. Estimated on original data with seasonal dummies AND on the FS1 SA series; the two must agree. | none | estimates with t-stats; the LP split |
| FS3 | **Build in a clone.** `apply_FS3.py` (anchors asserted once): new hosts and identities (steps 2–8), `build_dbase` history, block estimation, the MCE/HY generators (`build_joint_mce.m`), Check IOA. PREREG_FS3.md written before any run, with predictions, bars and kill clauses. | clone only | clone pilot ALL PASS, Check RC, IOA PASS |
| FS4 | **Tier D** on the record (`DEV_PATCH`, then `DEV_MCE=1`) | none (dev workspace) | Tier D supports the candidate |
| FS5 | **Screen** (`run_screen.sh`, clone): pilot and PF walls, every LR arm, the launch path | clone | screen PASS, the FS5 bars |
| FS6 | **Landing battery** (unused tag: `git ls-files auspac/ledger` first), every D-row read, hand acts, Glance republished | live | NO KILL, Amendment |

### Bars fixed now (before any FS1/FS2 run)

- **FS1-B1:** the bundle's chain aggregate reproduces the sum of components' nominal values to 1e-9 in every quarter, and its CVM growth is within 0.1 pp/q of the share-weighted component growth.
- **FS1-B2:** the seasonal filter preserves calendar-year totals of the original to 1 % of the series' sd, and its seasonal factors sum to 0 ± 1e-9 over each year. The filter's own control: applied to ABS total inventories original (A2302518R), it reproduces ABS's SA (A2304112A) with year-ended RMS below 0.1 % of GDP. A filter that cannot reproduce ABS on the total is not used on farm.
- **FS1-B3:** bundle (nominal, IO year) / IO farm-sourced exports (26.1 $bn at basic prices) lies within the IO Table 4 farm-export margin ±10 %. Outside it, the bundle definition is revisited before FS2.
- **FS2-B1:** the stock-clearing coefficient is significant (|t| > 2) with the sign that drains the stock. If not, stop and report to the principal: the design assumes it.
- **FS2-B2:** the estimated system, simulated on history, reproduces the LP split's year-ended share of a farm surprise that lands in stocks within ±50 % (data: the FS0 slope 0.047 of the old rule).

FS3–FS5 bars go in PREREG_FS3.md. Standing rules they must include: a new level state's Tier 0 reads EVERY LR arm; score history rows on the baseline launch path; the launch seam (Q1 error correction on a lagged gap); the IG3 kill (no permanent farm inventory flow on the permanent terms-of-trade and productivity arms, with the stock/GDP ratio at Q400 bounded); and test every estimate against the anchor it replaces.

## 4. Not in scope

- `AU_X_RES` seasonal adjustment (F7): a separate row, for the principal.
- An inventories column in the import index (F5): a stated limit, unchanged.
- A farm VA price law (`AU_PADJ_AG` stays an add-factor, IG7a pattern).
- Closed rulings: none of the §5 closed items is touched. `alpha_c_r = 0` is unaffected.

## Addendum A (2026-11-05, written before any FS1 run)

- **FS1-B2 amended (stricter, before the run).** (i) "Calendar year" becomes "financial year": every input starts on a September quarter and ends on a June quarter, so whole financial years cover the sample and no partial year needs a convention. (ii) The control is too weak as written: a filter whose seasonal sums to zero within each year reproduces ABS's year-ended SA almost by construction. Added: **FS1-B2q**, the filter on ABS total inventories (original, A2302518R) reproduces ABS's SA (A2304112A) with QUARTERLY RMS below 0.15 % of GDP, against an ABS SA sd of 0.57 and an original sd of 1.15 (FS0). The year-ended bar stays.
- **FS1-B1 control added (before the run).** As written, B1 holds by construction. Added: **FS1-B1c**, the same chain aggregator applied to the four ABS rural sub-items (1150, 1200, 1250, 1300) reproduces ABS's own rural aggregate 1100 with quarterly growth RMS below 0.1 pp.
- **FS1-B3 reference read (before the run).** The IO year is 2021-22 (ABS 5209.0.55.001; `data/build_io_bridge.m:834`). IO Table 4, farm product rows 101–501, exports: basic 25.455 $bn, margins 6.357, purchasers' 31.812, so a purchasers'/basic ratio of **1.250**. B3 reads: bundle FY2022 nominal / 26.103 (Table 5 farm-sourced exports, basic) within 1.250 ± 10 %. Table 4 is product-axis and Table 5 industry-axis (25.5 against 26.1); disclosed, not adjusted.

## Addendum B (2026-11-05): ruling R413, the FS1 controls re-taken (written before the re-run)

The first FS1 run failed three controls as fixed: B1c 1.70 pp (bar 0.1), B2q 0.318 % of GDP (bar 0.15), B2y 0.151 (bar 0.1). B3 passed at 1.339 in [1.125, 1.375]. Measured causes, all in ABS's own data:
- B1c: the miss is 1974–86 (3.6 pp), before the bundle's span (it starts 1985Q3). From 1986 it is 0.16–0.27 pp, against 0.7–3.1 for a simple CVM sum and a quarterly-overlap Laspeyres.
- B2q: post-2005 it is 0.144–0.145, before 2005 0.36–0.43. ABS's original total differs from farm + non-farm + public by 0.37 % of GDP RMS (non-additive chain volumes), so ABS's SA total is likely derived from SA components.
- B2y: ABS's SA misses the original's financial-year totals by 0.134 % of GDP RMS, which is above the bar, so no total-preserving filter can pass.

The principal ruled (R413): "Re-take the controls". Fixed before the re-run:
- **B1c′:** the aggregator against ABS 1100, quarterly growth RMS on quarters from 1986 on, below **0.3 pp**.
- **B2s (replaces B2q and B2y):** residual seasonality. Regress the series on a constant and three quarter dummies. The test is on the level as % of GDP for inventory flows, and on Δlog for the export bundle. On the SA series, the dummies' F-test has **p > 0.05**, on the whole sample AND the last 40 quarters. On the original series, the same test **fires (p < 0.01)** on the whole sample: the control.
- The ABS SA comparison (quarterly and year-ended RMS, by era) is printed as a disclosure, not walled.
- B1, B2 (financial-year zero sums) and B3 unchanged.

## Addendum C (2026-11-05, written before any FS2 run): the FS2 specification

FS1 PASSED on the R413 bars (`evidence/fs1_build.txt`). The bundle is rebased to FY2024, ABS's reference year, so it is in the units of `AU_X` (A2304114F).

The farm stock cumulated from ABS flows, relative to output (S/4Q), is near a unit root (AR 0.99; 0 → 0.26 → 0.10 over 1990–2022). A clearing term on its level would mostly fit that drift. The design therefore follows the mining host exactly (`AU_X_RES_O`, build_dbase.m ROW IG3). The farm export target is the export level that clears current output net of domestic use:

`x_O = log((Q_AG − XR_AG·AG_DOM)/(c·XR_AG))`, with c = `au_ag_xag_c` = 0.489.

With the buffer equal to the data on history (R412 decision 3), the target gap is `tg = x_O − x = log(1 + IV_farm/(c·XR_AG·X_AG))`. Tier 0 holds XR_AG at Check IOA's farm launch ratio, 1.1031. That is a scale factor, and FS3 solves XR_AG exactly.

- **(a) Farm export law** (OLS, Newey–West 4 lags, 1986Q4–2026Q2, SA data):
  `Δx_t = c0 + a·tg_{t−1} + κ·sg_{t−1} + b·Δx_{t−1} + η·Δq_t + ε`
  - x = log bundle CVM SA; q = log farm VA (`data/sector_va_panel.csv` q_ag);
  - sg = HP(1600) cycle of S/(4Q), the draw-down term, the same construction as the aggregate stock law.
  - **FS2-B1 applies to a**, the speed on the target gap: a > 0 with |t| > 2. κ and η are reported, with their signs (κ > 0 drains the stock).
- **(b) Non-farm stock law.** Control first: reproduce the anchor (φ 0.7447, ψ 0.1978; `data/pac_blocks/results_inventories_stock_ec.txt`) on ABS total SA inventories with the estimator's own construction, to 1e-3. Then estimate on non-farm SA (FS1) and test each coefficient against the anchor it replaces: t = (estimate − anchor)/se. If neither moves at |t| > 2, the anchor stays (no change for its own sake), and that is disclosed.
- **(c) The matching statistic for FS2-B2.** Farm VA innovation e_t is the residual of an AR(2) on Δlog q. Local projections give the first-year stock share: Σ_{h=0..3} IV_{t+h} over Σ_{h=0..3}(Q_{t+h} − Q_{t−1}), each regressed on e_t. The simulated counterpart is the (a) system:
  - a 1 % farm VA impulse decaying at `au_rho_ag` 0.6766;
  - domestic farm content held fixed;
  - IV = Q − XR(D + cX) in levels, at the last four quarters' means.

  FS2-B2: the simulated share lies within ±50 % of the data share.

## Addendum D (2026-11-05): FS2 result. THE STOP CONDITION FIRES; the stock-clearing design is rejected by the data

`evidence/fs2_tier0.txt` (`tools/fs2_tier0.py`, specification Addendum C, fixed before the run).
- **FS2-B1 FAIL.** The speed on the target gap is a = −0.037 (NW se 0.050, t −0.74): wrong-signed and insignificant. The draw-down term κ = −0.763 (t −1.92) is wrong-signed. Farm output growth same quarter: η = +0.547 (t +2.95). R² 0.12. Dropping κ or η does not change a's verdict.
- **FS2-B2 FAIL.** The data's first-year stock share of a farm VA innovation is −0.008 (local projections, 201 obs): farm inventories do not absorb farm output surprises. The estimated system diverges (exports −2,468 % by Q40), so its share of 1.069 is not a measurement of a working system.
- **(b) Non-farm stock law.** φ 0.7445 (vs anchor t −0.01), ψ 0.1931 (t −0.14): THE ANCHOR STAYS (au_lambda_iv 0.2553, au_psi_iv 0.1978). The control reproduces the anchor to 3.4e-3, not 1e-3 (φ 0.7481 vs 0.7447, ψ 0.1965 vs 0.1978, 207 obs against the record's 206): a later 5206 vintage. Disclosed; it decides nothing, since the non-farm estimate equals the anchor either way.
- **EXPLORATORY, after the stop (`tools/fs2_explore_export_law.py`, `evidence/fs2_explore_export_law.txt`; not a bar).** Farm exports error-correcting on farm OUTPUT fit:
  - free: a −0.196 (t −4.13), θ 1.51, η +0.491 (t +3.11), R² 0.23;
  - θ = 1 imposed (exports a constant share of farm output): a −0.209 (t −4.62, half-life 3.0 q), η +0.444 (t +2.78), trend t +2.08.

  Farm surprises leave as exports within about a year, and stocks do not move.
- Per §3, FS2-B1: stop and report to the principal. Nothing is built.

## Addendum E (2026-11-05): ruling R414, the re-specified design (supersedes §2 steps 2, 3, 6 and 7)

The principal ruled "Output-driven exports" after FS2's stop.
1. **Farm exports `AU_X_AG`**, a new host in exports.mod, error-correcting on farm OUTPUT with the long-run elasticity θ = 1 imposed (a constant export share; the free estimate 1.51 is disclosed). Speed, impact and lag are estimated in exports.m, on the block's own sample, with the resource host's stop rule (|t| > 2 on the speed). No trend: the θ = 1 Tier 0 trend (t +2.08) is disclosed, not modelled.
   - `AU_X_NR` becomes non-resource NON-FARM exports, with history AU_X − AU_X_RES − AU_X_AG, at the bridge's `*_xoth` contents. Its ported speeds stay, its target constant is re-estimated, and its farm leg `au_x_ag_val·AU_X_AG_USE` is removed.
   - The composite target, `AU_X_SUM`, `AU_MN_DOM`, `AU_Q_NMK_DEM_L` and `AU_Q_NM_DEM_L` carry the farm leg at the `*_xag` contents. `AU_X_AG_USE` becomes the actual farm-export deviation growth.
2. **Farm inventories exogenous, `AU_IV_FARM`** ($bn, chain volume, SA; ABS data on history, R412 decision 3). It leaves `AU_REST_DEM` and enters `AU_IV_L`, and takes no shock response (it holds its no-shock path in every regime). Its projection is fixed in PREREG_FS3.
3. **`AU_IV_AG` retired** (equation, history, and the unread `au_chi_ivag`).
4. The non-farm stock law is unchanged (FS2(b): the estimate equals the anchor).
5. Check IOA reads the new legs and prints the farm inventory term on its own.
- Tier D (FS4) can test only step 3 (an edit to the generated joint). Steps 1–2 need new histories, so they go to the clone screen; disclosed.

## Addendum F (2026-11-05): rows FS3–FS6 done, FS3 landed (register §1.-1137)
- **FS3 build** in a clone (`tools/apply_FS3.py`, `tools/fs3_chain.sh`). The prereg is `PREREG_FS3.md`; its outcomes are in Addenda A–B.
- **FS4 (Tier D, step 3 only):** `evidence/fs4/run_dev_FS4A.log`. One R0 move (eps_tot_perm consumption at Q160), 0 sign changes; LR 96 PASS.
- **FS5 screen:** stopped at S6 on the record's standing W3e (read provisionally, for the principal).
- **FS6 landing:** FSL1 NO KILL, record 4b78d43274ee, Amendment 64. The post-landing hand acts are listed in §1.-1137.
- **Not done (owed):** the T3 close; the paper prose for the farm block.
