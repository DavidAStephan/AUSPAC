[name='pac_expectation_pac_consumption']
pac_expectation_pac_consumption = h_pac_consumption_var_AUX_DIFF_58_lag_1*diff(log(AU_HH_OCOR(-1))) + h_pac_consumption_var_AU_H_Q_YER_lag_1*AU_H_Q_YER(-1) + h_pac_consumption_var_AUX_DIFF_58_lag_2*diff(log(AU_HH_OCOR(-2))) + h_pac_consumption_var_AU_H_Q_YER_lag_2*AU_H_Q_YER(-2);

[name='AU_CONSUMPTION_PAC']
diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(log(AU_HH_OCOR(-1))-log(AU_HH_COR(-1)))+au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1)))+pac_expectation_pac_consumption+pac_consumption_pac_growth_neutrality_correction*AU_H_Q_YER(-1)+res_AU_HH_COR;

[name='AU_HH_OCOR_TARGET', rename='AU_HH_COR_tmp->AU_HH_OCOR']
log(AU_HH_OCOR) = res_AU_HH_OCOR+au_consumption_tar_const+au_hh_dir*log(AU_HH_DIR);

