#!/bin/zsh
# rv_slv.sh <label> "<shock>;<shock>;..." -- THE SOLVED LONG-RUN LEVEL, A PROTOTYPE (2026-11-24): R0, in the DEV WORKSPACE on a copy of the live joint with
# rv_slv_patch.py applied (the live tree is read only; evidence goes to evidence/a3/rv/slv_<label>.txt). Shock syntax: solved_level_probe.m.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
LAB=$1; SHK=$2
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
python3 $P/tools/a3/rv_slv_patch.py $WS/auspac/model/consumption_joint.mod || { echo "$LAB: the patch failed"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
export SL_IMP=$LIVE/auspac/probes/class_table_report.txt SL_OUT=$EV/slv_$LAB.txt SL_SHOCKS=$SHK
export SL_VARS=${SL_VARS:-AU_U_GAP,AU_YER,AU_HH_COR,AU_X_NR,AU_M,AU_S_BAR,AU_S_GAP,AU_I_GAP,AU_PI_GAP_TAR,AU_NFA_GDP}
export SL_DIF=AU_FEER_L,AU_ABS_L,AU_U_GAP,AU_S_BAR,AU_S_GAP,AU_I_GAP,AU_PI_GAP_TAR,AU_NFA_GDP
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$P/tools/a3'); solved_level_probe" > $EV/slv_$LAB.log 2>&1
grep -q "SOLVED LEVEL: DONE" $EV/slv_$LAB.log || { echo "$LAB: NOT MEASURED"; tail -6 $EV/slv_$LAB.log | cut -c1-220; exit 1; }   # the token of THIS run's log
echo "[$(date '+%H:%M:%S')] $LAB: $(head -1 $SL_OUT | cut -c1-150)"
