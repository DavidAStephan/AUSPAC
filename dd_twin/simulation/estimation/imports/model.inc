[name='pe_m_o']
pe_m_o = h_pac_m_component1_constant + h_pac_m_component1_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);

[name='pe_m_s']
pe_m_s = h_pac_m_component2_constant + h_pac_m_component2_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);

[name='pe_m_ygap']
pe_m_ygap = h_pac_m_component3_constant + h_pac_m_component3_var_AUX_DIFF_10_lag_1*diff(AU_M_O(-1)) + h_pac_m_component3_var_AU_S_GAP_lag_1*AU_S_GAP(-1) + h_pac_m_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);

[name='AU_IMP_PAC']
diff(log(AU_M)) = au_ecm_pac_m*(AU_M_TARGET(-1)-log(AU_M(-1)))+au_m_pac_L1*diff(log(AU_M(-1)))+pe_m_o+pac_m_component1_pac_growth_neutrality_correction*diff(AU_M_O(-1))+gamma_m_w*pe_m_s+chi_m_cyc_w*pe_m_ygap+res_AU_M;

[name='AU_IMP_TARGET', rename='AU_M_tmp->AU_M_O']
AU_M_O = res_AU_M_O+au_imp_tar_const+au_m_abs*AU_IAD_L(-1);

[name='AU_M_TARGET']
AU_M_TARGET = AU_M_O+AU_S_GAP*gamma_m_w+AU_Y_GAP*chi_m_cyc_w;

[name='AU_IAD_L']
AU_IAD_L = w_iad_c*log(AU_HH_COR)+w_iad_ibnm*log(AU_IB_NM)+w_iad_ibm*log(AU_IB_M)+w_iad_ih*log(AU_IH)+w_iad_g*log(AU_G)+w_iad_x*log(AU_X)+res_AU_IAD_L;

