[name='pe_n_o']
pe_n_o = h_pac_n_component1_constant + h_pac_n_component1_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);

[name='pe_n_ygap']
pe_n_ygap = h_pac_n_component2_constant + h_pac_n_component2_var_AUX_DIFF_10_lag_1*diff(AU_N_O(-1)) + h_pac_n_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1);

[name='AU_EMP_PAC']
diff(log(AU_N)) = au_ecm_pac_n*(AU_N_TARGET(-1)-log(AU_N(-1)))+diff(log(AU_N(-1)))*au_n_pac_L1+AU_DLN_N2*au_n_pac_L2+au_n_pac_L3*AU_DLN_N2(-1)+pe_n_o+pac_n_component1_pac_growth_neutrality_correction*diff(AU_N_O(-1))+a_n_y_w*pe_n_ygap+AU_Y_GAP*au_n_ygap_sr+au_n_dy*diff(log(AU_YER))+res_AU_N;

[name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']
AU_N_O = res_AU_N_O+au_emp_tar_const+au_emp_scale*AU_NSTAR_L(-1);

[name='AU_N_TARGET']
AU_N_TARGET = AU_N_O+AU_Y_GAP*a_n_y_w;

[name='AU_DLN_N1']
AU_DLN_N1 = diff(log(AU_N(-1)));

[name='AU_DLN_N2']
AU_DLN_N2 = AU_DLN_N1(-1);

