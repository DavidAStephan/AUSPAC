[name='AU_EXP_ECM']
diff(log(AU_X_NR)) = au_g_x/100+au_ecm_pac_x*AU_X_NR_GAP(-1)+au_x_pac_L1*(diff(log(AU_X_NR(-1)))-au_g_x/100)+au_x_do*(diff(AU_X_NR_O)-au_g_x/100)+(au_x_us*AU_YHAT_US/100+au_x_fx*AU_S_GAP/100)/(1-au_w_x_res)+res_AU_X_NR;

[name='AU_EXP_TARGET', rename='AU_X_NR_tmp->AU_X_NR_O']
AU_X_NR_O = res_AU_X_NR_O+au_exp_tar_const+au_xnr_wdr*AU_WDR_L+au_xnr_gamma*AU_RER_PQ_GAP+au_xnr_tau*AU_XNR_TR;

[name='AU_X_NR_GAP']
AU_X_NR_GAP = AU_X_NR_O-log(AU_X_NR);

[name='AU_X_AG_ECM']
diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1))+au_xag_a*(diff(AU_X_AG_O)-diff(AU_X_AG_O(-1)))+au_ecm_xag*AU_X_AG_GAP(-1)+res_AU_X_AG;

[name='AU_X_AG_GAP']
AU_X_AG_GAP = AU_X_AG_O-log(AU_X_AG);

[name='AU_X_AG_O']
AU_X_AG_O = log(AU_Q_AG)+au_xag_const+res_AU_X_AG_O;

[name='AU_X_RES_ECM']
diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES;

[name='AU_X_RES_GAP']
AU_X_RES_GAP = AU_X_RES_O-log(AU_X_RES);

[name='AU_X_RES_O']
AU_X_RES_O = log((AU_Q_M-AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c));

[name='AU_MN_DOM']
AU_MN_DOM = au_mnio_c*AU_HH_COR+AU_IB*au_mnio_ibx+AU_IH*au_mnio_ih+AU_G*au_mnio_gc+au_mnio_gi*AU_IG+AU_X_NR*au_mnio_xnr+au_mnio_xag*AU_X_AG;

[name='AU_X_SUM']
AU_X = AU_X_AG+AU_X_NR+AU_X_RES;

[name='AU_X_O']
AU_X_O = log(exp(AU_X_RES_O)+exp(AU_X_NR_O)+exp(AU_X_AG_O));

[name='AU_X_GAP']
AU_X_GAP = AU_X_O-log(AU_X);

[name='AU_BUF_M']
AU_BUF_M = AU_Q_M-AU_XR_M*(AU_MN_DOM+AU_X_RES*au_mn_xres_c);

[name='AU_IB']
AU_IB = AU_IB_M+AU_IB_NM+AU_IB_AG;

[name='AU_QM_GAP']
AU_QM_GAP = au_rho_qm*AU_QM_GAP(-1)+au_psi_qm*(AU_PCOM_L-AU_PCOM_BAR)+au_psi_qm_wd*AU_YHAT_US(-1)/100+res_AU_QM_GAP;

[name='AU_XDD']
AU_XDD = au_xdd_c*(AU_DLN_C-AU_G_QNM/100)+au_xdd_ib*(diff(log(AU_IB))-AU_G_QNM/100)+au_xdd_ih*(diff(log(AU_IH))-AU_G_QNM/100)+au_xdd_g*(diff(log(AU_G))-AU_G_QNM/100)+au_xdd_x*(diff(log(AU_X))-AU_G_QNM/100);

