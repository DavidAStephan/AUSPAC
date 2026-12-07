# fit: fit statistics of the 11 behavioural equations (model sha1 f6c35d675e6f, history file stamped the same)

Files: compute_fit.py (run `python3 compute_fit.py`), fit_stats.tsv (columns: equation, sample, T, resid_sd, R2, DW, LB4_p, printed_sd_in_table, how dy was defined, plus two alternative samples).

Method. res = `res_AU_*` column of auspac/probes/contrib_history.csv (inverted residual of the equation as simulated). dy = diff(log(X)) for all 11 equations (read from the [name=] tag in consumption_joint.mod: every left-hand side is `diff(log(AU_X))`). resid_sd = sample sd (ddof 1); R2 = 1 - SS(res)/SS(dy), both about their sample means; DW = sum of squared first differences of res over consecutive present pairs / SS(res); LB4 = Ljung-Box Q(4) with autocorrelations about the mean, chi2(4) p-value. Where the estimation excluded 2020Q1-2021Q4 (AU_W, AU_X_NR) those quarters are blanked, and pairs are used only when both quarters are present. For the six PAC equations the printed sample (1996Q2-2026Q2, 121 quarters) includes 2020-21, so they are not excluded (the all/ex-2020-21 alternatives are in the tsv).

| equation | T | resid sd | printed sd | R2 | DW | LB4 p |
|---|---|---|---|---|---|---|
| AU_PQ_NM | 116 | 0.0039 | 0.0039 | 0.402 | 2.17 | 0.000 |
| AU_L_MKT | 116 | 0.0158 | 0.0155 | 0.079 | 2.46 | 0.093 |
| AU_HH_COR | 116 | 0.0167 | 0.0164 | 0.126 | 2.08 | 0.099 |
| AU_IB_NM | 116 | 0.0476 | 0.0500 | -0.159 | 2.78 | 0.000 |
| AU_IB_M | 116 | 0.0757 | 0.0770 | 0.198 | 2.16 | 0.094 |
| AU_IH | 116 | 0.0411 | 0.0406 | 0.090 | 1.58 | 0.164 |
| AU_W (ex 2020-21) | 108 | 0.0072 | - | 0.066 | 2.08 | 0.591 |
| AU_X_NR (ex 2020-21) | 108 | 0.0253 | - | 0.288 | 1.85 | 0.767 |
| AU_X_AG | 116 | 0.0852 | - | 0.320 | 1.94 | 0.610 |
| AU_X_RES | 116 | 0.0054 | - | 0.966 | 3.24 | 0.000 |
| AU_M | 116 | 0.0214 | - | 0.565 | 1.84 | 0.294 |

Agreement with printed sds. The six PAC equations agree to within 0.4-5% (largest AU_IB_NM, 0.0476 vs 0.0500). The residual is the same object; the difference is the sample: the history file starts 1997Q2 and its first residual is 1997Q3, so T is 116 not 121 (the five quarters 1996Q2-1997Q2 are not in the file). AU_PQ_NM matches to four places.

Caveats to disclose in the paper if these are quoted.
1. Samples are shorter than the stated ones for all equations (first residual 1997Q3; the AU_W/AU_X/AU_M samples start 1995Q1). T is 116 (108 for the two ex-2020-21 equations), not the 121/118/117/126/124 of the table notes. Statistics are therefore "over 1997Q3-2026Q2", not over the estimation sample exactly.
2. Residuals are of the equation as simulated after residual inversion; they equal the estimation residuals only if no add-factor/dummy absorbs anything. The matching sds for the PAC equations suggest they do here; for AU_W, AU_X_*, AU_M no printed sd exists to compare. AU_X_NR: the tables print R2 = 0.231 (estimation, 117 obs, estimation's own dependent variable); this file gives 0.288 on dy = diff(log X) over 108 obs, so the two R2 are not comparable (different dy and sample), do not quote both as the same thing.
3. R2 of the quarterly change is not an estimation R2: the PAC equations were not fitted by least squares on dy (negative for AU_IB_NM, -0.159, i.e. the residual variance exceeds the variance of dy; the equation is worse than a constant mean growth in-sample). AU_X_RES R2 = 0.966 and DW 3.24 is mechanical: the equation is diff(log X) = diff(target(-1)) + ..., so dy is almost entirely the target's change and the residual is tiny and negatively autocorrelated (rho1 = -0.62); do not read it as fit.
4. LB4 rejects white noise for AU_PQ_NM (rho = -0.11, 0.38, -0.06, 0.27), AU_IB_NM (rho1 = -0.41, DW 2.78) and AU_X_RES (rho1 = -0.62); AU_L_MKT, AU_HH_COR, AU_IB_M are borderline (p 0.09-0.10). The other five do not reject.
5. The Q(4) p-values use no degrees-of-freedom correction for estimated coefficients (standard for raw residuals; conservative direction is the other way).

Not done: no re-estimation, no MATLAB; the five quarters before 1997Q3 could not be recovered from this file.
