#!/bin/zsh
# ct_land.sh -- rows FW and CT (R404, register §1.-1119), both already applied live: pilot, export, recalibration, one landing battery CTL1. W3e is an expected miss, so the chain does not stop on the scoreboard. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/consumption_target_test_2026-11-02
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=CTL1
EV=$P/evidence/land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }
stop() { say "CT LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "CT LAND START $(date '+%m-%d %H:%M:%S') | swap $(sysctl -n vm.swapusage)"
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "live joint blob $(git hash-object auspac/model/consumption_joint.mod)"
diff <(sed 's://.*$::' auspac/model/consumption_joint.mod) <(sed 's://.*$::' $P/evidence/cloneE2/ct_joint.mod) > $EV/joint_vs_clone.txt; say "joint vs clone, comments stripped: $(wc -l < $EV/joint_vs_clone.txt) diff lines"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "BATTERY TIER\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
say "CT LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
