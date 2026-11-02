#!/bin/zsh
# ct_chain.sh -- TEST ROW CT: clone of the live tree -> apply -> syntax -> pilot -> recalibration -> R0 arms on the variants. Touches nothing live. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/consumption_target_test_2026-11-02; HERE=$REPO/research/comparators/comparator_overlays_2026-09-29
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; DY=/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/ct; C=$SCR/AUSPAC
EV=$P/evidence/clone; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "CT CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
ARMS=oil_10pct_8q_ruleoff_neerw,oil_10pct_sustained_fxfix_neerw,mon_100bp,fisc_1pct_rho09_ruleoff_neerw,wdr_1pct_rho09_ruleoff_neerw,fx_10pct_8q_ruleoff,costpush_1pct_ruleoff_neerw,prod_1pct_phased_ruleoff_neerw
cd $REPO; say "CT CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
# Base: the row FW clone, screened and recalibrated (register §1.-1116): FW is not landed, its launch-path bar was missed; the test stands on the right fuel weight.
FWC=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/fw/AUSPAC
[ -f $FWC/auspac/auspac_fuel_lookup.m ] || stop "no FW clone"
rm -rf $SCR; mkdir -p $SCR; cp -R $FWC $C
(cd $C && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m fw >/dev/null 2>&1)
$M -batch "addpath('$DY'); dynare_config; addpath('$REPO/research/model_build/programmes/dwelling_value_row_2026-11-02/tools'); setenv('DV_A','$REPO/auspac/data/dbase_updated.mat'); setenv('DV_B','$C/auspac/data/dbase_updated.mat'); dv_hist" > $EV/fw_hist.log 2>&1
grep -h "^DV HIST" $EV/fw_hist.log | cut -c1-200 >> $LOG
cp $C/auspac/model/consumption_joint.mod $EV/record_joint.mod
run_arms() { # label, SET string, tree
  COMPARM_ONLY=$ARMS COMPARM_REGIMES=R0 COMPARM_OUTDIR=$EV/$1 COMPARM_SUFFIX=$1 COMPARM_DUMP=$EV/$1/dump COMPARM_SET="$2" $M -batch "addpath('$DY'); addpath('$HERE'); cd('$3/auspac/model'); comparator_arms_probe" > $EV/$1.log 2>&1
  say "[$(date '+%H:%M:%S')] arms $1: $(tail -1 $EV/$1/comparator_arms_report_$1.txt | cut -c1-80)"
}
mkdir -p $EV/rec/dump $EV/A/dump $EV/B/dump $EV/C/dump
run_arms rec "" $C
python3 $P/apply_CT.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
CHG=$(cd $C && git diff --name-only -- '*.m'; cd $C && git ls-files -o --exclude-standard -- '*.m'); CHG=$(echo "$CHG" | sed "s#^#$C/#" | paste -sd, -)
$M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('%s:%d %s\n',fs{i},e(j).line,e(j).message); n=n+1; end, end; fprintf('SYNTAX CHECK: %d issue(s)\n',n);" > $EV/syntax.log 2>&1
grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 )
grep -q "PILOT: ABORTED" $EV/pilot.log && stop "PILOT ABORTED (read pilot.log)"
grep -h "^PILOT GATE" $C/auspac/gates/pilot_gate_report.txt >> $LOG; grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "pilot gate"
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py 2>&1 | tail -1 | cut -c1-200 >> $LOG )
cp $C/auspac/model/consumption_joint.mod $EV/ct_joint.mod; diff $EV/record_joint.mod $EV/ct_joint.mod > $EV/joint_diff.txt; say "joint differing lines: $(grep -c '^<' $EV/joint_diff.txt)"
run_arms A "" $C
run_arms B "au_c_tg=0" $C
run_arms C "au_c_tg=0,au_ctw_on=1" $C
say "CT CHAIN: DONE $(date '+%H:%M:%S')"
