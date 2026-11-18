#!/bin/zsh
# a3_queue3.sh -- programme A3, third dev-tier round (2026-11-18): (1) the level gap in the BUSINESS companion only, on the investment candidate
# (scale term + q term 0.35); (2) the market capital-deepening variants, which failed to compile twice (Dynare folds a literal 0* away, so the
# reference exogenous was still unread; the patch now keeps it read at a zero parameter). One MATLAB at a time. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
Q=$E/a3_queue3.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
dev() {   # $1 label, rest: env assignments (DEV_CERTS, DEV_LR_ARMS, DEV_PATCH, ...)
  local L=$1; shift
  env DEV_MCE=1 DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  cp $WS/auspac/probes/lr_neutrality_report.txt $E/${L}_lr_R0_report.txt 2>/dev/null
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
}
iv() {
  local G=$1; shift
  ( cd $WS/auspac/model && env "$@" IV_TAG=$G IV_OUT=$E/${G}.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); irf_vars" > $E/${G}.log 2>&1 )
  say "irf_vars $G: $(tail -1 $E/${G}.txt 2>/dev/null | cut -c1-160)"
}
rw() {
  local V=log:AU_W,log:AU_PQ_NM,AU_PQ_O,AU_KDEEP,AU_RW_L,log:AU_KH,log:AU_KB_NM,log:AU_K,AU_PI_AU
  iv ${1}_eff IV_EXO=AU_EFF_L:0.01 IV_HOLD=1 IV_T=200 IV_Q="1 4 8 20 40 80 120 160 200" IV_VARS=$V
  iv ${1}_pop IV_EXO=AU_POP_L:0.01,AU_NSUP_L:0.01,AU_LSUP_L:0.01 IV_HOLD=1 IV_T=200 IV_Q="1 4 8 20 40 80 120 160 200" IV_VARS=$V
}
say "A3 QUEUE 3 START"
CI=eps_i,eps_g,eps_c,eps_eff_bar,eps_tot_perm,eps_wdr,eps_pop_bar,eps_s; LI=eps_i,eps_pop_bar_B,eps_eff_bar,eps_eff_wdr,eps_part_bar,eps_tot_perm
dev INVA35ib DEV_CERTS=$CI DEV_LR_ARMS=$LI DEV_PATCH=$T/dev_patch_inv.py INV_PATCHES=f1,f2,f3 INV_F1_LAWS=ib INV_F2_FORM=q INV_F2_PSI=0.35
CP=eps_i,eps_c,eps_g,eps_s,eps_pQ_nm,eps_eff_bar,eps_pop_bar,eps_tot_perm,eps_wdr; LP=eps_pop_bar_B,eps_part_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_pibar_perm
dev PRKDmdINV DEV_CERTS=$CP DEV_LR_ARMS=$LP DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual PR_WITH_INV=1 INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35; rw PRKDmdINV
dev PRKDm1INV DEV_CERTS=$CP DEV_LR_ARMS=$LP DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mkt1 PR_WITH_INV=1 INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35
dev PRKDmd DEV_CERTS=$CP DEV_LR_ARMS=$LP DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual; rw PRKDmd
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "A3 QUEUE 3 END"
