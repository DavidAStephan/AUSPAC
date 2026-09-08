[name='AU_YER', type='longrun']
AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER;   // + AU_IV_L at ladder row 1.2b (production's ln_Q carries iv_gap, au_pac.mod:2552)

[name='AU_ABS', type='longrun']
AU_ABS = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_ABS;   // stockbuilding is domestic absorption too (row 1.2b)

[name='AU_Y_GAP', type='longrun']
AU_Y_GAP = log(AU_YER) - AU_YSTAR_L + res_AU_Y_GAP;

[name='AU_COE', type='longrun']
AU_COE = AU_W * AU_N + res_AU_COE;

[name='AU_HH_DIR', type='longrun']
AU_HH_DIR = AU_COE / AU_PQ + res_AU_HH_DIR;
