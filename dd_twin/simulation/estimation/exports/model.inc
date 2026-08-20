[name='pe_x_o']
pe_x_o = h_pac_x_component1_constant + h_pac_x_component1_var_AUX_DIFF_10_lag_1*diff(AU_X_O(-1)) + h_pac_x_component1_var_AU_S_GAP_lag_1*AU_S_GAP(-1);

[name='pe_x_s']
pe_x_s = h_pac_x_component2_constant + h_pac_x_component2_var_AUX_DIFF_10_lag_1*diff(AU_X_O(-1)) + h_pac_x_component2_var_AU_S_GAP_lag_1*AU_S_GAP(-1);

[name='AU_EXP_PAC']
diff(log(AU_X)) = au_ecm_pac_x*(AU_X_TARGET(-1)-log(AU_X(-1)))+au_x_pac_L1*diff(log(AU_X(-1)))+pe_x_o+pac_x_component1_pac_growth_neutrality_correction*diff(AU_X_O(-1))+gamma_x_w*pe_x_s+au_x_us*AU_YHAT_US+res_AU_X;

[name='AU_EXP_TARGET', rename='AU_X_tmp->AU_X_O']
AU_X_O = res_AU_X_O+au_exp_tar_const+au_x_wdr*AU_WDR_L(-1);

[name='AU_X_TARGET']
AU_X_TARGET = AU_X_O+AU_S_GAP*gamma_x_w;

