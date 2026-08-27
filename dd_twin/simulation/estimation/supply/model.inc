[name='AU_KB']
AU_KB = (1-au_delta_k)*AU_KB(-1)+AU_IB_M+AU_IB_NM+res_AU_KB;

[name='AU_KH']
AU_KH = (1-au_delta_h)*AU_KH(-1)+AU_IH+res_AU_KH;

[name='AU_K']
AU_K = AU_KB+AU_KH;

[name='AU_NSTAR_L']
AU_NSTAR_L = AU_NSUP_L+log(1-AU_UBAR/100);

[name='AU_ELS_L']
AU_ELS_L = log(1-AU_UBAR/100)+AU_EFF_L+AU_LSUP_L;

[name='AU_YSTAR_L']
AU_YSTAR_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_K)-AU_ELS_L))+1-au_ces_alpha);

[name='AU_PROD_TR']
AU_PROD_TR = AU_YSTAR_L-AU_NSTAR_L;

[name='AU_U_GAP']
AU_U_GAP = au_u_rho*AU_U_GAP(-1)-au_okun*AU_Y_GAP+res_AU_U_GAP;

[name='AU_U']
AU_U = AU_UBAR+AU_U_GAP;

[name='AU_HD_GAP']
AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1)+diff(AU_POP_L-log(AU_KH))+res_AU_HD_GAP;

[name='AU_KB_NM']
AU_KB_NM = AU_IB_NM+(1-au_delta_k)*AU_KB_NM(-1)+res_AU_KB_NM;

[name='AU_WDR_DD']
AU_WDR_DD = AU_WDR_DD(-1)+diff(AU_WDR_L)-au_g_world/100;

[name='AU_WDR_CAP']
AU_WDR_CAP = au_rho_wdrcap*AU_WDR_CAP(-1)+AU_WDR_DD*(1-au_rho_wdrcap);

[name='AU_QN_NM_L']
AU_QN_NM_L = AU_ELS_L+au_ces_gamma_l+au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-AU_ELS_L)))+au_kappa_xq*(AU_WDR_DD*(1-au_chi_wdrcap)+AU_WDR_CAP*au_chi_wdrcap);

