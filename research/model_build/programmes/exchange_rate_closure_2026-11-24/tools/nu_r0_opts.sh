#!/bin/zsh
# nu_r0_opts.sh -- PROGRAMME SW, stage S9 (2026-11-26): the R0 comparator options (tools/nu_r0_opt_patch.py: F, C, CTT, D), T = 600, the S8 arms,
# the same variables as nu_r0_pair.sh, one MATLAB at a time through tools/sw_run.sh; each judged by its own token.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1"
export SL_T=600 SL_Q=1,2,4,8,20,40,80,200,400,600 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
for o in ${=1:-F C CTT D}; do
  S9_OPT=$o SW_PATCHES=$D/tools/nu_r0_opt_patch.py zsh $D/tools/sw_run.sh S9_r0_$o none "$ARMS"
done
