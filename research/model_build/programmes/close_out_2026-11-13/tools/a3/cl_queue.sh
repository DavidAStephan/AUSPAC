#!/bin/zsh
# cl_queue.sh -- programme A3, group CL: the data tests, the dev-tier runs and the path probes of specs/a3/CL.md, one MATLAB at a time.
# Each run's console goes to evidence/a3/; the queue's own log is evidence/a3/cl_queue.log. Not scoreable.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/close_out_2026-11-13; T=$P/tools/a3; E=$P/evidence/a3; mkdir -p $E
cd $REPO; source auspac/aux/auspac_env.sh; WS=${AUSPAC_DEV_WS:-$HOME/AUSPAC_devws}
Q=$E/cl_queue.log; : > $Q; say() { echo "[$(date '+%H:%M:%S')] $*" >> $Q; }
pgrep -f MATLAB_R2026a > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
REC=$WS/devcache/record_$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)_R200_M100_R0MCE_all.csv
dev() {   # $1 label, rest: env assignments
  local L=$1; shift
  env DEV_MCE=1 DEV_PATHS=$E/${L}_paths.txt "$@" caffeinate -dims zsh auspac/run_dev.sh $L > $E/tierD_$L.txt 2>&1
  local V=$(ls -t $WS/auspac/ledger/logs/DEV_${L}_*_v1.csv 2>/dev/null | head -1)
  [ -n "$V" ] && cp $V $E/${L}_panel.csv
  say "$L: $(grep 'DEV PANEL DIFF:\|STOP\|did not finish' $E/tierD_$L.txt | tail -1 | cut -c1-160) | $(grep 'LR NEUTRALITY PROBE' $E/tierD_$L.txt | tail -1 | cut -c1-120)"
}
probe() {   # $1 label, rest: env assignments for cl_ws_run.sh
  local L=$1; shift
  env "$@" caffeinate -dims zsh $T/cl_ws_run.sh $L > $E/CLW_$L.txt 2>&1; say "probe $L: $(tail -1 $E/CLW_$L.txt | cut -c1-140)"
}
say "CL QUEUE START"
( cd auspac/blocks && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$T'); cl_hours_rw_t0" > $E/cl_hours_rw_t0.log 2>&1 ); say "hours data test: $(tail -1 $E/cl_hours_rw_t0.log | cut -c1-120)"
LRT=eps_pop_bar_B,eps_part_bar,eps_hours_bar,eps_ustar_A,eps_eff_bar
dev CLF7N DEV_LR_ARMS=$LRT CL_F7_WAGE=0 DEV_PATCH=$T/dev_patch_cl_f7.py
python3 $T/cl_csv_exact.py $REC $E/CLF7N_panel.csv > $E/CLF7N_exact.txt 2>&1; say "CLF7N exact: $(tail -1 $E/CLF7N_exact.txt | cut -c1-160)"
# the consumption data test wants the workspace on the RECORD joint: cl_ws_run leaves it there, run_dev does not; restore by hand
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
( cd $WS/auspac/model && caffeinate -dims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); addpath('$T'); cl_consumption_t0" > $E/cl_consumption_t0.log 2>&1 ); say "consumption data test: $(tail -1 $E/cl_consumption_t0.log | cut -c1-120)"
dev CLF7W DEV_LR_ARMS=$LRT CL_F7_WAGE=1 DEV_PATCH=$T/dev_patch_cl_f7.py
python3 $T/cl_csv_exact.py $REC $E/CLF7W_panel.csv > $E/CLF7W_exact.txt 2>&1; say "CLF7W exact: $(tail -1 $E/CLF7W_exact.txt | cut -c1-160)"
dev CLF7WD DEV_LR_ARMS=$LRT CL_F7_GAP=diff DEV_PATCH=$T/dev_patch_cl_f7.py
dev CLLM DEV_PATCH=$T/dev_patch_cl_lmkt.py
dev CLF12 DEV_SET="au_c_dsr=0,au_c_dep=0"
dev CLRWH DEV_SET="au_n_rw=-0.1379062"
dev CLF5S DEV_SET="au_kappa_nwy=0" DEV_LR_ARMS=eps_eff_bar,eps_tot_perm,eps_wdr_perm,eps_pop_bar_B
A="eps_pop_bar:AU_POP_L+AU_NSUP_L+AU_LSUP_L:0.01:level;eps_part_bar:AU_NSUP_L+AU_LSUP_L:0.01:level;eps_hours_bar:AU_LSUP_L:0.01:level;eps_ustar:AU_UBAR:-1:level;eps_eff_bar:AU_EFF_L:0.01:level;eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res;eps_g:res_AU_G:0.043798265:res"
probe CLF7P CL_PATCH=$T/dev_patch_cl_f7.py CLA_REGIMES=R0,MCE CLA_ARMS="$A" CLA_VARS="log:AU_HH_COR,x100:AU_WT_H_REAL_GAP,log:AU_HH_DIR,x100:AU_ELS_L,x100:AU_Y_GAP,log:AU_YER,AU_U"
probe CLLMP CL_PATCH=$T/dev_patch_cl_lmkt.py CLA_REGIMES=R0,MCE CLA_ARMS="eps_g:res_AU_G:0.043798265:res;eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res" CLA_VARS="log:AU_L_MKT,AU_U,x100:AU_Y_GAP,x100:AU_YHAT_NM_DEM,log:AU_YER"
W="eps_w:res_AU_W:0.01:res"; V="log:AU_W,log:AU_PQ_NM,x100:AU_RW_L,log:AU_L_MKT,x100:AU_L_TARGET,AU_U,lsh,log:AU_YER,log:AU_HH_COR,AU_I_GAP"
probe CLW1 CL_SET="au_n_rw=-0.1379062" CLA_REGIMES=R0,MCE CLA_ARMS="$W" CLA_VARS="$V"
probe CLF12P CL_SET="au_c_dsr=0,au_c_dep=0" CLA_REGIMES=R0,MCE CLA_ARMS="eps_i:res_AU_I_GAP+res_bs_i_gap:0.25:res;eps_tp:res_AU_TP:0.25:res" CLA_Q="1 2 3 4 5 6 8 10 12 15 16 18 20 24 30 40" CLA_VARS="log:AU_HH_COR,AU_DSR_GAP,AU_DEP_INC_GAP,log:AU_YER"
cp auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod
say "CL QUEUE END"
