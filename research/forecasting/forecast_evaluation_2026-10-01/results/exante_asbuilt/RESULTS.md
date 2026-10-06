# Forecast evaluation results — runset `exante_asbuilt`

PSEUDO out-of-sample on final-vintage data (PREREG §0). Written by `tools/score.py`; every number below is computed from `runs/` and the frozen data files, none is typed.


## Tier T2

Origins scored: 30 of 58 (headline 25 of 43). Failed or missing: 28.

- 2010Q3: FE_DONE 2010Q3 T2 2026-10-01 12:32:49 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2011Q1: FE_DONE 2011Q1 T2 2026-10-01 12:38:02 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2011Q3: FE_DONE 2011Q3 T2 2026-10-01 12:42:51 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 8016))
- 2012Q1: FE_DONE 2012Q1 T2 2026-10-01 12:48:10 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 8058))
- 2012Q2: FE_DONE 2012Q2 T2 2026-10-01 12:49:22 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 8016))
- 2013Q3: FE_DONE 2013Q3 T2 2026-10-01 13:04:26 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 8142))
- 2014Q1: FE_DONE 2014Q1 T2 2026-10-01 13:09:33 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 8072))
- 2019Q2: FE_DONE 2019Q2 T2 2026-10-01 14:18:17 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2019Q3: FE_DONE 2019Q3 T2 2026-10-01 14:19:03 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7018))
- 2019Q4: FE_DONE 2019Q4 T2 2026-10-01 14:20:07 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q1: FE_DONE 2020Q1 T2 2026-10-01 14:21:11 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q2: FE_DONE 2020Q2 T2 2026-10-01 14:22:08 A WALL FAILED (WALL1 pilot gate not ALL PASS or not fresh (mtime 1790828523, start 1790828473))
- 2020Q3: FE_DONE 2020Q3 T2 2026-10-01 14:23:06 A WALL FAILED (WALL1 pilot gate not ALL PASS or not fresh (mtime 1790828581, start 1790828529))
- 2020Q4: FE_DONE 2020Q4 T2 2026-10-01 14:24:05 A WALL FAILED (WALL1 pilot gate not ALL PASS or not fresh (mtime 1790828640, start 1790828588))
- 2021Q1: FE_DONE 2021Q1 T2 2026-10-01 14:25:06 A WALL FAILED (WALL1 pilot gate not ALL PASS or not fresh (mtime 1790828701, start 1790828646))
- 2021Q2: FE_DONE 2021Q2 T2 2026-10-01 14:25:58 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 6980))
- 2021Q3: FE_DONE 2021Q3 T2 2026-10-01 14:26:53 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7018))
- 2021Q4: FE_DONE 2021Q4 T2 2026-10-01 14:27:48 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7006))
- 2022Q1: FE_DONE 2022Q1 T2 2026-10-01 14:28:43 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7034))
- 2022Q2: FE_DONE 2022Q2 T2 2026-10-01 14:29:40 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 6992))
- 2022Q3: FE_DONE 2022Q3 T2 2026-10-01 14:31:11 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7020))
- 2022Q4: FE_DONE 2022Q4 T2 2026-10-01 14:32:16 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7034))
- 2023Q1: FE_DONE 2023Q1 T2 2026-10-01 14:33:17 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7124))
- 2023Q2: FE_DONE 2023Q2 T2 2026-10-01 14:34:17 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7068))
- 2023Q3: FE_DONE 2023Q3 T2 2026-10-01 14:35:17 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7110))
- 2023Q4: FE_DONE 2023Q4 T2 2026-10-01 14:36:13 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7096))
- 2024Q1: FE_DONE 2024Q1 T2 2026-10-01 14:37:09 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7082))
- 2024Q2: FE_DONE 2024Q2 T2 2026-10-01 14:38:06 A WALL FAILED (WALL1 PILOT: ABORTED before step 9 (log line 7096))

### HEADLINE (ex-COVID) sample, N = 25

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 0.922 | -0.234 | 2.077 (0.004) | 2.136 (0.002) | 2.227 (0.002) |
| GDP_YE | 2 | 2.476 | +0.579 | 4.623 (0.000) | 5.012 (0.000) | 5.465 (0.000) |
| GDP_YE | 4 | 2.963 | +1.318 | 3.174 (0.002) | 3.690 (0.001) | 4.660 (0.001) |
| GDP_YE | 8 | 1.528 | +0.071 | 1.457 (0.042) | 1.841 (0.003) | 2.206 (0.002) |
| CPI_YE | 1 | 0.386 | -0.172 | 1.085 (0.366) | 1.135 (0.175) | 1.103 (0.269) |
| CPI_YE | 2 | 0.683 | -0.429 | 1.143 (0.207) | 1.213 (0.130) | 1.114 (0.262) |
| CPI_YE | 4 | 1.028 | -0.892 | 1.195 (0.249) | 1.389 (0.062) | 1.084 (0.641) |
| CPI_YE | 8 | 1.330 | -1.182 | 1.411 (0.074) | 1.513 (0.060) | 1.018 (0.926) |
| U | 1 | 0.701 | +0.598 | 4.892 (0.000) | 5.000 (0.000) | 4.325 (0.000) |
| U | 2 | 1.299 | +1.142 | 7.463 (0.001) | 6.831 (0.001) | 5.146 (0.001) |
| U | 4 | 1.232 | +1.067 | 4.626 (0.000) | 3.970 (0.000) | 2.666 (0.000) |
| U | 8 | 1.468 | -0.333 | 3.400 (0.004) | 2.887 (0.006) | 2.042 (0.074) |
| CASH | 1 | 0.224 | -0.086 | 1.040 (0.842) | 1.229 (0.028) | 0.932 (0.651) |
| CASH | 2 | 0.417 | -0.295 | 0.757 (0.046) | 1.372 (0.008) | 0.760 (0.011) |
| CASH | 4 | 0.926 | -0.836 | 0.705 (0.132) | 1.767 (0.017) | 0.772 (0.080) |
| CASH | 8 | 1.618 | -1.463 | 0.681 (0.370) | 1.903 (0.224) | 0.765 (0.415) |
| GDP_QA | 1 | 3.711 | -0.975 | 2.097 (0.004) | 2.152 (0.002) | 2.247 (0.002) |
| GDP_QA | 2 | 7.466 | +3.112 | 5.358 (0.000) | 5.534 (0.000) | 5.790 (0.000) |
| GDP_QA | 4 | 1.906 | +0.538 | 1.098 (0.447) | 1.182 (0.101) | 1.252 (0.039) |
| GDP_QA | 8 | 1.637 | +0.353 | 1.023 (0.869) | 1.233 (0.037) | 1.276 (0.059) |
| WAGE_YE | 1 | 0.670 | -0.053 | — | — | — |
| WAGE_YE | 2 | 0.949 | -0.250 | — | — | — |
| WAGE_YE | 4 | 1.730 | -0.670 | — | — | — |
| WAGE_YE | 8 | 1.585 | -0.960 | — | — | — |
| U_RAW | 1 | 0.561 | +0.440 | 3.915 (0.000) | 4.001 (0.000) | 3.462 (0.000) |
| U_RAW | 2 | 1.132 | +0.984 | 6.502 (0.001) | 5.951 (0.001) | 4.483 (0.001) |
| U_RAW | 4 | 1.057 | +0.909 | 3.968 (0.000) | 3.405 (0.001) | 2.286 (0.007) |
| U_RAW | 8 | 1.617 | -0.490 | 3.744 (0.002) | 3.180 (0.002) | 2.249 (0.032) |
| CASH_RAW | 1 | 0.305 | +0.195 | 1.418 (0.247) | 1.675 (0.054) | 1.269 (0.406) |
| CASH_RAW | 2 | 0.322 | -0.014 | 0.585 (0.013) | 1.060 (0.802) | 0.587 (0.027) |
| CASH_RAW | 4 | 0.701 | -0.555 | 0.534 (0.034) | 1.336 (0.232) | 0.584 (0.010) |
| CASH_RAW | 8 | 1.387 | -1.182 | 0.584 (0.255) | 1.631 (0.390) | 0.656 (0.243) |

**HEADLINE (PREREG §7) **INCOMPLETE (N = 25)**.** On the 25-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a lower RMSE than the AR(BIC) benchmark in **3 of 16** headline cells (GDP year-ended growth, CPI year-ended inflation, the unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **1** of those 3 cells the difference is significant at 5 % (Diebold-Mariano, HLN, HAC, two-sided), and in **8** of the 16 cells the AR benchmark is significantly better.

- secondary: lower RMSE than RW in 0 of 16; RW significantly better in 11.
- secondary: lower RMSE than BVAR in 4 of 16; BVAR significantly better in 7.
- claim rule (§7) for GDP_YE: may NOT be described as forecast better than AR
- claim rule (§7) for CPI_YE: may NOT be described as forecast better than AR
- claim rule (§7) for U: may NOT be described as forecast better than AR
- claim rule (§7) for CASH: may NOT be described as forecast better than AR

### FULL sample, N = 30

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 1.046 | -0.444 | 2.378 (0.000) | 2.537 (0.000) | 2.644 (0.000) |
| GDP_YE | 2 | 2.858 | -0.210 | 4.996 (0.000) | 5.785 (0.000) | 6.535 (0.000) |
| GDP_YE | 4 | 3.402 | +0.307 | 3.272 (0.002) | 4.131 (0.002) | 5.306 (0.002) |
| GDP_YE | 8 | 1.973 | -0.124 | 0.827 (0.612) | 0.905 (0.769) | 0.982 (0.952) |
| CPI_YE | 1 | 0.396 | -0.206 | 1.139 (0.114) | 1.213 (0.048) | 1.166 (0.066) |
| CPI_YE | 2 | 0.719 | -0.497 | 1.246 (0.038) | 1.357 (0.025) | 1.233 (0.048) |
| CPI_YE | 4 | 1.243 | -1.075 | 1.464 (0.105) | 1.756 (0.056) | 1.374 (0.213) |
| CPI_YE | 8 | 1.564 | -1.364 | 1.384 (0.040) | 1.630 (0.068) | 1.130 (0.532) |
| U | 1 | 0.656 | +0.443 | 4.599 (0.000) | 4.554 (0.000) | 4.132 (0.000) |
| U | 2 | 1.218 | +0.840 | 6.336 (0.000) | 5.866 (0.000) | 4.826 (0.001) |
| U | 4 | 1.127 | +0.886 | 4.253 (0.001) | 3.724 (0.001) | 2.566 (0.002) |
| U | 8 | 2.295 | +0.447 | 3.361 (0.171) | 3.142 (0.177) | 2.379 (0.203) |
| CASH | 1 | 0.219 | -0.104 | 1.102 (0.599) | 1.313 (0.003) | 0.982 (0.903) |
| CASH | 2 | 0.437 | -0.328 | 0.840 (0.192) | 1.498 (0.001) | 0.841 (0.113) |
| CASH | 4 | 0.986 | -0.895 | 0.787 (0.254) | 1.862 (0.003) | 0.854 (0.278) |
| CASH | 8 | 2.053 | -1.797 | 0.885 (0.753) | 2.218 (0.144) | 0.983 (0.960) |
| GDP_QA | 1 | 4.227 | -1.825 | 2.410 (0.000) | 2.567 (0.000) | 2.679 (0.000) |
| GDP_QA | 2 | 8.274 | +0.770 | 5.739 (0.000) | 6.121 (0.000) | 6.591 (0.000) |
| GDP_QA | 4 | 1.853 | +0.485 | 1.032 (0.795) | 1.155 (0.124) | 1.222 (0.045) |
| GDP_QA | 8 | 6.423 | +0.753 | 1.042 (0.639) | 1.033 (0.638) | 1.050 (0.489) |
| WAGE_YE | 1 | 0.615 | -0.063 | — | — | — |
| WAGE_YE | 2 | 0.881 | -0.262 | — | — | — |
| WAGE_YE | 4 | 1.601 | -0.660 | — | — | — |
| WAGE_YE | 8 | 1.510 | -0.787 | — | — | — |
| U_RAW | 1 | 0.516 | +0.364 | 3.618 (0.000) | 3.583 (0.000) | 3.251 (0.000) |
| U_RAW | 2 | 1.045 | +0.761 | 5.433 (0.001) | 5.031 (0.001) | 4.138 (0.001) |
| U_RAW | 4 | 0.974 | +0.807 | 3.676 (0.002) | 3.220 (0.002) | 2.218 (0.011) |
| U_RAW | 8 | 2.473 | +0.368 | 3.622 (0.156) | 3.386 (0.162) | 2.563 (0.181) |
| CASH_RAW | 1 | 0.278 | +0.167 | 1.403 (0.255) | 1.672 (0.054) | 1.251 (0.426) |
| CASH_RAW | 2 | 0.324 | -0.058 | 0.623 (0.017) | 1.110 (0.604) | 0.623 (0.029) |
| CASH_RAW | 4 | 0.767 | -0.624 | 0.613 (0.061) | 1.449 (0.074) | 0.665 (0.033) |
| CASH_RAW | 8 | 1.842 | -1.527 | 0.794 (0.573) | 1.990 (0.223) | 0.882 (0.725) |
