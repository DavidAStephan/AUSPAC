#### item 1: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| N null control (in-run) | `au_binv_k=0.750` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 1a au_pq_ygap_sr x0.5 | `au_pq_ygap_sr=0.0771869639794168` | -0.336 @Q11 (-4%) (in) | -0.304 @Q14 (-14%) (OUT) | -1.383 @Q15 (-3%) (in) | -0.111 @Q11 (+43%) (in) | +0.118 @Q10 (+2%) (in) | -0.871 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 1b au_pq_ygap_sr x2 | `au_pq_ygap_sr=0.3087478559176672` | -0.302 @Q9 (+7%) (in) | -0.215 @Q11 (+20%) (in) | -1.277 @Q14 (+5%) (in) | -0.351 @Q10 (-79%) (OUT) | +0.110 @Q10 (-5%) (in) | -0.862 @Q5 (+1%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 1c au_pq_ygap_sr 0.09 undivided | `au_pq_ygap_sr=0.09` | -0.333 @Q10 (-3%) (in) | -0.298 @Q14 (-11%) (in) | -1.376 @Q15 (-2%) (in) | -0.126 @Q11 (+36%) (in) | +0.118 @Q10 (+2%) (in) | -0.870 @Q6 (-0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 2: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 2a rho 0.9435, LR gains kept | `au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826,au_taylor_u_r=-0.01928458` | -0.367 @Q12 (-14%) (in) | -0.317 @Q15 (-18%) (OUT) | -1.627 @Q17 (-21%) (in) | -0.220 @Q11 (-12%) (OUT) | +0.127 @Q10 (+10%) (in) | -0.948 @Q6 (-9%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2b rho 0.9615, LR gains kept | `au_taylor_rho=0.9615,au_taylor_pi_r=0.039241704823892866,au_taylor_u_r=-0.01314082` | -0.419 @Q14 (-30%) (in) | -0.377 @Q19 (-41%) (OUT) | -1.959 @Q20 (-46%) (in) | -0.245 @Q12 (-25%) (OUT) | +0.138 @Q11 (+19%) (OUT) | -1.029 @Q7 (-19%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2c rho 0.9600 (block report), LR gains kept | `au_taylor_rho=0.96,au_taylor_pi_r=0.04077060241443415,au_taylor_u_r=-0.0136528` | -0.414 @Q14 (-28%) (in) | -0.371 @Q18 (-38%) (OUT) | -1.925 @Q19 (-43%) (in) | -0.243 @Q12 (-24%) (OUT) | +0.137 @Q11 (+18%) (OUT) | -1.021 @Q7 (-18%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2d rho 0.9600 as estimated (pi_r 0.040731, u_r held) | `au_taylor_rho=0.96,au_taylor_pi_r=0.040731,au_taylor_u_r=-0.0273056` | -0.405 @Q13 (-25%) (in) | -0.357 @Q17 (-33%) (OUT) | -1.847 @Q18 (-37%) (in) | -0.240 @Q12 (-22%) (OUT) | +0.136 @Q11 (+17%) (OUT) | -1.015 @Q7 (-17%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 3: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 3 au_ecm_pac_pq 0.025 (native) | `au_ecm_pac_pq=0.025` | -0.322 @Q10 (+0%) (in) | -0.262 @Q12 (+2%) (in) | -1.337 @Q15 (+1%) (in) | -0.219 @Q12 (-12%) (OUT) | +0.115 @Q10 (-0%) (in) | -0.866 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 4: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 4a au_binv_k 0.36 | `au_binv_k=0.36` | -0.301 @Q10 (+7%) (in) | -0.260 @Q13 (+3%) (in) | -1.039 @Q14 (+23%) (in) | -0.187 @Q11 (+5%) (OUT) | +0.110 @Q10 (-5%) (OUT) | -0.867 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 4b au_binv_k 0.71 | `au_binv_k=0.71` | -0.321 @Q10 (+1%) (in) | -0.267 @Q13 (+0%) (in) | -1.313 @Q15 (+2%) (in) | -0.195 @Q11 (+0%) (OUT) | +0.115 @Q10 (-0%) (in) | -0.866 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 4c au_binv_k 0.83 | `au_binv_k=0.83` | -0.328 @Q10 (-1%) (in) | -0.270 @Q13 (-1%) (in) | -1.407 @Q15 (-5%) (in) | -0.198 @Q11 (-1%) (OUT) | +0.117 @Q10 (+1%) (in) | -0.866 @Q6 (+0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 5: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 5 hh stock propensities x2 | `au_hh_gn=0.019,au_hh_gi=0.019,au_hh_gh=0.019` | -0.357 @Q10 (-11%) (in) | -0.357 @Q13 (-33%) (OUT) | -1.358 @Q15 (-1%) (in) | -0.214 @Q11 (-9%) (OUT) | +0.127 @Q10 (+10%) (in) | -0.866 @Q6 (+0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 6: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 6 au_binv_df halved | `au_binv_df=0.3881` | -0.319 @Q10 (+1%) (in) | -0.266 @Q13 (+1%) (in) | -1.323 @Q15 (+2%) (in) | -0.194 @Q11 (+1%) (OUT) | +0.114 @Q10 (-1%) (in) | -0.867 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 7: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 7a S_BAR slow commodity part off | `au_pcib_theta=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7b mining inv. direct commodity response off | `DEV_PATCH=patches/sens_7b_mining_strip.py` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7c S_BAR immediate commodity part off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py (DEV_SET au_binv_k=0.75, a no-op)` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7d S_BAR both commodity parts off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py + au_pcib_theta=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 7: eps_tot_perm (+10 % permanent commodity price), R0 extrema over T=200

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | policy_rate_ann_pp | exports_pct | imports_pct | unemployment_rate_pp | real_exchange_rate_pct | dwelling_investment_pct |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | +0.514 @Q90 (OUT) | +1.015 @Q117 (in) | +2.419 @Q36 (in) | -0.208 @Q11 (OUT) | -0.169 @Q18 (OUT) | +1.092 @Q80  | +2.559 @Q117  | +0.097 @Q10  | -4.011 @Q126 (OUT) | +0.221 @Q21  |
| 7a S_BAR slow commodity part off | `au_pcib_theta=0` | +0.802 @Q90 (+56%) (OUT) | +1.013 @Q118 (-0%) (in) | +2.649 @Q35 (+10%) (in) | +0.163 @Q2 (+178%) (OUT) | +0.199 @Q122 (+218%) (in) | +1.917 @Q87 (+76%)  | +2.171 @Q116 (-15%)  | -0.083 @Q141 (-185%)  | -2.450 @Q126 (+39%) (OUT) | -0.157 @Q65 (-171%)  |
| 7b mining inv. direct commodity response off | `DEV_PATCH=patches/sens_7b_mining_strip.py` | -0.359 @Q10 (-170%) (OUT) | +0.656 @Q124 (-35%) (in) | +0.631 @Q48 (-74%) (in) | -0.290 @Q11 (-39%) (OUT) | -0.279 @Q20 (-65%) (OUT) | -0.805 @Q160 (-174%)  | +1.647 @Q125 (-36%)  | +0.148 @Q10 (+52%)  | -3.709 @Q128 (+8%) (OUT) | +0.350 @Q22 (+58%)  |
| 7c S_BAR immediate commodity part off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py (DEV_SET au_binv_k=0.75, a no-op)` | +0.766 @Q87 (+49%) (OUT) | +0.965 @Q119 (-5%) (in) | +2.376 @Q34 (-2%) (in) | +0.292 @Q4 (+240%) (OUT) | +0.203 @Q125 (+220%) (in) | +1.889 @Q80 (+73%)  | +1.991 @Q124 (-22%)  | -0.085 @Q139 (-187%)  | -2.171 @Q132 (+46%) (OUT) | -0.143 @Q12 (-165%)  |
| 7d S_BAR both commodity parts off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py + au_pcib_theta=0` | +1.059 @Q87 (+106%) (OUT) | +0.975 @Q121 (-4%) (in) | +2.616 @Q34 (+8%) (in) | +0.314 @Q4 (+251%) (OUT) | +0.395 @Q132 (+334%) (in) | +2.713 @Q87 (+148%)  | +1.613 @Q127 (-37%)  | -0.167 @Q160 (-272%)  | -0.616 @Q135 (+85%) (OUT) | -0.282 @Q48 (-227%)  |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [0.33, 0.35]; consumption_pct [0.24, NA]; business_investment_pct [0.37, 3.0]; cpi_inflation_yy_pp [0.01, 0.1]; policy_rate_ann_pp [0.12, NA]; exports_pct none; imports_pct none; unemployment_rate_pp none; real_exchange_rate_pct [-1.5, -1.0]; dwelling_investment_pct none

#### item 8: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 8a oil + fuel decoupled from PCOM step | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py (DEV_SET au_binv_k=0.75, a no-op)` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 8b 8a + foreign manuf. price link off | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py + au_beta_pcmf_com=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 8: eps_tot_perm (+10 % permanent commodity price), R0 extrema over T=200

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | policy_rate_ann_pp | exports_pct | imports_pct | unemployment_rate_pp | real_exchange_rate_pct | dwelling_investment_pct |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | +0.514 @Q90 (OUT) | +1.015 @Q117 (in) | +2.419 @Q36 (in) | -0.208 @Q11 (OUT) | -0.169 @Q18 (OUT) | +1.092 @Q80  | +2.559 @Q117  | +0.097 @Q10  | -4.011 @Q126 (OUT) | +0.221 @Q21  |
| 8a oil + fuel decoupled from PCOM step | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py (DEV_SET au_binv_k=0.75, a no-op)` | +0.568 @Q92 (+11%) (OUT) | +1.224 @Q119 (+21%) (in) | +2.504 @Q35 (+4%) (in) | -0.212 @Q11 (-2%) (OUT) | -0.193 @Q17 (-14%) (OUT) | +1.082 @Q79 (-1%)  | +2.855 @Q122 (+12%)  | +0.097 @Q10 (-0%)  | -4.030 @Q125 (-0%) (OUT) | +0.245 @Q20 (+11%)  |
| 8b 8a + foreign manuf. price link off | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py + au_beta_pcmf_com=0` | +0.568 @Q92 (+11%) (OUT) | +1.224 @Q119 (+21%) (in) | +2.504 @Q35 (+4%) (in) | -0.212 @Q11 (-2%) (OUT) | -0.193 @Q17 (-14%) (OUT) | +1.082 @Q79 (-1%)  | +2.855 @Q122 (+12%)  | +0.097 @Q10 (-0%)  | -4.030 @Q125 (-0%) (OUT) | +0.245 @Q20 (+11%)  |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [0.33, 0.35]; consumption_pct [0.24, NA]; business_investment_pct [0.37, 3.0]; cpi_inflation_yy_pp [0.01, 0.1]; policy_rate_ann_pp [0.12, NA]; exports_pct none; imports_pct none; unemployment_rate_pp none; real_exchange_rate_pct [-1.5, -1.0]; dwelling_investment_pct none


**eps_tot_perm gdp_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.017 | -0.125 | -0.230 | -0.203 | -0.043 | +0.257 | +0.508 |
| null N | +0.017 | -0.125 | -0.230 | -0.203 | -0.043 | +0.257 | +0.508 |
| 7a slow off | +0.019 | -0.101 | -0.157 | -0.090 | +0.118 | +0.491 | +0.795 |
| 7b mining off | -0.030 | -0.222 | -0.347 | -0.353 | -0.286 | -0.213 | -0.116 |
| 7c immediate off | +0.060 | +0.098 | +0.081 | +0.092 | +0.207 | +0.525 | +0.763 |
| 7d both off | +0.062 | +0.122 | +0.154 | +0.205 | +0.368 | +0.761 | +1.055 |
| 8a oil+fuel | +0.017 | -0.123 | -0.224 | -0.190 | -0.021 | +0.294 | +0.560 |
| 8b 8a+manuf | +0.017 | -0.123 | -0.224 | -0.190 | -0.021 | +0.294 | +0.560 |

**eps_tot_perm business_investment_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.445 | +0.814 | +1.111 | +1.400 | +1.971 | +2.399 | +1.627 |
| null N | +0.445 | +0.814 | +1.111 | +1.400 | +1.971 | +2.399 | +1.627 |
| 7a slow off | +0.452 | +0.856 | +1.214 | +1.564 | +2.201 | +2.623 | +1.696 |
| 7b mining off | -0.020 | -0.078 | -0.130 | -0.087 | +0.217 | +0.620 | +0.565 |
| 7c immediate off | +0.594 | +1.080 | +1.457 | +1.734 | +2.118 | +2.338 | +1.461 |
| 7d both off | +0.601 | +1.122 | +1.561 | +1.899 | +2.353 | +2.571 | +1.534 |
| 8a oil+fuel | +0.445 | +0.839 | +1.165 | +1.477 | +2.066 | +2.481 | +1.713 |
| 8b 8a+manuf | +0.445 | +0.839 | +1.165 | +1.477 | +2.066 | +2.481 | +1.713 |

**eps_tot_perm consumption_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.001 | -0.017 | -0.050 | -0.042 | +0.086 | +0.401 | +0.901 |
| null N | +0.001 | -0.017 | -0.050 | -0.042 | +0.086 | +0.401 | +0.901 |
| 7a slow off | +0.001 | -0.016 | -0.038 | -0.018 | +0.122 | +0.439 | +0.905 |
| 7b mining off | -0.002 | -0.046 | -0.097 | -0.098 | +0.015 | +0.273 | +0.591 |
| 7c immediate off | +0.004 | +0.006 | +0.022 | +0.036 | +0.131 | +0.420 | +0.848 |
| 7d both off | +0.005 | +0.008 | +0.034 | +0.061 | +0.167 | +0.461 | +0.861 |
| 8a oil+fuel | +0.001 | +0.013 | -0.012 | +0.011 | +0.171 | +0.546 | +1.096 |
| 8b 8a+manuf | +0.001 | +0.013 | -0.012 | +0.011 | +0.171 | +0.546 | +1.096 |

**eps_tot_perm exports_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -0.145 | -0.284 | -0.394 | -0.399 | -0.213 | +0.501 | +1.092 |
| null N | -0.145 | -0.284 | -0.394 | -0.399 | -0.213 | +0.501 | +1.092 |
| 7a slow off | -0.139 | -0.253 | -0.318 | -0.275 | +0.010 | +0.974 | +1.903 |
| 7b mining off | -0.137 | -0.265 | -0.397 | -0.485 | -0.596 | -0.740 | -0.786 |
| 7c immediate off | -0.017 | -0.059 | -0.081 | -0.027 | +0.249 | +1.158 | +1.889 |
| 7d both off | -0.011 | -0.028 | -0.005 | +0.097 | +0.473 | +1.631 | +2.698 |
| 8a oil+fuel | -0.146 | -0.281 | -0.386 | -0.389 | -0.204 | +0.504 | +1.082 |
| 8b 8a+manuf | -0.146 | -0.281 | -0.386 | -0.389 | -0.204 | +0.504 | +1.082 |

**eps_tot_perm real_exchange_rate_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -2.248 | -2.561 | -2.830 | -2.971 | -3.175 | -3.690 | -3.969 |
| null N | -2.248 | -2.561 | -2.830 | -2.971 | -3.175 | -3.690 | -3.969 |
| 7a slow off | -2.144 | -2.181 | -2.160 | -2.092 | -2.042 | -2.272 | -2.423 |
| 7b mining off | -2.248 | -2.554 | -2.788 | -2.884 | -3.020 | -3.448 | -3.676 |
| 7c immediate off | -0.100 | -0.449 | -0.805 | -1.066 | -1.396 | -1.862 | -2.125 |
| 7d both off | +0.004 | -0.069 | -0.136 | -0.187 | -0.263 | -0.446 | -0.583 |
| 8a oil+fuel | -2.252 | -2.501 | -2.749 | -2.898 | -3.134 | -3.689 | -3.986 |
| 8b 8a+manuf | -2.252 | -2.501 | -2.749 | -2.898 | -3.134 | -3.689 | -3.986 |

**eps_tot_perm cpi_inflation_yy_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 | -0.023 | +0.005 |
| null N | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 | -0.023 | +0.005 |
| 7a slow off | +0.145 | +0.133 | -0.123 | -0.120 | +0.008 | +0.072 | +0.087 |
| 7b mining off | +0.139 | +0.069 | -0.257 | -0.287 | -0.176 | -0.103 | -0.077 |
| 7c immediate off | +0.212 | +0.292 | +0.055 | +0.029 | +0.020 | +0.068 | +0.085 |
| 7d both off | +0.216 | +0.314 | +0.109 | +0.116 | +0.129 | +0.164 | +0.169 |
| 8a oil+fuel | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 | -0.020 | +0.010 |
| 8b 8a+manuf | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 | -0.020 | +0.010 |

**eps_tot_perm cpi_inflation_qtr_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.142 | -0.028 | -0.051 | -0.049 | -0.020 | -0.006 | +0.001 |
| null N | +0.142 | -0.028 | -0.051 | -0.049 | -0.020 | -0.006 | +0.001 |
| 7a slow off | +0.145 | -0.020 | -0.034 | -0.025 | +0.007 | +0.018 | +0.022 |
| 7b mining off | +0.139 | -0.044 | -0.072 | -0.069 | -0.039 | -0.026 | -0.019 |
| 7c immediate off | +0.212 | +0.015 | +0.012 | +0.005 | +0.006 | +0.017 | +0.021 |
| 7d both off | +0.216 | +0.023 | +0.029 | +0.029 | +0.034 | +0.041 | +0.042 |
| 8a oil+fuel | -0.070 | -0.029 | -0.052 | -0.050 | -0.020 | -0.005 | +0.003 |
| 8b 8a+manuf | -0.070 | -0.029 | -0.052 | -0.050 | -0.020 | -0.005 | +0.003 |

**eps_tot_perm unemployment_rate_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -0.007 | +0.011 | +0.088 | +0.087 | +0.019 | +0.009 | -0.002 |
| null N | -0.007 | +0.011 | +0.088 | +0.087 | +0.019 | +0.009 | -0.002 |
| 7a slow off | -0.007 | +0.006 | +0.063 | +0.044 | -0.033 | -0.056 | -0.077 |
| 7b mining off | +0.003 | +0.053 | +0.140 | +0.136 | +0.078 | +0.081 | +0.078 |
| 7c immediate off | -0.012 | -0.047 | -0.044 | -0.027 | -0.043 | -0.068 | -0.080 |
| 7d both off | -0.012 | -0.053 | -0.069 | -0.069 | -0.095 | -0.133 | -0.157 |
| 8a oil+fuel | -0.007 | +0.011 | +0.089 | +0.086 | +0.017 | +0.005 | -0.006 |
| 8b 8a+manuf | -0.007 | +0.011 | +0.089 | +0.086 | +0.017 | +0.005 | -0.006 |

**eps_tot_perm policy_rate_ann_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.000 | +0.040 | -0.034 | -0.121 | -0.165 | -0.066 | -0.002 |
| null N | +0.000 | +0.040 | -0.034 | -0.121 | -0.165 | -0.066 | -0.002 |
| 7a slow off | +0.000 | +0.044 | -0.013 | -0.070 | -0.053 | +0.102 | +0.185 |
| 7b mining off | +0.000 | +0.025 | -0.085 | -0.201 | -0.279 | -0.228 | -0.191 |
| 7c immediate off | +0.000 | +0.086 | +0.098 | +0.094 | +0.077 | +0.133 | +0.188 |
| 7d both off | +0.000 | +0.091 | +0.120 | +0.146 | +0.189 | +0.302 | +0.377 |
| 8a oil+fuel | +0.000 | -0.033 | -0.088 | -0.161 | -0.183 | -0.064 | +0.009 |
| 8b 8a+manuf | +0.000 | -0.033 | -0.088 | -0.161 | -0.183 | -0.064 | +0.009 |
