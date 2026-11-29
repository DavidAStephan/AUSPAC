#!/bin/zsh
# step2_chain.sh -- STEP 2 (2026-11-28, after row LG, register 1.-1215): can the two remaining calibrated legs go? Dev workspace only.
#   XR4  R0 to Q1000, four variants; XRD4 Tier D (class panel + four LR arms); XS4 the forward walls. One MATLAB at a time; tokens.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; D=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$D/evidence
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
cd $LIVE
SL_T=1000 SL_Q=4,8,20,40,80,200,400,1000 zsh $D/tools/xn_run.sh XR4 none "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;perm:AU_EFF_L=0.01;eps_g;eps_i;eps_s" "as built:|integral only:au_wd_on=0,au_pcib_theta=0|no commodity leg:au_pcib_theta=0|no world-demand leg:au_wd_on=0" > $EV/XR4_run.out 2>&1
say "XR4: $(grep -c 'SCORE' $EV/XR4.txt 2>/dev/null) score lines; $(tail -1 $EV/XR4_run.out | cut -c1-120)"
DEV_SET="au_wd_on=0,au_pcib_theta=0" caffeinate -ims zsh auspac/run_dev.sh XRD4 > $EV/XRD4_dev.out 2>&1; cp $HOME/AUSPAC_devws/auspac/probes/lr_neutrality_report.txt $EV/XRD4_lr_R0_report.txt 2>/dev/null
say "XRD4: $(grep 'R0 SCREEN DIFF\|LR NEUTRALITY PROBE' $EV/XRD4_dev.out | cut -c1-150 | tr '\n' '|')"
zsh $D/tools/xs4_integral_only.sh
say "STEP 2 CHAIN END"
