#!/bin/zsh
# xt_probe2.sh <label> "<XT_SHOCKS>" -- runs xt_probe2.m in the dev workspace AS xt_fwd_walls.sh LEFT IT; adds the a.xtstep override to the workspace solver hook once.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence; LAB=$1
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { echo "STOP: a MATLAB is running"; exit 1; }
H=$WS/auspac/model/pf_solve_auspac.m
grep -q "X_AU_QTSW" $H || { echo "STOP: the workspace is not the XT workspace"; exit 1; }
if ! grep -q "a.xtstep" $H; then
python3 - $H <<'PY' || { echo "STOP: the override edit failed"; exit 1; }
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read(); a = "oo.exo_simul(a.mlP+1, iqd) = kx*dsh;"; assert t.count(a) == 1
open(p, 'w', encoding='utf-8').write(t.replace(a, a + " if isfield(a, 'xtstep'), oo.exo_simul(a.mlP+1, iqd) = a.xtstep; end;"))
PY
fi
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xt_mce_patch.py XT_WS=$WS XT_OUT=$EV/$LAB.txt XT_SHOCKS="$2" XT_K=-40.63519675 PF_SETUP_CACHE=1
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools'); try, xt_probe2; catch ME, fprintf('XT PROBE 2: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off')); end" > $EV/${LAB}.log 2>&1
grep -E "XT PROBE 2|xt_probe2" $EV/${LAB}.log | cut -c1-200
