# -*- coding: utf-8 -*-
"""row26_verdicts.py -- LADDER ROW 2.6: the adjudication table for the 94 UNADJUDICATED rows of
auspac/aux/coverage_inventory.csv at L26R (register §1.-300). ONE source: apply_2_6_pin.py writes
these into coverage_map_pin.txt and PREREG_2_6_UNADJUDICATED_ADJUDICATION.md renders the same
table. Every verdict was reached by reading BOTH equations (au_pac.mod at the cited line; the auspac
equation in auspac/model/consumption_joint.mod or the block .mod). No note may contain '|'.

RELATIONS (the pin's own vocabulary plus ONE new class, argued in the prereg §0):
  PORT     the auspac carries the same object with production's coefficients  (coverage)
  SUBST    a counterpart exists in a NAMED auspac equation and the object differs
  PARTIAL  production's form, some terms missing, missing terms named
  DDFORM   the ll->dd rewrite folds the equation into a named auspac equation (quantity reproduced)
  ABSENT   the auspac has NO equation for this object. The note's FIRST WORD is the ground:
             RULED    -- a written register ruling forbids the faithful build (cite §)
             DESIGN   -- the dd auspac's design has no such object, or a build would be a second,
                         disagreeing copy of an object it already carries (§1.-254(3)'s class)
             DEFERRED -- constructible, not built here; the reason and the recipe are named
The PORT rows land only WITH battery L27A (Check C's S2 refuses the names until the joint model
carries them), so they are listed separately (PORTS) and written by apply_2_6_pin.py --ports.
cg_k (:2780) is DELIBERATELY LEFT UNADJUDICATED: it is ladder row 2.4c, LIVE, not this row.
"""

# (production eq_name, auspac eq name or '', relation, note)
ROWS = [
# ---- non-mining-MARKET PAC CLONES (14) ------------------------------------------------------
('pcost_nm_rel', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2217, the external relative-cost index beta_cost_imp*(import-price composite - pQ_level_nm_cyc) + beta_cost_qm*(pcm_aud_level - pQ_level_nm_cyc). READ BY NOTHING in production (au_pac.mod: its only occurrences are the declaration, the equation and the stoch_simul list), so it is reporting-only in effect. Both brackets read pQ_level_nm_cyc DIRECTLY, the §1.-245(7) PERMANENT substitute, so a build could reach SUBST at most (this file:102's rule). The auspac already carries the mining bracket as AU_RER_PQ_GAP (row 2.1's theta_rer fold) and the import-price composite as AU_P_M_NE_L/AU_P_M_E_L; a two-line AU_PCOST_NM_REL is constructible but buys no coverage and closes no defect."),
('def_p_C_star_level', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2306 p_C_star_level = (1-omega_pc)*pQ_level_nm + omega_pc*p_M_ne_level, the consumer-price LEVEL target read only by pi_c's b_ECM_pc leg. §1.-268 BUILT it with p_C_level, MEASURED the ECM leg and REVERTED on kill clause 3 (three faithful price-block ports each made eps_tot_perm/cpi worse); the pi_c row (PARTIAL) names that leg as its recorded remainder. A rebuild reaches SUBST at most (67.8 % of the object is the §1.-245(7) substitute, the def_p_IB_star_level precedent) and is the pi_c row's question, not this one's."),
('piQ', 'AU_PQ_NM', 'SUBST',
 "au_pac.mod:2340-2345, the GDP-deflator inflation as a five-sector nominal-share-weighted composite of sector price-level changes. The auspac's counterpart is 100*diff(log(AU_PQ_NM)), the ABS 5206 DFD IPD -- the RULED substitute R2 prints beside the NULL gdp_deflator leg at every battery (§1.-275(1c)). Direct reads of pQ_level and pQ_level_nm (both SUBST, the §1.-245(7) spine) and of the five share_Q*_nom rows the auspac does not carry. Counterpart present, object different => SUBST."),
('piQ_dom', 'AU_PQ_NM', 'SUBST',
 "au_pac.mod:2350, ex-mining VA-deflator inflation, ((pQ_level growth - pi_ss_au) - w_pq_m*p_Qm_level growth)/(1 - w_pq_m) + pi_ss_au. Direct read of pQ_level (SUBST). Its auspac stand-in is 100*diff(log(AU_PQ_NM)), the DFD deflator, which is ALREADY the adjudicated substitution at BOTH of its production readers: rw_gap (this file's rw_gap row: 'piQ_dom by AU_PQ_NM') and pi_au_trim (below). Same object as the piQ row's substitute, ex-mining by the DFD deflator's own construction; the wedge (production's four-sector ex-mining VA price vs the auspac's non-mining expenditure deflator) is the §1.-245(7) one."),
('dln_y_star_m', 'AU_QNM_CYC', 'PARTIAL',
 "au_pac.mod:2415-2419, mining potential GROWTH: kappa_qk_m*(sixteen time-to-build weighted dln_k_m lags) + (1-kappa_qk_m)*(dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) - dep_m. The auspac FUSES :2419 and :2464 into ONE accumulator, AU_QNM_CYC (mining.mod), whose increment is the kappa_qk_m capital leg with all fourteen weights EXACT -- the dln_Q_nm_dem/ln_Q_nm_dem arrangement, and the ln_QN_m_cyc row above is already PARTIAL against the same equation. MISSING, named: the (1-kappa_qk_m) = 0.49 labour-supply leg (its inputs dln_lambdaN/dln_emprate are SUBST and the ln_QN_m_cyc row records the omission). dep_m = 0 in production (model_facts), a structural zero not carried."),
('dln_k_nm', 'AU_KB_NM', 'SUBST',
 "au_pac.mod:2423 dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m): non-mining capital GROWTH as the RESIDUAL of the log-linearised aggregate BGP loading dln_k = (1-delta-g)*dln_k(-1) + (delta+g)*(dln_ib - g_ib) (:2366). The auspac accumulates the STOCK exactly, AU_KB_NM = (1-delta_k)*AU_KB_NM(-1) + AU_IB_NM (supply.mod:510), and diff(log(AU_KB_NM)) is its growth. SUBST, NOT DDFORM, on a MEASUREMENT this file already holds: the dln_k row ported the linearised recursion beside the auspac's exact stock and found them NOT the same series (corr 0.69, mean abs diff 0.47 %/q, means differing in sign). ⭐ THE FORM DIFFERENCE IS THE T15 OBJECT (§1.-299(4), §1.-77(4)): production's target moves with alpha_nm*k_t under the BGP loading; the auspac's investment flow has no I/K closure -- the principal's closure question, not a port. supply.m CONTROL L2-C1 still holds AU_DLN_KAGG unwired for exactly this reason (the T9 tranche-2 refusal above): two disagreeing capital objects must not both go live."),
('dln_y_star_nm', 'AU_QN_NM_L', 'SUBST',
 "au_pac.mod:2425, non-mining potential GROWTH as a Cobb-Douglas-loaded law: g_qnm + alpha_nm*dln_k_nm + (1-alpha_nm)*(labour-supply trend) + kappa_xq*(export-capacity term). The auspac's non-mining potential is the CES LEVEL AU_QN_NM_L (supply.mod:558, PARTIAL for ln_QN_nm), so its growth is diff(AU_QN_NM_L) -- a different construction of the same quantity (CES level vs CD growth), reading dln_k_nm (SUBST above), dln_lambdaN and dln_emprate (both SUBST) DIRECTLY. Production carries BOTH :2482's CES level and this growth law and accumulates the latter into ln_QN_nm_cyc; the auspac carries only the level. The alpha_nm*dln_k_nm deepening term is T15's object (the dln_k_nm row)."),
('dln_y_star_dw', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2437 dwelling potential growth = g_y + dln_y_star_dw_rep + (1-kappa_qh)*(labour-supply trend). The auspac carries the first term (AU_DLN_YSTAR_DW_REP, PORT) and the labour trend only as the SUBST level AU_ELS_L (diff of a substituted level, the dln_lambdaN precedent), so a build reaches SUBST at most. Its only reader dln_y_star is SUBST (the five-way potential the auspac does not carry). Closes nothing."),
('ln_Q_m', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2440 ln_Q_m = ln_QN_m + q_m_gap, realised mining VA level. Needs ln_QN_m (SUBST below: the REFUSED ln_Leff_cyc is a direct read) and AU_QM_GAP (PARTIAL), so a build is SUBST at most; constructible as AU_QNM_CYC + AU_QM_TREND + AU_QM_GAP. Readers: ln_Q (SUBST), share_Qm_nom (ABSENT), dln_Q_m -> ln_N_m (sector employment, DESIGN) and dln_x_res (reporting). Closes nothing."),
('dln_Q_m', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2442, the first difference of ln_Q_m (ABSENT above). Inherits."),
('ln_N_m', '', 'ABSENT',
 "DESIGN: au_pac.mod:2446, the mining Leontief employment leaf (n_q_m = 0.2414, a3_nem = 0.1762) feeding production's FOUR-sector ln_n_level (:2196). The auspac has ONE employment host, AU_N, and this file adjudicates ln_n_level SUBST on exactly that ground; a sector employment leaf would be a second employment object beside the aggregate host, the §1.-254(3) class, and it reads dln_lambdaN/dln_emprate (SUBST) directly. The same ground holds ln_N_nmk and ln_N_ag (the dln_Q_nmk row already HELD ln_N_nmk BACK by name)."),
('ln_QN_m', 'AU_QNM_CYC', 'SUBST',
 "au_pac.mod:2457-2462, mining capacity LEVEL: kappa_qk_m*(time-to-build weighted ln_K_m lags) + (1-kappa_qk_m)*(ln_pot_trend + ln_Leff_cyc) + a lag-offset constant. The auspac's mining capacity level is AU_QNM_CYC (the de-drifted cycle, a named equation, PARTIAL for ln_QN_m_cyc) plus AU_QM_TREND (an EXOGENOUS trend series, no law) -- which is how the export target reads it (exports.mod: au_w_x_res*(AU_QNM_CYC + AU_QM_TREND) where production's ln_x_eq reads ln_QN_m). Direct read of ln_Leff_cyc, REFUSED at §1.-254(3). Counterpart present inside a named equation, object different => SUBST (the dln_emprate precedent)."),
('ln_K_nm', 'AU_KB_NM', 'SUBST',
 "au_pac.mod:2466 ln_K_nm = ln_K_nm(-1) + dln_k_nm + g_y, the non-mining capital LEVEL accumulated from dln_k_nm (SUBST above). This file's own rule at ln_QN/ln_QN_cyc: a level accumulated from a substituted growth rate is substituted. The auspac's AU_KB_NM IS the non-mining capital stock, exactly, on a different form (the T15 object)."),
('ln_QN_nm_cyc', 'AU_QN_NM_L', 'SUBST',
 "au_pac.mod:2486 ln_QN_nm_cyc = ln_QN_nm_cyc(-1) + (dln_y_star_nm - g_qnm), the DE-DRIFTED non-mining capacity accumulated from dln_y_star_nm (SUBST above). The ln_QN_cyc -> AU_YSTAR_L (SUBST) precedent (STEP L3) applied to the sector: a de-drifted level accumulated from a substituted growth rate is substituted, and it is NOT DDFORM because the quantity (CD-growth accumulation) is not what the CES level AU_QN_NM_L computes. ⭐ Its live reader is ib_hat (:2147), whose auspac counterpart AU_IB_NM_O scales on AU_ELS_L instead -- the ln_QN_m_cyc row left this row open on exactly this question, and §1.-299 answered it: the FORM difference is T15's deepening dynamics, a closure question the principal holds (§1.-77(4)). The three ln_q_*_rep reporting readers are ABSENT below."),
# ---- NON-MARKET (1) -----------------------------------------------------------------------
('ln_N_nmk', '', 'ABSENT',
 "DESIGN: au_pac.mod:2501, the non-market Leontief employment leaf (n_q_nmk = 0.2538) feeding ln_n_level at share_n_nmk = 0.31 -- the one IRF-moving row of the nmk chain, which the dln_Q_nmk row HELD BACK by name. The auspac has ONE employment host (ln_n_level is SUBST on the four-sector ground); a sector leaf beside it is the §1.-254(3) class, and it reads dln_lambdaN/dln_emprate (SUBST) directly. §1.-186(3) kept Tier C out for rewriting the employment identity; ITEM D later ported the nmk VA chain and left this row, deliberately."),
# ---- AGRICULTURE (6) ----------------------------------------------------------------------
('dln_y_star_ag', 'AU_ELS_L', 'SUBST',
 "au_pac.mod:2506 dln_y_star_ag = g_y + (dln_pop_bar + dln_emprate + dln_lfp_star + dln_h_star + dln_lambdaN) + eps_y_ag: farm potential growth IS the effective-labour-supply trend plus a drift and a farm shock. The auspac carries that trend as diff(AU_ELS_L) (the dln_x_ag_cap row says so: 'ln_QN_ag growth net of g_y IS the effective-labour-supply trend the auspac carries as diff(AU_ELS_L)', read inside AU_X_AG_CAP). AU_ELS_L is SUBST (ln_Leff_cyc REFUSED §1.-254(3)); a first difference of a substituted object is substituted (the dln_lambdaN precedent). eps_y_ag has no auspac shock."),
('ln_QN_ag', 'AU_ELS_L', 'SUBST',
 "au_pac.mod:2508 ln_QN_ag = ln_QN_ag(-1) + dln_y_star_ag: farm potential LEVEL, i.e. AU_ELS_L plus a deterministic g_y trend plus the accumulated farm shock. A level accumulated from a substituted growth rate is substituted (ln_QN precedent). Readers: ln_Q_ag (ABSENT), ln_QN_recon (ABSENT), dln_x_ag_cap (PORT, already reads diff(AU_ELS_L))."),
('ln_Q_ag', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2512 ln_Q_ag = ln_QN_ag + yhat_ag_gap, realised farm VA. Constructible as AU_ELS_L + trend + AU_YHAT_AG_GAP but inherits ln_QN_ag's SUBST. Its live readers already read the auspac's own farm objects: ln_x_eq's farm-capacity leg is AU_X_AG_USE/AU_X_AG_CAP (rows PORT), ln_Q_nonfarm's gap form is AU_YHAT_NONFARM (PORT); ln_Q is SUBST; share_Qag_nom ABSENT. Closes nothing."),
('dln_Q_ag', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2514, the first difference of ln_Q_ag (ABSENT). Its only reader ln_N_ag is DESIGN."),
('ln_N_ag', '', 'ABSENT',
 "DESIGN: au_pac.mod:2516, the farm Leontief employment leaf (n_q_ag = 0.25) feeding the four-sector ln_n_level. One employment host in the auspac (the ln_N_m ground); reads dln_lambdaN/dln_emprate (SUBST) directly."),
('ln_QN_dw', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2520 ln_QN_dw = kappa_qh*ln_K_dw(-1) + (1-kappa_qh)*(ln_pot_trend + ln_Leff_cyc) + kappa_qh*g_y, dwelling-services potential. The auspac has AU_KDW_L (PORT, ported UNWIRED with this row named as its later reader) and AU_POT_TREND (PORT); the third input is ln_Leff_cyc, REFUSED at §1.-254(3), so the build reaches SUBST at most with AU_ELS_L in its place. Readers: ln_Q_dw (ABSENT), ln_QN_recon (ABSENT). Constructible in one line; buys no coverage and closes no defect."),
# ---- DWELLINGS report block (17) -----------------------------------------------------------
('ln_Q_dw', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2544 ln_Q_dw = ln_QN_dw + yhat_dw_gap. Needs ln_QN_dw (ABSENT, SUBST at most); AU_YHAT_DW_GAP is PARTIAL. Readers ln_Q (SUBST), share_Qdw_nom (ABSENT)."),
('ln_QN_recon', '', 'ABSENT',
 "DESIGN: au_pac.mod:2546, the reporting-only closure check that the five-way potential partition re-sums to ln_QN. The auspac's potential is the aggregate CES AU_YSTAR_L (dln_y_star and ln_QN both SUBST on the five-way ground) and it has no ln_QN_m/ln_QN_ag/ln_QN_dw levels to re-sum; the check has no object in a two-way split."),
('ln_Q', 'AU_YER', 'SUBST',
 "au_pac.mod:2552, GDP(P): the five-way VA composition w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag, a de-drifted level. The auspac's GDP is the raw EXPENDITURE identity AU_YER = C + IB + IH + X - M + G + IG + REST (identities), its ONLY GDP: production-side and expenditure-side GDP coincide by construction and sd_gap is identically zero. The gap yhat_au = ln_Q - ln_QN IS reproduced as AU_Y_GAP = log(AU_YER) - AU_YSTAR_L (that row is PORT, per equation); ln_Q itself is not -- the auspac carries no ln_Q_m, ln_Q_dw or ln_Q_ag level. Counterpart present, object different => SUBST. AU_YER carries no PORT row, so NC-A is not touched."),
('share_Qm_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2555, the mining nominal VA share in deviation, 100*w_qn_m*(ln_Q_m - ln_Q) + w_qn_m*(p_Qm_level - pQ_level). Needs de-drifted sector VA levels (ln_Q_m ABSENT, ln_Q SUBST) and the de-drifted composite deflator pQ_level (SUBST, the §1.-245(7) spine): the auspac's AU_YER is a raw $bn level and its price object a raw index, the ln_P class (a raw level in a slot reserved for a de-drifted deviation, which no visible /100 fixes). Live reader piQ is SUBST; share_VA_sum_nom is a reporting closure."),
('share_Qnm_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2557, the non-mining nominal VA share; direct read of pQ_level_nm AND pQ_level (both the PERMANENT §1.-245(7) substitute). The share_Qm_nom ground."),
('share_Qnmk_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2559, the non-market nominal VA share. The share_Qm_nom ground (ln_Q SUBST, pQ_level SUBST; the auspac carries AU_Q_NMK_L and AU_P_QG_L but no de-drifted GDP level or composite deflator to difference against)."),
('share_Qdw_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2561, the dwellings nominal VA share (ln_Q_dw ABSENT, ln_Q SUBST, pQ_level SUBST). The share_Qm_nom ground."),
('share_Qag_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2563, the farm nominal VA share (ln_Q_ag ABSENT, ln_Q SUBST; direct reads of pQ_level_nm and pQ_level). The share_Qm_nom ground."),
('share_VA_sum_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2565, the reporting closure of the five VA shares (production's own comment: residual = -100*iv_gap + the price wedge). No shares, no closure."),
('share_x_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2567, the export nominal expenditure share in deviation, 100*w_x*(ln_x_level - ln_Q) + w_x*(p_X_level - pQ_level). The auspac has AU_P_X_L (PORT, row 2.4a) and AU_X (DDFORM for ln_x_level) but ln_Q is SUBST and pQ_level is the §1.-245(7) substitute read DIRECTLY, and the deviation form needs de-drifted levels the dd auspac does not carry (the ln_P class). Reporting-only; reader share_E_sum_nom is a closure."),
('share_m_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2569, the import nominal share (ln_m_level DDFORM, the import-price composite PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_c_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2573, the consumption nominal share (ln_C DDFORM below, p_C_level PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_ib_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2575, the business-investment nominal share (ln_IB DDFORM, p_IB_level PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_ih_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2577, the dwelling-investment nominal share (ln_IH DDFORM, p_IH_level PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_g_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2579, the government-consumption nominal share (ln_G DDFORM, p_Qg_level PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_ig_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2581, the government-investment nominal share (ln_IG DDFORM, p_Qg_level PORT, ln_Q SUBST, pQ_level direct). The share_x_nom ground."),
('share_E_sum_nom', '', 'ABSENT',
 "DESIGN: au_pac.mod:2583, the reporting closure of the seven expenditure shares. No shares, no closure."),
# ---- NOMINAL P*Q OVERLAY (47; the five PORTS are in the PORTS list, cg_k is row 2.4c) -------
('ln_C_star', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2587 ln_C_star = ln_C_star(-1) + dln_c_star_bar + g_c, the ll-form TREND consumption level. The auspac's raw AU_HH_COR carries its own trend (ln_C is DDFORM below), so nothing reads this object; ln_IB_star was nevertheless PORTED (AU_IB_STAR_L, unwired) and this row could follow the same way once dln_c_star_bar (DEFERRED below) exists. Recipe: AU_C_STAR_L = AU_C_STAR_L(-1) + AU_DLN_C_STAR_BAR + au_g_c/100 (fraction class, the AU_IB_STAR_L idiom), seeded at 0 at launch, with an own-lag Check H HEAD row. Buys coverage and closes nothing."),
('ln_C', 'AU_HH_COR', 'DDFORM',
 "au_pac.mod:2590 ln_C = ln_C_star + ln_c_level + chi_csup*s_crent*yhat_dw_gap, the TREND+CYCLE recomposition of total consumption plus the rent leg (production's own comment: 'Delta(this) == the dln_c push'). Under dd the auspac's AU_HH_COR IS the recomposed raw level and its growth law carries the rent leg (M6 STAGE 8 ITEM B), so diff(log(AU_HH_COR)) = AU_DLN_C = production's dln_c = Delta ln_C exactly. The ln_IB -> AU_IB (DDFORM) precedent, to the letter. AU_HH_COR already serves ln_c_level as PORT; PORT + DDFORM on one auspac equation is the AU_IH arrangement (ln_ih_level PORT, ln_IH DDFORM) and NC-A is PORT-vs-SUBST only."),
('ln_IH_star', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2599 ln_IH_star = ln_IH_star(-1) + dln_ih_star_bar + g_ih, the trend dwelling-investment level. The ln_C_star ground and recipe (AU_IH_STAR_L on AU_DLN_IH_STAR_BAR, DEFERRED below); the auspac's raw AU_IH carries its own trend (ln_IH DDFORM)."),
('ln_P', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2617 ln_P = ln_P_star + pQ_level, the de-drifted ACTUAL price level. The M6 STAGE 4 comment above deliberately held it back with ln_P_star; ln_P_star has since been PORTED (AU_P_STAR_L). pQ_level is the §1.-245(7) substitute read DIRECTLY, so a build reaches SUBST at most (AU_P_STAR_L + AU_PQ_NM_CYC would be the honest de-drifted form, with the DFD deflator in the composite's slot). Read by nothing in production. Closes nothing."),
('de_level', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2631-2636, reporting-only mirror of e_level's growth (production's own comment). Direct read of pQ_level_nm_cyc (the PERMANENT substitute), so SUBST at most, as its parent e_level is PARTIAL; constructible as diff(AU_E_L)'s components in one line. Read by nothing. Closes nothing."),
('dln_prod', 'AU_PROD_TR', 'SUBST',
 "au_pac.mod:2676 dln_prod = dln_lambdaN, labour-productivity growth as labour-augmenting technical progress. The auspac's dln_prod is diff(AU_PROD_TR), MEASURED trend labour productivity (AU_YSTAR_L - AU_NSTAR_L) -- the substitution §1.-200(5) recorded and the rw_gap row already adjudicates ('dln_prod by diff(AU_PROD_TR)'). All three production readers read that substitute in the auspac: dln_ulc (AU_PIW_GAP), pi_w (au_w_prod_sr*diff(AU_PROD_TR)), rw_gap (AU_RW_L). A pure rename of a substituted object inherits its verdict (the dln_lambdaN row)."),
('dln_ulc', 'AU_PIW_GAP', 'SUBST',
 "au_pac.mod:2679 dln_ulc = pi_w - dln_prod, unit-labour-cost growth, read only by the price host's ULC leg. The auspac carries it INSIDE AU_PIW_GAP = 100*(diff(log(AU_W)) - diff(AU_PROD_TR)) - AU_PIBAR (prices.mod, the realised law): AU_PIW_GAP + AU_PIBAR is dln_ulc with dln_prod SUBSTITUTED by diff(AU_PROD_TR), and the price host reads it at au_pq_ulc_sr*AU_PIW_GAP/100 exactly where production's pQ_level_nm reads gamma_ulc_nm*dln_ulc (ladder row 1.6, T6). The def_pi_w_gap row already records AU_PIW_GAP as 'dln_ulc - pibar_au, one name doing two production jobs'. Counterpart present inside a named equation with one input the ruled substitute => SUBST."),
('pv_u_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2686-2691, the belief-VAR present value of the unemployment gap, read by i_10y's chi_i10y_pv leg (:2835; chi_i10y_pv = 0 since §1.-57) and by the wage curve under the WAGE_PV macro (:2703). The auspac's wage curve reads AU_U_GAP(-1) at au_w_slack instead; SYNTHESIS §3 T13 / ledger rows 4a-B3 and 4b-M6 own this object ('pv_u_gap loadings into the wage curve, or measured omission'). Constructible by ROUTE T (the T16 derivation of AU_PV_YH from the auspac's own belief core reproduced production's literal to 4.9e-13) -- Phase 4's row, not this one's."),
('pv_r_lh_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2758-2761, the belief-VAR present value of the real household lending-rate gap, read by the consumption host (:2134) at alpha_c_r = 0 -- a structural zero this file records as LOAD-BEARING (CLAUDE.md closed list; the auspac's AU_HH_COR row). Constructible by ROUTE T; multiplied by zero in production. Its build is Phase 4's (the PV literals as a family), and carrying it would ship a dead channel wearing a live leg's name (trap 11) unless written beside the asserted zero."),
('dln_c_star_bar', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2770 dln_c_star_bar = kappa_inc*(pv_yh - pv_yh(-1)) + alpha_c_r*(real lending-rate gap change) - alpha_PAYG*(tau_PAYG_gap change), the trend-consumption growth read only by ln_C_star (ABSENT). Every input EXISTS in the auspac (AU_PV_YH PARTIAL, AU_I_LH PARTIAL, AU_PI_C PARTIAL, AU_TAU_PAYG_GAP PORT) and none is a ruled substitute, so a PORT is reachable. NOT built here for a BUILD-ORDER reason: AU_I_LH (financial, PILOT 7c-ii) and AU_PI_C (prices, 7c) have no history when consumption.m runs at step 3, so its home is a block that runs after both (fiscal.mod runs last -- the sup_rec_E ground), with alpha_c_r = 0 written OUT and asserted (trap 11) and the lending-rate anchor DERIVED as in uc_h_gap (au_lh_anchor). Buys 2 coverage with ln_C_star; closes no defect."),
('uc_k_gap', 'AU_RKB_GAP', 'SUBST',
 "au_pac.mod:2783 uc_k_gap = uc_k - uc_k_ss, the stationary real user-cost GAP that feeds rKB_hat. The auspac's AU_RKB_GAP IS the user-cost gap directly -- an own AR on the demeaned real 10-y under the CLOSED R-B3 ruling, carrying production's rp_k and CIT legs at their long-run gains since row 2.4b (§1.-298) -- and this file already holds uc_k PARTIAL and rKB_hat SUBST against it. The gap object is carried, its construction differs (no WACC, no cg_k -> row 2.4c). One auspac equation serving uc_k/uc_k_gap/rKB_hat/dln_uc_k/wacc in classes that stop it being counted five times; none is PORT, so NC-A is untouched."),
('dln_uc_k', 'AU_RKB_GAP', 'SUBST',
 "au_pac.mod:2786 dln_uc_k = uc_k - uc_k(-1), read only by pQ_level_nm's gamma_uck_nm leg. The auspac's price host reads exactly that leg as au_pq_uck_sr*diff(AU_RKB_GAP) (prices.mod; au_pq_uck_sr = gamma_uck_nm/100, the P67C/D bridge), i.e. the first difference of the SUBST user-cost object, computed inline. A first difference of a substituted object is substituted (dln_lambdaN precedent)."),
('dln_ih_star_bar', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2813 dln_ih_star_bar = kappa_ih_inc*(pv_yh - pv_yh(-1)) - lambda_hyst*kappa_mort*(i_lh - anchor) + lambda_hyst*kappa_ph_hyst*ph_gap(-1), the trend dwelling-investment growth read only by ln_IH_star (ABSENT). lambda_hyst = 0 is a CLOSED register item (§5), so two of three legs are structural zeros to be written OUT (the AU_DLN_IB_STAR_BAR precedent, which is the same object for business investment and is PORT). The dln_c_star_bar build-order ground (AU_I_LH) and home apply; kappa_ih_inc = 0.03 READ. Buys 2 coverage with ln_IH_star; closes no defect."),
('pv_i', 'AU_I10Y_GAP', 'SUBST',
 "au_pac.mod:2821-2825, the belief-VAR present value of the expected policy path (kappa = 0.97 over the full belief-VAR transition, ibar at unit weight), the object under i_10y_eh. The auspac's 10-y gap AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res (financial.mod; the perceived-AR average, an own OLS) folds pv_i, tp, cp_gap and the i_10y law into one estimated equation -- SYNTHESIS §3 T10, 'the wrong object in both regimes' (10-y 2.35x production on the monetary shock). Counterpart present, object different => SUBST; ledger row 3.1 (Phase 3) REPLACES it with AU_PV_I from the auspac's belief core, and its acceptance line is pre-registered there."),
('i_10y_eh', 'AU_I10Y_GAP', 'SUBST',
 "au_pac.mod:2833 i_10y_eh = pv_i + tp + cp_gap + eps_10y, the expectations-hypothesis long rate read by i_10y and by s_gap's UIP leg. Folded into AU_I10Y_GAP with pv_i (SUBST above); tp (AU_TP_GAP, PORT) and cp_gap (AU_CP_GAP, PARTIAL) exist and are NOT wired into AU_I10Y_GAP (the cp_gap row's scope note). The i_10y row is PARTIAL against the same equation on the same term-structure ground (R-B3 closed)."),
('i_LB_firms', '', 'ABSENT',
 "RULED: au_pac.mod:2854 i_LB_firms = omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms, the large-borrower lending rate, read only by wacc. It reads production's i_10y LEVEL at weight 1-omega_lb = 0.4812, and financial.mod records that level as 'a closed ruling the auspac cannot carry' (R-B3, §1.-89; the RB3A probe KILLED at K6 at §1.-101, option (b) the permanent stance) -- the T9 tranche-2 refusal above, unchanged. The SPREAD is ported (AU_S_LB_GAP, PORT); what blocks the rate is the anchor."),
('i_BBB', '', 'ABSENT',
 "RULED: au_pac.mod:2857 i_BBB = omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB, read only by wacc; the i_LB_firms ground at weight 1-omega_bbb = 0.9. AU_S_BBB_GAP (PORT) is the spread; the i_10y LEVEL is R-B3's."),
('wacc', 'AU_RKB_GAP', 'SUBST',
 "au_pac.mod:2860 wacc = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB, the weighted cost of capital that is uc_k's first term. The auspac's WACC is the demeaned real 10-y proxy inside AU_RKB_GAP (the uc_k row: 'wacc -> the real-10-y proxy under R-B3'), a counterpart in a named equation whose object differs by the CLOSED credit-chain ruling; i_COE exists (AU_I_COE_GAP, PARTIAL) and the two blended rates are ABSENT-RULED above. SUBST, the fifth production row on AU_RKB_GAP (see uc_k_gap)."),
('pv_i_uip', 'AU_I10Y_GAP', 'SUBST',
 "au_pac.mod:2864, the belief-VAR present value of the (i - i_us) differential (with -0.08 on the US rate), the UIP object under s_gap's alpha_s_uip leg. The auspac's UIP leg is -au_s_uip*AU_I10Y_GAP inside AU_S_GAP -- an OWN-ESTIMATED loading on the 10-y gap where production loads the PV of the rate DIFFERENTIAL (SYNTHESIS §3 T10: 'the auspac's UIP object does not exist'). Counterpart present, object different => SUBST against the object it multiplies. Ledger row 3.2 builds AU_PV_I_UIP on (AU_I_GAP - AU_I_US_GAP) and retires au_s_uip; the R8 leg eps_pibar_au/real_exchange_rate_pct (+0.92 certified through this object, auspac +/-0.01) is that row's acceptance test (§1.-288)."),
('ln_YEN', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2908 ln_YEN = ln_Q + pQ_level/100, nominal GDP. The GDP deflator level is the §1.-245(7) substitute read DIRECTLY and ln_Q is SUBST, so a build (log(AU_YER) + AU_P_QNM_L/100, nominal GDP on the DFD deflator) reaches SUBST at most. Reporting-only; its only reader tbn_gdp is a closure. The three overlay siblings whose deflator IS production's (ln_XN, ln_CN, ln_IHN) land as PORT at this row."),
('tbn_gdp', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2923 tbn_gdp = w_x*(ln_XN - ln_YEN) - w_m*(ln_MN - ln_YEN), the nominal trade balance ratio. Needs ln_YEN (ABSENT, SUBST at most); AU_XN_L and AU_MN_L exist. Reporting-only, read by nothing."),
('tb_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2934 tb_gap = 100*(-w_x*x_gap + w_m*(w_m_ne*m_ne_gap + w_m_e*m_e_gap)) + w_x_res*w_x*pcom_gap, the trade-balance gap. AU_X_GAP (PARTIAL) and AU_PCOM_GAP (PORT) exist; the two import gaps are the ENERGY/NON-ENERGY split the auspac folds into one aggregate (dln_m PARTIAL, m_ne_gap SUBST below, m_e_gap ABSENT), so a build is PARTIAL at most. Its live reader nfa_gdp feeds s_gap's alpha_s_nfa leg, NOT PORTED by disclosed ruling P65 §5 (the s_gap row), so the whole tb_gap/inc_out_gap/nfa_gdp chain is inert on arrival. Closes nothing until that leg's ruling moves."),
('inc_out_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2936, the foreign-income outflow gap phi_fo*w_qn_m*(pcom_level + 100*q_m_gap) - chi_nfa_i*((i_ss+tp_ss)/100)*nfa_gdp(-1). The auspac carries its TREND half inside AU_NFA_BAR (§1.-200(6): -(AU_PCOM_BAR - au_pcom_norm)*100*au_phi_fo*au_wqn_m) and not the gap; needs nfa_gdp (ABSENT). The tb_gap ground: the chain's reader is the refused alpha_s_nfa leg."),
('nfa_gdp', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2938, the NIIP/GDP stock law with its theta_nfa error-correction, tb_gap - inc_out_gap and the revaluation leg. AU_NFA_BAR (PORT for nfa_bar) is its trend half; the gap needs tb_gap and inc_out_gap (both ABSENT). Its live reader is s_gap's alpha_s_nfa leg, NOT PORTED by disclosed ruling P65 §5 (this file's s_gap row), and the auspac's theta_nfa/alpha_s_nfa pairing (the C2 ruling of 2026-08-11) is not reopened here. Inert on arrival; closes nothing."),
('ca_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2945 ca_gap = tb_gap - inc_out_gap, reporting-only; both inputs ABSENT."),
('gni_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2948 gni_gap = 100*yhat_au + w_x_res*w_x*pcom_level - inc_out_gap, reporting-only; inc_out_gap ABSENT. AU_Y_GAP and AU_PCOM_L exist."),
('dln_wdr', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2956 dln_wdr = g_world + eps_wdr + eps_gprod, world-demand growth as a law on two shocks. The auspac carries AU_WDR_L as OBSERVED DATA with no law (a varexo), which is why Check C's S2 refused the M6 STAGE 1 row that mapped this equation to it (the comment block above: an object the auspac HAS is not an equation the auspac REPRODUCES). Constructible as a two-line random walk with drift AU_G_WORLD/100 on a residual -- but that would make AU_WDR_L ENDOGENOUS, changing how the shock battery applies eps_wdr (today it perturbs the exogenous series) and how AU_WDR_DD/AU_WDR_CAP (both PORT) are seeded: a design change to the exports block's forcing, its own prereg, not an adjudication."),
('ln_wdr', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2958 ln_wdr = ln_wdr(-1) + dln_wdr, the I(1) world-demand trend the auspac holds as the data series AU_WDR_L (read by AU_X_O at au_x_wdr_eff and differenced by AU_WDR_DD). The dln_wdr ground: the object is present as data, the equation is not, and making it a law is the exports block's design question."),
('dln_x_res', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2970, reporting-only resource-export growth eta_xm*(dln_Q_m - g_qm) + b_xres*s_gap - chi_xdd*xdd_absm/(...). Needs dln_Q_m (ABSENT); the auspac's live counterpart of the family is AU_X_RES_USE (PARTIAL). Read only by dln_x_nonres (reporting)."),
('dln_x_nonres', '', 'ABSENT',
 "DEFERRED: au_pac.mod:2973, reporting-only non-resource export growth (dln_x - w_x_res*dln_x_res)/(1 - w_x_res); dln_x_res ABSENT. Read by nothing."),
('dln_x_res_cap', 'AU_X_RES_USE', 'PARTIAL',
 "au_pac.mod:2976 dln_x_res_cap = eta_xm*(ln_QN_m - ln_QN_m(-1) - g_qm) + b_xres*s_gap, resource-export capacity growth, read only by dln_x_res_use (:2979) which ADDS chi_xsup*eta_xm*diff(q_m_gap) and the xdd leg. The auspac FUSES :2976 and :2979 into ONE equation, AU_X_RES_USE = au_eta_xm*diff(AU_QNM_CYC) + au_b_xres*AU_S_GAP/100 + au_eta_xm*au_chi_xsup*diff(AU_QM_GAP) - au_chi_xdd*AU_XDD/(...) (supply.mod) -- the dln_Q_nm_dem/ln_Q_nm_dem arrangement; this row records the capacity half so the second production equation is not silently uncounted. PARTIAL for the reason the ln_QN_m_cyc row gives: diff(AU_QNM_CYC) carries the kappa_qk_m capital leg of the de-drifted mining capacity growth and omits the (1-kappa_qk_m) labour legs. b_xres = 0 in production, written out with the /100 bridge visible (AU_S_GAP percent, production's s_gap fraction)."),
('ln_m_ne_level', 'AU_M', 'SUBST',
 "au_pac.mod:3000 ln_m_ne_level = ln_m_ne_level(-1) + dln_m_ne, the NON-ENERGY import volume level. The auspac has ONE import aggregate, AU_M (raw level, DDFORM for ln_m_level; its host is dln_m's form with the 5 % energy sub-block folded in, the dln_m row), so the non-energy sub-aggregate's level is carried only as the aggregate: counterpart present, object different (aggregate for sub-aggregate) => SUBST. The energy sub-aggregate's level has no counterpart at all (ln_m_e_level, ABSENT)."),
('m_ne_gap', 'AU_M', 'SUBST',
 "au_pac.mod:3012 m_ne_gap = ln_m_ne_eq - ln_m_ne_level, the non-energy import ECM gap. The auspac computes the aggregate's gap INLINE in its host, au_ecm_pac_m*(AU_M_O(-1) - log(AU_M(-1))) (imports.mod), with ln_m_ne_eq already SUBST against AU_M_O; no AU_M_GAP is named (exports has AU_X_GAP since STEP L1; imports does not). Counterpart present inside a named equation, object the aggregate not the sub-aggregate => SUBST. Read by tb_gap (ABSENT) and dln_m_ne."),
('dln_m_ne', 'AU_M', 'SUBST',
 "au_pac.mod:3016 dln_m_ne = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne, the NON-ENERGY import ECM. Production's dln_m (:2988) = w_m_ne*dln_m_ne + w_m_e*dln_m_e + g_m aggregates the two; the auspac's AU_M host applies the non-energy law's form to the AGGREGATE (the dln_m row, PARTIAL: 'the 5 % energy import sub-block is folded into one series'). The sub-aggregate's equation is therefore carried as the aggregate's: SUBST, and the energy counterpart (dln_m_e) is ABSENT."),
('ln_m_e_level', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3020, the ENERGY import volume level accumulated from dln_m_e (ABSENT). DATA: the auspac has no energy-import VOLUME series -- §1.-186(2) found data/abs_6457_mpi_fuels.csv is a PRICE index, which is why iad_e needed no data and a volume ECM still does. The energy block's prices (AU_PI_M_E, AU_P_M_E_L) and absorption (AU_IAD_E, AU_D_IAD_E) are ported; the volume quartet (this row, ln_m_e_eq, m_e_gap, dln_m_e) waits on a series that is not in the repo."),
('ln_m_e_eq', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3028 ln_m_e_eq = beta_m_e*ln_d_iad_e + gamma_m_pe*((p_M_e_level - pQ_level_nm)/100), the energy-import equilibrium level. Both non-substituted inputs exist (AU_D_IAD_E PORT, AU_P_M_E_L PORT) but pQ_level_nm is the PERMANENT substitute read DIRECTLY (SUBST at most), and without ln_m_e_level (DATA, above) the equilibrium error-corrects nothing. The ln_m_e_level ground."),
('m_e_gap', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3032 m_e_gap = ln_m_e_eq - ln_m_e_level; both inputs ABSENT (the energy-import volume DATA ground)."),
('dln_m_e', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3036, the ENERGY import ECM b0_m_e*m_e_gap(-1) + b1_m_e*dln_m_e(-1) + iad_e + eps_m_e. The ln_m_e_level DATA ground; its coefficients are compiled and READABLE (b0_m_e, b1_m_e) once a volume series exists."),
('sup_rec_E', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3124 sup_rec_E = phi_sup_rec*(w_qn_nm*eps_q + w_qn_nmk*eps_nmk), the supply-shock reconciliation term of GDP(E). ⛔ NOT the cheap build-order port the T9 tranche-2 note above calls it ('Next.'): fiscal.mod [D5] records it BUILT, MEASURED AND REVERTED (battery NBT1) -- every wall passed and pf_phase2_probe.m's LIVE SEED assertion failed at relres 2.6e-03 on this equation, because pf_resid_auspac.m:64 scales a residual by its equation's own variables and guards only EXACTLY zero (S == 0), while all three of this equation's variables sit at the solver's noise floor. What lets it land is a scale FLOOR in the PROBE, argued on its own evidence and not smuggled in under a port (the [D5] text). Its only reader ln_Q_E is SUBST below. That T9 note is [superseded] by [D5]."),
('ln_Q_E', 'AU_YER', 'SUBST',
 "au_pac.mod:3126, GDP(E) as a de-drifted accumulator of the seven weighted expenditure growths, the three inventory deltas and the supply-reconciliation term, error-correcting to GDP(P) at theta_E = 0.10 and drifting at g_y. The auspac's expenditure GDP is the raw levels identity AU_YER and it is the auspac's ONLY GDP (the ln_Q row): no theta_E correction (there is nothing to correct to), no sup_rec_E (ABSENT), the auspac's AU_Q_DIV_L (PORT for ln_Q_div) being the Divisia neighbour. Counterpart present, object different => SUBST."),
('yhat_E', 'AU_Y_GAP', 'SUBST',
 "au_pac.mod:3128 yhat_E = ln_Q_E - ln_QN, the expenditure-side output gap. In the auspac GDP(E) and GDP(P) are one object, so this gap IS AU_Y_GAP -- which this file pins PORT for yhat_au (production-side). One auspac equation, two production rows in two classes (the AU_N precedent): PORT for the gap the auspac defines, SUBST for the expenditure-side gap it does not distinguish. Read only by sd_gap."),
('yhat_div', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3132 yhat_div = ln_Q_div - ln_QN, the Divisia output gap. AU_Q_DIV_L exists (PORT) and AU_YSTAR_L is ln_QN's SUBST; the difference needs a declared level normalisation (AU_Q_DIV_L is de-drifted from a launch base, AU_YSTAR_L a raw CES level -- the au_yhat_nmdem_const idiom) and is SUBST at most on the direct read. Reporting-only, read by nothing."),
('sd_gap', '', 'ABSENT',
 "DESIGN: au_pac.mod:3136 sd_gap = yhat_E - yhat_au, the statistical discrepancy between the two GDP measures. The auspac has ONE GDP (AU_YER; the ln_Q and ln_Q_E rows), so this object is IDENTICALLY ZERO by construction and has no equation to carry."),
('ln_Q_nonfarm', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3142 ln_Q_nonfarm = ln_Q - w_qn_ag*ln_Q_ag, the non-farm GVA LEVEL. The auspac carries the GAP form, AU_YHAT_NONFARM = AU_Y_GAP - au_w_qn_ag*AU_YHAT_AG_GAP (PORT for yhat_nonfarm); the level needs ln_Q (SUBST) and ln_Q_ag (ABSENT), so it is SUBST at most. Read only by dln_prod_nf (reporting)."),
('ln_N_nonfarm', '', 'ABSENT',
 "DESIGN: au_pac.mod:3146 ln_N_nonfarm = ln_N - share_n_ag*ln_N_ag; needs the farm employment leaf (ln_N_ag, DESIGN: one employment host). Read only by dln_prod_nf."),
('dln_prod_nf', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3148, reporting-only non-farm productivity growth from the two non-farm levels above (one DEFERRED, one DESIGN). Read by nothing."),
('ln_q_cst_rep', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3176 ln_q_cst_rep = ln_QN_nm_cyc + yhat_cst_rep/(s_div_cst*w_qn_nm), the construction division's reporting output level. The T9 tranche-1 note above held the three ln_q_*_rep rows back because the auspac's similarly-spelled AU_QNM_CYC is MINING; ln_QN_nm_cyc is now adjudicated SUBST against AU_QN_NM_L (a raw CES level, not a de-drifted accumulation), so a build (AU_QN_NM_L + AU_YHAT_CST_REP/(au_s_div_cst*au_w_qn_nm)) is SUBST at most and needs a level normalisation. Reporting-only, read by nothing. AU_YHAT_CST_REP is PORT."),
('ln_q_gds_rep', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3178, the goods sibling of ln_q_cst_rep; same ground."),
('ln_q_svc_rep', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3180, the services sibling of ln_q_cst_rep; same ground."),
('pi_au_trim', '', 'ABSENT',
 "DEFERRED: au_pac.mod:3326 pi_au_trim = rho_trim*lag + (1-rho_trim)*(delta_trim_piQ*piQ_dom + (1-delta_trim_piQ)*pibar_au), a trimmed-mean CPI proxy. READ BY NOTHING in production (au_pac.mod: declaration, equation, stoch_simul list only) and its driver piQ_dom is the §1.-245(7) substitute read DIRECTLY (SUBST above), so a build (on 100*diff(log(AU_PQ_NM))) reaches SUBST at most. Constructible in one line; closes nothing."),
]

# The five rows that LAND as PORT with battery L27A (prices.mod [F3]-[F5] and [T]); written only
# with --ports, after the joint model carries the names (Check C S2).
PORTS = [
('ln_XN', 'AU_XN_L', 'PORT',
 "au_pac.mod:2910 ln_XN = ln_x_level + p_X_level/100, nominal exports. ⭐ BUILT 2026-09-03 (ladder row 2.6, battery L27A, §1.-300) in prices.mod [F3], the ln_MN/ln_IBN/ln_GN idiom exactly: AU_XN_L = log(AU_X) + AU_P_X_L/100, the percent->log /100 bridge VISIBLE and asserted STRUCTURALLY by prices.m CONTROL R26-C3 (regexp over code lines), the growth decomposition asserted LEVEL-BASE-INVARIANTLY by R26-C1 (wall 1e-12). AU_P_X_L is row 2.4a's PORT; AU_X is a build_dbase series (cold-safe here) and is DDFORM for ln_x_level, so the level base is the auspac's and the FIRST DIFFERENCE is production's exactly (the T9 tranche-2 disclosure). No parameter. PORTED UNWIRED: nothing in the auspac reads it; its only production reader tbn_gdp is ABSENT (needs ln_YEN)."),
('ln_CN', 'AU_CN_L', 'PORT',
 "au_pac.mod:2915 ln_CN = ln_C + p_C_level/100, nominal consumption. ⭐ BUILT 2026-09-03 (row 2.6, L27A) in prices.mod [F4]: AU_CN_L = log(AU_HH_COR) + AU_P_C_L/100. AU_HH_COR is total consumption (its growth law carries the rent leg, so it IS ln_C -- the DDFORM row above) and a build_dbase series, cold-safe; AU_P_C_L is row 2.3a's PORT. Same controls as ln_XN (R26-C1/C3). ⚠ NAME: AU_CN_L follows the family idiom (AU_MN_L, AU_IBN_L, AU_GN_L) and sits beside AU_CN_GAP, which is the CHINA IP gap (mining.mod) -- two objects one suffix apart; trap 42 says read the equations, and no tool in auspac/aux matches on an AU_CN prefix (checked before the name was chosen). PORTED UNWIRED; read by nothing in production either (share_c_nom is a closure)."),
('ln_IHN', 'AU_IHN_L', 'PORT',
 "au_pac.mod:2919 ln_IHN = ln_IH + p_IH_level/100, nominal dwelling investment. ⭐ BUILT 2026-09-03 (row 2.6, L27A) in prices.mod [F5]: AU_IHN_L = log(AU_IH) + AU_P_IH_L/100; AU_IH a build_dbase series (DDFORM for ln_IH), AU_P_IH_L row 2.3a's PORT. Same controls. The T9 tranche-2 note above that called this row BLOCKED on 'p_IH_level has no auspac counterpart (no pi_ih)' is [superseded] by row 2.3a (§1.-291). PORTED UNWIRED; read by nothing in production."),
('pi_au_trad', 'AU_PI_AU_TRAD', 'PORT',
 "au_pac.mod:3319 pi_au_trad = delta_trad_pm*pi_m + (1-delta_trad_pm)*pibar_au + delta_trad_pcom*(dln_pcom + e_level - e_level(-1)) + delta_trad_s*(100*s_gap), the reporting-only TRADABLES inflation proxy. ⭐ BUILT 2026-09-03 (row 2.6, L27A) in prices.mod [T1] with all four constants READ via pprod and asserted to 1e-12 (au_delta_trad_pm 0.85, au_delta_trad_pcom 0.15, au_delta_trad_s 0.10). ⛔ TWO BRIDGES, BOTH VISIBLE AND BOTH PRODUCTION'S OWN CLASS: (1) the commodity leg reads 100*AU_DPCOM + AU_E_L - AU_E_L(-1) because the auspac's AU_DPCOM is FRACTION where production's dln_pcom is PERCENT -- the STAGE 1 AU_PI_Q_M idiom (prices.mod reads 100*AU_DPCOM where :2455 reads dln_pcom), asserted structurally by R26-C4; (2) production's x100 on s_gap DISAPPEARS because AU_S_GAP is ALREADY PERCENT (the e_level precedent: a bridge that vanishes needs the comment, not the multiplier), so the regressor is percent both sides and Check BR carries factor 1. Every other term PERCENT. Residual-free; history generated by the law on AU_PI_M (prices' own composite history), AU_PIBAR, AU_DPCOM, AU_S_GAP (all dbase or prices-built, cold-safe), NaN where not evaluable (§8.4). PORTED UNWIRED; read only by pi_au_nontrad."),
('pi_au_nontrad', 'AU_PI_AU_NONTRAD', 'PORT',
 "au_pac.mod:3322 pi_au_nontrad = (pi_au - w_cpi_trad*pi_au_trad)/(1 - w_cpi_trad), the NON-TRADABLES residual of headline CPI. ⭐ BUILT 2026-09-03 (row 2.6, L27A) in prices.mod [T2]: AU_PI_AU_NONTRAD = (AU_PI_AU - au_cpi_trad_w*AU_PI_AU_TRAD)/(1 - au_cpi_trad_w), au_cpi_trad_w = w_cpi_trad = 0.35 READ (named au_cpi_trad_w, not au_w_cpi_trad, because au_w_c is a SUBSTRING of the latter -- Check D, caught by the pre-build sweep). AU_PI_AU is STAGE 3a's PORT (headline). All PERCENT, no bridge; the /(1 - w) is production's own. PORTED UNWIRED; read by nothing."),
]

# Restatements of pin COMMENT lines this stage falsifies (§8.10): (exact old text, new text).
RESTATE = [
("#  * ln_IHN (:2919) -- BLOCKED: p_IH_level has no auspac counterpart (no pi_ih), the same absence that",
 "#  * [superseded 2026-09-03, row 2.6: AU_P_IH_L exists since row 2.3a (§1.-291) and ln_IHN LANDS as AU_IHN_L at L27A]\n#    ln_IHN (:2919) -- BLOCKED: p_IH_level has no auspac counterpart (no pi_ih), the same absence that"),
("#  * sup_rec_E (:3124) -- PORTABLE, DEFERRED FOR A BUILD-ORDER REASON. It reads AU_EPS_Q (supply.mod)",
 "#  * [superseded 2026-09-03, row 2.6: fiscal.mod [D5] records this row BUILT, MEASURED and REVERTED (battery NBT1)\n#    on pf_phase2's LIVE SEED wall -- a PROBE scale question, not a build-order one; see its ABSENT row below]\n#    sup_rec_E (:3124) -- PORTABLE, DEFERRED FOR A BUILD-ORDER REASON. It reads AU_EPS_Q (supply.mod)"),
]

def header(n_rows):
    return f"""
# ---- ⭐⭐⭐ LADDER ROW 2.6 (2026-09-03, register §1.-300): THE UNADJUDICATED ROWS, ADJUDICATED ----------
# Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_6_UNADJUDICATED_ADJUDICATION.md; the table is
# research/model_build/dd_twin_port/ecb_ladder_2026-09-02/row26_verdicts.py (ONE source for this block and the prereg).
# 94 rows reported UNADJUDICATED at L26R. {n_rows} are adjudicated below by reading BOTH equations;
# cg_k (:2780) is deliberately LEFT for ladder row 2.4c (LIVE, its own prereg).
# ⭐ ONE NEW RELATION, `ABSENT`: the auspac has NO EQUATION for the object. Until now such a row had
# two fates -- UNADJUDICATED ("nobody looked") or a verdict written in a COMMENT that no tool reads
# (the STAGE-2 tail, the STAGE-4 note, the T9 tranche-2 block above) -- and FINDINGS_M6_STAGE1.md
# §4.2 named that shape "honest but wrong". An ABSENT row's note begins with its GROUND, and Check C
# asserts it: RULED (a written ruling forbids the faithful build, § cited), DESIGN (the dd auspac has
# no such object, or a build would be a second disagreeing copy of one it has -- §1.-254(3)'s
# class), DEFERRED (constructible; the reason and the recipe are named). ⛔ NOT COVERAGE, NOT AN
# ESCAPE HATCH: an ABSENT row counts toward nothing, the UNADJUDICATED ratchet still only falls,
# and the generator still computes its `blocker` mechanically from its reads.
# ⛔ The DIRECT-vs-INDIRECT rule (this file:102) is applied row by row: a DIRECT read of a ruled
# substitute (the §1.-245(7) deflator spine, ln_Leff_cyc §1.-254(3), dln_lambdaN/dln_emprate) caps
# a row at SUBST or PARTIAL; an INDIRECT one does not demote. Judged by DEFECTS CLOSED, never by
# the count (SYNTHESIS §7.3 row 2.6): this block closes none and says so per row.
"""
