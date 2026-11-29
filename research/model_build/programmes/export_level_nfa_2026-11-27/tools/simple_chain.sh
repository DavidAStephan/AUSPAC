#!/bin/zsh
# simple_chain.sh -- STEP 2b: four simpler equilibrium rates. R0 to Q1000 (XR5), then the forward walls of each (XS6a-d). Dev workspace; tokens.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; D=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$D/evidence
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $LIVE
while pgrep -f 'MATLAB_R2026[a]' > /dev/null; do /bin/sleep 20; done
A="au_theta_rer_com=0.40,au_pcib_theta=0,au_wd_on=0"
SL_T=1000 SL_Q=4,8,20,40,80,200,400,1000 zsh $D/tools/xn_run.sh XR5 none "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;perm:AU_EFF_L=0.01;eps_g;eps_i;eps_s" "as built:|a commodity trade integral:$A|b commodity trade:$A,au_em_a=0|c commodity integral:$A,au_theta_feer=0|d commodity only:$A,au_em_a=0,au_theta_feer=0" > $EV/XR5_run.out 2>&1
say "XR5: $(grep -c 'SCORE' $EV/XR5.txt 2>/dev/null) score lines; $(tail -1 $EV/XR5_run.out | cut -c1-80)"
zsh $D/tools/xs_simple.sh XS6a "$A"
zsh $D/tools/xs_simple.sh XS6b "$A,au_em_a=0"
zsh $D/tools/xs_simple.sh XS6c "$A,au_theta_feer=0"
zsh $D/tools/xs_simple.sh XS6d "$A,au_em_a=0,au_theta_feer=0"
say "SIMPLE CHAIN END"
