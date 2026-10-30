<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# BC0 scorecard — AUSPAC against Prima (SAP 2026-47) (record 0b951ee2b478, 2026-10-30)

Prima lines: eye-read (boc_prima_NOTES.md). AUSPAC: comparator_arms_probe dumps. R391: no band; |ratio| > 2 or < 0.5, or a sign
difference at Prima's peak quarter, is flagged WARNING. Ratios are AUSPAC ÷ Prima at Prima's peak quarter. Demand arms in MCE/HY are
rescaled per 1 % of their own realised Q1 GDP (they carry R0's scale; a linear rescale, stated).

## Controls
- C0 consumption_pct R0: dump -0.2651 vs class table -0.2651 -> PASS
- C0 consumption_pct MCE: dump -0.3047 vs class table -0.3047 -> PASS
- C0 consumption_pct HY: dump -0.2722 vs class table -0.2722 -> PASS
- C0 cpi_inflation_yy_pp R0: dump -0.0972 vs class table -0.0972 -> PASS
- C0 cpi_inflation_yy_pp MCE: dump -0.1003 vs class table -0.1003 -> PASS
- C0 cpi_inflation_yy_pp HY: dump -0.1005 vs class table -0.1005 -> PASS
- C1 prima_dem_cons_1gdp R0: GDP Q1 +1.0013 % -> PASS
- C1 prima_dem_cons_1gdp MCE: GDP Q1 +1.0036 % (reported; rescaled below)
- C1 prima_dem_cons_1gdp HY: GDP Q1 +1.0005 % (reported; rescaled below)
- C1 prima_dem_hous_1gdp R0: GDP Q1 +1.0041 % -> PASS
- C1 prima_dem_hous_1gdp MCE: GDP Q1 +1.0169 % (reported; rescaled below)
- C1 prima_dem_hous_1gdp HY: GDP Q1 +1.0032 % (reported; rescaled below)
- C1 prima_dem_exp_1gdp R0: GDP Q1 +1.0026 % -> PASS
- C1 prima_dem_exp_1gdp MCE: GDP Q1 +1.0053 % (reported; rescaled below)
- C1 prima_dem_exp_1gdp HY: GDP Q1 +1.0029 % (reported; rescaled below)
- C2 prima_pop_1pct R0: max|pop - 1| 2.1e-14 -> PASS
- C2 prima_pop_1pct MCE: max|pop - 1| 2.1e-14 -> PASS
- C2 prima_pop_1pct HY: max|pop - 1| 2.1e-14 -> PASS

## Exhibits

| AUSPAC arm | Prima line | regime | Prima peak | AUSPAC at that q | ratio | AUSPAC peak (Q1-20) | AUSPAC Q20 | flag | caveat |
|---|---|---|---|---|---|---|---|---|---|
| mon_100bp | inflation_cpi (baseline) | R0 | -0.300 @Q6 | -0.095 | +0.32 | -0.097 @Q7 | +0.056 | WARNING x0.3 |  |
| mon_100bp | inflation_cpi (baseline) | MCE | -0.300 @Q6 | -0.100 | +0.33 | -0.100 @Q6 | +0.044 | WARNING x0.3 |  |
| mon_100bp | inflation_cpi (baseline) | HY | -0.300 @Q6 | -0.101 | +0.34 | -0.101 @Q6 | +0.052 | WARNING x0.3 |  |
| mon_100bp | consumption (baseline) | R0 | -0.640 @Q4 | -0.142 | +0.22 | -0.265 @Q15 | -0.257 | WARNING x0.2 | Prima excludes shelter; AUSPAC includes rent |
| mon_100bp | consumption (baseline) | MCE | -0.640 @Q4 | -0.195 | +0.30 | -0.305 @Q14 | -0.286 | WARNING x0.3 | Prima excludes shelter; AUSPAC includes rent |
| mon_100bp | consumption (baseline) | HY | -0.640 @Q4 | -0.144 | +0.23 | -0.272 @Q16 | -0.266 | WARNING x0.2 | Prima excludes shelter; AUSPAC includes rent |
| prima_dem_cons_1gdp | inflation_cpi (baseline) | R0 | +0.410 @Q4 | +0.271 | +0.66 | +0.276 @Q5 | -0.017 |  | per 1 % realised Q1 GDP |
| prima_dem_cons_1gdp | inflation_cpi (baseline) | MCE | +0.410 @Q4 | +0.278 | +0.68 | +0.285 @Q5 | -0.011 |  | per 1 % realised Q1 GDP |
| prima_dem_cons_1gdp | inflation_cpi (baseline) | HY | +0.410 @Q4 | +0.260 | +0.63 | +0.263 @Q5 | -0.008 |  | per 1 % realised Q1 GDP |
| prima_dem_hous_1gdp | inflation_cpi (baseline) | R0 | +0.200 @Q4 | +0.351 | +1.75 | +0.386 @Q5 | -0.031 |  | per 1 % realised Q1 GDP |
| prima_dem_hous_1gdp | inflation_cpi (baseline) | MCE | +0.200 @Q4 | +0.378 | +1.89 | +0.424 @Q5 | -0.018 |  | per 1 % realised Q1 GDP |
| prima_dem_hous_1gdp | inflation_cpi (baseline) | HY | +0.200 @Q4 | +0.338 | +1.69 | +0.371 @Q5 | -0.017 |  | per 1 % realised Q1 GDP |
| prima_dem_exp_1gdp | inflation_cpi (baseline) | R0 | +0.115 @Q4 | +0.230 | +2.00 | +0.230 @Q4 | +0.024 |  | per 1 % realised Q1 GDP |
| prima_dem_exp_1gdp | inflation_cpi (baseline) | MCE | +0.115 @Q4 | +0.236 | +2.05 | +0.236 @Q4 | +0.018 | WARNING x2.1 | per 1 % realised Q1 GDP |
| prima_dem_exp_1gdp | inflation_cpi (baseline) | HY | +0.115 @Q4 | +0.226 | +1.96 | +0.226 @Q4 | +0.023 |  | per 1 % realised Q1 GDP |
| prima_en_2q | inflation_cpi (2q) | R0 | +0.210 @Q1 | +0.196 | +0.93 | -0.320 @Q6 | +0.004 |  | AUSPAC: imported fuel price |
| prima_en_2q | inflation_cpi (2q) | MCE | +0.210 @Q1 | +0.196 | +0.93 | -0.317 @Q6 | +0.002 |  | AUSPAC: imported fuel price |
| prima_en_2q | inflation_cpi (2q) | HY | +0.210 @Q1 | +0.196 | +0.93 | -0.319 @Q6 | +0.002 |  | AUSPAC: imported fuel price |
| prima_en_2q | other_inflation_cpi_energy (2q) | R0 | +2.450 @Q1 | +2.491 | +1.02 | -3.209 @Q6 | +0.006 |  |  |
| prima_en_2q | other_inflation_cpi_energy (2q) | MCE | +2.450 @Q1 | +2.490 | +1.02 | -3.201 @Q6 | +0.003 |  |  |
| prima_en_2q | other_inflation_cpi_energy (2q) | HY | +2.450 @Q1 | +2.490 | +1.02 | -3.205 @Q6 | +0.004 |  |  |
| prima_en_2q | other_inflation_cpi_ex_energy (2q) | R0 | +0.015 @Q2 | +0.097 | +6.50 | -0.118 @Q7 | +0.003 | WARNING x6.5 |  |
| prima_en_2q | other_inflation_cpi_ex_energy (2q) | MCE | +0.015 @Q2 | +0.096 | +6.43 | -0.114 @Q7 | +0.002 | WARNING x6.4 |  |
| prima_en_2q | other_inflation_cpi_ex_energy (2q) | HY | +0.015 @Q2 | +0.097 | +6.48 | -0.117 @Q7 | +0.002 | WARNING x6.5 |  |
| prima_en_8q | inflation_cpi (8q) | R0 | +0.320 @Q4 | +0.355 | +1.11 | -0.392 @Q12 | +0.030 |  | AUSPAC: imported fuel price |
| prima_en_8q | inflation_cpi (8q) | MCE | +0.320 @Q4 | +0.351 | +1.10 | -0.385 @Q12 | +0.029 |  | AUSPAC: imported fuel price |
| prima_en_8q | inflation_cpi (8q) | HY | +0.320 @Q4 | +0.353 | +1.10 | -0.385 @Q12 | +0.027 |  | AUSPAC: imported fuel price |
| prima_en_8q | other_inflation_cpi_energy (8q) | R0 | +2.450 @Q4 | +3.240 | +1.32 | -3.337 @Q11 | +0.052 |  |  |
| prima_en_8q | other_inflation_cpi_energy (8q) | MCE | +2.450 @Q4 | +3.232 | +1.32 | -3.324 @Q11 | +0.045 |  |  |
| prima_en_8q | other_inflation_cpi_energy (8q) | HY | +2.450 @Q4 | +3.234 | +1.32 | -3.324 @Q11 | +0.043 |  |  |
| prima_en_8q | other_inflation_cpi_ex_energy (8q) | R0 | +0.120 @Q4 | +0.138 | +1.15 | -0.172 @Q12 | +0.029 |  |  |
| prima_en_8q | other_inflation_cpi_ex_energy (8q) | MCE | +0.120 @Q4 | +0.134 | +1.12 | -0.165 @Q12 | +0.028 |  |  |
| prima_en_8q | other_inflation_cpi_ex_energy (8q) | HY | +0.120 @Q4 | +0.136 | +1.13 | -0.165 @Q12 | +0.026 |  |  |
| prima_pop_1pct | other_rent_inflation (rental) | R0 | +1.150 @Q4 | -0.030 | -0.03 | -0.048 @Q6 | +0.009 | WARNING sign | AUSPAC: the one CPI rent component |
| prima_pop_1pct | other_rent_inflation (rental) | MCE | +1.150 @Q4 | -0.021 | -0.02 | -0.029 @Q5 | +0.004 | WARNING sign | AUSPAC: the one CPI rent component |
| prima_pop_1pct | other_rent_inflation (rental) | HY | +1.150 @Q4 | -0.029 | -0.03 | -0.046 @Q6 | +0.007 | WARNING sign | AUSPAC: the one CPI rent component |
| prima_pop_1pct | house_prices (baseline) | R0 | +0.420 @Q20 | -0.060 | -0.14 | +2.505 @Q5 | -0.060 | WARNING sign | AUSPAC: real house-price gap |
| prima_pop_1pct | house_prices (baseline) | MCE | +0.420 @Q20 | -0.061 | -0.15 | +2.363 @Q5 | -0.061 | WARNING sign | AUSPAC: real house-price gap |
| prima_pop_1pct | house_prices (baseline) | HY | +0.420 @Q20 | -0.059 | -0.14 | +2.505 @Q5 | -0.059 | WARNING sign | AUSPAC: real house-price gap |
| prima_pop_1pct | other_housing_stock_per_person (rental) | R0 | -0.990 @Q1 | -0.989 | +1.00 | -0.989 @Q1 | -0.686 |  | AUSPAC: the TOTAL stock |
| prima_pop_1pct | other_housing_stock_per_person (rental) | MCE | -0.990 @Q1 | -0.989 | +1.00 | -0.989 @Q1 | -0.705 |  | AUSPAC: the TOTAL stock |
| prima_pop_1pct | other_housing_stock_per_person (rental) | HY | -0.990 @Q1 | -0.989 | +1.00 | -0.989 @Q1 | -0.686 |  | AUSPAC: the TOTAL stock |
| prima_pop_1pct | other_housing_investment_per_person (rental) | R0 | +8.700 @Q10 | +0.682 | +0.08 | +1.901 @Q6 | -0.126 | WARNING x0.1 | AUSPAC: TOTAL dwelling investment |
| prima_pop_1pct | other_housing_investment_per_person (rental) | MCE | +8.700 @Q10 | +0.530 | +0.06 | +1.687 @Q6 | -0.205 | WARNING x0.1 | AUSPAC: TOTAL dwelling investment |
| prima_pop_1pct | other_housing_investment_per_person (rental) | HY | +8.700 @Q10 | +0.682 | +0.08 | +1.907 @Q6 | -0.128 | WARNING x0.1 | AUSPAC: TOTAL dwelling investment |
| prima_pop_1pct | inflation_cpi (baseline) | R0 | +0.150 @Q5 | -0.137 | -0.91 | +0.155 @Q10 | -0.009 | WARNING sign |  |
| prima_pop_1pct | inflation_cpi (baseline) | MCE | +0.150 @Q5 | -0.097 | -0.65 | +0.112 @Q9 | -0.001 | WARNING sign |  |
| prima_pop_1pct | inflation_cpi (baseline) | HY | +0.150 @Q5 | -0.122 | -0.81 | +0.154 @Q10 | -0.015 | WARNING sign |  |

22 WARNING cell(s).

## AUSPAC paths, Q1..Q20 (the two named outputs and the rest)

**mon_100bp R0**
    inflation_cpi                          -0.000 -0.012 -0.056 -0.095 -0.090 -0.052 -0.001 +0.062 +0.056   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 -0.000 -0.002 -0.008 -0.016 -0.022 -0.022 -0.009 +0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.001 -0.055 -0.148 -0.142 -0.057 +0.015 +0.067 +0.089 +0.053   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.000 -0.009 -0.049 -0.091 -0.092 -0.057 -0.006 +0.059 +0.056   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -0.019 -0.064 -0.142 -0.198 -0.233 -0.251 -0.260 -0.265 -0.257   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.206 -0.695 -0.956 -0.957 -0.826 -0.683 -0.530 -0.489   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.000 -0.000 -0.007 -0.021 -0.039 -0.056 -0.069 -0.085 -0.094   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.002 -0.022 -0.365 -0.683 -0.772 -0.689 -0.546 -0.338 -0.255   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    -0.008 -0.043 -0.159 -0.244 -0.268 -0.251 -0.221 -0.173 -0.144   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +1.000 +0.920 +0.766 +0.624 +0.501 +0.403 +0.333 +0.248 +0.195   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**mon_100bp MCE**
    inflation_cpi                          -0.012 -0.032 -0.083 -0.100 -0.079 -0.033 +0.016 +0.058 +0.044   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 -0.001 -0.006 -0.015 -0.023 -0.025 -0.021 -0.005 +0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.058 -0.114 -0.189 -0.106 -0.027 +0.037 +0.075 +0.075 +0.043   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.008 -0.026 -0.075 -0.100 -0.083 -0.038 +0.012 +0.057 +0.044   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -0.055 -0.109 -0.195 -0.249 -0.278 -0.293 -0.302 -0.303 -0.286   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           -0.010 -0.235 -0.763 -1.023 -0.984 -0.796 -0.605 -0.426 -0.415   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.000 -0.001 -0.008 -0.023 -0.040 -0.053 -0.062 -0.067 -0.067   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.015 -0.041 -0.381 -0.665 -0.694 -0.543 -0.347 -0.109 -0.065   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    -0.030 -0.077 -0.181 -0.239 -0.242 -0.218 -0.192 -0.157 -0.135   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +1.000 +0.913 +0.742 +0.588 +0.465 +0.375 +0.314 +0.235 +0.180   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**mon_100bp HY**
    inflation_cpi                          -0.011 -0.029 -0.078 -0.101 -0.087 -0.045 +0.005 +0.060 +0.052   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 -0.000 -0.004 -0.011 -0.019 -0.024 -0.023 -0.009 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.057 -0.113 -0.188 -0.111 -0.038 +0.025 +0.069 +0.081 +0.050   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.007 -0.023 -0.070 -0.100 -0.091 -0.050 +0.001 +0.058 +0.052   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -0.019 -0.064 -0.144 -0.202 -0.238 -0.257 -0.266 -0.272 -0.266   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.206 -0.696 -0.952 -0.947 -0.814 -0.673 -0.525 -0.484   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.000 -0.000 -0.007 -0.022 -0.040 -0.056 -0.069 -0.085 -0.094   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.003 -0.026 -0.373 -0.688 -0.771 -0.683 -0.541 -0.338 -0.257   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    -0.013 -0.062 -0.188 -0.267 -0.283 -0.263 -0.235 -0.194 -0.170   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +1.000 +0.916 +0.759 +0.616 +0.493 +0.398 +0.329 +0.245 +0.190   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_pop_1pct R0**
    inflation_cpi                          -0.017 -0.058 -0.144 -0.077 +0.090 +0.155 +0.103 -0.013 -0.009   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 -0.005 -0.030 -0.048 -0.028 +0.005 +0.024 +0.020 +0.009   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.031 -0.091 -0.165 -0.011 +0.165 +0.156 +0.053 -0.031 -0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.016 -0.056 -0.142 -0.082 +0.084 +0.155 +0.107 -0.011 -0.010   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -1.043 -1.222 -0.921 -0.626 -0.464 -0.392 -0.342 -0.249 -0.195   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 +0.846 +2.315 +2.359 +1.516 +0.603 +0.031 -0.176 -0.060   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.989 -0.978 -0.931 -0.863 -0.801 -0.760 -0.736 -0.711 -0.686   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.118 -0.009 +1.344 +1.901 +1.467 +0.682 +0.068 -0.262 -0.126   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.099 -0.034 +0.338 +0.647 +0.718 +0.679 +0.649 +0.688 +0.737   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 -0.086 -0.247 -0.238 -0.141 -0.060 -0.023 -0.013 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_pop_1pct MCE**
    inflation_cpi                          -0.014 -0.049 -0.112 -0.041 +0.085 +0.109 +0.055 -0.014 -0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 -0.005 -0.021 -0.029 -0.012 +0.006 +0.014 +0.009 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.023 -0.069 -0.113 +0.017 +0.130 +0.090 +0.010 -0.021 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.014 -0.048 -0.112 -0.046 +0.082 +0.110 +0.058 -0.013 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -0.961 -1.048 -0.804 -0.619 -0.529 -0.471 -0.416 -0.327 -0.270   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           -0.012 +0.801 +2.190 +2.226 +1.444 +0.590 +0.036 -0.188 -0.061   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.989 -0.976 -0.929 -0.864 -0.806 -0.768 -0.747 -0.727 -0.705   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.060 +0.109 +1.187 +1.687 +1.266 +0.530 -0.047 -0.362 -0.205   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.145 +0.065 +0.386 +0.623 +0.659 +0.628 +0.616 +0.664 +0.716   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 -0.083 -0.151 -0.109 -0.051 -0.021 -0.015 -0.018 -0.014   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_pop_1pct HY**
    inflation_cpi                          -0.015 -0.053 -0.131 -0.063 +0.098 +0.154 +0.094 -0.025 -0.015   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 -0.005 -0.029 -0.046 -0.026 +0.007 +0.026 +0.020 +0.007   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             -0.021 -0.070 -0.129 +0.005 +0.158 +0.135 +0.030 -0.044 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          -0.015 -0.052 -0.131 -0.068 +0.093 +0.155 +0.099 -0.023 -0.016   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            -1.043 -1.222 -0.920 -0.624 -0.460 -0.387 -0.337 -0.245 -0.193   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 +0.846 +2.315 +2.359 +1.512 +0.595 +0.021 -0.182 -0.059   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         -0.989 -0.978 -0.931 -0.863 -0.801 -0.760 -0.736 -0.711 -0.686   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    -0.118 -0.008 +1.348 +1.907 +1.471 +0.682 +0.063 -0.269 -0.128   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.100 -0.030 +0.353 +0.669 +0.739 +0.694 +0.657 +0.689 +0.737   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 -0.085 -0.244 -0.233 -0.134 -0.053 -0.018 -0.013 -0.012   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_2q R0**
    inflation_cpi                          +0.196 +0.311 +0.044 -0.320 -0.066 -0.012 +0.006 +0.009 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.019 +0.008 -0.010 -0.010 -0.007 -0.002 -0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.491 +3.143 +0.097 -3.209 -0.156 +0.023 +0.029 +0.015 +0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.097 +0.040 -0.102 -0.059 -0.015 +0.004 +0.009 +0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.000 -0.025 -0.015 -0.004 +0.001 +0.003 +0.003 +0.002 +0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.000 -0.028 -0.050 -0.025 +0.006 +0.023 +0.018 +0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 +0.000 +0.000 -0.000 -0.001 -0.001 -0.001 -0.000 +0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 -0.000 +0.002 -0.027 -0.028 -0.006 +0.013 +0.016 +0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.005 -0.003 -0.003 -0.000 +0.004 +0.005 +0.003 +0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.035 -0.018 -0.024 -0.022 -0.017 -0.008 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_2q MCE**
    inflation_cpi                          +0.196 +0.309 +0.042 -0.317 -0.062 -0.012 +0.005 +0.010 +0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.019 +0.008 -0.010 -0.010 -0.007 -0.001 +0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.490 +3.140 +0.096 -3.201 -0.150 +0.021 +0.027 +0.014 +0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.096 +0.038 -0.100 -0.055 -0.014 +0.003 +0.010 +0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.000 -0.030 -0.012 -0.003 -0.000 +0.003 +0.004 +0.003 +0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.162 +0.305 -0.024 -0.210 -0.162 -0.052 +0.025 +0.040 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 +0.001 +0.005 +0.003 -0.001 -0.003 -0.003 -0.001 -0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 +0.088 +0.120 -0.109 -0.151 -0.075 +0.004 +0.043 +0.010   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.002 +0.008 -0.004 -0.006 +0.002 +0.008 +0.005 +0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.034 -0.019 -0.024 -0.022 -0.016 -0.006 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_2q HY**
    inflation_cpi                          +0.196 +0.310 +0.044 -0.319 -0.064 -0.010 +0.007 +0.009 +0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.019 +0.008 -0.010 -0.010 -0.007 -0.002 -0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.490 +3.141 +0.097 -3.205 -0.152 +0.025 +0.028 +0.012 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.097 +0.040 -0.102 -0.058 -0.013 +0.005 +0.008 +0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.000 -0.025 -0.016 -0.004 +0.001 +0.003 +0.003 +0.002 +0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.000 -0.028 -0.050 -0.025 +0.006 +0.022 +0.016 +0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 +0.000 +0.000 -0.000 -0.001 -0.001 -0.001 -0.000 +0.000   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 -0.000 +0.002 -0.027 -0.028 -0.005 +0.013 +0.016 +0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.005 -0.003 -0.002 +0.002 +0.006 +0.007 +0.004 +0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.034 -0.018 -0.024 -0.021 -0.016 -0.007 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_8q R0**
    inflation_cpi                          +0.196 +0.311 +0.355 +0.035 -0.031 -0.354 -0.392 +0.014 +0.030   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.026 +0.033 +0.023 +0.007 -0.019 -0.023 -0.007   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.491 +3.143 +3.240 +0.031 -0.126 -3.245 -3.313 +0.089 +0.052   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.097 +0.138 +0.035 -0.024 -0.136 -0.172 +0.009 +0.029   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.000 -0.025 -0.040 -0.044 -0.043 -0.015 +0.003 +0.010 +0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.000 -0.028 -0.078 -0.103 -0.097 -0.047 +0.071 +0.058   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 +0.000 +0.000 -0.000 -0.002 -0.003 -0.004 -0.004 -0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 -0.000 +0.002 -0.025 -0.054 -0.060 -0.049 +0.042 +0.051   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.005 -0.008 -0.010 -0.011 -0.003 +0.005 +0.015 +0.010   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.102 +0.084 +0.060 -0.030 -0.081 -0.058 -0.027   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_8q MCE**
    inflation_cpi                          +0.196 +0.309 +0.351 +0.034 -0.027 -0.348 -0.385 +0.015 +0.029   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.025 +0.033 +0.023 +0.007 -0.019 -0.021 -0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.489 +3.137 +3.232 +0.034 -0.114 -3.232 -3.301 +0.084 +0.045   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.096 +0.134 +0.034 -0.021 -0.131 -0.165 +0.010 +0.028   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.001 -0.028 -0.039 -0.042 -0.043 -0.012 +0.004 +0.015 +0.013   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.162 +0.305 +0.280 +0.070 -0.092 -0.448 -0.399 +0.063 +0.112   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 +0.001 +0.006 +0.009 +0.008 +0.004 -0.004 -0.010 -0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 +0.088 +0.208 +0.099 -0.052 -0.215 -0.331 +0.014 +0.121   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.002 +0.005 +0.001 -0.004 +0.001 +0.002 +0.025 +0.017   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.101 +0.082 +0.058 -0.032 -0.082 -0.054 -0.021   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_en_8q HY**
    inflation_cpi                          +0.195 +0.310 +0.353 +0.034 -0.029 -0.349 -0.385 +0.018 +0.027   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.007 +0.025 +0.033 +0.023 +0.007 -0.019 -0.021 -0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +2.488 +3.138 +3.234 +0.033 -0.116 -3.232 -3.301 +0.086 +0.043   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.023 +0.097 +0.136 +0.034 -0.023 -0.132 -0.165 +0.013 +0.026   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.000 -0.025 -0.040 -0.044 -0.043 -0.015 +0.003 +0.012 +0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.000 -0.028 -0.078 -0.102 -0.096 -0.046 +0.068 +0.053   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.000 -0.000 +0.000 -0.000 -0.002 -0.003 -0.004 -0.003 -0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.000 -0.000 +0.001 -0.026 -0.054 -0.058 -0.046 +0.043 +0.049   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +0.001 -0.005 -0.010 -0.013 -0.011 +0.001 +0.013 +0.025 +0.014   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.068 +0.102 +0.083 +0.059 -0.029 -0.079 -0.055 -0.024   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_cons_1gdp R0** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.038 +0.113 +0.271 +0.212 +0.005 -0.139 -0.167 -0.073 -0.017   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.003 +0.025 +0.056 +0.060 +0.037 +0.008 -0.021 -0.020   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.070 +0.175 +0.322 +0.137 -0.104 -0.186 -0.147 -0.031 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.036 +0.108 +0.267 +0.218 +0.013 -0.136 -0.169 -0.076 -0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +2.379 +2.232 +1.850 +1.439 +1.098 +0.850 +0.668 +0.404 +0.226   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.002 -0.037 -0.126 -0.217 -0.246 -0.210 -0.081 -0.023   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.006 +0.011 +0.013 +0.012 +0.008 +0.003 -0.002 -0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.217 +0.276 +0.201 +0.059 -0.077 -0.157 -0.168 -0.086 -0.029   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.001 +1.108 +0.790 +0.450 +0.252 +0.168 +0.136 +0.094 +0.054   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.027 +0.138 +0.203 +0.181 +0.119 +0.063 +0.005 -0.013   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_cons_1gdp MCE** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.037 +0.113 +0.278 +0.216 -0.010 -0.154 -0.164 -0.057 -0.011   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.005 +0.033 +0.066 +0.062 +0.032 +0.003 -0.021 -0.019   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.060 +0.161 +0.307 +0.127 -0.117 -0.179 -0.117 -0.009 -0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.035 +0.110 +0.276 +0.223 -0.002 -0.152 -0.167 -0.061 -0.012   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +2.386 +2.297 +1.924 +1.509 +1.206 +0.991 +0.813 +0.527 +0.326   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.030 +0.100 +0.206 +0.068 -0.220 -0.419 -0.432 -0.189 -0.061   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.006 +0.013 +0.018 +0.018 +0.012 +0.003 -0.008 -0.010   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.218 +0.295 +0.289 +0.166 -0.062 -0.263 -0.329 -0.156 -0.014   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.004 +1.136 +0.817 +0.463 +0.276 +0.205 +0.176 +0.131 +0.086   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.060 +0.219 +0.262 +0.205 +0.133 +0.080 +0.025 +0.007   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_cons_1gdp HY** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.037 +0.109 +0.260 +0.200 -0.004 -0.141 -0.160 -0.059 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.003 +0.025 +0.054 +0.058 +0.035 +0.006 -0.021 -0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.062 +0.159 +0.293 +0.119 -0.105 -0.171 -0.124 -0.012 -0.001   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.035 +0.105 +0.258 +0.206 +0.003 -0.139 -0.163 -0.063 -0.009   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +2.380 +2.233 +1.851 +1.438 +1.095 +0.846 +0.664 +0.400 +0.224   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.002 -0.037 -0.126 -0.213 -0.240 -0.200 -0.074 -0.024   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.006 +0.011 +0.013 +0.011 +0.007 +0.003 -0.002 -0.004   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.217 +0.275 +0.198 +0.054 -0.081 -0.158 -0.165 -0.079 -0.026   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.000 +1.105 +0.778 +0.431 +0.232 +0.152 +0.126 +0.096 +0.060   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.027 +0.136 +0.198 +0.174 +0.113 +0.058 +0.006 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_hous_1gdp R0** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.042 +0.132 +0.351 +0.334 +0.084 -0.140 -0.220 -0.115 -0.031   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.003 +0.028 +0.069 +0.086 +0.063 +0.025 -0.023 -0.026   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.077 +0.207 +0.430 +0.262 -0.061 -0.227 -0.216 -0.053 -0.014   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.039 +0.126 +0.345 +0.339 +0.095 -0.133 -0.220 -0.120 -0.033   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.077 +0.185 +0.347 +0.371 +0.343 +0.330 +0.334 +0.330 +0.299   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.216 -1.330 -2.669 -3.495 -3.610 -3.224 -2.131 -1.426   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.253 +0.534 +1.060 +1.495 +1.835 +2.102 +2.318 +2.656 +2.899   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +19.313 +22.281 +20.157 +16.777 +13.830 +11.694 +10.283 +8.530 +7.068   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.004 +1.357 +1.240 +0.878 +0.606 +0.489 +0.470 +0.476 +0.431   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.022 +0.146 +0.250 +0.251 +0.183 +0.104 +0.012 -0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_hous_1gdp MCE** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.040 +0.134 +0.378 +0.370 +0.078 -0.177 -0.246 -0.101 -0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.005 +0.040 +0.090 +0.098 +0.062 +0.017 -0.028 -0.027   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.064 +0.192 +0.434 +0.281 -0.079 -0.246 -0.203 -0.019 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.038 +0.130 +0.374 +0.376 +0.090 -0.171 -0.249 -0.107 -0.019   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.112 +0.316 +0.539 +0.527 +0.504 +0.513 +0.518 +0.475 +0.408   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.033 -0.092 -1.013 -2.406 -3.515 -3.897 -3.597 -2.285 -1.427   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.249 +0.539 +1.085 +1.534 +1.879 +2.140 +2.346 +2.663 +2.897   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +19.076 +22.042 +20.045 +16.714 +13.652 +11.347 +9.861 +8.297 +7.030   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.017 +1.463 +1.382 +0.959 +0.655 +0.535 +0.520 +0.532 +0.485   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.061 +0.275 +0.375 +0.321 +0.214 +0.122 +0.029 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_hous_1gdp HY** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.040 +0.127 +0.338 +0.318 +0.072 -0.143 -0.212 -0.096 -0.017   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.003 +0.027 +0.068 +0.083 +0.060 +0.023 -0.022 -0.023   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.067 +0.187 +0.394 +0.238 -0.064 -0.210 -0.185 -0.024 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.038 +0.122 +0.334 +0.324 +0.082 -0.138 -0.214 -0.102 -0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.077 +0.185 +0.347 +0.369 +0.339 +0.324 +0.328 +0.325 +0.298   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.216 -1.332 -2.671 -3.495 -3.605 -3.216 -2.124 -1.428   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.253 +0.535 +1.061 +1.497 +1.837 +2.103 +2.320 +2.659 +2.902   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +19.331 +22.300 +20.172 +16.787 +13.837 +11.703 +10.296 +8.548 +7.080   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.003 +1.353 +1.225 +0.854 +0.580 +0.467 +0.457 +0.480 +0.443   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.022 +0.143 +0.244 +0.243 +0.174 +0.097 +0.013 -0.011   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_exp_1gdp R0** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.045 +0.124 +0.230 +0.063 -0.155 -0.202 -0.127 +0.015 +0.024   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   +0.000 +0.003 +0.024 +0.045 +0.031 -0.001 -0.022 -0.021 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.084 +0.187 +0.242 -0.063 -0.246 -0.187 -0.060 +0.043 +0.017   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.043 +0.119 +0.229 +0.073 -0.148 -0.203 -0.132 +0.013 +0.024   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.080 +0.164 +0.167 +0.063 +0.004 +0.002 +0.011 +0.004 -0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.002 -0.034 -0.103 -0.146 -0.120 -0.051 +0.038 +0.026   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.005 +0.008 +0.006 +0.003 -0.001 -0.003 -0.004 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.217 +0.236 +0.062 -0.076 -0.142 -0.139 -0.087 +0.013 +0.022   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.003 +0.923 +0.215 -0.109 -0.141 -0.082 -0.030 -0.003 -0.009   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.026 +0.119 +0.130 +0.062 -0.005 -0.036 -0.031 -0.016   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_exp_1gdp MCE** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.045 +0.126 +0.236 +0.060 -0.170 -0.204 -0.112 +0.020 +0.018   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.005 +0.030 +0.047 +0.025 -0.008 -0.024 -0.018 -0.006   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.081 +0.185 +0.242 -0.071 -0.254 -0.171 -0.034 +0.039 +0.008   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.043 +0.121 +0.235 +0.070 -0.163 -0.206 -0.117 +0.019 +0.019   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.083 +0.207 +0.179 +0.070 +0.056 +0.069 +0.064 +0.032 +0.010   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.037 +0.113 +0.177 -0.023 -0.263 -0.314 -0.191 +0.062 +0.057   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.006 +0.010 +0.011 +0.007 +0.000 -0.005 -0.007 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.218 +0.256 +0.149 -0.002 -0.179 -0.261 -0.198 +0.035 +0.064   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.005 +0.939 +0.222 -0.105 -0.118 -0.052 -0.008 +0.008 -0.003   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.054 +0.161 +0.119 +0.026 -0.028 -0.042 -0.030 -0.016   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)

**prima_dem_exp_1gdp HY** (per 1 % realised Q1 GDP for inflation lines)
    inflation_cpi                          +0.045 +0.122 +0.226 +0.059 -0.156 -0.199 -0.121 +0.020 +0.023   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_rent_inflation                   -0.000 +0.003 +0.024 +0.044 +0.030 -0.001 -0.023 -0.021 -0.007   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_energy             +0.080 +0.180 +0.231 -0.067 -0.239 -0.174 -0.048 +0.045 +0.012   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_inflation_cpi_ex_energy          +0.042 +0.118 +0.225 +0.069 -0.149 -0.200 -0.127 +0.018 +0.024   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    consumption                            +0.080 +0.164 +0.168 +0.062 +0.003 +0.000 +0.010 +0.005 -0.007   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    house_prices                           +0.000 -0.002 -0.034 -0.103 -0.144 -0.117 -0.049 +0.038 +0.023   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_stock_per_person         +0.003 +0.005 +0.008 +0.006 +0.003 -0.001 -0.003 -0.004 -0.002   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    other_housing_investment_per_person    +0.217 +0.236 +0.061 -0.078 -0.143 -0.138 -0.084 +0.016 +0.021   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    gdp                                    +1.003 +0.924 +0.211 -0.115 -0.146 -0.084 -0.027 +0.003 -0.005   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)
    policy_rate                            +0.000 +0.026 +0.118 +0.128 +0.060 -0.006 -0.036 -0.029 -0.014   (Q1 Q2 Q4 Q6 Q8 Q10 Q12 Q16 Q20)


## Reading (hand-written 2026-10-30; mechanisms from AUSPAC's own equations, [inferred] where so marked)

All three controls pass in every regime. The dumps reproduce the class table's eps_i cells exactly. All 21 arm × regime solves
converged, with relres ≤ 3e-14. The 22 WARNING cells are comparators (R391, no band): disclosed, nothing tuned.

1. **Monetary policy (+100 bp).**
   - **CPI.** AUSPAC's CPI y/y troughs at −0.10 pp at Q6–7 in every regime, a third of Prima's −0.30 at Q6. It turns positive by Q16
     (+0.06), close to Prima's small overshoot (+0.02).
   - **Consumption.** AUSPAC's consumption is slow and persistent: −0.27 % at Q15 (R0), still −0.26 % at Q20. Prima's per-person
     consumption excluding shelter troughs at −0.64 % at Q4 and is above control by Q13.
   - **Why [inferred].** Prima's early fall comes from its lifetime-income households' real-rate response (its Chart 6). AUSPAC's
     real-rate term sits in the PAC target, reached through the error correction (speed 0.12, disclosure 37). A direct short-run
     real-rate leg would meet the load-bearing `alpha_c_r = 0` (CLAUDE.md), so this is a disclosure, not a row.
2. **Demand composition** (each shock sized to +1 % GDP at Q1). AUSPAC's CPI y/y peaks per 1 % of GDP:
   - consumption +0.28 (0.66 × Prima's +0.41);
   - housing +0.39 (1.9×);
   - exports +0.23 (2.0×).
   **The ORDER differs:** Prima has consumption > housing > exports; AUSPAC has housing > consumption > exports in all three regimes.
   Prima's ordering comes from sectoral marginal costs and demand-sensitive markups in household-facing sectors (its §3.2), which
   AUSPAC's one-sector price host does not carry [stated, by absence].
3. **Energy duration (Chart 2).** The headline and energy-CPI lines track Prima within ×1.0–1.3. CPI excluding energy is the
   difference. Prima: +0.015 pp for a 2-quarter shock against +0.12 for 8 quarters, 8× by expected duration. AUSPAC: +0.096 against
   +0.134, 1.4×, **in MCE as in R0**. AUSPAC's pass-through into core is mostly the current cost (the energy legs of the consumption
   deflator, R381; the import-price term). Expected persistence barely matters even under model-consistent expectations.
   [inferred from the near-equal Q2 values in both regimes]
4. **Population +1 % (Chart 7)** — the CONTROL for BC2.
   - **Rents:** AUSPAC's rent inflation does not rise (−0.03 to −0.05 pp at Q4–6), against Prima's +1.15 pp. The rent law
     `AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res` has no population term [stated, consumption_joint.mod:2742].
   - **House prices:** they DO read persons per dwelling (`AU_HD_GAP(−1)*au_alpha_ph_hd`, :2529) and jump +2.3 % by Q4, 7× Prima's
     +0.32, then fall back to −0.06 % by Q20 while Prima's keep rising to +0.42.
   - **Dwelling investment per person** peaks +1.9 % at Q6 (total; Prima's RENTAL investment +8.7 %).
   - **Stock:** the stock per person recovers from −0.99 % to −0.69 % by Q20 (Prima rental −0.32, owner-occupied −0.90).
   - **Per-person consumption** falls −1.0 % on impact (aggregate consumption does not jump with population).
   - **Headline CPI** falls first (−0.14 pp at Q4) and then rises (+0.16 at Q10), against Prima's +0.15 at Q5.
