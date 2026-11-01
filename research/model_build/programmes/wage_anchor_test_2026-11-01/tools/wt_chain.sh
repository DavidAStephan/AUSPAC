#!/bin/zsh
# wt_chain.sh -- row WT (PREREG.md Addendum B): clone -> apply -> syntax -> ROW SCREEN -> C1 -> launch read, then STOP without touching the live tree. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/wage_anchor_test_2026-11-01; T0=$REPO/research/model_build/programmes/pibar_leg_t0_2026-11-01
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/wt; C=$SCR/AUSPAC
EV=$P/evidence/wt; mkdir -p $EV; LOG=$EV/chain_a.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "WT CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO; say "WT CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod)"
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data; rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' $REPO/research/$RD/ $C/research/$RD/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
( cd $REPO/auspac/model && PT1_OUT=$EV/tail_record.csv $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$T0/tools'); pt1_tail" > $EV/tail_record.log 2>&1 ); cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
python3 $P/apply_WT.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -); CHG=$CHG
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check (read syntax.log)"
say "---- $(date '+%H:%M:%S') ROW SCREEN in the clone"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh WT > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG
cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/clone_pf_gates_report.txt 2>/dev/null; cp $C/auspac/parity/rebase_calibration.txt $EV/clone_rebase_calibration.txt 2>/dev/null
python3 $REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/decl_diff.py $EV/record_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1
grep -q "ROW SCREEN WT: PASS" $EV/screen.log || stop "the row screen did not PASS (read screen.log)"
( cd $C && zsh auspac/run_sector_probe.sh > $EV/sector.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1; python3 auspac/aux/check_io_account.py -v >> $LOG 2>&1 )
( cd $C/auspac/model && PT1_OUT=$EV/tail_clone.csv $M -batch "addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); addpath('$T0/tools'); pt1_tail" > $EV/tail_clone.log 2>&1 )
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "WT CHAIN: DONE $(date '+%H:%M:%S')"
