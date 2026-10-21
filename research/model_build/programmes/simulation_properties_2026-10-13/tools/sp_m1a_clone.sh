#!/bin/zsh
# sp_m1a_clone.sh -- ROW SP.M1a (PREREG_SP_M1a.md), on the SP.M3 clone; derived from sp_h5f_clone.sh: ROW SP.H5F (PREREG_SP_H5F.md): on the SP.H2b3 clone (screened), apply H5F; pilot, C1 (res_AU_P_OIL_USD_L added), P1 (the four histories
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m1a/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M1a CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M1a CLONE START $(date '+%m-%d %H:%M:%S') | M3 clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m1a_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m1a_base_dbase.mat
python3 $P/apply_SP_M1a.py --root $C/auspac >> $LOG 2>&1 || stop "apply M1a"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M1a" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m1a_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the M1a set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {'varexo': {'res_AU_WEALTH'}}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only res_AU_WEALTH added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/household_bs_q.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
B = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(sys.argv[2]))}
col = lambda c: np.array([float(B[k][c]) if k in B and B[k][c] else np.nan for k in q])
w = np.array([k >= (1995, 1) for k in q]); ok = True
for v, c in [('AU_D2Y_GAP', 'd2y_gap'), ('AU_DSR_GAP', 'dsr_gap'), ('AU_FWSTOCK_GAP', 'fw_gap'), ('AU_WEALTH_GAP', 'wealth_gap')]:
    dd = g(v) - col(c); m = w & np.isfinite(dd); e = np.max(np.abs(dd[m])); ok &= (m.sum() >= 120 and e < 1e-10)
    print(f'P1 {v:16s} = data {c}: max |diff| {e:.2e} over {m.sum()} q')
for v in ['res_AU_D2Y', 'res_AU_DSR', 'res_AU_FW', 'res_AU_WEALTH']:
    x = g(v)[w]; x = x[np.isfinite(x)]; print(f'REPORTED {v:14s} mean {x.mean():+.4f} sd {x.std():.4f}')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM1A >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM1A ) >> $LOG 2>&1
say "SP.M1a CLONE END $(date '+%H:%M:%S')"
