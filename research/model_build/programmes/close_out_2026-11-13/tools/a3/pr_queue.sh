#!/bin/zsh
# pr_queue.sh -- programme A3, group PR: the data tests and the dev-tier runs of specs/a3/PR.md section 6, one MATLAB at a time.
# Each run's console goes to evidence/a3/; the queue's own log is evidence/a3/pr_queue.log. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
Q=$E/pr_queue.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
C=eps_i,eps_c,eps_g,eps_s,eps_pQ_nm,eps_eff_bar,eps_pop_bar,eps_tot_perm,eps_wdr
LR=eps_pop_bar_B,eps_part_bar,eps_ustar_A,eps_eff_bar,eps_eff_wdr,eps_pibar_perm
dev() {   # $1 label, rest: env assignments
  local L=$1; shift
  env DEV_MCE=1 DEV_CERTS=$C DEV_LR_ARMS=$LR DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
}
iv() {   # $1 tag, rest: env for irf_vars; runs on the joint the last dev run left in the workspace
  local G=$1; shift
  ( cd $WS/auspac/model && env "$@" IV_TAG=$G IV_OUT=$E/${G}.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); irf_vars" > $E/${G}.log 2>&1 )
  say "irf_vars $G: $(tail -1 $E/${G}.txt 2>/dev/null | cut -c1-160)"
}
rw() {    # the real-wage paths on two permanent supply arms, on the joint in the workspace; $1 = tag
  local V=log:AU_W,log:AU_PQ_NM,AU_PQ_O,AU_KDEEP,AU_RW_L,log:AU_KH,log:AU_KB_NM,log:AU_K,AU_PI_AU
  iv ${1}_eff IV_EXO=AU_EFF_L:0.01 IV_HOLD=1 IV_T=200 IV_Q="1 4 8 20 40 80 120 160 200" IV_VARS=$V
  iv ${1}_pop IV_EXO=AU_POP_L:0.01,AU_NSUP_L:0.01,AU_LSUP_L:0.01 IV_HOLD=1 IV_T=200 IV_Q="1 4 8 20 40 80 120 160 200" IV_VARS=$V
}
gst() {   # the sustained GST step on the joint in the workspace; $1 = tag
  iv ${1}_step IV_SET="au_tau_gst_rho=1" IV_EXO=res_pq_taugst:0.01 IV_T=200 IV_Q="1 2 4 8 20 40 80 200" IV_VARS=AU_TAU_GST_GAP,AU_P_C_L,AU_PI_C,AU_PI_AU,log:AU_VN_NM,log:AU_TLS_N,log:AU_PROPN,log:AU_HH_COR,AU_YH_DIS_REP,AU_B_G
}
say "PR QUEUE START"
( cd auspac/blocks && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$T'); pr_import_deflator_t0" > $E/pr_import_deflator_t0.log 2>&1 ); say "import deflator data test: $(tail -1 $E/pr_import_deflator_t0.log | cut -c1-120)"
( cd auspac/blocks && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$T'); pr_gst_t0" > $E/pr_gst_t0.log 2>&1 ); say "GST data test: $(tail -1 $E/pr_gst_t0.log | cut -c1-120)"
dev PRKD0 DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=whole; rw PRKD0
dev PRKDwd DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=wholedual
dev PRKDm1 DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mkt1
dev PRKDmd DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual; rw PRKDmd
dev PRKDmdINV DEV_PATCH=$T/dev_patch_pr_kdeep.py PR_KD_FORM=mktdual PR_WITH_INV=1 INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1; rw PRKDmdINV
dev PRHAT0 DEV_SET="au_pq_hat_tw=0,au_pq_pitar=0.3818730924325614"
dev PRGST0 DEV_PATCH=$T/dev_patch_pr_gst.py PR_GST_FORM=record DEV_SKIP_LR=1; gst PRGST0
dev PRGST1 DEV_PATCH=$T/dev_patch_pr_gst.py PR_GST_FORM=lvl DEV_SKIP_LR=1; gst PRGST1
dev PRGST2 DEV_PATCH=$T/dev_patch_pr_gst.py PR_GST_FORM=lvl PR_GST_SR=0.42 DEV_SKIP_LR=1; gst PRGST2
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "PR QUEUE END"
