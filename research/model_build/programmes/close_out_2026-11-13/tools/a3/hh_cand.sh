#!/bin/zsh
# hh_cand.sh <label> "<name=value,...>" -- the household review's SLOW checks on a shortlisted option (the principal, 2026-11-19: "yes"): in the dev
# workspace, on a fresh copy of the live tree with the parameters set on the joint (and the non-property-income dev patch when HH_NP=0):
#   (1) the forward walls alone (W1, W2, W3e host by host, the witness under R452), on the live launch calibration (a workspace read);
#   (2) the long-run rows in R0 on ALL EIGHTEEN arms, compared row by row with the record's long-run report (A3F4's): which R0 rows change verdict.
# A read, not a landing. One MATLAB at a time. Evidence evidence/a3/hh/cand/.
set -u
L=${1:?label}; S=${2:-}
LIVE=/Users/davidstephan/Documents/AUSPAC; WS=$HOME/AUSPAC_devws; P=$LIVE/research/model_build/programmes/close_out_2026-11-13; EV=$P/evidence/a3/hh/cand; mkdir -p $EV
say() { echo "[$(date '+%H:%M:%S')] $*"; }
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
J=$WS/auspac/model/consumption_joint.mod; cmp -s $LIVE/auspac/model/consumption_joint.mod $J || { say "STOP: the workspace joint is not the live joint"; exit 1; }
python3 - "$J" "$S" <<'PY'
import re, sys
p, s = sys.argv[1], sys.argv[2]; t = open(p, encoding='utf-8').read()
for kv in [x for x in s.split(',') if x.strip()]:
    n, x = kv.split('='); t, k = re.subn(r'(?m)^(' + re.escape(n.strip()) + r'\s*=\s*)[^;]+;', lambda m: m.group(1) + x.strip() + ';', t); assert k == 1, '%s: %d assignment lines' % (n, k)
    print('set %s = %s' % (n.strip(), x.strip()))
open(p, 'w', encoding='utf-8').write(t)
PY
[ "${HH_NP:-1}" = 0 ] && { HH_NP=0 python3 $P/tools/a3/hh_dev_patch_np.py $J || exit 1; }
say "CAND $L: joint $(git -C $LIVE hash-object $J | cut -c1-12) (live $(git -C $LIVE hash-object auspac/model/consumption_joint.mod | cut -c1-12)); set: ${S:-none}; non-property income: $([ "${HH_NP:-1}" = 0 ] && echo yes || echo no)"
cd $WS; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
( cd $WS && env PF_SETUP_CACHE=1 caffeinate -ims $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gates_only.m')" > $EV/${L}_pfg.log 2>&1 ); cp $WS/auspac/gates/pf_gates_auspac_report.txt $EV/${L}_pf_gates.txt
say "forward walls (run stamp $(grep -m1 'run stamp' $EV/${L}_pf_gates.txt | cut -c12-31)): $(grep -E 'WALL W1 |WALL W2 |WALL W3e|^PF GATES' $EV/${L}_pf_gates.txt | tr '\n' '|' | cut -c1-300)"
grep -E "W3E-R WITNESS \(" $EV/${L}_pf_gates.txt | cut -c1-200
grep -E "^    AU_[A-Z_]+ +ec [0-9.]+ rho1" $EV/${L}_pf_gates.txt | awk '{print "   ", $1, $4, $5, $6, $7, $NF}'
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
( cd $WS && MINI_REGIMES=R0 MINI_ARMS=$ARMS caffeinate -ims zsh auspac/run_mini.sh HHCAND_${L} > $EV/${L}_lr_mini.log 2>&1 )
cp $WS/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_R0_report.txt 2>/dev/null
say "R0 long-run rows, eighteen arms: $(grep -h 'LR NEUTRALITY PROBE' $EV/${L}_lr_R0_report.txt | tail -1 | cut -c1-170)"
python3 - $LIVE/auspac/probes/lr_neutrality_report.txt $EV/${L}_lr_R0_report.txt <<'PY'
import sys
def rows(f):
    d = {}
    for l in open(f, encoding='utf-8'):
        if l.lstrip().startswith('LRROW') and '| R0 ' in l:
            c = [x.strip() for x in l.split('|')]; d[(c[1], c[2], c[4])] = (c[-1].split()[0], c[-2], c[6])
    return d
a, b = rows(sys.argv[1]), rows(sys.argv[2])
new = [(k, a[k], b[k]) for k in b if k in a and b[k][0] == 'FAIL' and a[k][0] != 'FAIL']; heal = [(k, a[k], b[k]) for k in b if k in a and a[k][0] == 'FAIL' and b[k][0] != 'FAIL']
print('  R0 rows: record %d (%d FAIL), candidate %d (%d FAIL) | newly failing %d | no longer failing %d' % (len(a), sum(v[0] == 'FAIL' for v in a.values()), len(b), sum(v[0] == 'FAIL' for v in b.values()), len(new), len(heal)))
for k, x, y in new: print('    NEW FAIL  %-4s %-15s %-22s target %s: record %s -> candidate %s' % (k[0], k[1], k[2], x[2], x[1], y[1]))
for k, x, y in heal: print('    healed    %-4s %-15s %-22s target %s: record %s -> candidate %s' % (k[0], k[1], k[2], x[2], x[1], y[1]))
PY
say "CAND $L END"
