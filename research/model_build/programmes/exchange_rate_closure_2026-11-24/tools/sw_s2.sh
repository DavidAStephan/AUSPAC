#!/bin/zsh
# sw_s2.sh -- PROGRAMME SW STAGE S2.1 panel (pre-registered in ../stages/S2.md): option B's ten variants on B0, ten shocks, R0, T = 400.
# Both option patches applied (A inert, sw_a1 = 0), so CTL must equal S1's CTL. B3's sw_c_r = x_TOT/10 = 0.06093, sw_g_r = x_GOV/0.976 = 0.6995 (S2.0 on B0).
D=research/model_build/programmes/exchange_rate_closure_2026-11-24
B='au_ga_on=0,au_pcib_theta=0'
SW_PATCHES="$D/tools/sw_A_patch.py $D/tools/sw_B_patch.py" SL_Q=4,8,12,20,30,40,60,80,120,160,200,300,400 zsh $D/tools/sw_run.sh S2_panel none "eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_i;eps_c;eps_g;eps_s" "CTL:$B|B1a:$B,sw_kpl=0.005|B1b:$B,sw_kpl=0.01|B1c:$B,sw_kpl=0.02|B2a:$B,sw_k_r=0.02|B2b:$B,sw_k_r=0.05|B2c:$B,sw_k_r=0.1|B2d:$B,sw_k_r=0.02,sw_rho_r=0.98|B2e:$B,sw_k_r=0.05,sw_rho_r=0.98|B2f:$B,sw_k_r=0.1,sw_rho_r=0.98|B3:$B,sw_c_r=0.06093,sw_g_r=0.6995"
