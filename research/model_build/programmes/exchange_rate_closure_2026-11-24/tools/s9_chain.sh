#!/bin/zsh
# s9_chain.sh -- PROGRAMME SW, stages S9 and S10 (2026-11-26; the principal: "build all options and test all options, we should also investigate
# this NFA still falling issue"). One MATLAB at a time; every run judged by its own token (sw_run.sh / nu_run.sh).
#   R0   S9_r0_G (the candidate's R0 half, T = 600) ; S10_r0_nfa (NFA to Q1000 on the as-built model, consumption's foreign-wealth term x1/x3/x10)
#   FWD  T = 200, the S8 arms + the term premium: C (FR-BDF), D (ECB-BASE), E (AUS-M), F (the gap law alone), each MCE then HY
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
say "S9 CHAIN START | $(pmset -g batt | tail -1 | cut -c1-60)"
zsh $D/tools/nu_r0_opts.sh G
( export SL_T=1000 SL_Q=20,40,80,200,400,600,800,1000 SL_CUM=AU_U_GAP   # T = 1600 failed: the R0 no-shock path does not solve past ~Q650 (first chain, 2026-11-26)
  export SL_VARS=AU_NFA_GDP,AU_TBN_GDP,AU_TB_EFF,AU_INC_OUT_GAP,AU_NFD_L,AU_HH_COR,AU_S_GAP,AU_S_BAR,AU_I_GAP,AU_U_GAP,AU_PQ,AU_B_G
  export SL_DIF=AU_NFA_GDP,AU_TBN_GDP,AU_TB_EFF,AU_INC_OUT_GAP,AU_NFD_L,AU_S_GAP,AU_S_BAR,AU_I_GAP,AU_U_GAP,AU_B_G
  zsh $D/tools/sw_run.sh S10_r0_nfa none "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;eps_c" "as built:|wealth x3:au_c_nfa=0.0591|wealth x10:au_c_nfa=0.197" )
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;step:res_AU_TP=0.25"
for o in C D E F; do
  for g in MCE HY; do
    S9_OPT=$o NU_REGIME=$g zsh $D/tools/nu_run.sh S9_${o}_${(L)g}_T200 opt 200 "$ARMS"
  done
done
say "S9 CHAIN END | $(pmset -g batt | tail -1 | cut -c1-60)"
