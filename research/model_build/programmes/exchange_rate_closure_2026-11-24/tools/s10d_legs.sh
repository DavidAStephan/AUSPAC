#!/bin/zsh
# s10d_legs.sh -- PROGRAMME SW, stage S10 §6 (2026-11-26): candidate G with its legs recalibrated on ITS OWN internal balance, one linear step
# from S10_r0_G_T1000 (legs as calibrated) and S10_r0_G_T1000_x105 (legs x1.05): public absorption 2.17 -> 2.261, private demand 1.08 ->
# 1.2007, commodity 0.381 -> 0.3953; FEER kept as built (0.58946: world demand alone would want 0.487, the supply arms about 0.59). T = 1000;
# the six permanent arms plus two temporary controls. One MATLAB at a time; judged by sw_run.sh's own token.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
while pgrep -f 'MATLAB_R2026[a]' > /dev/null; do sleep 10; done
echo "[$(date '+%m-%d %H:%M:%S')] S10d START"
export SL_T=1000 SL_Q=1,4,20,40,80,200,400,600,800,1000 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
S9_OPT=G S9_G_PD=1.2007 SW_PATCHES=$D/tools/nu_r0_opt_patch.py zsh $D/tools/sw_run.sh S10_r0_Gstar_T1000 none \
  "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_c;eps_i" \
  "G star:au_theta_rer_com=0.3953,au_ga_theta=2.261"
echo "[$(date '+%m-%d %H:%M:%S')] S10d END"
