[name='AU_IMP_ECM']
diff(log(AU_M)) = au_g_m/100+au_ecm_pac_m*(AU_M_O(-1)-log(AU_M(-1)))+au_m_pac_L1*(diff(log(AU_M(-1)))-au_g_m/100)+diff(AU_IAD_L)-AU_G_IAD+res_AU_M;

[name='AU_IMP_TARGET', rename='AU_M_tmp->AU_M_O']
AU_M_O = res_AU_M_O+au_imp_tar_const+au_imp_tar_shift*AU_M_SHIFT+AU_IAD_L*au_m_abs+AU_RPM_NE_GAP*au_gamma_m_ne_w+AU_RPM_E_GAP*au_gamma_m_e_w+chi_m_cyc_w*AU_YHAT_NM_DEM(-1);

[name='AU_IAD_L']
AU_IAD_L = w_iad_c*log(AU_HH_COR)+w_iad_ibnm*log(AU_IB_NM+AU_IB_AG)+w_iad_ibm*log(AU_IB_M)+w_iad_ih*log(AU_IH)+w_iad_g*log(AU_G)+w_iad_xres*log(AU_X_RES)+w_iad_xnr*log(AU_X_NR)+w_iad_xag*log(AU_X_AG)+w_iad_ig*log(AU_IG)+res_AU_IAD_L;

[name='AU_IAD_E_L']
AU_IAD_E_L = log(AU_HH_COR)*w_iad_e_c+log(AU_IB_NM+AU_IB_AG)*w_iad_e_ibnm+log(AU_IB_M)*w_iad_e_ibm+log(AU_IH)*w_iad_e_ih+log(AU_G)*w_iad_e_g+w_iad_e_x*log(AU_X)+log(AU_IG)*w_iad_e_ig+res_AU_IAD_E_L;

[name='AU_RPM_NE_GAP']
AU_RPM_NE_GAP = (AU_P_M_NE_L+AU_P_STAR_L-AU_P_QNM_L)/100;

[name='AU_RPM_E_GAP']
AU_RPM_E_GAP = (AU_P_STAR_L+AU_P_M_E_L-AU_P_QNM_L)/100;

[name='AU_PI_M']
AU_PI_M = au_wm_ne*AU_PI_M_NE+au_wm_e*AU_PI_M_E;

