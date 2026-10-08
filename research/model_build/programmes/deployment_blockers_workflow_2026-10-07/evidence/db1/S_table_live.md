# DB1.2 -- S per (host, gap component, arm); S = sum_1..8 pe-part / sum_1..8 EC-part (R190); VALID = C2 residuals <= 1e-10

| host | gap component | arm | S8 | S20 | share of log y @Q8 | C2 | named arm? |
|---|---|---|---|---|---|---|---|
| consumption | I_GAP (rate gap) | eps_i | -0.3197 | -0.3144 | +0.832 | VALID | YES |
| consumption | PI_GAP | eps_i | -0.6283 | +4.9755 | +0.045 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_i | -0.2848 | -0.2848 | -0.014 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_i | +0.5145 | -0.6208 | +0.315 | VALID |  |
| consumption | I_GAP (rate gap) | eps_g | +0.1861 | +0.0003 | +0.074 | VALID |  |
| consumption | PI_GAP | eps_g | -0.9294 | -0.7950 | -0.006 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_g | -0.2848 | -0.2848 | +0.055 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_g | -4.1164 | -3.5607 | +0.271 | VALID |  |
| consumption | I_GAP (rate gap) | eps_s | +0.2433 | -0.3023 | -0.678 | VALID |  |
| consumption | PI_GAP | eps_s | -0.9674 | -0.7923 | +0.044 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_s | -0.2848 | -0.2848 | -0.217 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_s | -3.7736 | -3.5817 | -0.905 | VALID |  |
| consumption | I_GAP (rate gap) | eps_pQ_nm | +0.2334 | -0.3880 | -0.977 | VALID |  |
| consumption | PI_GAP | eps_pQ_nm | -0.9473 | -0.8772 | +0.095 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_pQ_nm | -0.2848 | -0.2848 | +0.019 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_pQ_nm | +289.6062 | -2.4400 | +0.255 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_i | +2.4021 | +2.5432 | +0.582 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_g | +9.3049 | +1.7067 | +0.392 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_s | -4.0580 | +1.6323 | -1.994 | VALID | YES |
| binv | RKB_GAP (user-cost gap) | eps_pQ_nm | -1.5670 | -1.4615 | -2.081 | VALID |  |
| employment | N_HAT (demand gap) | eps_i | -0.2258 | -0.3494 | +1.664 | VALID |  |
| employment | N_HAT (demand gap) | eps_g | -0.2205 | -0.2250 | -60.474 | VALID | YES |
| employment | N_HAT (demand gap) | eps_s | -0.0849 | -0.2611 | -6.369 | VALID |  |
| employment | N_HAT (demand gap) | eps_pQ_nm | -0.2161 | -0.3469 | +3.315 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_i | +0.3101 | -0.2997 | +0.085 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_g | -0.4153 | -1.0996 | +0.162 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_s | -0.0815 | +2.1160 | +0.069 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_pQ_nm | -0.4375 | +6.1619 | +0.564 | VALID | YES |
