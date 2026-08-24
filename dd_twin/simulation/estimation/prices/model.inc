[name='pe_pq_o']
pe_pq_o = h_pac_pq_component1_constant + h_pac_pq_component1_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component1_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component1_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component1_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component1_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='pe_pq_piw']
pe_pq_piw = h_pac_pq_component2_constant + h_pac_pq_component2_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component2_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component2_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component2_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='pe_pq_igap']
pe_pq_igap = h_pac_pq_component3_constant + h_pac_pq_component3_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component3_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component3_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component3_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='pe_pq_ygap']
pe_pq_ygap = h_pac_pq_component4_constant + h_pac_pq_component4_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component4_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component4_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component4_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component4_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component4_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='pe_pq_pigap']
pe_pq_pigap = h_pac_pq_component5_constant + h_pac_pq_component5_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component5_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component5_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component5_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component5_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component5_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='pe_pq_ugap']
pe_pq_ugap = h_pac_pq_component6_constant + h_pac_pq_component6_var_AUX_DIFF_10_lag_1*diff(AU_PQ_O(-1)) + h_pac_pq_component6_var_AU_PIW_GAP_lag_1*AU_PIW_GAP(-1) + h_pac_pq_component6_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_pq_component6_var_AU_Y_GAP_lag_1*AU_Y_GAP(-1) + h_pac_pq_component6_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1) + h_pac_pq_component6_var_AU_U_GAP_lag_1*AU_U_GAP(-1);

[name='AU_PRICE_PAC']
diff(log(AU_PQ)) = au_ecm_pac_pq*(AU_PQ_TARGET(-1)-log(AU_PQ(-1)))+au_pq_pac_L1*diff(log(AU_PQ(-1)))+pe_pq_o+pac_pq_component1_pac_growth_neutrality_correction*diff(AU_PQ_O(-1))+a_pQ_w_w*pe_pq_piw+a_pQ_i_w*pe_pq_igap+a_pQ_y_w*pe_pq_ygap+a_pQ_pi_w*pe_pq_pigap+a_pQ_u_w*pe_pq_ugap+au_pq_ulc_sr*diff(log(AU_COE/AU_YER))-AU_PIBAR*au_pq_ulc_sr/100+AU_Y_GAP*au_pq_ygap_sr+au_pq_uck_sr*diff(AU_RKB_GAP)+res_AU_PQ;

[name='AU_PRICE_TARGET', rename='AU_PQ_tmp->AU_PQ_O']
AU_PQ_O = res_AU_PQ_O+au_price_tar_const+au_pq_ulc*(log(AU_W(-1))-AU_PROD_TR(-1));

[name='AU_PQ_TARGET']
AU_PQ_TARGET = AU_PQ_O+AU_PIW_GAP*a_pQ_w_w+AU_I_GAP*a_pQ_i_w+AU_Y_GAP*a_pQ_y_w+AU_PI_GAP*a_pQ_pi_w+AU_U_GAP*a_pQ_u_w;

[name='AU_PIW_LIVE', rename='AU_PIW_tmp->AU_PIW_GAP']
AU_PIW_GAP = res_AU_PIW_GAP+100*(diff(log(AU_W))-diff(AU_PROD_TR))-AU_PIBAR;

