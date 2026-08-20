[name='pe_ibnm_o']
pe_ibnm_o = h_pac_binv_component1_constant + h_pac_binv_component1_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component1_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);

[name='pe_rkb']
pe_rkb = h_pac_binv_component2_constant + h_pac_binv_component2_var_AUX_DIFF_10_lag_1*diff(AU_IB_NM_O(-1)) + h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1);

[name='AU_BINV_PAC']
diff(log(AU_IB_NM)) = au_ecm_pac_binv*(AU_IB_NM_TARGET(-1)-log(AU_IB_NM(-1)))+au_ib_nm_pac_L1*diff(log(AU_IB_NM(-1)))+pe_ibnm_o+pac_binv_component1_pac_growth_neutrality_correction*diff(AU_IB_NM_O(-1))+sigma_nm_w*pe_rkb+au_binv_ygap*diff(AU_Y_GAP(-1))+res_AU_IB_NM;

[name='AU_BINV_TARGET', rename='AU_IB_NM_tmp->AU_IB_NM_O']
AU_IB_NM_O = res_AU_IB_NM_O+au_binv_tar_const+au_binv_scale*AU_ELS_L(-1);

[name='AU_IB_NM_TARGET']
AU_IB_NM_TARGET = AU_IB_NM_O+AU_RKB_GAP*sigma_nm_w;

