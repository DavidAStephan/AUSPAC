#!/bin/zsh
# sp_m3_clone.sh -- ROW SP.M3 (PREREG_SP_M3.md): the mortgage rate's history on RBA F5, a clone of the LIVE tree (record 8a4325e931fd).
# Pilot, C1 (no declaration change), P1 (AU_I_LH = data/4; the law with its residual), then the ROW SCREEN (R284). Stops at the first
# failed bar. One MATLAB at a time; judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/simulation_properties_2026-10-13
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/7ab4ba38-f722-408b-b49c-839cf04e6e2a/scratchpad/spm3_clone; C=$SCR/AUSPAC
M=/Applications/MATLAB_R2026a.app/bin/matlab; EV=$P/evidence/sp_m3/clone; mkdir -p $EV; LOG=$EV/clone_chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "SP.M3 CLONE: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "SP.M3 CLONE START $(date '+%m-%d %H:%M:%S') | record blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp "$REPO/.gitignore" "$C/.gitignore"
(cd $C && git init -q . 2>/dev/null && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
python3 $P/apply_SP_M3.py --root $C/auspac >> $LOG 2>&1 || stop "apply M3"
say "---- $(date '+%H:%M:%S') PILOT in the clone"
( cd $C && $M -batch "run('$C/auspac/run_pilot.m')" > $EV/clone_pilot.log 2>&1 )
grep -h "ROW SP.M3" $EV/clone_pilot.log | sort -u | cut -c1-200 >> $LOG
grep -q "PILOT: ABORTED" $EV/clone_pilot.log && { grep -B2 -A8 "PILOT: ABORTED" $EV/clone_pilot.log | head -14 >> $LOG; stop "PILOT: ABORTED"; }
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate not ALL PASS"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/decl_diff.py $REPO/auspac/model/consumption_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -h "^C1 " $EV/c1_decl_diff.txt | head -4 >> $LOG
grep -E "^C1 (var|varexo|parameters) " $EV/c1_decl_diff.txt | grep -qv "added \[\] | removed \[\]" && stop "C1: a declaration changed"
python3 - $C/auspac/data/dbase_updated.mat $REPO/data/mortgage_rate_q.csv <<'PY' >> $LOG 2>&1 || stop "P1"
import sys, csv, numpy as np, scipy.io as sio
d = sio.loadmat(sys.argv[1]); n = [str(x[0]) for x in d['NAMES__'].ravel()]; D = d['DATA__']; g = lambda v: D[:, n.index(v)].astype(float)
y0 = int(str(d['INIT__'][0])[:4]); q0 = int(str(d['INIT__'][0])[-1]); N = D.shape[0]; q = [(y0 + (q0 - 1 + i) // 4, (q0 - 1 + i) % 4 + 1) for i in range(N)]
M = {(int(r['date'][:4]), int(r['date'][-1])): float(r['mortgage_rate_ann_pct']) / 4 for r in csv.DictReader(open(sys.argv[2]))}
dat = np.array([M.get(k, np.nan) for k in q]); dd = g('AU_I_LH') - dat; m = np.isfinite(dd); e = np.max(np.abs(dd[m]))
r = g('res_AU_I_LH'); ok = m.sum() >= 120 and e < 1e-10
print(f'P1 AU_I_LH = F5 FILRHLBVS/4: max |diff| {e:.2e} over {m.sum()} q; REPORTED res_AU_I_LH mean {np.mean(r[1:]):+.4f} sd {np.std(r[1:]):.4f}')
print('P1: PASS' if ok else 'P1: STOP'); sys.exit(0 if ok else 1)
PY
for b in financial dwelling consumption; do say "  $b block report (clone vs record):"; diff <(grep -hiE "native|launch|const|_y0|gx0|rp0" $REPO/auspac/blocks/${b}_block_report.txt | head -12) <(grep -hiE "native|launch|const|_y0|gx0|rp0" $C/auspac/blocks/${b}_block_report.txt | head -12) | cut -c1-220 >> $LOG; done
(cd $C && git add -A auspac research archive >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m SPM3 >/dev/null 2>&1)
say "---- $(date '+%H:%M:%S') ROW SCREEN (R284) in the clone"
( cd $C && SCREEN_SKIP_PILOT=1 zsh auspac/run_screen.sh SPM3 ) >> $LOG 2>&1
say "SP.M3 CLONE END $(date '+%H:%M:%S')"
