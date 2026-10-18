[name='AU_WAGE_PC']
diff(log(AU_W)) = au_w_pac_L1*diff(log(AU_W(-1)))+au_w_anchor*AU_PIBAR/100+au_w_index*diff(log(AU_PQ(-1)))+au_w_prod_sr*diff(AU_PROD_LAB)-au_w_kappa*AU_PV_U/100-au_w_rw_gap*diff(AU_RW_L(-1))-AU_RW_L(-1)*au_ecm_pac_w+au_wage_mspill*(diff(log(AU_IB_M))-au_g_km/100-AU_DLN_KM)+res_AU_W;

[name='AU_RW_L']
AU_RW_L = log(AU_W)-log(AU_PQ_NM)-AU_PROD_LAB-au_wage_tar_const-AU_RW_REB;

[name='AU_WAGE_TARGET', rename='AU_W_tmp->AU_W_O']
AU_W_O = res_AU_W_O+au_wage_tar_const+au_w_hom*log(AU_PQ_NM(-1))+au_w_prod_tr*AU_PROD_LAB(-1);

[name='AU_W_O']
diff(AU_W_O) = au_w_o_drift+au_w_o_ar_L1*diff(AU_W_O(-1))+res_AU_W_O;

[name='AU_PV_U']
AU_PV_U = (-0.002509161331)*AU_G_GAP(-1)-0.000009974103*AU_S_GAP(-1)/100+0.000119938592*AU_S_GAP_LAG(-1)/100-0.016875699368*AU_YHAT_NM(-1)-0.000238230171*AU_QM_GAP(-1)-0.000363464884*AU_YHAT_NMK_GAP(-1)-0.000580137262*AU_YHAT_DW_GAP(-1)+0.001151323567*AU_I_GAP(-1)-0.000092105146*AU_PI_GAP(-1)+0.063269927274*AU_U_GAP(-1)/100-0.001616209902*AU_YHAT_US(-1)/100-0.000002229259*(AU_PI_M(-1)-au_pi_ss)-0.000000694578*100*AU_DPCOM(-1);

