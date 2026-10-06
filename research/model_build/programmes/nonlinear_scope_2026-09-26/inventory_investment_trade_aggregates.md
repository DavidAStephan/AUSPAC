<!-- model-sha1: bd5a45a58922e39dd28790bd326d0ace029b7ff7 | repo-head: 9f48b6a | flags:  | written: 2026-09-26 -->
<!-- dd-form object read: dd_twin/model/consumption_joint.mod sha1 c812dfc9fffbfde437f74cba8cae911267c70c34 (every equation quoted below is byte-identical in consumption_joint_pf/_hyb/_mce.mod [S]) -->

# Remaining linearisations in the dd-form model: investment, dwellings, trade, and the GDP(E)/GDP(P) and external identities

Scope: blocks `business_inv`, `dwelling`, `exports`, `imports`; the hand-written identities
(`dd_twin/simulation/identities/model.inc`, which has no `.mod` source); the GDP(E)/GDP(P) aggregation equations that
`supply.mod` owns; and the external accounts (`financial.mod`, `fiscal.mod`). This is a read-only scope. No MATLAB was run.
Launch values were read from `dd_twin/data/dbase_updated.mat` (row 131 = 2025Q4) with scipy.

Tags: **[S]** means read in the code or data. **[I]** means inferred.
Line numbers are `consumption_joint.mod` equation lines; the equation tag sits on the line above.
Readers come from a scan of every joint-model equation (script in the session scratchpad, not committed).

Overlap: `inventory_households_finance_fiscal.md` (same folder) also covers `AU_TB_GAP`, `AU_INC_OUT_GAP`, `AU_NFA_GDP`,
`AU_NFA_BAR`, `AU_B_ROW`/`AU_CA_GAP` and `AU_K_G_G`. Rows E1–E5 below agree with it and add points it leaves open
(the NFA unit basis, the effective root, the valuation base, and the two resource shares).

## Summary table (most important first)

| # | variable / equation | joint line | source | current form (short) | exact object | verdict |
|---|---|---|---|---|---|---|
| E1 | `AU_NFA_GDP` | 2415 | financial.mod:881 | `(1-θ)NFA(-1) + TB_GAP − INC_OUT_GAP + 0.45·ΔS_GAP` | NIIP/nominal GDP, level accumulation diluted by nominal growth | **HIGH value / HIGH risk** |
| E2 | `AU_TB_GAP` | 2409 | financial.mod:871 | `100(−w_x·X_GAP + w_m(M_O − log M)) + w_x_res·w_x·100(PCOM_L−PCOM_BAR)`, w_x .25, w_m .23 | nominal (EN_X − EN_M)/YEN vs equilibrium; `AU_TBN_GDP` already exact | **HIGH** (with E1) |
| E3 | `AU_INC_OUT_GAP` | 2412 | financial.mod:876 | `φ_fo·w_qn_m(100(PCOM_L−norm)+100·QM_GAP) − χ(i_ss+tp_ss)/100·NFA(-1)` | (φ_fo·GOS_M − r·NIIP)/YEN; `AU_GOS_M` exists | **HIGH** (with E1) |
| D1 | `AU_K_DW_G` → `AU_KDW_L` → `AU_Q_DW` | 3006 / 3099 / 3180 | supply.mod:1118 / :814; identities model.inc:29 | growth-form PIM at the BGP I/K ratio, cumulated to a log capital level that sets dwelling VA (κ_qh = 1) | Δlog of `AU_KH`, which the model already carries exactly (:2964) | **HIGH** |
| G1 | `AU_YHAT_DOM` → `AU_YHAT_NM` | 3057 / 3060 | supply.mod:1345 / :1361 | Σ fixed production shares × (Δlog D_j − g) | contribution of expenditure growth at actual (lagged) real shares | **MEDIUM** |
| T1 | `AU_X_RES_USE` (+ `AU_XDD`) | 3012 / 2748 | supply.mod:1134; exports.mod:214 | linear capacity-minus-absorption proxy for resource-export growth, using production's IO set | Δlog `AU_X_RES` (exact, in model); `AU_MN_DOM` exact | **MEDIUM-LOW** |
| T2 | `AU_IAD_L`, `AU_IAD_E_L` | 2757 / 2760 | imports.mod:235 / :246 | Σ w_j·log D_j, a geometric index | log Σ (import content_j × D_j), an arithmetic index | **LOW-MEDIUM** |
| G2 | `AU_Q_NMK_DEM_L` (→ `AU_Q_NMK`) | 3111 | supply.mod:899 | fixed-weight accumulation of Δlog demand × nonmarket content | log Σ n_j·D_j | **LOW-MEDIUM** |
| G3 | `AU_YHAT_NM_DEM` | 3174 | identities model.inc:23 | `w_qn_nm·(log Q_NM − QN_NM_L − QADJ)`, w_qn_nm .583 | market gap in GDP units at the actual share (Q_NM/YER = .540 at launch) | **LOW** |
| T3 | `AU_PI_M` → `AU_P_M_L` | 2769 | imports.mod:257 | `0.95·π_M_NE + 0.05·π_M_E` | Divisia/value-weighted import deflator | **LOW** (blocked on data) |
| G4 | `AU_IV_L` | 3054 | supply.mod:1330 | `ΔIV_STOCK·exp(YSTAR_L) + BUF_M` | Δ(s·Y*) = Δs·Y* + s(−1)·ΔY* | **LOW** |
| G5 | `AU_PROPN` | 3345 | identities model.inc:194 | `exp(PROPADJ + (SH−sh0)/sh0)·VA_DIST` | `exp(PROPADJ)·GOS_DIST/sh0` | **LOW** (deliberate) |
| B1 | `AU_Q_GAP`, `AU_IB_NM_TARGET` (live), `AU_IB_NM_HAT` | 2337 / 2331 / 2340 | business_inv.mod:377 / :287 / :262 | user-cost leg `RKB_GAP/uc_ss` (proportional gap to first order) | log(1 + RKB_GAP/uc_ss) | **LOW** (borderline behavioural) |
| E4 | `AU_CA_GAP`, `AU_GNI_GAP` | 2418 / 2421 | financial.mod:890 / :893 | linear, percent of GDP | CA_$/YEN; real GNI | **LOW** (sinks, follow E1–E3) |
| E5 | `AU_B_ROW` (and B_F/B_G/B_H) | 2856 | fiscal.mod:659 | `−(B_F+B_G+B_H+B_N)`, fraction, growth-deviation flows | ROW net lending ≡ −CA_$/YEN | **LOW now / needed for an SFC closure** |
| R1 | `AU_Q_NM_DEM_L`, `AU_Q_DIV_L`, `AU_DLN_KAGG` | 3030 / 3108 / 3096 | supply.mod:1201 / :836 / :800 | linear aggregates | exact sums / Δlog `AU_KB` | **LOW** (reporting-only or dead: retire) |
| R2 | `AU_XN_L`, `AU_MN_L`, `AU_IBN_L`, `AU_IHN_L`, `AU_CN_L`, `AU_GN_L` | 2583–2613 | prices.mod | `log(vol) + P_*_L/100` (no `P_STAR_L`/`PADJ`) | log `AU_EN_*` | **LOW** (sinks that duplicate the exact nominal layer: retire) |

Cross-block rows (other owners; listed so the owners can pick them up): X1 mining capital `AU_DLN_KM`/`AU_KM_L`
(**HIGH for the mining owner**), X2 public capital `AU_K_G_G` (the sibling inventory rates it LOW), and X3 the export deflator
target `AU_P_X_STAR_L`. All three are under "Cross-block" below.

---

## Detail per finding

### E1 `AU_NFA_GDP` (joint :2415; financial.mod:881) — HIGH value / HIGH risk
- **Current [S]:** `AU_NFA_GDP = AU_TB_GAP + AU_NFA_GDP(-1) - AU_NFA_GDP(-1)*au_theta_nfa - AU_INC_OUT_GAP + au_nfa_reval*(AU_S_GAP-AU_S_GAP(-1)) + res_AU_NFA_GDP`,
  with θ = 0.025 and reval = 0.45. Production writes it the same way (au_pac.mod:2938) and calls θ a "stock-EC on NIIP/GDP ->
  mean-reverts (stationary, half-life ~38q)" (au_pac.mod:1300).
- **Effective root [I, arithmetic]:** INC_OUT carries `−χ(i_ss+tp_ss)/100·NFA(-1)` = −0.5·0.013491·NFA(-1). The NFA own-root is
  therefore 1 − 0.025 + 0.00675 = 0.98175, a half-life of 37.6 q, which matches production's comment. θ is a **closure device**,
  and it is not the growth dilution. The exact nominal dilution is exp(−(g_y+π_ss)/100) = exp(−0.011776) = 0.98829 per quarter.
- **Units [I]:** TB_GAP is 100 × (share of GDP) × (volume gap), so it is a percent of *quarterly* GDP. The interest leg multiplies
  NFA by a quarterly rate (i_ss = 1.0491 %/q). NFA_GDP is therefore a percent of **quarterly** nominal GDP. The launch
  value −110.685 [S dbase_updated] would be about −27.7 % of annual GDP. An exact form must keep that basis
  (`100·NFA_$/AU_YEN`, with AU_YEN quarterly) or re-scale `au_s_nfa`, `au_nfa_reval` and `au_chi_nfa_i` together.
- **History [S]:** the history is not data. financial.m:863-868 sets `AU_NFA_GDP := AU_NFA_BAR` (gap-zero, ruling R36), and
  AU_NFA_BAR is the model's own recursion on AU_PCOM_BAR (financial.m:812-819). Raw ABS 5302 NIIP workbooks exist at
  `data/abs_5302_iip_niip.xlsx` and `data/abs_5302_bop_summary.xlsx` [S: file names only; not opened].
- **Proposed exact form, in ratio form so that the PF terminal condition stays stationary:**
  `AU_NFA_GDP = AU_NFA_GDP(-1)*AU_YEN(-1)/AU_YEN*(1 + r_nfa) + 100*(AU_EN_X - AU_EN_M)/AU_YEN - AU_INC_OUT_RATIO + VAL - θ'*(AU_NFA_GDP(-1) - AU_NFA_BAR(-1))`.
  The fiscal block already uses the same exact nominal-erosion idiom in `AU_W_G_GAP`
  (`exp(-(au_g_y+au_pi_ss+AU_PITAR_DEV)/100)`, joint :2838). No `$` level variable is needed. Needs: `AU_EN_X`, `AU_EN_M`,
  `AU_YEN` (all in the model and the dbase [S]); a yield for r_nfa (constant or `AU_I10Y_GAP`-based); a valuation base (see below).
- **Valuation [S/I]:** it reads only `AU_S_GAP`. The exact revaluation works on the actual rate `AU_E_L` (:2631), which also
  moves with `AU_S_BAR` and the PPP term. Revaluing on E_L would mean trend FX moves (FEER, pcom_bar) revalue the stock.
  That leaves a permanent level trace only after permanent shocks, so it does not breach LR3 by construction.
- **Readers [S]:** `AU_S_GAP` (FEER leg, `au_s_nfa`=1.899e-4, ×100) and `AU_INC_OUT_GAP`. AU_S_GAP feeds every PAC expectation,
  prices, exports and `AU_E_L`.
- **Risks:** (1) **LR3 and the slowest NFA rows.** If θ is replaced by the exact dilution with no closure, the root becomes
  (1+0.00675)·0.98829 ≈ 0.9950 (half-life about 137 q [I]). If θ is kept on top of the dilution, the root is about 0.9703
  (half-life about 23 q [I]), so convergence is faster but a calibrated parameter changes meaning. To keep today's 38 q,
  θ′ ≈ 0.025 − 0.0118 ≈ 0.013 [I]. `kappa_nfa = 0` is a CLOSED item and must not be reopened by this row. (2) In the forward
  regimes a stationary ratio is required, which is why the ratio form is proposed. (3) `AU_NFA_BAR` (:2406) carries the same
  (1−θ+χr) root and must be re-derived in the same convention, or the FEER gap mixes conventions. (4) History: gap-zero
  today. A switch to observed NIIP would move the launch gap and the `res_AU_S_GAP` inversion.

### E2 `AU_TB_GAP` (joint :2409; financial.mod:871) — HIGH (goes with E1)
- **Current [S]:** see the table. Volumes are measured against their **ECM targets** (`AU_X_GAP`, `AU_M_O − log M`), not against
  a steady state. Production's own words: "bounded EC-residual trade balance (nfa_gdp converges)" (au_pac.mod:2934). The single
  import gap stands in for production's ne/e pair (disclosed, financial.mod:864-866).
- **Exact:** `AU_TBN_GDP = 100*(AU_SHE_X - AU_SHE_M)` (:3294) already exists, is exact, and has **no reader** [S]. Its launch
  value is 1.98 % [S]. The exact gap is `AU_TBN_GDP − TBN_EQ`, where TBN_EQ is the nominal TB at target volumes
  (`exp(AU_X_O)`, `exp(AU_M_O)`) and at equilibrium or actual prices. That object is new; the price convention is a decision.
- **Fixed weights vs launch [S]:** SHE_X .2485 against w_x .25, SHE_M .2287 against w_m .23. Near launch the error is small. On
  history SHE_X runs from .06 to .25, so the error is large there.
- **Two inconsistent resource shares [S]:** the pcom valuation leg uses `au_w_x_res` = 0.516, a *volume* share
  (launch X_RES/X = 86.0/171.8 = 0.50). The export deflator target puts `(1−au_px_wva)` = **0.68** on the oil/commodity price
  (`AU_P_X_STAR_L`, :2574). So the linear TB and the exact nominal TB load commodity prices at different shares.
- **Readers:** `AU_NFA_GDP` and `AU_CA_GAP`. **Risk:** an exact TB relative to steady state (instead of relative to target)
  loses the bounded-residual property. Keep the target-relative convention. That makes the "equilibrium nominal TB" object the
  real work.

### E3 `AU_INC_OUT_GAP` (joint :2412; financial.mod:876) — HIGH (goes with E1)
- **Current [S]:** the foreign share of mining VA deviation at the steady-state share `au_wqn_m` = 0.118, priced by
  `AU_PCOM_L − norm`, **not** by the mining VA deflator `AU_P_QM_L`. Interest is a constant rate times NFA(−1). The launch
  volume share Q_M/YER is 74.7/695.9 = 0.107 [S].
- **Exact:** `100*(au_phi_fo*AU_GOS_M − r·NIIP_$(-1))/AU_YEN`. `AU_GOS_M` (:3324) uses `AU_VN_M` (:3192) and so the actual
  mining deflator. Both are in the model and the dbase. The household side already routes `(1−φ_fo)·GOS_M` through
  `AU_GOS_DIST` (:3336), so the current linear outflow is not stock-flow consistent with the income layer [S/I].
- **Readers:** `AU_NFA_GDP`, `AU_CA_GAP`, `AU_GNI_GAP`. **Risk:** a permanent terms-of-trade shock permanently lifts the
  outflow. That is intended (au_pac.mod:2936) and is not an LR3 matter.

### D1 dwelling capital: `AU_K_DW_G` (:3006, supply.mod:1118) → `AU_KDW_L` (:3099, supply.mod:814) → `AU_Q_DW` (:3180, identities:29) — HIGH
- **Current [S]:** `AU_K_DW_G = (1-au_delta_h-AU_G_QNM/100)*(AU_K_DW_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100)+(au_delta_h+AU_G_QNM/100)*(diff(log(AU_IH))-AU_G_QNM/100)`.
  This is production's linearised PIM (au_pac.mod:2525, "BGP I/K = g+d loading"). Next,
  `AU_KDW_L = AU_KDW_L(-1)+AU_K_DW_G+au_g_y/100`. Then `AU_Q_DW = exp(au_kappa_qh*AU_KDW_L(-1) + ... + AU_QADJ_DW)` with
  **κ_qh = 1**, so dwelling VA moves one-for-one with the linear capital level.
- **Exact object in the model [S]:** `AU_KH = (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH` (:2964), with the same δ_h. It is
  read by `AU_K` (potential) and `AU_HD_GAP`. **Two disagreeing dwelling-capital objects are both live.** supply.mod warns
  about exactly this for business capital ("two disagreeing capital objects must not both go live").
- **Measured divergence [S dbase_updated]:** over 1993Q1–2025Q4, `AU_KDW_L` rises by 0.620 while `log(AU_KH)` rises by 0.928.
  Most of the gap is the history de-drift at 0.75 against the `au_g_y` 0.553 re-add [I]. `AU_QADJ_DW` absorbs it on history.
  Launch I/K is IH/KH(−1) = 36.98/3033.6 = 0.0122, against the linear loading δ_h+g = 0.0127 [S/I].
- **Proposed:** `AU_Q_DW = exp(au_kappa_qh*(log(AU_KH(-1)) + c_kdw) + (1-au_kappa_qh)*AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW)`
  with a launch constant `c_kdw`. The consumption-rent legs read the utilisation form `AU_K_DW_USE` (:3009); re-point it to
  `diff(log(AU_KH)) − AU_G_QNM/100 + au_chi_csup*Δ(AU_YHAT_DW_GAP)`. `AU_DLN_YSTAR_DW_REP` is a sink.
- **Readers:** `AU_Q_DW` → `AU_Q_NM` (the exact residual), `AU_Q_WEDGE`, `AU_VN_DW`, `AU_C_RDEV`. `AU_K_DW_USE` →
  `AU_Q_NM_DEM_L` (reporting) and `AU_Q_NMK_DEM_L` (live, G2).
- **Risks:** the launch level (re-base `c_kdw`/`AU_QADJ_DW` so that Q_DW is unchanged at launch); the AU_G_QNM seam (IG1s
  re-expressed the lag to stop a 0.197 pp/q seam jump, so exact Δlog KH has no such seam); LR3 is safe because an exact PIM
  returns after temporary IH shocks. **Stale comment [S]:** supply.mod:809 says of this tranche "ALL FIVE ARE UNWIRED", but
  `AU_KDW_L` now has a live reader (`AU_Q_DW`, since IG1s).

### G1 `AU_YHAT_DOM` (:3057, supply.mod:1345) → `AU_YHAT_NM` (:3060, supply.mod:1361) — MEDIUM
- **Current [S]:** a sum of production's steady-state shares times de-drifted component growth, plus inventory deltas.
  `AU_YHAT_NM = 0.3*AU_YHAT_NM(-1) + AU_YHAT_DOM − w_ib·w_ib_m·Δlog IB_M + AU_EPS_Q`, described in its own comment as "the damped
  market output-gap proxy … belief-seam reader".
- **Share mismatch at launch [S dbase / params]:** C 0.514 against w_c 0.55; IB 0.148 against 0.13; IH 0.053 against 0.06;
  G 0.229 against 0.20; IG 0.039 against 0.04; X 0.247 against 0.25; M 0.241 against 0.23. This is a **first-order**
  mis-weighting of component shocks (up to 15 %), not a second-order curvature error.
- **Exact:** replace each `au_w_j` with the lagged actual share `D_j(-1)/AU_YER(-1)`. Every level is in the model. Keep the
  `(1−w_nm_g)` market-slice factor on G, because that is behavioural. Alternatively use exact contributions
  `(D_j − D_j(-1))/AU_YER(-1)`.
- **Readers [S]:** all 13 h-vector PV terms (pe_ocor … pe_pq_hat), `AU_IB_NM_HAT`, `AU_IH_HAT`, `AU_PQ_HAT`. This is the
  largest reach in the file.
- **Risks:** it is a damped proxy (ρ = 0.3) and so semi-behavioural. Changing it changes the values fed to frozen h-vectors
  (the vectors themselves are unchanged), so the D-row IRFs move. The history is built at production weights in build_dbase
  (the AU_G_QNM two-era split), so the history must be rebuilt in lockstep. I am unsure whether the principal treats this as
  an accounting object at all (see "Unsure").

### T1 `AU_X_RES_USE` (:3012, supply.mod:1134) and `AU_XDD` (:2748, exports.mod:214) — MEDIUM-LOW
- **Current [S]:** `AU_X_RES_USE = η·Δ(QNM_CYC) + η·xres_leff·Δ(ELS−QM_TREND) + 0·S_GAP + χ_xsup·η·Δ(QM_GAP) − AU_XDD/(mn_xres_c·w_x·w_x_res)`.
  This is production's model of resource-export growth, written when production had no separate `x_res`. `AU_XDD` is a
  fixed-weight linear absorption index built from **production's** IO weights (`au_xdd_c` 0.00678 …).
- **Exact objects already in the model [S]:** `AU_X_RES` (:2718, actual), `AU_X_RES_O` (:2724, the exact IO target), and
  `AU_MN_DOM` (:2727), a level sum on the **twin's** IO coefficients `au_mnio_*`, which differ: `au_mnio_c·w_c` = 0.00565 against
  `au_xdd_c` 0.00678. So the model holds two IO sets for the same concept.
- **Proposed [I]:** `AU_X_RES_USE = diff(log(AU_X_RES)) − AU_G_QNM/100` (actual demand; `AU_BUF_M` already books the
  inventory difference). `AU_XDD` then has no reader and can be retired.
- **Readers:** `AU_Q_NMK_DEM_L` (live, → `AU_Q_NMK` → `AU_Q_NM`), weight w_x·w_x_res·(n_xres−n_xoth)/w_qn_nmk ≈ −0.047 on
  log Q_NMK [I]; `AU_Q_NM_DEM_L` (reporting only).
- **Risk:** the IG3 split's rule "no rebase add-factor on the resource target" stays untouched; the history must be rebuilt.

### T2 `AU_IAD_L` / `AU_IAD_E_L` (:2757/:2760; imports.mod:235/:246) — LOW-MEDIUM
- **Current [S]:** `Σ w_iad_j·log(D_j) + res`. The weights sum to 1 (0.5146 C, 0.1400 IB_NM, 0.0372 IB_M, 0.0475 IH,
  0.0833 G, 0.1316 X, 0.0457 IG). This is a geometric mean, so it is log-linear in the components.
- **Exact:** the arithmetic import-content sum `log(Σ m_j·D_j)`, with m_j in import dollars per dollar of the component, from
  the same I-O primitives (`dd_twin/iad_weights.m`). The error is about ½·Var_w(Δlog D_j) [I]. It is second order and
  **path-independent**, so LR3 is unaffected. It matters only under large compositional shifts (the mining capex boom).
- **Readers:** `AU_M` (short-run unit elasticity `diff(AU_IAD_L)`, and the LR target at `au_m_abs` = 1) → `AU_YER`;
  `AU_IAD` → `AU_Q_NM_DEM_L` (reporting). `AU_IAD_E_L` → `AU_IAD_E` → `AU_Q_NM_DEM_L`, `AU_D_IAD_E` (sink).
- **Risks:** pilot_gate WALL 10 inverts `res_AU_IAD_L` to machine zero, and imports.mod:198 requires lockstep with
  iad_weights.m, so the history and `au_imp_tar_const` must be rebuilt. The AU_G_IAD de-drift seam changes meaning: an
  arithmetic index grows at the share-weighted mean only while all components grow at the same rate (true on the BGP,
  where all au_g_* = 0.5526 [S]).

### G2 `AU_Q_NMK_DEM_L` (:3111, supply.mod:899) — LOW-MEDIUM (owner: supply/fiscal)
- A fixed-weight accumulation of nonmarket content times Δlog demand. It is live through `AU_YHAT_NMK_DEM` → `AU_Q_NMK_L` →
  **`AU_Q_NMK` ($bn)** → `AU_Q_NM` residual, `AU_N_NMK`, `AU_VN_NMK`. Algebraically, `AU_Q_NMK_L = (const + AU_Q_NMK_DEM_L)/au_w_qn_nmk`
  [I], so log Q_NMK is a geometric index of demand.
- **Exact:** `log(Σ n_j·D_j)` in levels. It is second order and path-independent, except for the growth-type legs
  (`AU_K_DW_USE`, `AU_X_RES_USE`, `AU_X_AG_USE`), which inherit D1/T1. Doing D1 and T1 already removes most of the substance.

### G3 `AU_YHAT_NM_DEM` (:3174, identities:23) — LOW
- `au_w_qn_nm*(log(AU_Q_NM) − AU_QN_NM_L − AU_QADJ_NM)` with a fixed 0.583 against launch Q_NM/YER = 375.99/695.95 = 0.540
  [S]. It is a steady-state share inside a definition. Its 16 behavioural readers were estimated or ported on this
  fixed-share object, so the time-varying share would rescale each reader by about 0.93 [I]. It is a unit convention rather
  than an accounting error, so leave it unless the readers are re-estimated.

### T3 `AU_PI_M` (:2769, imports.mod:257) — LOW
- `0.95·AU_PI_M_NE + 0.05·AU_PI_M_E`: a fixed-weight (Laspeyres-type) import deflator, whereas the exact Divisia weights are
  current value shares. The error is (s_t − s̄)·(π_E − π_NE), which is second order. The exact form needs an energy-import
  **volume**, which imports.mod records as DATA-BLOCKED. The reach is large (every h-vector, the CPI, investment deflators,
  `AU_EN_M`), but the effect is small.

### G4 `AU_IV_L` (:3054, supply.mod:1330) — LOW
- `AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M`, where IV_STOCK is a ratio to potential GDP. The exact flow is
  Δ(s·Y*) = Δs·Y*_t + s_{t−1}·ΔY*_t. The dropped term is gap × growth, which is second order. The steady-state inventory
  accumulation sits in `AU_REST_DEM` (exogenous) [I]. Readers: `AU_YER`, `AU_ABS`, `AU_TLS`, `AU_TLS_N`.
  `AU_TLS_N` values inventories at `AU_PGDP` (a pricing proxy, not a linearisation).

### G5 `AU_PROPN` (:3345, identities:194) — LOW, deliberate
- `exp(AU_PROPADJ + (AU_SH_DIST − sh0)/sh0)*AU_VA_DIST`. Its own comment says "to first order the distributed share of GOS,
  on a base that cannot reach zero" [S]. The exact form `exp(PROPADJ)·GOS_DIST/sh0` can reach zero or go negative, so the exp
  form is a positivity device. For a 5 % share move the difference is 0.13 % [I]. It is live: `AU_PROP_HR` →
  `AU_PROP_H_REAL_GAP` → the consumption target (β_cp), `AU_YH_INC_AGG`, `AU_S_H_GAP`.

### B1 business-investment user-cost leg (:2337/:2331/:2340; business_inv.mod:377/:287/:262) — LOW, borderline behavioural
- `AU_Q_GAP = AU_ELS_L − θ_kq·AU_RKB_GAP/au_uc_k_ss − log(AU_KB_NM) − launch`. The comment at business_inv.mod:366 says θ_kq
  "MUST [multiply] a proportional user-cost gap". `RKB_GAP/uc_ss` (uc_ss = 2.474 %/q) is log(1+x) to first order: for a
  0.25 pp/q move it gives 0.101 against the exact 0.0966 [I]. The same bridge is folded into `sigma_nm_w` (−0.2169) on the live
  target and the HAT state. The capital object `log(AU_KB_NM)` is exact [S]. business_inv.m's q_raw builds the same bridge
  on the dbase ("BUILT TWICE", CONTROL D1-C1), so the two must change together.

### E4 `AU_CA_GAP`, `AU_GNI_GAP` (:2418/:2421) — LOW
- Sinks [S]. The exact CA is `AU_TBN_GDP − (exact income ratio)`. Real GNI would need a nominal-income deflator choice. Both
  follow E1–E3.

### E5 `AU_B_ROW` (:2856, fiscal.mod:659) — LOW now, needed for SFC
- `−(B_F+B_G+B_H+B_N)`, in the **fraction** class, where `AU_CA_GAP` is in **percent**. The domestic balances are growth-rate
  deviations of flows at steady-state shares (B_F `−w_ib(Δlog IB − g)`, B_H, B_G). That form is production's, and it is more
  than a linearisation, because a flow balance is written in growth rates [S/I]. It is a sink. At launch B_ROW = 0.0151 while
  the CA history is identically 0 [S dbase_updated], so the two external balances already disagree. For the exact form, tie
  `AU_B_ROW = −AU_CA_GAP/100` once E1–E3 are exact, and leave the sector flows to the fiscal owner (B_G is live).

### R1 / R2 — retire rather than make exact (LOW)
- `AU_Q_NM_DEM_L` (:3030) is read only by the three `AU_TILT_*` reporting states. `AU_Q_DIV_L` (:3108) has no reader.
  `AU_DLN_KAGG` (:3096) has **no reader** and duplicates Δlog `AU_KB` [S].
- `AU_XN_L/AU_MN_L/AU_IBN_L/AU_IHN_L/AU_CN_L/AU_GN_L` (prices.mod) have no reader. They are `log(vol)+P_*_L/100`, which omits
  `AU_P_STAR_L` and `AU_PADJ_*`, so they disagree with the exact `AU_EN_*` [S].

---

## Cross-block (owners outside this scope)

- **X1 mining capital** `AU_DLN_KM` (:2259, mining.mod:334) → `AU_KM_L` (:2238, mining.mod:415), with 15 lags →
  `AU_QNM_CYC` → `AU_Q_M` ($bn), `AU_NLEAF_M`, `AU_W`, `AU_PI_W_M`. It is a growth-form PIM at the BGP loading
  δ_m+g_km = 0.0154+0.0055 = 0.0209. The implied launch mining I/K is 19.32/(4938.4−3647.3) ≈ 0.015 [I: K_M proxied by
  KB−KB_NM], about 40 % below the loading. That is a **first-order** mis-weight. There is also a depreciation clash: `AU_KB`
  (:2961) and `AU_KB_NM` (:2994) both use δ_k = 0.0134, so the implied mining stock depreciates at δ_k, while the mining
  block uses δ_k_m = 0.0154 [S]. Exact form: a mining level `AU_KB_M = AU_IB_M + (1−δ_m)·AU_KB_M(-1)` and
  `AU_DLN_KM = Δlog AU_KB_M − g`, then reconcile δ with `AU_KB`. **HIGH for the mining owner.**
- **X2 public capital** `AU_K_G_G`/`AU_K_G_L` (:2784/:2787, fiscal.mod:378): the same growth-form PIM with no level. It feeds
  `AU_QN_NMK_L` → `AU_Q_NMK`. The sibling inventory (row 17) rates it LOW.
- **X3 export deflator target** `AU_P_X_STAR_L` (:2574, prices.mod:1265): a fixed 0.68 weight on the commodity price in a
  single deflator for `AU_X = AU_X_NR + AU_X_RES`. With the volume split in place, an exact `AU_EN_X` would need component
  deflators. This matters for E2 (the 0.68 vs 0.516 clash).

## Behavioural, not a linearisation (checked)
`AU_IB_NM` PAC host (:2325), `AU_IB_NM_O`, `AU_IB_NM_HAT` (apart from the B1 bridge), `AU_DLN_IB_STAR_BAR`/`AU_IB_STAR_L`
(au_hyst_lam = 0; `AU_IB_STAR_L` has no reader); the `AU_IH` PAC host (:2451), `AU_IH_O`; `AU_IH_TARGET` (its relative
price `(P_IH_L − P_C_L)/100` is an exact log ratio), `AU_IH_HAT`, `AU_TAU_PROP_GAP`, `AU_TAU_STAMP_GAP`, `AU_UC_TREND`,
`AU_PH_EQ`, `AU_DLN_PH`; `AU_UC_H_GAP` (an additive user cost, linear by definition); `AU_PI_Q_DW`; the `AU_X_NR` ECM (note:
its short-run legs are divided by the constant `1−au_w_x_res`, a steady-state share re-expressing the aggregate elasticities,
disclosed at exports.mod:219-222); `AU_X_NR_O`; the `AU_X_RES` ECM; `AU_QM_GAP`; the `AU_M` ECM and `AU_M_O`; `AU_NFA_BAR` (a
target, coupled to E1); `AU_S_GAP`; `AU_FEER_L`; `AU_HD_GAP` (an AR law on the exact Δlog KH).

## Confirmed exact (not findings)
`AU_YER` :3153 (a $bn sum, including `AU_IV_L`, `AU_REST_DEM`, `AU_C_RDEV`); `AU_ABS` :3156; `AU_Y_GAP` :3159; `AU_Q_NM`
:3171 (an exact residual); `AU_Q_WEDGE` :3186; `AU_KB` :2961, `AU_KH` :2964, `AU_KB_NM` :2994 (level PIMs with inversion
residuals); `AU_IB` :2742; `AU_X = AU_X_NR + AU_X_RES` :2730; `AU_X_O` :2733 (log of a level sum); `AU_X_GAP`; `AU_X_RES_O`
:2724 and `AU_MN_DOM` :2727 (a level IO identity; fixed coefficients are technology); `AU_BUF_M` :2739; `AU_RPM_NE/E_GAP`
(exact log price ratios); `AU_EN_*` :3228-3246; `AU_YEN` :3249, which is exact under its disclosed convention that
`AU_IV_L`+`AU_REST_DEM`+`AU_C_RDEV` (about 0.4 % of GDP at launch [S]) are priced at the identified components' implicit
deflator; `AU_PGDP` :3252; `AU_SHE_*`; `AU_TBN_GDP` :3294 (exact, and a sink); `AU_VN_*`, `AU_GVAN`, `AU_PGVA`, `AU_SH_*`;
`AU_TLS`/`AU_TLS_N` (fixed product-tax contents are rates, not a linearisation); `AU_SD_N`, `AU_COE*`, `AU_GOS*`,
`AU_GDPI_N`, `AU_HH_DIR`, `AU_PROP_HR`, `AU_C_RDEV` (exact nonlinear); `AU_N` and the sector N levels, `AU_NSTAR_MKT_L`;
`AU_DLN_IB1`, `AU_DLN_IB_AGG_L1`, `AU_DLN_IH_L1`, `AU_PH_GAP`, `AU_P_QDW_LEVEL` (exact accumulations).

## Unsure
- **G1:** whether `AU_YHAT_NM` counts as an accounting object at all (it is a "damped proxy", ρ 0.3, feeding the belief seam)
  or as behavioural. The first-order share mismatch is real [S]; whether to fix it is a ruling.
- **E1 units:** that NFA_GDP is a percent of *quarterly* GDP is inferred from the TB and interest-leg construction, not
  stated anywhere I found.
- **T1 semantics:** that the demand accumulators should read *actual* resource exports rather than their target growth is
  inferred. `AU_BUF_M` booking the difference as inventories supports it, but production had only the proxy.
- **X1:** the mining I/K uses `AU_KB − AU_KB_NM` as a proxy for mining capital. No mining capital level exists in the twin.
- I did not open the ABS 5302 workbooks. Whether they give a usable quarterly NIIP back to 1993 is unverified.
