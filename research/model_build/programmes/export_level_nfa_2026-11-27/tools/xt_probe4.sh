#!/bin/zsh
# xt_probe4.sh <label> -- runs xt_probe4.m in the dev workspace as xt_chain4.sh left it (the XT4 workspace with the a.xtstep override).
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence; LAB=$1
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
H=$WS/auspac/model/pf_solve_auspac.m
grep -q "a.xtstep" $H || { echo "STOP: the workspace has no xtstep override"; exit 1; }
grep -q "^au_nfw_on = 1;" $WS/auspac/model/consumption_joint_mce.mod || { echo "STOP: the workspace is not the XT4 workspace"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xt_mce_patch.py XT_WS=$WS XT_OUT=$EV/$LAB.txt XT_K=-40.63519675 PF_SETUP_CACHE=1
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools'); try, xt_probe4; catch ME, fprintf('XT PROBE 4: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off')); end" > $EV/${LAB}.log 2>&1
grep -E "XT PROBE 4|xt_probe4" $EV/${LAB}.log | cut -c1-300
