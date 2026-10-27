#!/bin/zsh
# rv2a_chain.sh -- PROGRAMME RV batch A (PREREG_RV2A.md): clone -> apply -> C1 -> ROW SCREEN (pilot, recal, R0 panel, R0 LR, PF gates)
# -> if PASS: live apply -> pilot (blob = clone's) -> export -> recal -> LANDING BATTERY RV2AL1 -> landing examples. A STOP halts. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/review_fixes_workflow_2026-10-27
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB
SCR=/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/rv2a; C=$SCR/AUSPAC
EV=$P/evidence/rv2a; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "RV2A CHAIN: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
say "RV2A CHAIN START $(date '+%m-%d %H:%M:%S') | live blob $(cd $REPO && git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
# ---------------- clone
rm -rf $SCR; mkdir -p $C/archive $C/research/comparators
rsync -a --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $C/auspac/; cp -R $REPO/data $C/data
rsync -a --exclude '*.log' $REPO/archive/ $C/archive/
for RD in model_build/dd_twin_port/ecb_ladder_2026-09-02 comparators/standard_shocks_2026-08-19 model_build/programmes/dd_form_deployment_hardening_2026-09-28 comparators/comparator_overlays_2026-09-29; do
  [ -d $REPO/research/$RD ] && { mkdir -p $C/research/$(dirname $RD); rsync -a --exclude '*.log' --exclude 'batch_logs/' --exclude 'figures/' --exclude 'overlays/' --exclude 'auspac_ddform*.csv' $REPO/research/$RD $C/research/$(dirname $RD)/; }
done
cp "$REPO/research/open project issues.md" "$C/research/"; cp $REPO/.gitignore $C/.gitignore
(cd $C && git init -q . && git add -A auspac research archive data >/dev/null 2>&1 && git -c user.email=clone@local -c user.name=clone commit -q -m clone >/dev/null 2>&1)
cp $REPO/auspac/model/consumption_joint.mod $EV/record_joint.mod
python3 $P/apply_RV2A.py --root $C/auspac >> $LOG 2>&1 || stop "apply"
say "---- $(date '+%H:%M:%S') ROW SCREEN in the clone (S1 pilot .. S6 PF gates)"
( cd $C && SCREEN_RECORD_CT=$REPO/auspac/probes/class_table_report.txt zsh auspac/run_screen.sh RV2A > $EV/screen.log 2>&1 )
cat $EV/screen.log >> $LOG
cp $C/auspac/gates/pilot_gate_report.txt $EV/clone_pilot_gate_report.txt 2>/dev/null
grep -h "WALL 7" $C/auspac/gates/pilot_gate_report.txt | cut -c1-240 >> $LOG
python3 $REPO/research/model_build/programmes/simulation_properties_2026-10-13/tools/decl_diff.py $EV/record_joint.mod $C/auspac/model/consumption_joint.mod > $EV/c1_decl_diff.txt 2>&1; cat $EV/c1_decl_diff.txt >> $LOG
grep -q "ROW SCREEN RV2A: PASS" $EV/screen.log || stop "the row screen did not PASS (read screen.log)"
grep -q "^C1 var  .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt && grep -q "^C1 varexo .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt \
  && grep -q "^C1 parameters .*added \[\] | removed \[\]" $EV/c1_decl_diff.txt || stop "C1: the declaration diff is not empty"
CB=$(git -C $REPO hash-object $C/auspac/model/consumption_joint.mod); say "C1 PASS; clone joint blob $CB"
cp $C/auspac/probes/class_table_r0_screen.txt $EV/ 2>/dev/null
# ---------------- live
say "---- $(date '+%H:%M:%S') LIVE: apply, pilot, export, recalibration"
cd $REPO
python3 $P/apply_RV2A.py --root $REPO/auspac >> $LOG 2>&1 || stop "live apply"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "live PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "live pilot gate"
LB=$(git hash-object auspac/model/consumption_joint.mod); say "live joint blob $LB"; [[ $LB == $CB ]] || stop "live blob differs from the clone's"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "live Check RC"
# ---------------- landing battery
say "---- $(date '+%H:%M:%S') LANDING BATTERY RV2AL1 | swap $(sysctl -n vm.swapusage)"
zsh auspac/run_step_fast.sh RV2AL1 > $EV/battery_RV2AL1.log 2>&1
[ -f auspac/ledger/RV2AL1.done ] || stop "no RV2AL1.done (read battery_RV2AL1.log)"
grep -h "THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/RV2AL1.done | cut -c1-240 >> $LOG
# ---------------- landing examples (Check SCN S3 live class) + sector probe
say "---- $(date '+%H:%M:%S') landing examples + sector probe"
for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s > $EV/ex_$(basename $s .json).log 2>&1; head -1 auspac/scenario/out/$(python3 -c "import json,sys;print(json.load(open('$s'))['name'])")/report.txt >> $LOG; done
zsh auspac/run_sector_probe.sh > $EV/sector_probe.log 2>&1; python3 auspac/aux/check_sector_layer.py >> $LOG 2>&1
zsh auspac/aux/run_guard_sweep.sh 2>&1 | tail -6 >> $LOG
say "RV2A CHAIN END $(date '+%m-%d %H:%M:%S')"
