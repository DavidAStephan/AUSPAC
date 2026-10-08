# DB5.1 (R0) -- the 10 % appreciation (eps_s) and unemployment: term-by-term attribution on dump db51_ko_rw

  Q    dU pp |  via N_MKT  via N_oth   via LFP  via NAIRU    cross
  2   +0.188 |     +0.170     +0.021    -0.003     +0.000   -0.000
  4   +0.425 |     +0.431     +0.033    -0.039     +0.000   +0.000
  8   +0.187 |     +0.266     +0.015    -0.093     +0.000   -0.000
 12   +0.139 |     +0.236     -0.001    -0.095     +0.000   +0.000
 16   -0.240 |     -0.191     -0.011    -0.038     +0.000   -0.000
 20   -0.124 |     -0.138     -0.012    +0.026     +0.000   +0.000

market employment: log-level deviation % and the host's growth terms (x100) at those quarters
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20  cum1..16
  log N_MKT level %                                             -0.2757  -0.7026  -0.4353  -0.3847  +0.3104  +0.2235
  + pe_n_o                                                      +0.0000  -0.0001  +0.0000  +0.0000  +0.0000  +0.0000   +0.0001
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))        +0.0326  +0.2177  -0.0120  +0.1363  -0.0650  -0.0388   +1.1904
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                       -0.0517  -0.2131  +0.0886  +0.0100  +0.1468  -0.0386   +0.1621
  + AU_DLN_N2 * au_n_pac_L2                                     +0.0000  +0.0010  -0.0005  +0.0002  -0.0010  +0.0002   -0.0001
  + AU_DLN_N2(-1) * au_n_pac_L3                                 +0.0000  -0.0013  +0.0001  -0.0005  +0.0038  +0.0005   -0.0040
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_  +0.0000  -0.0008  +0.0003  +0.0002  +0.0001  +0.0000   +0.0004
  + pe_n_hat * au_n_hat_w                                       -0.0224  -0.1585  -0.1564  -0.0564  +0.0395  +0.0700   -1.3332
  + au_n_ygap_sr * AU_YHAT_NM_DEM                               +0.0267  +0.0472  +0.0097  -0.0126  -0.0141  -0.0088   +0.1447
  + au_n_dy * diff(log(AU_Q_NM))                                -0.1962  -0.0519  +0.1134  +0.0280  -0.0027  -0.0136   +0.1501

the belief hat AU_N_HAT (the component the host reads through EC and pe_n_hat): its own equation terms, deviation x100
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20
  AU_N_HAT (x100)                                               -0.0326  -0.2983  -0.5085  -0.1305  +0.1306  +0.1965
  + AU_N_HAT(-1) * au_n_hat_rho                                 +0.0000  -0.1076  -0.4047  -0.1694  +0.0634  +0.1448
  + au_nlive * au_n_mkt_w * (AU_Y_GAP(-1) * au_n_hat_y * (1 -   -0.0326  -0.1908  -0.1038  +0.0390  +0.0672  +0.0516
  state AU_RW_L (dev)                                           +0.0020  +0.0050  +0.0006  -0.0063  -0.0065  -0.0029
  state AU_Y_GAP (dev)                                          -0.0069  -0.0123  -0.0031  +0.0030  +0.0038  +0.0026
  state AU_YHAT_NM_DEM (dev)                                    -0.0067  -0.0119  -0.0025  +0.0032  +0.0036  +0.0022
  state AU_Q_NM (log % dev)                                     -1.1593  -2.0597  -0.4690  +0.5348  +0.6488  +0.4454
  state AU_U_GAP (dev)                                          +0.1880  +0.4252  +0.1872  +0.1392  -0.2396  -0.1242
