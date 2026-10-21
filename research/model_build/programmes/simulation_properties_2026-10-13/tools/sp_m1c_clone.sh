#!/bin/zsh
# sp_m1c_clone.sh -- ROW SP.M1c (PREREG_SP_M1c.md), on the SP.M1a clone; derived from sp_h5f_clone.sh: ROW SP.H5F (PREREG_SP_H5F.md): on the SP.H2b3 clone (screened), apply H5F; pilot, C1 (res_AU_P_OIL_USD_L added), P1 (the four histories
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m1c/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M1c CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M1c CLONE START $(date '+%m-%d %H:%M:%S') | M1a clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m1c_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m1c_base_dbase.mat
python3 $P/apply_SP_M1c.py --root $C/auspac >> $LOG 2>&1 || stop "apply M1c"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M1c" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m1c_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the M1c set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (no declaration change)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
tr = g('AU_TR_H_REAL_GAP'); r = g('res_AU_TR_H'); m = np.isfinite(tr)
ok = m.sum() >= 120 and np.std(tr[m]) > 1e-3 and np.max(np.abs(r[np.isfinite(r)])) > 1e-6
print(f'P1 AU_TR_H_REAL_GAP finite {m.sum()} q, sd {np.std(tr[m]):.4f}, last {tr[m][-1]:+.2e} (re-centred at launch); res_AU_TR_H mean {np.nanmean(r):+.4f} sd {np.nanstd(r):.4f} (nonzero: the data overlay landed)')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM1C >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM1C ) >> $LOG 2>&1
say "SP.M1c CLONE END $(date '+%H:%M:%S')"
