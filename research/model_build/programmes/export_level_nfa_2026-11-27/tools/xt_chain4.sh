#!/bin/zsh
# xt_chain4.sh -- restore the XT4 workspace (walls XT8 = a reproduction of XT4 at the solved value), then the dg-path read xt_probe3.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/export_level_nfa_2026-11-27; EV=$P/evidence
XT_K=-40.63519675 zsh $P/tools/xt_fwd_walls.sh XT8
H=$WS/auspac/model/pf_solve_auspac.m
python3 - $H <<'PY' || { echo "STOP: the override edit failed"; exit 1; }
import sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p; t = open(p, encoding='utf-8').read(); a = "oo.exo_simul(a.mlP+1, iqd) = kx*dsh;"; assert t.count(a) == 1
if 'a.xtstep' not in t:
    open(p, 'w', encoding='utf-8').write(t.replace(a, a + " if isfield(a, 'xtstep'), oo.exo_simul(a.mlP+1, iqd) = a.xtstep; end;"))
PY
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
export NU_PY=$(command -v python3) NU_MCE_PATCH=$P/tools/xt_mce_patch.py XT_WS=$WS XT_OUT=$EV/XT9_dgpath.txt XT_X=-3.87295 XT_K=-40.63519675 PF_SETUP_CACHE=1
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$P/tools'); try, xt_probe3; catch ME, fprintf('XT PROBE 3: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off')); end" > $EV/XT9_dgpath.log 2>&1
grep -E "XT PROBE 3|xt_probe3" $EV/XT9_dgpath.log | cut -c1-300
echo "XT CHAIN4 END"
