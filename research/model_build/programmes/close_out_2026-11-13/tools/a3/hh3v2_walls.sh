#!/bin/zsh
# hh3v2_walls.sh "LABEL=settings" ... -- the household review's wall trace: the forward walls ALONE on variants of the v2 prototype in the dev
# workspace (the joint the v2 test left, base copy consumption_joint.mod.hh3base). The live tree is not written but for evidence.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/hh3v2/walls; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
J=$WS/auspac/model/consumption_joint.mod; B=$J.hh3base; [ -s $B ] || { say "STOP: no base joint"; exit 1; }
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
for a in "$@"; do
  L=${a%%=*}; S=${a#*=}; cp $B $J
  python3 - "$J" "$S" <<'PY' || { say "STOP: settings did not apply for $L"; exit 1; }
import re, sys
p, s = sys.argv[1], sys.argv[2]; t = open(p, encoding='utf-8').read()
for kv in [x for x in s.split(',') if x.strip()]:
    n, x = kv.split('='); t, k = re.subn(r'(?m)^(' + re.escape(n.strip()) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x.strip() + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k)
open(p, 'w', encoding='utf-8').write(t)
PY
  ( cd $WS && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
  say "$L ($S) walls, run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-120)"
  grep -E "W3E-R WITNESS \(" $EV/${L}_pf_gates.txt | cut -c1-200
  grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, "E(L2)", $13, $NF}'
done
say "HH3 V2 WALLS END"
