# Forecast evaluation results — runset `exante_F`

PSEUDO out-of-sample on final-vintage data (PREREG §0). Written by `tools/score.py`; every number below is computed from `runs/` and the frozen data files, none is typed.


## Tier T2

Origins scored: 37 of 58 (headline 32 of 43). Failed or missing: 21.

- 2019Q2: no walls.txt
- 2019Q3: no walls.txt
- 2019Q4: no walls.txt
- 2020Q1: no walls.txt
- 2020Q2: no walls.txt
- 2020Q3: FE_DONE 2020Q3 T2 2026-10-01 18:57:03 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2020Q4: FE_DONE 2020Q4 T2 2026-10-01 18:57:13 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2021Q1: FE_DONE 2021Q1 T2 2026-10-01 18:57:23 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2021Q2: FE_DONE 2021Q2 T2 2026-10-01 18:57:33 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2021Q3: FE_DONE 2021Q3 T2 2026-10-01 18:57:43 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2021Q4: FE_DONE 2021Q4 T2 2026-10-01 18:57:53 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2022Q1: FE_DONE 2022Q1 T2 2026-10-01 18:58:03 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2022Q2: FE_DONE 2022Q2 T2 2026-10-01 18:58:17 A WALL FAILED (T2-F re-fit fresh/converged: 1)
- 2022Q3: FE_DONE 2022Q3 T2 2026-10-01 18:58:27 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2022Q4: FE_DONE 2022Q4 T2 2026-10-01 18:58:37 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2023Q1: FE_DONE 2023Q1 T2 2026-10-01 18:58:47 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2023Q2: FE_DONE 2023Q2 T2 2026-10-01 18:58:57 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2023Q3: FE_DONE 2023Q3 T2 2026-10-01 18:59:07 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2023Q4: FE_DONE 2023Q4 T2 2026-10-01 18:59:17 A WALL FAILED (T2-F gate not ALL PASS / not fresh)
- 2024Q1: FE_DONE 2024Q1 T2 2026-10-01 18:59:31 A WALL FAILED (T2-F re-fit fresh/converged: 1)
- 2024Q2: FE_DONE 2024Q2 T2 2026-10-01 18:59:44 A WALL FAILED (T2-F re-fit fresh/converged: 1)

### HEADLINE (ex-COVID) sample, N = 32

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 0.986 | +0.001 | 2.413 (0.000) | 2.281 (0.000) | 2.541 (0.000) |
| GDP_YE | 2 | 2.559 | +1.037 | 4.381 (0.000) | 4.038 (0.000) | 4.922 (0.000) |
| GDP_YE | 4 | 3.107 | +1.790 | 3.231 (0.002) | 2.860 (0.001) | 4.277 (0.001) |
| GDP_YE | 8 | 1.456 | -0.138 | 1.439 (0.034) | 1.628 (0.003) | 2.243 (0.001) |
| CPI_YE | 1 | 0.409 | -0.199 | 1.110 (0.246) | 1.025 (0.834) | 1.098 (0.264) |
| CPI_YE | 2 | 0.705 | -0.446 | 1.176 (0.114) | 1.095 (0.402) | 1.147 (0.092) |
| CPI_YE | 4 | 1.118 | -0.956 | 1.312 (0.059) | 1.308 (0.011) | 1.143 (0.274) |
| CPI_YE | 8 | 1.226 | -1.066 | 1.344 (0.074) | 1.261 (0.239) | 0.954 (0.802) |
| U | 1 | 0.686 | +0.573 | 5.204 (0.000) | 5.322 (0.000) | 4.404 (0.000) |
| U | 2 | 1.294 | +1.120 | 7.112 (0.000) | 6.783 (0.000) | 4.784 (0.000) |
| U | 4 | 1.263 | +1.061 | 4.454 (0.000) | 4.043 (0.000) | 2.473 (0.001) |
| U | 8 | 1.417 | -0.465 | 3.118 (0.014) | 2.751 (0.016) | 1.805 (0.150) |
| CASH | 1 | 0.217 | -0.087 | 0.972 (0.862) | 1.121 (0.215) | 0.882 (0.335) |
| CASH | 2 | 0.412 | -0.287 | 0.727 (0.006) | 1.221 (0.092) | 0.741 (0.001) |
| CASH | 4 | 0.911 | -0.816 | 0.668 (0.027) | 1.529 (0.034) | 0.748 (0.014) |
| CASH | 8 | 1.536 | -1.389 | 0.614 (0.145) | 1.530 (0.310) | 0.711 (0.171) |
| GDP_QA | 1 | 3.940 | -0.037 | 2.418 (0.000) | 2.279 (0.000) | 2.544 (0.000) |
| GDP_QA | 2 | 7.391 | +3.995 | 4.608 (0.000) | 4.433 (0.000) | 4.945 (0.000) |
| GDP_QA | 4 | 1.850 | +0.430 | 1.098 (0.337) | 1.062 (0.583) | 1.223 (0.044) |
| GDP_QA | 8 | 1.562 | +0.375 | 1.057 (0.528) | 1.173 (0.181) | 1.315 (0.002) |
| WAGE_YE | 1 | 0.668 | -0.023 | — | — | — |
| WAGE_YE | 2 | 0.973 | -0.142 | — | — | — |
| WAGE_YE | 4 | 1.756 | -0.519 | — | — | — |
| WAGE_YE | 8 | 1.501 | -0.835 | — | — | — |
| U_RAW | 1 | 0.535 | +0.393 | 4.059 (0.000) | 4.151 (0.000) | 3.435 (0.000) |
| U_RAW | 2 | 1.112 | +0.940 | 6.110 (0.000) | 5.827 (0.000) | 4.110 (0.000) |
| U_RAW | 4 | 1.069 | +0.882 | 3.769 (0.001) | 3.421 (0.001) | 2.092 (0.004) |
| U_RAW | 8 | 1.566 | -0.645 | 3.446 (0.008) | 3.041 (0.009) | 1.995 (0.083) |
| CASH_RAW | 1 | 0.302 | +0.203 | 1.356 (0.216) | 1.563 (0.047) | 1.231 (0.380) |
| CASH_RAW | 2 | 0.321 | +0.002 | 0.567 (0.004) | 0.951 (0.831) | 0.577 (0.011) |
| CASH_RAW | 4 | 0.681 | -0.527 | 0.499 (0.004) | 1.143 (0.567) | 0.559 (0.001) |
| CASH_RAW | 8 | 1.297 | -1.100 | 0.518 (0.082) | 1.292 (0.579) | 0.600 (0.069) |

**HEADLINE (PREREG §7) **INCOMPLETE (N = 32)**.** On the 32-origin ex-COVID sample (pseudo out-of-sample, final-vintage data), the dd model's T2 recursive ex-ante forecast has a lower RMSE than the AR(BIC) benchmark in **4 of 16** headline cells (GDP year-ended growth, CPI year-ended inflation, the unemployment rate and the cash rate, at h = 1, 2, 4, 8); in **2** of those 4 cells the difference is significant at 5 % (Diebold-Mariano, HLN, HAC, two-sided), and in **8** of the 16 cells the AR benchmark is significantly better.

- secondary: lower RMSE than RW in 0 of 16; RW significantly better in 10.
- secondary: lower RMSE than BVAR in 5 of 16; BVAR significantly better in 7.
- claim rule (§7) for GDP_YE: may NOT be described as forecast better than AR
- claim rule (§7) for CPI_YE: may NOT be described as forecast better than AR
- claim rule (§7) for U: may NOT be described as forecast better than AR
- claim rule (§7) for CASH: MAY be described as forecast better than AR

### FULL sample, N = 37

| variable | h | RMSE model | ME model | AR ratio (p) | RW ratio (p) | BVAR ratio (p) |
|---|---|---|---|---|---|---|
| GDP_YE | 1 | 1.067 | -0.196 | 2.602 (0.000) | 2.561 (0.000) | 2.839 (0.000) |
| GDP_YE | 2 | 2.819 | +0.356 | 4.656 (0.000) | 4.571 (0.000) | 5.636 (0.000) |
| GDP_YE | 4 | 3.367 | +0.950 | 3.228 (0.000) | 3.160 (0.000) | 4.685 (0.000) |
| GDP_YE | 8 | 1.849 | -0.277 | 0.848 (0.627) | 0.916 (0.766) | 1.016 (0.952) |
| CPI_YE | 1 | 0.413 | -0.222 | 1.147 (0.096) | 1.082 (0.486) | 1.143 (0.089) |
| CPI_YE | 2 | 0.729 | -0.498 | 1.251 (0.023) | 1.195 (0.118) | 1.235 (0.016) |
| CPI_YE | 4 | 1.262 | -1.088 | 1.495 (0.027) | 1.544 (0.026) | 1.342 (0.106) |
| CPI_YE | 8 | 1.427 | -1.218 | 1.328 (0.041) | 1.398 (0.157) | 1.055 (0.764) |
| U | 1 | 0.651 | +0.451 | 4.900 (0.000) | 4.865 (0.000) | 4.232 (0.000) |
| U | 2 | 1.230 | +0.878 | 6.297 (0.000) | 6.000 (0.000) | 4.586 (0.000) |
| U | 4 | 1.176 | +0.909 | 4.196 (0.001) | 3.845 (0.001) | 2.412 (0.002) |
| U | 8 | 2.060 | +0.153 | 3.140 (0.116) | 2.952 (0.121) | 2.127 (0.168) |
| CASH | 1 | 0.214 | -0.101 | 1.021 (0.891) | 1.185 (0.058) | 0.924 (0.519) |
| CASH | 2 | 0.429 | -0.315 | 0.795 (0.046) | 1.324 (0.018) | 0.807 (0.026) |
| CASH | 4 | 0.961 | -0.865 | 0.733 (0.077) | 1.628 (0.007) | 0.815 (0.094) |
| CASH | 8 | 1.902 | -1.661 | 0.779 (0.444) | 1.832 (0.180) | 0.891 (0.683) |
| GDP_QA | 1 | 4.285 | -0.834 | 2.620 (0.000) | 2.572 (0.000) | 2.856 (0.000) |
| GDP_QA | 2 | 7.955 | +2.046 | 4.936 (0.000) | 4.881 (0.000) | 5.507 (0.000) |
| GDP_QA | 4 | 1.817 | +0.428 | 1.043 (0.675) | 1.057 (0.576) | 1.204 (0.046) |
| GDP_QA | 8 | 5.795 | +0.680 | 1.042 (0.601) | 1.029 (0.633) | 1.050 (0.428) |
| WAGE_YE | 1 | 0.625 | -0.035 | — | — | — |
| WAGE_YE | 2 | 0.916 | -0.166 | — | — | — |
| WAGE_YE | 4 | 1.650 | -0.530 | — | — | — |
| WAGE_YE | 8 | 1.450 | -0.702 | — | — | — |
| U_RAW | 1 | 0.501 | +0.338 | 3.769 (0.000) | 3.742 (0.000) | 3.255 (0.000) |
| U_RAW | 2 | 1.044 | +0.765 | 5.343 (0.000) | 5.091 (0.000) | 3.892 (0.001) |
| U_RAW | 4 | 0.999 | +0.796 | 3.565 (0.001) | 3.266 (0.002) | 2.049 (0.006) |
| U_RAW | 8 | 2.233 | +0.040 | 3.404 (0.102) | 3.200 (0.106) | 2.306 (0.141) |
| CASH_RAW | 1 | 0.282 | +0.179 | 1.346 (0.222) | 1.562 (0.047) | 1.218 (0.398) |
| CASH_RAW | 2 | 0.323 | -0.035 | 0.597 (0.005) | 0.995 (0.981) | 0.606 (0.012) |
| CASH_RAW | 4 | 0.738 | -0.586 | 0.563 (0.011) | 1.250 (0.279) | 0.626 (0.006) |
| CASH_RAW | 8 | 1.686 | -1.381 | 0.690 (0.290) | 1.623 (0.308) | 0.790 (0.429) |
