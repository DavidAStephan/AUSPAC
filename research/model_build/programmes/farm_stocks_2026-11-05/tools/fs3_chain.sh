#!/bin/zsh
# fs3_chain.sh -- programme FS row FS3 (R414; PREREG_FS3.md) on the clone apply_FS3.py has already been applied to (FS3_CLONE). Order: syntax, clone pilot +
# gate, fs3_t0 on the record and on the clone, fs3_read.py (P4-P6); ONLY IF 'FS3 T0 BARS: PASS': the row screen. Judge by tokens, never exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/farm_stocks_2026-11-05
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
C=${FS3_CLONE:?}; EV=$P/evidence/fs3; mkdir -p $EV; LOG=$EV/chain.log; : >> $LOG
say() { echo "$*" >> $LOG; }; stop() { say "FS3 CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "FS3 CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
(cd $C && git diff --stat) >> $LOG
if [ "${FS3_RESUME:-}" != t0 ]; then
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') clone pilot"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -h "ROW FS3" $EV/pilot.log | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT: ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
fi
say "---- $(date '+%H:%M:%S') fs3_t0 record + clone"
$M -batch "addpath('$P/tools'); fs3_t0('$REPO', '$EV/t0_record.csv')" > $EV/t0_record.log 2>&1; grep -q "FS3 T0 DUMP: DONE" $EV/t0_record.log || stop "fs3_t0 record"
$M -batch "addpath('$P/tools'); fs3_t0('$C', '$EV/t0_clone.csv')" > $EV/t0_clone.log 2>&1; grep -q "FS3 T0 DUMP: DONE" $EV/t0_clone.log || stop "fs3_t0 clone"
python3 $P/tools/fs3_read.py $EV/t0_record.csv $EV/t0_clone.csv > $EV/fs3_t0.txt 2>&1; cat $EV/fs3_t0.txt >> $LOG
grep -q "FS3 T0 BARS: PASS" $EV/fs3_t0.txt || stop "Tier 0 bars (read fs3_t0.txt)"
[ "${FS3_NO_SCREEN:-}" = 1 ] && { say "FS3 CHAIN: T0 DONE, screen skipped $(date '+%H:%M:%S')"; exit 0; }
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_SKIP_PILOT=1 SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh FS3 > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -q "ROW SCREEN FS3: PASS" $EV/screen.log || stop "the screen did not PASS (read screen.log)"
say "FS3 CHAIN: DONE $(date '+%H:%M:%S')"
