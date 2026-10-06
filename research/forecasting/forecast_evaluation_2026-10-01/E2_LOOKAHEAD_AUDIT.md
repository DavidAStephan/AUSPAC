<!-- written: 2026-10-01 by the E2 audit agent | repo-head: 75a008a6 -->
# E2 — look-ahead audit of the T2 recursive pilot

Read-only audit of `dd_twin/run_pilot.m` (steps 1–10), its helpers, `parity/twin_baseline.m` and `probes/unconditional_close.m`.
**Line numbers are repo-head 75a008a6.** The E1 cut-off (`twin_cut.m`, `twin_data_end.m`, the `get_series.m` edit, `twin_cut_guard`)
was being written into the working tree during this audit, and it shifts `build_dbase.m` by +1 after line 406. §1 records which sites
those edits cover. Tags: `[stated]` = read in code or measured in this session; `[inferred]` = not verified by a run.
**Coverage limit:** I read `build_dbase.m` in full and the helpers it calls. For the block scripts (`blocks/*.m`) I worked from greps
(read sites, dates, count asserts) and from the parameter-movement measurement in §4, without reading each block line by line. §2's
block rows are therefore partial, and they are marked as such.

## §1 Raw read sites (the set the cut-off must cover)

| file:line | file read | freq / date column | truncation reachable? | note |
|---|---|---|---|---|
| data/build_dbase.m:97 | data/manual_data_quarterly.csv | Q, `date` yyyy-mm-dd | yes (E1 `twin_cut`) | panel grid `mk`, starts 1993Q1; every `align_on` target |
| build_dbase.m:148 | data/mining_investment_quarterly_cvm.csv | Q, `date` | yes (E1) | ⚠ the file is itself a Denton disaggregation of ABS 5204 **annual FY** benchmarks (`data/build_mining_investment_quarterly.m`), with the last quarters extrapolated. TWO-SIDED pre-processing: truncation cannot undo it |
| build_dbase.m:151 | data/model_data_quarterly.csv | Q, `date` | yes (E1) | GRCPAIAD, A2304114F/115J, A2304080V, FXRTWI_full |
| build_dbase.m:181 | data/dwelling_data_quarterly.csv | Q, `year`+`quarter` | yes (E1) | |
| build_dbase.m:224 | data/au_domestic_deflators_q.csv | Q, `date` | yes (E1) | |
| build_dbase.m:230, :1413 | `get_series` → data/model_data_quarterly.csv (A2303940R, A2302916W) | Q, `date` | yes (E1 edit in data/get_series.m) | |
| build_dbase.m:360 | data/wdr_observable_q.csv | Q, `q` 'YYYYQn' (`#` header lines) | yes (E1) | weights are lagged 3-year export shares (one-sided). The China leg is SA'd by quarter dummies over the full sample (TWO-SIDED, small) `[stated: file header]` |
| build_dbase.m:404 | data/abs_rba/abs_5206_vol.csv via `load_abs_csv_col` col 115 | Q, ABS format day-first, 1-based key | yes (E1 adds a filter after the read, working-tree line 407) | |
| build_dbase.m:445 | data/labour_macro_series.csv | Q, `date` (1959/1978 grid) | yes (E1) | `capital_nonfarm_cvm_annual_interp` is an ANNUAL series, linearly interpolated (TWO-SIDED within the year). It is used only as the PIM anchor at the first quarter (≈1993), so it does not leak at origins ≥2010 `[inferred]` |
| build_dbase.m:1227 | data/abs_bop_goods_exports_cvm_2026q2.csv | Q, `TIME_PERIOD` 'YYYY-Qn' | yes (E1) | |
| build_dbase.m:1237 | data/sector_va_panel.csv | Q, `date` | yes (E1) | plain ABS 5206 T6 columns (one-sided) |
| build_dbase.m:1395 → dd_twin/emp_division_shares.m:12 | data/abs_labour_account_emp_by_division_q.csv | Q, `TIME_PERIOD` | yes (E1) | shares held flat outside the ABS range |
| build_dbase.m:311; blocks ×~20 (consumption.m:50, policy.m:58, financial.m:51/62/106/244, mining.m:26, business_inv.m:25, dwelling.m:27, employment.m:40, prices.m:45, wages.m:27, exports.m:28, imports.m:43, fiscal.m:25/951, supply.m:49, financial_anchors.m:16, fiscal_cit_history.m:16); build_sector_layer.m:8 | dd_twin/ported/model_object.json | none (constants) | **NO** | the frozen ll reference's full-sample values: LEAK class (§3) |
| build_dbase.m:893 iad_weights; :1240 io_content_weights; tls_weights.m:24; build_sector_layer.m:168; supply.m:843 | data/io_bridge_coefficients.csv (and ported mu_iad_*) | none (AU I-O 2021-22) | **NO** | constants from a 2021-22 I-O table: LEAK for origins before 2022 |
| make_design2.m (run_pilot.m:115); prices.m:160; wages.m:33,104; fiscal.m:86; financial.m:339 | archive/aux/aux_*.mod, archive/au_pac.mod | none | **NO** | frozen companion coefficients (Design II mint) and ll literals: LEAK |
| consumption.m:40; financial.m:1104 | dd_twin/aux/twin_model_object.json | none | **NO** | the RECORD (2026Q2) dd model's compiled values, read at origin t. What is taken was not traced `[inferred: LEAK risk, to trace]` |
| wages.m:232 | a frozen report (`r4b3_frozen_rep`) | none | **NO** | it reads `au_w_slack` from a frozen file `[stated]`: a full-sample constant |
| blocks/dwelling.m:214 | data/house_price_spliced_ext.csv | Q, `date` | yes (E1) | spliced series (splice ratios full-sample `[inferred]`) |
| blocks/financial.m:969 | data/au_mortgage_rate_q.csv | Q, `date` 'YYYYQn' | yes (E1) | |
| blocks/fiscal.m:159, supply.m:837, build_sector_layer.m:7 | data/sector_va_panel.csv | Q, `date` | yes (E1) | |
| blocks/fiscal.m:185, build_sector_layer.m:86 | `get_series('A2303940R')` | Q | yes (E1 via get_series) | |
| supply.m:36, dwelling.m:559, fiscal.m:995 | dd_twin/data/supply_calib.mat | — | rebuilt in step 1 from truncated data | build_dbase.m:780,1313 write it, so it is re-computed per origin (`au_ces_gamma_l`, `au_ces_kl0_nm`, `au_g_world`, `au_yhat_nmdem_const`, `au_ig_tar_const`). Its `delta_k`, `delta_h`, `sigma_nm`, `alpha_nm`, `au_rho_hd` and `au_g_pop` are typed or ported (§3) |
| build_sector_layer.m:12,117,176; fiscal.m:103 | simulation/estimation/{supply,fiscal,financial}/parameter-values.inc | — | rebuilt earlier in the same pilot | downstream reads, not raw |
| build_sector_layer.m:271 | dd_twin/data/nl5_prepass_layer.mat | — | written in the same pilot (pre pass) | downstream |
| every block (`dseries(.../dbase(_updated).mat)`) | dd_twin/data/dbase(_updated).mat | Q | downstream of the cut | `twin_cut_guard` (run_pilot, working tree) asserts it |
| parity/twin_baseline.m:87, :403-405 | dbase_updated.mat; parity/rebase_calibration.txt | — | rebase file re-fitted by unconditional_close.m:66 (T1) | |

## §2 Derived objects (bridge in full; blocks partial)

| object | built at | class | consequence at an early origin |
|---|---|---|---|
| AU_H_Q_YER | build_dbase.m:133-138 | ONE-SIDED (trailing 40q mean) | exact |
| AU_RKB_GAP, AU_PIW_GAP, AU_I10Y_GAP, AU_S_GAP | :158, :255, :915, :918 | TWO-SIDED (full-sample mean removed) | re-centred on data ≤ t; history differs from the record |
| AU_PIBAR, AU_IBAR → AU_I_GAP, AU_PI_GAP | :327-337 | ONE-SIDED recursion (burn-in from the first 8 quarters); constants PORTED | exact up to the ported λ/ω/π_ss/i_ss (§3) |
| AU_UBAR (NAIRU), AU_U_GAP, AU_U (reconstituted) | :455-456, :565, :576 | TWO-SIDED (HP λ=1e5 over 1978–t) | an end-point HP estimate at t, so the NAIRU and the u-gap at launch differ from the record's. This is the main real-time bias in slack |
| LFPR_TR, HRS_TR, LFP/H gaps, NSTAR, NSUP/LSUP | :464-489, :740-741 | TWO-SIDED (broken trend 2002Q2/2008Q3 + COVID dummies + cyclical term, OLS over the whole labour sample) | at 2010Q1 the post-2008Q3 regime slope rests on 6 quarters; the COVID columns are all zero, so the design matrix is rank-deficient (backslash warns and sets those columns' coefficients to 0) `[inferred]` |
| efficiency trend lEbar → AU_ELS_L, AU_YSTAR_L, AU_Y_GAP, AU_PROD_TR, AU_QN_NM_L | :728-747, :771 | TWO-SIDED (same broken-trend fit) | as above; potential and the output gap are end-point estimates |
| CES base quarter `ibase` → au_ces_gamma, au_ces_kl0_nm | :717-722, :769 | TWO-SIDED (argmin\|u_gap\| over the whole sample) | the base can move with t; the assert at :721 can fire if the exact and linear bases disagree |
| AU_KB/KH/K, AU_KB_NM (PIM) | :599-616 | ONE-SIDED accumulation; anchor = ABS stock at the first quarter × typed 2025 shares | the level is scaled by the 2025 shares (§3) |
| au_g_world, AU_G_WORLD, AU_WDR_DD (+_BAR), AU_WDR_CAP | :651-681 | TWO-SIDED (full-sample mean drift; the cumulation is demeaned over the full sample) | drift re-estimated on data ≤ t |
| AU_HD_GAP | :690-703 | ONE-SIDED recursion; ρ typed, g_pop/g_ih PORTED | — |
| g_km | :950 | TWO-SIDED (mean of ΔAU_LSUP_L) + typed 0.175 | assert 0.3<g_km<0.8 can fire on a short sample |
| AU_DLN_KM*, AU_QNM_CYC | :953-970 | ONE-SIDED recursion; w_ttb, δ_k_m, κ PORTED | — |
| AU_QM_TREND | :976 | LAUNCH-ANCHORED (zero at the last AU_IB_M quarter) | normalised at t (fine in real time) |
| AU_QM_GAP, AU_XDD | :978-996 | ONE-SIDED, PORTED coefficients | — |
| M5 chain (AU_Q_NM_DEM_L, AU_YHAT_NM_DEM, NMK, DW, K_DW_*, X_RES_USE, IAD …) | :1075-1157 | ONE-SIDED recursion, then a **LAUNCH-WINDOW normalisation** (last 12 quarters, :1147-1150) | every quarter's level depends on the window ending at t (a real-time object at t) |
| mi8_els0 | :1058 | LAUNCH value | — |
| yhat_nm chain (e3 shares) | :1183-1208 (ydom_launch_shares.m) | LAUNCH shares (expenditure shares at t) | real-time at t; the history is re-weighted by t's shares |
| au_ig_tar_const | :1297 | TWO-SIDED (full-sample mean) | — |
| AU_XR_M, AU_BUF_M, AU_X_RES_O | :1242-1245 | ONE-SIDED (exact ratio); I-O μ constants LEAK | — |
| AU_X_RES_O_EST (exports estimation target) | :1243-1246 | TWO-SIDED (`movmean [4 3]`, centred) | the endpoints shrink at t; the speeds in exports.m are fitted on it |
| AU_IAD_L, AU_IAD_E_L | :893-899 | constant I-O weights (LEAK) × one-sided logs | — |
| AU_N_M/NMK/AG/MKT, AU_NSTAR_MKT_L | :1395-1399 | ONE-SIDED (per-quarter Labour Account shares) | — |
| AU_S_BAR, au_pcom_norm (→ AU_NFA_BAR, AU_GNI_GAP) | financial.m:654-671, :803-804 | TWO-SIDED (whole-sample mean of AU_PCOM_L) | the level shifts with t (the pre-boom mean at 2010) |
| AU_PH_GAP, AU_DLN_PH | dwelling.m:240-256 | TWO-SIDED (whole-sample linear trend) | the 1993–t trend changes the launch gap |
| AU_PV_I, AU_PV_I_UIP coefficients | financial.m:383-390, :550-557 | FULL-SAMPLE CONSTANT (29 typed companion-VAR literals) | — |
| au_rs0, au_she_gx0, au_gosm_y0, au_vnm_y0, au_chi_cit_gos, au_chi_roy_vn, au_prop_launch | fiscal.m:146-229, :589 | LAUNCH values | real-time at t |
| au_yhat_nmkdem_const | fiscal.m:845 | TWO-SIDED window mean | — |
| block `*_tar_const` (consumption, binv, dwl, emp, exp, fisc, imp, mining, wage, yhat_nmkdem) | blocks/*.m | DECLARED NORMALISATIONS (sample or launch means) `[inferred from §4 movement]` | re-computed on data ≤ t |
| block `*_launch`, `au_ldsh_*`, `au_share_n_*`, `au_pc_lvl0`, `au_rs0`, `au_sh_dist0`, `au_w_anchor`, `au_pcom_norm` | blocks/*.m, build_sector_layer.m | LAUNCH values / shares | real-time at t |
| `au_g_*` drift rates (twin_bgp_rate.m:44, sample from 1994Q1) | blocks/twin_bgp_rate.m | TWO-SIDED (sample mean) | re-estimated on data ≤ t |
| block OLS / NLS (rangeOLS 1995Q1 … last obs) | blocks/*.m | ESTIMATED on data ≤ t (start date typed, end derived) | 61 quarters at 2010Q1 |
| Design II h-vectors (`h_pac_*` for consumption, binv, pq, mining) | blocks/design2_mint.m from archive/aux companions | FULL-SAMPLE CONSTANT (frozen companion VARs) | unchanged at every origin (§4: did not move with the vintage) |

## §3 Full-sample constants (the leak list)

| source | what | count |
|---|---|---|
| dd_twin/ported/model_object.json | ll reference values, estimated on its full sample; read at ~22 sites | 242 joint params equal a ported param by name and value, and 136 more equal some ported value (§4) |
| archive/aux/aux_*.mod via make_design2/design2_mint (run_pilot.m:115) | frozen companion VARs → the h-vectors of consumption (4 components), binv, pq, mining | ≈130 h_pac/GN params that did not move with the vintage (§4) |
| data/io_bridge_coefficients.csv, import_content_au.csv (I-O 2021-22) | au_tlsp_* (7), au_mnio_*, au_xdd_* (5), au_od_rent, w_iad_*, μ legs | ≈20 |
| typed literals in build_dbase.m | sh_dw :598 and sh_nm :615 (2025 capital shares); delta_k :596, delta_h :597, sigma_nm :712, alpha_nm :713, au_rho_hd :518, au_phi_lfp :560, rho_wdrcap :649, kappa_xq :762, chi_wdrcap :763, 0.175 in g_km :950 | 12 |
| typed or calibrated in blocks (examples from the joint: au_theta_h 0.323, au_s_tot 3, au_tg_res 0.3, au_uc_k_ss 2.4739, au_lh_anchor 1.6674) | calibrations | part of the 145 "other unmoved" in §4 |
| dd_twin/aux/twin_model_object.json (consumption.m:40, financial.m:1104) | record-model values read at origin t | not traced: **verify (C4 control)** |
| wages.m:232 frozen report | au_w_slack | 1 |
| blocks/belief_core_vals.inc (generated from the ll model; `@#include`d by business_inv.mod:180, employment.mod:174, prices.mod:764; read at belief_core_dbase.m:25) | `bc_*`, rho_pm, b_pm_s_belief | ~all belief-core literals |
| typed in business_inv, employment and prices (subagent read) | 0.175 RBA productivity (twin_bgp_rate.m:44), au_pq_ygap_sr = 0.09/w_qn_nm (FR-BDF), β_discount 0.98 ×3, au_*_scale 1, au_pq_hat_tw 0.01 | ~13 |
| block LAUNCH re-centring (not a leak; the history is re-centred on t) | au_q_gap_launch (business_inv.m:79-83), au_pc_lvl0 (prices.m:1667-1675); AU_DPOP_BAR whole-sample demeaned (employment.m:97-99, TWO-SIDED) | — |
| pre-processed inputs: mining Denton to annual benchmarks; WDR China SA dummies; house-price splice | two-sided before the pilot runs | 3 files |

## §4 Parameter provenance (785 joint parameters)

Method `[stated]`: I compared `dd_twin/aux/twin_model_object.json` at HEAD (vintage 2026Q2, L169A) with the copy at c256d6d9 (L166A,
one data vintage earlier) and with `dd_twin/ported/model_object.json` (735 params). A parameter that moved between the two copies is
data-dependent. The comparison over-counts slightly, because UC1 and LB1 (specification changes) also landed between the two.

| class | n | content |
|---|---|---|
| moved with the vintage (data-dependent: re-computed by T2) | **109** | ~25 estimated coefficients (au_rkb_*, au_w_*, au_taylor_rho/pi_r, au_ih/n_pac_L1, au_ecm_xres, au_xres_a, au_rho_cg, au_chi_*), 11 tar_consts, ~20 launch values and shares, 8 au_g_* drifts, ces gamma/kl0, 36 h_pac_ih/n + 2 GN |
| exact ported (name and value) | 242 | READ from model_object.json |
| value equals a ported value (renamed ports, a few coincidences) | 136 | |
| 0 / ±1 (switches, imposed restrictions) | 153 | typed |
| other unmoved | 145 | ~115 frozen-companion h-vectors and GN corrections, I-O constants, ported products (au_c_tw_*), typed calibrations |

So T2 re-computes about **14 %** of the joint's parameters (109 of 785). About 48 % are ported, and about 38 % are typed, structural or frozen.

## §5 Hard-coded dates and sample-length walls

| site | what | at origin t |
|---|---|---|
| **gates/pilot_gate.m:151** | WALL 1 replication simulates 2013Q1..2015Q4 | for **t ≤ 2015Q3** the window runs past the data: an error or a WALL 1 fail, so the gate is not ALL PASS and prereg wall 1 fails. 23 origins |
| **build_dbase.m:232** | assert HFCE IPD > 100 finite on the 1993Q1 panel | aborts **t ≤ 2017Q4** |
| build_dbase.m:1407 / :1414 | assert AU_Q_NM ≥ 100 / PROPN > 100 | aborts t ≤ 2017Q3 / ≤ 2017Q4 |
| **emp_division_shares.m:21** (build_dbase.m:1395) | Labour Account > 100 quarters from 1994Q3 | aborts **t ≤ 2019Q2** |
| **build_sector_layer.m:19** | assert ≥ 120 dbase quarters | aborts **t ≤ 2022Q3** (pilot step 6y) |
| build_sector_layer.m:43,149,192,205,247 (≥100); :90,:243 (overlap >100) | count walls | ~t ≤ 2017Q3/Q4 |
| blocks/dwelling.m:231 | house-price join > 100 | aborts t ≤ 2017Q4 |
| blocks/employment_xcovid_nls.m:13,41-42 | asserts the 8 COVID quarters 2020Q1–2021Q4 exist | aborts t ≤ 2021Q3 (E3) at pilot step 7b (`employment.m:213`) |
| **blocks/fiscal.m:164-168** (working tree) | reference-year search `for d2v_y = 2015:…` | empty loop → assert → aborts **t ≤ 2015Q1**; the chosen reference year moves with t (FY2015/FY2016 against the record's FY2026), which shifts `au_she_gx0` |
| fiscal.m:190 / :825 | HFCE-IPD overlap > 100 / [D2] window ≥ 100 | aborts ≈ t ≤ 2018Q2/Q1 `[inferred]` |
| dwelling.m:238 | real house price > 100 finite | aborts t ≤ 2017Q4 |
| exports.m:142 | resource host a ∈ (0,1], ecm > 0, \|t\| > 2, else STOP | data-dependent abort risk at early origins |
| blocks/employment.m:176 | control E2: \|free au_emp_scale − 1\| < 0.05 | may abort on a 1995Q1–2010Q1 sample `[inferred]` |
| employment.m:217-219; prices.m:2033 | \|t\| ≥ 1.96 adoption gates (au_n_pac_L1, au_n_dy, au_pq_pac_L1) | silent switch between estimated and ported/0 by vintage (by design) |
| build_dbase.m:1580-1587 trend_basis | breaks 2002Q2/2008Q3; COVID dummies 2020Q2–2021Q4 | runs; the COVID columns are zero before 2020Q2 (rank-deficient, silent); thin post-2008 regime at 2010 |
| rangeOLS 1995Q1 (policy, employment, business_inv, financial:95/97/128, dwelling, imports, exports, mining, wages, fiscal, prices, supply; consumption.m:310-311); twin_bgp_rate.m:44 1994Q1 | sample starts | harmless (≥ 61 quarters at 2010Q1); the asserts at financial.m:97,128 hold |
| policy.m:115, imports.m:24/210, wages.m:326, supply.m:1433 | > 40 obs | pass at 2010Q1 |
| twin_baseline.m:114,136; pilot_gate.m:114,118 | sample from 1994Q1/1995Q1 | harmless |

**With the code at HEAD, the first origin that clears every count wall is 2022Q4.** The binding wall is build_sector_layer.m:19.
So T2 could score at most 7 origins (2022Q4–2024Q2), and none of the 32 pre-COVID headline origins. The walls run in pilot order, and
each wall kills a range of origins: build_dbase:232 kills t ≤ 2017Q4, then emp_division_shares kills ≤ 2019Q2, xcovid kills ≤ 2021Q3,
build_sector_layer kills ≤ 2022Q3. Separately, WALL 1 kills t ≤ 2015Q3. `[stated: code; not run]`

## §6 Steps 9–10

`monetary_irf`, `tot_parking`, `govt_shock` and `cutover_package` call `twin_baseline` (default mode, reading the clone's
`rebase_calibration.txt`) and write only their own `parity/*_report.txt`. `monetary_irf.m:409-411` and `:489-491` write
`aux/fx_q1_pos_pin.txt` and `aux/fx_phase_pin.txt` **only if they are absent**. Those pins are calibrated on the record, so a pin
breach can raise at :554 → PILOT: ABORTED after the gate, which prereg §8.1 treats as recorded, not failed. `run_pac_host_probe`
compiles its own probe models in `probes/`. **None of these files is read by `twin_baseline.m` (whose reads are :87 and :403-405 only)
or by `unconditional_close.m`** `[stated: grep]`. Residual risk: step 9's twin_baseline runs before the T1 re-fit, so their reports
use the record's rebase scalars (harmless for the forecast).

## §7 Summary — what T2 re-estimates and what it cannot

T2 re-computes from data ≤ t: the bridge's series, every trend and gap filter, every normalisation and launch share, the drift rates,
`supply_calib.mat`, and the dd blocks' native OLS/NLS. That is about 109 of 785 parameters `[stated: §4]`. It does not re-compute:
the ~378 ported ll values, the frozen-companion h-vectors (~130), the I-O 2021-22 constants, the 12 typed bridge literals (including
the 2025 capital shares), the record-object reads in consumption.m and financial.m (not traced), or the pre-processed inputs (mining
Denton, WDR SA, house-price splice) `[stated]`.

Two-sided objects that become end-point estimates at t: the HP NAIRU, the broken-trend participation, hours and efficiency (and so
potential and the output gap), the CES base quarter, and the full-sample-demeaned gaps (RKB, PIW, I10Y, S, WDR_DD) `[stated]`.

**Blocking:** as coded, T2 cannot run before 2022Q4 (§5). E1/E3 must relax build_sector_layer.m:19, emp_division_shares.m:21,
build_dbase.m:232/1407/1414, dwelling.m:231, the build_sector_layer ≥100 walls, the xcovid assert, and the 2013Q1–2015Q4 WALL 1
window. Each relaxation must leave the 2026Q2 record bit-identical (C1).

## §8 What E1/E3 changed in response (added by the session lead, 2026-10-01, before any scored run)

Every change is inert without `TWIN_DATA_END` / `TWIN_LAUNCH`; control C1 (`runs/controls/C1_T2_2026Q2`, `tools/check_c1.py`) proves the
record bit-identical through the whole chain (paths max rel diff 0 over 10 columns × 40 quarters; `consumption_joint.mod` byte-identical;
YUP/NADD/MUP and the REF pair equal to every printed digit).

| item | change |
|---|---|
| §1 raw reads (16 sites) | `twin_cut(T, src)` on every `readtable` in the pilot path (`build_dbase.m` ×9, `build_sector_layer.m:7`, `dwelling.m:214`, `financial.m:969`, `fiscal.m:159`, `supply.m:837`, `emp_division_shares.m:12`); `get_series` truncates itself (annual: whole year only); the `load_abs_csv_col` read (`build_dbase.m:404`) is cut at the call site on its 1-based key. `twin_cut` refuses a file with no recognised date column. |
| guard | `twin_cut_guard` on `dbase.mat` and `dbase_updated.mat` before the joint is built (`run_pilot.m`), and again in the harness |
| §5 count walls | `twin_min_obs(n)` (n − the quarters the cut removed): `build_dbase.m` ×3, `build_sector_layer.m` ×9, `supply.m` ×3, `dwelling.m` ×2, `fiscal.m` ×2, `emp_division_shares.m:21` |
| §5 reference-year floors | `fiscal.m:164`, `build_sector_layer.m:63`: `min(2015, last year − 1)` |
| measured-bar controls | `twin_bar` (assert without a cut-off, printed `E1 ADVISORY` under one): `consumption.m:155` C-D arm L; `supply.m` L2-C3 band, C-E3 arm L, C-E4c arm L |
| `employment_xcovid_nls.m` (E3) | dummies only for COVID quarters inside `rangePAC`; none → the block's own model on the same range |
| `pilot_gate.m:151` WALL 1 | the 2013Q1–2015Q4 replication window moves to the last 12 observed quarters when the data end before 2015Q4 |
| `twin_baseline.m` | `TWIN_LAUNCH` (T0/T1 only): launch at an earlier observed quarter of the record dbase; trend drifts keep the whole dbase (R69) |

**Control C4** (`runs/controls/C4_2017Q4.txt`): at 2017Q4 the T2 build on real data and on a copy of `data/` with every post-2017Q4
observation ×1.37 (73 CSV files perturbed, `runs/controls/C4_perturbation_2017Q4.txt`; `.xlsx`, `.md` and undated CSVs not covered) are
**bit-identical** in `dbase.mat`, `dbase_updated.mat` (497 series × 100 quarters), `consumption_joint.mod`, `supply_calib.mat`, all 14 block
`parameter-values.inc`, the re-fitted calibration and the forecast. The cut-off reaches every dated raw read the pilot makes; the
remaining look-ahead is the §3 constants, which no data cut can reach.

**Also found** (a data defect of the record, outside this programme, filed in the register): `build_dbase.m:404-409` aligns
`load_abs_csv_col`'s 1-BASED quarter key on the bridge's 0-BASED grid, so `AU_IG` (public investment) sits ONE QUARTER LATE in the
record dbase: its 2026Q2 value 27,892 is the ABS 2026Q1 observation (A2304108K; 2026Q2 is 27,376) `[stated]`.
