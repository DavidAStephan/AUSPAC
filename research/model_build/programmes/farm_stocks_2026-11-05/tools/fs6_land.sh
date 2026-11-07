#!/bin/zsh
# fs6_land.sh -- programme FS row FS6 (R414; PREREG_FS3.md P9): row FS3 LANDED on the live tree after the clone chain's Tier 0 bars and the row screen PASS:
# apply --live, pilot + gate, joint-vs-clone, export, recalibration + Check RC, one landing battery (an UNUSED tag). The rx_land2.sh recipe. Judge by tokens.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; P=$REPO/research/model_build/programmes/farm_stocks_2026-11-05
source $REPO/auspac/aux/auspac_env.sh; M=$AUSPAC_MATLAB; TAG=${FS6_TAG:-FSL1}; CJ=${FS3_CLONE:?}/auspac/model/consumption_joint.mod
EV=$P/evidence/fs6_land; mkdir -p $EV; LOG=$EV/chain.log; : > $LOG
say() { echo "$*" >> $LOG; }; stop() { say "FS LAND: STOP -- $1 $(date '+%H:%M:%S')"; exit 1; }
cd $REPO
git ls-files auspac/ledger | grep -q "$TAG" && stop "tag $TAG is used"; [ -f auspac/ledger/$TAG.done ] && stop "tag $TAG has a marker"
say "FS LAND START $(date '+%m-%d %H:%M:%S') | record blob $(git hash-object auspac/model/consumption_joint.mod) | swap $(sysctl -n vm.swapusage)"
python3 $P/tools/apply_FS3.py --root $REPO --live >> $LOG 2>&1 || stop "apply_FS3"
git diff --stat >> $LOG
$M -batch "run('auspac/run_pilot.m')" > $EV/live_pilot.log 2>&1
grep -h "ROW FS3" $EV/live_pilot.log | cut -c1-220 >> $LOG
grep -q "PILOT: ABORTED" $EV/live_pilot.log && stop "PILOT: ABORTED"
grep -q "PILOT GATE: ALL PASS" auspac/gates/pilot_gate_report.txt || stop "pilot gate"
say "live joint blob $(git hash-object auspac/model/consumption_joint.mod)"
diff <(sed 's://.*$::' auspac/model/consumption_joint.mod) <(sed 's://.*$::' $CJ) > $EV/joint_vs_clone.txt; say "joint vs clone, comments stripped: $(wc -l < $EV/joint_vs_clone.txt) diff lines"
$M -batch "addpath('auspac/aux'); export_auspac_model_object" > $EV/live_export.log 2>&1; python3 auspac/aux/model_facts.py --check >> $LOG 2>&1
zsh auspac/run_unconditional.sh 200 > $EV/live_recal.log 2>&1; python3 auspac/aux/check_rebase_calibration.py >> $LOG 2>&1 || stop "Check RC"
say "---- $(date '+%H:%M:%S') LANDING BATTERY $TAG"
zsh auspac/run_step_fast.sh $TAG > $EV/battery_$TAG.log 2>&1
[ -f auspac/ledger/$TAG.done ] || stop "no $TAG.done (read battery_$TAG.log)"
grep -h "BATTERY TIER\|THREE-REGIME SCOREBOARD: \|  D[0-9]'\?: \|BATTERY KEY\|GUARD SWEEP" auspac/ledger/$TAG.done | cut -c1-240 >> $LOG
say "FS LAND END $(date '+%m-%d %H:%M:%S') | blob $(git hash-object auspac/model/consumption_joint.mod)"
