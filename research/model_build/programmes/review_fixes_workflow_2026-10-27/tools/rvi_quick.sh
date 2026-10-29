#!/bin/zsh
# rvi_quick.sh -- QUICK TEST of R375 in a clone (the principal: "do something simpler"): no battery, no live change. Derived from rvh_chain.sh -- batch H (PREREG_RVH.md; R374: the live hours target is the current-quarter CES conditional labour demand). Derived from rvg_chain.sh, plus the PURPOSE Tier 0 in the clone:
# declaration sets) -> ROW SCREEN (S1 pilot .. S6 PF gates with the planted control) -> live apply -> pilot (blob = clone's) -> export -> recal
# -> LANDING BATTERY RVEL1 -> landing examples -> sector probe -> sweep. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=RVIQ
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rvi; C=$SCR/AUSPAC
EV=$P/evidence/rvi; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RVI QUICK: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO

say "RVI QUICK START $(date '+%m-%d %H:%M:%S') | live blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
# ---------------- clone
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' --exclude 'auspac_ddform*.csv' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod; cp $REPO/auspac/probes/class_table_report.txt $EV/record_class_table.txt
python3 $P/apply_RVI.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
# syntax: every .m the apply changed must parse (checkcode SYNER/NOPAR/PRNBR/EOFER), before any MATLAB run (RVE2 Addendum A)
CHG=$(cd $C && git diff --name-only -- '*.m' | sed "s#^#$C/#" | paste -sd, -)
if [ -n "$CHG" ]; then $M -batch "fs=strsplit('$CHG',','); n=0; for i=1:numel(fs), r=checkcode(fs{i},'-id'); e=r(arrayfun(@(x) any(strcmp(x.id,{'SYNER','NOPAR','PRNBR','EOFER'})), r)); for j=1:numel(e), fprintf('SYNTAX %s L%d %s\\n', fs{i}, e(j).line, e(j).message); end, n=n+numel(e); end, fprintf('SYNTAX CHECK: %d issue(s) in %d file(s)\\n', n, numel(fs))" > $EV/syntax.log 2>&1
  grep -h "SYNTAX" $EV/syntax.log >> $LOG; grep -q "SYNTAX CHECK: 0 issue" $EV/syntax.log || stop "syntax check (read syntax.log)"; fi
say "---- $(date '+%H:%M:%S') pilot + recalibration in the clone"
( cd $C && $M -batch "run('auspac/run_pilot.m')" > $EV/pilot.log 2>&1 ); grep -h "PILOT GATE" $C/auspac/gates/pilot_gate_report.txt | head -1 >> $LOG
grep -q "PILOT GATE: ALL PASS" $C/auspac/gates/pilot_gate_report.txt || stop "clone pilot"
grep -h "AU_L_HAT =" $C/auspac/model/consumption_joint.mod | cut -c1-200 >> $LOG
( cd $C && zsh auspac/run_unconditional.sh 200 > $EV/recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py ) | tail -1 | cut -c1-160 >> $LOG
say "---- $(date '+%H:%M:%S') class table, three regimes"
( cd $C && $M -batch "run('auspac/probes/run_class_table_probe.m')" > $EV/classtab.log 2>&1 ); head -c 0 /dev/null
grep -h "^CLASS TABLE PROBE" $C/auspac/probes/class_table_report.txt | cut -c1-200 >> $LOG
cp $C/auspac/probes/class_table_report.txt $EV/clone_class_table.txt
( cd $C && python3 auspac/aux/check_three_regime.py ) > $EV/three_regime.txt 2>&1; sed -n '/^D2 CLASS/,/D2 (R88)/p;/^D3 CLASS/,/D3: /p' $EV/three_regime.txt | cut -c1-200 >> $LOG
say "---- $(date '+%H:%M:%S') employment: R0 Tier 0 and the MCE solve"
( cd $C && $M -batch "addpath('$P/tools'); emp_mon_tier0('$EV/r0_emp.txt', '$C')" > $EV/r0_emp.log 2>&1 ); grep -h "PURPOSE" $EV/r0_emp.txt >> $LOG
( cd $C && $M -batch "addpath('$P/tools'); emp_mce_quick('$EV/mce_emp.txt', '$C')" > $EV/mce_emp.log 2>&1 ); grep -h "converged\|unemployment @Q4" $EV/mce_emp.txt >> $LOG
say "RVI QUICK END $(date '+%m-%d %H:%M:%S')"
