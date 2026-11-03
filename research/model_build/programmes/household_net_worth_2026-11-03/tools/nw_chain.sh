#!/bin/zsh
# nw_chain.sh -- row NW on its clone (nw_clone.sh): apply -> syntax -> ROW SCREEN -> R0 arms (dumps) -> three-regime class table -> scoreboard. Touches nothing live.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/household_net_worth_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/nw; C=$SCR/AUSPAC; EV=$P/evidence/clone; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "NW CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "NW CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod)"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt; cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod
python3 $P/tools/apply_NW.py --root $C >> $LOG 2>&1 || stop "apply"
(cd $C && git diff --stat) >> $LOG
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check (read syntax.log)"
say "---- $(date '+%H:%M:%S') ROW SCREEN in the clone"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh NWS > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -qE "ROW SCREEN NWS: (PASS|STOP at S6)" $EV/screen.log || stop "the screen did not reach S6; no arms or scoreboard (read screen.log)"
mkdir -p $SCR/arms/dump
COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$SCR/arms COMPARM_SUFFIX=NW COMPARM_DUMP=$SCR/arms/dump COMPARM_SET="" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/arms.log 2>&1
say "[$(date '+%H:%M:%S')] arms: $(tail -1 $SCR/arms/comparator_arms_report_NW.txt | cut -c1-80)"; cp $SCR/arms/comparator_arms_report_NW.txt $EV/ 2>/dev/null
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/class_table.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/nw_class_table.txt
( cd $C && python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1 ); grep -E "^ *D[0-9]'?:|SCOREBOARD:|pfgates" $EV/three_regime.txt | cut -c1-200 >> $LOG
cp $C/auspac/model/consumption_joint.mod $EV/nw_joint.mod; diff $EV/record_joint.mod $EV/nw_joint.mod > $EV/joint_diff.txt; say "joint differing lines: $(grep -c '^<' $EV/joint_diff.txt)"
say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "NW CHAIN: DONE $(date '+%H:%M:%S')"
