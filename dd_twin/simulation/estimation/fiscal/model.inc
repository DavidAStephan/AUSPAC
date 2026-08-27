[name='AU_FISC_ECM']
diff(log(AU_G)) = au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G;

[name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
AU_G_O = res_AU_G_O+au_fisc_tar_const+au_g_share*AU_QN_GC_TARGET(-1);

[name='AU_QN_G_TARGET']
AU_QN_G_TARGET = AU_QN_G_TARGET(-1)+diff(AU_YSTAR_L)+(au_g_g-au_g_y)/100;

[name='AU_IG']
diff(log(AU_IG)) = au_g_g/100+au_rho_ig*(diff(log(AU_IG(-1)))-au_g_g/100)+au_b_ig*(AU_QN_G_TARGET(-1)+au_ig_tar_const-log(AU_IG(-1)))+res_AU_IG;

[name='AU_K_G_G']
AU_K_G_G = (1-au_delta_k_g-au_g_y/100)*AU_K_G_G(-1)+(au_delta_k_g+au_g_y/100)*(diff(log(AU_IG))-au_g_g/100);

[name='AU_K_G_L']
AU_K_G_L = au_g_y/100+AU_K_G_G+AU_K_G_L(-1);

[name='AU_NMK_TREND']
AU_NMK_TREND = au_rho_nt*AU_NMK_TREND(-1)+res_AU_NMK_TREND;

[name='AU_YSTAR_NMK_G']
AU_YSTAR_NMK_G = AU_NMK_TREND+au_g_y/100+AU_K_G_G(-1)*au_kappa_qk_g+(1-au_kappa_qk_g)*(diff(AU_YSTAR_L(-1))-au_g_y/100)+res_AU_YSTAR_NMK_G;

[name='AU_QN_G_L']
AU_QN_G_L = AU_QN_G_L(-1)+au_w_gc*au_w_nm_g*(diff(log(AU_G))-au_g_g/100)+(diff(log(AU_IG))-au_g_g/100)*au_w_gi*au_n_gi;

[name='AU_QN_GC_TARGET']
AU_QN_GC_TARGET = (au_g_g-au_g_y)/100+AU_QN_GC_TARGET(-1)+AU_YSTAR_NMK_G*au_chi_gnmk+diff(AU_YSTAR_L)*(1-au_chi_gnmk);

