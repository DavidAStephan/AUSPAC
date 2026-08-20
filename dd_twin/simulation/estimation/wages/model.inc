[name='pac_expectation_pac_w']
pac_expectation_pac_w = h_pac_w_constant + h_pac_w_var_AUX_DIFF_11_lag_1*diff(AU_W_O(-1));

[name='AU_WAGE_PAC']
diff(log(AU_W)) = au_ecm_pac_w*(AU_W_O(-1)-log(AU_W(-1)))+au_w_pac_L1*diff(log(AU_W(-1)))+pac_expectation_pac_w+pac_w_pac_growth_neutrality_correction*diff(AU_W_O(-1))+au_w_prod_sr*diff(log(AU_YER/AU_N))+au_w_slack*AU_U_GAP(-1)+res_AU_W;

[name='AU_WAGE_TARGET', rename='AU_W_tmp->AU_W_O']
AU_W_O = res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ(-1))+au_w_prod_tr*AU_PROD_TR(-1);

