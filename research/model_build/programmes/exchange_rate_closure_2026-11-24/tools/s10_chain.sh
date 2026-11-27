#!/bin/zsh
# s10_chain.sh -- PROGRAMME SW, stage S10 (2026-11-26): the forward candidate (S8's stripped nominal UIP) with consumption's foreign-wealth
# term at x3 (au_c_nfa 0.0591), MCE and HY, T = 200, the S9 arms: do the permanent demand arms settle inside the horizon, and where?
# Waits for the S9 chain to end (one MATLAB at a time); each run judged by its own token (tools/nu_run2.sh).
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24
until grep -q "S9 CHAIN END" $D/evidence/S9_chain.out 2>/dev/null; do sleep 30; done
while pgrep -f 'MATLAB_R2026[a]' > /dev/null; do sleep 10; done
echo "[$(date '+%m-%d %H:%M:%S')] S10 CHAIN START"
ARMS="eps_i;eps_c;step:res_AU_PQ_NM=0.01;eps_g;eps_tot_perm;perm:AU_WDR_L=0.01;perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;step:res_AU_TP=0.25"
for g in MCE HY; do
  NU_SET="au_c_nfa=0.0591" NU_REGIME=$g zsh $D/tools/nu_run2.sh S10_nu_${(L)g}_T200_w3 nu 200 "$ARMS"
done
echo "[$(date '+%m-%d %H:%M:%S')] S10 CHAIN END"
