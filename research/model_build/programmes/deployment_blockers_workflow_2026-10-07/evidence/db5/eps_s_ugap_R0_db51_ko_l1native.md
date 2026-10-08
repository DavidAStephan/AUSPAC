# DB5.1 (R0) -- the 10 % appreciation (eps_s) and unemployment: term-by-term attribution on dump db51_ko_l1native

  Q    dU pp |  via N_MKT  via N_oth   via LFP  via NAIRU    cross
  2   +0.164 |     +0.146     +0.021    -0.003     +0.000   -0.000
  4   +0.291 |     +0.288     +0.033    -0.031     +0.000   +0.000
  8   +0.439 |     +0.517     +0.016    -0.094     +0.000   +0.000
 12   +0.156 |     +0.292     -0.001    -0.134     +0.000   -0.000
 16   -0.356 |     -0.292     -0.012    -0.052     +0.000   -0.000
 20   -0.472 |     -0.533     -0.014    +0.074     +0.000   +0.000

market employment: log-level deviation % and the host's growth terms (x100) at those quarters
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20  cum1..16
  log N_MKT level %                                             -0.2370  -0.4719  -0.8571  -0.4810  +0.4753  +0.8591
  + pe_n_o                                                      +0.0000  -0.0001  +0.0000  +0.0000  +0.0000  +0.0000   +0.0001
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))        +0.0326  +0.1267  +0.0366  +0.2265  +0.0333  -0.1653   +1.6030
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                       -0.0130  -0.0312  -0.0243  +0.0286  +0.0484  +0.0144   +0.0534
  + AU_DLN_N2 * au_n_pac_L2                                     +0.0000  +0.0008  +0.0005  -0.0003  -0.0012  -0.0006   -0.0001
  + AU_DLN_N2(-1) * au_n_pac_L3                                 +0.0000  -0.0013  -0.0013  -0.0007  +0.0050  +0.0033   -0.0047
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_  +0.0000  -0.0008  +0.0002  +0.0002  +0.0002  +0.0000   +0.0004
  + pe_n_hat * au_n_hat_w                                       -0.0224  -0.1698  -0.2302  -0.0646  +0.1405  +0.2001   -1.4806
  + au_n_ygap_sr * AU_YHAT_NM_DEM                               +0.0267  +0.0470  +0.0105  -0.0129  -0.0151  -0.0097   +0.1433
  + au_n_dy * diff(log(AU_Q_NM))                                -0.1962  -0.0505  +0.1095  +0.0330  -0.0022  -0.0151   +0.1605

the belief hat AU_N_HAT (the component the host reads through EC and pe_n_hat): its own equation terms, deviation x100
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20
  AU_N_HAT (x100)                                               -0.0365  -0.3744  -0.6858  -0.0766  +0.4322  +0.5063
  + AU_N_HAT(-1) * au_n_hat_rho                                 +0.0000  -0.1304  -0.5410  -0.1868  +0.2560  +0.3902
  + au_nlive * au_n_mkt_w * (AU_Y_GAP(-1) * au_n_hat_y * (1 -   -0.0365  -0.2440  -0.1448  +0.1102  +0.1762  +0.1161
  state AU_RW_L (dev)                                           +0.0020  +0.0051  +0.0007  -0.0065  -0.0071  -0.0030
  state AU_Y_GAP (dev)                                          -0.0069  -0.0123  -0.0033  +0.0031  +0.0041  +0.0029
  state AU_YHAT_NM_DEM (dev)                                    -0.0068  -0.0119  -0.0026  +0.0033  +0.0038  +0.0024
  state AU_Q_NM (log % dev)                                     -1.1593  -2.0518  -0.5025  +0.5465  +0.6938  +0.4888
  state AU_U_GAP (dev)                                          +0.1639  +0.2906  +0.4395  +0.1562  -0.3557  -0.4722
