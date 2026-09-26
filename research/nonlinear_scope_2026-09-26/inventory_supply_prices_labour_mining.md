<!-- model-sha1: bd5a45a58922e39dd28790bd326d0ace029b7ff7 | repo-head: 9f48b6a | flags:  | written: 2026-09-26 -->
<!-- dd-form object: dd_twin/model/consumption_joint.mod sha1 c812dfc9fffbfde437f74cba8cae911267c70c34 -->

# Remaining linearisations: supply, prices, wages, employment, mining

This is a read-only scoping pass. Nothing was edited or run in MATLAB. The Python measurements
in the notes below read `dd_twin/data/dbase_updated.mat` and `data/market_sector_capital.csv`
directly.

**Scope.** The equations that `blocks/{supply,prices,wages,employment,mining}.mod` contribute to
`dd_twin/model/consumption_joint.mod`. It also covers the supply-side, labour-market and price-composite objects those
equations feed, some of which live in `simulation/identities/model.inc`, `imports.mod` or
`fiscal.mod`. Those are marked "(cross-block)".

**Regime coverage [stated].** Nine key equation texts were compared across
`consumption_joint{,_pf,_mce,_hyb}.mod`: AU_DLN_KM, AU_K_DW_G, AU_KDW_L, AU_U_GAP,
AU_Q_NMK_DEM_L, AU_YHAT_DOM, AU_PI_AU, AU_PI_M and AU_Q_DW. The text is byte-identical in all four
files. Every row below therefore applies to all three regimes. A fix must reach all builders:
`build_joint.m`, `build_joint_pf.m` (which calls `aggregate()` independently) and `build_joint_mce.m`.

Evidence tags: **[stated]** means read in code or measured here. **[inferred]** means reasoning
that has not been run.

## Summary table (most important first)

| # | Object (joint line) | Block source | Current (linear) form | Exact object approximated | Verdict |
|---|---|---|---|---|---|
| 1 | `AU_DLN_KM` (2259), `AU_KM_L` (2238), downstream `AU_QNM_CYC` (2307) | mining.mod:334-337, :415-416, :368-369 | `AU_DLN_KM = (1-au_delta_k_m-au_g_km/100)*AU_DLN_KM(-1) + (au_delta_k_m+au_g_km/100)*(diff(log(AU_IB_M)) - au_g_km/100)`; `AU_KM_L = AU_KM_L(-1) + AU_DLN_KM + au_g_km/100` | Perpetual inventory `K_m = I_m + (1-δ_m)K_m(-1)`. The fixed BGP I/K of 0.0209 stands in for a history I/K of 0.013-0.066 (0.0172 at launch). | **HIGH** |
| 2 | `AU_Q_NMK_DEM_L` (3111) → `AU_YHAT_NMK_DEM` (2952) → `AU_Q_NMK_L` (2955) → `AU_Q_NMK` (3177) | supply.mod:899-912; fiscal.mod:1029, :1037 (cross-block); identities model.inc:26 | A fixed-weight sum of expenditure log-growths, accumulated and divided by `au_w_qn_nmk = 0.1849`. Non-market potential **cancels exactly**: `AU_Q_NMK_L = (au_yhat_nmkdem_const + AU_Q_NMK_DEM_L)/au_w_qn_nmk` | Non-market VA as an IO **levels sum** `Σ n_j·X_j`, the same idiom as `AU_MN_DOM` (joint 2727) | **HIGH** |
| 3 | `AU_K_DW_G` (3006), `AU_KDW_L` (3099) → `AU_Q_DW` (3180) | supply.mod:1118-1123, :814-815; identities model.inc:29 | `AU_K_DW_G = (1-au_delta_h-AU_G_QNM/100)*(AU_K_DW_G(-1)+AU_G_QNM(-1)/100-AU_G_QNM/100) + (au_delta_h+AU_G_QNM/100)*(diff(log(AU_IH)) - AU_G_QNM/100)`; `AU_KDW_L = au_g_y/100 + AU_KDW_L(-1) + AU_K_DW_G` | The dwelling stock. **The model already carries the exact one: `AU_KH` (2964).** | **HIGH** structurally, moderate numerically |
| 4 | `AU_U_GAP` (2985) | supply.mod:702-707 | `AU_U_GAP = 100*(au_phi_lfp*AU_LFP_GAP - AU_N_LEVEL) + res_AU_U_GAP` | `u = 1 - N/LF`, a RATIO. It uses `ln(1-u/100) ≈ -u/100` around u = 0, whereas the model's own trend side (`AU_NSTAR_L`, `AU_ELS_L`) takes the exact `log(1 - AU_UBAR_EFF/100)`. | **MEDIUM-HIGH** |
| 5 | `AU_PI_M` (2769) (cross-block, imports.mod:257) | imports.mod:257 | `AU_PI_M = au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E` (0.95/0.05) | A chain or Laspeyres import-price index over a levels sum. The energy value share moves with the oil price. | **MEDIUM** |
| 6 | `AU_YHAT_DOM` (3057) → `AU_YHAT_NM` (3060), incl. `AU_IV_M` (3051), `AU_IV_AG` (3048) | supply.mod:1345-1355, :1361, :1309-1314, :1302 | `Σ au_w_j*(diff(log X_j) - AU_G_QNM/100) + Δ(IV terms)` with fixed `au_w_c = 0.55`, `au_w_gc = 0.20`, … | Contribution of market expenditure to growth, `ΔΣX_j / Y(-1)` with lagged actual shares. `AU_IV_M` is a share×log-gap shadow of the exact $bn mining inventory flow `AU_BUF_M`. | **MEDIUM** (it is a belief-seam proxy) |
| 7 | `AU_PI_AU` (2691) | prices.mod:1692 | `AU_PI_AU = au_cpi_w_food*AU_PI_AU_FOOD + au_cpi_w_en*AU_PI_AU_EN + au_cpi_w_rent*(AU_PIBAR+AU_PI_Q_DW) + (1-Σw)*AU_PI_AU_CORE` | CPI (Lowe) level `Σ w_i P_i/P_i,b`. The current form is the geometric (Σ w ln P) version with fixed weights. | **LOW** |
| 8 | Price "star" composites: `AU_PI_C` ECM leg (2685), `AU_P_X_STAR_L` (2574), `AU_P_M_NE_STAR_L` (2640), `AU_P_M_E_STAR_L` (2649), `AU_P_EN_STAR_L` (2667), `AU_P_FOOD_STAR_L` (2676), `AU_P_IH_STAR_L` (2562), `AU_P_IB_STAR_L` (2628) | prices.mod:1671, 1265, 1516, 1541, 1619, 1638, 1247, 1379 | Log-linear (Cobb-Douglas) cost composites with fixed weights, used as ECM targets | Arithmetic cost composites `ln(Σ ω_i e^{p_i})`. For `P_X`, value-weighted resource and non-resource export prices. | **LOW** (P_X is LOW-MEDIUM). Largely a specification choice. |
| 9 | `AU_W` mining-spill leg (2697), `AU_PI_W_M` (2616) | wages.mod:241-249, prices.mod:1822 | `au_wage_mspill*(diff(log(AU_IB_M)) - au_g_km/100 - AU_DLN_KM)`, where `au_wage_mspill = κ_spill·share_n_m` (a fixed employment share) | `Δln(I_m/K_m)` with exact K, and a time-varying `AU_N_M/AU_N` | **LOW** (0.0078 coefficient). Inherits row 1. |
| 10 | `AU_IV_L` (3054) | supply.mod:1330 | `AU_IV_GAP*exp(AU_YSTAR_L) + AU_BUF_M` | $ inventory flow = `Δ(S·Y)`. It uses potential rather than actual Y and drops `S(-1)ΔY`. | **LOW** (second order, deliberately non-simultaneous) |
| 11 | `AU_YHAT_NM_DEM` (3174) scaling (cross-block, identities model.inc:23) | identities | `au_w_qn_nm*(log(AU_Q_NM) - AU_QN_NM_L - AU_QADJ_NM)` with fixed 0.583 (launch Q_NM/YER = 0.542) | Contribution to the aggregate gap, `(Q_NM - QN_NM)/Y` | **LOW** (a units convention; readers' coefficients are estimated on it) |
| 12 | Reporting-only accumulators: `AU_Q_NM_DEM_L` (3030), `AU_Q_DIV_L` (3108), `AU_TILT_{CST,GDS,SVC}` (3114-3120) and `_REP`s, `AU_DLN_KAGG` (3096), `AU_QNM_ABS` (3033), `AU_YHAT_NONFARM` (3105), `AU_DLN_YSTAR_DW_REP` (3102) | supply.mod:1201, 836, 963-1034, 800, 1220, 825, 820 | Fixed-weight log-growth accumulators and linearised PIMs | Levels sums, or `log(AU_YER)`, `AU_KB`, `AU_KH` | **LOW**: zero live reach. Retire or rebase rather than convert. |

"NOT A LINEARISATION on inspection" and "behavioural" rows are listed after the notes.

## Notes per finding

### 1. Mining capital: log-linear perpetual inventory (HIGH)

- **Current [stated].** The recursion is quoted in the table. `AU_KM_L` is a zero-start `cumsum`
  (mining.m:164-184). The 13 time-to-build lag states `AU_DLN_KM_L1..L15` carry the linearised
  growth into `AU_QNM_CYC`. Production: au_pac.mod:2409 (`dln_k_m`, "BGP I/K = g+d loading") and
  :2411.
- **Measured on history [stated]** (Python on dbase_updated.mat):
  - An exact PIM `K = (1-0.0154)K(-1) + AU_IB_M`, anchored on ABS `k_mining` 1993, reproduces the
    ABS stock: 2005 **340 vs 334** $bn, 2012 **743 vs 738**, 2016 **1098 vs 1114**, 2025 **1124 vs 1138**.
  - The linear chain under-accumulates by **0.25 log points by 2012** and by 0.20 by 2025. Part of
    that is its disclosed zero start.
  - Correlation of exact `dlnK - g` with `AU_DLN_KM` is 0.979. The maximum difference is 1.7 %/q.
  - Actual I/K(-1) ranged from 0.0133 to 0.0664 against the fixed 0.0209. **At launch it is
    0.0172**, so the linear form overstates capital's response to a capex shock by about 22 %
    at impact [inferred: ratio of weights].
- **Proposed exact form.** Add a new level variable `AU_KM` ($bn):
  - `AU_KM = (1-au_delta_k_m)*AU_KM(-1) + AU_IB_M (+ res_AU_KM for inversion)`
  - `AU_DLN_KM = diff(log(AU_KM)) - au_g_km/100`, which keeps the lag states and the TTB chain unchanged
  - `AU_KM_L = log(AU_KM)`
  - History: `pim_stock(AU_IB_M, delta_k_m, k_mining anchor)`. `data/market_sector_capital.csv`
    already has a `k_mining` column. The `AU_KB`/`AU_KB_NM` idiom in build_dbase.m:588-608 is the
    precedent.
- **Reach [stated].**
  - `AU_QNM_CYC` feeds `AU_Q_M` (identities; GDP production side; the `AU_Q_NM` residual; then
    `AU_YHAT_NM_DEM`, which feeds the employment, price and business-investment PAC hosts and the
    import target).
  - It also feeds `AU_X_RES_O` (resource-export target), `AU_BUF_M` (inventories in `AU_YER`),
    `AU_HH_YPOT` (consumption), `AU_IV_M`, `AU_X_RES_USE` and `AU_QNM_ABS`.
  - `AU_KM_L` feeds `AU_NLEAF_M`, then `AU_N_M`, `AU_N`, `AU_N_LEVEL` and `AU_U_GAP`.
  - `AU_DLN_KM` also feeds `AU_W` (the wage equation) and `AU_PI_W_M`.
- **Risks.**
  1. **Launch disequilibrium.** I/K at launch is 0.0172, but the BGP value (δ+g)/(1+g) is 0.0208.
     On a no-shock path the exact stock grows about 0.37 pp/q slower than `g_km` at first. It
     converges with a half-life of roughly 33 q. The implied long-run shortfall is on the order of
     −19 % in log capital, or about −10 % in mining capacity at κ_qk_m = 0.51 [inferred,
     back-of-envelope]. So the baseline would move unless it gets a launch treatment, such as a
     rebase or a held add-factor.
     The existing exact stocks are also off-BGP at launch [stated]: `AU_KB_NM` I/K is 0.0234 against
     0.0188 BGP, and `AU_KH` is 0.0123 against 0.0126. The model already lives with this class.
  2. **Long-run neutrality.** The exact PIM is homogeneous of degree 1. The mining target loads
     `AU_ELS_L` at `au_ibm_leff = 1`, so a permanent supply shock still scales K 1:1 in the long
     run. The TTB weights `au_w_ttb4..16` sum to exactly 1.000000 [stated], so capacity elasticity
     κ is preserved.
  3. **Two disagreeing mining-capital objects.** `AU_KB` carries `AU_IB_M` at `au_delta_k = 0.0134`
     (joint 2961), while the mining chain uses `au_delta_k_m = 0.0154`. With an exact `AU_KM`, the
     consistent choice is `AU_KB = AU_KB_NM + AU_KM` [inferred proposal]. That would move potential
     `AU_YSTAR_L`, so it is its own row.
  4. **Units.** `AU_KM_L` is FRACTION (log), so no bridge changes. `AU_NADJ_M` must be re-centred
     because the level of `log(AU_IB_M) - AU_KM_L` changes from arbitrary to a genuine log I/K.
  5. **Forward regimes.** `AU_KM` becomes a trending level, like `AU_KB`/`AU_KH`, which the PF
     container already carries [inferred].

### 2. Non-market VA as a fixed-weight log accumulator (HIGH)

- **Algebra [stated].**
  - `AU_YHAT_NMK_DEM = c + AU_Q_NMK_DEM_L - w·AU_QN_NMK_L`
  - `AU_Q_NMK_L = AU_QN_NMK_L + AU_YHAT_NMK_DEM/w`
  - Together these give `AU_Q_NMK_L = (c + AU_Q_NMK_DEM_L)/au_w_qn_nmk`.
  - So the non-market sector's VA level is **purely** the fixed-weight growth integrator scaled by
    1/0.1849. Non-market potential, including the public-capital channel `AU_K_G_L`, cancels out
    of the level.
- **Weight sum [stated arithmetic].** Σ w_j·n_j, including the three "use" legs, equals **0.184900**,
  which is exactly `au_w_qn_nmk`. A uniform permanent scaling of all expenditure therefore still
  moves Q_NMK 1:1, so LR neutrality holds.
- **Share drift at launch [stated, dbase].**
  - G/YER is 0.230 against `au_w_gc = 0.20`. Q_NMK/YER is 0.178 against 0.1849.
  - The model's `∂lnQ_NMK/∂lnG` is fixed at 0.624. With launch shares the levels form gives about
    0.66-0.75, depending on whether the level gap goes to an additive or a multiplicative add-factor.
    That is a **6-19 % understatement** of non-market VA's response to G [inferred].
  - The error also accumulates in the level whenever the components grow at different rates.
- **Proposed exact form.** Replace the accumulator with an IO-content levels sum:
  `AU_Q_NMK_DEM = au_n_cnr*AU_HH_COR + au_w_nm_g*AU_G + au_n_gi*AU_IG + au_n_ih*AU_IH + au_n_ib*AU_IB_NM(+mining capex content) + au_n_xoth*AU_X_NR + au_n_xres*AU_X_RES + …`,
  with the rent leg taken off `AU_Q_DW` or `AU_C_RDEV`. Then set
  `AU_Q_NMK = AU_Q_NMK_DEM*exp(AU_QADJ_NMK)` or an additive add-factor.
  - This is the `AU_MN_DOM` precedent (joint 2727, `au_mnio_*`), and the `AU_TLS` levels form
    (joint 3300).
  - `AU_X_RES_USE`/`AU_X_AG_USE` (supply.mod:1134/1153) are growth proxies for levels the model now
    carries: `AU_X_RES` is exact, while farm exports sit inside `AU_X_NR`.
  - The n_j are production's content coefficients. Calibrating them so that Σ n_j X_j,launch
    equals Q_NMK,launch is a new normalisation, to be disclosed.
- **Reach [stated].**
  - `AU_Q_NMK` feeds `AU_Q_NM` (the market-GVA residual), then `AU_YHAT_NM_DEM` and every reader of
    it: `AU_N_MKT`, `AU_PQ_NM`, `AU_IB_NM`, `AU_M_O`, the NMK and DW gaps.
  - `AU_NLEAF_NMK` feeds `AU_N_NMK`, then `AU_N` and `AU_U_GAP`.
  - `AU_VN_NMK` feeds nominal GVA and GDP(I).
- **Risks.**
  - History: Q_NMK carries ABS data through `AU_QADJ_NMK` (−1.27 at launch). The add-factor history
    must be rebuilt.
  - The IG6 departure note (fiscal.mod:1031-1032) says non-market GVA "is set by G and IG". The
    levels form makes that literal.
  - Units: levels in $bn, with no percent bridge.

### 3. Dwelling capital: a linearised PIM beside an exact stock (HIGH structurally)

- **Current [stated].** `AU_Q_DW = exp(au_kappa_qh*AU_KDW_L(-1) + … )` with **`au_kappa_qh = 1`**,
  so dwelling VA is proportional to the *linearised* stock. The exact PIM `AU_KH` (supply.mod:431,
  joint 2964) already exists and already feeds `AU_K`, `AU_YSTAR_L` and `AU_HD_GAP`. This is the
  "two disagreeing capital objects" hazard that supply.mod:792-794 names for `AU_DLN_KAGG`,
  realised for dwellings.
- **Measured [stated].**
  - Growth: correlation 0.995 and maximum difference 0.10 %/q.
  - Level: `log(AU_KH) - AU_KDW_L` drifts **0.31 log points over history**. Most of that is a seam
    rather than linearisation. `AU_KDW_L` re-trends at `au_g_y = 0.5526` while history de-drifts at
    `AU_G_QNM = 0.75`; the mean growth gap accounts for only about 0.05 [inferred]. `AU_QADJ_DW`
    (3.48 at launch) absorbs all of it.
  - On the projection, the fixed weight (δ_h+g = 0.0127) against launch I/K = 0.0123 is a 3 % gap.
- **Proposed exact form.**
  - `AU_KDW_L = log(AU_KH)`, with the constant absorbed by re-deriving the `AU_QADJ_DW` history.
  - `AU_K_DW_G = diff(log(AU_KH)) - AU_G_QNM/100`, which keeps its readers (`AU_K_DW_USE`,
    `AU_DLN_YSTAR_DW_REP`) and retires the IG1s launch-seam patch.
  - No new level variable is needed.
- **Reach [stated].** `AU_Q_DW` feeds `AU_Q_NM` (residual), then `AU_YHAT_NM_DEM` and everything
  in row 2. It also feeds `AU_VN_DW`, `AU_C_RDEV` (rent in `AU_YER`) and `AU_Q_WEDGE`.
  `AU_K_DW_USE` feeds `AU_Q_NMK_DEM_L` (row 2) and the reporting-only `AU_Q_NM_DEM_L`.
- **Risks.** The launch level of `AU_Q_DW` must be kept continuous (hold `AU_QADJ_DW` at its
  re-derived launch value). LR: dwelling VA ∝ K_dw, and K_dw scales with IH, whose target loads
  `AU_ELS_L`, so neutrality is unchanged.

### 4. The unemployment gap: a linearised ratio (MEDIUM-HIGH)

- **Exact form.** Trend employment is built as `NSTAR = LF·exp(LFPR_TR)/LFPR·(1-UBAR/100)`
  (build_dbase.m:488). So `ln(1-u/100) - ln(1-u*/100) = N_LEVEL - LFP_GAP` holds exactly when
  φ = 1. The exact gap, keeping production's behavioural φ_lfp = 0.5 slack weight, is:
  `AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP))`.
  At φ = 1 this reproduces observed unemployment exactly [inferred].
- **Measured [stated].** Over history (UBAR 4.2-8.5 %), the exact form differs from the linear one
  by up to **0.285 pp**. Its sd ratio is **0.936**: the linear form overstates the u-gap amplitude by
  about 6.5 %. At launch the slope factor is (1-u*/100) ≈ 0.955, a first-order scaling rather than
  a curvature term.
- **Inconsistency [stated].** supply.mod:486-489 records that the twin deliberately took the EXACT
  `log(1-u*/100)` for the NAIRU margin where production linearised it. The u-gap identity is the
  one place that linearisation survives.
- **Reach [stated].** Every h-vector (`pe_*`), `AU_I_GAP` (Taylor rule), `AU_PV_U` (joint 2706, the
  ECB-MC wage-slack form `(1-0.98)*AU_U_GAP(-1)/100`; the wages.mod belief version carries 0.0633), `AU_YH_RATIO`, `AU_TR_H_REAL_GAP`, `AU_LFP_GAP` feedback, `AU_PQ_HAT` and `AU_U`.
- **Risks.**
  - History and law must agree: build_dbase.m:561 builds the same linear form, so both change
    together (WALL 1).
  - Every u-gap loading was estimated or minted on the linear series: the Taylor rule's
    `au_taylor_u_r`, the h-literals and `AU_PV_U`. A roughly 6 % rescale means re-estimating or
    re-minting them, or disclosing that they were kept.
  - `AU_U_GAP` is PERCENT; the 100× bridge stays.
  - The belief-core `AU_BS_U_GAP` is a different equation and is not touched.
  - LR neutrality: the u-gap goes to 0 either way.

### 5. Import deflator composite `AU_PI_M` (MEDIUM, cross-block)

- **What the fixed weights miss.** Under an oil-price doubling the energy value share moves from
  about 0.05 to about 0.095. The fixed geometric weights then put the import-price level about
  **1.4 pp** below the arithmetic (Laspeyres) composite [inferred: ln(0.95+0.05·2) vs 0.05·ln2].
- **Exact form.** `AU_P_M_L` becomes the log of `w_ne·e^{p_ne} + w_e·e^{p_e}`, with both levels
  launch-normalised. `AU_P_M_NE_L` and `AU_P_M_E_L` already exist. `AU_PI_M` then becomes its
  first difference plus the trend terms.
- **Reach [stated].** `AU_PI_M` sits in every h-vector (`pe_*`), `AU_BS_PI_GAP`, `AU_PV_I`,
  `AU_PV_I_UIP`, `AU_PI_C`, `AU_PI_IB`, `AU_PI_IH` and `AU_P_M_L`. `AU_P_M_L` in turn feeds
  `AU_EN_M` (nominal imports) and the IH/IB/C target composites.
- **Risks.**
  - `AU_PI_M` has no residual and its history is composed in prices.m, so the history must be
    recomposed.
  - It is a belief-VAR state read by frozen literals, so its meaning shifts under unchanged
    literals.
  - The import-volume split does not exist (supply.mod:1161-1165), so true Paasche weights cannot
    be built. Fixed-volume Laspeyres is the exact form available.

### 6. `AU_YHAT_DOM` → `AU_YHAT_NM` (MEDIUM)

- **Why it is an approximation.** It is production's damped "belief-seam" proxy (au_pac.mod:3110)
  with fixed GDP-share weights. Launch shares differ [stated]: C 0.513 vs 0.55, IB 0.148 vs 0.13,
  G 0.230 vs 0.20. Over history the M share ran 0.091-0.241 against the fixed 0.23.
- **Exact form.**
  - `AU_YHAT_DOM = Δ(AU_HH_COR + AU_IB + AU_IH + (1-au_w_nm_g)·AU_G + AU_IG + AU_X - AU_M)/AU_YER(-1) - (lagged share sum)·AU_G_QNM/100 + inventory terms`.
  - Replace `AU_IV_M` with `Δ(AU_BUF_M)/AU_YER(-1)`, the exact $bn mining inventory flow that the
    dd-form already puts in `AU_YER`.
  - `au_w_nm_g` stays as an IO coefficient.
- **Reach.** All 13 `pe_*` h-vector expressions plus `AU_IB_NM_HAT`, `AU_IH_HAT` and `AU_PQ_HAT`
  [stated].
- **Risks.**
  - The h-literals were minted on the fixed-weight history (build_dbase.m:1139), so this needs a
    re-mint.
  - The BGP zero needs the de-drift weighted by lagged actual shares.
  - Payoff: a proxy that follows the accounting, rather than accounting closure.

### 7-8. CPI aggregate and price-target composites (LOW)

- **CPI (row 7).** A fixed-weight geometric CPI is standard, and it is homogeneous of degree 1.
  The level Jensen gap for a 15 % energy relative-price shift is about 0.07 % [inferred].
- **Star composites (row 8).** These are ECM *targets* inside behavioural pass-through laws.
  Log-linear against arithmetic composites is a specification choice (Cobb-Douglas against
  Leontief cost), not an accounting error.
- **`AU_P_X_STAR_L`** (0.68 weight on the relative commodity AUD price) matters more than the
  rest. The exact nominal export value is `X_NR·P_XNR + X_RES·P_XRES`, and the resource volume
  share grows with mining capacity. Making it exact is a respecification: two deflators, with
  `P_X = EN_X/X` derived. Its nominal reach (`AU_EN_X` → `AU_YEN`, `AU_PGDP`, `AU_SHE_X`) is mostly
  reporting or the `AU_SD_N` closure [stated readers].

### 9-12. Small or zero-reach items (LOW)

- **Row 9.** `au_wage_mspill` = κ_spill·share_n_m (wages.mod:152) is a fixed employment share.
  `AU_N_M/AU_N` exists for a time-varying version.
  `AU_PI_W_M` is read by nothing, and it does not subtract `au_g_km/100`, unlike `AU_W`'s leg.
  It therefore carries a constant `θ_wm·g_km` (about 0.0007 pp/q) [inferred; harmless, since
  nothing reads it].
- **Row 12, retire or rebase.**
  - `AU_Q_NM_DEM_L` has been reporting-only since IG2 (its only readers are the TILTs), and it now
    disagrees with the exact residual `AU_Q_NM`.
  - `AU_Q_DIV_L` is redundant with `log(AU_YER)` in an additive model.
  - `AU_DLN_KAGG` has zero readers and an exact twin in `AU_KB` (supply.mod:792 names the hazard).
  - `AU_QNM_ABS` has zero readers.

## Checked and found NOT a linearisation

All of these were read in code [stated]:

- `AU_YSTAR_L` (2976) and `AU_QN_NM_L` (3003) are exact CES levels. **Production's 2483-2484
  first-order class is absent.** Every growth reader of potential differences the exact level:
  `AU_YSTAR_NMK_G`, `AU_QN_G_TARGET` and `AU_QN_GC_TARGET` use `diff(AU_YSTAR_L)`, and
  `AU_QN_NMK_L` uses `AU_YSTAR_L(-1)`.
- `AU_NSTAR_L`, `AU_ELS_L` (exact `log(1-u*/100)`), `AU_PROD_TR`, `AU_PROD_LAB`, `AU_N_LEVEL`.
- `AU_N` (levels sum) and `AU_NSTAR_MKT_L` (log of a levels difference).
- `AU_KB`, `AU_KH`, `AU_KB_NM` (exact PIMs), and `AU_HD_GAP` (reads `diff(log(AU_KH))`).
- `AU_Q_M` and `AU_Q_AG`: Cobb-Douglas in logs, exact given their inputs. Row 1 is the input defect.
- `AU_COE*`, `AU_HH_DIR`, `AU_RW_L`, `AU_PIW_GAP`, `AU_RER_PQ_GAP`, `AU_E_L`/`AU_PCM_AUD_L`/`AU_P_*_AUD_L`
  (log products), and the `AU_P_*_L` level accumulators.
- `AU_*N_L` nominal logs (`AU_MN_L`, `AU_CN_L`, …). These are exact and read by nothing.
- `AU_WDR_DD`, `AU_WDR_CAP`.

## Behavioural, not a linearisation (not scored)

- PAC hosts `AU_N_MKT`, `AU_PQ_NM`, `AU_W`, `AU_IB_M`, and their targets `AU_N_O`, `AU_PQ_O`,
  `AU_W_O`, `AU_IB_M_O`.
- `AU_N_HAT`, `AU_PQ_HAT`, `AU_PV_U`, and all `pe_*` / `AU_BS_*`.
- The rate laws `AU_PI_C`, `AU_PI_X`, `AU_PI_IB`, `AU_PI_IH`, `AU_PI_G`, `AU_PI_W_NMK`,
  `AU_PI_Q_M`, `AU_PI_AU_EN`, `AU_PI_AU_FOOD` and `AU_PI_AU_TRAD`. Only their level targets are
  in row 8.
- `AU_LFP_GAP`, `AU_H_GAP`, `AU_USTAR_GAP`.
- `AU_NLEAF_*`: log-linear labour requirements with estimated elasticities; the levels in
  `AU_N_*` are exact.
- `AU_DPCOM`, `AU_PCOM_*`, `AU_P_OIL/FUEL_USD_L`, `AU_PCM_F_L`.
- `AU_CF_IBM_GAP = (1-au_s_rent_m)*AU_PCOM_L`. This looks like a share-weighted log of a
  net-of-rent ratio, but it carries an imposed load (`au_ibm_cf_load = 1.99`). An "exact"
  version would be a respecification [inferred].
- The TTB aggregator in `AU_QNM_CYC` is a geometric average of lagged capital. Its weights sum to 1.
  A vintage-in-place TTB stock would be a respecification; the linearisation in this chain is
  row 1 only.

## Noticed outside this scope (for the other inventories)

- `AU_HH_YPOT` (consumption.mod:855, joint 2154):
  `exp(AU_YSTAR_L)*(1 - φ_fo·w_qn_m·(AU_QNM_CYC - …)) - w_nm_g·AU_G` is a linearised product. It
  reads the row-1 mining chain.
- `AU_K_G_G`/`AU_K_G_L` (fiscal.mod:378/386) are the same linearised-PIM class, with no exact public
  stock. Per row 2's algebra they do **not** reach the Q_NMK level. They reach only
  `AU_YSTAR_NMK_G` → `AU_QN_GC_TARGET` → the G target.
- `AU_XDD` (exports.mod:214), `AU_IAD_L`/`AU_IAD_E_L` (imports.mod:235) and `AU_X_NR`'s
  `AU_X_AG_USE/(1-w_x_res)` leg are all fixed-weight log sums.

## Stale prose found in passing [stated]

- mining.mod:412-414 and mining.m:164-165 say `AU_KM_L` is "UNWIRED" and "never read". It is read
  by the live `AU_NLEAF_M` (supply.mod:689, joint 3138).
- supply.mod:812-815 and supply.m:671 say `AU_KDW_L` is "UNWIRED". It is read by `AU_Q_DW`
  (identities:29) at κ_qh = 1.
- supply.mod:1223 says `AU_QNM_ABS`'s "single reader (AU_YHAT_NM_DEM)" multiplies it by kappa_mqc.
  The joint model's `AU_YHAT_NM_DEM` (identities:23) does not read it, and it has zero readers.
- apply_live_n_target.m (N1.13 note) calls `AU_YHAT_NM_DEM` "a fixed-weight growth integrator".
  That was superseded by IG2: it is now `log(AU_Q_NM) - AU_QN_NM_L`.
