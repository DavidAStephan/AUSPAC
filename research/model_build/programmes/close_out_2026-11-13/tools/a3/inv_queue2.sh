#!/bin/zsh
# inv_queue2.sh -- programme A3, group INV, second round (after the first queue's read): the candidate combination at the data's point
# for the stock term (0.35), with and without the level gap, read on the GLOBAL supply arm as well, and the capital stock's path after a
# rate shock on each (does the stock rebuild). One MATLAB at a time. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
Q=$E/inv_queue2.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
C=eps_i,eps_g,eps_c,eps_eff_bar,eps_tot_perm,eps_wdr,eps_pop_bar,eps_s
LR=eps_i,eps_pop_bar_B,eps_eff_bar,eps_eff_wdr,eps_part_bar,eps_tot_perm
dev() {
  local L=$1; shift
  env DEV_MCE=1 DEV_PATCH=$T/dev_patch_inv.py DEV_CERTS=$C DEV_LR_ARMS=$LR DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  cp $WS/auspac/probes/lr_neutrality_report.txt $E/${L}_lr_R0_report.txt 2>/dev/null
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
  ( cd $WS/auspac/model && env IV_EXO=res_AU_I_GAP:0.25,res_bs_i_gap:0.25 IV_T=200 IV_Q="4 8 12 20 40 60 80 100 160 200" IV_TAG=$L IV_VARS=log:AU_KB_NM,log:AU_IB_NM,log:AU_YER,AU_Q_GAP \
      IV_OUT=$E/${L}_eps_i_stock.txt caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$P/tools'); irf_vars" > $E/${L}_eps_i_stock.log 2>&1 )
  say "$L stock after +100 bp: $(grep 'AU_KB_NM' $E/${L}_eps_i_stock.txt 2>/dev/null | tail -1 | cut -c1-200)"
}
say "INV QUEUE 2 START"
dev INV0b INV_F1_W=0 INV_F2_PSI=0 INV_F3_PHI=0
dev INVF1b INV_PATCHES=f1
dev INVF23c INV_PATCHES=f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35
dev INVA35 INV_PATCHES=f1,f2,f3 INV_F2_FORM=q INV_F2_PSI=0.35
dev INVA60 INV_PATCHES=f1,f2,f3 INV_F2_FORM=q INV_F2_PSI=0.6
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "INV QUEUE 2 END"
