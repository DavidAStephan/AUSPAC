#!/bin/zsh
# xt_probe.sh <label> [XT_K] [XT_SOLVE horizon] -- runs xt_probe.m in the dev workspace AS xt_fwd_walls.sh LEFT IT (no sync, no re-patch). One MATLAB at a time; token XT PROBE: DONE.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence; LAB=$1
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
grep -q "X_AU_QTSW" $WS/auspac/model/pf_solve_auspac.m || { echo "STOP: the workspace is not the XT workspace"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xt_mce_patch.py XT_WS=$WS XT_OUT=$EV/$LAB.txt XT_K=${2:--41.9212} XT_SOLVE=${3:-} PF_SETUP_CACHE=1
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools'); try, xt_probe; catch ME, fprintf('XT PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off')); end" > $EV/${LAB}.log 2>&1
grep -E "XT PROBE|xt_probe:" $EV/${LAB}.log | cut -c1-200
