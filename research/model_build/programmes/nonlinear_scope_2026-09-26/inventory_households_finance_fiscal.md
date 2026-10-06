<!-- model-sha1: bd5a45a58922e39dd28790bd326d0ace029b7ff7 | repo-head: 9f48b6a | flags:  | written: 2026-09-26 -->
<!-- dd-form joint file: dd_twin/model/consumption_joint.mod  sha1 c812dfc9fffbfde437f74cba8cae911267c70c34 -->

# Remaining linearisations in the dd-form model: consumption, financial, fiscal and policy blocks

**Scope.** These are the equations that `dd_twin/blocks/{consumption,financial,fiscal,policy}.mod` contribute to
`dd_twin/model/consumption_joint.mod`. The joint model's line numbers are the equation-body lines, which sit one below the tag.
The block `file:line` is the `[name=...]` tag. The production lines refer to `dynare/au_pac.mod`.
Readers were computed by parsing every equation of the joint model for the token (script in the session scratchpad,
not committed). **READ-ONLY scoping: no model edit, no MATLAB run.**

Evidence marks: **[S]** = stated (read in code or data), **[I]** = inferred.

Units used below: fiscal `AU_B_*` / `AU_W_*` are FRACTIONS of *quarterly* GDP (`au_w_G_ss = -0.9`, i.e. about −22.5 % of annual
GDP) [S params; I interpretation]. External `AU_TB_GAP` / `AU_INC_OUT_GAP` / `AU_NFA_GDP` / `AU_CA_GAP` are PERCENT (pp) of GDP [S,
financial.mod:896]. `AU_YEN` is quarterly nominal $bn (last obs 733.9) [S dbase].

## Summary table (most important first)

| # | Variable | joint line | block src | current (linear) form | exact object approximated | proposed exact form | new levels / histories | reach (readers) | risks | value |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `AU_W_G_GAP` (+ interest leg of `AU_B_G`) | 2838 (2826) | fiscal.mod:602 (:560) | `W = exp(-(g_y+pi_ss+PITAR_DEV)/100)*W(-1) + B_G`; interest `AU_I_G_GAP/100*(w_G_ss + W(-1))` | govt net worth / nominal GDP: `W_N = W_N(-1) + B_N`, ratio = W_N/YEN, with interest `i_G*W(-1)` | `AU_W_G = AU_W_G(-1)*AU_YEN(-1)/AU_YEN + AU_B_G_TOT`, where the interest term is `(i_ss+tp_ss+AU_I_G_GAP)/100*AU_W_G(-1)*AU_YEN(-1)/AU_YEN`; the gap is `AU_W_G - w_G_ss` | total `AU_W_G` ratio (level, not a gap), which needs an SS primary balance consistent with `w_G_ss` and nominal growth; history from ABS 5232 T28 / 5512 GFS net debt (raw files in `data/abs_rba/`, not in the dd-twin dbase) | `AU_TAU_G_GAP` (transfer rule) → `AU_TR_H_REAL_GAP` → `AU_HH_COR` (au_c_trwb) and `AU_S_H_GAP`→FW→WEALTH→`AU_HH_TARGET`; `AU_CP_GAP` (sink) | **breaks the W_G_RES/TAU_G_RES linear superposition** that enforces the closed "windfalls non-recycled" ruling; LR3 W_G_GAP rows (§1.-475: W_G_GAP ≈ 8.37·Y_GAP); SS/launch value of w_G; r−g now near 0 so the rule carries the stabilisation | **HIGH** |
| 2 | `AU_B_G` expenditure / revenue legs | 2826 | fiscal.mod:560 | `-w_gc*(dlog G - g) - w_gi*(dlog IG - g) + 0.3*Y_GAP - TAU_G_GAP + w_c*GST + ...` | govt net lending / GDP = (revenue − EN_G − EN_IG − transfers − interest)/YEN | expenditure legs as exact share deviations, `-(AU_SHE_G - she_g0) - (AU_SHE_IG - she_ig0)` (both are already exact nominal shares in the model); keep tax legs as rate×base, or move to a revenue level | none for the expenditure legs (`AU_SHE_G`/`AU_SHE_IG`/`AU_YEN` exist, with history); a revenue level would need ABS 5512 | same as #1, and it is the flow feeding #1 | ⚠ this changes the **specification** as well as the precision: the growth form makes a permanent G rise a *one-quarter* deficit [I]; eps_g IRFs and the LR walls on W_G would move | **HIGH** |
| 3 | `AU_INC_OUT_GAP` | 2412 | financial.mod:876 | `phi_fo*wqn_m*(100*(PCOM_L - norm) + 100*QM_GAP) - chi_nfa_i*(i_ss+tp_ss)/100*NFA(-1)` | net primary income outflow / GDP = foreign dividends (phi_fo × mining GOS) + interest on net foreign liabilities | `100*(au_phi_fo*AU_GOS_M/AU_YEN - launch) - chi_nfa_i*(i_level)/100*NFA(-1)` | none for the dividend leg: `AU_GOS_M` ($bn) and `AU_YEN` are in model and dbase [S]; a rate level is needed for the interest leg | `AU_NFA_GDP` → `AU_S_GAP` (FEER leg, au_s_nfa); `AU_CA_GAP`, `AU_GNI_GAP` (sinks) | the income layer already routes `(1-phi_fo)*GOS_M` to households (`AU_GOS_DIST`), so the current log form is **SFC-inconsistent** with it; PCOM_L−norm spans −0.70…+0.93, so the linear form understates the 2011-type peak by ~40 % [I arithmetic] | **HIGH** |
| 4 | `AU_TB_GAP` | 2409 | financial.mod:871 | `100*(-w_x*X_GAP + w_m*(M_O - log M)) + w_x_res*w_x*100*(PCOM_L - PCOM_BAR)` with fixed w_x 0.25, w_m 0.23 | nominal (X−M)/GDP relative to its equilibrium | `AU_TBN_GDP - AU_TBN_GDP_EQ`, with `AU_TBN_GDP = 100*(SHE_X - SHE_M)` (exists, exact, reporting-only) and `_EQ` built from `exp(AU_X_O)`, `exp(AU_M_O)` at bar prices | a new equilibrium nominal TB object (EN_X_EQ, EN_M_EQ); price-at-bar convention to decide | `AU_NFA_GDP` → `AU_S_GAP`; `AU_CA_GAP` | history is gap-zero by construction (R36, all 0) [S]; SHE_X spans 0.06–0.29 on history, so fixed weights are right near launch only [S dbase]; the ToT (P_X/P_M) is ignored except for the pcom leg | **HIGH** |
| 5 | `AU_NFA_GDP` | 2415 | financial.mod:881 | `NFA = (1-theta_nfa)*NFA(-1) + TB_GAP - INC_OUT_GAP + nfa_reval*(S_GAP - S_GAP(-1))` | NIIP / GDP: `NIIP_N = NIIP_N(-1)*reval + CA_N`, ratio = NIIP_N/YEN | `AU_NFA = AU_NFA(-1)*AU_YEN(-1)/AU_YEN + CA_ratio + reval_share*(exp((S-S(-1))/100)-1)*...`, keeping a *separate* behavioural EC `(theta_nfa - n)` for stationarity | ABS 5302 T2 NIIP (`data/abs_rba/abs_5302_iip_niip.xlsx`, not in the dd dbase) if the ratio becomes a level; today's history = the AU_NFA_BAR recursion, not data [S financial.m:863-868] | `AU_S_GAP` (FEER leg, `au_s_nfa`=0.0001899 × 100); `AU_INC_OUT_GAP` | the **NFA closure / LR3 family** (the 12 NFA LR3 rows, §1.-507-era; theta_nfa is not closed, kappa_nfa=0 **is closed**, so leave it alone); `AU_NFA_BAR` (#20) must change with it or the FEER gap mixes conventions | **HIGH value / HIGH risk** |
| 6 | `AU_REV_RES_GAP` | 2859 | fiscal.mod:620 | `chi_cit*100*(PCOM_L - norm) + chi_roy*100*(PCOM_L(-1) - norm)` | resource revenue / GDP (∝ mining profits / GDP) | minimal fix `100*chi*(exp(PCOM_L-norm)-1)`; better `100*chi'*(AU_GOS_M/AU_YEN - launch)`, which ties it to the same GOS_M as #3 | none (GOS_M, YEN exist) | `AU_B_G`, `AU_W_G_RES`, `AU_TAU_G_RES`, `AU_GOV_DEBT_RES` | the household reach is netted out by TAU_G_RES by design, so the live effect on consumption is ≈0 [I]; the fiscal balance and debt path change materially in commodity cycles | **MEDIUM** (HIGH for reported fiscal accounts) |
| 7 | `AU_YH_INC_AGG` (+ `AU_YH_DIS_REP`) | 2919 (2922) | fiscal.mod:853 (:860) | `(0.896*WT + 0.154*(TR - TR_FISC) + 0.132*PROP)/1.182` | log of the SUM of real household incomes against trend | `log(AU_HH_DIR_net + AU_TR_H_R - AU_TR_FISC_R + AU_PROP_HR) - trend - launch` | a real **transfers level** (ABS 5206 social assistance, raw file present) and a PAYG after-tax level; WT and PROP are already exact level gaps (IG7a/IG7c2) [S] | `AU_HH_TARGET` (−(beta_cl+beta_ct+beta_cp+au_c_w)=−0.726 today, beta_ct=0 [S]); YH_DIS_REP is a sink | PROP gap reaches −0.65 on history, so the fixed-weight error is about 1.8 % of income at that point [I arithmetic]; launch re-centring needed | **MEDIUM-HIGH** |
| 8 | `AU_S_H_GAP` | 2916 | fiscal.mod:845 | `0.896*WT + 0.154*TR + 0.132*PROP - 0.826*(log C - OCOR_L)` | household saving ratio = (YH − C)/YH, log-linearised | `1 - (AU_EN_C/Pc...)/YH_level - s0`, i.e. `(YH_R - AU_HH_COR)/YH_R - s_launch` | same levels as #7 | `AU_FWSTOCK_GAP` → `AU_WEALTH_GAP` → `AU_HH_TARGET` (au_c_w 0.119) | units: the result is a ratio, which is what the FWSTOCK accumulator expects [I] | **MEDIUM** |
| 9 | `AU_FWSTOCK_GAP` | 2928 | fiscal.mod:876 | `(1-0.05)*FW(-1) + 0.0625*S_H_GAP(-1) + alpha_fw_y*Y_GAP(-1) + alpha_fw_i*I_GAP(-1)/100` | net financial wealth accumulation `NFW = NFW(-1)*REV + S` (production cites ECB-MC eq.52) | `AU_FW = AU_FW(-1)*AU_YEN(-1)/AU_YEN*(1+rev) + S_H_N/YEN` (ratio to income), with revaluation proxies kept as behavioural | household financial assets, ABS 5232 T34/T35 (raw, not in dbase) | `AU_WEALTH_GAP` → target | the financial-wealth MPC was data-rejected (SFC_DATA note, 2026-06-15) [S], so the payoff is modest | **MEDIUM-LOW** |
| 10 | `AU_TR_H_FISC` / tau_G leg of `AU_TR_H_REAL_GAP` | 2853 / 2910 | fiscal.mod:651 / :809 | `(1-rho_tr)*0.4*(TAU_G_GAP(-1) - TAU_G_RES(-1))/tau_G_ss` | log transfers = log(tau_G) + log Y, so the gap is `log(tau_G/tau_G_ss)` | `(1-rho_tr)*alpha*log(1 + (TAU_G_GAP - TAU_G_RES)/au_tau_G_ss)` | none | TR_H_FISC → HH_TARGET (beta_ct=0, so **zero weight** [S]) and YH_INC_AGG (where it cancels the identical leg in TR_H_REAL); TR_H_REAL → HH_COR (au_c_trwb 0.031), S_H_GAP | TAU_G_GAP spans ±0.02 around 0.065 (±30 %), so log vs linear differs by about 13 % of the term; the elasticity 0.4 is calibrated, which dilutes the case | **LOW-MEDIUM** |
| 11 | `AU_RKB_GAP` (the rp_k term) | 2361 | financial.mod:762 | `+ au_rkb_rpk*(AU_RP_K/100)`, with `au_rkb_rpk = (1-ar)*chi_rpk*uc_k_ss`, additive to the rate terms | user cost `uc = (P_IB/P_Q)*(r + delta - cg)(/(1-tau))`, a PRODUCT of relative price and rate | `(1-ar)*[exp(AU_RP_K/100)*(r_gap + uc_ss) - uc_ss]` in place of the separate rp_k and rate legs | none (RP_K, rates exist) | business investment host/targets (`AU_IB_NM_TARGET`, `pe_ib*`, `AU_Q_GAP`), `AU_PQ_NM` (prices) — **live** | an estimated equation (OLS on i10y and ar, run to a fixed point); moving the product form changes the conditional OLS | **LOW-MEDIUM** |
| 12 | `AU_DSR_GAP` | 2925 | fiscal.mod:867 | `rho*DSR(-1) + (1-rho)*d2y_ss*(I_LH - anchor - PITAR_EFF) + 0.05*D2Y_GAP` | DSR = i_LH × Debt/Income (production :4092 calls 0.05 "1st-order debt-LEVEL → debt-service") | `AU_DSR = AU_I_LH_EFF/100*AU_D2Y` with `AU_I_LH_EFF` the rho-smoothed repricing rate; gap = DSR − DSR_launch | a D2Y level (ABS 5232 T34 debt / 5206 income); DSR data exists (`data/au_household_dsr_q.csv`) | `AU_HH_COR` (au_c_dsr −0.001 on ΔDSR) | D2Y_GAP is only −0.8 %…+1.5 % on history [S], so the cross-term error is negligible | **LOW** |
| 13 | `AU_DEP_INC_GAP` | 2886 | fiscal.mod:748 | `(1-rho)*dep2y_ss*I_DEP_GAP` | deposit income = i_dep × deposits/income, with the deposit ratio fixed | `i_dep_level/100 * AU_DEP2Y` (a stock) | deposit stock (ABS 5232) | `AU_HH_COR` (au_c_dep 0.0005) | exact already **if** the deposit ratio is constant | **LOW** |
| 14 | `AU_HH_YPOT` | 2154 | consumption.mod:855 | `exp(YSTAR_L)*(1 - phi_fo_w_qn_m*(QNM_CYC - ...)) - w_nm_g*AU_G` | potential private income = potential GDP − foreign-owned mining potential − government own-production | `exp(YSTAR_L) - au_phi_fo*(mining potential VA level) - (non-market VA of G level)`; the first term is a share×log approximation of a level subtraction | mining potential VA level (from `AU_Q_M` inputs / `AU_QNM_CYC`+trend) | `AU_HH_OCOR_L` → the consumption target and host | QNM_CYC reaches 0.42, so the error is about 0.8 % of the income base [I arithmetic]; the launch value is re-read by consumption.m | **LOW-MEDIUM** |
| 15 | `AU_Q_NMK_L` (via `AU_YHAT_NMK_DEM`) | 2955 (2952) | fiscal.mod:1037 (:1029) | `Q_NMK_L = QN_NMK_L + YHAT_NMK_DEM/w_qn_nmk`, which collapses to `(c + Q_NMK_DEM_L)/0.1849` | non-market VA level = a SUM of the non-market content of G, IG, C… (levels) | `AU_Q_NMK = w_nm_g*AU_G + au_n_gi*AU_IG + ...` (levels, $bn), replacing the fixed-share rescale of a cumulated fixed-weight contribution | none (levels exist); `AU_Q_NMK_DEM_L` itself is supply.mod's (other scope) | `AU_Q_NMK` → `AU_VN_NMK` → `AU_GVAN`, `AU_PGVA`, `AU_SH_*`, `AU_GOS_NMK`, `AU_SD_N` — the nominal VA layer | the SD≡0 / adding-up invariants of the industry layer (IG phase); history is set by build_dbase | **MEDIUM** (cross-scope with supply) |
| 16 | `AU_DLN_C` (rent leg) | 2169 | consumption.mod:848 | `dlog(HH_COR) + chi_csup*s_crent*(YHAT_DW_GAP - YHAT_DW_GAP(-1))`, with the rent share fixed at 0.2176 | growth of total consumption = core + rent, a fixed-share Divisia | `diff(log(AU_HH_COR + rent_level))` once a rent level exists (`AU_C_RDEV` carries only the DWS-shock part) [I] | an imputed-rent level | `AU_B_H`, `AU_XDD`, `AU_YHAT_DOM`, `AU_Q_*_DEM_L`, `AU_TILT_*` (supply/trade) | six residual-free identities with hand-built histories (CHECK H) [S comment] | **LOW-MEDIUM** (unsure) |
| 17 | `AU_K_G_G` / `AU_K_G_L` | 2784 / 2787 | fiscal.mod:378 / :386 | growth-form PIM: `(1-δ-g)(K_G_G(-1)+…) + (δ+g)(dlog IG - g)` | `K_G = IG + (1-δ)K_G(-1)` | `AU_K_G = AU_IG + (1-au_delta_k_g)*AU_K_G(-1)`; `AU_K_G_L = log(AU_K_G)` | a K_G $bn level history (a perpetual inventory from AU_IG, or ABS 5204 public net capital stock) | `AU_YSTAR_NMK_G`→G target→`AU_G`; `AU_QN_NMK_L`→Q_NMK | for a proportional IG shift the log form is **exact in the long run** (the coefficients sum to 1), so the error is transition-only and second order in (δ+g)·x [I]; the AU_G_QNM varexo seam | **LOW** |
| 18 | `AU_B_ROW` vs `AU_CA_GAP` | 2856 / 2418 | fiscal.mod:659 / financial.mod:890 | `B_ROW = -(B_F+B_G+B_H+B_N)` (fraction) and, separately, `CA = TB - INC` (pp) | SFC: the ROW balance ≡ −CA/GDP | tie them: `AU_B_ROW = -AU_CA_GAP/100`, or derive B_H as the residual | none | both are sinks | **two external balances that never reconcile**; this becomes binding once #1–#5 are exact | **LOW now / needed for an SFC closure** |
| 19 | `AU_B_H`, `AU_B_F`, `AU_B_N`, `AU_W_H/F/N_GAP`, `AU_YF_*`, `AU_GOV_DEBT_RES`, `AU_GNI_GAP`, `AU_QN_G_L` | 2829, 2823, 2832, 2841/2835/2844, 2871-2880, 2862, 2421, 2796 | fiscal.mod:576,583,592,599-608,692-702,626,407; financial.mod:893 | growth-rate net-lending legs; 0.98 smoothing in place of accumulation; `i_gap*w_ss` products; accumulation without erosion or interest; a fixed-weight ToT term; a fixed-weight sum | sector net lending, net worth, interest flows, GNI | as #1/#2, one sector each (`AU_EN_C`, `AU_EN_IH`, `AU_EN_IB`, `AU_YEN` exist) | household disposable-income level (as #7) for B_H | **none live** (all read by nothing, or only by each other) | — | **LOW** (reporting) |
| 20 | `AU_NFA_BAR` | 2406 | financial.mod:856 | `(1-theta+chi*(i_ss+tp_ss)/100)*NFA_BAR(-1) - phi_fo*wqn_m*100*(PCOM_BAR - norm)` | the equilibrium NIIP trend (an anchor) | whatever convention #5 adopts, with the dividend leg on `AU_GOS_M` at bar prices | as #5 | `AU_S_GAP` | an anchor, so behavioural in part; its history seeds `AU_NFA_GDP` (R36) | coupled to #5 |
| 21 | `AU_WT_H_REAL_GAP` (PAYG leg) | 2907 | fiscal.mod:800 | `AU_WB_L + (-0.4)*TAU_PAYG_GAP(-1)` | after-tax labour income, `log(1-tau)` | `log(1 - tau_ss - TAU_PAYG_GAP(-1)) - log(1 - tau_ss)` | a PAYG rate level | HH_TARGET (beta_cl), S_H, YH_INC_AGG | −0.4 is production's weight, not `1/(1-tau)` | **LOW** |

## Not linearisations (checked, and not to be touched by this workstream)

**Behavioural (estimated/calibrated laws, anchors, rules), not accounting**
- `AU_HH_COR` PAC host (joint 2148), `AU_HH_TARGET` (2160), `AU_YH_RATIO`, `AU_TAU_PAYG_GAP`, `AU_HH_OCOR_L` (an exact log of
  HH_YPOT) and `pe_*`.
- Policy: `AU_I_GAP` rule (2211), `AU_PIBAR` (2217), `AU_PITAR_EFF` (2223), `AU_I_GAP_LAG`.
- Financial: `AU_S_GAP` (UIP), `AU_S_BAR`, `AU_FEER_L`, `AU_I_LH`, `AU_TP_GAP`, `AU_USTP_GAP`, `AU_LEV_NFC_GAP`, `AU_S_LB/BBB/COE_GAP`,
  the US block, `AU_IBAR*`, `AU_PIBAR_US`.
- Fiscal: `AU_G`, `AU_G_O`, `AU_IG`, the `QN_G*_TARGET`s, `AU_TAU_G_GAP` / `AU_TAU_G_RES` (rules), `AU_TAU_F/N_GAP` (structural
  zeros), `AU_TAU_CIT_GAP`, `AU_I_{F,G,H,N}_GAP`, `AU_I_DEP_GAP`, `AU_CP_GAP`, `AU_D2Y_GAP` / `AU_TO_GAP` (AR laws with no stock in
  them), `AU_BLR/MAPI/MAPU/DY_BAR`, `AU_TR_H_REAL_GAP` (its non-tau_G legs), `AU_WEALTH_GAP`. The last is a smoothed composite
  **index** with weights kappa_ph=1, kappa_ihq=0.1, kappa_debt=0.3, kappa_fw=0.5. These are not balance-sheet shares, so an
  "exact net worth" would be a respecification rather than a de-linearisation [I].
- Belief core and PVs: `AU_BS_*`, `AU_PV_YH`, `AU_PV_I`, `AU_PV_I_UIP`.

**Exact already**
- `AU_WB_L` and `AU_PROP_H_REAL_GAP` are exact log-level ratios. `AU_RP_K` is an exact log relative price. `AU_CG_K` is a smoothed
  change.
- `AU_I_AU` and `AU_I10Y_GAP` are additive rate identities. `AU_CA_GAP` is an exact sum of its two components.
- `AU_YSTAR_NMK_G` and `AU_QN_NMK_L` are log-linear Cobb-Douglas forms, which are exact for CD. `AU_POT_TREND`, `AU_NMK_RESID`,
  `AU_DLN_G_REP`, `AU_G_DEM_GAP`, `AU_EPS_NMK` and `AU_DLN_Q_NMK` are exact.
- `AU_I_COE_GAP` is a definitional fixed-weight blend of rates, and it is a sink.

**Negligible conventions**
- `AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR` uses log inflation rather than `100*(PQ/PQ(-1)-1)`. The difference is ≈0.002 pp at
  0.6 %/q.
- The Fisher terms `i - pibar` in `AU_RKB_GAP` and in the `(I_* - anchor - PITAR_EFF)` brackets are linear Fisher. At %/q rates the
  error is negligible.

## Notes

**N1: The government debt block (#1, #2) is the most consequential remaining linearisation in scope, and it is more than a
precision issue.** [S] The twin copies production `au_pac.mod:3248/3264`.
- The interest leg writes `AU_I_G_GAP/100*(w_G_ss + W_G_GAP(-1))`. This is rate-gap × level, and it was already made "exact in both"
  at port time (fiscal.mod:186-189).
- The term `(i_ss+tp_ss)/100*W_G_GAP(-1)` is **absent** from the interest leg, in production too. That is interest at the steady-state
  rate on the *debt deviation*.
- The accumulator erodes at the steady-state nominal growth rate, `exp(-(g_y+pi_ss+PITAR_DEV)/100)` ≈ 1.18 %/q, not at the actual
  `YEN(-1)/YEN`.
- Together these make a debt deviation decay at about 1.18 %/q with no interest cost. The exact accounting gives (i − n) ≈
  +0.17 %/q, a near-unit root, so the transfer rule would then carry all the stabilisation [I arithmetic from params].
- ⚠ **The superposition problem.** `AU_W_G_RES`/`AU_TAU_G_RES` (fiscal.mod:275-288) replicate the debt rule on the resource
  component alone. `AU_TR_H_*` then reads `TAU_G_GAP − TAU_G_RES` to keep commodity windfalls non-recycled. That is a closed ruling,
  and the comment itself says the superposition is exact *because* the system is linear.
  - Any multiplicative exact form (actual-growth erosion, rate×stock) breaks the cancellation.
  - A redesign must either compute the resource component as a counterfactual or accept a disclosed non-exact netting. **This is a
    principal-level decision, not an implementation detail.**
- The expenditure legs (#2) are growth deviations. On the natural reading a permanent G level increase worsens b_G for one quarter
  only [I]. The exact share form uses objects the model already has, but it would change eps_g dynamics and the W_G_GAP LR3 rows.

**N2: The external block (#3, #4, #5, #20) is one coupled redesign.** The dd-form already carries the pieces:
- the exact nominal trade balance `AU_TBN_GDP` (R78, §1.-515, reporting-only);
- `AU_GOS_M` in $bn;
- `au_phi_fo`, with `AU_GOS_DIST = … + (1-phi_fo)*AU_GOS_M` in the household income layer.

So the dividend outflow can be made exact and SFC-consistent with no new data (#3). That is the cheapest high-value item.

#4 and #5 need an equilibrium nominal TB and a decision on whether `AU_NFA_GDP` stays a gap-zero ratio (history ≡ AU_NFA_BAR,
financial.m:863-868 [S]) or becomes a data-anchored NIIP ratio. The ABS 5302 NIIP file is present in `data/abs_rba/` but is not
wired into the dd dbase [S].

The NFA LR3 rows are a known open family, and `au_theta_nfa` = 0.025 currently mixes the growth erosion with a stationarity device.
An exact form should split the two. `kappa_nfa = 0` is closed and is **not** part of this.

**N3: The household income aggregation (#7, #8, #9).** IG7a and IG7c2 already made labour and property income exact level gaps
(`log(AU_HH_DIR)`, `log(AU_PROP_HR)`). What remains linear is their **aggregation** with fixed w_sav weights (sum 1.182) and the
saving identity.

Both need a real **transfers level** and an after-tax (PAYG) level. The dd-form has transfers only as a gap. `abs_5206_social_assistance.xlsx`
and `abs_5206_taxes.xlsx` are in `data/abs_rba/` [S].

Adding-up note [S]: `beta_ct = 0` in the joint model (line 1212). The four composition-tilt coefficients therefore sum to 0.726, not
1, and the "pure tilt" property described in consumption.mod:726 no longer holds. This is outside this inventory's question, but it
decides how much #7 reaches the target.

**N4: Why the low ratings.** #12, #13 and #17 are genuine first-order products or accumulations, but the drivers that would expose
the error barely move (D2Y_GAP ±1.5 %, deposit ratio constant by construction), or the log form is long-run exact for proportional
shifts (the PIM). #19 are all sinks: nothing reads them.

**Out-of-scope items seen in passing** (owned by other blocks):
- `AU_PROPN = exp(AU_PROPADJ + (SH_DIST - sh0)/sh0)*VA_DIST` (joint 3345) uses a proportional deviation inside `exp`.
- `AU_YHAT_DOM` (3057) and `AU_Q_NMK_DEM_L` (3111) are fixed-weight sums of expenditure growth rates, and they consume `AU_DLN_C`.
- supply.mod's `AU_K_DW_G` uses the same growth-form PIM as #17.

## Things I was unsure about
- **#16:** the exact counterpart of the rent leg. `AU_C_RDEV` is only the DWS-shock component, and I did not establish whether
  `AU_HH_COR` includes imputed rent on history.
- **#2:** the "one-quarter deficit" reading of production's growth-form b_G is my inference from the algebra. No comment states the
  intent.
- **`AU_NFA_GDP` units.** It is pp of GDP, but I did not establish whether that GDP is quarterly or annual. The history range
  −110…+134 is a model recursion, not NIIP data.
- **#1:** the SS primary balance that an exact level `AU_W_G` needs is not in the model (production balances b_G = 0 at SS in
  deviation form). It must be derived from `w_G_ss`, `tau_G_ss` and nominal growth before any launch.
