#!/bin/zsh
# sw_s3e.sh -- PROGRAMME SW STAGE EM1 panel (pre-registered in ../stages/S3E.md): EMMA's spread integral, six variants, ten shocks, R0, T = 400.
D=research/model_build/programmes/exchange_rate_closure_2026-11-24
B='au_ga_on=0,au_pcib_theta=0'
SW_PATCHES="$D/tools/sw_E_patch.py" SL_Q=4,8,12,20,30,40,60,80,120,160,200,300,380,400 zsh $D/tools/sw_run.sh S3E_panel none "eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_i;eps_c;eps_g;eps_s" "CTL:$B|E1:$B,sw_e_a=1,sw_e_b=3|E2:$B,sw_e_a=0.5,sw_e_b=1.5|E3:$B,sw_e_a=0.25,sw_e_b=0.75|E4:$B,sw_e_a=1,sw_e_b=0|E1L:sw_e_a=1,sw_e_b=3"
