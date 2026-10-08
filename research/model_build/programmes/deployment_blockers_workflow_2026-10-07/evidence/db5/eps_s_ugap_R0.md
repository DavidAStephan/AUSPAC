# DB5.1 (R0) -- the 10 % appreciation (eps_s) and unemployment: term-by-term attribution on the DB1.1 dump

  Q    dU pp |  via N_MKT  via N_oth   via LFP  via NAIRU    cross
  2   +0.188 |     +0.170     +0.021    -0.003     +0.000   -0.000
  4   +0.444 |     +0.449     +0.033    -0.039     +0.000   +0.000
  8   +0.430 |     +0.532     +0.015    -0.118     +0.000   -0.000
 12   +0.042 |     +0.188     -0.002    -0.144     +0.000   -0.000
 16   -0.607 |     -0.591     -0.013    -0.003     +0.000   -0.000
 20   -0.392 |     -0.500     -0.013    +0.121     +0.000   +0.000

market employment: log-level deviation % and the host's growth terms (x100) at those quarters
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20  cum1..16
  log N_MKT level %                                             -0.2757  -0.7345  -0.8827  -0.3079  +0.9557  +0.8024
  + pe_n_o                                                      +0.0000  -0.0001  +0.0000  +0.0000  +0.0000  +0.0000   +0.0001
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))        +0.0326  +0.2040  +0.0763  +0.2145  -0.2175  -0.1844   +1.4258
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                       -0.0517  -0.2158  -0.0159  +0.1621  +0.2365  -0.0591   +0.6343
  + AU_DLN_N2 * au_n_pac_L2                                     +0.0000  +0.0010  +0.0001  -0.0003  -0.0019  +0.0002   -0.0024
  + AU_DLN_N2(-1) * au_n_pac_L3                                 +0.0000  -0.0013  -0.0014  -0.0006  +0.0083  +0.0007   +0.0021
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_  +0.0000  -0.0008  +0.0003  +0.0002  +0.0002  +0.0000   +0.0005
  + pe_n_hat * au_n_hat_w                                       -0.0224  -0.1705  -0.2291  -0.0567  +0.1554  +0.1996   -1.4106
  + au_n_ygap_sr * AU_YHAT_NM_DEM                               +0.0267  +0.0472  +0.0101  -0.0136  -0.0158  -0.0083   +0.1376
  + au_n_dy * diff(log(AU_Q_NM))                                -0.1962  -0.0519  +0.1128  +0.0334  -0.0045  -0.0198   +0.1684

the belief hat AU_N_HAT (the component the host reads through EC and pe_n_hat): its own equation terms, deviation x100
  term                                                               Q2       Q4       Q8      Q12      Q16      Q20
  AU_N_HAT (x100)                                               -0.0365  -0.3746  -0.6810  -0.0515  +0.4639  +0.4959
  + AU_N_HAT(-1) * au_n_hat_rho                                 +0.0000  -0.1304  -0.5403  -0.1713  +0.2804  +0.3939
  + au_nlive * au_n_mkt_w * (AU_Y_GAP(-1) * au_n_hat_y * (1 -   -0.0365  -0.2442  -0.1407  +0.1198  +0.1835  +0.1020
  state AU_RW_L (dev)                                           +0.0020  +0.0050  +0.0004  -0.0070  -0.0071  -0.0021
  state AU_Y_GAP (dev)                                          -0.0069  -0.0123  -0.0032  +0.0033  +0.0043  +0.0025
  state AU_YHAT_NM_DEM (dev)                                    -0.0067  -0.0119  -0.0025  +0.0034  +0.0040  +0.0021
  state AU_Q_NM (log % dev)                                     -1.1593  -2.0600  -0.4817  +0.5803  +0.7277  +0.4309
  state AU_U_GAP (dev)                                          +0.1880  +0.4437  +0.4295  +0.0421  -0.6074  -0.3916
