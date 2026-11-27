#!/bin/zsh
# nu_r0_pair.sh -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md §4): R0, the same ten arms as the forward runs, T = 600, in two calls of
# tools/sw_run.sh (dev workspace, one MATLAB at a time, each judged by its own token):
#   S8_r0_emma     EMMA's BACKWARD nominal equation (tools/nu_r0_emma_patch.py), read at au_em_s = 0 (the spread the R0 reference is built on)
#   S8_r0_asbuilt  the model of record, the same variables and horizon
# The question: does the backward nominal integral repay temporary shocks (S8 §4's algebra says yes), and where does it put the level after
# permanent ones?
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1"
export SL_T=600 SL_Q=4,8,20,40,80,200,400,600 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
SW_PATCHES=$D/tools/nu_r0_emma_patch.py zsh $D/tools/sw_run.sh S8_r0_emma none "$ARMS" "emma:au_em_s=0"
zsh $D/tools/sw_run.sh S8_r0_asbuilt none "$ARMS"
