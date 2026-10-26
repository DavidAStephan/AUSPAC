#!/bin/zsh
# sp_h5fb2_clone.sh -- ROW SP.H5F-b re-screen (R348; PREREG_SP_H5F.md Addendum E) on the scratch clone synced to the live HEAD: control pilot, recalibration,
# launch path, FX read; apply_SP_H5Fb.py; pilot; C1; P1; Check H; recalibration + Check RC; row launch path + FX read; clone commit; the ROW SCREEN.
# One MATLAB at a time; tokens, not exit codes. A STOP halts.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
C=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; DYN=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
EV=$P/evidence/sp_h5fb2/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "SP.H5F-b2 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
yup() { grep -h -E '^(YUP_REF|NADD_REF|MUP_REF)=' $C/auspac/parity/rebase_calibration.txt | tr '\n' ' '; }
lc() { ( cd $C && $M -batch "addpath('$DYN'); dynare_config; cd('$C/auspac/model'); addpath('$P/tools/launchdiag'); launch_comp" > $EV/launch_$1.log 2>&1 ); grep -h "^LAUNCH\|^LC " $EV/launch_$1.log | cut -c1-200 >> $LOG; }
fx() { $M -batch "addpath('$P/tools'); sp_ld4_fx('$EV/fx_$1.txt', '$C/auspac')" > $EV/fx_$1.log 2>&1; grep -h "^dAU_E_L\|^AU_S_GAP\|^  persistence" $EV/fx_$1.txt | cut -c1-120 >> $LOG; }
say "SP.H5F-b2 CLONE START $(date '+%m-%d %H:%M:%S') | live HEAD $(git -C $REPO log --oneline -1 | cut -c1-12)"
git -C $C reset -q --hard HEAD && git -C $C clean -qfd auspac >/dev/null 2>&1
git -C $C fetch -q $REPO HEAD && git -C $C reset -q --hard FETCH_HEAD || stop "sync fetch"
( cd $REPO && git ls-files --others --ignored --exclude-standard data | while read f; do [ -f "$C/$f" ] || { mkdir -p "$C/$(dirname "$f")"; cp -p "$f" "$C/$f"; }; done )
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/sync_pilot.log 2>&1 ); grep -q "PILOT: ABORTED" $EV/sync_pilot.log && stop "sync pilot aborted"
grep -h "ROW SP.H2b2: mining\|ROW SP.H5F" $EV/sync_pilot.log | sort -u | cut -c1-220 | sed 's/^/CONTROL /' >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/sync_recal.log 2>&1 )
B=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); L=$(git -C $REPO hash-object $REPO/auspac/model/consumption_joint.mod)
say "synced clone blob $B | live $L"; [ "$B" = "$L" ] || stop "the synced clone is not at the live record"
say "CONTROL calibration: $(yup)"; say "---- CONTROL launch path"; lc control; fx control
cp $C/auspac/model/consumption_joint.mod $EV/base_joint.mod
python3 $P/apply_SP_H5Fb.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.H5F\|ROW SP.H2b2: mining" $EV/clone_pilot.log | sort -u | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $EV/base_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -h "^C1 " $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -E "^C1 (var|varexo|parameters) " $EV/c1_decl_diff.txt | grep -qv "added \[\] | removed \[\]" && stop "C1: a declaration changed"
diff <(grep -E "^ *[a-z_0-9]+ *= *[-+0-9.eE]+ *;" $EV/base_joint.mod) <(grep -E "^ *[a-z_0-9]+ *= *[-+0-9.eE]+ *;" $C/auspac/model/consumption_joint.mod) | grep "^[<>]" | head -20 | sed 's/^/PARAM /' >> $LOG
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/foreign_prices_q.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
F = {(int(r['date'][:4]), int(r['date'][-1])): r for r in csv.DictReader(open(sys.argv[2]))}
col = lambda c: np.array([float(F[k][c]) if k in F and F[k][c] else np.nan for k in q]); dl = lambda x: np.r_[np.nan, np.diff(x)]
w = np.array([k >= (1995, 1) for k in q]); ok = True
for lab, v, dat in [('PCM_F', 'AU_PCM_F_L', col('pf_tp') - 0.5*np.arange(N)), ('E_L', 'AU_E_L', -col('twi_nom') - 0.125*np.arange(N))]:
    dd = dl(g(v)) - dl(dat); m = w & np.isfinite(dd); e = np.max(np.abs(dd[m])); ok &= (m.sum() >= 120 and e < 1e-10)
    print(f'P1 {lab:6s} d{v} = d data: max |diff| {e:.2e} over {m.sum()} q')
for v in ['res_AU_PCM_F_L', 'res_AU_E_L']:
    x = g(v)[w]; x = x[np.isfinite(x)]; print(f'REPORTED {v:20s} mean {x.mean():+.4f} sd {x.std():.4f} (1995Q1..)')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
( cd $C && python3 auspac/aux/check_identity_histories.py ) 2>&1 | tail -1 >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/clone_recal.log 2>&1 ); ( cd $C && python3 auspac/aux/check_rebase_calibration.py ) 2>&1 | tail -1 >> $LOG
grep -q "CHECK RC: PASS" <(cd $C && python3 auspac/aux/check_rebase_calibration.py 2>&1) || stop "Check RC not PASS"
say "ROW calibration: $(yup)"; say "---- ROW launch path"; lc row; fx row
(cd $C && git add -A auspac >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPH5FB2 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh SPH5FB2 ) >> $LOG 2>&1
say "SP.H5F-b2 CLONE END $(date '+%H:%M:%S')"
