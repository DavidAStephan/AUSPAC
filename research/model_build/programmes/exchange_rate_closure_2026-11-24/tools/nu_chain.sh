#!/bin/zsh
# nu_chain.sh <T> -- PROGRAMME SW, stage S8 (2026-11-26; ../stages/S8.md): the stripped-down forward nominal UIP against the model of record, the
# same ten arms as stages S6/S7 (four temporary, six permanent), one MATLAB at a time, each run judged by its own token (nu_run.sh):
#   S8_nu_mce_T<T> / S8_ab_mce_T<T>   the nominal UIP / the model of record, MCE;   S8_nu_hy_T<T> / S8_ab_hy_T<T>   the same in HY
set -u
T=$1; R=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24/tools/nu_run.sh
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1"
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
say "S8 CHAIN START T=$T | $(pmset -g batt | tail -1 | cut -c1-60)"
NU_REGIME=MCE zsh $R S8_nu_mce_T$T nu $T "$ARMS"
NU_REGIME=MCE zsh $R S8_ab_mce_T$T asbuilt $T "$ARMS"
NU_REGIME=HY  zsh $R S8_nu_hy_T$T nu $T "$ARMS"
NU_REGIME=HY  zsh $R S8_ab_hy_T$T asbuilt $T "$ARMS"
say "S8 CHAIN END | $(pmset -g batt | tail -1 | cut -c1-60)"
