[name='AU_I10Y_GAP']
AU_I10Y_GAP = au_i10y_i0*AU_I_GAP+au_i10y_i1*AU_I_GAP(-1)+res_AU_I10Y;

[name='AU_S_GAP']
AU_S_GAP = au_s_rho*AU_S_GAP(-1)-AU_I10Y_GAP*au_s_uip-au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)+res_AU_S_GAP;

[name='AU_S_GAP_LAG']
AU_S_GAP_LAG = AU_S_GAP(-1);

[name='AU_RKB_GAP']
AU_RKB_GAP = AU_I10Y_GAP*au_rkb_i10y+au_rkb_ar_L1*AU_RKB_GAP(-1)-au_rkb_fisher*(AU_PIBAR-au_pi_ss)+res_AU_RKB_GAP;

