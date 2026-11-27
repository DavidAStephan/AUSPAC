#!/bin/zsh
# s10c_legs.sh -- PROGRAMME SW, stage S10 §6 (2026-11-26): can candidate G's permanent residual be removed by recalibrating its legs?
# G to Q1000 with every leg 5 % stronger (commodity 0.381 -> 0.40005, public absorption 2.17 -> 2.2785, private demand 1.08 -> 1.134,
# FEER 0.58946 -> 0.61894). With S10_r0_G_T1000 (legs as calibrated) this gives each arm's steady-state slope d(residual)/d(leg).
# One MATLAB at a time; judged by sw_run.sh's own token.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
while pgrep -f 'MATLAB_R2026[a]' > /dev/null; do sleep 10; done
echo "[$(date '+%m-%d %H:%M:%S')] S10c START"
export SL_T=1000 SL_Q=1,4,20,40,80,200,400,600,800,1000 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
S9_OPT=G S9_G_PD=1.134 SW_PATCHES=$D/tools/nu_r0_opt_patch.py zsh $D/tools/sw_run.sh S10_r0_G_T1000_x105 none \
  "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1" \
  "legs x1.05:au_theta_rer_com=0.40005,au_ga_theta=2.2785,au_theta_feer=0.6189372"
echo "[$(date '+%m-%d %H:%M:%S')] S10c END"
