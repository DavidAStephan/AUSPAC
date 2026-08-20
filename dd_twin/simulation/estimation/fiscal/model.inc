[name='pac_expectation_pac_g']
pac_expectation_pac_g = h_pac_g_constant + h_pac_g_var_AUX_DIFF_11_lag_1*diff(AU_G_O(-1));

[name='AU_FISC_PAC']
diff(log(AU_G)) = au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*diff(log(AU_G(-1)))+pac_expectation_pac_g+pac_g_pac_growth_neutrality_correction*diff(AU_G_O(-1))+res_AU_G;

[name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
AU_G_O = res_AU_G_O+au_fisc_tar_const+au_g_share*log(AU_YER(-1));

