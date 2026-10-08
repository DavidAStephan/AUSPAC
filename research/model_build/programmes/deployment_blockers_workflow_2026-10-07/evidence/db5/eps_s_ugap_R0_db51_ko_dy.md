# DB5.1 (R0) -- the 10 % appreciation (eps_s) and unemployment: term-by-term attribution on dump db51_ko_dy

  Q    dU pp |  via N_MKT  via N_oth   via LFP  via NAIRU    cross
  2   +0.012 |     -0.008     +0.021    -0.000     +0.000   +0.000
  4   +0.207 |     +0.181     +0.032    -0.006     +0.000   +0.000
  8   +0.817 |     +0.923     +0.018    -0.124     +0.000   +0.000
 12   -0.091 |     +0.093     -0.002    -0.182     +0.000   -0.000
 16   -0.550 |     -0.528     -0.013    -0.009     +0.000   +0.000
 20   -0.513 |     -0.620     -0.014    +0.122     +0.000   -0.000

market employment: log-level deviation % and the host's growth terms (x100) at those quarters
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20  cum1..16
  log N_MKT level %                                             +0.0138  -0.2964  -1.5394  -0.1523  +0.8542  +0.9952
  + pe_n_o                                                      +0.0000  -0.0001  +0.0000  +0.0000  +0.0000  +0.0000   +0.0001
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))        -0.0036  -0.0348  +0.3507  +0.1972  -0.1902  -0.2339   +1.5836
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                       +0.0057  -0.0683  -0.2683  +0.3733  +0.1467  +0.0245   +0.5976
  + AU_DLN_N2 * au_n_pac_L2                                     +0.0000  -0.0000  +0.0019  -0.0016  -0.0014  -0.0002   -0.0027
  + AU_DLN_N2(-1) * au_n_pac_L3                                 +0.0000  +0.0001  -0.0071  +0.0020  +0.0084  +0.0013   +0.0053
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_  +0.0000  -0.0008  +0.0002  +0.0003  +0.0002  +0.0000   +0.0005
  + pe_n_hat * au_n_hat_w                                       -0.0222  -0.1673  -0.2385  -0.0657  +0.1579  +0.2116   -1.4685
  + au_n_ygap_sr * AU_YHAT_NM_DEM                               +0.0267  +0.0467  +0.0118  -0.0143  -0.0163  -0.0089   +0.1383

the belief hat AU_N_HAT (the component the host reads through EC and pe_n_hat): its own equation terms, deviation x100
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20
  AU_N_HAT (x100)                                               -0.0365  -0.3733  -0.7010  -0.0775  +0.4811  +0.5272
  + AU_N_HAT(-1) * au_n_hat_rho                                 +0.0000  -0.1302  -0.5476  -0.1961  +0.2870  +0.4157
  + au_nlive * au_n_mkt_w * (AU_Y_GAP(-1) * au_n_hat_y * (1 -   -0.0365  -0.2432  -0.1534  +0.1186  +0.1941  +0.1114
  state AU_RW_L (dev)                                           +0.0020  +0.0052  +0.0008  -0.0071  -0.0076  -0.0025
  state AU_Y_GAP (dev)                                          -0.0069  -0.0122  -0.0037  +0.0034  +0.0045  +0.0027
  state AU_YHAT_NM_DEM (dev)                                    -0.0067  -0.0118  -0.0030  +0.0036  +0.0041  +0.0022
  state AU_Q_NM (log % dev)                                     -1.1553  -2.0381  -0.5589  +0.6051  +0.7525  +0.4579
  state AU_U_GAP (dev)                                          +0.0125  +0.2069  +0.8171  -0.0914  -0.5502  -0.5127
