[name='pe_ocor']
pe_ocor = h_pac_consumption_component1_constant + h_pac_consumption_component1_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1);

[name='pe_i_gap']
pe_i_gap = h_pac_consumption_component2_constant + h_pac_consumption_component2_var_AUX_DIFF_10_lag_1*diff(AU_HH_OCOR_L(-1)) + h_pac_consumption_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1);

[name='AU_CONSUMPTION_PAC']
diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+pe_ocor+pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))+a_c_i*pe_i_gap+res_AU_HH_COR;

[name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR_L']
AU_HH_OCOR_L = res_AU_HH_OCOR+au_consumption_tar_const+au_hh_dir*log(AU_HH_DIR);

[name='AU_HH_TARGET']
AU_HH_TARGET = AU_HH_OCOR_L+AU_I_GAP*a_c_i;

