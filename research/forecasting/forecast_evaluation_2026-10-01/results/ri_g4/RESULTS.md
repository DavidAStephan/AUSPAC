# Forecast evaluation results — runset `ri_g4`

PSEUDO out-of-sample on final-vintage data (PREREG §0). Written by `tools/score.py`; every number below is computed from `runs/` and the frozen data files, none is typed.


## Tier T2

Origins scored: 47 of 58 (headline 42 of 43). Failed or missing: 11.

- 2019Q2: FE_DONE 2019Q2 T2 2026-10-12 03:33:26 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2019Q3: FE_DONE 2019Q3 T2 2026-10-12 03:34:33 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2019Q4: FE_DONE 2019Q4 T2 2026-10-12 03:35:41 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q1: FE_DONE 2020Q1 T2 2026-10-12 03:36:49 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q2: FE_DONE 2020Q2 T2 2026-10-12 03:38:01 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q3: FE_DONE 2020Q3 T2 2026-10-12 03:40:50 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2020Q4: FE_DONE 2020Q4 T2 2026-10-12 03:45:58 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2021Q1: FE_DONE 2021Q1 T2 2026-10-12 03:50:14 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2021Q2: FE_DONE 2021Q2 T2 2026-10-12 03:52:04 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2021Q3: FE_DONE 2021Q3 T2 2026-10-12 03:53:55 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)
- 2021Q4: FE_DONE 2021Q4 T2 2026-10-12 03:59:40 A WALL FAILED (WALL2 re-fit did not write a fresh calibration)

### HEADLINE (ex-COVID) sample, N = 42

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 0.864 | -0.021 | 2.057 (0.001) | 2.091 (0.000) | 2.094 (0.001) |
| GDP_YE | 2 | 2.304 | +0.933 | 3.515 (0.000) | 3.509 (0.000) | 3.888 (0.000) |
| GDP_YE | 4 | 2.929 | +1.901 | 2.512 (0.008) | 2.302 (0.005) | 3.459 (0.002) |
| GDP_YE | 8 | 1.802 | -0.182 | 1.539 (0.028) | 1.302 (0.335) | 2.734 (0.000) |
| CPI_YE | 1 | 0.412 | -0.112 | 0.914 (0.337) | 0.950 (0.650) | 0.935 (0.492) |
| CPI_YE | 2 | 0.740 | -0.247 | 0.918 (0.495) | 0.950 (0.738) | 0.954 (0.651) |
| CPI_YE | 4 | 1.240 | -0.442 | 1.025 (0.790) | 0.927 (0.788) | 1.029 (0.646) |
| CPI_YE | 8 | 1.407 | -0.308 | 1.550 (0.045) | 0.803 (0.527) | 1.173 (0.495) |
| U | 1 | 0.425 | +0.147 | 3.251 (0.000) | 3.109 (0.000) | 2.859 (0.000) |
| U | 2 | 0.754 | +0.023 | 3.991 (0.000) | 3.643 (0.000) | 2.948 (0.000) |
| U | 4 | 0.799 | -0.420 | 2.907 (0.000) | 2.563 (0.000) | 1.740 (0.029) |
| U | 8 | 1.309 | +0.144 | 3.156 (0.012) | 2.616 (0.015) | 1.879 (0.037) |
| CASH | 1 | 0.265 | -0.036 | 0.974 (0.806) | 0.775 (0.121) | 0.871 (0.186) |
| CASH | 2 | 0.466 | -0.123 | 0.719 (0.007) | 0.741 (0.221) | 0.702 (0.015) |
| CASH | 4 | 0.786 | -0.325 | 0.571 (0.003) | 0.782 (0.425) | 0.598 (0.005) |
| CASH | 8 | 1.269 | -0.817 | 0.543 (0.024) | 0.939 (0.764) | 0.592 (0.002) |
| GDP_QA | 1 | 3.449 | -0.114 | 2.056 (0.001) | 2.088 (0.000) | 2.099 (0.001) |
| GDP_QA | 2 | 6.766 | +3.686 | 4.129 (0.000) | 4.027 (0.000) | 4.603 (0.000) |
| GDP_QA | 4 | 2.122 | +0.989 | 1.242 (0.047) | 1.134 (0.245) | 1.501 (0.005) |
| GDP_QA | 8 | 1.443 | +0.010 | 0.964 (0.731) | 0.900 (0.662) | 1.289 (0.000) |
| WAGE_YE | 1 | 0.638 | -0.016 | — | — | — |
| WAGE_YE | 2 | 0.939 | -0.088 | — | — | — |
| WAGE_YE | 4 | 1.611 | -0.214 | — | — | — |
| WAGE_YE | 8 | 1.533 | -0.180 | — | — | — |
| U_RAW | 1 | 0.665 | +0.150 | 5.090 (0.000) | 4.867 (0.000) | 4.476 (0.000) |
| U_RAW | 2 | 0.979 | +0.026 | 5.184 (0.000) | 4.731 (0.000) | 3.829 (0.000) |
| U_RAW | 4 | 0.815 | -0.416 | 2.966 (0.005) | 2.614 (0.006) | 1.775 (0.052) |
| U_RAW | 8 | 0.988 | +0.148 | 2.382 (0.010) | 1.975 (0.020) | 1.418 (0.090) |
| CASH_RAW | 1 | 0.348 | +0.223 | 1.279 (0.101) | 1.017 (0.890) | 1.143 (0.316) |
| CASH_RAW | 2 | 0.466 | +0.137 | 0.719 (0.009) | 0.741 (0.166) | 0.702 (0.016) |
| CASH_RAW | 4 | 0.719 | -0.065 | 0.523 (0.002) | 0.715 (0.283) | 0.547 (0.002) |
| CASH_RAW | 8 | 1.100 | -0.557 | 0.471 (0.019) | 0.814 (0.330) | 0.513 (0.001) |

**HEADLINE (PREREG §7).** On the 42-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a lower RMSE than the AR(BIC) benchmark in **6 of 16** headline cells (GDP year-ended growth, CPI year-ended inflation, the unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **3** of those 6 cells the difference is significant at 5 % (Diebold-Mariano, HLN, HAC, two-sided), and in **9** of the 16 cells the AR benchmark is significantly better.

- secondary: lower RMSE than RW in 8 of 16; RW significantly better in 7.
- secondary: lower RMSE than BVAR in 6 of 16; BVAR significantly better in 8.
- claim rule (§7) for GDP_YE: may NOT be described as forecast better than AR
- claim rule (§7) for CPI_YE: may NOT be described as forecast better than AR
- claim rule (§7) for U: may NOT be described as forecast better than AR
- claim rule (§7) for CASH: MAY be described as forecast better than AR

### FULL sample, N = 47

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 0.930 | -0.161 | 2.214 (0.000) | 2.311 (0.000) | 2.319 (0.000) |
| GDP_YE | 2 | 2.514 | +0.437 | 3.790 (0.000) | 3.921 (0.000) | 4.399 (0.000) |
| GDP_YE | 4 | 3.079 | +1.294 | 2.564 (0.002) | 2.484 (0.001) | 3.711 (0.000) |
| GDP_YE | 8 | 2.040 | -0.214 | 0.987 (0.964) | 0.975 (0.927) | 1.240 (0.379) |
| CPI_YE | 1 | 0.416 | -0.140 | 0.950 (0.555) | 0.994 (0.957) | 0.973 (0.772) |
| CPI_YE | 2 | 0.755 | -0.309 | 0.973 (0.820) | 1.017 (0.908) | 1.014 (0.893) |
| CPI_YE | 4 | 1.331 | -0.599 | 1.135 (0.275) | 1.043 (0.874) | 1.149 (0.201) |
| CPI_YE | 8 | 1.469 | -0.460 | 1.414 (0.036) | 0.860 (0.620) | 1.160 (0.431) |
| U | 1 | 0.437 | +0.173 | 3.324 (0.000) | 3.135 (0.000) | 2.960 (0.000) |
| U | 2 | 0.815 | +0.126 | 4.109 (0.000) | 3.778 (0.000) | 3.193 (0.000) |
| U | 4 | 0.805 | -0.320 | 2.950 (0.001) | 2.627 (0.001) | 1.811 (0.024) |
| U | 8 | 1.273 | +0.186 | 2.146 (0.030) | 1.949 (0.038) | 1.467 (0.118) |
| CASH | 1 | 0.258 | -0.053 | 1.000 (0.997) | 0.798 (0.161) | 0.892 (0.262) |
| CASH | 2 | 0.483 | -0.171 | 0.777 (0.030) | 0.807 (0.342) | 0.759 (0.042) |
| CASH | 4 | 0.925 | -0.462 | 0.694 (0.044) | 0.956 (0.861) | 0.725 (0.057) |
| CASH | 8 | 1.532 | -1.038 | 0.665 (0.109) | 1.143 (0.524) | 0.721 (0.066) |
| GDP_QA | 1 | 3.728 | -0.679 | 2.223 (0.000) | 2.318 (0.000) | 2.334 (0.000) |
| GDP_QA | 2 | 7.228 | +2.249 | 4.405 (0.000) | 4.382 (0.000) | 5.046 (0.000) |
| GDP_QA | 4 | 2.100 | +1.014 | 1.200 (0.053) | 1.141 (0.184) | 1.477 (0.002) |
| GDP_QA | 8 | 5.189 | +0.282 | 1.040 (0.557) | 1.017 (0.721) | 1.057 (0.328) |
| WAGE_YE | 1 | 0.606 | -0.026 | — | — | — |
| WAGE_YE | 2 | 0.899 | -0.117 | — | — | — |
| WAGE_YE | 4 | 1.551 | -0.284 | — | — | — |
| WAGE_YE | 8 | 1.509 | -0.078 | — | — | — |
| U_RAW | 1 | 0.681 | +0.209 | 5.175 (0.000) | 4.881 (0.000) | 4.608 (0.000) |
| U_RAW | 2 | 1.046 | +0.162 | 5.269 (0.000) | 4.845 (0.000) | 4.094 (0.000) |
| U_RAW | 4 | 0.848 | -0.283 | 3.105 (0.002) | 2.765 (0.003) | 1.906 (0.023) |
| U_RAW | 8 | 1.001 | +0.222 | 1.687 (0.035) | 1.532 (0.058) | 1.154 (0.382) |
| CASH_RAW | 1 | 0.329 | +0.202 | 1.274 (0.104) | 1.017 (0.889) | 1.137 (0.332) |
| CASH_RAW | 2 | 0.461 | +0.084 | 0.741 (0.013) | 0.769 (0.203) | 0.723 (0.021) |
| CASH_RAW | 4 | 0.835 | -0.207 | 0.627 (0.015) | 0.863 (0.566) | 0.654 (0.017) |
| CASH_RAW | 8 | 1.364 | -0.783 | 0.592 (0.067) | 1.018 (0.933) | 0.642 (0.024) |
