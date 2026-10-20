#!/bin/zsh
# sp_h3_clone.sh -- ROW SP.H3 (PREREG_SP_H3.md): on the SP.H2c clone (screened), apply H3; pilot, C1 (AU_PADJ_G, AU_PADJ_IG added), P1 (each nominal
# expenditure component = volume x its IPD on history), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2c_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h3/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H3 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H3 CLONE START $(date '+%m-%d %H:%M:%S') | H2c clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/h2c_joint.mod
python3 $P/apply_SP_H3.py --root $C/auspac >> $LOG 2>&1 || stop "apply H3"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H3\|au_she_gx0\|C-SHE" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/h2c_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the H3 set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    if rem or add != {'varexo': {'AU_PADJ_G', 'AU_PADJ_IG'}}.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the H3 set added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/abs_expenditure_deflators_q.csv $REPO/data/abs_rba/abs_5206_ipd.xlsx <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, datetime, numpy as np, scipy.io as sio, openpyxl
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
X = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(sys.argv[2]))}
col = lambda c: np.array([float(X[k][c]) if k in X and X[k][c] else np.nan for k in q])
rows = list(openpyxl.load_workbook(sys.argv[3], read_only=True)['Data1'].iter_rows(values_only=True)); ids = rows[9]
ser = lambda sid: np.array([{(r[0].year, (r[0].month - 1) // 3 + 1): float(r[ids.index(sid)]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[ids.index(sid)] is not None}.get(k, np.nan) for k in q])
ok = True
for en, vol, ipd, bar in [('AU_EN_G', 'AU_G', col('ipd_g'), True), ('AU_EN_IG', 'AU_IG', col('ipd_ig'), True), ('AU_EN_IB', 'AU_IB', col('ipd_ib'), True),
                          ('AU_EN_M', 'AU_M', col('ipd_m'), True), ('AU_EN_C', 'AU_HH_COR', ser('A2303940R'), False), ('AU_EN_IH', 'AU_IH', col('ipd_ih'), False),
                          ('AU_EN_X', 'AU_X', col('ipd_x'), False)]:
    a = np.log(g(en) / g(vol)) - np.log(ipd); m = np.isfinite(a); sd = np.std(a[m])
    if bar: ok &= (m.sum() >= 120 and sd <= 1e-10)
    print(f'{"P1" if bar else "REPORTED"} log({en}/{vol}) - log IPD: sd {sd:.2e} over {m.sum()} q (a constant iff the history is the IPD)')
gp = np.r_[np.nan, 100 * np.diff(np.log(g('AU_PGDP')))]; gd = np.r_[np.nan, 100 * np.diff(np.log(ser('A2303730T')))]
m = np.array([k >= (1995, 1) for k in q]) & np.isfinite(gp) & np.isfinite(gd)
print(f'REPORTED AU_PGDP vs the ABS GDP IPD A2303730T, 1995Q1..: q/q corr {np.corrcoef(gp[m], gd[m])[0,1]:.3f}, level drift {np.sum(gd[m] - gp[m]):+.2f} log points')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH3 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPH3 ) >> $LOG 2>&1
say "SP.H3 CLONE END $(date '+%H:%M:%S')"
