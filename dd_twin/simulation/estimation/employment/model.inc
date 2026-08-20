[name='pac_expectation_pac_n']
pac_expectation_pac_n = h_pac_n_constant + h_pac_n_var_AUX_DIFF_11_lag_1*diff(AU_N_O(-1));

[name='AU_EMP_PAC']
diff(log(AU_N)) = au_ecm_pac_n*(AU_N_O(-1)-log(AU_N(-1)))+au_n_pac_L1*diff(log(AU_N(-1)))+pac_expectation_pac_n+pac_n_pac_growth_neutrality_correction*diff(AU_N_O(-1))+au_n_dy*diff(log(AU_YER))+res_AU_N;

[name='AU_EMP_TARGET', rename='AU_N_tmp->AU_N_O']
AU_N_O = res_AU_N_O+au_emp_tar_const+au_emp_scale*log(AU_YER(-1));

