# DB4.2 -- the launch unemployment dive traced at historical launches (R0 no-shock path, record model)

## launch 2010Q1  (model consumption_joint; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)
AU_U path and the exact attribution of each quarter's change through the identities (pp):
    h     AU_U       dU |    dUBAR  via N_MKT  via N_oth  via NSTAR   via LFP    cross
    1    4.707   -0.051 |   +0.000     -0.353     -0.069     +0.362    +0.009   +0.000
    2    4.873   +0.166 |   +0.000     -0.117     -0.089     +0.361    +0.011   -0.000
    3    5.167   +0.293 |   +0.000     +0.030     -0.094     +0.360    -0.002   +0.000
    4    5.456   +0.289 |   +0.000     +0.050     -0.097     +0.359    -0.023   -0.000
    5    5.625   +0.169 |   +0.000     -0.050     -0.099     +0.358    -0.040   +0.000
    6    5.626   +0.001 |   +0.000     -0.210     -0.101     +0.358    -0.046   +0.000
    7    5.497   -0.129 |   +0.000     -0.345     -0.103     +0.358    -0.039   -0.000
    8    5.336   -0.161 |   +0.000     -0.392     -0.104     +0.359    -0.024   +0.000
  1..8            +0.577 |   +0.000     -1.386     -0.757     +2.874    -0.154   +0.000
  the Q1-Q2 move: +0.114 pp

The market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):
  term                                                                    h=1      h=2      h=3      h=4      h=5      h=6      h=7      h=8   sum1..8
  dlog N_MKT                                                          +0.5233  +0.1735  -0.0447  -0.0753  +0.0744  +0.3149  +0.5181  +0.5877   +2.0719
  + pe_n_o                                                            +0.0994  +0.1000  +0.0999  +0.1000  +0.1000  +0.1000  +0.0999  +0.0999   +0.7990
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))              -0.2566  -0.4167  -0.3867  -0.2299  -0.0331  +0.1014  +0.1195  +0.0357   -1.0665
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                             +0.6977  +0.4175  +0.1385  -0.0357  -0.0601  +0.0594  +0.2512  +0.4135   +1.8819
  + AU_DLN_N2 * au_n_pac_L2                                           -0.0052  -0.0042  -0.0025  -0.0008  +0.0002  +0.0004  -0.0004  -0.0015   -0.0140
  + AU_DLN_N2(-1) * au_n_pac_L3                                       +0.0095  +0.0217  +0.0176  +0.0105  +0.0035  -0.0009  -0.0015  +0.0015   +0.0619
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_correc  -0.0157  -0.0111  -0.0122  -0.0114  -0.0114  -0.0115  -0.0116  -0.0116   -0.0966
  + pe_n_hat * au_n_hat_w                                             -0.0064  -0.0338  -0.0203  -0.0103  -0.0107  -0.0131  -0.0144  -0.0169   -0.1258
  + au_n_ygap_sr * AU_YHAT_NM_DEM                                     -0.0837  -0.0856  -0.0896  -0.0917  -0.0919  -0.0911  -0.0897  -0.0872   -0.7104
  + au_n_dy * diff(log(AU_Q_NM))                                      +0.0843  +0.1857  +0.2108  +0.1941  +0.1779  +0.1703  +0.1650  +0.1544   +1.3424
     of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n  -0.2566  -0.4167  -0.3867  -0.2299  -0.0331  +0.1014  +0.1195  +0.0357   -1.0665
  launch distance D_n = TARGET - log N at h = 0: -0.5098 % ; res_AU_N_O at h = 1..4: +0.00490, +0.00412, +0.00342, +0.00279 (the R184 launch add-factor)
  identity residual max|LHS - sum| over h >= 0: 7.22e-10

## launch 2012Q1  (model consumption_joint; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)
AU_U path and the exact attribution of each quarter's change through the identities (pp):
    h     AU_U       dU |    dUBAR  via N_MKT  via N_oth  via NSTAR   via LFP    cross
    1    5.375   +0.130 |   +0.000     -0.166     -0.052     +0.359    -0.011   +0.000
    2    5.299   -0.076 |   +0.000     -0.341     -0.076     +0.359    -0.018   +0.000
    3    5.094   -0.205 |   +0.000     -0.466     -0.088     +0.360    -0.010   -0.000
    4    4.942   -0.152 |   +0.000     -0.423     -0.095     +0.361    +0.006   +0.000
    5    4.968   +0.026 |   +0.000     -0.253     -0.098     +0.361    +0.016   -0.000
    6    5.154   +0.186 |   +0.000     -0.087     -0.099     +0.360    +0.012   -0.000
    7    5.373   +0.220 |   +0.000     -0.036     -0.100     +0.359    -0.003   +0.000
    8    5.490   +0.117 |   +0.000     -0.121     -0.102     +0.358    -0.018   -0.000
  1..8            +0.245 |   +0.000     -1.893     -0.712     +2.877    -0.027   +0.000
  the Q1-Q2 move: +0.054 pp

The market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):
  term                                                                    h=1      h=2      h=3      h=4      h=5      h=6      h=7      h=8   sum1..8
  dlog N_MKT                                                          +0.2513  +0.5152  +0.7036  +0.6368  +0.3797  +0.1304  +0.0539  +0.1838   +2.8547
  + pe_n_o                                                            +0.1015  +0.0997  +0.0996  +0.0998  +0.0998  +0.0999  +0.0999  +0.0999   +0.8000
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))              +0.0568  +0.1140  -0.0318  -0.2738  -0.4386  -0.4307  -0.2722  -0.0693   -1.3457
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                             +0.1372  +0.2005  +0.4111  +0.5614  +0.5082  +0.3030  +0.1041  +0.0430   +2.2685
  + AU_DLN_N2 * au_n_pac_L2                                           -0.0013  -0.0008  -0.0012  -0.0025  -0.0034  -0.0031  -0.0018  -0.0006   -0.0147
  + AU_DLN_N2(-1) * au_n_pac_L3                                       +0.0137  +0.0054  +0.0035  +0.0051  +0.0104  +0.0141  +0.0128  +0.0076   +0.0725
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_correc  -0.0001  -0.0134  -0.0139  -0.0128  -0.0124  -0.0122  -0.0122  -0.0122   -0.0891
  + pe_n_hat * au_n_hat_w                                             -0.0006  -0.0411  -0.0367  -0.0188  -0.0074  -0.0016  +0.0035  +0.0115   -0.0910
  + au_n_ygap_sr * AU_YHAT_NM_DEM                                     -0.0006  +0.0020  -0.0088  -0.0213  -0.0289  -0.0305  -0.0276  -0.0227   -0.1384
  + au_n_dy * diff(log(AU_Q_NM))                                      -0.0554  +0.1489  +0.2817  +0.2997  +0.2521  +0.1914  +0.1475  +0.1267   +1.3925
     of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n  +0.0568  +0.1140  -0.0318  -0.2738  -0.4386  -0.4307  -0.2722  -0.0693   -1.3457
  launch distance D_n = TARGET - log N at h = 0: +0.1128 % ; res_AU_N_O at h = 1..4: +0.00311, +0.00251, +0.00197, +0.00149 (the R184 launch add-factor)
  identity residual max|LHS - sum| over h >= 0: 2.34e-10

## launch 2014Q1  (model consumption_joint; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)
AU_U path and the exact attribution of each quarter's change through the identities (pp):
    h     AU_U       dU |    dUBAR  via N_MKT  via N_oth  via NSTAR   via LFP    cross
    1    5.955   -0.178 |   +0.000     -0.462     -0.089     +0.357    +0.016   +0.000
    2    5.840   -0.115 |   +0.000     -0.398     -0.100     +0.357    +0.026   -0.000
    3    5.667   -0.173 |   +0.000     -0.456     -0.105     +0.358    +0.030   +0.000
    4    5.377   -0.290 |   +0.000     -0.578     -0.109     +0.359    +0.038   -0.000
    5    5.013   -0.364 |   +0.000     -0.667     -0.111     +0.361    +0.053   +0.000
    6    4.674   -0.338 |   +0.000     -0.660     -0.112     +0.362    +0.072   +0.000
    7    4.450   -0.224 |   +0.000     -0.561     -0.111     +0.363    +0.085   +0.000
    8    4.372   -0.079 |   +0.000     -0.420     -0.110     +0.363    +0.089   -0.000
  1..8            -1.761 |   +0.000     -4.203     -0.848     +2.880    +0.409   -0.000
  the Q1-Q2 move: -0.293 pp

The market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):
  term                                                                    h=1      h=2      h=3      h=4      h=5      h=6      h=7      h=8   sum1..8
  dlog N_MKT                                                          +0.7111  +0.6116  +0.6982  +0.8830  +1.0132  +0.9969  +0.8427  +0.6297   +6.3863
  + pe_n_o                                                            +0.0998  +0.0988  +0.0986  +0.0988  +0.0989  +0.0990  +0.0991  +0.0992   +0.7923
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))              -0.1946  -0.1599  -0.0757  -0.0682  -0.1688  -0.3408  -0.5109  -0.6175   -2.1363
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                             +0.6057  +0.5674  +0.4880  +0.5571  +0.7046  +0.8085  +0.7955  +0.6724   +5.1992
  + AU_DLN_N2 * au_n_pac_L2                                           -0.0007  -0.0036  -0.0034  -0.0029  -0.0034  -0.0042  -0.0049  -0.0048   -0.0279
  + AU_DLN_N2(-1) * au_n_pac_L3                                       -0.0046  +0.0029  +0.0153  +0.0143  +0.0123  +0.0140  +0.0177  +0.0204   +0.0923
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_correc  -0.0127  -0.0204  -0.0212  -0.0199  -0.0190  -0.0182  -0.0176  -0.0171   -0.1461
  + pe_n_hat * au_n_hat_w                                             +0.2129  +0.1478  +0.1609  +0.2232  +0.2980  +0.3665  +0.4211  +0.4595   +2.2898
  + au_n_ygap_sr * AU_YHAT_NM_DEM                                     -0.1091  -0.1008  -0.0978  -0.0993  -0.1022  -0.1034  -0.1015  -0.0969   -0.8111
  + au_n_dy * diff(log(AU_Q_NM))                                      +0.1145  +0.0795  +0.1334  +0.1799  +0.1928  +0.1754  +0.1441  +0.1144   +1.1340
     of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n  -0.1946  -0.1599  -0.0757  -0.0682  -0.1688  -0.3408  -0.5109  -0.6175   -2.1363
  launch distance D_n = TARGET - log N at h = 0: -0.3866 % ; res_AU_N_O at h = 1..4: -0.02357, -0.02150, -0.01964, -0.01797 (the R184 launch add-factor)
  identity residual max|LHS - sum| over h >= 0: 6.23e-10

## launch 2016Q1  (model consumption_joint; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)
AU_U path and the exact attribution of each quarter's change through the identities (pp):
    h     AU_U       dU |    dUBAR  via N_MKT  via N_oth  via NSTAR   via LFP    cross
    1    5.570   -0.041 |   +0.000     -0.374     -0.050     +0.358    +0.024   +0.000
    2    5.916   +0.346 |   +0.000     +0.033     -0.067     +0.357    +0.024   -0.000
    3    6.326   +0.409 |   +0.000     +0.135     -0.077     +0.355    -0.004   -0.000
    4    6.551   +0.226 |   +0.000     -0.011     -0.085     +0.354    -0.032   +0.000
    5    6.569   +0.017 |   +0.000     -0.203     -0.091     +0.354    -0.043   +0.000
    6    6.513   -0.056 |   +0.000     -0.278     -0.095     +0.355    -0.038   +0.000
    7    6.540   +0.027 |   +0.000     -0.202     -0.097     +0.354    -0.028   +0.000
    8    6.713   +0.174 |   +0.000     -0.056     -0.098     +0.354    -0.026   -0.000
  1..8            +1.102 |   +0.000     -0.956     -0.660     +2.842    -0.125   -0.000
  the Q1-Q2 move: +0.305 pp

The market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):
  term                                                                    h=1      h=2      h=3      h=4      h=5      h=6      h=7      h=8   sum1..8
  dlog N_MKT                                                          +0.5740  -0.0511  -0.2091  +0.0175  +0.3151  +0.4313  +0.3143  +0.0874   +1.4796
  + pe_n_o                                                            +0.0969  +0.0993  +0.0989  +0.0991  +0.0992  +0.0993  +0.0994  +0.0994   +0.7914
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))              -0.0453  -0.0192  +0.2374  +0.4611  +0.5183  +0.4216  +0.2901  +0.2474   +2.1116
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                             +0.9157  +0.4581  -0.0407  -0.1668  +0.0140  +0.2515  +0.3441  +0.2508   +2.0266
  + AU_DLN_N2 * au_n_pac_L2                                           -0.0039  -0.0055  -0.0028  +0.0002  +0.0010  -0.0001  -0.0015  -0.0021   -0.0146
  + AU_DLN_N2(-1) * au_n_pac_L3                                       +0.0041  +0.0165  +0.0231  +0.0115  -0.0010  -0.0042  +0.0004  +0.0063   +0.0566
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_correc  -0.0339  -0.0166  -0.0191  -0.0179  -0.0171  -0.0165  -0.0159  -0.0155   -0.1526
  + pe_n_hat * au_n_hat_w                                             +0.1265  -0.1270  -0.2700  -0.3432  -0.4015  -0.4673  -0.5418  -0.6184   -2.6427
  + au_n_ygap_sr * AU_YHAT_NM_DEM                                     -0.0849  -0.0334  -0.0004  +0.0132  +0.0144  +0.0112  +0.0089  +0.0090   -0.0620
  + au_n_dy * diff(log(AU_Q_NM))                                      -0.4011  -0.4232  -0.2354  -0.0399  +0.0879  +0.1358  +0.1307  +0.1105   -0.6347
     of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n  -0.0453  -0.0192  +0.2374  +0.4611  +0.5183  +0.4216  +0.2901  +0.2474   +2.1116
  launch distance D_n = TARGET - log N at h = 0: -0.0900 % ; res_AU_N_O at h = 1..4: -0.01142, -0.01056, -0.00980, -0.00910 (the R184 launch add-factor)
  identity residual max|LHS - sum| over h >= 0: 1.35e-10

## launch 2018Q1  (model consumption_joint; the no-shock R0 path; h = 0 is the launch quarter, the first projected quarter is h = 1)
AU_U path and the exact attribution of each quarter's change through the identities (pp):
    h     AU_U       dU |    dUBAR  via N_MKT  via N_oth  via NSTAR   via LFP    cross
    1    5.636   +0.026 |   +0.000     -0.249     -0.080     +0.358    -0.004   -0.000
    2    5.704   +0.069 |   +0.000     -0.198     -0.086     +0.358    -0.005   +0.000
    3    5.658   -0.046 |   +0.000     -0.304     -0.091     +0.358    -0.009   +0.000
    4    5.472   -0.186 |   +0.000     -0.445     -0.095     +0.359    -0.005   -0.000
    5    5.262   -0.210 |   +0.000     -0.482     -0.098     +0.359    +0.009   -0.000
    6    5.188   -0.074 |   +0.000     -0.358     -0.099     +0.360    +0.023   +0.000
    7    5.349   +0.161 |   +0.000     -0.124     -0.099     +0.359    +0.025   -0.000
    8    5.724   +0.375 |   +0.000     +0.107     -0.099     +0.358    +0.009   +0.000
  1..8            +0.114 |   +0.000     -2.051     -0.746     +2.868    +0.043   +0.000
  the Q1-Q2 move: +0.095 pp

The market employment host on the no-shock path (dlog AU_N_MKT, x100 per quarter; the EC term split into the launch-distance closing and the own-level pull):
  term                                                                    h=1      h=2      h=3      h=4      h=5      h=6      h=7      h=8   sum1..8
  dlog N_MKT                                                          +0.3854  +0.3065  +0.4717  +0.6887  +0.7428  +0.5505  +0.1904  -0.1657   +3.1702
  + pe_n_o                                                            +0.1012  +0.0992  +0.0989  +0.0990  +0.0991  +0.0992  +0.0993  +0.0993   +0.7953
  + au_ecm_pac_n * (AU_N_TARGET(-1) - log(AU_N_MKT(-1)))              -0.1581  +0.0342  +0.2276  +0.2524  +0.1002  -0.1262  -0.2854  -0.2809   -0.2362
  + diff(log(AU_N_MKT(-1))) * au_n_pac_L1                             +0.4233  +0.3075  +0.2446  +0.3764  +0.5496  +0.5927  +0.4392  +0.1520   +3.0852
  + AU_DLN_N2 * au_n_pac_L2                                           -0.0004  -0.0025  -0.0018  -0.0015  -0.0023  -0.0033  -0.0036  -0.0026   -0.0180
  + AU_DLN_N2(-1) * au_n_pac_L3                                       +0.0235  +0.0017  +0.0107  +0.0077  +0.0062  +0.0095  +0.0138  +0.0149   +0.0880
  + diff(AU_N_O(-1)) * pac_n_component1_pac_growth_neutrality_correc  -0.0023  -0.0170  -0.0190  -0.0182  -0.0176  -0.0170  -0.0166  -0.0162   -0.1239
  + pe_n_hat * au_n_hat_w                                             +0.1398  +0.0956  +0.0624  +0.0433  +0.0135  -0.0387  -0.1142  -0.2074   -0.0057
  + au_n_ygap_sr * AU_YHAT_NM_DEM                                     -0.1030  -0.0725  -0.0459  -0.0258  -0.0112  +0.0001  +0.0098  +0.0183   -0.2301
  + au_n_dy * diff(log(AU_Q_NM))                                      -0.0387  -0.1396  -0.1058  -0.0446  +0.0052  +0.0342  +0.0480  +0.0569   -0.1844
     of which EC = ecm*(TARGET(-1) - log N(-1)); launch distance D_n  -0.1581  +0.0342  +0.2276  +0.2524  +0.1002  -0.1262  -0.2854  -0.2809   -0.2362
  launch distance D_n = TARGET - log N at h = 0: -0.3141 % ; res_AU_N_O at h = 1..4: -0.01515, -0.01392, -0.01281, -0.01182 (the R184 launch add-factor)
  identity residual max|LHS - sum| over h >= 0: 2.36e-10

## launch 2023Q1: NO DUMP

## Summary (DB4.2, written 2026-10-07 23:20 from the five traces above; 2023Q1 cannot run: the backward solver fails at that launch (simul_backward_model's Newton, the post-COVID solver failure of §1.-715/§1.-727), so the trace is five launches)

| launch | ΔU over h1..8 (pp) | Q1–Q2 move | via market employment | the market host's growth over h1..8 | momentum (L1 × lagged growth) | EC closing of D_n | GVA-growth leg | pe_n_hat | D_n at launch |
|---|---|---|---|---|---|---|---|---|---|
| 2010Q1 | +0.58 | +0.11 | −1.39 | +2.07 % | +1.88 | −1.07 | +1.34 | −0.13 | −0.51 % |
| 2012Q1 | +0.25 | +0.05 | −1.89 | +2.85 % | +2.27 | −1.35 | +1.39 | −0.09 | +0.11 % |
| 2014Q1 | −1.76 | −0.29 | −4.20 | +6.39 % | +5.20 | −2.14 | +1.13 | +2.29 | −0.39 % |
| 2016Q1 | +1.10 | +0.31 | −0.96 | +1.48 % | +2.03 | +2.11 | −0.63 | −2.64 | −0.09 % |
| 2018Q1 | +0.11 | +0.10 | −2.05 | +3.17 % | +3.09 | −0.24 | −0.18 | −0.01 | −0.31 % |

(the "via" columns are the exact first-difference attribution of AU_U through AU_U = UBAR_EFF + 100(1−UBAR/100)(1−exp(log N − NSTAR_L − φ·LFP_GAP)); the
trend-employment drift NSTAR adds ≈ +0.36 pp per quarter (+2.87 over eight) that market and other employment growth offset on a
balanced path; the host columns are the compiled equation's own terms, in percent of market employment, identity residual ≤ 7e-10.)

**Reading.** The first quarters' employment growth, and hence the unemployment dive, is carried by the host's MOMENTUM term
`au_n_pac_L1 × dlog N_MKT(−1)` = 0.80 × the launch quarter's observed employment growth (h = 1: +0.70, +0.14, +0.61, +0.92, +0.42 of
the five launches' +0.52, +0.25, +0.71, +0.57, +0.39 total), compounded by the GVA-growth leg where the launch-quarter GVA growth is
high (2010, 2012, 2014) and by `pe_n_hat` where the belief hat is far from zero (2014, 2016). The EC closing of the launch distance D_n
pulls the OTHER way at four of five launches (D_n is −0.5..+0.1 %), and the R184 launch add-factor (`res_AU_N_O` +0.003..+0.005
decaying at 0.9) is an order of magnitude smaller than the momentum term. **This names a launch-convention object (R145's family, a
baseline property closed at R145(a)), not a DB1 object**: the host's lag structure (an AR root pair of modulus 0.89 and period 8.4
quarters, DB2.3) propagates whatever the launch quarter's growth was. Nothing is built; disclosure 6 is extended with this trace.
At 2023Q1 the record model's backward solver fails on the no-shock path itself (the §1.-715 post-COVID origin failure), so no trace exists there. The reconstituted-AU_U construction wedge against observed unemployment was not computed here (the dump carries model series only).
