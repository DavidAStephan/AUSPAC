#!/bin/zsh
# s10b_chain.sh -- PROGRAMME SW, stage S10 (2026-11-26): candidate G (S9 §2, the FR-BDF real UIP on this quarter's belief forecasts around legs
# in the permanent drivers, integral off) to Q1000 in R0. At T = 600 G leaves a small residual on the permanent arms (policy rate +0.002 to
# +0.004 % a quarter, u gap -0.003 to -0.007 pp at Q200-Q600) that accounts for all of its extra cumulated slack after Q80. Does it die as
# NFA settles (about Q800, stages/S10.md §2), or persist? Waits for the S10 chain (one MATLAB at a time); judged by sw_run.sh's own token.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
until grep -q "S10 CHAIN END" $D/evidence/S10_chain.out 2>/dev/null; do sleep 30; done
while pgrep -f 'MATLAB_R2026[a]' > /dev/null; do sleep 10; done
echo "[$(date '+%m-%d %H:%M:%S')] S10b START"
export SL_T=1000 SL_Q=1,4,20,40,80,200,400,600,800,1000 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
S9_OPT=G SW_PATCHES=$D/tools/nu_r0_opt_patch.py zsh $D/tools/sw_run.sh S10_r0_G_T1000 none "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;eps_c"
echo "[$(date '+%m-%d %H:%M:%S')] S10b END"
