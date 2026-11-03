#!/bin/zsh
# fwv_chain.sh -- row FWV on the NW clone (its joint = the live record 0cc9c7a598a0): commit the clone state, apply_FWV.py, syntax, ROW SCREEN, R0 arms
# (main calibration and the super-excluded sensitivity by COMPARM_SET), three-regime class table, scoreboard. Touches nothing live. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/household_net_worth_2026-11-03; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/nw; C=$SCR/AUSPAC; EV=$P/evidence/fwv; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "FWV CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=mon_100bp,fisc_1pct_rho09_ruleoff_neerw,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
say "FWV CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git -C $REPO hash-object auspac/model/consumption_joint.mod) | clone blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt; cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/auspac/aux/three_regime_pin.txt $REPO/auspac/aux/lr_pin.txt $C/auspac/aux/
(cd $C && git add -A auspac data research >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m "NW record state" >/dev/null 2>&1)
python3 $P/tools/apply_FWV.py --root $C >> $LOG 2>&1 || stop "apply"
(cd $C && git diff --stat) >> $LOG
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check"
say "---- $(date '+%H:%M:%S') ROW SCREEN"
( cd $C && SCREEN_RECORD_CT=$EV/record_class_table.txt zsh auspac/run_screen.sh FWV > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG; cp $C/auspac/gates/pf_gates_auspac_report.txt $EV/ 2>/dev/null
grep -qE "ROW SCREEN FWV: (PASS|STOP at S6)" $EV/screen.log || stop "the screen did not reach S6 (read screen.log)"
for V in main:"" nosuper:"au_fw_ve=-0.09516,au_fw_vb=-0.00076"; do
  T=${V%%:*}; S=${V#*:}; mkdir -p $SCR/fwv_$T/dump
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$SCR/fwv_$T COMPARM_SUFFIX=$T COMPARM_DUMP=$SCR/fwv_$T/dump COMPARM_SET="$S" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$C/auspac/model'); comparator_arms_probe" > $EV/arms_$T.log 2>&1
  say "[$(date '+%H:%M:%S')] arms $T: $(tail -1 $SCR/fwv_$T/comparator_arms_report_$T.txt | cut -c1-80)"
done
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/class_table.log 2>&1 ); cp $C/auspac/probes/class_table_report.txt $EV/fwv_class_table.txt
( cd $C && python3 auspac/aux/check_three_regime.py > $EV/three_regime.txt 2>&1 ); grep -E "^ *D[0-9]'?:|SCOREBOARD:" $EV/three_regime.txt | cut -c1-200 >> $LOG
cp $C/auspac/model/consumption_joint.mod $SCR/fwv_joint.mod; say "clone joint blob $(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod)"
say "FWV CHAIN: DONE $(date '+%H:%M:%S')"
