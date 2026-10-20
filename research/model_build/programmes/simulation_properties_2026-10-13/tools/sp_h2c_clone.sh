#!/bin/zsh
# sp_h2c_clone.sh -- ROW SP.H2c (PREREG_SP_H2c.md): the CPI food and energy components and the consumption deflator on the ABS data, a clone of the LIVE
# tree (record 6780f56a54b5). Pilot, C1 (two exogenous added), P1 (the overlays equal the data), then the ROW SCREEN (R284). Stops at the first
# failed bar. One MATLAB at a time; judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2c_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_h2c/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.H2c CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.H2c CLONE START $(date '+%m-%d %H:%M:%S') | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_H2c.py --root $C/auspac >> $LOG 2>&1 || stop "apply H2c"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H2c" $EV/clone_pilot.log | sort -u | cut -c1-200 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
python3 - $EV/c1_decl_diff.txt <<'PY' >> $LOG 2>&1 || stop "C1: a declaration changed beyond the H2c set"
import re, sys
t = open(sys.argv[1]).read(); ok = True
for m in re.finditer(r"C1 (\S+)\s+record \d+ clone \d+ \| added \[(.*?)\] \| removed \[(.*?)\]", t):
    add = set(re.findall(r"'(\w+)'", m.group(2))); rem = set(re.findall(r"'(\w+)'", m.group(3)))
    exp = {'varexo': {'res_AU_PI_AU_FOOD', 'res_AU_PI_AU_EN'}}
    if rem or add != exp.get(m.group(1), set()): ok = False
    print(f'C1 {m.group(1)}: added {sorted(add)} removed {sorted(rem)}')
print('C1: PASS (only the H2c set added)' if ok else 'C1: STOP'); sys.exit(0 if ok else 1)
PY
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/abs_cpi_components_q.csv $REPO/data/abs_rba/abs_5206_ipd.xlsx <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, datetime, numpy as np, scipy.io as sio, openpyxl
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
C = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(sys.argv[2]))}
col = lambda c: np.array([float(C[k][c]) if k in C else np.nan for k in q]); dl = lambda x: np.r_[np.nan, 100 * np.diff(np.log(x))]
rows = list(openpyxl.load_workbook(sys.argv[3], read_only=True)['Data1'].iter_rows(values_only=True)); j = rows[9].index('A2303940R')
hf = {(r[0].year, (r[0].month - 1) // 3 + 1): float(r[j]) for r in rows[10:] if isinstance(r[0], datetime.datetime) and r[j] is not None}
w = np.array([k >= (1995, 1) for k in q]); ok = True
for lab, lhs, dat in [('food   AU_PI_AU_FOOD', g('AU_PI_AU_FOOD'), dl(col('food'))),
                      ('energy AU_PI_AU_EN', g('AU_PI_AU_EN'), 0.50 * dl(col('fuel')) + 0.35 * dl(col('elec')) + 0.15 * dl(col('gas'))),
                      ('C defl AU_PI_C', g('AU_PI_C'), dl(np.array([hf.get(k, np.nan) for k in q])))]:
    dd = lhs - dat; m = w & np.isfinite(dd); e = np.max(np.abs(dd[m])); ok &= (m.sum() >= 120 and e < 1e-10)
    print(f'P1 {lab:22s} = data: max |diff| {e:.2e} over {m.sum()} q')
for v in ['res_AU_PI_AU_FOOD', 'res_AU_PI_AU_EN', 'res_AU_PI_C', 'res_AU_PQ_C']:
    x = g(v)[w]; x = x[np.isfinite(x)]; print(f'REPORTED {v:18s} mean {x.mean():+.4f} sd {x.std():.4f} (1995Q1..)')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
for b in fiscal prices; do say "  $b block report (clone vs record):"; diff <(grep -hiE "native|launch|const|_y0|gx0|rp0" $REPO/auspac/blocks/${b}_block_report.txt | head -12) <(grep -hiE "native|launch|const|_y0|gx0|rp0" $C/auspac/blocks/${b}_block_report.txt | head -12) | cut -c1-220 >> $LOG; done
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH2C >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPH2C ) >> $LOG 2>&1
say "SP.H2c CLONE END $(date '+%H:%M:%S')"
