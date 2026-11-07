#!/bin/zsh
# is_chain.sh -- programme IS (PREREG_IS.md) in a fresh clone of the live tree: clone (nw_clone.sh's recipe, committed once), apply_IS.py, syntax, clone
# pilot + gate, is_t0 on the record and the clone, is_read.py (P1-P5); ONLY IF 'IS T0 BARS: PASS': the row screen. Judge by tokens, never exit codes.
# IS_RESUME=t0 skips clone/apply/pilot (the clone exists); IS_NO_SCREEN=1 stops after Tier 0.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/industry_setup_2026-11-06
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/353c7fe1-402e-4e17-b93f-70f561a67c68/scratchpad/is; C=$SCR/AUSPAC
EV=$P/evidence/is_clone; mkdir -p $EV; LOG=$EV/chain.log; : >> $LOG
say() { echo "$*" >> $LOG; }; stop() { say "IS CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "IS CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
if [ "${IS_RESUME:-}" != t0 ]; then
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
mkdir -p $C/research/comparators/comparator_overlays_2026-09-29; cp $REPO/research/comparators/comparator_overlays_2026-09-29/twin_arm_map.csv $C/research/comparators/comparator_overlays_2026-09-29/
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
say "clone made: blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
python3 $P/tools/apply_IS.py --root $C >> $LOG 2>&1 || stop "apply_IS"
(cd $C && git diff --stat) >> $LOG
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
CHG=$(cd $C && { git diff --name-only -- '*.m'; git ls-files --others --exclude-standard -- '*.m'; } | sed "s#^#$C/#" | paste -sd, -),$C/auspac/auspac_ref_year.m,$C/auspac/nmk_io_contents.m
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW IS\|reference year FOUND" $EV/pilot.log | sort -u | cut -c1-260 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
grep -q "reference year FOUND = 2023-24" $EV/pilot.log || stop "P0: the reference year is not 2023-24"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
fi
say "---- $(date '+%H:%M:%S') is_t0 record + clone"
$M -batch "addpath('$P/tools'); is_t0('$REPO', '$EV/t0_record.csv')" > $EV/t0_record.log 2>&1; grep -q "IS T0 DUMP: DONE" $EV/t0_record.log || stop "is_t0 record"
$M -batch "addpath('$P/tools'); is_t0('$C', '$EV/t0_clone.csv')" > $EV/t0_clone.log 2>&1; grep -q "IS T0 DUMP: DONE" $EV/t0_clone.log || stop "is_t0 clone"
python3 $P/tools/is_read.py $EV/t0_record.csv $EV/t0_clone.csv $C > $EV/is_t0.txt 2>&1; cat $EV/is_t0.txt >> $LOG
grep -q "IS T0 BARS: PASS" $EV/is_t0.txt || stop "Tier 0 bars (read is_t0.txt)"
[ "${IS_NO_SCREEN:-}" = 1 ] && { say "IS CHAIN: T0 DONE, screen skipped $(date '+%H:%M:%S')"; exit 0; }
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh IS > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -q "ROW SCREEN IS: PASS" $EV/screen.log || stop "the screen did not PASS (read screen.log)"
say "IS CHAIN: DONE $(date '+%H:%M:%S')"
