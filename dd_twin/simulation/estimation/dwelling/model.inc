[name='pe_ih_o']
pe_ih_o = h_pac_ih_component1_constant + h_pac_ih_component1_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component1_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component1_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);

[name='pe_ih_igap']
pe_ih_igap = h_pac_ih_component2_constant + h_pac_ih_component2_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component2_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component2_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);

[name='pe_ih_hd']
pe_ih_hd = h_pac_ih_component3_constant + h_pac_ih_component3_var_AUX_DIFF_10_lag_1*diff(AU_IH_O(-1)) + h_pac_ih_component3_var_AU_I_GAP_lag_1*AU_I_GAP(-1) + h_pac_ih_component3_var_AU_HD_GAP_lag_1*AU_HD_GAP(-1);

[name='AU_DWL_PAC']
diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+au_ih_pac_L1*diff(log(AU_IH(-1)))+pe_ih_o+pac_ih_component1_pac_growth_neutrality_correction*diff(AU_IH_O(-1))+a_ih_uc_w*pe_ih_igap+a_ih_hd_w*pe_ih_hd+au_ih_ygap_sr*diff(AU_Y_GAP)+au_ih_pop*diff(AU_POP_L)+au_ih_dy*diff(log(AU_YER))+res_AU_IH;

[name='AU_DWL_TARGET', rename='AU_IH_tmp->AU_IH_O']
AU_IH_O = res_AU_IH_O+au_dwl_tar_const+au_dwl_scale*AU_ELS_L(-1);

[name='AU_IH_TARGET']
AU_IH_TARGET = AU_IH_O+AU_I_GAP*a_ih_uc_w+AU_HD_GAP*a_ih_hd_w;

