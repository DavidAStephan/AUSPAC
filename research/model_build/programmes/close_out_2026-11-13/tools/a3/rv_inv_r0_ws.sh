#!/bin/zsh
# rv_inv_r0_ws.sh <label> <patch.py> [name=value,...] -- as rv_inv_r0.sh, for a variant that edits an EQUATION: it runs in the DEV WORKSPACE on a copy of
# the live joint model with the patch applied (the live tree is read only; evidence goes to evidence/a3/rv/).
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
LAB=$1; PATCH=$2; SET=${3:-}
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
python3 $PATCH $WS/auspac/model/consumption_joint.mod || { echo "$LAB: the patch failed"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
export SD_IMP=$LIVE/auspac/probes/class_table_report.txt SD_CERTS=${SD_CERTS:-eps_tot_perm} SD_Q=${SD_Q:-4,12,20,40,80,120,200,300,400} SD_OUT=$EV/inv_r0_$LAB.txt SD_SET=$SET
export SD_VARS=${SD_VARS:-AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_PIBAR,AU_I_GAP,AU_PV_I,AU_I10Y_GAP,AU_RKB_GAP,AU_S_GAP,AU_S_BAR,AU_HH_COR,AU_IB,AU_IH,AU_X,AU_M,AU_W,AU_PQ,AU_RW_L,AU_NFA_GDP}
export SD_DIF=AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_PIBAR,AU_PV_I,AU_I_GAP,AU_I10Y_GAP,AU_RKB_GAP,AU_S_GAP,AU_S_BAR,AU_RW_L,AU_NFA_GDP
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$P/tools/a3'); shock_dump_probe" > $EV/inv_r0_$LAB.log 2>&1
grep -q "SHOCK DUMP: DONE" $EV/inv_r0_$LAB.log || { echo "$LAB: NOT MEASURED"; tail -5 $EV/inv_r0_$LAB.log | cut -c1-200; exit 1; }
echo "[$(date '+%H:%M:%S')] $LAB (patch $(basename $PATCH); $SET): $(head -1 $SD_OUT | cut -c1-150)"
