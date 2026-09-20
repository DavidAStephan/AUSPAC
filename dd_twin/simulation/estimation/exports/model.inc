[name='AU_EXP_ECM']
diff(log(AU_X)) = au_g_x/100+au_ecm_pac_x*AU_X_GAP(-1)+au_x_pac_L1*(diff(log(AU_X(-1)))-au_g_x/100)+au_x_us*AU_YHAT_US/100+au_x_fx*AU_S_GAP/100+au_x_qm_sr*diff(AU_QM_GAP)+au_x_ag_val*AU_X_AG_USE-AU_XDD*au_x_xdd+res_AU_X;

[name='AU_EXP_TARGET', rename='AU_X_tmp->AU_X_O']
AU_X_O = res_AU_X_O+au_exp_tar_const+au_x_wdr_eff*AU_WDR_L+au_w_x_res*(AU_QNM_CYC+AU_QM_TREND+au_x_qm_leff*(AU_ELS_L-AU_QM_TREND))+(AU_ELS_L-AU_QM_TREND)*au_x_nr_leff+au_gamma_x*AU_RER_PQ_GAP;

[name='AU_X_GAP']
AU_X_GAP = AU_X_O-log(AU_X);

[name='AU_IB']
AU_IB = AU_IB_M+AU_IB_NM;

[name='AU_QM_GAP']
AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100;

[name='AU_XDD']
AU_XDD = au_xdd_c*(AU_DLN_C-AU_G_QNM/100)+au_xdd_ib*(diff(log(AU_IB))-AU_G_QNM/100)+au_xdd_ih*(diff(log(AU_IH))-AU_G_QNM/100)+au_xdd_g*(diff(log(AU_G))-AU_G_QNM/100)+au_xdd_x*(diff(log(AU_X))-AU_G_QNM/100);

