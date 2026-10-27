<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 3ea9cfb | flags:  | written: 2026-10-27 -->
# PREREG SP.D — batch of six history rows on actual data (SP.DN3, SP.DN4, SP.DN5, SP.DN6, SP.DN7a, SP.DN8; RULING R349, register §1.-1038; doctrine R272)

**Written before any run.** Record 0b94a2132b13 (SPLD5AL1). Scopes: `SCOPE_SP_D_N3_N8.md` (N3, N8), `SCOPE_SP_D_N4_N6.md` (N4, N5, N6), `SCOPE_SP_D_N7.md` (item 3 only: AU_TO_GAP).
Audit source `AUDIT_SP_HISTORY_REAUDIT_2026-10-27.md` N3–N8. Tier 0 tools `tools/sp_d_n*.py`, evidence `evidence/sp_d_t0/`. Apply scripts `apply_SP_DN3.py … apply_SP_DN8.py`
(`--root <auspac>`, `--dry`; DN5/DN6/DN7a also `--data` to create the new raw file, builder and csv under `data/`, NOT otherwise). **The other N7 items (AU_CG_K, AU_I_G_GAP, AU_S_H_GAP, the
resource-revenue rule and twins) are closed by disclosure; nothing is built for them.** Ids are SP.DN* because `PREREG_SP_D1…D4.md` already exist (rows SP.D1–SP.D4).
The batch is screened together and lands once with SP.H5F-b (R349 Addendum); the six scripts and `apply_SP_H5Fb.py` were checked to touch disjoint anchors in either order.

## What changes, row by row (each behind its own switch; default ON; `0` reproduces the record = control C0)

| row | switch | file(s) | the history becomes | residual |
|---|---|---|---|---|
| SP.DN3 | `AUSPAC_DN3_KM` | `mining.mod` (+varexo, +residual term), `build_dbase.m`, `mining.m`, `wages.m` | mining capital = the ABS 5204 k_mining stock (candidate B2: PIM at each June year's ABS-implied δ, re-anchored at all 33 benchmarks; forward at δ 0.0154); AU_DLN_KM = Δlog K_M − g_km/100, AU_KM_L = log K_M | new `res_AU_DLN_KM` (varexo), data − law on history, 0 in projection |
| SP.DN4 | `AUSPAC_DN4_PIW_GAP` | `build_dbase.m`, `prices.m` (control), `prices.mod` (comment only) | AU_PIW_GAP = 100·(Δlog AU_W − ΔAU_PROD_LAB) − AU_PIBAR (the live law) instead of wage growth less its sample mean | none (identity on dbase series) |
| SP.DN5 | `AUSPAC_DN5_WNMK` | `prices.m`; `data/build_wpi_public_q.py`, `abs_rba/abs_6345_wpi_sector_sa_q_2026q2_raw.csv` | AU_PI_W_NMK = public-sector WPI (6345 THRPEB SA, SECTOR 2) from 1997Q4; law history before | `res_AU_PI_W_NMK` = data − law on data lags; `res_AU_PI_G` recomputes |
| SP.DN6 | `AUSPAC_DN6_CPI` | `prices.mod` (+var AU_PI_AU_RENT, +varexo res_AU_PI_AU_RENT, +1 equation), `prices.m` (both cherrypick lists, history, controls); `data/build_cpi_rents_q.py`, `abs_rba/abs_6401_cpi_v2_core_rents_q_raw.csv` | rent leg = CPI Rents growth (30014); core = CORE_IMPL = (Δlog CPI − w·food − w·energy − w·rents)/w_core | `res_AU_PI_AU_CORE` = CORE_IMPL − AU_PI_C; new `res_AU_PI_AU_RENT` = rents − (AU_PIBAR+AU_PI_Q_DW); `res_AU_PQ_C` ≡ 0 |
| SP.DN7a | `AUSPAC_DN7A_TO` | `fiscal.m`; `data/build_housing_turnover_q.py` | AU_TO_GAP = log SA ABS 6432 transfers (X-11 additive on logs) − HP(1600) of its span, 2003Q3–2026Q1, flat to launch; law before | `res_AU_TO` = data − law (a 2003Q3 bridge residual) |
| SP.DN8 | `AUSPAC_DN8_PCOM_GAP` | `mining.m` | AU_PCOM_GAP = AU_PCOM_L − AU_PCOM_BAR (≡ 0) instead of the AR(0.90) proxy | none |

Coefficients: none changes (`a_to_stamp` 1.50 closed; N5/N6 weights ports). Hand acts and controls restated in the apply scripts: BGP2 SEAM (`mining.m`), wages C3, mining 8b (KM_L increments), prices
AG-C2 / AG-C3 (+AG-C3b) / AG-C5 / PQ1-G, T13-C1 / T13-C4 (+ the report line), Check H's residual-free set (AU_DLN_KM leaves it automatically: the joint now carries a residual), the mining NLS inputs.

## Controls per row
- **SP.DN3.** C0: switch off ⇒ dbase `AU_DLN_KM`, `_L1..L15`, `AU_KM_L`, `AU_QNM_CYC` equal the record (0.0; Tier 0 C0 0.0). P1 (in `build_dbase.m`, offline mirror `tools/sp_dn3_p1.py`): K_M = k_mining/1000 at all 33 June benchmarks
  to 1e-9, annual Q2–Q2 growth = ABS to 1e-12, finite everywhere. SEAM: dbase `AU_DLN_KM` = Δlog(AU_KM_ABS) − compiled au_g_km/100 to 1e-12; the law's residual reported (expect sd 0.00110, mean +0.00002, max 0.00512; assert only
  sd < 0.003, max < 0.012, |mean| < 5e-4). KM_L(t)−KM_L(t−1)−DLN_KM(t)−g/100 = 0 to 1e-12 (`mining.m`); QNM_CYC identity (offline, `sp_dn3_p1.py --after`) to 1e-12; level inertness
  `AU_NADJ_M_after − before = a3·(AU_KM_L_after − before)` and `AU_NLEAF_M` unchanged to 1e-12 (`sp_dn3_p1.py --before --after`, run on the pilot's dbase against a snapshot taken BEFORE the pilot).
  wages C3: bracket = ((1−a)/a)·Δ(DLN_KM) − r/a to 1e-12 (OFF: r must be 0 to 1e-12). wages C5 / mining 8b-C5 regexes still match (checked on the edited text).
- **SP.DN4.** C0: switch off ⇒ the demeaned record. C1 (`prices.m`, beside the AU_PQ_HAT history): AU_PIW_GAP equals the joint law against `dbase.AU_PROD_LAB` to 1e-12 over the WHOLE series on the same finite set, `res_AU_PIW_GAP` absent or 0;
  it fails on the old history. B1 (offline: `evidence`-style recompute from `dbase_updated.mat` gives it exactly): 1995Q1+ mean +0.0104, sd 1.0884, launch +0.5444 %/q.
- **SP.DN5.** C0 off ⇒ record. Builder controls: C1 (old vintage) sector 7 = `abs_6345_wpi_total_sa.csv` exactly over 115 quarters (so 7 is the total, 2 is public); C2 revision vs the old vintage ≤ 0.25 index points (0.20 measured); C3 contiguous; C4 bracket.
  T13-C1 restated (+ the overlay residual), T13-C4 restated (`res_AU_PI_W_NMK` = the overlay residual exactly, 0 before 1997Q4).
- **SP.DN6.** C0 off ⇒ record. Builder controls: the two Rents codes agree to 0.03 %/q (0.0226), contiguous, headline growth vs `abs_cpi_components_q.csv` ≤ 0.15 %/q (0.137). SP.DN6-C1: `res_AU_PQ_C` ≤ 1e-12 on every overlay quarter; AG-C3b: the rent
  identity to 1e-12; AG-C5: both residuals exactly the data gap; R26-C2 holds automatically. **Inertness control B2 (scope):** under the default `'rebase'` N6 changes only residual histories, so the no-shock path and the R0 panel must be identical to
  the record within 1e-8 *for N6 alone*; inside this batch it is judged by bisection (below) — an unexplained R0 move that survives removing N3/N4/N5/N7a/N8 is N6 reading something the scope did not find: STOP, trace, do not tune.
- **SP.DN7a.** C0 off ⇒ record. In the block frame (asserted for the 2026Q2 launch only, within 1e-4): res_AU_TO 2003Q4–launch mean −0.0030, sd 0.0675; TO launch −0.0457; res_AU_D2Y same window mean +0.0003, sd 0.0104; D2Y leg Q1 −0.0046 (offline check on
  the built csv reproduces all six to the digits printed). Whole-window law reproduction to 1e-12; history before 2003Q3 untouched. The incomplete last quarter (2026Q2, yoy −24.9 %) is dropped and the gap carried flat (rule fixed in the builder: dropped when yoy < −15 %).
- **SP.DN8.** C0 off ⇒ record (2.8e-17 offline). P1: stored AU_PCOM_GAP = AU_PCOM_L − AU_PCOM_BAR to 0.0 over the WHOLE series. P2: the minted `h_pac_mining_*` equal the PRIOR run's `mining_block_report.txt` to 1e-15 (scope fact 2, the mint does not read data).
  P3a: `pe_eval_names` lists AU_PCOM_GAP before `pac_expectation_pac_mining` (fact 1). P3b (digest read): the baseline's evaluated AU_PCOM_GAP and `res_AU_IB_M` identical to the BEFORE run. Any R0 launch-path movement attributable to N8 refutes fact 1: STOP.

## Bars (numbers copied from the scopes; any restatement is marked)
- **SP.DN3 launch states (REPORTED, expected from Tier 0 B2):** AU_DLN_KM −0.00159 → −0.00364; L1/L4/L8/L15 −0.0018/−0.0018/−0.0015/−0.0028 → −0.0039/−0.0049/−0.0046/−0.0057; capacity pipeline owed over 16 q −0.0067 → −0.0172; AU_QNM_CYC level +0.380 → +0.493;
  launch-window capital growth 1.59 → 0.45 %/yr; AU_HH_YPOT mining slice 0.9618 → 0.9474 (−1.5 %); AU_QADJ_M sd 0.068 → 0.110, launch −0.455 → −0.568; ΔAU_QNM_CYC sd 0.0019 into the M5 resource-export leg; wage regressor change sd 3.4e-5; AU_PI_W_M leg change sd 5.6e-4 pp/q.
  **REPORTED:** the wage-lag (E1-w) estimate and whether its R89 adoption flips (knife-edge, RI.G); the consumption fits that read AU_HH_YPOT; the M5 sector-gap histories' sds; AU_QADJ_M. Predicted: nothing about outcomes.
- **SP.DN4.** B1 above. B2: report the ex-COVID t of `au_pq_pac_L1` (port 0.3037; ex-COVID t 0.65 now); if it crosses 1.96, RI.G applies (estimated) and is disclosed as the row's one estimate move — not a kill. B3 the batch bars. Downstream reported: AU_PQ_HAT sd 0.363 → 0.507, launch +0.106 → +0.167;
  res_AU_PI_Q_DW sd 1.0027 → 1.0028; host-fit shift sd 0.22 %/q; AU_PIQ_PHIL_REP mean 0.638 → 0.621. Remedy if B2/B3 fail: a dummy or calibration (R272), never the demeaned proxy.
- **SP.DN5.** B1 (restated, single vintage): in-pilot AU_PI_W_NMK = WPI public growth from 1997Q4 to 1e-10: **mean 0.8096, sd 0.2498, launch +0.9166** (scope's 0.8085 / 0.2522 spliced the 2026Q2 growth onto an older SA vintage; the builder reads only the new download, whose
  history is revised by ≤ 0.2 index points; both differ by < 0.003 in the mean and 0.003 in the sd). B2: `res_AU_PI_G` 1995Q1+ sd within ±0.01 of 0.813 (offline on the single vintage: 0.8121; record 0.8626). `res_AU_PI_W_NMK` data lags mean −0.036, sd 0.653 (single vintage). B3 the batch bars.
  Disclosed: a wage RATE index (not earnings); 11 quarters of the 1995Q1+ window are pre-WPI (law history stands).
- **SP.DN6.** B1: `res_AU_PQ_C` ≡ 0 to 1e-12; `res_AU_PI_AU_CORE` 1995Q1+ sd 0.441 ± 0.01 (offline 0.4405, mean +0.0197); rent residual = CPI Rents growth − (AU_PIBAR + AU_PI_Q_DW) exactly (offline mean −0.238, sd 0.912); rents launch +0.815, CORE_IMPL launch +0.657 %/q. B2 above. B3 the batch bars.
  Disclosed: CORE_IMPL is original (not SA) and fixed-weight, outliers 2000Q3 GST +3.92 and 2022 (+1.7..+1.9); the trimmed mean is not built; under the non-default `'hosts'` carry `res_AU_PQ_C` would be carried (trailing mean to ~0).
- **SP.DN7a.** Check H, Check RC and every wall pass; the class table (C-Q1) unchanged (mod_sha1 unchanged by this row); **launch path (the SP.H2aR5 lesson):** over Q1–Q12 of the R0 baseline from the launch, max |Δ| against the record below 0.05 % for consumption, dwelling investment and GDP, below 0.005 for D2Y,
  and no sign flip in YUP. Bars, not predictions.
- **SP.DN8.** P1–P3 only (and the batch bars).

## Batch bars (all six together, one screen, one landing with SP.H5F-b)
1. **Pilot ALL PASS** (every control above is in-pilot and aborts on failure); build-time prints read in the log.
2. **C1 (dimension triple / declarations): the declared changes only.** joint model: **varexo +`res_AU_DLN_KM`** (N3), **varexo +`res_AU_PI_AU_RENT`** and **var +`AU_PI_AU_RENT`** (+1 equation, N6); `mod_sha1` changes (N3, N6 equations); SP.DN7a, N4, N5, N8 change no declaration. Check H: AU_DLN_KM leaves the residual-free set (one row fewer evaluated), AU_KM_L,
   the 15 lags and AU_QNM_CYC stay clean; `AU_PI_AU_RENT` is a residual-carrying row; **Check RC PASS**; Check S / cherrypick (`AU_PI_AU_RENT` in both prices.m lists).
3. **Screen:** W3e true; **no NEW R0 LR FAIL row against `auspac/aux/lr_pin.txt`** (diff every FAIL row — the M8 lesson); no sign change in an R0 panel cell above 0.05.
4. **Launch-path trigger (STOP to the principal):** YUP above double the control, or the launch GDP/consumption path (Q1–Q4) moving > 1 pp from the control.
5. **Bisect order on failure: N4 first**, then N3, then N7a, N5, N6, N8 (each has its own switch; rebuild + pilot per cut).
6. P1s: N3 (P1 + level inertness), N8 (P1, P2, P3a/b), the builder controls; the offline mirrors (`tools/sp_dn3_p1.py`; the N4/N5/N6/N7a offline recomputes in the build report).

## REPORTED (no bar)
The wage-lag adoption; AU_PQ_HAT / the price-host fit; the mining NLS native fit and the three DB2.2 anchor tests (N8; they will move; comparators); AU_QADJ_M; the M5 sector-gap sds; res_AU_PI_G; consumption fits reading AU_HH_YPOT; D2Y/DSR/WEALTH residual sds (N7a: res_AU_D2Y sd 0.0068 → 0.0105).
Side finding (not this batch): the landed SP.M8 stocks equal ABS only at 2025; `AU_KB − AU_KB_NM` is negative from 1993Q1 to 2001Q2 — a question for the principal whether the B2 idiom extends to AU_KB / AU_KH / AU_KB_NM.

## Hand acts at landing (not done by the scripts)
Model object export (`export_auspac_model_object`), Check T / structure pin and cherrypick/coverage pins (+1 endogenous, +2 varexo, +1 equation), DICT regeneration (`data/make_data_dictionary.py`: new files `wpi_public_q.csv`, `abs_cpi_rents_q.csv`, `housing_turnover_q.csv` and the two new
raw files), DD-DESC / DD-APP, `model_facts` counts; `build_joint_mce.m` regeneration of the MCE/HY/PF joints; retire the `CONVENTION | AU_PCOM_GAP` row of `aux/identity_history_pin.txt` (N8; reads 0.0 against its 4.826e-01 ceiling); restate or retire the N8-P2 and N7a-C0 launch-specific asserts after landing.

## Result — clone 2026-10-27 10:53–11:27 (`evidence/sp_d/clone/`; R349 lean chain, 34 min) — ALL BARS MET; LANDED PROVISIONAL
Control = the record SP.H5F-b (its clone row launch path; live blob 5c96c24e = it). All six rows applied (N8, N4, N5, N6, N7a, N3); pilot ALL PASS with every
in-pilot control: N3 K_M = ABS at 33 benchmarks (0.0), the law residual sd 0.00110 max 0.00512, SEAM and C3 restated; N4 C1 0.0 (mean +0.0104 sd 1.0884, launch
+0.5444); N5 WPI public from 1997Q4 (mean 0.8096 sd 0.2498, launch 0.9166; residual on data lags mean −0.036 sd 0.653); N6 res_AU_PQ_C ≤ 1.7e-18, res_AU_PI_AU_CORE
sd 0.4405, res_AU_PI_AU_RENT mean −0.2165 sd 0.930 (CPI rents run ≈ 0.9 pp/yr below the dwellings-deflator rent leg); N7a from 2003Q3, res_AU_TO sd 0.0675, D2Y leg
Q1 −0.00457; N8 P1 0.0, P2 the minted mining loadings equal the prior report to 4.2e-17 (inert, as scoped). C1 exactly the declared changes (+AU_PI_AU_RENT;
+res_AU_DLN_KM, +res_AU_PI_AU_RENT; no parameter declaration); parameter values moved: au_consumption_tar_const −0.6478 → −0.6386, the consumption h constant,
au_ecm_pac_m 0.1277 → 0.1240 (the imports EC, knife-edge since SPM8L1), au_imp_tar_const, au_yhat_nmkdem_const. Check H PASS; Check RC PASS; YUP −0.0940 → −0.0856.
Launch path vs the control (levels, Q1–Q4): GDP +0.00 / +0.14 / +0.21 / +0.23 %, consumption +0.11 / +0.43 / +0.51 / +0.57 % (inside 1 pp; SP.D partly offsets
SP.H5F-b's launch dive); imports Q2 −2.98 %/q (−3.37). Screen (SCREEN_SKIP_RECAL): R0 panel vs the pre-H5F-b class table 1 sign (eps_c RER, ±0.023, below
0.05) and 12 moves (largely SP.H5F-b's: permanent terms-of-trade consumption +0.551 → +0.462); R0 LR only the pinned AU_IB row (the R350 AU_W_G_GAP row passes
again); W3e TRUE (witness 2.72e-3); PF gates ALL WALLS PASS; Check MF PASS. Closed by disclosure without a row (SCOPE_SP_D_N7.md): AU_I_G_GAP, AU_S_H_GAP,
AU_CG_K, the resource-revenue rule and twins.
