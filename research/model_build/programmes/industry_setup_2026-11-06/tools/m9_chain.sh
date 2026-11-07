#!/bin/zsh
# m9_chain.sh -- row M9(a) (ruling R416 item (2); PREREG_ISB.md Addendum K) in a fresh clone of the live tree: clone (nw_clone.sh's recipe, committed once), apply_M9a.py,
# syntax, clone pilot + gate, Check H on the clone (no new failure), m9_t0 on the clone (the record dump is evidence/m9_t0/t0_record.csv), m9_read.py (K0-K4);
# ONLY IF 'M9 T0 BARS: PASS': the row screen M9C1. Judge by tokens, never exit codes. ISB_NO_SCREEN=1 stops after Tier 0.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/m9; C=$SCR/AUSPAC
EV=$P/evidence/m9_clone; mkdir -p $EV; LOG=$EV/chain.log; : >> $LOG
say() { echo "$*" >> $LOG; }; stop() { say "M9 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "M9 CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
say "clone made: blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/apply_M9a.py --root $C >> $LOG 2>&1 || stop "apply_M9a"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW M9a\|ROW SP.H2b2\|MQ-C" $EV/pilot.log | sort -u | cut -c1-260 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | cut -c1-200 >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
(cd $C/auspac && python3 aux/check_identity_histories.py) > $EV/check_H.txt 2>&1; grep -E "UNPINNED|AU_PI_Q_M|CHECK H" $EV/check_H.txt >> $LOG; grep -q "CHECK H: PASS" $EV/check_H.txt || stop "K0 Check H (read check_H.txt)"
say "---- $(date '+%H:%M:%S') m9_t0 clone (the record dump is evidence/m9_t0/t0_record.csv, same model and script)"
$M -batch "addpath('$P/tools'); m9_t0('$C', '$EV/t0_clone.csv')" > $EV/t0_clone.log 2>&1; grep -q "M9 T0 DUMP: DONE" $EV/t0_clone.log || stop "m9_t0 clone"
python3 $P/tools/m9_read.py $P/evidence/m9_t0/t0_record.csv $EV/t0_clone.csv $C $REPO $EV/pilot.log > $EV/m9_t0.txt 2>&1; cat $EV/m9_t0.txt >> $LOG
grep -q "M9 T0 BARS: PASS" $EV/m9_t0.txt || stop "Tier 0 bars (read m9_t0.txt)"
[ "${ISB_NO_SCREEN:-}" = 1 ] && { say "M9 CHAIN: T0 DONE, screen skipped $(date '+%H:%M:%S')"; exit 0; }
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh M9C1 > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -q "ROW SCREEN M9C1: PASS" $EV/screen.log || stop "the screen did not PASS (read screen.log)"
say "M9 CHAIN: DONE $(date '+%H:%M:%S')"
