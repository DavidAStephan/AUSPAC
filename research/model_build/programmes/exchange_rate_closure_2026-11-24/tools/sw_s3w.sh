#!/bin/zsh
# sw_s3w.sh -- PROGRAMME SW STAGE EM2 panel (pre-registered in ../stages/S3E.md): NFA in consumption wealth on EMMA's integral, six variants, ten shocks, R0.
D=research/model_build/programmes/exchange_rate_closure_2026-11-24
B='au_ga_on=0,au_pcib_theta=0,sw_e_a=1,sw_e_b=3'
SW_PATCHES="$D/tools/sw_E_patch.py $D/tools/sw_A_patch.py $D/tools/sw_W_patch.py" SL_Q=4,8,12,20,30,40,60,80,120,160,200,300,380,400 SL_VARS=AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_I_GAP,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_TB_GAP,AU_INC_OUT_GAP,AU_YER,AU_HH_COR,AU_IB,AU_X,AU_M zsh $D/tools/sw_run.sh S3W_panel none "eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_i;eps_c;eps_g;eps_s" "CTL:$B|W1:$B,sw_c_nfa=0.017|W2:$B,sw_c_nfa=0.05|W3:$B,sw_c_nfa=0.1|W4:$B,sw_c_nfa=0.2|W3L:sw_e_a=1,sw_e_b=3,sw_c_nfa=0.1"
