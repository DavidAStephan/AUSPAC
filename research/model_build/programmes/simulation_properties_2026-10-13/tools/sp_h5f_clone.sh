#!/bin/zsh
# sp_h5f_clone.sh -- ROW SP.H5F (PREREG_SP_H5F.md): on the SP.H2b3 clone (screened), apply H5F; pilot, C1 (res_AU_P_OIL_USD_L added), P1 (the four histories
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2b3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h5f/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H5F CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H5F CLONE START $(date '+%m-%d %H:%M:%S') | H2b3 clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/h2b3_joint.mod
python3 $P/apply_SP_H5F.py --root $C/auspac >> $LOG 2>&1 || stop "apply H5F"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H5F\|ROW SP.H2b2: mining" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/h2b3_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the H5F set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {'varexo': {'res_AU_P_OIL_USD_L'}}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the H5F set added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/foreign_prices_q.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
F = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(sys.argv[2]))}
col = lambda c: np.array([float(F[k][c]) if k in F and F[k][c] else np.nan for k in q]); dl = lambda x: np.r_[np.nan, np.diff(x)]
w = np.array([k >= (1995, 1) for k in q]); ok = True
for lab, v, dat in [('oil', 'AU_P_OIL_USD_L', col('oil_usd_real')), ('fuel', 'AU_P_FUEL_USD_L', col('fuel_usd_real')), ('PCM_F', 'AU_PCM_F_L', col('pf_tp')), ('E_L', 'AU_E_L', -col('twi_nom'))]:
    dd = dl(g(v)) - dl(dat); m = w & np.isfinite(dd); e = np.max(np.abs(dd[m])); ok &= (m.sum() >= 120 and e < 1e-10)
    print(f'P1 {lab:6s} d{v} = d data: max |diff| {e:.2e} over {m.sum()} q')
for v in ['res_AU_P_OIL_USD_L', 'res_AU_P_FUEL_USD_L', 'res_AU_PCM_F_L', 'res_AU_E_L']:
    x = g(v)[w]; x = x[np.isfinite(x)]; print(f'REPORTED {v:20s} mean {x.mean():+.4f} sd {x.std():.4f} (1995Q1..)')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH5F >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPH5F ) >> $LOG 2>&1
say "SP.H5F CLONE END $(date '+%H:%M:%S')"
