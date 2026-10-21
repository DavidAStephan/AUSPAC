#!/bin/zsh
# sp_m4_clone.sh -- ROW SP.M4 (PREREG_SP_M4.md), on the H5F-a clone (H2b3 + H5F-a); derived from sp_h5f_clone.sh: ROW SP.H5F (PREREG_SP_H5F.md): on the SP.H2b3 clone (screened), apply H5F; pilot, C1 (res_AU_P_OIL_USD_L added), P1 (the four histories
# move with the data), then the ROW SCREEN. One MATLAB at a time; tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/sph2b3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m4/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M4 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M4 CLONE START $(date '+%m-%d %H:%M:%S') | H5F-a clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $C/auspac/model/consumption_joint.mod $EV/m4_base_joint.mod; cp $C/auspac/data/dbase_updated.mat $EV/../m4_base_dbase.mat
python3 $P/apply_SP_M4.py --root $C/auspac >> $LOG 2>&1 || stop "apply M4"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M4" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/m4_base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -h "^C1 " $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -E "^C1 (var|varexo|parameters) " $EV/c1_decl_diff.txt | grep -qv "added \[\] | removed \[\]" && stop "C1: a declaration changed"
python3 - $C/auspac/data/dbase_updated.mat $EV/../m4_base_dbase.mat $REPO/data/manual_data_quarterly.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
def ld(p):
    d = sio.loadmat(p); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; return (lambda v: D[:, n.index(v)].astype(float)), d
g, d = ld(sys.argv[1]); g0, _ = ld(sys.argv[2])
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = len(g('AU_I_AU')); q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
man = {}
for r in csv.DictReader(open(sys.argv[3])):
    if r['au_cash_rate']: man[(int(r['date'][:4]), (int(r['date'][5:7]) - 1) // 3 + 1)] = float(r['au_cash_rate']) / 4
cr = np.array([man.get(k, np.nan) for k in q]); dd = g('AU_I_AU') - cr; m = np.isfinite(dd)
ib = g('AU_IBAR'); lr = ib[1:] - (0.985 * ib[:-1] + 0.015 * 1.0491); ig = g('AU_I_GAP') - g0('AU_I_GAP'); ok = True
e1 = np.max(np.abs(dd[m])); e2 = np.max(np.abs(lr)); e3 = np.nanmax(np.abs(ig)); ok = m.sum() > 120 and e1 <= 1e-10 and e3 <= 1e-12
print(f'P1 AU_I_AU = cash rate/4: max |diff| {e1:.2e} over {m.sum()} q; AU_I_GAP vs the base clone: {e3:.1e}')
print(f'REPORTED anchor law residual (rounded constants) {e2:.1e}; AU_IBAR first {ib[0]:.4f} launch {ib[-1]:.4f}')
for v in ['AU_PV_I', 'AU_I_LH']:
    x = g(v) - g0(v); f = np.isfinite(x); print(f'REPORTED {v} change: max |.| {np.max(np.abs(x[f])):.4f}, first {x[f][0]:+.4f}, launch {x[f][-1]:+.4f}')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM4 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM4 ) >> $LOG 2>&1
say "SP.M4 CLONE END $(date '+%H:%M:%S')"
