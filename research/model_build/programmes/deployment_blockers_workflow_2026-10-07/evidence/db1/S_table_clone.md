# DB1.2 -- S per (host, gap component, arm); S = sum_1..8 pe-part / sum_1..8 EC-part (R190); VALID = C2 residuals <= 1e-10

| host | gap component | arm | S8 | S20 | share of log y @Q8 | C2 | named arm? |
|---|---|---|---|---|---|---|---|
| consumption | I_GAP (rate gap) | eps_i | -0.3091 | -0.3150 | +0.835 | VALID | YES |
| consumption | PI_GAP | eps_i | -0.6174 | +4.2446 | +0.045 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_i | -0.2848 | -0.2848 | -0.013 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_i | +0.5110 | -0.6195 | +0.305 | VALID |  |
| consumption | I_GAP (rate gap) | eps_g | +0.5138 | -0.0086 | +0.077 | VALID |  |
| consumption | PI_GAP | eps_g | -0.9227 | -0.7984 | -0.007 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_g | -0.2848 | -0.2848 | +0.059 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_g | -4.0534 | -3.5693 | +0.271 | VALID |  |
| consumption | I_GAP (rate gap) | eps_s | +0.3411 | -0.2606 | -0.283 | VALID |  |
| consumption | PI_GAP | eps_s | -0.9638 | -0.7941 | +0.026 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_s | -0.2848 | -0.2848 | -0.116 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_s | -3.8023 | -3.5476 | -0.438 | VALID |  |
| consumption | I_GAP (rate gap) | eps_pQ_nm | +0.1998 | -0.3869 | -1.068 | VALID |  |
| consumption | PI_GAP | eps_pQ_nm | -0.9473 | -0.8794 | +0.106 | VALID |  |
| consumption | TAU_PAYG_GAP | eps_pQ_nm | -0.2848 | -0.2848 | +0.021 | VALID |  |
| consumption | PV_YH (income, dd kind) | eps_pQ_nm | +62.4074 | -2.5304 | +0.254 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_i | +2.4612 | +2.5586 | +0.585 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_g | +8.4859 | +1.6635 | +0.411 | VALID |  |
| binv | RKB_GAP (user-cost gap) | eps_s | -3.3424 | +1.7675 | -0.804 | VALID | YES |
| binv | RKB_GAP (user-cost gap) | eps_pQ_nm | -1.5440 | -1.4509 | -2.002 | VALID |  |
| employment | N_HAT (demand gap) | eps_i | -0.1527 | -0.3353 | +1.546 | VALID |  |
| employment | N_HAT (demand gap) | eps_g | -0.2346 | -0.2466 | +7.323 | VALID | YES |
| employment | N_HAT (demand gap) | eps_s | -0.1014 | -0.2826 | +2.547 | VALID |  |
| employment | N_HAT (demand gap) | eps_pQ_nm | -0.2363 | -0.3460 | +3.601 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_i | +0.3862 | -0.3049 | +0.083 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_g | -0.3289 | -1.0146 | +0.122 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_s | +0.1051 | +4.9754 | +0.059 | VALID |  |
| prices | PQ_HAT (ULC/demand gap) | eps_pQ_nm | -0.4396 | +2.9246 | +0.586 | VALID | YES |
