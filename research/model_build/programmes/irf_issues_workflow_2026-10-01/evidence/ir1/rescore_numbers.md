# IR1.7 re-score numbers (tools/rescore_ir1.py)

L169A: `/Users/davidstephan/Documents/AUSPAC/research/comparators/comparator_overlays_2026-09-29/asis_L169A/auspac_ddform_L169A_asis.csv`  
IR1: `/Users/davidstephan/Documents/AUSPAC/research/comparators/comparator_overlays_2026-09-29/auspac_ddform.csv`

Cells: `L169A | IR1`. Conventions: real = the arm as named; neer = full-horizon nominal pin (R161 b); neerw = window pin (R161 a).

| finding | statistic | arm | variable | R0 | HY | MCE |
|---|---|---|---|---|---|---|
| M1 | CPI y/y positive lobe after year 1 | prod_1pct_sustained_fxfix | inflation_cpi [pct_yoy_pp] | +0.137@7 \| +0.209@7 | +0.141@7 \| +0.215@7 | +0.111@6 \| +0.169@6 |
| M1 | CPI y/y positive lobe after year 1 | prod_1pct_sustained_fxfix_neer | inflation_cpi [pct_yoy_pp] | +0.148@7 \| +0.224@7 | +0.151@7 \| +0.230@7 | +0.118@6 \| +0.179@6 |
| M1 | CPI y/y positive lobe after year 1 | prod_1pct_sustained_fxfix_neerw | inflation_cpi [pct_yoy_pp] | - \| +0.223@7 | - \| +0.229@7 | - \| +0.178@6 |
| M1 | CPI y/y first lobe | prod_1pct_sustained_fxfix | inflation_cpi [pct_yoy_pp] | -0.146@2 \| -0.221@2 | -0.146@2 \| -0.222@2 | -0.103@1 \| -0.156@1 |
| M1 | CPI y/y first lobe | prod_1pct_sustained_fxfix_neer | inflation_cpi [pct_yoy_pp] | -0.143@2 \| -0.216@2 | -0.143@2 \| -0.217@2 | -0.102@1 \| -0.155@1 |
| M1 | CPI y/y first lobe | prod_1pct_sustained_fxfix_neerw | inflation_cpi [pct_yoy_pp] | - \| -0.217@2 | - \| -0.218@2 | - \| -0.155@1 |
| M1 | GDP-deflator y/y max h<=8 | prod_1pct_sustained_fxfix | inflation_gdp_deflator [pct_yoy_pp] | +0.097@7 \| +0.147@7 | +0.099@7 \| +0.150@7 | +0.116@4 \| +0.176@4 |
| M1 | GDP-deflator y/y max h<=8 | prod_1pct_sustained_fxfix_neer | inflation_gdp_deflator [pct_yoy_pp] | +0.106@7 \| +0.161@7 | +0.108@7 \| +0.163@7 | +0.121@4 \| +0.184@4 |
| M1 | GDP-deflator y/y max h<=8 | prod_1pct_sustained_fxfix_neerw | inflation_gdp_deflator [pct_yoy_pp] | - \| +0.159@7 | - \| +0.162@7 | - \| +0.184@4 |
| M1 | potential at impact (C3 sizing) | prod_1pct_sustained_fxfix | potential_output [pct_dev_level] | +0.659@0 \| +0.999@0 | +0.659@0 \| +0.999@0 | +0.660@0 \| +1.000@0 |
| M1 | potential at impact (C3 sizing) | prod_1pct_sustained_fxfix_neer | potential_output [pct_dev_level] | +0.659@0 \| +0.999@0 | +0.659@0 \| +0.999@0 | +0.660@0 \| +1.000@0 |
| M1 | potential at impact (C3 sizing) | prod_1pct_sustained_fxfix_neerw | potential_output [pct_dev_level] | - \| +0.999@0 | - \| +0.999@0 | - \| +1.000@0 |
| M1 | FR-BDF 5.2.7 arm CPI y/y max h 6..16 | prod_1pct_phased_ruleoff | inflation_cpi [pct_yoy_pp] | +0.037@11 \| +0.037@11 | +0.037@11 \| +0.037@11 | +0.038@9 \| +0.038@9 |
| M1 | FR-BDF 5.2.7 arm CPI y/y max h 6..16 | prod_1pct_phased_ruleoff_neer | inflation_cpi [pct_yoy_pp] | +0.042@11 \| +0.042@11 | +0.042@11 \| +0.042@11 | +0.039@9 \| +0.039@9 |
| M1 | FR-BDF 5.2.7 arm CPI y/y max h 6..16 | prod_1pct_phased_ruleoff_neerw | inflation_cpi [pct_yoy_pp] | - \| +0.043@11 | - \| +0.043@11 | - \| +0.040@9 |
| M2 | CPI y/y overshoot h 12..30 | mon_100bp | inflation_cpi [pct_yoy_pp] | +0.156@20 \| +0.156@20 | +0.177@20 \| +0.177@20 | +0.107@17 \| +0.107@17 |
| M2 | price level @30 | mon_100bp | price_level [pct_dev_level] | +0.091@30 \| +0.091@30 | +0.083@30 \| +0.083@30 | +0.035@30 \| +0.035@30 |
| M2 | unemployment second lobe h 16..30 | mon_100bp | unemployment_rate [pp] | -0.137@23 \| -0.137@23 | -0.146@23 \| -0.146@23 | -0.012@23 \| -0.012@23 |
| M3 | nominal FX h=0 | mon_100bp | exchange_rate [pct_dev_level] | +0.000@0 \| +0.000@0 | +0.244@0 \| +0.244@0 | +0.267@0 \| +0.267@0 |
| M3 | nominal FX trough h 12..40 | mon_100bp | exchange_rate [pct_dev_level] | -0.157@22 \| -0.157@22 | -0.085@40 \| -0.085@40 | -0.123@37 \| -0.123@37 |
| M4 | TP shock nominal FX max | tp_100bp_rho06 | exchange_rate [pct_dev_level] | +0.073@7 \| +0.073@7 | +0.040@27 \| +0.041@27 | +0.029@6 \| +0.029@6 |
| M4 | TP shock business inv trough | tp_100bp_rho06 | business_investment [pct_dev_level] | -2.318@6 \| -2.321@6 | -2.267@6 \| -2.264@6 | -1.259@5 \| -1.265@5 |
| M4 | TP shock total inv trough (paper object) | tp_100bp_rho06 | total_investment [pct_dev_level] | -1.435@6 \| -1.435@6 | -1.414@6 \| -1.412@6 | -0.758@5 \| -0.760@5 |
| M5 | fuel 8q consumption max h<=8 | oil_10pct_8q_ruleoff | consumption [pct_dev_level] | +0.048@2 \| +0.048@2 | +0.048@2 \| +0.048@2 | +0.013@0 \| +0.013@0 |
| M5 | fuel 8q consumption max h<=8 | oil_10pct_8q_ruleoff_neer | consumption [pct_dev_level] | +0.048@2 \| +0.048@2 | +0.048@2 \| +0.048@2 | +0.013@0 \| +0.013@0 |
| M5 | fuel 8q consumption max h<=8 | oil_10pct_8q_ruleoff_neerw | consumption [pct_dev_level] | - \| +0.048@2 | - \| +0.048@2 | - \| +0.013@0 |
| M5 | fuel 8q GDP max h<=8 | oil_10pct_8q_ruleoff | gdp [pct_dev_level] | +0.040@3 \| +0.040@3 | +0.040@3 \| +0.040@3 | +0.019@3 \| +0.019@3 |
| M5 | fuel 8q GDP max h<=8 | oil_10pct_8q_ruleoff_neer | gdp [pct_dev_level] | +0.040@3 \| +0.040@3 | +0.040@3 \| +0.040@3 | +0.019@3 \| +0.019@3 |
| M5 | fuel 8q GDP max h<=8 | oil_10pct_8q_ruleoff_neerw | gdp [pct_dev_level] | - \| +0.040@3 | - \| +0.041@3 | - \| +0.019@3 |
| M5 | fuel sustained consumption @99 | oil_10pct_sustained_fxfix | consumption [pct_dev_level] | -0.022@99 \| -0.022@99 | -0.028@99 \| -0.028@99 | -0.017@99 \| -0.017@99 |
| M5 | fuel sustained consumption @99 | oil_10pct_sustained_fxfix_neer | consumption [pct_dev_level] | -0.022@99 \| -0.022@99 | -0.026@99 \| -0.026@99 | -0.018@99 \| -0.018@99 |
| M5 | fuel sustained consumption @99 | oil_10pct_sustained_fxfix_neerw | consumption [pct_dev_level] | - \| -0.023@99 | - \| -0.028@99 | - \| -0.018@99 |
| M6 | mon consumption @40 | mon_100bp | consumption [pct_dev_level] | -0.297@40 \| -0.297@40 | -0.348@40 \| -0.348@40 | -0.239@40 \| -0.239@40 |
| M6 | sustained G output gap @99 | fisc_1pct_sustained_fxfix | output_gap [pp] | +0.540@99 \| +0.562@99 | +0.492@99 \| +0.553@99 | +0.674@99 \| +0.728@99 |
| M6 | sustained G output gap @99 | fisc_1pct_sustained_fxfix_neer | output_gap [pp] | +0.502@99 \| +0.522@99 | +0.455@99 \| +0.511@99 | +0.590@99 \| +0.635@99 |
| M6 | sustained G output gap @99 | fisc_1pct_sustained_fxfix_neerw | output_gap [pp] | - \| +0.561@99 | - \| +0.532@99 | - \| +0.708@99 |
| M6 | sustained G potential @99 | fisc_1pct_sustained_fxfix | potential_output [pct_dev_level] | -0.196@99 \| -0.200@99 | -0.597@99 \| -0.645@99 | -0.383@99 \| -0.405@99 |
| M6 | sustained G potential @99 | fisc_1pct_sustained_fxfix_neer | potential_output [pct_dev_level] | -0.187@99 \| -0.191@99 | -0.567@99 \| -0.612@99 | -0.347@99 \| -0.365@99 |
| M6 | sustained G potential @99 | fisc_1pct_sustained_fxfix_neerw | potential_output [pct_dev_level] | - \| -0.200@99 | - \| -0.614@99 | - \| -0.389@99 |
| M6 | sustained G policy @99 | fisc_1pct_sustained_fxfix | policy_rate [pp_ann] | +0.437@99 \| +0.452@99 | +0.390@99 \| +0.431@99 | +0.333@99 \| +0.355@99 |
| M6 | sustained G policy @99 | fisc_1pct_sustained_fxfix_neer | policy_rate [pp_ann] | +0.410@99 \| +0.424@99 | +0.366@99 \| +0.404@99 | +0.298@99 \| +0.317@99 |
| M6 | sustained G policy @99 | fisc_1pct_sustained_fxfix_neerw | policy_rate [pp_ann] | - \| +0.452@99 | - \| +0.414@99 | - \| +0.345@99 |
| M6 | sustained G gov_consumption @99 (G pin) | fisc_1pct_sustained_fxfix | gov_consumption [pct_dev_level] | +4.211@99 \| +4.373@99 | +3.878@99 \| +4.373@99 | +4.053@99 \| +4.373@99 |
| M6 | sustained G gov_consumption @99 (G pin) | fisc_1pct_sustained_fxfix_neer | gov_consumption [pct_dev_level] | +4.217@99 \| +4.373@99 | +3.898@99 \| +4.373@99 | +4.079@99 \| +4.373@99 |
| M6 | sustained G gov_consumption @99 (G pin) | fisc_1pct_sustained_fxfix_neerw | gov_consumption [pct_dev_level] | - \| +4.373@99 | - \| +4.373@99 | - \| +4.373@99 |
| M7 | cost-push unemployment min | costpush_1pct_ruleoff | unemployment_rate [pp] | -0.396@5 \| -0.396@5 | -0.396@5 \| -0.396@5 | -0.167@3 \| -0.167@3 |
| M7 | cost-push unemployment min | costpush_1pct_ruleoff_neer | unemployment_rate [pp] | -0.379@5 \| -0.379@5 | -0.379@5 \| -0.379@5 | -0.154@3 \| -0.154@3 |
| M7 | cost-push unemployment min | costpush_1pct_ruleoff_neerw | unemployment_rate [pp] | - \| -0.378@5 | - \| -0.378@5 | - \| -0.155@3 |
| M7 | cost-push unemployment max h 8..20 | costpush_1pct_ruleoff | unemployment_rate [pp] | +0.302@10 \| +0.302@10 | +0.302@10 \| +0.302@10 | +0.152@8 \| +0.152@8 |
| M7 | cost-push unemployment max h 8..20 | costpush_1pct_ruleoff_neer | unemployment_rate [pp] | +0.343@10 \| +0.343@10 | +0.343@10 \| +0.343@10 | +0.172@8 \| +0.172@8 |
| M7 | cost-push unemployment max h 8..20 | costpush_1pct_ruleoff_neerw | unemployment_rate [pp] | - \| +0.341@10 | - \| +0.341@10 | - \| +0.172@8 |
| M7 | productivity employment min h<=10 | prod_1pct_sustained_fxfix | employment [pct_dev_level] | -0.311@7 \| -0.471@7 | -0.303@7 \| -0.459@7 | -0.076@7 \| -0.115@7 |
| M7 | productivity employment min h<=10 | prod_1pct_sustained_fxfix_neer | employment [pct_dev_level] | -0.302@7 \| -0.458@7 | -0.294@7 \| -0.445@7 | -0.072@7 \| -0.108@7 |
| M7 | productivity employment min h<=10 | prod_1pct_sustained_fxfix_neerw | employment [pct_dev_level] | - \| -0.461@7 | - \| -0.448@7 | - \| -0.108@7 |
| M7 | productivity employment max h 10..20 | prod_1pct_sustained_fxfix | employment [pct_dev_level] | +0.159@12 \| +0.242@12 | +0.177@12 \| +0.269@12 | +0.033@12 \| +0.050@12 |
| M7 | productivity employment max h 10..20 | prod_1pct_sustained_fxfix_neer | employment [pct_dev_level] | +0.172@12 \| +0.262@12 | +0.190@12 \| +0.289@12 | +0.034@12 \| +0.052@12 |
| M7 | productivity employment max h 10..20 | prod_1pct_sustained_fxfix_neerw | employment [pct_dev_level] | - \| +0.265@12 | - \| +0.291@12 | - \| +0.052@12 |
| M7 | investment unemployment min h<=6 | inv_1pctgdp_fxfix | unemployment_rate [pp] | -0.441@3 \| -0.441@3 | -0.442@3 \| -0.442@3 | -0.459@2 \| -0.459@2 |
| M7 | investment unemployment min h<=6 | inv_1pctgdp_fxfix_neer | unemployment_rate [pp] | -0.440@3 \| -0.440@3 | -0.441@3 \| -0.441@3 | -0.457@2 \| -0.457@2 |
| M7 | investment unemployment min h<=6 | inv_1pctgdp_fxfix_neerw | unemployment_rate [pp] | - \| -0.440@2 | - \| -0.440@2 | - \| -0.459@2 |
| M7 | investment unemployment max h 8..20 | inv_1pctgdp_fxfix | unemployment_rate [pp] | +0.489@14 \| +0.489@14 | +0.504@14 \| +0.504@14 | +0.216@14 \| +0.216@14 |
| M7 | investment unemployment max h 8..20 | inv_1pctgdp_fxfix_neer | unemployment_rate [pp] | +0.520@14 \| +0.520@14 | +0.534@14 \| +0.534@14 | +0.222@14 \| +0.222@14 |
| M7 | investment unemployment max h 8..20 | inv_1pctgdp_fxfix_neerw | unemployment_rate [pp] | - \| +0.523@14 | - \| +0.536@14 | - \| +0.224@14 |
| M7 | fiscal rho0.9 unemployment max h 8..20 | fisc_1pct_rho09_ruleoff | unemployment_rate [pp] | +0.176@13 \| +0.176@13 | +0.176@13 \| +0.176@13 | +0.067@13 \| +0.067@13 |
| M7 | fiscal rho0.9 unemployment max h 8..20 | fisc_1pct_rho09_ruleoff_neer | unemployment_rate [pp] | +0.195@13 \| +0.195@13 | +0.195@13 \| +0.195@13 | +0.074@13 \| +0.074@13 |
| M7 | fiscal rho0.9 unemployment max h 8..20 | fisc_1pct_rho09_ruleoff_neerw | unemployment_rate [pp] | - \| +0.198@13 | - \| +0.198@13 | - \| +0.075@13 |
| M7 | ECB-MC TP employment min h<=15 | tp_100bp_16q_ruleoff | employment [pct_dev_level] | -0.521@12 \| -0.523@13 | -0.522@12 \| -0.524@13 | -0.187@9 \| -0.188@9 |
| M7 | ECB-MC TP employment min h<=15 | tp_100bp_16q_ruleoff_neer | employment [pct_dev_level] | -0.512@12 \| -0.513@12 | -0.512@12 \| -0.514@12 | -0.181@9 \| -0.181@8 |
| M7 | ECB-MC TP employment min h<=15 | tp_100bp_16q_ruleoff_neerw | employment [pct_dev_level] | - \| -0.515@12 | - \| -0.516@12 | - \| -0.183@9 |
| M7 | ECB-MC TP employment max h 16..40 | tp_100bp_16q_ruleoff | employment [pct_dev_level] | +0.425@29 \| +0.394@29 | +0.425@29 \| +0.395@29 | +0.121@25 \| +0.117@25 |
| M7 | ECB-MC TP employment max h 16..40 | tp_100bp_16q_ruleoff_neer | employment [pct_dev_level] | +0.447@29 \| +0.420@29 | +0.447@29 \| +0.420@29 | +0.124@25 \| +0.121@25 |
| M7 | ECB-MC TP employment max h 16..40 | tp_100bp_16q_ruleoff_neerw | employment [pct_dev_level] | - \| +0.403@29 | - \| +0.403@29 | - \| +0.117@25 |
| M8 | wdr AR0.9 exports h=0 | wdr_ar09_1pctgdp_fxfix | exports [pct_dev_level] | +0.000@0 \| +0.000@0 | -0.000@0 \| -0.000@0 | +0.001@0 \| +0.001@0 |
| M8 | wdr AR0.9 exports h=0 | wdr_ar09_1pctgdp_fxfix_neer | exports [pct_dev_level] | +0.045@0 \| +0.045@0 | +0.045@0 \| +0.045@0 | +0.045@0 \| +0.045@0 |
| M8 | wdr AR0.9 exports h=0 | wdr_ar09_1pctgdp_fxfix_neerw | exports [pct_dev_level] | - \| +0.045@0 | - \| +0.045@0 | - \| +0.045@0 |
| M8 | wdr rho0.9 exports h=0 | wdr_1pct_rho09_ruleoff | exports [pct_dev_level] | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 |
| M8 | wdr rho0.9 exports h=0 | wdr_1pct_rho09_ruleoff_neer | exports [pct_dev_level] | +0.005@0 \| +0.005@0 | +0.005@0 \| +0.005@0 | +0.005@0 \| +0.005@0 |
| M8 | wdr rho0.9 exports h=0 | wdr_1pct_rho09_ruleoff_neerw | exports [pct_dev_level] | - \| +0.005@0 | - \| +0.005@0 | - \| +0.005@0 |
| M9 | fuel 8q dwelling @3 | oil_10pct_8q_ruleoff | dwelling_investment [pct_dev_level] | +0.322@3 \| +0.322@3 | +0.322@3 \| +0.322@3 | +0.228@3 \| +0.228@3 |
| M9 | fuel 8q dwelling @3 | oil_10pct_8q_ruleoff_neer | dwelling_investment [pct_dev_level] | +0.322@3 \| +0.322@3 | +0.322@3 \| +0.322@3 | +0.228@3 \| +0.228@3 |
| M9 | fuel 8q dwelling @3 | oil_10pct_8q_ruleoff_neerw | dwelling_investment [pct_dev_level] | - \| +0.322@3 | - \| +0.322@3 | - \| +0.228@3 |
| M10 | anticipated rate: business inv min h<19 | mon_100bp_ant20 | business_investment [pct_dev_level] | +0.000@0 \| +0.000@0 | -2.057@18 \| -2.057@18 | -2.119@15 \| -2.119@15 |
| M10 | anticipated rate: business inv min h<19 | mon_100bp_ant20_neer | business_investment [pct_dev_level] | +0.000@0 \| +0.000@0 | -2.231@18 \| -2.231@18 | -2.193@15 \| -2.193@15 |
| M10 | anticipated rate: business inv min h<19 | mon_100bp_ant20_neerw | business_investment [pct_dev_level] | - \| +0.000@0 | - \| -2.209@18 | - \| -2.174@14 |
| M11 | R0 10y @16 (rate held 16q) | mon_100bp_16q_ruleoff | long_rate_10y [pp_ann] | +1.410@16 \| +1.410@16 | +0.000@16 \| +0.000@16 | +0.000@16 \| +0.000@16 |
| M11 | R0 10y @16 (rate held 16q) | mon_100bp_16q_ruleoff_neer | long_rate_10y [pp_ann] | +1.409@16 \| +1.409@16 | +0.000@16 \| +0.000@16 | +0.000@16 \| +0.000@16 |
| M11 | R0 10y @16 (rate held 16q) | mon_100bp_16q_ruleoff_neerw | long_rate_10y [pp_ann] | - \| +1.405@16 | - \| +0.000@16 | - \| +0.000@16 |
| M11 | R0 GDP trough (rate held 16q) | mon_100bp_16q_ruleoff | gdp [pct_dev_level] | -1.603@16 \| -1.621@16 | -0.767@13 \| -0.783@14 | -0.331@6 \| -0.337@6 |
| M11 | R0 GDP trough (rate held 16q) | mon_100bp_16q_ruleoff_neer | gdp [pct_dev_level] | -1.530@16 \| -1.548@16 | -0.731@11 \| -0.742@12 | -0.325@6 \| -0.329@6 |
| M11 | R0 GDP trough (rate held 16q) | mon_100bp_16q_ruleoff_neerw | gdp [pct_dev_level] | - \| -2.008@21 | - \| -0.743@12 | - \| -0.329@6 |
| M12 | D.9 GDP-deflator pp_ann h0 (C3 sizing) | costpush_gdpd1pp_fiscfix | inflation_gdp_deflator [pp_ann] | - \| +1.000@0 | - \| +0.998@0 | - \| +1.007@0 |
| M12 | D.9 VA inflation pp_ann h0 | costpush_gdpd1pp_fiscfix | inflation_va [pp_ann] | - \| +3.582@0 | - \| +3.583@0 | - \| +3.603@0 |
| M12 | FR-BDF 5.2.6 GDP-deflator y/y h0 | costpush_1pct_ruleoff | inflation_gdp_deflator [pct_yoy_pp] | +0.272@0 \| +0.272@0 | +0.272@0 \| +0.272@0 | +0.274@0 \| +0.274@0 |
| M12 | FR-BDF 5.2.6 GDP-deflator y/y h0 | costpush_1pct_ruleoff_neer | inflation_gdp_deflator [pct_yoy_pp] | +0.272@0 \| +0.272@0 | +0.272@0 \| +0.272@0 | +0.274@0 \| +0.274@0 |
| M12 | FR-BDF 5.2.6 GDP-deflator y/y h0 | costpush_1pct_ruleoff_neerw | inflation_gdp_deflator [pct_yoy_pp] | - \| +0.267@0 | - \| +0.267@0 | - \| +0.269@0 |
| M12 | FR-BDF 5.2.6 VA inflation y/y h0 (like-for-like) | costpush_1pct_ruleoff | inflation_va [pct_yoy_pp] | - \| +1.000@0 | - \| +1.000@0 | - \| +1.006@0 |
| M12 | FR-BDF 5.2.6 VA inflation y/y h0 (like-for-like) | costpush_1pct_ruleoff_neer | inflation_va [pct_yoy_pp] | - \| +1.000@0 | - \| +1.000@0 | - \| +1.005@0 |
| M12 | FR-BDF 5.2.6 VA inflation y/y h0 (like-for-like) | costpush_1pct_ruleoff_neerw | inflation_va [pct_yoy_pp] | - \| +0.999@0 | - \| +0.999@0 | - \| +1.005@0 |
| M12 | FR-BDF 5.2.6 VA inflation y/y peak | costpush_1pct_ruleoff | inflation_va [pct_yoy_pp] | - \| +1.069@1 | - \| +1.069@1 | - \| +1.075@1 |
| M12 | FR-BDF 5.2.6 VA inflation y/y peak | costpush_1pct_ruleoff_neer | inflation_va [pct_yoy_pp] | - \| +1.069@1 | - \| +1.069@1 | - \| +1.073@1 |
| M12 | FR-BDF 5.2.6 VA inflation y/y peak | costpush_1pct_ruleoff_neerw | inflation_va [pct_yoy_pp] | - \| +1.068@1 | - \| +1.068@1 | - \| +1.072@1 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h0 | fisc_1pct_rho09_ruleoff | inflation_gdp_deflator [pp_ann] | -0.074@0 \| -0.074@0 | -0.074@0 \| -0.074@0 | -0.079@0 \| -0.079@0 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h0 | fisc_1pct_rho09_ruleoff_neer | inflation_gdp_deflator [pp_ann] | -0.074@0 \| -0.074@0 | -0.074@0 \| -0.074@0 | -0.079@0 \| -0.079@0 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h0 | fisc_1pct_rho09_ruleoff_neerw | inflation_gdp_deflator [pp_ann] | - \| -0.056@0 | - \| -0.056@0 | - \| -0.061@0 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h1 | fisc_1pct_rho09_ruleoff | inflation_gdp_deflator [pp_ann] | +0.175@1 \| +0.175@1 | +0.175@1 \| +0.175@1 | +0.165@1 \| +0.165@1 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h1 | fisc_1pct_rho09_ruleoff_neer | inflation_gdp_deflator [pp_ann] | +0.174@1 \| +0.174@1 | +0.174@1 \| +0.174@1 | +0.164@1 \| +0.164@1 |
| M13 | fiscal rho0.9 GDP-defl pp_ann h1 | fisc_1pct_rho09_ruleoff_neerw | inflation_gdp_deflator [pp_ann] | - \| +0.173@1 | - \| +0.173@1 | - \| +0.162@1 |
| M13 | fiscal rho0.9 consumption h1 | fisc_1pct_rho09_ruleoff | consumption [pct_dev_level] | +0.118@1 \| +0.118@1 | +0.118@1 \| +0.118@1 | -0.012@1 \| -0.012@1 |
| M13 | fiscal rho0.9 consumption h1 | fisc_1pct_rho09_ruleoff_neer | consumption [pct_dev_level] | +0.118@1 \| +0.118@1 | +0.118@1 \| +0.118@1 | -0.017@1 \| -0.017@1 |
| M13 | fiscal rho0.9 consumption h1 | fisc_1pct_rho09_ruleoff_neerw | consumption [pct_dev_level] | - \| +0.118@1 | - \| +0.118@1 | - \| -0.015@1 |
| M13 | fiscal rho0.9 consumption h2 | fisc_1pct_rho09_ruleoff | consumption [pct_dev_level] | -0.055@2 \| -0.055@2 | -0.055@2 \| -0.055@2 | -0.060@2 \| -0.060@2 |
| M13 | fiscal rho0.9 consumption h2 | fisc_1pct_rho09_ruleoff_neer | consumption [pct_dev_level] | -0.055@2 \| -0.055@2 | -0.055@2 \| -0.055@2 | -0.067@2 \| -0.067@2 |
| M13 | fiscal rho0.9 consumption h2 | fisc_1pct_rho09_ruleoff_neerw | consumption [pct_dev_level] | - \| -0.055@2 | - \| -0.055@2 | - \| -0.064@2 |
| M14 | cost-push business inv @14 | costpush_1pct_ruleoff | business_investment [pct_dev_level] | +0.243@14 \| +0.243@14 | +0.245@14 \| +0.245@14 | +0.115@14 \| +0.115@14 |
| M14 | cost-push business inv @14 | costpush_1pct_ruleoff_neer | business_investment [pct_dev_level] | +0.234@14 \| +0.234@14 | +0.241@14 \| +0.241@14 | +0.126@14 \| +0.126@14 |
| M14 | cost-push business inv @14 | costpush_1pct_ruleoff_neerw | business_investment [pct_dev_level] | - \| +0.237@14 | - \| +0.240@14 | - \| +0.125@14 |
| M14 | cost-push dwelling @3 | costpush_1pct_ruleoff | dwelling_investment [pct_dev_level] | +0.560@3 \| +0.560@3 | +0.560@3 \| +0.560@3 | +0.390@3 \| +0.390@3 |
| M14 | cost-push dwelling @3 | costpush_1pct_ruleoff_neer | dwelling_investment [pct_dev_level] | +0.547@3 \| +0.547@3 | +0.547@3 \| +0.547@3 | +0.373@3 \| +0.373@3 |
| M14 | cost-push dwelling @3 | costpush_1pct_ruleoff_neerw | dwelling_investment [pct_dev_level] | - \| +0.548@3 | - \| +0.548@3 | - \| +0.373@3 |
| M14 | cost-push dwelling @8 | costpush_1pct_ruleoff | dwelling_investment [pct_dev_level] | -0.503@8 \| -0.503@8 | -0.503@8 \| -0.503@8 | -0.453@8 \| -0.453@8 |
| M14 | cost-push dwelling @8 | costpush_1pct_ruleoff_neer | dwelling_investment [pct_dev_level] | -0.549@8 \| -0.549@8 | -0.549@8 \| -0.549@8 | -0.472@8 \| -0.472@8 |
| M14 | cost-push dwelling @8 | costpush_1pct_ruleoff_neerw | dwelling_investment [pct_dev_level] | - \| -0.549@8 | - \| -0.549@8 | - \| -0.472@8 |
| M14 | cost-push wage/productivity @9 | costpush_1pct_ruleoff | wage_to_productivity [pct_dev_level] | +0.400@9 \| +0.400@9 | +0.400@9 \| +0.400@9 | +0.365@9 \| +0.365@9 |
| M14 | cost-push wage/productivity @9 | costpush_1pct_ruleoff_neer | wage_to_productivity [pct_dev_level] | +0.425@9 \| +0.425@9 | +0.425@9 \| +0.425@9 | +0.386@9 \| +0.386@9 |
| M14 | cost-push wage/productivity @9 | costpush_1pct_ruleoff_neerw | wage_to_productivity [pct_dev_level] | - \| +0.426@9 | - \| +0.426@9 | - \| +0.386@9 |
| M15 | consumption shock potential @40 | cons_1pctgdp_fxfix | potential_output [pct_dev_level] | -0.016@40 \| -0.016@40 | -0.026@40 \| -0.026@40 | -0.012@40 \| -0.012@40 |
| M15 | consumption shock potential @40 | cons_1pctgdp_fxfix_neer | potential_output [pct_dev_level] | -0.015@40 \| -0.015@40 | -0.022@40 \| -0.022@40 | -0.009@40 \| -0.009@40 |
| M15 | consumption shock potential @40 | cons_1pctgdp_fxfix_neerw | potential_output [pct_dev_level] | - \| -0.015@40 | - \| -0.024@40 | - \| -0.011@40 |
| M16 | investment shock policy h0 | inv_1pctgdp_fxfix | policy_rate [pp_ann] | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 |
| M16 | investment shock policy h0 | inv_1pctgdp_fxfix_neer | policy_rate [pp_ann] | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 | +0.000@0 \| +0.000@0 |
| M16 | investment shock policy h0 | inv_1pctgdp_fxfix_neerw | policy_rate [pp_ann] | - \| +0.000@0 | - \| +0.000@0 | - \| +0.000@0 |
| M16 | investment shock policy peak | inv_1pctgdp_fxfix | policy_rate [pp_ann] | +0.333@10 \| +0.333@10 | +0.332@10 \| +0.332@10 | +0.207@5 \| +0.207@5 |
| M16 | investment shock policy peak | inv_1pctgdp_fxfix_neer | policy_rate [pp_ann] | +0.322@9 \| +0.322@9 | +0.322@9 \| +0.322@9 | +0.204@5 \| +0.204@5 |
| M16 | investment shock policy peak | inv_1pctgdp_fxfix_neerw | policy_rate [pp_ann] | - \| +0.322@9 | - \| +0.322@9 | - \| +0.204@5 |
| M17 | G 16q consumption min h<=15 | fisc_1pct_16q_ruleoff | consumption [pct_dev_level] | -0.378@15 \| -0.263@15 | -0.378@15 \| -0.263@15 | -0.378@12 \| -0.299@12 |
| M17 | G 16q consumption min h<=15 | fisc_1pct_16q_ruleoff_neer | consumption [pct_dev_level] | -0.410@15 \| -0.297@15 | -0.410@15 \| -0.297@15 | -0.405@12 \| -0.329@12 |
| M17 | G 16q consumption min h<=15 | fisc_1pct_16q_ruleoff_neerw | consumption [pct_dev_level] | - \| -0.296@15 | - \| -0.296@15 | - \| -0.318@12 |
| M17 | G 16q total investment min h<=15 | fisc_1pct_16q_ruleoff | total_investment [pct_dev_level] | -0.387@12 \| -0.193@11 | -0.386@12 \| -0.192@11 | -0.248@12 \| -0.072@11 |
| M17 | G 16q total investment min h<=15 | fisc_1pct_16q_ruleoff_neer | total_investment [pct_dev_level] | -0.417@12 \| -0.225@11 | -0.416@12 \| -0.224@11 | -0.270@12 \| -0.101@11 |
| M17 | G 16q total investment min h<=15 | fisc_1pct_16q_ruleoff_neerw | total_investment [pct_dev_level] | - \| -0.232@11 | - \| -0.231@11 | - \| -0.106@11 |
| M17 | G 16q price level @8 | fisc_1pct_16q_ruleoff | price_level [pct_dev_level] | +0.295@8 \| +0.306@8 | +0.295@8 \| +0.306@8 | +0.252@8 \| +0.268@8 |
| M17 | G 16q price level @8 | fisc_1pct_16q_ruleoff_neer | price_level [pct_dev_level] | +0.269@8 \| +0.279@8 | +0.269@8 \| +0.279@8 | +0.225@8 \| +0.240@8 |
| M17 | G 16q price level @8 | fisc_1pct_16q_ruleoff_neerw | price_level [pct_dev_level] | - \| +0.282@8 | - \| +0.282@8 | - \| +0.242@8 |
| M17 | G 16q price level @15 | fisc_1pct_16q_ruleoff | price_level [pct_dev_level] | +0.206@15 \| +0.236@15 | +0.206@15 \| +0.236@15 | +0.156@15 \| +0.176@15 |
| M17 | G 16q price level @15 | fisc_1pct_16q_ruleoff_neer | price_level [pct_dev_level] | +0.148@15 \| +0.176@15 | +0.148@15 \| +0.176@15 | +0.108@15 \| +0.125@15 |
| M17 | G 16q price level @15 | fisc_1pct_16q_ruleoff_neerw | price_level [pct_dev_level] | - \| +0.175@15 | - \| +0.175@15 | - \| +0.125@15 |
| M17 | G 16q output gap @15 | fisc_1pct_16q_ruleoff | output_gap [pp] | +0.674@15 \| +0.739@15 | +0.674@15 \| +0.739@15 | +0.725@15 \| +0.767@15 |
| M17 | G 16q output gap @15 | fisc_1pct_16q_ruleoff_neer | output_gap [pp] | +0.620@15 \| +0.682@15 | +0.621@15 \| +0.682@15 | +0.684@15 \| +0.720@15 |
| M17 | G 16q output gap @15 | fisc_1pct_16q_ruleoff_neerw | output_gap [pp] | - \| +0.678@15 | - \| +0.678@15 | - \| +0.722@15 |
| M18 | FX 8q real gap state @99 | fx_10pct_8q_ruleoff | rer_gap_plus_bar [pct_dev_level] | -0.070@99 \| -0.070@99 | -0.070@99 \| -0.070@99 | -0.074@99 \| -0.074@99 |
| M18 | FX 8q real gap state @99 | fx_10pct_8q_ruleoff_neer | rer_gap_plus_bar [pct_dev_level] | +11.039@99 \| +11.039@99 | +11.050@99 \| +11.050@99 | +10.820@99 \| +10.820@99 |
| M18 | FX 8q real gap state @99 | fx_10pct_8q_ruleoff_neerw | rer_gap_plus_bar [pct_dev_level] | - \| -0.449@99 | - \| -0.447@99 | - \| -0.477@99 |
| M18 | FX 8q price-deflated real FX @99 (new object) | fx_10pct_8q_ruleoff | real_exchange_rate [pct_dev_level] | -0.070@99 \| +0.037@99 | -0.070@99 \| +0.036@99 | -0.074@99 \| +0.034@99 |
| M18 | FX 8q price-deflated real FX @99 (new object) | fx_10pct_8q_ruleoff_neer | real_exchange_rate [pct_dev_level] | +11.039@99 \| -0.283@99 | +11.050@99 \| -0.287@99 | +10.820@99 \| -0.306@99 |
| M18 | FX 8q price-deflated real FX @99 (new object) | fx_10pct_8q_ruleoff_neerw | real_exchange_rate [pct_dev_level] | - \| +0.172@99 | - \| +0.171@99 | - \| +0.159@99 |
| M18 | FX 8q GDP @99 | fx_10pct_8q_ruleoff | gdp [pct_dev_level] | -0.011@99 \| -0.011@99 | -0.010@99 \| -0.010@99 | -0.008@99 \| -0.008@99 |
| M18 | FX 8q GDP @99 | fx_10pct_8q_ruleoff_neer | gdp [pct_dev_level] | -0.464@99 \| -0.464@99 | -0.407@99 \| -0.407@99 | -0.498@99 \| -0.498@99 |
| M18 | FX 8q GDP @99 | fx_10pct_8q_ruleoff_neerw | gdp [pct_dev_level] | - \| -0.012@99 | - \| -0.010@99 | - \| +0.005@99 |
| C1 | wdr AR0.9 real gap state @99 | wdr_ar09_1pctgdp_fxfix | rer_gap_plus_bar [pct_dev_level] | +0.002@99 \| +0.002@99 | +0.002@99 \| +0.002@99 | +0.002@99 \| +0.002@99 |
| C1 | wdr AR0.9 real gap state @99 | wdr_ar09_1pctgdp_fxfix_neer | rer_gap_plus_bar [pct_dev_level] | -4.253@99 \| -4.253@99 | -4.235@99 \| -4.235@99 | -4.024@99 \| -4.024@99 |
| C1 | wdr AR0.9 real gap state @99 | wdr_ar09_1pctgdp_fxfix_neerw | rer_gap_plus_bar [pct_dev_level] | - \| +0.122@99 | - \| +0.095@99 | - \| +0.097@99 |
| C1 | wdr AR0.9 GDP peak | wdr_ar09_1pctgdp_fxfix | gdp [pct_dev_level] | +0.693@3 \| +0.693@3 | +0.690@3 \| +0.690@3 | +0.674@3 \| +0.674@3 |
| C1 | wdr AR0.9 GDP peak | wdr_ar09_1pctgdp_fxfix_neer | gdp [pct_dev_level] | +0.982@4 \| +0.982@4 | +0.913@4 \| +0.913@4 | +0.966@4 \| +0.966@4 |
| C1 | wdr AR0.9 GDP peak | wdr_ar09_1pctgdp_fxfix_neerw | gdp [pct_dev_level] | - \| +0.956@4 | - \| +0.886@4 | - \| +0.934@4 |
| C1 | wdr AR0.9 output gap @99 | wdr_ar09_1pctgdp_fxfix | output_gap [pp] | +0.000@99 \| +0.000@99 | +0.000@99 \| +0.000@99 | -0.000@99 \| -0.000@99 |
| C1 | wdr AR0.9 output gap @99 | wdr_ar09_1pctgdp_fxfix_neer | output_gap [pp] | +0.170@99 \| +0.170@99 | +0.157@99 \| +0.157@99 | +0.200@99 \| +0.200@99 |
| C1 | wdr AR0.9 output gap @99 | wdr_ar09_1pctgdp_fxfix_neerw | output_gap [pp] | - \| +0.002@99 | - \| -0.004@99 | - \| -0.006@99 |
| C1 | cost-push real gap state @99 | costpush_1pct_ruleoff | rer_gap_plus_bar [pct_dev_level] | -0.000@99 \| -0.000@99 | -0.000@99 \| -0.000@99 | -0.000@99 \| -0.000@99 |
| C1 | cost-push real gap state @99 | costpush_1pct_ruleoff_neer | rer_gap_plus_bar [pct_dev_level] | +0.249@99 \| +0.249@99 | +0.250@99 \| +0.250@99 | +0.239@99 \| +0.239@99 |
| C1 | cost-push real gap state @99 | costpush_1pct_ruleoff_neerw | rer_gap_plus_bar [pct_dev_level] | - \| -0.009@99 | - \| -0.009@99 | - \| -0.009@99 |
