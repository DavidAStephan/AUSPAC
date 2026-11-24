#!/bin/zsh
# rv_inv_walls.sh <label> "name=value,..." [patch.py] -- THE INVESTIGATION OF RULING R468 (2026-11-23): the FORWARD WALLS ALONE (W1, W2, W3e) on the live joint model
# with parameter overrides, in the DEV WORKSPACE (the live tree is read only). No pilot (a pilot would re-estimate the overrides away), no launch
# re-calibration: a screen-grade read, as the row screen's W3e leg. About 20 minutes on a cached setup, about an hour otherwise.
set -u
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/rv
L=$1; SET=$2; PATCH=${3:-}; REC=$EV/RVL1_pf_gates.txt   # PATCH: an equation patch for the workspace joint, applied before the overrides
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
J=$WS/auspac/model/consumption_joint.mod
[[ -n "$PATCH" ]] && { python3 $PATCH $J || { say "STOP: the patch failed"; exit 1; }; }
python3 - "$J" "$SET" <<'PY' || { say "STOP: the override failed"; exit 1; }
import re, sys
p, s = sys.argv[1], sys.argv[2]; t = open(p, encoding='utf-8').read()
for kv in s.split(','):
    n, v = kv.split('='); rx = re.compile(r'(?m)^(\s*' + re.escape(n.strip()) + r'\s*=\s*)([^;]+)(;)'); m = rx.findall(t)
    assert len(m) == 1, '%s: %d assignment line(s)' % (n, len(m)); t = rx.sub(lambda q: q.group(1) + v.strip() + q.group(3), t); print('  %s: %s -> %s' % (n.strip(), m[0][1], v.strip()))
open(p, 'w', encoding='utf-8').write(t)
PY
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
say "$L joint $(git hash-object $J | cut -c1-12) (live $(git hash-object $LIVE/auspac/model/consumption_joint.mod | cut -c1-12)); overrides: $SET"
( env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 )
grep -q "PF GATES: ABORTED" $EV/${L}_pfg.log && { say "$L: PF GATES ABORTED"; grep -A3 "PF GATES: ABORTED" $EV/${L}_pfg.log | cut -c1-200; exit 1; }
cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
say "$L walls (run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-200)"
grep -E "^  PE_MCE_" $EV/${L}_pf_gates.txt | cut -c1-110
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $9, $11, $13, $NF}'
say "$L screen reader: $(python3 $LIVE/auspac/aux/screen_w3e_read.py $EV/${L}_pf_gates.txt $REC 2>&1 | tail -1 | cut -c1-260)"
say "RV INV WALLS END"
