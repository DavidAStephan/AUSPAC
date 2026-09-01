[name='AU_WAGE_PC']
diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*AU_PIBAR/100+au_w_prod_sr*diff(AU_PROD_TR)+au_w_slack*AU_U_GAP(-1)-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W;

[name='AU_RW_L']
AU_RW_L = log(AU_W)-log(AU_PQ_NM)-AU_PROD_TR-au_wage_tar_const;

[name='AU_WAGE_TARGET', rename='AU_W_tmp->AU_W_O']
AU_W_O = res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ_NM(-1))+au_w_prod_tr*AU_PROD_TR(-1);

[name='AU_W_O']
diff(AU_W_O) = au_w_o_drift+au_w_o_ar_L1*diff(AU_W_O(-1))+res_AU_W_O;

