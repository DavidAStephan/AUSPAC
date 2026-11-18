#!/bin/zsh
# inv_queue.sh -- programme A3, group INV: the data test and the dev-tier runs of specs/a3/INV.md section 6, one MATLAB at a time.
# Each run's console goes to evidence/a3/tierD_<label>.txt; the queue's own log is evidence/a3/inv_queue.log. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh
Q=$E/inv_queue.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
C=eps_i,eps_g,eps_c,eps_eff_bar,eps_tot_perm,eps_wdr,eps_pop_bar,eps_s
LR=eps_i,eps_pop_bar_B,eps_eff_bar,eps_tot_perm,eps_pibar_perm
dev() {   # $1 label, rest: env assignments
  local L=$1; shift
  env DEV_MCE=1 DEV_PATCH=$T/dev_patch_inv.py DEV_CERTS=$C DEV_LR_ARMS=$LR DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
}
uchold() {   # the F3 algebra check on the joint the last dev run left in the workspace: a held user-cost residual, T = 400
  ( cd ${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}/auspac/model && env IV_EXO=res_AU_RKB_GAP:0.01 IV_HOLD=1 IV_T=400 IV_TAG=$1 IV_VARS=log:AU_KB_NM,AU_RKB_GAP,log:AU_YER \
      IV_OUT=$E/$1_uc_hold.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); irf_vars" > $E/$1_uc_hold.log 2>&1 )
  say "$1 user-cost hold: $(tail -2 $E/$1_uc_hold.txt 2>/dev/null | tr '\n' ' ' | cut -c1-200)"
}
say "INV QUEUE START"
( cd auspac/blocks && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$T'); inv_stock_t0" > $E/inv_stock_t0.log 2>&1 ); say "data test: $(tail -1 $E/inv_stock_t0.log | cut -c1-120)"
dev INV0 INV_F1_W=0 INV_F2_PSI=0 INV_F3_PHI=0; uchold INV0
dev INVF1 INV_PATCHES=f1
dev INVF1qd INV_PATCHES=f1 INV_F1_S=0
dev INVF3 INV_PATCHES=f3; uchold INVF3
dev INVF23a INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35
dev INVF23b INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=1; uchold INVF23b
dev INVALL INV_PATCHES=f1,f2,f3 INV_F2_FORM=q INV_F2_PSI=1
say "INV QUEUE END"
