[name='AU_YER', type='longrun']
AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER;   // + AU_IV_L at ladder row 1.2b (production's ln_Q carries iv_gap, au_pac.mod:2552)

[name='AU_ABS', type='longrun']
AU_ABS = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_ABS;   // stockbuilding is domestic absorption too (row 1.2b)

[name='AU_Y_GAP', type='longrun']
AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;

[name='AU_COE', type='longrun']
AU_COE = AU_W * AU_N + res_AU_COE;

[name='AU_HH_DIR', type='longrun']
AU_HH_DIR = AU_COE / AU_PQ + res_AU_HH_DIR;

[name='AU_Q_M', type='longrun']
AU_Q_M = exp(AU_QNM_CYC + AU_QM_TREND + au_x_qm_leff*(AU_ELS_L - AU_QM_TREND) + AU_QM_GAP + AU_QADJ_M);   // STAGE M1 (2026-09-21, register 1.-510): THE MULTI-INDUSTRY LAYER, REAL SIDE -- five sector VA LEVELS ($bn chain volume, AU_YER's units) + the wedge to GDP; EXACT, RESIDUAL-FREE, READ BY NOTHING. AU_QADJ_* = exogenous log add-factors carrying ABS 5206 T6 on history, HELD at launch on the projection. | mining: the CAPITAL leg of capacity (AU_QNM_CYC + its trend) + the EFFECTIVE-LABOUR leg at 1-kappa_qk_m (production ln_QN_m :2457-2462; the same leg ROW N1.10 put in the export target -- MEASURED without it: mining +0.50 for a +1 % productivity shock) + the mining gap

[name='AU_Q_NM', type='longrun']
AU_Q_NM = exp(AU_QN_NM_L + AU_YHAT_NM_DEM/au_w_qn_nm + AU_QADJ_NM);   // non-mining MARKET: the CES potential + the demand gap in the sector's OWN units (it is carried in GDP units)

[name='AU_Q_NMK', type='longrun']
AU_Q_NMK = exp(AU_Q_NMK_L + AU_QADJ_NMK);   // non-market (O+P+Q): the level the fiscal block already carries (production ln_Q_nmk, :2497)

[name='AU_Q_DW', type='longrun']
AU_Q_DW = exp(au_kappa_qh*AU_KDW_L(-1) + (1-au_kappa_qh)*AU_ELS_L + AU_YHAT_DW_GAP + AU_QADJ_DW);   // dwellings: production ln_QN_dw (:2520) with AU_ELS_L for the refused ln_Leff_cyc, + the dwelling gap (:2544)

[name='AU_Q_AG', type='longrun']
AU_Q_AG = exp(AU_ELS_L + AU_YHAT_AG_GAP + AU_QADJ_AG);   // agriculture: labour-supply capacity + the farm gap (production ln_Q_ag, :2512)

[name='AU_Q_WEDGE', type='longrun']
AU_Q_WEDGE = AU_YER - AU_Q_M - AU_Q_NM - AU_Q_NMK - AU_Q_DW - AU_Q_AG;   // GDP - GVA: taxes less subsidies on products + the statistical discrepancy. Adding-up is EXACT by construction; Check SEC watches its SHARE.

