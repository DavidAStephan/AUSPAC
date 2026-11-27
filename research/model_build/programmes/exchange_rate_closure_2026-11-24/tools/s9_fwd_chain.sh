#!/bin/zsh
# s9_fwd_chain.sh -- PROGRAMME SW, stage S9 (2026-11-26): the FORWARD part of s9_chain.sh alone (its R0 part ran: S9_r0_G, S10_r0_nfa), after
# the gap-form fix of C and D (tools/nu_fwd_opt_patch.py). Writes "S9 CHAIN END" so tools/s10_chain.sh (waiting) starts after it.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
say "S9 FORWARD CHAIN START | $(pmset -g batt | tail -1 | cut -c1-60)"
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;step:res_AU_TP=0.25"
for o in C D E F; do
  for g in MCE HY; do
    S9_OPT=$o NU_REGIME=$g zsh $D/tools/nu_run.sh S9_${o}_${(L)g}_T200 opt 200 "$ARMS"
  done
done
say "S9 CHAIN END | $(pmset -g batt | tail -1 | cut -c1-60)"
