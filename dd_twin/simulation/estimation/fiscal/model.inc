[name='AU_FISC_ECM']
diff(log(AU_G)) = au_g_g/100+au_ecm_pac_g*(AU_G_O(-1)-log(AU_G(-1)))+au_g_pac_L1*(diff(log(AU_G(-1)))-au_g_g/100)+res_AU_G;

[name='AU_FISC_TARGET', rename='AU_G_tmp->AU_G_O']
AU_G_O = res_AU_G_O+au_fisc_tar_const+au_g_share*AU_YSTAR_L(-1);

