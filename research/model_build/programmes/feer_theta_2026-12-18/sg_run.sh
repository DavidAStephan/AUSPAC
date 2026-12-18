#!/bin/zsh
# sg_run.sh (2026-12-18, register 1.-1257 follow-up): xn_run.sh with the evidence written to the FT programme; the probe is still ../export_level_nfa_2026-11-27/tools/xn_solve.m
# xn_run.sh (from programme SW's sw_run.sh) <label> <target> "<shock>;<shock>;..." ["<set>|<set>|..."] -- PROGRAMME SW (2026-11-24, ../DESIGN.md): R0 reads in the DEV WORKSPACE.
#   (2026-11-27, investigation of the exports level and an FRB/US-style NFA term, register 1.-1212: the probe is xn_solve.m, sw_solve.m with "&"-joined shocks and the base level printed)
#   target  ugap | nfa | none  (sw_solve.m's SL_TARGET; ugap and nfa apply sw_slv_patch.py, the generic equilibrium shift)
#   sets    sw_solve.m's SL_SETS, 'label:name=v,name=v|...' (parameter variants applied after the compile; the no-shock path re-run under each)
#   SW_PATCHES (optional env): space-separated option patches, each run as `python3 <patch> <workspace joint>` BEFORE the solve patch.
# The live tree is read only (rsync live -> workspace each run); evidence goes to ../evidence/<label>.txt. One MATLAB at a time; judged by the token.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; D=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$LIVE/research/model_build/programmes/feer_theta_2026-12-18/evidence
LAB=$1; TGT=$2; SHK=$3; SETS=${4:-}
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod
for pt in ${=SW_PATCHES:-}; do python3 $pt $J || { echo "$LAB: patch $pt failed"; exit 1; }; done
[ "$TGT" = none ] || python3 $LIVE/research/model_build/programmes/exchange_rate_closure_2026-11-24/tools/sw_slv_patch.py $J || { echo "$LAB: the solve patch failed"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh; cd auspac/model
export SL_IMP=$LIVE/auspac/probes/class_table_report.txt SL_OUT=$EV/$LAB.txt SL_SHOCKS=$SHK SL_SETS=$SETS SL_TARGET=$TGT SL_Q=${SL_Q:-4,8,20,40,80,200,400}
export SL_VARS=${SL_VARS:-AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_I_GAP,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_TB_GAP,AU_INC_OUT_GAP,AU_YER,AU_HH_COR,AU_IB,AU_X,AU_M}
export SL_DIF=${SL_DIF:-AU_U_GAP,AU_Y_GAP,AU_PI_GAP_TAR,AU_I_GAP,AU_S_BAR,AU_S_GAP,AU_NFA_GDP,AU_TB_GAP,AU_INC_OUT_GAP}   # overridable since the 2026-11-25 deep read (stages/S4.md)
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$WS/auspac'); addpath(auspac_paths('dynare')); addpath('$D/tools'); xn_solve" > $EV/$LAB.log 2>&1
grep -q "XN SOLVE: DONE" $EV/$LAB.log || { echo "$LAB: NOT MEASURED"; grep -n "rror" $EV/$LAB.log | tail -4 | cut -c1-220; exit 1; }   # the token of THIS run's log
echo "[$(date '+%H:%M:%S')] $LAB: DONE"; grep -E "^== |SOLVED:|UNSOLVED:|SCORE" $SL_OUT | cut -c1-230
